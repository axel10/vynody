import 'dart:typed_data';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/dialogs/ai_guide_dialog.dart';
import 'package:vynody/dialogs/palette_scheme_picker_dialog.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/ai/ai_palette_service.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/settings/theme_color_helper.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/app_snack_bar.dart';
import 'package:vynody/utils/app_surface_palette.dart';
import 'package:vynody/utils/artwork_export_helper.dart';
import 'package:vynody/widgets/playback/blended_artwork_background.dart';

/// 已有 AI 配色方案时，发起重新生成前确认弹窗的用户选择。
enum AiPaletteOverwriteAction {
  viewExisting,
  cancel,
  continueGenerate,
}

/// 当当前封面已保存 AI 配色方案时，在发起请求前弹出覆盖确认框。
Future<AiPaletteOverwriteAction?> showAiPaletteOverwriteConfirmDialog(
  BuildContext context,
) {
  final l10n = AppLocalizations.of(context)!;
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;

  return showDialog<AiPaletteOverwriteAction>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: AppSurfacePalette.elevatedSurface(colorScheme),
        title: Row(
          children: [
            Icon(
              AppIcons.pick(AppIcons.warning, Icons.warning_amber_rounded),
              size: 20,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.aiPaletteOverwriteConfirmTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
        content: Text(
          l10n.aiPaletteOverwriteConfirmMessage,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(AiPaletteOverwriteAction.viewExisting),
            icon: Icon(
              AppIcons.pick(AppIcons.sliders, Icons.tune_rounded),
              size: 16,
            ),
            label: Text(l10n.aiPaletteViewExistingAction),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () => Navigator.of(
                  dialogContext,
                ).pop(AiPaletteOverwriteAction.cancel),
                child: Text(l10n.cancel),
              ),
              const SizedBox(width: 4),
              FilledButton(
                onPressed: () => Navigator.of(
                  dialogContext,
                ).pop(AiPaletteOverwriteAction.continueGenerate),
                child: Text(l10n.aiPaletteContinueGenerateAction),
              ),
            ],
          ),
        ],
      );
    },
  );
}

/// 触发当前曲目的「AI 配色建议」完整流程：
/// 检查封面 → 确保视觉模型与凭证已配置 → 已有方案时前置覆盖确认 → 打开方案预览与选择弹窗。
Future<void> showAiPaletteSuggestionDialog(
  BuildContext context,
  WidgetRef ref,
  MusicFile song, {
  bool? isLandscape,
}) async {
  if (!AppFeatures.enableAi) return;

  final l10n = AppLocalizations.of(context)!;
  final audioService = ref.read(audioServiceProvider);
  final rawBytes =
      song.artworkBytes ?? audioService.getCachedArtwork(song.path);
  final coverPath = song.artworkPath ?? song.thumbnailPath;
  final resolvedBytes = await ArtworkExportHelper.resolveCoverBytes(
    bytes: rawBytes,
    filePath: coverPath,
  );
  if (!context.mounted) return;
  if (resolvedBytes == null || resolvedBytes.isEmpty) {
    AppSnackBar.show(
      context,
      ref,
      SnackBar(content: Text(l10n.aiPaletteNoCover)),
    );
    return;
  }

  final configured = await ensurePaletteAiConfigured(context, ref);
  if (!configured || !context.mounted) return;

  final edgeSample = await BlendedArtworkEdgeSampler.instance.getOrSample(
    key: 'ai_palette_${song.path}',
    artworkBytes: resolvedBytes,
    artworkPath: coverPath,
  );
  if (!context.mounted) return;

  final originalColors = Map<String, Color>.from(
    ref.read(audioCurrentThemeColorsMapProvider),
  );
  final profile = await audioService.getPaletteProfileForSong(
    song,
    artworkBytes: resolvedBytes,
  );
  if (!context.mounted) return;
  final hasSavedAiPalette = profile.hasSavedAiPalette;
  if (hasSavedAiPalette) {
    final action = await showAiPaletteOverwriteConfirmDialog(context);
    if (!context.mounted) return;
    if (action == AiPaletteOverwriteAction.viewExisting) {
      await showPaletteSchemePickerDialog(
        context,
        ref,
        song,
        isLandscape: isLandscape,
      );
      return;
    }
    if (action != AiPaletteOverwriteAction.continueGenerate) {
      return;
    }
  }

  final openSchemePicker = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (dialogContext) {
      return _AiPaletteSuggestionDialog(
        song: song,
        coverBytes: resolvedBytes,
        edgeSample: edgeSample,
        originalColors: originalColors,
        hasSavedAiPalette: hasSavedAiPalette,
        autoSaveOnGenerate: !hasSavedAiPalette,
      );
    },
  );

  if (openSchemePicker == true && context.mounted) {
    await showPaletteSchemePickerDialog(
      context,
      ref,
      song,
      isLandscape: isLandscape,
    );
  }
}

