import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../dialogs/sort_options_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/library_action_bar.dart';
import '../../../player/audio/audio_riverpod.dart';
import '../../../player/platform/right_queue_drawer_controller.dart';
import '../../../player/remote/proxy/remote_media_resolver.dart';
import '../../../player/remote/remote_library_navigation.dart';
import '../../../player/remote/remote_server_models.dart';
import '../../../utils/remote_context_menu_utils.dart';
import '../../../utils/selection_utils.dart';
import '../../../widgets/draggable_remote_album_item.dart';
import '../../../widgets/folder_layout_utils.dart';
import '../../../widgets/folder_zoom_gesture_layer.dart';
import '../../../widgets/library_zoom_popover.dart';
import '../../../widgets/remote_artwork_widget.dart';
import '../../../widgets/adaptive_pinned_header_scroll_view.dart';
import '../../../widgets/library_large_title.dart';
import '../../../widgets/zoom_media_item_content.dart';
import '../../../utils/alphabet_index_utils.dart';
import '../../../widgets/alphabet_index_bar.dart';
import 'remote_library_common_widgets.dart';
import 'remote_library_toolbar_widgets.dart';

import 'package:vynody/utils/app_icons.dart';
class RemoteLibraryAlbumsToolbar extends StatelessWidget {
  final TextEditingController searchController;
  final FocusNode? searchFocusNode;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final String sortType;
  final ValueChanged<String> onSortTypeChanged;
  final bool starredOnly;
  final ValueChanged<bool> onToggleStarredOnly;
  final bool isJellyfin;
  final int? totalCount;

  /// 页头大标题与返回概览页（与本地专辑页同形）。
  final String? title;
  final VoidCallback? onBack;

  /// 库级动作（定位当前播放、下载管理器），由父页统一提供。
  final List<LibraryToolbarAction> trailingActions;

  /// 播放全部 / 随机播放：播放当前列出的这些专辑里的歌。
  /// 开着「只看收藏」时列表本身就只剩收藏专辑，因此无需另行判断。
  final VoidCallback? onPlayAll;
  final VoidCallback? onShufflePlay;

  const RemoteLibraryAlbumsToolbar({
    super.key,
    required this.searchController,
    this.searchFocusNode,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.sortType,
    required this.onSortTypeChanged,
    required this.starredOnly,
    required this.onToggleStarredOnly,
    this.isJellyfin = false,
    this.totalCount,
    this.title,
    this.onBack,
    this.trailingActions = const <LibraryToolbarAction>[],
    this.onPlayAll,
    this.onShufflePlay,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isZh = Localizations.localeOf(context).languageCode == 'zh';

    final sortOptions = <SortOptionItem<String>>[
      SortOptionItem(
        value: 'alphabeticalByName',
        label: l10n.sortAllAZ,
        icon: AppIcons.pick(AppIcons.sortAsc, Icons.sort_by_alpha_rounded),
      ),
      SortOptionItem(
        value: 'newest',
        label: l10n.sortRecentAdded,
        icon: AppIcons.pick(AppIcons.timer, Icons.access_time_rounded),
      ),
      if (!isJellyfin) ...[
        SortOptionItem(
          value: 'recent',
          label: l10n.sortRecentlyPlayed,
          icon: AppIcons.pick(AppIcons.recentlyPlayed, Icons.history_rounded),
        ),
        SortOptionItem(
          value: 'frequent',
          label: l10n.sortMostPlayed,
          icon: AppIcons.pick(AppIcons.mostPlayed, Icons.local_fire_department_rounded),
        ),
      ],
      SortOptionItem(
        value: 'random',
        label: l10n.sortRandom,
        icon: AppIcons.pick(AppIcons.shuffle, Icons.shuffle_rounded),
      ),
    ];

    return RemoteLibraryActionBar(
      title: title,
      onBack: onBack,
      trailingActions: trailingActions,
      searchController: searchController,
      searchFocusNode: searchFocusNode,
      searchQuery: searchQuery,
      searchHintText: l10n.filterAlbums,
      onSearchChanged: onSearchChanged,
      onSearchCleared: onClearSearch,
      onPlayAll: onPlayAll,
      onShufflePlay: onShufflePlay,
      countLabel: totalCount == null
          ? null
          : (isZh ? '共 $totalCount 张专辑' : l10n.albumCount(totalCount!)),
      actions: [
        remoteStarAction(
          active: starredOnly,
          label: l10n.starredAlbums,
          onToggle: onToggleStarredOnly,
        ),
        remoteSortAction<String>(
          context: context,
          label: l10n.sort,
          currentField: sortType,
          sortAscending: true,
          // 服务端 sortType 没有升降序概念，弹窗不渲染方向开关。
          showDirectionToggle: false,
          options: sortOptions,
          onSelected: (field, _) => onSortTypeChanged(field),
        ),
        remoteZoomAction(
            label: l10n.listView, scope: LibraryZoomScope.remoteAlbum),
      ],
    );
  }
}

class RemoteLibraryAlbumsView extends ConsumerStatefulWidget {
  final RemoteServer server;
  final String password;
  final List<Map<String, dynamic>> albums;
  final bool isLoading;
  final String? error;
  final Future<void> Function() onRefresh;
  final String searchQuery;
  final String sortType;
  final double bottomOffset;
  final bool isSelectionMode;
  final Set<String> selectedAlbumIds;
  final int? lastAlbumAnchorIndex;
  final void Function(Set<String> keys) onSetSelection;
  final void Function(String albumId) onToggleSelection;
  final void Function(int? index) onUpdateAnchor;
  final void Function(String albumId, String title) onPlayAlbumDirectly;
  final Widget? toolbar;

