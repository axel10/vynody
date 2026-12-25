import 'dart:async';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/music_file.dart';
import '../player/audio/audio_riverpod.dart';
import '../player/audio/playback_source.dart';
import '../player/library/playlist_service.dart';
import '../utils/app_icons.dart';
import '../utils/app_log.dart';
import '../utils/playlist_name.dart';
import '../utils/song_context_menu_utils.dart';
import '../widgets/album_detail_widgets.dart';
import '../widgets/app_context_menu.dart';
import '../widgets/app_top_nav_bar.dart';
import '../widgets/auto_hide_header.dart';
import '../widgets/folder_layout_utils.dart';
import '../widgets/folder_zoom_gesture_layer.dart';
import '../widgets/library_selection_panel.dart';
import '../widgets/library_selection_scope.dart';
import '../widgets/mini_player_wrapper.dart';
import '../widgets/playlist_context_menu.dart';
import '../widgets/playlist_cover.dart';
import '../widgets/song_zoom_item.dart';
import '../widgets/zoom_reorder_ui.dart';
import '../player/platform/right_queue_drawer_controller.dart';
import '../utils/drop_data_utils.dart';
import '../widgets/drag/drag_cover.dart';
import '../widgets/drag/drag_payload.dart';
import '../widgets/drag/drag_preview_card.dart';
import 'main_layout_riverpod.dart';
import 'package:vynody/widgets/artwork_reveal_scope.dart';

/// 播放列表详情页（第二级页面）
class PlaylistDetailPage extends ConsumerStatefulWidget {
  const PlaylistDetailPage({super.key, required this.playlist, this.onGoBack});

  final Playlist playlist;
  final VoidCallback? onGoBack;

  @override
  ConsumerState<PlaylistDetailPage> createState() => _PlaylistDetailPageState();
}