/// 恢复当前曲目的默认算法取色并弹出结果提示。
Future<void> resetSongPaletteToDefaultWithFeedback(
  BuildContext context,
  WidgetRef ref,
  MusicFile song,
) async {
  final l10n = AppLocalizations.of(context)!;
  final audioService = ref.read(audioServiceProvider);
  final ok = await audioService.resetSongThemeColorsToDefault(
    songPath: song.path,
  );
  if (!context.mounted) return;
  AppSnackBar.show(
    context,
    ref,
    SnackBar(
      content: Text(ok ? l10n.aiPaletteResetSuccess : l10n.aiPaletteResetFailed),
    ),
  );
}

class _AiPaletteSuggestionDialog extends ConsumerStatefulWidget {
  const _AiPaletteSuggestionDialog({
    required this.song,
    required this.coverBytes,
    required this.edgeSample,
    required this.originalColors,
    required this.hasSavedAiPalette,
    required this.autoSaveOnGenerate,
  });

  final MusicFile song;
  final Uint8List coverBytes;
  final BlendedArtworkEdgeSample? edgeSample;
  final Map<String, Color> originalColors;
  final bool hasSavedAiPalette;
  final bool autoSaveOnGenerate;

  @override
  ConsumerState<_AiPaletteSuggestionDialog> createState() =>
      _AiPaletteSuggestionDialogState();
}

