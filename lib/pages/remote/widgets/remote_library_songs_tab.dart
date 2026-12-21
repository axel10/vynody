import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/music_file.dart';
import '../../../dialogs/remote_track_load_progress_dialog.dart';
import '../../../player/audio/audio_riverpod.dart';
import '../../../player/audio/playback_source.dart';
import '../../../player/platform/right_queue_drawer_controller.dart';
import '../../../player/remote/proxy/remote_media_resolver.dart';
import '../../../player/remote/remote_server_models.dart';
import '../../../player/remote/services/remote_download_service.dart';
import '../../../utils/remote_context_menu_utils.dart';
import '../../../utils/remote_download_feedback.dart';
import '../../../utils/remote_library_playback.dart';
import '../../../utils/selection_utils.dart';
import '../../../utils/song_locator_helper.dart';
import '../../../widgets/adaptive_pinned_header_scroll_view.dart';
import '../../../widgets/folder_layout_utils.dart';
import '../../../widgets/folder_zoom_gesture_layer.dart';
import '../../../widgets/library_action_bar.dart';
import '../../../widgets/library_large_title.dart';
import '../../../widgets/library_zoom_popover.dart';
import '../../../widgets/alphabet_index_bar.dart';
import '../../../utils/alphabet_index_utils.dart';
import '../../../widgets/remote_artwork_widget.dart';
import '../../../widgets/song_zoom_item.dart';
import '../../../player/remote/remote_library_navigation.dart';
import 'remote_library_common_widgets.dart';
import 'remote_library_toolbar_widgets.dart';

import 'package:vynody/utils/app_icons.dart';
class RemoteLibrarySongsToolbar extends StatelessWidget {
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final bool starredOnly;
  final ValueChanged<bool> onToggleStarredOnly;
  final VoidCallback onSortPressed;

  /// 播放与下载的实现在 [RemoteLibrarySongsView] 里（要读当前曲目列表与
  /// 页面 context），由 View 在构建页头时通过 [copyWith] 注入。
  final VoidCallback? onPlayAll;
  final VoidCallback? onShufflePlay;
  final VoidCallback? onDownloadAll;
  final String? countLabel;

  /// 页头大标题与返回概览页（与本地歌曲/已评分页同形）。
  final String? title;
  final VoidCallback? onBack;

  /// 库级动作（定位当前播放、下载管理器），由父页统一提供。
  final List<LibraryToolbarAction> trailingActions;

  const RemoteLibrarySongsToolbar({
    super.key,
    required this.searchController,
    required this.searchFocusNode,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.starredOnly,
    required this.onToggleStarredOnly,
    required this.onSortPressed,
    this.onPlayAll,
    this.onShufflePlay,
    this.onDownloadAll,
    this.countLabel,
    this.title,
    this.onBack,
    this.trailingActions = const <LibraryToolbarAction>[],
  });