class _PlaylistDetailPageState extends ConsumerState<PlaylistDetailPage>
    with
        SelectionStateMixin<PlaylistDetailPage, String>,
        SongSelectionMixin<PlaylistDetailPage> {
  @override
  LibrarySelectionScope get selectionScope => LibrarySelectionScope.playlist;

  late final ScrollController _scrollController;
  final ZoomReorderController _reorderController = ZoomReorderController();
  bool _isPastTop = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    AppLog.log(
      '[NavTrace] PlaylistDetailPage.initState: playlist="${widget.playlist.name}" (id=${widget.playlist.id}, songs=${widget.playlist.songs.length})',
      mirrorToConsole: true,
    );
  }

  @override
  void dispose() {
    AppLog.log(
      '[NavTrace] PlaylistDetailPage.dispose: playlist="${widget.playlist.name}" (id=${widget.playlist.id})',
      mirrorToConsole: true,
    );
    _reorderController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  static double getBarHeight(BuildContext context) =>
      AppTopNavBar.getBarHeight(context);

  String? _formatDuration(int? durationMs) {
    if (durationMs == null) return null;
    final duration = Duration(milliseconds: durationMs);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${duration.inMinutes}:${seconds.toString().padLeft(2, '0')}';
  }

  void _handleBack() {
    ref.read(selectedPlaylistIdProvider.notifier).set(null);
    if (widget.onGoBack != null) {
      widget.onGoBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // 退出多选整理态时收掉可能还在进行的拖拽，避免浮层与状态机卡住。
    ref.listen(librarySelectionScopeProvider, (previous, next) {
      if (previous == LibrarySelectionScope.playlist &&
          next != LibrarySelectionScope.playlist) {
        _reorderController.cancelDrag();
      }
    });

    final theme = Theme.of(context);
    final audio = ref.read(audioServiceProvider);
    final currentMusic = ref.watch(audioCurrentMusicProvider);
    final playlistService = ref.watch(playlistServiceProvider);
    final settings = ref.watch(settingsServiceProvider);
    final zoomScale = settings.folderZoomScale;

    final Playlist activePlaylist =
        playlistService.playlists.firstWhereOrNull(
          (p) => p.id == widget.playlist.id,
        ) ??
        widget.playlist;

    final size = MediaQuery.sizeOf(context);
    final isLandscape = ref.watch(isEffectiveLandscapeProvider(size));
    final isPortrait = !isLandscape;
    final double leftPadding =
        ref.watch(effectiveSidebarRailWidthProvider(size));

    final selectedSongs = isSelectionMode
        ? getSelectedSongs(activePlaylist.songs)
        : const <MusicFile>[];
    final selectedSongPaths = selectedSongs.map((s) => s.path).toSet();

    final totalDurationMillis = activePlaylist.songs.fold<int>(
      0,
      (sum, s) => sum + (s.durationMillis ?? 0),
    );
    final durationText =
        _formatDuration(totalDurationMillis) ?? l10n.durationZero;
    final trackCountText = l10n.songCount(activePlaylist.songs.length);
    final plName = localizedPlaylistName(context, activePlaylist);
    final double barHeight = getBarHeight(context);

    final isCustomPlaylist =
        activePlaylist.id != 'default' &&
        activePlaylist.id != PlaylistService.favoritePlaylistId;

    final metadataWidget = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Text(
          '$trackCountText · $durationText',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );

    final actionButtons = <Widget>[
      FilledButton.icon(
        onPressed: activePlaylist.songs.isNotEmpty
            ? () => audio.playPlaylist(
                activePlaylist.songs,
                source: PlaybackSource(
                  type: PlaybackSourceType.playlist,
                  id: activePlaylist.id,
                  name: activePlaylist.name,
                ),
              )
            : null,
        icon: Icon(
          AppIcons.pick(AppIcons.play, Icons.play_arrow),
          size: AppIcons.isDesktopPlatform ? 18 : 20,
        ),
        label: Text(l10n.playAll),
        style: !isPortrait
            ? FilledButton.styleFrom(
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              )
            : null,
      ),
      isPortrait
          ? OutlinedButton.icon(
              onPressed: activePlaylist.songs.isNotEmpty
                  ? () => audio.playPlaylist(
                      List.of(activePlaylist.songs)..shuffle(),
                      source: PlaybackSource(
                        type: PlaybackSourceType.playlist,
                        id: activePlaylist.id,
                        name: activePlaylist.name,
                      ),
                    )
                  : null,
              icon: Icon(
                AppIcons.pick(AppIcons.shuffle, Icons.shuffle),
                size: AppIcons.isDesktopPlatform ? 18 : 20,
              ),
              label: Text(l10n.shufflePlay),
            )
          : FilledButton.tonalIcon(
              onPressed: activePlaylist.songs.isNotEmpty
                  ? () => audio.playPlaylist(
                      List.of(activePlaylist.songs)..shuffle(),
                      source: PlaybackSource(
                        type: PlaybackSourceType.playlist,
                        id: activePlaylist.id,
                        name: activePlaylist.name,
                      ),
                    )
                  : null,
              icon: Icon(
                AppIcons.pick(AppIcons.shuffle, Icons.shuffle),
                size: AppIcons.isDesktopPlatform ? 18 : 20,
              ),
              label: Text(l10n.shufflePlay),
              style: FilledButton.styleFrom(
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
            ),
      PopupMenuButton<String>(
        tooltip: l10n.more,
        icon: Icon(
          AppIcons.pick(AppIcons.moreHorizontal, Icons.more_horiz_rounded),
          size: AppIcons.isDesktopPlatform ? 18 : 20,
        ),
        onSelected: (value) async {
          switch (value) {
            case 'rename':
              await showPlaylistRenameDialog(context, ref, activePlaylist);
              break;
            case 'export':
              await exportPlaylistAsM3u(context, ref, activePlaylist);
              break;
            case 'clear':
              await showPlaylistClearConfirmDialog(
                context,
                ref,
                activePlaylist,
              );
              break;
            case 'delete':
              await showPlaylistDeleteConfirmDialog(
                context,
                ref,
                activePlaylist,
                onDeleted: () {
                  _handleBack();
                },
              );
              break;
            case 'multi_select':
              enterSelectionMode(activePlaylist.songs.first.path);
              break;
          }
        },
        itemBuilder: (context) => [
          if (isCustomPlaylist)
            buildContextMenuItem<String>(
              value: 'rename',
              label: l10n.renamePlaylist,
              icon: AppIcons.pick(AppIcons.edit, Icons.edit_outlined),
              context: context,
            ),
          if (activePlaylist.songs.isNotEmpty) ...[
            buildContextMenuItem<String>(
              value: 'export',
              label: l10n.exportPlaylist,
              icon: AppIcons.pick(AppIcons.export, Icons.file_upload_outlined),
              context: context,
            ),
            buildContextMenuItem<String>(
              value: 'clear',
              label: l10n.clearPlaylist,
              icon: AppIcons.pick(AppIcons.broom, Icons.clear_all_rounded),
              iconColor: theme.colorScheme.error,
              context: context,
            ),
            buildContextMenuItem<String>(
              value: 'multi_select',
              label: l10n.multiSelect,
              icon: AppIcons.pick(AppIcons.checkCircle, Icons.checklist_rounded),
              context: context,
            ),
          ],
          if (isCustomPlaylist)
            buildContextMenuItem<String>(
              value: 'delete',
              label: l10n.deletePlaylist,
              icon: AppIcons.pick(AppIcons.delete, Icons.delete_outline_rounded),
              iconColor: theme.colorScheme.error,
              context: context,
            ),
        ],
      ),
    ];

    Widget buildSongSlivers(
      FolderZoomLayoutMetrics metrics,
      double contentWidth,
    ) {
      if (activePlaylist.songs.isEmpty) {
        return SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 64.0),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AppIcons.pick(AppIcons.queue, Icons.queue_music_rounded),
                    size: 64,
                    color: theme.colorScheme.outlineVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.emptyList,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      final isPlaying = ref.watch(audioIsPlayingProvider);
      final hPad = folderContentHorizontalPadding(
        isPortrait: isPortrait,
        gridMorph: metrics.gridMorph,
      );
      final gridWidth = math.max(0.0, contentWidth - 2 * hPad);

      final selectedIndices = isSelectionMode
          ? <int>{
              for (var i = 0; i < activePlaylist.songs.length; i++)
                if (isSongSelected(activePlaylist.songs[i].path)) i,
            }
          : const <int>{};

      return SliverPadding(
        padding: EdgeInsets.only(
          left: hPad,
          right: hPad,
          top: isPortrait ? 8.0 : 16.0,
          bottom: MiniPlayerUiTuning.getListBottomPadding(
            context,
            hasPlayingMusic: currentMusic != null,
            isSelectionMode: isSelectionMode,
          ),
        ),
        sliver: ZoomReorderableSliverGrid(
          metrics: metrics,
          width: gridWidth,
          itemCount: activePlaylist.songs.length,
          itemKeyBuilder: (index) =>
              ValueKey('${activePlaylist.songs[index].path}_$index'),
          controller: _reorderController,
          selectedIndices: selectedIndices,
          showHandles: isSelectionMode,
          handleChild: buildZoomReorderHandle(context),
          previewBuilder: (context, _, count) => buildZoomReorderPreview(
            context,
            icon: AppIcons.pick(AppIcons.song, Icons.music_note_rounded),
            count: count,
          ),
          directDragPreviewBuilder: (context, index, selectedIndices) {
            final song = activePlaylist.songs[index];
            final count = selectedIndices.length;
            final isBatch = count > 1;
            final l10n = AppLocalizations.of(context)!;
            return AppDraggablePreviewCard(
              title: song.displayName,
              subtitle: isBatch
                  ? l10n.selectedSongs(count)
                  : (song.artist?.isNotEmpty == true
                      ? song.artist!
                      : l10n.unknownArtist),
              imagePath: resolveDragCoverPath(
                thumbnailPath: song.thumbnailPath,
                artworkPath: song.artworkPath,
              ),
              defaultIcon: AppIcons.pick(AppIcons.song, Icons.music_note_rounded),
              isBatch: isBatch,
              count: count,
            );
          },
          itemDragItemBuilder: (index, pickedIndices, localData, [request]) {
            if (request != null) {
              DropDataUtils.trackInternalDrag(request.session);
            }
            final song = activePlaylist.songs[index];
            final List<String> dragPaths;
            if (isSelectionMode && selectedIndices.contains(index)) {
              dragPaths = [
                for (final i in selectedIndices) activePlaylist.songs[i].path,
              ];
            } else {
              dragPaths = [song.path];
            }
            return SongPathsPayload(paths: dragPaths).toDragItem();
          },
          onReorder: (draggedIndices, insertIndex) {
            final reordered = ZoomReorderController.applyReorder(
              activePlaylist.songs,
              draggedIndices,
              insertIndex,
            );
            unawaited(
              playlistService.updateSongsInPlaylist(
                activePlaylist.id,
                reordered,
              ),
            );
          },
          itemBuilder: (context, index) {
            final song = activePlaylist.songs[index];
            final isCurrent = currentMusic?.path == song.path;
            final isSelected = isSelectionMode && isSongSelected(song.path);

            return SongZoomItem(
              key: ValueKey('${song.path}_$index'),
              song: song,
              metrics: metrics,
              index: index,
              isCurrent: isCurrent,
              isPlaying: isPlaying && isCurrent,
              isSelected: isSelected,
              isSelectionMode: isSelectionMode,
              selectedPaths: selectedSongPaths,
              showRemoteBadge: true,
              enableDrag: false,
              onTap: () {
                if (isSelectionMode) {
                  handleSongTap(
                    index: index,
                    songPath: song.path,
                    allSongs: activePlaylist.songs,
                    onNormalTap: () => toggleSongSelection(song.path),
                  );
                } else {
                  audio.playPlaylist(
                    activePlaylist.songs,
                    initialIndex: index,
                    source: PlaybackSource(
                      type: PlaybackSourceType.playlist,
                      id: activePlaylist.id,
                      name: activePlaylist.name,
                    ),
                  );
                }
              },
              onLongPress: () {
                lastAnchorIndex = index;
                if (isSelectionMode) {
                  toggleSongSelection(song.path);
                } else {
                  enterSongSelectionMode(song.path);
                }
              },
              onSecondaryTapDown: (details) {
                showSongContextMenu(
                  context,
                  details.globalPosition,
                  song: song,
                  songs: activePlaylist.songs,
                  onMultiSelect: () => enterSongSelectionMode(song.path),
                  onRemoveFromPlaylist: () {
                    playlistService.removeSongsFromPlaylist(
                      activePlaylist.id,
                      [index],
                    );
                  },
                );
              },
            );
          },
        ),
      );
    }

    final Widget scrollBody = FolderZoomGestureLayer(
      reorderActive: _reorderController.reorderActive,
      zoomGesturesEnabled: !isSelectionMode,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final contentWidth = math.min(
            constraints.maxWidth,
            kFolderPageMaxWidth,
          );
          return FolderZoomSliverBuilder(
            zoomScale: snapFolderZoomScale(zoomScale),
            width: contentWidth,
            builder: (context, metrics) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: kFolderPageMaxWidth,
                  ),
                  child: ArtworkRevealScope(
child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    slivers: [
                      if (!isPortrait)
                        SliverToBoxAdapter(child: SizedBox(height: barHeight)),
                      SliverToBoxAdapter(
                        child: isPortrait
                            ? AlbumPortraitHeaderBanner(
                                title: plName,
                                metadata: metadataWidget,
                                actionButtons: actionButtons,
                                coverWidget: PlaylistCover(
                                  playlist: activePlaylist,
                                  size: 260,
                                  enableHero: true,
                                ),
                                barHeight: barHeight,
                              )
                            : AlbumLandscapeHeaderBanner(
                                title: plName,
                                metadata: metadataWidget,
                                actionButtons: actionButtons,
                                alignActionsToBottom: true,
                                maxWidth: kFolderPageMaxWidth,
                                coverWidget: PlaylistCover(
                                  playlist: activePlaylist,
                                  size: 220,
                                  enableHero: true,
                                ),
                              ),
                      ),
                      buildSongSlivers(metrics, contentWidth),
                    ],
                  ),
),
                ),
              );
            },
          );
        },
      ),
    );

    return PopScope(
      canPop: !isSelectionMode,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          ref.read(selectedPlaylistIdProvider.notifier).set(null);
          return;
        }
        if (isSelectionMode) {
          _reorderController.cancelDrag();
          cancelSongSelection();
        }
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.axis != Axis.vertical) return false;
          final past = notification.metrics.pixels > 36.0;
          if (_isPastTop != past) {
            setState(() => _isPastTop = past);
          }
          return false;
        },
        child: AutoHideHeaderScope(
          enabled: false,
          builder: (context, isHeaderVisible) {
            final Widget content = Scaffold(
              body: Padding(
                padding: EdgeInsets.only(left: leftPadding),
                child: Stack(
                  children: [
                    scrollBody,
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: AutoHideHeader(
                        isVisible: isHeaderVisible,
                        child: AppTopNavBar(
                          title: plName,
                          parentTitle: l10n.playlist,
                          titleKey: ValueKey(
                            'playlist_title_${activePlaylist.id}',
                          ),
                          isFloatingCapsule: _isPastTop,
                          contentMaxWidth: kFolderPageMaxWidth,
                          onBack: _handleBack,
                        ),
                      ),
                    ),
                    AnimatedSelectionPanel(
                    isVisible: isSelectionMode,
                    child: LibrarySelectionPanel(
                      key: const ValueKey('playlist-song-selection-panel'),
                      selectedSongs: selectedSongs,
                      allSongs: activePlaylist.songs,
                      onToggleSelectAll: () =>
                          toggleSelectAllSongs(activePlaylist.songs),
                      onCancel: () {
                        _reorderController.cancelDrag();
                        cancelSongSelection();
                      },
                      deleteLabel: l10n.removeFromPlaylist,
                      onDelete: () async {
                        final toRemove = <int>[];
                        for (int i = 0; i < activePlaylist.songs.length; i++) {
                          if (isSongSelected(activePlaylist.songs[i].path)) {
                            toRemove.add(i);
                          }
                        }
                        if (toRemove.isNotEmpty) {
                          await playlistService.removeSongsFromPlaylist(
                            activePlaylist.id,
                            toRemove,
                          );
                          cancelSongSelection();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          );

          return MiniPlayerWrapper(child: content);
        },
      ),
    ),
  );
}
}