class _AiPaletteSuggestionDialogState
    extends ConsumerState<_AiPaletteSuggestionDialog> {
  late final AudioService _audioService;
  final AiPaletteService _service = AiPaletteService();
  CancelToken? _cancelToken;
  bool _isLoading = true;
  bool _isApplying = false;
  bool _applied = false;
  late bool _hasSavedAiPalette = widget.hasSavedAiPalette;
  late bool _applyToMesh;
  late bool _applyToBlended;
  String? _errorMessage;
  List<AiPaletteScheme> _schemes = const [];
  PaletteTone _activeTone = PaletteTone.bright;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _audioService = ref.read(audioServiceProvider);
    final bgType = ref.read(settingsServiceProvider).playbackBackgroundType;
    if (bgType == kPlaybackBackgroundBlendedArtwork) {
      _applyToMesh = false;
      _applyToBlended = true;
    } else if (bgType == 1 || bgType == 4) {
      _applyToMesh = true;
      _applyToBlended = false;
    } else {
      _applyToMesh = true;
      _applyToBlended = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchSuggestions();
    });
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    if (!_applied) {
      final audioService = _audioService;
      final songPath = widget.song.path;
      final originalColors = widget.originalColors;
      Future<void>.microtask(() {
        if (audioService.currentMusic?.path == songPath) {
          audioService.previewThemeColors(originalColors);
        }
      });
    }
    super.dispose();
  }

  List<SavedMeshPaletteScheme> _toSavedMeshSchemes(
    List<AiPaletteScheme> schemes,
  ) {
    return schemes
        .map(
          (s) => SavedMeshPaletteScheme(
            name: s.name,
            description: s.description,
            colors: List<Color>.unmodifiable(
              s.meshColors.take(4).map((c) => c.withAlpha(255)),
            ),
            tone: s.tone,
            isPrimary: s.isPrimary,
          ),
        )
        .toList(growable: false);
  }

  List<SavedBlendedPaletteScheme> _toSavedBlendedSchemes(
    List<AiPaletteScheme> schemes,
  ) {
    return schemes
        .map(
          (s) => SavedBlendedPaletteScheme(
            name: s.name,
            description: s.description,
            colors: BlendedPaletteColors(
              landscapeNear: s.blendedLandscapeNear,
              landscapeFar: s.blendedLandscapeFar,
              portraitNear: s.blendedPortraitNear,
              portraitFar: s.blendedPortraitFar,
            ),
            tone: s.tone,
            isPrimary: s.isPrimary,
          ),
        )
        .toList(growable: false);
  }

  Future<void> _fetchSuggestions() async {
    _cancelToken?.cancel();
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final settings = ref.read(settingsServiceProvider);
    final selection = settings.palettePrimaryModel;
    final localeCode = Localizations.localeOf(context).languageCode;
    final currentMeshColors = ThemeColorHelper.resolveMeshColors(
      widget.originalColors,
    );

    try {
      final schemes = await _service.suggestPalettes(
        coverBytes: widget.coverBytes,
        selection: selection,
        settings: settings,
        cancelToken: cancelToken,
        context: AiPaletteRequestContext(
          songTitle: widget.song.title,
          artist: widget.song.artist,
          album: widget.song.album,
          rightEdgeColor: widget.edgeSample?.rightEdgeColor,
          bottomEdgeColor: widget.edgeSample?.bottomEdgeColor,
          currentMeshColors: currentMeshColors,
          languageCode: localeCode,
        ),
      );
      if (!mounted || cancelToken.isCancelled) return;
      setState(() {
        _isLoading = false;
        _schemes = schemes;
        _activeTone = schemes.first.tone;
        _selectedIndex = 0;
      });
      _previewScheme(0);
      if (widget.autoSaveOnGenerate) {
        final audioService = ref.read(audioServiceProvider);
        try {
          final saved = await audioService.saveAiPaletteSchemesForSong(
            songPath: widget.song.path,
            artworkBytes: widget.coverBytes,
            aiMeshSchemes: _toSavedMeshSchemes(schemes),
            aiBlendedSchemes: _toSavedBlendedSchemes(schemes),
          );
          if (saved && mounted) {
            setState(() {
              _hasSavedAiPalette = true;
            });
          }
        } catch (e) {
          debugPrint('[AiPaletteSuggestionDialog] Auto-save failed: $e');
        }
      }
    } catch (e) {
      if (!mounted || cancelToken.isCancelled) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e is AiPaletteException ? e.message : e.toString();
      });
    }
  }

  void _previewScheme(int index) {
    if (index < 0 || index >= _schemes.length) return;
    final audioService = ref.read(audioServiceProvider);
    if (audioService.currentMusic?.path != widget.song.path) return;
    final scheme = _schemes[index];
    final merged = Map<String, Color>.from(widget.originalColors);
    if (_applyToMesh) {
      if (!merged.containsKey(ThemeColorHelper.algoMesh1Key) &&
          widget.originalColors['mesh1'] != null) {
        merged[ThemeColorHelper.algoMesh1Key] = widget.originalColors['mesh1']!;
      }
      if (!merged.containsKey(ThemeColorHelper.algoMesh2Key) &&
          widget.originalColors['mesh2'] != null) {
        merged[ThemeColorHelper.algoMesh2Key] = widget.originalColors['mesh2']!;
      }
      merged['mesh1'] = scheme.meshColors[0].withAlpha(255);
      merged['mesh2'] = scheme.meshColors[1].withAlpha(255);
      merged['mesh3'] = scheme.meshColors[2].withAlpha(255);
      merged['mesh4'] = scheme.meshColors[3].withAlpha(255);
    }
    if (_applyToBlended) {
      merged[ThemeColorHelper.blendedLandscapeNearKey] =
          scheme.blendedLandscapeNear.withAlpha(255);
      merged[ThemeColorHelper.blendedLandscapeFarKey] =
          scheme.blendedLandscapeFar.withAlpha(255);
      merged[ThemeColorHelper.blendedPortraitNearKey] =
          scheme.blendedPortraitNear.withAlpha(255);
      merged[ThemeColorHelper.blendedPortraitFarKey] =
          scheme.blendedPortraitFar.withAlpha(255);
    }
    audioService.previewThemeColors(merged);
  }

  Future<void> _applySelected() async {
    if (_schemes.isEmpty || _isApplying || (!_applyToMesh && !_applyToBlended)) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isApplying = true;
    });

    try {
      final audioService = ref.read(audioServiceProvider);
      final meshSchemes = _applyToMesh ? _toSavedMeshSchemes(_schemes) : null;
      final blendedSchemes = _applyToBlended
          ? _toSavedBlendedSchemes(_schemes)
          : null;

      final ok = await audioService.applyAiPaletteToSong(
        songPath: widget.song.path,
        artworkBytes: widget.coverBytes,
        aiMeshSchemes: meshSchemes,
        selectedMeshIndex: _selectedIndex,
        aiBlendedSchemes: blendedSchemes,
        selectedBlendedIndex: _selectedIndex,
        applyMesh: _applyToMesh,
        applyBlended: _applyToBlended,
      );
      _applied = ok;
      if (!mounted) return;
      if (ok) {
        Navigator.of(context).pop(false);
        AppSnackBar.show(
          context,
          ref,
          SnackBar(content: Text(l10n.aiPaletteAppliedSuccess)),
        );
      } else {
        setState(() {
          _isApplying = false;
        });
        AppSnackBar.show(
          context,
          ref,
          SnackBar(content: Text(l10n.aiPaletteNoCover)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isApplying = false;
      });
      AppSnackBar.show(
        context,
        ref,
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final settings = ref.read(settingsServiceProvider);
    final modelLabel = settings.palettePrimaryModel.modelId.trim();

    return AlertDialog(
      backgroundColor: AppSurfacePalette.elevatedSurface(colorScheme),
      title: Row(
        children: [
          Icon(
            AppIcons.pick(AppIcons.palette, Icons.palette_outlined),
            size: 20,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.aiPaletteSuggestionTitle,
                  style: theme.textTheme.titleMedium,
                ),
                if (modelLabel.isNotEmpty)
                  Text(
                    modelLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: _isLoading
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        l10n.aiPaletteGenerating,
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : _errorMessage != null
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AppIcons.pick(
                          AppIcons.warning,
                          Icons.error_outline_rounded,
                        ),
                        size: 36,
                        color: colorScheme.error,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.aiPaletteGenerateFailed,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _errorMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.tonalIcon(
                        onPressed: _fetchSuggestions,
                        icon: Icon(
                          AppIcons.pick(
                            AppIcons.refresh,
                            Icons.refresh_rounded,
                          ),
                          size: 16,
                        ),
                        label: Text(l10n.retry),
                      ),
                    ],
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.aiPalettePreviewHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...() {
                      final darkIndices = <int>[
                        for (var i = 0; i < _schemes.length; i++)
                          if (_schemes[i].tone == PaletteTone.dark) i,
                      ];
                      final brightIndices = <int>[
                        for (var i = 0; i < _schemes.length; i++)
                          if (_schemes[i].tone == PaletteTone.bright) i,
                      ];
                      final hasBothTones =
                          darkIndices.isNotEmpty && brightIndices.isNotEmpty;
                      final visibleIndices = hasBothTones
                          ? (_activeTone == PaletteTone.bright
                                ? brightIndices
                                : darkIndices)
                          : List<int>.generate(_schemes.length, (i) => i);

                      return <Widget>[
                        if (hasBothTones) ...[
                          SegmentedButton<PaletteTone>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: PaletteTone.bright,
                                label: Text(
                                  '${l10n.aiPaletteToneBright} (${brightIndices.length})',
                                ),
                              ),
                              ButtonSegment(
                                value: PaletteTone.dark,
                                label: Text(
                                  '${l10n.aiPaletteToneDark} (${darkIndices.length})',
                                ),
                              ),
                            ],
                            selected: {_activeTone},
                            onSelectionChanged: (selection) {
                              if (selection.isEmpty) return;
                              final nextTone = selection.first;
                              final nextIndices = nextTone == PaletteTone.bright
                                  ? brightIndices
                                  : darkIndices;
                              final nextSelected = nextIndices.first;
                              setState(() {
                                _activeTone = nextTone;
                                _selectedIndex = nextSelected;
                              });
                              _previewScheme(nextSelected);
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                        for (var v = 0; v < visibleIndices.length; v++) ...[
                          Builder(
                            builder: (context) {
                              final i = visibleIndices[v];
                              return _PaletteSchemeCard(
                                scheme: _schemes[i],
                                selected: i == _selectedIndex,
                                rightEdgeColor:
                                    widget.edgeSample?.rightEdgeColor,
                                bottomEdgeColor:
                                    widget.edgeSample?.bottomEdgeColor,
                                onTap: () {
                                  setState(() {
                                    _selectedIndex = i;
                                  });
                                  _previewScheme(i);
                                },
                              );
                            },
                          ),
                          if (v != visibleIndices.length - 1)
                            const SizedBox(height: 10),
                        ],
                      ];
                    }(),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            l10n.aiPaletteApplyScopeLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          _ScopeCheckboxChip(
                            label: l10n.aiPaletteScopeMesh,
                            value: _applyToMesh,
                            onChanged: (value) {
                              setState(() {
                                _applyToMesh = value;
                              });
                              _previewScheme(_selectedIndex);
                            },
                          ),
                          _ScopeCheckboxChip(
                            label: l10n.aiPaletteScopeBlended,
                            value: _applyToBlended,
                            onChanged: (value) {
                              setState(() {
                                _applyToBlended = value;
                              });
                              _previewScheme(_selectedIndex);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        if (_hasSavedAiPalette)
          TextButton.icon(
            onPressed: _isApplying
                ? null
                : () => Navigator.of(context).pop(true),
            icon: Icon(
              AppIcons.pick(AppIcons.sliders, Icons.tune_rounded),
              size: 16,
            ),
            label: Text(l10n.aiPaletteSchemePanelAction),
          )
        else
          const SizedBox.shrink(),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!_isLoading && _schemes.isNotEmpty)
              TextButton.icon(
                onPressed: _isApplying ? null : _fetchSuggestions,
                icon: Icon(
                  AppIcons.pick(AppIcons.refresh, Icons.refresh_rounded),
                  size: 16,
                ),
                label: Text(l10n.aiPaletteRegenerate),
              ),
            TextButton(
              onPressed: _isApplying
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            if (!_isLoading && _schemes.isNotEmpty)
              FilledButton(
                onPressed: (_isApplying || (!_applyToMesh && !_applyToBlended))
                    ? null
                    : _applySelected,
                child: _isApplying
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.aiPaletteApply),
              ),
          ],
        ),
      ],
    );
  }
}

class _PaletteSchemeCard extends StatelessWidget {
  const _PaletteSchemeCard({
    required this.scheme,
    required this.selected,
    required this.rightEdgeColor,
    required this.bottomEdgeColor,
    required this.onTap,
  });

  final AiPaletteScheme scheme;
  final bool selected;
  final Color? rightEdgeColor;
  final Color? bottomEdgeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: selected
          ? colorScheme.primaryContainer.withValues(alpha: 0.32)
          : colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant.withValues(alpha: 0.5),
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 18,
                    color: selected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            scheme.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _SchemePriorityBadge(
                          label: scheme.isPrimary
                              ? l10n.aiPalettePrimaryBadge
                              : l10n.aiPaletteAlternativeBadge,
                          isPrimary: scheme.isPrimary,
                        ),
                      ],
                    ),
                  ),
                  for (final color in scheme.meshColors) ...[
                    const SizedBox(width: 4),
                    Tooltip(
                      message: AiPaletteService.colorToHex(color),
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (scheme.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 26),
                  child: Text(
                    scheme.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              // Mesh 4 色渐变预览条
              _GradientPreviewBar(
                label: l10n.aiPaletteMeshLabel,
                colors: scheme.meshColors,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _GradientPreviewBar(
                      label: l10n.aiPaletteBlendedLandscapeLabel,
                      colors: [
                        ?rightEdgeColor,
                        BlendedArtworkPalette.clampLuminanceMax(
                          scheme.blendedLandscapeNear,
                          BlendedArtworkPalette.aiCustomMaxLuminance,
                        ),
                        BlendedArtworkPalette.clampLuminanceMax(
                          scheme.blendedLandscapeFar,
                          BlendedArtworkPalette.aiCustomMaxLuminance,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _GradientPreviewBar(
                      label: l10n.aiPaletteBlendedPortraitLabel,
                      colors: [
                        ?bottomEdgeColor,
                        BlendedArtworkPalette.clampLuminanceMax(
                          scheme.blendedPortraitNear,
                          BlendedArtworkPalette.aiCustomMaxLuminance,
                        ),
                        BlendedArtworkPalette.clampLuminanceMax(
                          scheme.blendedPortraitFar,
                          BlendedArtworkPalette.aiCustomMaxLuminance,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SchemePriorityBadge extends StatelessWidget {
  const _SchemePriorityBadge({
    required this.label,
    required this.isPrimary,
  });

  final String label;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isPrimary
            ? colorScheme.primaryContainer.withValues(alpha: 0.9)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: isPrimary
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurfaceVariant,
          fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
          height: 1.1,
        ),
      ),
    );
  }
}

class _ScopeCheckboxChip extends StatelessWidget {
  const _ScopeCheckboxChip({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 22,
              width: 22,
              child: Checkbox(
                value: value,
                onChanged: (next) => onChanged(next ?? false),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientPreviewBar extends StatelessWidget {
  const _GradientPreviewBar({
    required this.label,
    required this.colors,
  });

  final String label;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        Container(
          height: 18,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: LinearGradient(
              colors: colors.length >= 2
                  ? colors
                  : [colors.first, colors.first],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.14),
              width: 0.6,
            ),
          ),
        ),
      ],
    );
  }
}
