import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pasteboard/pasteboard.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:super_clipboard/super_clipboard.dart';
import 'package:vynody/dialogs/ai_palette_suggestion_dialog.dart';
import 'package:vynody/dialogs/palette_scheme_picker_dialog.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/metadata/artwork_resolver.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/metadata/video_cover_service.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/app_snack_bar.dart';
import 'package:vynody/utils/artwork_export_helper.dart';
import 'package:vynody/utils/file_selector_helper.dart';
import 'package:vynody/widgets/cover_carousel.dart';
import 'package:vynody/widgets/app_context_menu.dart';
import 'package:vynody/widgets/playback_ui_tuning.dart';
import '../../l10n/app_localizations.dart';

class PlaybackAlbumArt extends ConsumerWidget {
  static Future<bool> _writeCoverToClipboard(Uint8List bytes) async {
    if (!Platform.isLinux) {
      await Pasteboard.writeImage(bytes);
      return true;
    }

    final clipboard = SystemClipboard.instance;
    if (clipboard == null) {
      return false;
    }

    final item = DataWriterItem();
    final ext = ArtworkExportHelper.detectImageExtension(bytes);
    final format = switch (ext) {
      'png' => Formats.png,
      'webp' => Formats.webp,
      _ => Formats.jpeg,
    };
    item.add(format(bytes));
    await clipboard.write([item]);
    return true;
  }

  static Future<bool> _writeVideoCoverFileToClipboard(
    String videoCoverPath,
  ) async {
    final clipboard = SystemClipboard.instance;
    if (clipboard == null) {
      return false;
    }

    final item = DataWriterItem();
    item.add(Formats.fileUri(Uri.file(videoCoverPath)));
    await clipboard.write([item]);
    return true;
  }

  final double currentSize;
  final double? cacheWidthSize;
  final Rect? endRect;
  final bool isLandscape;
  final bool isNext;
  final bool enableVideoCover;
  final VoidCallback? onCoverTap;
  final void Function(Uint8List? artworkBytes, String? sourcePath)?
      onCarouselAnimationComplete;

  const PlaybackAlbumArt({
    super.key,
    required this.currentSize,
    this.cacheWidthSize,
    this.endRect,
    this.isLandscape = false,
    this.isNext = true,
    this.enableVideoCover = true,
    this.onCoverTap,
    this.onCarouselAnimationComplete,
  });

