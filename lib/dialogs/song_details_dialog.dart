import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_core/audio_core.dart';
import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/widgets/song_thumbnail.dart';
import 'package:vynody/l10n/app_localizations.dart';
import '../widgets/app_bottom_sheet.dart';

import 'package:vynody/utils/app_icons.dart';
Future<void> showSongDetailsDialog(BuildContext context, MusicFile song) async {
  await showAppAdaptiveModal<void>(
    context: context,
    useRootNavigator: true,
    builder: (dialogContext) {
      return _SongDetailsDialog(song: song);
    },
  );
}

class _SongDetailsDialog extends ConsumerStatefulWidget {
  const _SongDetailsDialog({required this.song});

  final MusicFile song;

  @override
  ConsumerState<_SongDetailsDialog> createState() => _SongDetailsDialogState();
}

class _SongDetailsDialogState extends ConsumerState<_SongDetailsDialog> {
  late final Future<AudioDetails> _detailsFuture;

  @override
  void initState() {
    super.initState();
    final audioService = ref.read(audioServiceProvider);
    _detailsFuture = _loadDetails(audioService);
  }

  Future<AudioDetails> _loadDetails(AudioService audioService) async {
    try {
      final details = await audioService.getAudioDetails(
        path: widget.song.path,
        fallbackMediaUri: widget.song.name,
      );
      var formatName = details.formatName.trim();
      var codecName = details.codecName.trim();
      if (formatName.toLowerCase() == 'cache' || formatName.toLowerCase() == 'tmp') {
        formatName = '';
      }
      if (codecName.toLowerCase() == 'cache' || codecName.toLowerCase() == 'tmp') {
        codecName = '';
      }

      if (formatName.isEmpty || codecName.isEmpty) {
        var ext = p.extension(widget.song.name).replaceAll('.', '').toLowerCase();
        if (ext.contains('?')) ext = ext.split('?').first;
        if (ext == 'cache' || ext == 'tmp') ext = '';
        if (ext.isNotEmpty) {
          if (formatName.isEmpty) {
            formatName = (ext == 'mpeg') ? 'mp3' : (ext == 'mp4' ? 'm4a' : ext);
          }
          if (codecName.isEmpty) {
            if (ext == 'mp3' || ext == 'mpeg') {
              codecName = 'mp3';
            } else if (ext == 'm4a' || ext == 'mp4') {
              codecName = 'aac';
            } else {
              codecName = ext;
            }
          }
        }
      }

      return details.copyWith(
        formatName: formatName,
        codecName: codecName,
      );
    } catch (_) {
      // Gracefully construct fallback audio details from existing MusicFile metadata
      var ext = p.extension(widget.song.path).replaceAll('.', '').toLowerCase();
      if (ext.contains('?')) ext = ext.split('?').first;
      if (ext.isEmpty || ext == 'cache' || ext == 'tmp') {
        ext = p.extension(widget.song.name).replaceAll('.', '').toLowerCase();
        if (ext.contains('?')) ext = ext.split('?').first;
      }
      if (ext == 'cache' || ext == 'tmp') ext = '';

      final formatName = (ext == 'mpeg') ? 'mp3' : (ext == 'mp4' ? 'm4a' : (ext.isNotEmpty ? ext : ''));
      String codecName = formatName;
      if (formatName == 'mp3' || formatName == 'mpeg') {
        codecName = 'mp3';
      } else if (formatName == 'm4a' || formatName == 'mp4') {
        codecName = 'aac';
      }

      final duration = widget.song.durationMillis != null && widget.song.durationMillis! > 0
          ? Duration(milliseconds: widget.song.durationMillis!)
          : Duration.zero;

      int fileSize = 0;
      try {
        final stat = await ScopedFileAccess.stat(widget.song.path);
        if (stat != null && stat.exists && !stat.isDirectory) {
          fileSize = stat.size;
        }
      } catch (_) {}

      return AudioDetails(
        formatName: formatName,
        codecName: codecName,
        duration: duration,
        bitrate: 0,
        sampleRate: 0,
        channels: 0,
        bitrateMode: '',
        fileSize: fileSize,
      );
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes <= 0) return '—';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(2)} ${suffixes[i]}';
  }

  String _formatDuration(Duration duration) {
    if (duration <= Duration.zero) return '—';
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  String _formatChannels(int channels, AppLocalizations l10n) {
    if (channels <= 0) return '—';
    if (channels == 1) {
      return l10n.detailMono;
    } else if (channels == 2) {
      return l10n.detailStereo;
    }
    return l10n.detailChannelsCount(channels);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return AppAdaptiveSheet(
      title: l10n.songProperties,
      sheetMaxWidth: 720,
      dialogMaxWidth: 560,
      dialogHeight: 560,
      expandHeight: true,
      child: FutureBuilder<AudioDetails>(
        future: _detailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final details = snapshot.data;
          if (details == null) {
            return Center(
              child: Text(
                l10n.noPropertiesAvailable,
              ),
            );
          }

          final isRemote = RemoteMediaResolver.isRemoteUri(widget.song.path);
          final isUncachedCloud = isRemote && details.bitrate == 0 && details.sampleRate == 0;

          final rows = [
            _DetailRow(
              label: l10n.detailFilePath,
              value: widget.song.path,
              selectable: true,
            ),
            _DetailRow(
              label: l10n.detailFormat,
              value: details.formatName.isNotEmpty ? details.formatName.toUpperCase() : '—',
            ),
            _DetailRow(
              label: l10n.detailCodec,
              value: details.codecName.isNotEmpty ? details.codecName.toUpperCase() : '—',
            ),
            _DetailRow(
              label: l10n.detailDuration,
              value: details.duration > Duration.zero ? _formatDuration(details.duration) : '—',
            ),
            _DetailRow(
              label: l10n.detailFileSize,
              value: details.fileSize > 0 ? _formatFileSize(details.fileSize) : '—',
            ),
            _DetailRow(
              label: l10n.detailBitrate,
              value: details.bitrate > 0 ? '${(details.bitrate / 1000).round()} kbps' : '—',
            ),
            _DetailRow(
              label: l10n.detailSampleRate,
              value: details.sampleRate > 0 ? '${details.sampleRate} Hz' : '—',
            ),
            _DetailRow(
              label: l10n.detailChannels,
              value: details.channels > 0 ? _formatChannels(details.channels, l10n) : '—',
            ),
            if (details.bitDepth != null && details.bitDepth! > 0)
              _DetailRow(
                label: l10n.detailBitDepth,
                value: '${details.bitDepth} bit',
              ),
            if (() {
              final ratingService = ref.watch(songRatingServiceProvider);
              final fileRating = ratingService.getFileRating(widget.song.path) ?? widget.song.fileRating;
              return fileRating != null && fileRating > 0;
            }())
              _DetailRow(
                label: '${l10n.sortRating} (${l10n.tags})',
                value: '${ref.watch(songRatingServiceProvider).getFileRating(widget.song.path) ?? widget.song.fileRating} ★',
              ),
            if (() {
              final userRating = ref.watch(songRatingServiceProvider).getUserRating(widget.song.path);
              return userRating != null && userRating > 0;
            }())
              _DetailRow(
                label: '${l10n.sortRating} (App)',
                value: '${ref.watch(songRatingServiceProvider).getUserRating(widget.song.path)} ★',
              ),
          ];

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Song info header card
                Row(
                  children: [
                    SongThumbnail.fromSong(
                      widget.song,
                      size: 64,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.song.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.song.artist ?? l10n.unknownArtist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.song.album ?? l10n.unknownAlbum,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                // Attributes table
                ...rows,
                if (isUncachedCloud) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          AppIcons.pick(AppIcons.info, Icons.info_outline_rounded),
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.remoteAudioNotCachedHint,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.selectable = false,
  });

  final String label;
  final String value;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: selectable
                ? SelectableText(
                    value,
                    style: theme.textTheme.bodyMedium,
                  )
                : Text(
                    value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