  const RemoteLibraryAlbumsView({
    super.key,
    required this.server,
    required this.password,
    required this.albums,
    required this.isLoading,
    required this.error,
    required this.onRefresh,
    required this.searchQuery,
    this.sortType = 'alphabeticalByName',
    required this.bottomOffset,
    required this.isSelectionMode,
    required this.selectedAlbumIds,
    required this.lastAlbumAnchorIndex,
    required this.onSetSelection,
    required this.onToggleSelection,
    required this.onUpdateAnchor,
    required this.onPlayAlbumDirectly,
    this.toolbar,
  });

  @override
  ConsumerState<RemoteLibraryAlbumsView> createState() =>
      _RemoteLibraryAlbumsViewState();
}

class _RemoteLibraryAlbumsViewState
    extends ConsumerState<RemoteLibraryAlbumsView> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _headerKey = GlobalKey();
  FolderZoomLayoutMetrics? _latestMetrics;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _albumTitle(Map<String, dynamic> album) {
    return album['title'] as String? ?? album['name'] as String? ?? '';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    if (widget.isLoading && widget.albums.isEmpty) {
      return RemoteLibraryLoadingView(
        server: widget.server,
        icon: AppIcons.pick(AppIcons.album, Icons.album_rounded),
      );
    }
    if (widget.error != null && widget.albums.isEmpty) {
      return RemoteLibraryErrorView(
        error: l10n.errorLoadingAlbums(widget.error!),
        onRetry: widget.onRefresh,
      );
    }

    final albumZoomScale = ref.watch(
      settingsServiceProvider.select((s) => s.remoteAlbumZoomScale),
    );
    final topPadding = LibrarySubHostScope.maybeOf(context)?.topPadding ?? 0.0;
    final isLandscape = ref.watch(
      isEffectiveLandscapeProvider(MediaQuery.sizeOf(context)),
    );

    final showAlphabetBar = widget.sortType == 'alphabeticalByName' &&
        widget.albums.length >= 12;
    final alphabetIndexMap = showAlphabetBar
        ? buildAlphabetIndexMap(widget.albums, _albumTitle)
        : const <String, int>{};

    return FolderZoomGestureLayer(
      scope: LibraryZoomScope.remoteAlbum,
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isPortrait =
                  MediaQuery.orientationOf(context) == Orientation.portrait;
              final contentWidth = math.min(
                constraints.maxWidth,
                kFolderPageMaxWidth,
              );
              final indexBarExtraRight = (isLandscape && showAlphabetBar)
                  ? alphabetIndexBarExtraRightPadding(
                      outerAvailableWidth: constraints.maxWidth,
                      contentWidth: contentWidth,
                      baseRightPadding: kGridHorizontalPadding,
                    )
                  : 0.0;
              final sliverWidth = math.max(
                0.0,
                contentWidth - indexBarExtraRight,
              );

              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: contentWidth),
                  child: AdaptivePinnedHeaderScrollView(
                    controller: _scrollController,
                    header: widget.toolbar,
                    topPadding: topPadding,
                    isLandscape: isLandscape,
                    headerSlotBuilder: (context, h, isSliver) => isSliver
                        ? SliverRemotePageHeaderSlot(
                            child: KeyedSubtree(key: _headerKey, child: h),
                          )
                        : RemotePageHeaderSlot(child: h),
                    onRefresh: widget.onRefresh,
                    slivers: widget.albums.isEmpty
                        ? [
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: Center(
                                child: Text(
                                  widget.searchQuery.isEmpty
                                      ? l10n.noAlbumsOnServer
                                      : l10n.noMatchingAlbums,
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ]
                        : [
                            FolderZoomSliverBuilder(
                              zoomScale: snapFolderZoomScale(albumZoomScale),
                              width: sliverWidth,
                              builder: (context, metrics) {
                                _latestMetrics = metrics;
                                return SliverPadding(
                                  // 与顶部动作行同源、且不随档位变化；横屏显示索引条时额外避让右侧。
                                  padding: EdgeInsets.fromLTRB(
                                    kGridHorizontalPadding,
                                    0,
                                    kGridHorizontalPadding + indexBarExtraRight,
                                    widget.bottomOffset,
                                  ),
                                  sliver: SliverGrid(
                                    gridDelegate:
                                        SliverAnimatedZoomGridDelegate(
                                      metrics: metrics,
                                    ),
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                        final album = widget.albums[index];
                                        final albumId =
                                            album['id'] as String? ?? '';
                                        final isSelected = widget
                                            .selectedAlbumIds
                                            .contains(albumId);
                                        final title =
                                            album['title'] as String? ??
                                                album['name'] as String? ??
                                                l10n.unknownAlbum;
                                        final artist =
                                            RemoteMediaResolver
                                                    .extractAlbumDisplayArtist(
                                                  album,
                                                ) ??
                                                l10n.unknownArtist;
                                        final coverId =
                                            album['coverArt'] as String?;
                                        final songCount =
                                            album['songCount'] as int?;
                                        final year = album['year'] as int?;

                                        return RemoteLibraryAlbumCard(
                                          server: widget.server,
                                          password: widget.password,
                                          album: album,
                                          albumId: albumId,
                                          title: title,
                                          artist: artist,
                                          coverId: coverId,
                                          songCount: songCount,
                                          year: year,
                                          index: index,
                                          isSelected: isSelected,
                                          isSelectionMode:
                                              widget.isSelectionMode,
                                          filteredAlbums: widget.albums,
                                          selectedAlbumIds:
                                              widget.selectedAlbumIds,
                                          lastAlbumAnchorIndex:
                                              widget.lastAlbumAnchorIndex,
                                          isPortrait: isPortrait,
                                          metrics: metrics,
                                          onSetSelection: widget.onSetSelection,
                                          onToggleSelection:
                                              widget.onToggleSelection,
                                          onUpdateAnchor: widget.onUpdateAnchor,
                                          onPlayAlbumDirectly: () =>
                                              widget.onPlayAlbumDirectly(
                                            albumId,
                                            title,
                                          ),
                                        );
                                      },
                                      childCount: widget.albums.length,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                  ),
                ),
              );
            },
          ),
          if (showAlphabetBar)
            AlphabetIndexBar(
              availableLetters: alphabetIndexMap.keys.toSet(),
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

/// 从远程专辑 JSON 中提取并格式化流派文本（最多取 3 个，以 ` / ` 拼接，与本地专辑页一致）。
String? formatRemoteAlbumGenresText(Map<String, dynamic> album) {
  final result = <String>[];
  final seen = <String>{};

  void addGenre(Object? raw) {
    if (raw is! String) return;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;
    if (seen.add(trimmed.toLowerCase())) {
      result.add(trimmed);
    }
  }

  final rawGenres = album['genres'];
  if (rawGenres is List) {
    for (final entry in rawGenres) {
      if (entry is String) {
        addGenre(entry);
      } else if (entry is Map) {
        addGenre(entry['name'] ?? entry['Name']);
      }
      if (result.length >= 3) break;
    }
  }

  if (result.isEmpty) {
    final rawGenre = album['genre'];
    if (rawGenre is String) {
      addGenre(rawGenre);
    }
  }

  if (result.isEmpty) return null;
  return result.take(3).join(' / ');
}

class RemoteLibraryAlbumCard extends ConsumerStatefulWidget {
  final RemoteServer server;
  final String password;
  final Map<String, dynamic> album;
  final String albumId;
  final String title;
  final String artist;
  final String? coverId;
  final int? songCount;
  final int? year;
  final int index;
  final bool isSelected;
  final bool isSelectionMode;
  final List<Map<String, dynamic>> filteredAlbums;
  final Set<String> selectedAlbumIds;
  final int? lastAlbumAnchorIndex;
  final bool isPortrait;
  final FolderZoomLayoutMetrics metrics;
  final void Function(Set<String> keys) onSetSelection;
  final void Function(String albumId) onToggleSelection;
  final void Function(int? index) onUpdateAnchor;
  final VoidCallback onPlayAlbumDirectly;

  const RemoteLibraryAlbumCard({
    super.key,
    required this.server,
    required this.password,
    required this.album,
    required this.albumId,
    required this.title,
    required this.artist,
    required this.coverId,
    required this.songCount,
    required this.year,
    required this.index,
    required this.isSelected,
    required this.isSelectionMode,
    required this.filteredAlbums,
    required this.selectedAlbumIds,
    required this.lastAlbumAnchorIndex,
    required this.isPortrait,
    required this.metrics,
    required this.onSetSelection,
    required this.onToggleSelection,
    required this.onUpdateAnchor,
    required this.onPlayAlbumDirectly,
  });

  @override
  ConsumerState<RemoteLibraryAlbumCard> createState() =>
      _RemoteLibraryAlbumCardState();
}

class _RemoteLibraryAlbumCardState
    extends ConsumerState<RemoteLibraryAlbumCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final metrics = widget.metrics;
    final gridMorph = metrics.gridMorph;
    final isGridTarget = metrics.isGridTarget;
    final isPortrait = metrics.isPortrait;

    final coverRadiusValue = lerpDouble(8.0, 12.0, gridMorph)!;
    final coverRadius = BorderRadius.circular(coverRadiusValue);

    final coverWidget = RemoteArtworkWidget(
      server: widget.server,
      password: widget.password,
      coverArtId: widget.coverId,
      size: 300,
      borderRadius: coverRadius,
    );

    final coverStack = ZoomItemCover(
      metrics: metrics,
      isSelected: widget.isSelected,
      isSelectionMode: widget.isSelectionMode,
      onToggleSelect: () => widget.onToggleSelection(widget.albumId),
      onPlay: widget.onPlayAlbumDirectly,
      child: coverWidget,
    );

    final titleColor = widget.isSelectionMode && widget.isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface;

    final titleStyle = (!isGridTarget
            ? (theme.textTheme.bodyLarge ?? const TextStyle())
            : ((isPortrait
                        ? theme.textTheme.titleSmall
                        : theme.textTheme.titleMedium) ??
                    const TextStyle())
                .copyWith(fontWeight: FontWeight.w600))
        .copyWith(
      color: titleColor,
      fontSize: metrics.renderTitleFontSize,
      height: 1.25,
    );
    final subtitleStyle = (theme.textTheme.bodySmall ?? const TextStyle())
        .copyWith(
      fontSize: metrics.renderSubtitleFontSize,
      height: 1.2,
      color: theme.colorScheme.onSurfaceVariant,
    );
    final infoStyle = (theme.textTheme.bodySmall ?? const TextStyle()).copyWith(
      fontSize: metrics.renderInfoFontSize,
      height: 1.2,
      color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
    );

    final songCountText =
        widget.songCount != null ? l10n.songCount(widget.songCount!) : null;
    final yearText =
        (widget.year != null && widget.year! > 0) ? '${widget.year}' : null;
    final genresText = formatRemoteAlbumGenresText(widget.album);
    final portraitInfoText = [
      ?songCountText,
      ?yearText,
      ?genresText,
    ].join(' | ');
    final double badgeColWidth =
        (yearText != null && yearText.length > 6) ? 92.0 : 60.0;

    final listCoverSize = getFolderListCoverSize(metrics.animatedZoomScale);
    final coverProgress = (listCoverSize / 40.0).clamp(0.0, 1.0);
    final selectionOffset = (widget.isSelectionMode && gridMorph < 0.5)
        ? (28.0 * (1.0 - coverProgress))
        : 0.0;

    final scaffold = ZoomItemScaffold(
      metrics: metrics,
      cover: coverStack,
      textColumn: ZoomMediaItemContent(
        metrics: metrics,
        childIndex: widget.index,
        titleBuilder: (style, _) => Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
        gridSubtitleText: widget.artist,
        portraitSubtitleText: widget.artist,
        portraitInfoText: portraitInfoText,
        landscapeSubtitleText: widget.artist,
        landscapeMiddleText: genresText,
        landscapeBadgeText: yearText,
        landscapeTrailingText: songCountText ?? '',
        landscapeTrackColWidth: 0.0,
        landscapeBadgeColWidth: badgeColWidth,
        landscapeTrailingColWidth: 76.0,
        titleStyle: titleStyle,
        subtitleStyle: subtitleStyle,
        infoStyle: infoStyle,
      ),
      titleColor: titleColor,
      listTitleFontWeight: FontWeight.normal,
      isSelected: widget.isSelected,
      isSelectionMode: widget.isSelectionMode,
      selectionOffset: selectionOffset,
      wrapHoverableCard: false,
      onTap: () {
        SelectionActionHelper.handleItemTap(
          index: widget.index,
          itemKey: widget.albumId,
          items: widget.filteredAlbums,
          keySelector: (a) => a['id'] as String? ?? '',
          isSelectionMode: widget.isSelectionMode,
          selectedKeys: widget.selectedAlbumIds,
          lastAnchorIndex: widget.lastAlbumAnchorIndex,
          onUpdateAnchor: widget.onUpdateAnchor,
          onSetSelection: widget.onSetSelection,
          onToggleSelection: widget.onToggleSelection,
          onNormalTap: () {
            RemoteLibraryNavUtils.openAlbum(
              context,
              server: widget.server,
              password: widget.password,
              albumId: widget.albumId,
              albumName: widget.title,
              artistName: widget.artist,
              coverArtId: widget.coverId,
            );
          },
        );
      },
      onLongPress: () {
        widget.onUpdateAnchor(widget.index);
        widget.onToggleSelection(widget.albumId);
      },
      onSecondaryTapDown: (details) {
        if (!widget.isSelectionMode) {
          showRemoteAlbumContextMenu(
            context: context,
            globalPosition: details.globalPosition,
            ref: ref,
            server: widget.server,
            password: widget.password,
            albumId: widget.albumId,
            albumTitle: widget.title,
            artistName: widget.artist,
            coverArtId: widget.coverId,
            onViewDetails: () {
              RemoteLibraryNavUtils.openAlbum(
                context,
                server: widget.server,
                password: widget.password,
                albumId: widget.albumId,
                albumName: widget.title,
                artistName: widget.artist,
                coverArtId: widget.coverId,
              );
            },
            onMultiSelect: widget.isSelectionMode
                ? null
                : () {
                    widget.onUpdateAnchor(widget.index);
                    widget.onToggleSelection(widget.albumId);
                  },
          );
        }
      },
      fallbackLeadingWhenNoCover: widget.isSelectionMode && gridMorph < 0.5
          ? Checkbox(
              value: widget.isSelected,
              onChanged: (_) => widget.onToggleSelection(widget.albumId),
              fillColor: WidgetStateProperty.all(Colors.white),
              checkColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            )
          : null,
    );

    final cardContent = MouseRegion(
      onEnter: (_) {
        if (isGridTarget && !_isHovered) setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (_isHovered) setState(() => _isHovered = false);
      },
      cursor: SystemMouseCursors.click,
      child: isGridTarget ? HoverableCard(child: scaffold) : scaffold,
    );

    return DraggableRemoteAlbumItem(
      server: widget.server,
      albumId: widget.albumId,
      title: widget.title,
      artist: widget.artist,
      songCount: widget.songCount,
      isSelectionMode: widget.isSelectionMode,
      isSelected: widget.isSelected,
      selectedAlbumIds: widget.selectedAlbumIds,
      child: cardContent,
    );
  }
}

typedef NavidromeAlbumsToolbar = RemoteLibraryAlbumsToolbar;
typedef NavidromeAlbumsView = RemoteLibraryAlbumsView;
typedef NavidromeAlbumCard = RemoteLibraryAlbumCard;