  RemoteLibrarySongsToolbar copyWith({
    VoidCallback? onPlayAll,
    VoidCallback? onShufflePlay,
    VoidCallback? onDownloadAll,
    String? countLabel,
  }) {
    return RemoteLibrarySongsToolbar(
      key: key,
      title: title,
      onBack: onBack,
      trailingActions: trailingActions,
      searchController: searchController,
      searchFocusNode: searchFocusNode,
      searchQuery: searchQuery,
      onSearchChanged: onSearchChanged,
      onClearSearch: onClearSearch,
      starredOnly: starredOnly,
      onToggleStarredOnly: onToggleStarredOnly,
      onSortPressed: onSortPressed,
      onPlayAll: onPlayAll ?? this.onPlayAll,
      onShufflePlay: onShufflePlay ?? this.onShufflePlay,
      onDownloadAll: onDownloadAll ?? this.onDownloadAll,
      countLabel: countLabel ?? this.countLabel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return RemoteLibraryActionBar(
      title: title,
      onBack: onBack,
      trailingActions: trailingActions,
      searchController: searchController,
      searchFocusNode: searchFocusNode,
      searchQuery: searchQuery,
      searchHintText: l10n.filterSongs,
      onSearchChanged: onSearchChanged,
      onSearchCleared: onClearSearch,
      onPlayAll: onPlayAll,
      onShufflePlay: onShufflePlay,
      countLabel: countLabel,
      actions: [
        remoteStarAction(
          active: starredOnly,
          label: l10n.starredSongsOnly,
          onToggle: onToggleStarredOnly,
        ),
        LibraryToolbarAction(
          icon: AppIcons.pick(AppIcons.cloudDownload, Icons.download_for_offline_rounded),
          label: l10n.downloadAllTracks,
          collapseInWide: true,
          onPressed: onDownloadAll,
        ),
        LibraryToolbarAction(
          icon: AppIcons.pick(AppIcons.sort, Icons.sort_rounded),
          label: l10n.sort,
          onPressed: onSortPressed,
        ),
        // 视图档位：横屏平铺、竖屏进「更多」。此前竖屏直接隐藏，只能捏合。
        remoteZoomAction(
            label: l10n.listView, scope: LibraryZoomScope.remoteSong),
      ],
    );
  }
}

class RemoteLibrarySongsView extends ConsumerStatefulWidget {
  final RemoteServer server;
  final String password;
  final List<MusicFile> songs;
  final Map<String, String> artistIdBySongPath;
  final int totalServerSongsCount;
  final Set<String> starredSongIds;
  final bool starredOnly;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final Future<void> Function() onRefresh;
  final VoidCallback? onLoadMore;
  final String searchQuery;
  final double bottomOffset;
  final bool isSelectionMode;
  final Set<String> selectedSongPaths;
  final int? lastSongAnchorIndex;
  final void Function(Set<String> keys) onSetSelection;
  final void Function(String songPath) onToggleSelection;
  final void Function(int? index) onUpdateAnchor;
  final void Function(MusicFile song) onToggleStar;
  final void Function(List<MusicFile> newlyLoaded)? onSongsAppended;
  final RemoteLibrarySongsToolbar? toolbar;
  final String sortField;
  final bool sortAscending;

  const RemoteLibrarySongsView({
    super.key,
    required this.server,
    required this.password,
    required this.songs,
    this.artistIdBySongPath = const {},
    required this.totalServerSongsCount,
    required this.starredSongIds,
    this.starredOnly = false,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    required this.error,
    required this.onRefresh,
    required this.onLoadMore,
    required this.searchQuery,
    required this.bottomOffset,
    required this.isSelectionMode,
    required this.selectedSongPaths,
    required this.lastSongAnchorIndex,
    required this.onSetSelection,
    required this.onToggleSelection,
    required this.onUpdateAnchor,
    required this.onToggleStar,
    this.onSongsAppended,
    this.toolbar,
    this.sortField = 'title',
    this.sortAscending = true,
  });

  @override
  ConsumerState<RemoteLibrarySongsView> createState() =>
      _RemoteLibrarySongsViewState();
}

class _RemoteLibrarySongsViewState
    extends ConsumerState<RemoteLibrarySongsView>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _headerKey = GlobalKey();
  FolderZoomLayoutMetrics? _latestMetrics;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _songIndexLabel(MusicFile song) {
    switch (widget.sortField) {
      case 'artist':
        return song.artist ?? '';
      case 'album':
        return song.album ?? '';
      case 'title':
      default:
        return song.title ?? song.name;
    }
  }

  void _scrollToLetter(
    String letter, {
    required Map<String, int> indexMap,
    required bool isLandscape,
    required double topPadding,
  }) {
    final metrics = _latestMetrics;
    final idx = indexMap[letter];
    if (metrics == null || idx == null || !_scrollController.hasClients) return;

    final double leadingOffset = isLandscape
        ? 0.0
        : topPadding + measureWidgetHeight(_headerKey, fallback: 112.0);
    final targetOffset = computeZoomGridItemOffset(
      itemIndex: idx,
      metrics: metrics,
      leadingOffset: leadingOffset,
    );
    final maxExtent = _scrollController.position.maxScrollExtent;
    _scrollController.jumpTo(targetOffset.clamp(0.0, maxExtent));
  }

