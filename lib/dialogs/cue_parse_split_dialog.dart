import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audio_core/audio_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';

import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/cue/cue_audio_matcher.dart';
import 'package:vynody/player/cue/cue_models.dart';
import 'package:vynody/player/cue/cue_parser.dart';
import 'package:vynody/player/cue/cue_split_service.dart';
import 'package:vynody/player/library/music_file_utils.dart';
import 'package:vynody/transcode/transcode_models.dart';
import 'package:vynody/transcode/transcode_preset.dart';
import 'package:vynody/utils/app_snack_bar.dart';
import 'package:vynody/utils/app_surface_palette.dart';
import 'package:vynody/utils/file_selector_helper.dart';
import 'package:vynody/utils/song_context_menu_utils.dart';
import 'package:vynody/widgets/app_bottom_sheet.dart';

import 'package:vynody/utils/app_icons.dart';
/// Opens the adaptive modal (Dialog on desktop/landscape, BottomSheet on mobile)
/// to parse [cuePath] and optionally split its tracks into standalone audio files.
Future<void> showCueParseSplitModal(
  BuildContext context, {
  required String cuePath,
}) async {
  final summary = await showAppAdaptiveModal<CueSplitSummary>(
    context: context,
    useRootNavigator: true,
    builder: (_) => CueParseSplitDialog(cuePath: cuePath),
  );

  if (summary == null || !context.mounted) {
    return;
  }

  final l10n = AppLocalizations.of(context)!;
  final message = summary.cancelled
      ? l10n.cueSplitCancelled(summary.successCount)
      : (summary.failureCount == 0
            ? l10n.cueSplitCompleted(summary.successCount)
            : l10n.cueSplitCompletedWithFailures(
                summary.successCount,
                summary.failureCount,
              ));

  AppSnackBar.show(
    context,
    null,
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 4),
      persist: false,
      action:
          summary.firstOutputPath != null &&
              (Platform.isWindows || Platform.isLinux || Platform.isMacOS)
          ? SnackBarAction(
              label: l10n.openFileLocation,
              onPressed: () {
                unawaited(openSongFileLocation(summary.firstOutputPath!));
              },
            )
          : null,
    ),
  );

  if (summary.errors.isNotEmpty && context.mounted) {
    AppSnackBar.show(
      context,
      null,
      SnackBar(
        content: Text(summary.errors.first),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}

class CueParseSplitDialog extends ConsumerStatefulWidget {
  const CueParseSplitDialog({super.key, required this.cuePath});

  final String cuePath;

  @override
  ConsumerState<CueParseSplitDialog> createState() =>
      _CueParseSplitDialogState();
}

class _CueParseSplitDialogState extends ConsumerState<CueParseSplitDialog> {
  final CueSplitService _splitService = CueSplitService();
  final TranscodePresetResolver _presetResolver =
      const TranscodePresetResolver();

  Uint8List? _rawBytes;
  CueEncodingOption _selectedEncoding = CueEncodingOption.auto;
  CueSheet? _sheet;
  Map<String, CueAudioMatch> _matches = const <String, CueAudioMatch>{};
  List<_EditableCueTrack> _tracks = <_EditableCueTrack>[];

  ConverterCapabilities? _capabilities;
  late TranscodeDraft _draft;
  bool _createAlbumSubfolder = true;
  bool _copyCoverArt = true;

  bool _isLoading = true;
  bool _isSplitting = false;
  CueSplitCancellationToken? _cancellationToken;
  CueSplitProgress? _progress;
  String? _loadError;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final preset = _presetResolver.resolve(
      outputFormat: AudioFormat.flac,
      qualityTier: TranscodeQualityTier.high,
    );
    final defaultAacEncoder = (Platform.isWindows || Platform.isLinux)
        ? AacEncoder.fdkaac
        : AacEncoder.ffmpeg;
    _draft = TranscodeDraft(
      outputFormat: preset.outputFormat,
      qualityTier: preset.qualityTier,
      bitRate: preset.bitRate,
      bitRateMode: preset.bitRateMode,
      sampleRate: preset.sampleRate,
      channels: preset.channels,
      valueOrigin: TranscodeValueOrigin.presetDerived,
      outputDirectory: p.dirname(widget.cuePath),
      useSystemEncoder: false,
      aacEncoder: defaultAacEncoder,
    );
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    await Future.wait(<Future<void>>[
      _loadCapabilities(),
      _loadAndParseCue(),
    ]);
  }

  Future<void> _loadCapabilities() async {
    try {
      final capabilities = await _splitService.getCapabilities();
      if (!mounted) return;
      final supported = capabilities.supportedOutputFormats;
      setState(() {
        _capabilities = capabilities;
        if (supported.isNotEmpty && !supported.contains(_draft.outputFormat)) {
          _applyPreset(outputFormat: supported.first);
        }
      });
    } catch (e) {
      debugPrint('[CueParseSplitDialog] Failed to load capabilities: $e');
    }
  }

  Future<void> _loadAndParseCue() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final bytes = await ScopedFileAccess.withReadAccess<Uint8List>(
        widget.cuePath,
        (_) => ScopedFileAccess.readBytes(widget.cuePath),
      );
      if (!mounted) return;
      _rawBytes = bytes;
      await _parseAndMatchFromBytes(bytes, _selectedEncoding);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = e.toString();
      });
    }
  }

  Future<void> _parseAndMatchFromBytes(
    Uint8List bytes,
    CueEncodingOption encoding,
  ) async {
    final parsed = CueParser.parseBytes(
      bytes,
      cuePath: widget.cuePath,
      encoding: encoding,
    );
    final matched = await CueAudioMatcher.match(
      cuePath: widget.cuePath,
      sheet: parsed,
    );
    if (!mounted) return;

    setState(() {
      _sheet = matched.sheet;
      _matches = Map<String, CueAudioMatch>.from(matched.matchesByFileName);
      _tracks = _buildEditableTracks(matched.sheet);
      _isLoading = false;
      _errorText = null;
    });
  }

  Future<void> _onEncodingChanged(CueEncodingOption encoding) async {
    final bytes = _rawBytes;
    if (bytes == null || _isSplitting) return;

    setState(() {
      _selectedEncoding = encoding;
      _isLoading = true;
    });

    final parsed = CueParser.parseBytes(
      bytes,
      cuePath: widget.cuePath,
      encoding: encoding,
    );
    final updatedSheet = CueAudioMatcher.applyMatchesToSheet(parsed, _matches);
    if (!mounted) return;
    setState(() {
      _sheet = updatedSheet;
      _tracks = _buildEditableTracks(updatedSheet);
      _isLoading = false;
    });
  }

  List<_EditableCueTrack> _buildEditableTracks(CueSheet sheet) {
    final fallbackArtist = sheet.performer?.trim() ?? '';
    return sheet.tracks
        .map(
          (track) => _EditableCueTrack(
            track: track,
            title: track.title,
            artist: track.performer?.trim().isNotEmpty == true
                ? track.performer!.trim()
                : fallbackArtist,
            selected: true,
          ),
        )
        .toList();
  }

  Future<void> _pickManualAudioForFile(String declaredFileName) async {
    final picked = await FileSelectorHelper.pickFile(
      extensions: MusicFileUtils.supportedExtensionsWithoutDot,
    );
    if (picked == null || picked.trim().isEmpty || !mounted) return;

    final match = await CueAudioMatcher.buildManualMatch(
      declaredFileName: declaredFileName,
      audioPath: picked,
    );
    if (!mounted || _sheet == null) return;

    final nextMatches = Map<String, CueAudioMatch>.from(_matches)
      ..[declaredFileName] = match;
    final nextSheet = CueAudioMatcher.applyMatchesToSheet(_sheet!, nextMatches);

    setState(() {
      _matches = nextMatches;
      _sheet = nextSheet;
      // Preserve existing user edits and selection state while updating endMillis.
      final updatedByTrackKey = <String, CueTrack>{
        for (final t in nextSheet.tracks) '${t.fileName}#${t.trackNumber}': t,
      };
      _tracks = _tracks
          .map((item) {
            final key = '${item.track.fileName}#${item.track.trackNumber}';
            final updatedTrack = updatedByTrackKey[key];
            if (updatedTrack == null) return item;
            return item.copyWith(track: updatedTrack);
          })
          .toList();
    });
  }

  void _applyPreset({
    AudioFormat? outputFormat,
    TranscodeQualityTier? qualityTier,
  }) {
    final nextFormat = outputFormat ?? _draft.outputFormat;
    final nextTier = qualityTier ?? _draft.qualityTier;
    final resolved = _presetResolver.resolve(
      outputFormat: nextFormat,
      qualityTier: nextTier,
    );
    final defaultAacEncoder = (Platform.isWindows || Platform.isLinux)
        ? AacEncoder.fdkaac
        : AacEncoder.ffmpeg;
    _draft = _draft.copyWith(
      outputFormat: nextFormat,
      qualityTier: nextTier,
      bitRate: resolved.bitRate,
      bitRateMode: resolved.bitRateMode,
      sampleRate: resolved.sampleRate,
      channels: resolved.channels,
      valueOrigin: TranscodeValueOrigin.presetDerived,
      useSystemEncoder: false,
      aacEncoder: defaultAacEncoder,
    );
  }

  List<AudioFormat> get _formatOptions {
    final supported = _capabilities?.supportedOutputFormats;
    if (supported == null || supported.isEmpty) {
      return AudioFormat.values;
    }
    return supported;
  }

  Future<void> _pickOutputDirectory() async {
    final picked = await FileSelectorHelper.pickDirectory();
    if (picked == null || picked.trim().isEmpty || !mounted) return;
    setState(() {
      _draft = _draft.copyWith(outputDirectory: picked);
      _errorText = null;
    });
  }

  Future<void> _editTrackDialog(_EditableCueTrack item, int index) async {
    final l10n = AppLocalizations.of(context)!;
    final titleController = TextEditingController(text: item.title);
    final artistController = TextEditingController(text: item.artist);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          '${item.track.trackNumber.toString().padLeft(2, '0')} · ${l10n.cueEditTrackTooltip}',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: l10n.title,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: artistController,
              decoration: InputDecoration(
                labelText: l10n.artistLabel,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final newTitle = titleController.text.trim();
      final newArtist = artistController.text.trim();
      setState(() {
        _tracks[index] = item.copyWith(
          title: newTitle.isNotEmpty ? newTitle : item.title,
          artist: newArtist,
        );
      });
    }

    titleController.dispose();
    artistController.dispose();
  }

  List<_EditableCueTrack> get _readySelectedTracks {
    return _tracks
        .where(
          (item) =>
              item.selected && (_matches[item.track.fileName]?.isMatched ?? false),
        )
        .toList(growable: false);
  }

  Future<void> _startSplit() async {
    if (_isSplitting || _sheet == null) return;
    final l10n = AppLocalizations.of(context)!;

    final outputDir = _draft.outputDirectory?.trim();
    if (outputDir == null || outputDir.isEmpty) {
      setState(() {
        _errorText = l10n.pleaseChooseOutputDirectory;
      });
      return;
    }

    if (!await ScopedFileAccess.canWrite(outputDir)) {
      if (!mounted) return;
      setState(() {
        _errorText = l10n.chooseAndroidOutputDirectoryFirst;
      });
      return;
    }

    final selectedItems = _readySelectedTracks;
    if (selectedItems.isEmpty) {
      return;
    }

    final sheet = _sheet!;
    final albumName = sheet.title?.trim().isNotEmpty == true
        ? sheet.title!.trim()
        : p.basenameWithoutExtension(widget.cuePath);
    final albumArtist = sheet.performer?.trim();
    final genres = (sheet.genre?.trim().isNotEmpty == true)
        ? <String>[sheet.genre!.trim()]
        : const <String>[];

    final splitItems = selectedItems
        .map((item) {
          final match = _matches[item.track.fileName]!;
          return CueSplitTrackItem(
            trackNumber: item.track.trackNumber,
            title: item.title,
            artist: item.artist.trim().isNotEmpty
                ? item.artist.trim()
                : (albumArtist ?? l10n.cueUnknownArtist),
            album: albumName,
            albumArtist: albumArtist,
            year: sheet.year,
            discNumber: sheet.discNumber,
            genres: genres,
            sourceAudioPath: match.resolvedAudioPath!,
            startMs: item.track.index01Millis,
            endMs: item.track.endMillis,
          );
        })
        .toList(growable: false);

    final options = CueSplitOptions(
      draft: _draft,
      outputDirectory: outputDir,
      createAlbumSubfolder: _createAlbumSubfolder,
      copyCoverArt: _copyCoverArt,
      albumTitle: albumName,
    );

    final token = CueSplitCancellationToken();
    setState(() {
      _isSplitting = true;
      _cancellationToken = token;
      _progress = CueSplitProgress(
        completedTracks: 0,
        totalTracks: splitItems.length,
        currentTrackTitle: splitItems.first.title,
        currentTrackProgress: 0.0,
      );
      _errorText = null;
    });

    final summary = await _splitService.splitTracks(
      tracks: splitItems,
      options: options,
      cancellationToken: token,
      onDirectoryUpdated: (dir) =>
          ref.read(scannerServiceProvider).rescanDirectory(dir),
      onProgress: (progress) {
        if (!mounted) return;
        setState(() {
          _progress = progress;
        });
      },
    );

    if (!mounted) return;
    Navigator.of(context).pop(summary);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AppAdaptiveSheet(
      title: l10n.cueDialogTitle,
      subtitle: p.basename(widget.cuePath),
      sheetMaxWidth: 820,
      dialogMaxWidth: 780,
      landscapeMaxWidth: 1040,
      expandHeight: true,
      dialogHeight: 780,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: _buildBody(l10n, theme),
    );
  }

  Widget _buildBody(AppLocalizations l10n, ThemeData theme) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                AppIcons.pick(AppIcons.warning, Icons.error_outline_rounded),
                size: 48,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.cueLoadFailed,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                _loadError!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loadAndParseCue,
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    final sheet = _sheet;
    if (sheet == null || _tracks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildEncodingDropdown(l10n, theme),
            const Spacer(),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AppIcons.pick(AppIcons.album, Icons.album_outlined),
                    size: 48,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.cueNoTracksFound),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      );
    }

    final readySelected = _readySelectedTracks;
    final allSelected = _tracks.every((t) => t.selected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              _buildAlbumHeaderCard(sheet, l10n, theme),
              const SizedBox(height: 12),
              _buildEncodingDropdown(l10n, theme),
              const SizedBox(height: 12),
              _buildSourceAudioSection(sheet, l10n, theme),
              const SizedBox(height: 16),
              _buildTrackSelectionHeader(l10n, theme, allSelected),
              const SizedBox(height: 8),
              _buildTrackList(theme, l10n),
              const SizedBox(height: 16),
              _buildFormatSection(l10n, theme),
              const SizedBox(height: 12),
              _buildOutputOptionsSection(l10n, theme),
              const SizedBox(height: 12),
              _buildKeepOriginalHint(l10n, theme),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorText!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
            ],
          ),
        ),
        if (_isSplitting && _progress != null)
          _buildProgressFooter(l10n, theme, _progress!),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: _isSplitting
              ? OutlinedButton.icon(
                  onPressed: () {
                    _cancellationToken?.cancel();
                  },
                  icon: Icon(AppIcons.pick(AppIcons.stop, Icons.stop_circle_outlined)),
                  label: Text(l10n.cancel),
                )
              : FilledButton.icon(
                  onPressed: readySelected.isEmpty ? null : _startSplit,
                  icon: Icon(AppIcons.pick(AppIcons.scissors, Icons.content_cut_rounded)),
                  label: Text(
                    '${l10n.cueStartSplit} (${readySelected.length})',
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildAlbumHeaderCard(
    CueSheet sheet,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final albumTitle = sheet.title?.trim().isNotEmpty == true
        ? sheet.title!.trim()
        : l10n.cueUnknownAlbum;
    final performer = sheet.performer?.trim().isNotEmpty == true
        ? sheet.performer!.trim()
        : l10n.cueUnknownArtist;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            albumTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            performer,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (sheet.year != null ||
              (sheet.genre?.isNotEmpty ?? false) ||
              sheet.discNumber != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (sheet.year != null)
                  _MetaChip(label: sheet.year.toString()),
                if (sheet.genre?.isNotEmpty ?? false)
                  _MetaChip(label: sheet.genre!),
                if (sheet.discNumber != null)
                  _MetaChip(label: 'Disc ${sheet.discNumber}'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEncodingDropdown(AppLocalizations l10n, ThemeData theme) {
    final dropdownColor = AppSurfacePalette.elevatedSurface(theme.colorScheme);
    final detected = _sheet?.detectedEncoding;
    return DropdownButtonFormField<CueEncodingOption>(
      initialValue: _selectedEncoding,
      isExpanded: true,
      dropdownColor: dropdownColor,
      borderRadius: BorderRadius.circular(14),
      decoration: InputDecoration(
        labelText: l10n.cueTextEncoding,
        border: const OutlineInputBorder(),
        helperText: (_selectedEncoding == CueEncodingOption.auto &&
                detected != null)
            ? l10n.cueDetectedEncodingHint(detected.displayName)
            : null,
      ),
      items: CueEncodingOption.values
          .map(
            (opt) => DropdownMenuItem<CueEncodingOption>(
              value: opt,
              child: Text(
                opt == CueEncodingOption.auto
                    ? l10n.cueEncodingAuto
                    : opt.displayName,
              ),
            ),
          )
          .toList(growable: false),
      onChanged: _isSplitting
          ? null
          : (value) {
              if (value != null) {
                unawaited(_onEncodingChanged(value));
              }
            },
    );
  }

  Widget _buildSourceAudioSection(
    CueSheet sheet,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.cueSourceAudio,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        for (final section in sheet.files) ...[
          _buildSourceMatchTile(section.fileName, l10n, theme),
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _buildSourceMatchTile(
    String declaredFileName,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final match = _matches[declaredFileName];
    final isMatched = match?.isMatched ?? false;
    final details = <String>[];
    if (match?.format != null) details.add(match!.format!);
    if (match?.sampleRate != null) {
      details.add('${(match!.sampleRate! / 1000).toStringAsFixed(1)} kHz');
    }
    if (match?.bitDepth != null) details.add('${match!.bitDepth} bit');
    if (match?.durationMillis != null) {
      details.add(CueParser.formatTimestamp(match!.durationMillis!));
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMatched
              ? theme.colorScheme.outlineVariant.withValues(alpha: 0.5)
              : theme.colorScheme.error.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isMatched
                ? AppIcons.pick(AppIcons.checkCircle, Icons.check_circle_outline_rounded)
                : AppIcons.pick(AppIcons.warning, Icons.warning_amber_rounded),
            size: 20,
            color: isMatched
                ? theme.colorScheme.primary
                : theme.colorScheme.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMatched
                      ? p.basename(match!.resolvedAudioPath!)
                      : declaredFileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  !isMatched
                      ? l10n.cueSourceAudioMissing
                      : [
                          if (match!.isFallbackExtensionMatch)
                            l10n.cueSourceAudioFallbackHint(
                              p.basename(match.resolvedAudioPath!),
                            ),
                          if (details.isNotEmpty) details.join(' · '),
                        ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isMatched
                        ? theme.colorScheme.onSurfaceVariant
                        : theme.colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: _isSplitting
                ? null
                : () => _pickManualAudioForFile(declaredFileName),
            child: Text(l10n.cueSelectSourceAudio),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackSelectionHeader(
    AppLocalizations l10n,
    ThemeData theme,
    bool allSelected,
  ) {
    final selectedCount = _tracks.where((t) => t.selected).length;
    return Row(
      children: [
        Text(
          l10n.cueTracksSelected(selectedCount, _tracks.length),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: _isSplitting
              ? null
              : () {
                  final nextValue = !allSelected;
                  setState(() {
                    _tracks = _tracks
                        .map((t) => t.copyWith(selected: nextValue))
                        .toList();
                  });
                },
          child: Text(
            allSelected ? l10n.cueDeselectAllTracks : l10n.cueSelectAllTracks,
          ),
        ),
      ],
    );
  }

  Widget _buildTrackList(ThemeData theme, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _tracks.length,
        separatorBuilder: (_, _) => Divider(
          height: 1,
          color: theme.dividerColor.withValues(alpha: 0.12),
        ),
        itemBuilder: (context, index) {
          final item = _tracks[index];
          final track = item.track;
          final matched = _matches[track.fileName]?.isMatched ?? false;
          final startStr = CueParser.formatTimestamp(track.index01Millis);
          final endStr = track.endMillis != null
              ? CueParser.formatTimestamp(track.endMillis!)
              : '--:--';
          final durationStr = track.durationMillis != null
              ? CueParser.formatTimestamp(track.durationMillis!)
              : '--:--';

          return ListTile(
            dense: true,
            enabled: matched && !_isSplitting,
            leading: Checkbox(
              value: item.selected && matched,
              onChanged: (!matched || _isSplitting)
                  ? null
                  : (checked) {
                      setState(() {
                        _tracks[index] = item.copyWith(
                          selected: checked ?? false,
                        );
                      });
                    },
            ),
            title: Text(
              '${track.trackNumber.toString().padLeft(2, '0')}. ${item.title}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '${item.artist.isNotEmpty ? '${item.artist} · ' : ''}$startStr - $endStr ($durationStr)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              icon: Icon(AppIcons.pick(AppIcons.edit, Icons.edit_outlined), size: 18),
              tooltip: l10n.cueEditTrackTooltip,
              onPressed: _isSplitting
                  ? null
                  : () => _editTrackDialog(item, index),
            ),
            onTap: (!matched || _isSplitting)
                ? null
                : () {
                    setState(() {
                      _tracks[index] = item.copyWith(selected: !item.selected);
                    });
                  },
          );
        },
      ),
    );
  }

  Widget _buildFormatSection(AppLocalizations l10n, ThemeData theme) {
    final dropdownColor = AppSurfacePalette.elevatedSurface(theme.colorScheme);
    final supportsBitRate = _draft.outputFormat.supportsBitRateControls;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<AudioFormat>(
          initialValue: _draft.outputFormat,
          isExpanded: true,
          dropdownColor: dropdownColor,
          borderRadius: BorderRadius.circular(14),
          decoration: InputDecoration(
            labelText: l10n.transcodeFormat,
            border: const OutlineInputBorder(),
          ),
          items: _formatOptions
              .map(
                (format) => DropdownMenuItem<AudioFormat>(
                  value: format,
                  child: Text(format.displayName),
                ),
              )
              .toList(growable: false),
          onChanged: _isSplitting
              ? null
              : (format) {
                  if (format == null) return;
                  setState(() {
                    _applyPreset(outputFormat: format);
                    _errorText = null;
                  });
                },
        ),
        if (supportsBitRate) ...[
          const SizedBox(height: 12),
          Text(l10n.transcodeQualityPreset, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TranscodeQualityTier.values
                .map((tier) {
                  final label = switch (tier) {
                    TranscodeQualityTier.low => l10n.transcodeQualityLow,
                    TranscodeQualityTier.medium => l10n.transcodeQualityMedium,
                    TranscodeQualityTier.high => l10n.transcodeQualityHigh,
                    TranscodeQualityTier.extreme =>
                      l10n.transcodeQualityExtreme,
                  };
                  return ChoiceChip(
                    label: Text(label),
                    selected: _draft.qualityTier == tier,
                    onSelected: _isSplitting
                        ? null
                        : (_) {
                            setState(() {
                              _applyPreset(qualityTier: tier);
                            });
                          },
                  );
                })
                .toList(growable: false),
          ),
        ],
      ],
    );
  }

  Widget _buildOutputOptionsSection(AppLocalizations l10n, ThemeData theme) {
    final baseDir = _draft.outputDirectory ?? p.dirname(widget.cuePath);
    final effectiveDir = CueSplitService.resolveEffectiveOutputDirectory(
      CueSplitOptions(
        draft: _draft,
        outputDirectory: baseDir,
        createAlbumSubfolder: _createAlbumSubfolder,
        albumTitle: _sheet?.title ?? p.basenameWithoutExtension(widget.cuePath),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.transcodeOutputDirectory, style: theme.textTheme.titleSmall),
        const SizedBox(height: 6),
        SelectableText(
          effectiveDir,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _isSplitting ? null : _pickOutputDirectory,
              icon: Icon(AppIcons.pick(AppIcons.folderOpen, Icons.folder_open_rounded)),
              label: Text(l10n.transcodeChooseDirectory),
            ),
            OutlinedButton.icon(
              onPressed: _isSplitting
                  ? null
                  : () {
                      setState(() {
                        _draft = _draft.copyWith(
                          outputDirectory: p.dirname(widget.cuePath),
                        );
                      });
                    },
              icon: Icon(AppIcons.pick(AppIcons.undo, Icons.undo_rounded)),
              label: Text(l10n.transcodeUseSourceDirectory),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.cueCreateAlbumSubfolder),
          value: _createAlbumSubfolder,
          onChanged: _isSplitting
              ? null
              : (val) => setState(() => _createAlbumSubfolder = val),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.cueCopyCoverArt),
          value: _copyCoverArt,
          onChanged: _isSplitting
              ? null
              : (val) => setState(() => _copyCoverArt = val),
        ),
      ],
    );
  }

  Widget _buildKeepOriginalHint(AppLocalizations l10n, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.pick(AppIcons.info, Icons.info_outline_rounded),
            size: 18,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.cueKeepOriginalHint,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressFooter(
    AppLocalizations l10n,
    ThemeData theme,
    CueSplitProgress progress,
  ) {
    final currentIndex = (progress.completedTracks + 1).clamp(
      1,
      progress.totalTracks,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${l10n.cueSplittingProgress(currentIndex, progress.totalTracks)} · ${progress.currentTrackTitle}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress.overallProgress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall,
      ),
    );
  }
}

@immutable
class _EditableCueTrack {
  const _EditableCueTrack({
    required this.track,
    required this.title,
    required this.artist,
    required this.selected,
  });

  final CueTrack track;
  final String title;
  final String artist;
  final bool selected;

  _EditableCueTrack copyWith({
    CueTrack? track,
    String? title,
    String? artist,
    bool? selected,
  }) {
    return _EditableCueTrack(
      track: track ?? this.track,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      selected: selected ?? this.selected,
    );
  }
}
