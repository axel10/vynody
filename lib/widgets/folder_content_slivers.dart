import 'dart:async';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/models/music_folder.dart';
import 'package:vynody/player/scanner/scanner_service.dart';
import 'package:vynody/utils/drop_data_utils.dart';
import 'drag/drag_cover.dart';
import 'drag/drag_payload.dart';
import 'drag/drag_preview_card.dart';
import 'folder_layout_utils.dart';
import 'folder_zoom_item.dart';
import 'song_zoom_item.dart';
import 'zoom_reorder_ui.dart';

import 'package:vynody/utils/app_icons.dart';
/// Renders an empty search results placeholder sliver.
class FolderEmptySearchResultsSliver extends StatelessWidget {
  final String message;
  final bool isSearching;

  const FolderEmptySearchResultsSliver({
    super.key,
    required this.message,
    this.isSearching = false,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 64.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSearching)
                const SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(strokeWidth: 3),
                )
              else
                Icon(
                  AppIcons.pick(AppIcons.search, Icons.search_off_rounded),
                  size: 64,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withValues(alpha: 0.5),
                ),
              const SizedBox(height: 16),
              Text(
                message,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant
                          .withValues(alpha: 0.7),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Renders a section header divider sliver for songs count.
class FolderSectionHeaderSliver extends StatelessWidget {
  final String title;

  const FolderSectionHeaderSliver({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant
                        .withValues(alpha: 0.7),
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Divider(
              height: 1,
              color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders subfolders in unified zoom-driven grid/list view.
class FolderSubfoldersSliver extends StatelessWidget {
  final List<MusicFolder> folders;
  final double zoomScale;
  final ScannerService scanner;
  final bool isSelectionMode;
  final Set<String> selectedFolderPaths;

  /// 多选整理态专用的重排状态机（由页面持有，缩放手势层也用同一个冻结闸）。
  /// 勾选集合直接复用 [selectedFolderPaths]，不再另起一套状态。
  final ZoomReorderController? reorderController;

  final bool isRoot;
  final bool showSystemMedia;
  final bool hasPermission;
  final String? systemMediaTitle;
  final String? systemMediaSubtitle;
  final void Function(MusicFolder) onNavigateTo;
  final void Function(MusicFolder folder, int index)? onFolderTap;
  final void Function(MusicFolder folder, int index)? onFolderLongPress;
  final void Function(String path)? onToggleFolderSelection;
  final VoidCallback? onToggleSelectionMode;
  final void Function(MusicFolder, {required bool isRoot})?
      onShowFolderBottomSheet;
  final void Function(MusicFolder, Offset position, {required bool isRoot})?
      onShowFolderContextMenu;
  final double? bottomPadding;
  final double? crossAxisExtent;

  /// 本段身份，必须与 `SliverAnimatedZoomGridDelegate.section` 一致。
  final Object? section;
  final bool showSystemMediaBadge;

  const FolderSubfoldersSliver({
    super.key,
    required this.folders,
    required this.zoomScale,
    required this.scanner,
    this.isSelectionMode = false,
    this.selectedFolderPaths = const {},
    this.reorderController,
    this.isRoot = false,
    this.showSystemMedia = false,
    this.hasPermission = true,
    this.systemMediaTitle,
    this.systemMediaSubtitle,
    required this.onNavigateTo,
    this.onFolderTap,
    this.onFolderLongPress,
    this.onToggleFolderSelection,
    this.onToggleSelectionMode,
    this.onShowFolderBottomSheet,
    this.onShowFolderContextMenu,
    this.bottomPadding,
    this.crossAxisExtent,
    this.section,
    this.showSystemMediaBadge = false,
  });

  double get _effectiveZoomScale => snapFolderZoomScale(zoomScale);

  @override
  Widget build(BuildContext context) {
    final totalItemCount = folders.length + (showSystemMedia ? 1 : 0);
    if (totalItemCount == 0) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final width = crossAxisExtent ?? MediaQuery.sizeOf(context).width;
    final paddingBottom = bottomPadding ?? (isRoot ? 160.0 : 0.0);
    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;
    final effectiveZoom = _effectiveZoomScale;

    // 根目录视图（无论多选还是普通浏览）：只要持有可重排控制器，列表档与网格档
    // 均共用同一个可重排网格，在桌面端支持鼠标直接拖拽重排与跨组件投递到队列抽屉。
    if (isRoot && reorderController != null) {
      return AdaptiveFolderZoomSectionHost(
        zoomScale: effectiveZoom,
        width: width,
        builder: (context, metrics) {
          final isGrid = metrics.isGridTarget;
          final hPad = isGrid
              ? kGridHorizontalPadding
              : folderContentHorizontalPadding(
                  isPortrait: isPortrait,
                  gridMorph: 0.0,
                );
          // ZoomReorderGeometry.from 把传入宽度直接当 contentWidth，
          // 必须扣掉外层 SliverPadding，否则卡片宽 32px、插入位判定错位；
          // 这样也正好与 delegate 的 usableWidth 对齐（originOffsetX 为 0）。
          final contentWidth = (width - hPad * 2).clamp(0.0, double.infinity);

          final systemFolder = scanner.systemMediaFolder ??
              MusicFolder(path: 'system', name: systemMediaTitle ?? '');
          final items = <MusicFolder>[
            if (showSystemMedia) systemFolder,
            ...folders,
          ];
          final lockedIndices =
              showSystemMedia ? const <int>{0} : const <int>{};
          final selectedIndices = <int>{
            for (var i = 0; i < items.length; i++)
              if (!lockedIndices.contains(i) &&
                  selectedFolderPaths.contains(items[i].path))
                i,
          };

          return SliverPadding(
            padding: EdgeInsets.only(
              top: isGrid ? 8.0 : (isRoot ? 0.0 : 8.0),
              bottom: paddingBottom,
              left: hPad,
              right: hPad,
            ),
            sliver: ZoomReorderableSliverGrid(
              metrics: metrics,
              width: contentWidth,
              itemCount: items.length,
              itemKeyBuilder: (index) => ValueKey<String>(items[index].path),
              section: section,
              controller: reorderController,
              selectedIndices: selectedIndices,
              lockedIndices: lockedIndices,
              minInsertIndex: showSystemMedia ? 1 : 0,
              showHandles: isSelectionMode,
              handleChild: buildFolderReorderHandle(context),
              previewBuilder: (context, _, count) =>
                  buildFolderReorderPreview(context, count),
              directDragPreviewBuilder: (context, index, selectedIndices) {
                final folder = items[index];
                final l10n = AppLocalizations.of(context)!;
                final isSystemFolder = folder.path == 'system';
                final count = selectedIndices.length;
                final isBatch = count > 1;
                final songsCount = scanner.getSongCountForFolder(folder);
                final representative =
                    scanner.getRepresentativeSongForFolder(folder);

                if (isBatch) {
                  return AppDraggablePreviewCard(
                    title: folder.name,
                    subtitle: l10n.selectedFolders(count),
                    defaultIcon: isSystemFolder
                        ? AppIcons.pick(AppIcons.libraryHomeActive, Icons.library_music_rounded)
                        : AppIcons.pick(AppIcons.folder, Icons.folder_rounded),
                    badgeText: '$count',
                    count: count,
                    isBatch: true,
                  );
                }

                return AppDraggablePreviewCard(
                  title: folder.name,
                  subtitle:
                      isSystemFolder ? l10n.systemMediaLibrary : folder.path,
                  imagePath: resolveDragCoverPath(
                    thumbnailPath: representative?.thumbnailPath,
                    artworkPath: representative?.artworkPath,
                  ),
                  defaultIcon: isSystemFolder
                      ? AppIcons.pick(AppIcons.libraryHomeActive, Icons.library_music_rounded)
                      : AppIcons.pick(AppIcons.folder, Icons.folder_rounded),
                  badgeText:
                      songsCount > 0 ? l10n.songsCountFormat(songsCount) : null,
                  count: songsCount > 0 ? songsCount : 1,
                );
              },
              itemDragItemBuilder:
                  (index, pickedIndices, localData, [request]) {
                if (request != null) {
                  DropDataUtils.trackInternalDrag(request.session);
                }
                final folder = items[index];
                if (folder.path == 'system') {
                  return DragItem(localData: localData);
                }

                final isBatch =
                    isSelectionMode && selectedIndices.contains(index);
                if (isBatch) {
                  final batch = [
                    for (final i in selectedIndices) items[i],
                  ];
                  final allSongs = <String>[
                    for (final f in batch)
                      if (f.path != 'system')
                        for (final s in f.allSongs) s.path,
                  ];
                  return FolderDragPayload(
                    folderPath: folder.path,
                    songPaths: allSongs,
                  ).toDragItem();
                }

                return FolderDragPayload(
                  folderPath: folder.path,
                  songPaths: [for (final s in folder.allSongs) s.path],
                ).toDragItem();
              },
              onReorder: (draggedIndices, insertIndex) {
                final reordered = ZoomReorderController.applyReorder(
                  items,
                  draggedIndices,
                  insertIndex,
                );
                final newPaths = reordered
                    .where((f) => f.path != 'system')
                    .map((f) => f.path)
                    .toList();
                unawaited(scanner.reorderRootPaths(newPaths));
              },
              itemBuilder: (context, index) {
                final folder = items[index];
                if (folder.path == 'system') {
                  final songsCount =
                      scanner.getSongCountForFolder(systemFolder);
                  final representativeSong =
                      scanner.getRepresentativeSongForFolder(systemFolder);

                  return FolderZoomItem(
                    key: const ValueKey('folder_system'),
                    folder: systemFolder,
                    metrics: metrics,
                    index: index,
                    section: section,
                    songsCount: songsCount,
                    representativeSong: representativeSong,
                    subtitle: hasPermission ? null : systemMediaSubtitle,
                    isSortMode: true,
                    onTap: isSelectionMode
                        ? null
                        : () async {
                            if (!hasPermission) {
                              await scanner.checkAndRequestPermissions();
                            }
                            if (context.mounted) {
                              onNavigateTo(systemFolder);
                            }
                          },
                  );
                }
                final folderIndex = showSystemMedia ? index - 1 : index;
                final isSelected = selectedFolderPaths.contains(folder.path);
                final isAvailable = scanner.isRootPathAvailable(folder.path);
                final representativeSong =
                    scanner.getRepresentativeSongForFolder(folder);
                final songsCount = scanner.getSongCountForFolder(folder);

                return AnimatedOpacity(
                  key: ValueKey('folder_${folder.path}'),
                  opacity: isAvailable ? 1.0 : 0.45,
                  duration: const Duration(milliseconds: 180),
                  child: FolderZoomItem(
                    folder: folder,
                    metrics: metrics,
                    index: index,
                    section: section,
                    songsCount: songsCount,
                    representativeSong: representativeSong,
                    isSelected: isSelected,
                    isSelectionMode: isSelectionMode,
                    isSortMode: true,
                    onTap: () {
                      if (onFolderTap != null) {
                        onFolderTap!(folder, folderIndex);
                      } else if (isSelectionMode) {
                        onToggleFolderSelection?.call(folder.path);
                      } else if (isAvailable) {
                        onNavigateTo(folder);
                      }
                    },
                    onLongPress: onFolderLongPress != null
                        ? () => onFolderLongPress!(folder, folderIndex)
                        : () {
                            if (!isSelectionMode) {
                              onToggleSelectionMode?.call();
                              onToggleFolderSelection?.call(folder.path);
                            } else {
                              onToggleFolderSelection?.call(folder.path);
                            }
                          },
                    onSecondaryTapDown: (details) {
                      onShowFolderContextMenu?.call(
                        folder,
                        details.globalPosition,
                        isRoot: isRoot,
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      );
    }

    // 非重排分支直接走 AdaptiveZoomableSliverGrid 零重建管线。
    // 段首内边距固定为 8.0（与档位无关，确保与 FolderZoomViewportTracker.gapBefore 一致）。
    return AdaptiveZoomableSliverGrid(
      zoomScale: effectiveZoom,
      width: width,
      section: section,
      topPadding: 8.0,
      bottomPadding: paddingBottom,
      itemCount: totalItemCount,
      itemBuilder: (context, index, metrics) {
        if (showSystemMedia && index == 0) {
          final systemFolder = scanner.systemMediaFolder ??
              MusicFolder(
                path: 'system',
                name: systemMediaTitle ?? '',
              );
          final songsCount = scanner.getSongCountForFolder(systemFolder);
          final representativeSong =
              scanner.getRepresentativeSongForFolder(systemFolder);

          return AnimatedOpacity(
            key: const ValueKey('folder_system'),
            opacity: 1.0,
            duration: const Duration(milliseconds: 180),
            child: FolderZoomItem(
              folder: systemFolder,
              metrics: metrics,
              index: index,
              section: section,
              songsCount: songsCount,
              representativeSong: representativeSong,
              subtitle: hasPermission ? null : systemMediaSubtitle,
              onTap: isSelectionMode
                  ? null
                  : () async {
                      if (!hasPermission) {
                        await scanner.checkAndRequestPermissions();
                      }
                      if (context.mounted) {
                        onNavigateTo(systemFolder);
                      }
                    },
            ),
          );
        }

        final folderIndex = showSystemMedia ? index - 1 : index;
        final folder = folders[folderIndex];
        final isAvailable =
            isRoot ? scanner.isRootPathAvailable(folder.path) : true;
        final isSelected = selectedFolderPaths.contains(folder.path);
        final representativeSong =
            scanner.getRepresentativeSongForFolder(folder);
        final songsCount = scanner.getSongCountForFolder(folder);

        return AnimatedOpacity(
          key: ValueKey('folder_${folder.path}'),
          opacity: isAvailable ? 1.0 : 0.45,
          duration: const Duration(milliseconds: 180),
          child: FolderZoomItem(
            folder: folder,
            metrics: metrics,
            index: index,
            section: section,
            songsCount: songsCount,
            representativeSong: representativeSong,
            isSelected: isSelected,
            isSelectionMode: isSelectionMode,
            showSystemMediaBadge: showSystemMediaBadge,
            onTap: onFolderTap != null
                ? (isAvailable || isSelectionMode
                    ? () => onFolderTap?.call(folder, folderIndex)
                    : null)
                : (isSelectionMode
                    ? () => onToggleFolderSelection?.call(folder.path)
                    : (isAvailable ? () => onNavigateTo(folder) : null)),
            onLongPress: onFolderLongPress != null
                ? () => onFolderLongPress?.call(folder, folderIndex)
                : () {
                    if (!isSelectionMode) {
                      onToggleSelectionMode?.call();
                      onToggleFolderSelection?.call(folder.path);
                    } else if (isSelectionMode) {
                      onToggleFolderSelection?.call(folder.path);
                    }
                  },
            onSecondaryTapDown: (details) {
              onShowFolderContextMenu?.call(
                folder,
                details.globalPosition,
                isRoot: isRoot,
              );
            },
          ),
        );
      },
    );
  }
}

/// Renders songs in unified zoom-driven grid/list view.
class FolderSongsSliver extends StatelessWidget {
  final List<MusicFile> songs;
  final double zoomScale;
  final String? currentSongPath;
  final bool isPlaying;
  final bool isSelectionMode;
  final Set<String> selectedSongPaths;
  final String? highlightedSongPath;
  final void Function(MusicFile song, int index) onSongTap;
  final void Function(MusicFile song)? onSongLongPress;
  final void Function(MusicFile song, TapDownDetails details)
      onSongSecondaryTapDown;
  final double topPadding;
  final double bottomPadding;
  final double? crossAxisExtent;

  /// 本段身份，必须与 `SliverAnimatedZoomGridDelegate.section` 一致。
  final Object? section;
  final bool showSystemMediaBadge;

  const FolderSongsSliver({
    super.key,
    required this.songs,
    required this.zoomScale,
    this.currentSongPath,
    this.isPlaying = false,
    this.isSelectionMode = false,
    this.selectedSongPaths = const {},
    this.highlightedSongPath,
    required this.onSongTap,
    this.onSongLongPress,
    required this.onSongSecondaryTapDown,
    this.topPadding = 8.0,
    this.bottomPadding = 160.0,
    this.crossAxisExtent,
    this.section,
    this.showSystemMediaBadge = false,
  });

  double get _effectiveZoomScale => snapFolderZoomScale(zoomScale);

  @override
  Widget build(BuildContext context) {
    if (songs.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final width = crossAxisExtent ?? MediaQuery.sizeOf(context).width;
    final effectiveZoom = _effectiveZoomScale;

    return AdaptiveZoomableSliverGrid(
      zoomScale: effectiveZoom,
      width: width,
      section: section,
      topPadding: topPadding,
      bottomPadding: bottomPadding,
      itemCount: songs.length,
      itemBuilder: (context, fileIndex, metrics) {
        final file = songs[fileIndex];
        final isCurrent = currentSongPath == file.path;
        final isSelected = selectedSongPaths.contains(file.path);

        return SongZoomItem(
          key: ValueKey(file.path),
          song: file,
          metrics: metrics,
          index: fileIndex,
          section: section,
          isCurrent: isCurrent,
          isPlaying: isPlaying,
          isSelected: isSelected,
          isSelectionMode: isSelectionMode,
          selectedPaths: selectedSongPaths,
          isHighlighted: highlightedSongPath == file.path,
          showRemoteBadge: true,
          showSystemMediaBadge: showSystemMediaBadge,
          onTap: () => onSongTap(file, fileIndex),
          onLongPress: () => onSongLongPress?.call(file),
          onSecondaryTapDown: (details) {
            onSongSecondaryTapDown(file, details);
          },
        );
      },
    );
  }
}

/// 多选整理态下条目右上角的排序手柄图标。
Widget buildFolderReorderHandle(BuildContext context) {
  return buildZoomReorderHandle(context);
}

/// 排序模式下「多条已选根目录合成合集」的拖拽浮层。
Widget buildFolderReorderPreview(BuildContext context, int count) {
  return buildZoomReorderPreview(
    context,
    icon: AppIcons.pick(AppIcons.folder, Icons.folder_rounded),
    count: count,
  );
}

/// Renders `.cue` sheet files discovered directly inside the current directory.
class FolderCueFilesSliver extends StatelessWidget {
  const FolderCueFilesSliver({
    super.key,
    required this.cueFilePaths,
    required this.onParseCue,
    required this.onCueSecondaryTapDown,
  });

  final List<String> cueFilePaths;
  final void Function(String cuePath) onParseCue;
  final void Function(String cuePath, TapDownDetails details)
      onCueSecondaryTapDown;

  @override
  Widget build(BuildContext context) {
    if (cueFilePaths.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList.separated(
        itemCount: cueFilePaths.length,
        separatorBuilder: (_, _) => const SizedBox(height: 6),
        itemBuilder: (context, index) {
          final cuePath = cueFilePaths[index];
          final fileName = p.basename(cuePath);

          return Material(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.28,
            ),
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onSecondaryTapDown: (details) =>
                  onCueSecondaryTapDown(cuePath, details),
              child: InkWell(
                onTap: () => onParseCue(cuePath),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer.withValues(
                            alpha: 0.55,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          AppIcons.pick(AppIcons.album, Icons.album_outlined),
                          size: 22,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'CUE Sheet',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: l10n.more,
                        icon: Icon(
                          AppIcons.pick(AppIcons.moreHorizontal, Icons.more_horiz_rounded),
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        onSelected: (value) {
                          if (value == 'parse') {
                            onParseCue(cuePath);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem<String>(
                            value: 'parse',
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  AppIcons.pick(AppIcons.scissors, Icons.content_cut_rounded),
                                  size: 18,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 10),
                                Text(l10n.cueParseAction),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