  String _formatTotalDuration(List<MusicFile> songs) {
    int totalMs = 0;
    for (final s in songs) {
      if (s.durationMillis != null) {
        totalMs += s.durationMillis!;
      }
    }
    final totalSeconds = totalMs ~/ 1000;
    if (totalSeconds <= 0) return '';
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '$minutes min';
  }

  bool get _isStarredOnly =>
      widget.starredOnly || (widget.toolbar?.starredOnly ?? false);

  Future<void> _playAll({bool shuffle = false}) async {
    if (widget.songs.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final isStarred = _isStarredOnly;
    final hasSearchQuery = widget.searchQuery.trim().isNotEmpty;
    final isFiltered = isStarred || hasSearchQuery;

    final String sourceId;
    final String sourceName;
    if (isStarred) {
      sourceId = 'remote-${widget.server.id}-songs-starred';
      sourceName = l10n.starredSongs;
    } else {
      sourceId = 'remote-${widget.server.id}-songs';
      sourceName = l10n.songs;
    }

    // 仅在无任何筛选（无搜索且未开启收藏过滤）时，才走全库增强逻辑
    if (!isFiltered) {
      if (shuffle) {
        // 服务端真·全库随机
        await playRemoteRandomSongs(
          context: context,
          ref: ref,
          server: widget.server,
          password: widget.password,
          sourceId: sourceId,
          sourceName: sourceName,
        );
        return;
      }

      if (widget.hasMore) {
        // 若还有未加载的分页，通过进度浮层续拉全库剩余曲目后播放
        await playAllRemoteSongs(
          context: context,
          ref: ref,
          server: widget.server,
          password: widget.password,
          loadedSongs: widget.songs,
          hasMore: widget.hasMore,
          sourceId: sourceId,
          sourceName: sourceName,
          onBatchLoaded: widget.onSongsAppended,
        );
        return;
      }
    }

    final audioService = ref.read(audioServiceProvider);
    final playlist = List<MusicFile>.from(widget.songs);
    if (shuffle) {
      playlist.shuffle();
    }
    await audioService.playPlaylist(
      playlist,
      source: PlaybackSource(
        type: PlaybackSourceType.playlist,
        id: sourceId,
        name: sourceName,
      ),
    );
  }

  Future<void> _downloadAll() async {
    if (widget.songs.isEmpty) return;

    // 整库下载可能要入队上千首，逐首入队期间用进度浮层报数。
    // null = 用户在浮层里点了取消，这时不该再报「已加入 N 首」。
    final queued = await runWithRemoteTrackLoadProgress<bool>(
      context: context,
      immediate: true,
      task: () async {
        await ref.read(remoteDownloadTasksProvider.notifier).enqueue(
              RemoteDownloadRequest(
                server: widget.server,
                password: widget.password,
                songs: widget.songs,
              ),
            );
        return true;
      },
    );
    if (queued != true) return;
    if (!mounted) return;

    showRemoteDownloadQueuedFeedback(context, ref, widget.songs.length);
  }

  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final totalDurationStr = _formatTotalDuration(widget.songs);
    final isUnfiltered = widget.searchQuery.isEmpty && !widget.starredOnly;
    final countText = isUnfiltered &&
            widget.totalServerSongsCount > widget.songs.length
        ? '${l10n.trackCountShort(widget.songs.length)} / ${widget.totalServerSongsCount}'
        : l10n.trackCountShort(widget.songs.length);
    final countLabel = totalDurationStr.isNotEmpty
        ? '$countText · $totalDurationStr'
        : countText;

    // 顶部只保留一行：搜索 / 播放 / 其余动作的顺序与折叠全部由
    // LibraryActionBar 决定。播放与下载的回调实现在本 View，注入给外层
    // 构造的 toolbar（同一位置更新 widget，搜索展开态由 State 自己保留）。
    return widget.toolbar?.copyWith(
          onPlayAll: () => _playAll(),
          onShufflePlay: () => _playAll(shuffle: true),
          onDownloadAll: _downloadAll,
          countLabel: countLabel,
        ) ??
        const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // 只订阅当前曲目路径：MusicFile 的其它字段被补齐时不该重建整个 sliver。
    final currentPath = ref.watch(
      audioCurrentMusicProvider.select((music) => music?.path),
    );
    final isAudioPlaying = ref.watch(audioIsPlayingProvider);
    final highlightedPath = ref.watch(songHighlightProvider);

    final isJellyfin = widget.server.type.isJellyfinFamily;
    final brandColor = isJellyfin ? const Color(0xFF9D65C9) : Colors.orange;

    if (widget.isLoading && widget.songs.isEmpty) {
      return RemoteLibraryLoadingView(
        server: widget.server,
        icon: AppIcons.pick(AppIcons.song, Icons.music_note_rounded),
      );
    }

    if (widget.error != null && widget.songs.isEmpty) {
      return RemoteLibraryErrorView(
        error: l10n.errorLoadingSongs(widget.error!),
        onRetry: widget.onRefresh,
      );
    }

    // 顶部动作行与下方曲目网格同宽：歌单 tab 已经去掉 1080 单列上限，
    // 这里也不能再锁 kSingleColumnContentMaxWidth，否则宽窗口下顶部明显比
    // 其它 tab 窄一截；左右内边距与曲目行共用 [kGridHorizontalPadding]，
    // 且**与缩放档位无关** —— 跟 gridMorph 走的话切到列表视图两侧会从 16
    // 缩到 8，顶部与曲目一起「变宽」，还会比其它 tab 宽出一截。
    final songZoomScale = ref.watch(
      settingsServiceProvider.select((s) => s.remoteSongZoomScale),
    );
    final topPadding = LibrarySubHostScope.maybeOf(context)?.topPadding ?? 0.0;
    final isLandscape = ref.watch(
      isEffectiveLandscapeProvider(MediaQuery.sizeOf(context)),
    );
    final header = _buildHeader(context);
    final showAlphabetBar = (widget.sortField == 'title' ||
            widget.sortField == 'artist' ||
            widget.sortField == 'album') &&
        widget.songs.length >= 12;
    final alphabetIndexMap = showAlphabetBar
        ? buildAlphabetIndexMap(widget.songs, _songIndexLabel)
        : const <String, int>{};

    return FolderZoomGestureLayer(
      scope: LibraryZoomScope.remoteSong,
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final contentWidth = math.min(
                constraints.maxWidth,
                kFolderPageMaxWidth,
              );

              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: contentWidth),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (scrollInfo) {
                      if (scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 300) {
                        if (widget.hasMore &&
                            !widget.isLoadingMore &&
                            !widget.isLoading) {
                          widget.onLoadMore?.call();
                        }
                      }
                      return false;
                    },
                    child: AdaptivePinnedHeaderScrollView(
                      controller: _scrollController,
                      header: header,
                      topPadding: topPadding,
                      isLandscape: isLandscape,
                      headerSlotBuilder: (context, h, isSliver) => isSliver
                          ? SliverRemotePageHeaderSlot(
                              child: KeyedSubtree(key: _headerKey, child: h),
                            )
                          : RemotePageHeaderSlot(child: h),
                      onRefresh: widget.onRefresh,
                      slivers: widget.songs.isEmpty
                          ? [
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: Text(
                                    widget.searchQuery.isEmpty
                                        ? l10n.noSongsOnServer
                                        : l10n.noMatchingSongs,
                                    style: TextStyle(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ]
                          : [
                              FolderZoomSliverBuilder(
                            zoomScale: snapFolderZoomScale(songZoomScale),
                            width: contentWidth,
                            builder: (context, metrics) {
                              _latestMetrics = metrics;
                          return SliverPadding(
                            // 与顶部动作行同源、且不随档位变化。
                            padding: const EdgeInsets.symmetric(
                              horizontal: kGridHorizontalPadding,
                            ),
                            sliver: SliverGrid(
                              gridDelegate:
                                  SliverAnimatedZoomGridDelegate(
                                metrics: metrics,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, songIndex) {
                                  final song = widget.songs[songIndex];
                                  final isCurrent = currentPath == song.path;
                                  final isHighlighted =
                                      highlightedPath == song.path;
                                  final isSelected = widget.selectedSongPaths
                                      .contains(song.path);

                                  final trackId =
                                      RemoteMediaResolver.extractTrackId(song) ??
                                          (song.id != null && song.id! > 0
                                              ? song.id.toString()
                                              : '');
                                  final isStarred =
                                      widget.starredSongIds.contains(trackId);

                                  final coverId =
                                      RemoteMediaResolver.extractCoverArtId(
                                        song,
                                      );

                                  final customCover = RemoteArtworkWidget(
                                    server: widget.server,
                                    password: widget.password,
                                    coverArtId: coverId,
                                    size: 200,
                                    width: double.infinity,
                                    height: double.infinity,
                                    borderRadius: BorderRadius.zero,
                                  );

                                  final trailing = Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        iconSize: 20,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                        icon: Icon(
                                          isStarred
                                              ? AppIcons.pick(AppIcons.favoriteActive, Icons.favorite_rounded)
                                              : AppIcons.pick(AppIcons.favorite, Icons.favorite_border_rounded),
                                          color: isStarred
                                              ? Colors.redAccent
                                              : theme.colorScheme
                                                  .onSurfaceVariant
                                                  .withValues(alpha: 0.6),
                                        ),
                                        tooltip: isStarred
                                            ? l10n.starredSongsOnly
                                            : l10n.addToFavorites,
                                        onPressed: () =>
                                            widget.onToggleStar(song),
                                      ),
                                      Builder(
                                        builder: (btnContext) => IconButton(
                                          iconSize: 20,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minWidth: 32,
                                            minHeight: 32,
                                          ),
                                          icon: Icon(
                                              AppIcons.pick(AppIcons.moreVertical, Icons.more_vert_rounded)),
                                          tooltip: l10n.more,
                                          onPressed: () {
                                            final renderBox = btnContext
                                                    .findRenderObject()
                                                as RenderBox?;
                                            final position = renderBox != null
                                                ? renderBox.localToGlobal(
                                                        Offset.zero) +
                                                    Offset(
                                                      renderBox.size.width / 2,
                                                      renderBox.size.height,
                                                    )
                                                : Offset.zero;
                                            showRemoteSongContextMenu(
                                              context: context,
                                              globalPosition: position,
                                              ref: ref,
                                              server: widget.server,
                                              password: widget.password,
                                              song: song,
                                              playlist: widget.songs,
                                              onMultiSelect: widget
                                                      .isSelectionMode
                                                  ? null
                                                  : () {
                                                      widget.onUpdateAnchor(
                                                          songIndex);
                                                      widget.onToggleSelection(
                                                          song.path);
                                                    },
                                              onViewArtist: () {
                                                if (song.artist != null &&
                                                    song.artist!.isNotEmpty) {
                                                  RemoteLibraryNavUtils
                                                      .openArtist(
                                                    context,
                                                    server: widget.server,
                                                    password: widget.password,
                                                    artistId: widget
                                                            .artistIdBySongPath[
                                                        song.path] ?? '',
                                                    artistName: song.artist!,
                                                  );
                                                }
                                              },
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  );

                                  return SongZoomItem(
                                    key: ValueKey(song.path),
                                    song: song,
                                    metrics: metrics,
                                    isCurrent: isCurrent,
                                    isPlaying: isAudioPlaying,
                                    isSelected: isSelected,
                                    isSelectionMode: widget.isSelectionMode,
                                    selectedPaths: widget.selectedSongPaths,
                                    isHighlighted: isHighlighted,
                                    customCover: customCover,
                                    trailing: trailing,
                                    trailingWidth: 72.0,
                                    onTap: () {
                                      SelectionActionHelper.handleItemTap(
                                        index: songIndex,
                                        itemKey: song.path,
                                        items: widget.songs,
                                        keySelector: (s) => s.path,
                                        isSelectionMode:
                                            widget.isSelectionMode,
                                        selectedKeys:
                                            widget.selectedSongPaths,
                                        lastAnchorIndex:
                                            widget.lastSongAnchorIndex,
                                        onUpdateAnchor: widget.onUpdateAnchor,
                                        onSetSelection: widget.onSetSelection,
                                        onToggleSelection:
                                            widget.onToggleSelection,
                                        onNormalTap: () async {
                                          final audio =
                                              ref.read(audioServiceProvider);
                                          await audio.playPlaylist(
                                            widget.songs,
                                            initialIndex: songIndex,
                                            source: PlaybackSource(
                                              type: PlaybackSourceType.playlist,
                                              id: 'remote-${widget.server.id}-songs',
                                              name: l10n.songs,
                                            ),
                                          );
                                        },
                                      );
                                    },
                                    onLongPress: () {
                                      widget.onUpdateAnchor(songIndex);
                                      widget.onToggleSelection(song.path);
                                    },
                                    onSecondaryTapDown: (details) {
                                      if (!widget.isSelectionMode) {
                                        showRemoteSongContextMenu(
                                          context: context,
                                          globalPosition:
                                              details.globalPosition,
                                          ref: ref,
                                          server: widget.server,
                                          password: widget.password,
                                          song: song,
                                          playlist: widget.songs,
                                          onMultiSelect: widget.isSelectionMode
                                              ? null
                                              : () {
                                                  widget.onUpdateAnchor(
                                                      songIndex);
                                                  widget.onToggleSelection(
                                                      song.path);
                                                },
                                          onViewArtist: () {
                                            if (song.artist != null &&
                                                song.artist!.isNotEmpty) {
                                              RemoteLibraryNavUtils.openArtist(
                                                context,
                                                server: widget.server,
                                                password: widget.password,
                                                artistId: widget
                                                        .artistIdBySongPath[
                                                    song.path] ?? '',
                                                artistName: song.artist!,
                                              );
                                            }
                                          },
                                        );
                                      }
                                    },
                                  );
                                },
                                childCount: widget.songs.length,
                              ),
                            ),
                          );
                        },
                      ),

                      // Loader item at bottom
                      if (widget.hasMore || widget.isLoadingMore)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                                16, 20, 16, widget.bottomOffset + 24),
                            child: Center(
                              child: widget.isLoadingMore
                                  ? SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                brandColor),
                                      ),
                                    )
                                  : (widget.hasMore
                                      ? TextButton.icon(
                                          onPressed: widget.onLoadMore,
                                          icon: Icon(
                                              AppIcons.pick(AppIcons.chevronDown, Icons.expand_more_rounded)),
                                          label: Text(l10n.loadMore),
                                        )
                                      : const SizedBox.shrink()),
                            ),
                          ),
                        )
                      else if (widget.bottomOffset > 0)
                        SliverToBoxAdapter(
                          child: SizedBox(height: widget.bottomOffset + 16),
                        ),
                        ],
                ),
              ),
            ),
          );
        },
      ),
          if (showAlphabetBar)
            AlphabetIndexBar(
              availableLetters: alphabetIndexMap.keys.toSet(),
              ascending: widget.sortAscending,
              topPadding: topPadding + (isLandscape ? 72.0 : 12.0),
              bottomPadding: isLandscape
                  ? widget.bottomOffset + 8.0
                  : portraitAlphabetIndexBarBottomPadding(
                      context,
                      topPadding: topPadding + 12.0,
                    ),
              onLetterSelected: (letter) => _scrollToLetter(
                letter,
                indexMap: alphabetIndexMap,
                isLandscape: isLandscape,
                topPadding: topPadding,
              ),
            ),
        ],
      ),
    );
  }
}

typedef NavidromeSongsToolbar = RemoteLibrarySongsToolbar;
typedef NavidromeSongsView = RemoteLibrarySongsView;