  Future<void> _showCoverContextMenu(
    BuildContext context,
    WidgetRef ref,
    Offset globalPosition,
    MusicFile? currentMusic,
  ) async {
    if (currentMusic == null) return;

    final l10n = AppLocalizations.of(context)!;
    final audioService = ref.read(audioServiceProvider);
    final bytes =
        currentMusic.artworkBytes ??
        audioService.getCachedArtwork(currentMusic.path);
    final String? path = currentMusic.artworkPath ?? currentMusic.thumbnailPath;
    final rawVideoCoverPath =
        currentMusic.videoCoverPath ??
        ref
            .read(scannerServiceProvider)
            .metadataMap[currentMusic.path]
            ?.videoCoverPath;
    final String? videoCoverPath =
        rawVideoCoverPath != null && rawVideoCoverPath.isNotEmpty
            ? ScannerPathUtils.resolveIosSandboxPath(rawVideoCoverPath)
            : null;
    final bool hasVideoCover =
        videoCoverPath != null && File(videoCoverPath).existsSync();
    final bool hasStaticCover =
        (bytes != null && bytes.isNotEmpty) ||
        (path != null && File(path).existsSync());
    final bool copyVideoCoverAsFile =
        !Platform.isAndroid && !Platform.isIOS && hasVideoCover;
    final bool hasCopyableCover = copyVideoCoverAsFile || hasStaticCover;
    final int backgroundType =
        ref.read(settingsServiceProvider).playbackBackgroundType;
    final bool showPaletteActions =
        supportsPlaybackPaletteSchemes(backgroundType);

    final selected = await AppContextMenu.show<String>(
      context: context,
      position: globalPosition,
      items: [
        buildContextMenuItem<String>(
          value: 'copy_cover',
          enabled: hasCopyableCover,
          label: l10n.copyCover,
          icon: AppIcons.pick(AppIcons.image, Icons.image_outlined),
          context: context,
        ),
        buildContextMenuItem<String>(
          value: 'import_cover',
          enabled: true,
          label: l10n.importArtwork,
          icon: AppIcons.pick(AppIcons.folder, Icons.add_photo_alternate_outlined),
          context: context,
        ),
        buildContextMenuItem<String>(
          value: 'export_cover',
          enabled: hasStaticCover,
          label: l10n.exportArtwork,
          icon: AppIcons.pick(AppIcons.download, Icons.file_download_outlined),
          context: context,
        ),
        if (showPaletteActions) ...[
          if (AppFeatures.enableAi &&
              ref.read(settingsServiceProvider).aiPaletteEnabled)
            buildContextMenuItem<String>(
              value: 'ai_palette',
              enabled: hasStaticCover,
              label: l10n.aiPaletteMenuAction,
              icon: AppIcons.pick(AppIcons.palette, Icons.palette_outlined),
              context: context,
            ),
          buildContextMenuItem<String>(
            value: 'palette_schemes',
            enabled: true,
            label: l10n.aiPaletteSchemePanelAction,
            icon: AppIcons.pick(AppIcons.sliders, Icons.tune_rounded),
            context: context,
          ),
        ],
      ],
    );

    if (!context.mounted || selected == null) return;

    if (selected == 'copy_cover') {
      try {
        final bool copied;
        if (copyVideoCoverAsFile) {
          copied = await _writeVideoCoverFileToClipboard(videoCoverPath);
        } else {
          final resolvedBytes = await ArtworkExportHelper.resolveCoverBytes(
            bytes: bytes,
            filePath: path,
          );
          copied = resolvedBytes != null
              ? await _writeCoverToClipboard(resolvedBytes)
              : false;
        }
        if (context.mounted) {
          AppSnackBar.show(
            context,
            ref,
            SnackBar(
              content: Text(
                copied ? l10n.copyCoverSuccess : l10n.copyCoverFailed,
              ),
            ),
          );
        }
      } catch (e) {
        debugPrint('Failed to copy cover to clipboard: $e');
        if (context.mounted) {
          AppSnackBar.show(
            context,
            ref,
            SnackBar(content: Text(l10n.copyCoverFailed)),
          );
        }
      }
    } else if (selected == 'import_cover') {
      try {
        final pickedPath = await FileSelectorHelper.pickFile(
          label: 'Images / Video',
          extensions: const ['jpg', 'jpeg', 'png', 'webp', 'bmp', 'mp4'],
          fileType: FileType.custom,
        );
        if (pickedPath == null || !context.mounted) return;

        if (VideoCoverService.isVideoCoverPath(pickedPath)) {
          final importResult = await VideoCoverService.importVideoCoverForSong(
            songPath: currentMusic.path,
            sourceVideoPath: pickedPath,
          );
          final updatedMeta =
              await MetadataDatabase().getSongMetadata(currentMusic.path);
          if (updatedMeta != null) {
            await audioService.applyUpdatedSongMetadata(
              updatedMeta,
              artworkBytes:
                  importResult.firstFrameBytes ?? currentMusic.artworkBytes,
            );
            ref.read(scannerServiceProvider).updateMetadataForPath(
                  updatedMeta,
                  artworkBytes:
                      importResult.firstFrameBytes ?? currentMusic.artworkBytes,
                );
          }
          if (context.mounted) {
            AppSnackBar.show(
              context,
              ref,
              SnackBar(content: Text(l10n.importArtworkSuccess)),
            );
          }
        } else {
          final imgBytes = await ScopedFileAccess.readBytes(pickedPath);
          if (imgBytes.isEmpty) {
            if (context.mounted) {
              AppSnackBar.show(
                context,
                ref,
                SnackBar(content: Text(l10n.importArtworkFailed)),
              );
            }
            return;
          }
          final info = await MetadataHelper.saveArtworkAndThumbnail(
            currentMusic.path,
            imgBytes,
            saveLarge: true,
          );
          final newArtPath = info?['artworkPath'] as String?;
          final newThumbPath = info?['thumbnailPath'] as String?;
          final newWidth = info?['width'] as int?;
          final newHeight = info?['height'] as int?;
          final newThemeColorsBlob = info?['themeColorsBlob'] as Uint8List?;
          final db = MetadataDatabase();
          final existing = await db.getSongMetadata(currentMusic.path);
          if (existing != null) {
            final oldVideo = existing.videoCoverPath;
            final oldArtwork = existing.artworkPath;
            final updatedMeta = existing.copyWith(
              artworkPath: newArtPath ?? existing.artworkPath,
              thumbnailPath: newThumbPath ?? existing.thumbnailPath,
              artworkWidth: newWidth ?? existing.artworkWidth,
              artworkHeight: newHeight ?? existing.artworkHeight,
              themeColorsBlob: newThemeColorsBlob ?? existing.themeColorsBlob,
              artworkSource: ArtworkSource.userCustom,
              artworkUpdatedAt: DateTime.now().millisecondsSinceEpoch,
              videoCoverPath: null,
              hasArtwork: true,
              isAppModified: true,
            );
            await db.insertOrUpdateSong(updatedMeta);
            ref.read(scannerServiceProvider).updateMetadataForPath(
                  updatedMeta,
                  artworkBytes: imgBytes,
                );
            if (oldArtwork != null &&
                oldArtwork.isNotEmpty &&
                newArtPath != null &&
                oldArtwork != newArtPath) {
              await MetadataHelper.deleteArtworkFileIfUnreferenced(
                oldArtwork,
                excludingSongPath: currentMusic.path,
              );
            }
            if (oldVideo != null && oldVideo.isNotEmpty) {
              await VideoCoverService.deleteIfUnreferenced(oldVideo);
            }
          }
          ArtworkResolver.invalidateCacheForPath(currentMusic.path);
          if (newThumbPath != null && newThumbPath.isNotEmpty) {
            ArtworkResolver.recordCachedThumbnail(
              currentMusic.path,
              newThumbPath,
            );
          }
          final latestMeta =
              await db.getSongMetadata(currentMusic.path);
          if (latestMeta != null) {
            await audioService.applyUpdatedSongMetadata(
              latestMeta,
              artworkBytes: imgBytes,
            );
          }
          if (context.mounted) {
            AppSnackBar.show(
              context,
              ref,
              SnackBar(content: Text(l10n.importArtworkSuccess)),
            );
          }
        }
      } catch (e) {
        debugPrint('Failed to import cover: $e');
        if (context.mounted) {
          AppSnackBar.show(
            context,
            ref,
            SnackBar(content: Text(l10n.importArtworkFailed)),
          );
        }
      }
    } else if (selected == 'export_cover') {
      try {
        final resolvedBytes = await ArtworkExportHelper.resolveCoverBytes(
          bytes: bytes,
          filePath: path,
        );
        if (resolvedBytes == null) {
          if (context.mounted) {
            AppSnackBar.show(
              context,
              ref,
              SnackBar(content: Text(l10n.exportArtworkFailed)),
            );
          }
          return;
        }
        final title = currentMusic.title?.trim().isNotEmpty == true
            ? currentMusic.title!.trim()
            : currentMusic.displayName;
        final artist = currentMusic.artist?.trim();
        final savedPath = await ArtworkExportHelper.exportCoverBytes(
          bytes: resolvedBytes,
          artist: artist,
          title: title,
        );
        if (savedPath != null && context.mounted) {
          AppSnackBar.show(
            context,
            ref,
            SnackBar(content: Text(l10n.exportArtworkSuccess)),
          );
        }
      } catch (e) {
        debugPrint('Failed to export cover to file: $e');
        if (context.mounted) {
          AppSnackBar.show(
            context,
            ref,
            SnackBar(content: Text(l10n.exportArtworkFailed)),
          );
        }
      }
    } else if (selected == 'ai_palette') {
      await showAiPaletteSuggestionDialog(
        context,
        ref,
        currentMusic,
        isLandscape: isLandscape,
      );
    } else if (selected == 'palette_schemes') {
      await showPaletteSchemePickerDialog(
        context,
        ref,
        currentMusic,
        isLandscape: isLandscape,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlist = ref.watch(audioPlaybackQueueProvider);
    final currentIndex = ref.watch(audioCurrentIndexProvider);
    final currentMusic = ref.watch(audioCurrentMusicProvider);
    final bool hasQueueItem =
        playlist.isNotEmpty && currentIndex >= 0 && currentIndex < playlist.length;
    final List<MusicFile> effectivePlaylist = hasQueueItem
        ? playlist
        : (currentMusic != null ? <MusicFile>[currentMusic] : const <MusicFile>[]);
    final int effectiveIndex = hasQueueItem ? currentIndex : 0;

    if (effectivePlaylist.isEmpty) {
      return Center(
        child: Container(
          width: currentSize * 0.8,
          height: currentSize * 0.8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              PlaybackArtworkTuning.coverBorderRadius(currentSize),
            ),
            color: Colors.black87,
            boxShadow: PlaybackArtworkTuning.coverBoxShadows(
              displaySize: currentSize,
            ),
          ),
          child: Icon(
            AppIcons.pick(AppIcons.song, Icons.music_note),
            size: 80,
            color: Colors.white54,
          ),
        ),
      );
    }

    final cover = Material(
      type: MaterialType.transparency,
      child: ExcludeSemantics(
        child: CoverCarousel(
          playlist: effectivePlaylist,
          currentIndex: effectiveIndex,
          audioService: ref.read(audioServiceProvider),
          isLandscape: isLandscape,
          isNext: isNext,
          displaySize: currentSize,
          cacheWidthSize: cacheWidthSize,
          endRect: endRect,
          enableVideoCover: enableVideoCover,
          onPageChanged: (page) {
            final audio = ref.read(audioServiceProvider);
            if (hasQueueItem &&
                page >= 0 &&
                page < playlist.length &&
                page != currentIndex) {
              audio.playAtIndex(page);
            }
          },
          onAnimationComplete: onCarouselAnimationComplete,
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onCoverTap,
      onSecondaryTapDown: (details) {
        _showCoverContextMenu(
          context,
          ref,
          details.globalPosition,
          currentMusic,
        );
      },
      onLongPressStart: (details) {
        _showCoverContextMenu(
          context,
          ref,
          details.globalPosition,
          currentMusic,
        );
      },
      child: cover,
    );
  }
}
