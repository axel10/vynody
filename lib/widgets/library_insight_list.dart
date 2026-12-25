import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../utils/app_icons.dart';
import 'library_large_title.dart';
import 'package:vynody/models/album_summary.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/pages/album_detail_page.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/library/library_insights_service.dart';
import 'package:vynody/player/library/library_overview_providers.dart';
import 'package:vynody/utils/alphabet_index_utils.dart';
import 'package:vynody/utils/app_orientation_manager.dart';
import 'package:vynody/utils/song_context_menu_utils.dart';
import 'alphabet_index_bar.dart';
import 'album_context_menu.dart';
import 'album_zoom_item.dart';
import 'draggable_album_item.dart';
import 'draggable_song_item.dart';
import 'folder_layout_utils.dart';
import 'folder_zoom_gesture_layer.dart';
import 'frosted_header_bar.dart';
import 'library_action_bar.dart';
import 'library_header_actions.dart';
import 'library_search_field.dart';
import 'library_selection_panel.dart';
import 'library_selection_scope.dart';
import 'library_toolbar_buttons.dart';
import 'library_zoom_popover.dart';
import 'playback_ui_tuning.dart';
import 'section_type_toggle.dart';
import 'song_zoom_item.dart';
import 'package:vynody/widgets/artwork_reveal_scope.dart';

/// 洞察页统一列表（最近播放 / 最多播放 / 最近添加 / 已评分共用）。
///
/// 单曲与专辑两种展示共用同一个 Widget 类型与同一套 State：
/// - 切换「单曲 / 专辑」只替换 body 的 sliver，[CustomScrollView]、[ScrollController]、
///   搜索词与搜索展开状态、多选状态全部保活，不会整页重建（旧实现是两个不同的
///   Widget 类型互相替换，切换时滚动位置与搜索词都会被清空，视觉上闪一下）。
/// - 单曲行按视口懒构建（[SliverFixedExtentList]），专辑行同样懒构建（[SliverList]），
///   避免一次性构建数百行（含每行 `SongThumbnail` 的同步 `existsSync`）。
class LibraryInsightList extends ConsumerStatefulWidget {
  const LibraryInsightList({
    super.key,
    required this.type,
    required this.title,
    this.subtitle,
    required this.emptyText,
    required this.selectionScope,
    this.songs = const <LibraryInsightSongEntry>[],
    this.albums = const <TimeMachineAlbumEntry>[],
    this.isLoading = false,
    this.loadError,
    this.centerAction,
    this.headerTrailing,
    this.headerAction,
    this.extraActions = const <LibraryToolbarAction>[],
    this.customFilterBar,
    this.showTimeRange = false,
    this.selectedRange = LibraryTimeRange.allTime,
    this.onRangeChanged,
    this.showRankIndex = false,
    this.hideTrailingOnPhone = false,
    this.songTrailing,
    this.albumTrailing,
    this.songTrailingWidth = 96.0,
    this.albumTrailingWidth = 96.0,
    this.contentTopPadding = 0.0,
    this.contentLeftPadding = 0.0,
    this.showBackButton = true,
    this.onBack,
    this.alphabetLabelSelector,
    this.alphabetSortAscending = true,
    this.songCoverBuilder,
    this.albumCoverBuilder,
    this.onAlbumTap,
    this.onSongContextMenu,
    this.onAlbumContextMenu,
    this.albumSubtitleBuilder,
    this.onPlayAllOverride,
    this.onShufflePlayOverride,
    this.onRefresh,
    this.onLoadMore,
    this.isLoadingMore = false,
    this.enableSelection = true,
    this.showRemoteBadge = true,
  });

  /// 当前展示单曲还是专辑。只影响 body 与计数文案，不影响 Widget 类型。
  final SectionItemType type;
  final String title;
  final String? subtitle;
  final String emptyText;

  /// 多选作用域：四类洞察页各自独立，避免同一 IndexedStack 内互相串选。
  final LibrarySelectionScope selectionScope;

  final List<LibraryInsightSongEntry> songs;
  final List<TimeMachineAlbumEntry> albums;

  /// 首次加载中（还没有任何数据）。reload 时上游已有旧值，不应传 true。
  final bool isLoading;
  final String? loadError;

  final Widget? centerAction;
  final Widget? headerTrailing;
  final Widget? headerAction;

  /// 竖屏「更多」菜单里的附加动作（排序、时间范围等）。
  ///
  /// [headerTrailing] / [headerAction] 是任意 Widget，只能平铺在横屏动作行里；
  /// 竖屏要折叠进「更多」，就必须以 [LibraryToolbarAction] 的形式给出。
  /// 两者可以并存：横屏用 Widget、竖屏用这里（例如时间范围既有下拉控件、
  /// 又要在菜单里展开成四个选项）。
  final List<LibraryToolbarAction> extraActions;

  final Widget? customFilterBar;
  final bool showTimeRange;
  final LibraryTimeRange selectedRange;
  final ValueChanged<LibraryTimeRange>? onRangeChanged;

  /// 是否显示「01、02…」排名序号；最近播放 / 最近添加这类非排行视图可关闭。
  final bool showRankIndex;

  /// 手机屏幕宽度下是否整行隐藏行尾指标（播放次数 / 入库日期等）。
  ///
  /// 手机竖屏一行只有两三百个逻辑像素，行尾指标要吃满 140.0 的预留宽度，
  /// 歌名与艺术家会被挤成省略号。打开后手机上不再预留 trailingWidth（140.0），
  /// 文本列直接铺到行尾；平板 / 桌面宽度仍按原样展示。
  final bool hideTrailingOnPhone;

  final Widget Function(BuildContext, LibraryInsightSongEntry)? songTrailing;
  final Widget Function(BuildContext, TimeMachineAlbumEntry)? albumTrailing;

  /// 单曲行尾为 [songTrailing] 预留的宽度，默认 96.0（播放次数 / 日期两行文案）。
  ///
  /// 行尾内容窄（例如只是「★ 4」这种评级）时必须同步调小，否则预留宽度与实际
  /// 内容之间的差额会变成文本列与行尾之间的一块空白。
  final double songTrailingWidth;

  /// 专辑行尾为 [albumTrailing] 预留的宽度，默认 96.0。
  final double albumTrailingWidth;

  final double contentTopPadding;
  final double contentLeftPadding;
  final bool showBackButton;
  final bool alphabetSortAscending;
  final VoidCallback? onBack;

  /// 非空时在单曲列表满足条数阈值后显示右侧字母索引条。
  final String Function(LibraryInsightSongEntry)? alphabetLabelSelector;

  /// 自定义单曲封面（如远程曲目）。
  final Widget Function(BuildContext, LibraryInsightSongEntry)? songCoverBuilder;

  /// 自定义专辑封面（如远程专辑）。
  final Widget Function(BuildContext, TimeMachineAlbumEntry)? albumCoverBuilder;

  /// 自定义专辑点击（如打开远程专辑详情）。
  final void Function(TimeMachineAlbumEntry)? onAlbumTap;

  /// 自定义单曲右键菜单。
  final void Function(BuildContext, Offset, LibraryInsightSongEntry)?
      onSongContextMenu;

  /// 自定义专辑右键菜单。
  final void Function(BuildContext, Offset, TimeMachineAlbumEntry)?
      onAlbumContextMenu;

  /// 自定义专辑副标题。
  final String Function(BuildContext, TimeMachineAlbumEntry)?
      albumSubtitleBuilder;

  /// 覆盖默认「播放全部 / 随机播放」，参数为当前筛选后的可见单曲与专辑列表。
  final void Function(
    List<LibraryInsightSongEntry> visibleSongs,
    List<TimeMachineAlbumEntry> visibleAlbums,
  )? onPlayAllOverride;
  final void Function(
    List<LibraryInsightSongEntry> visibleSongs,
    List<TimeMachineAlbumEntry> visibleAlbums,
  )? onShufflePlayOverride;

  /// 下拉刷新与滚动加载更多（远程列表分页）。
  final Future<void> Function()? onRefresh;
  final VoidCallback? onLoadMore;
  final bool isLoadingMore;

  /// 是否允许长按/右键进入本地多选面板（远程页可关闭）。
  final bool enableSelection;

  /// 是否在歌曲封面上显示远程媒体库角标。
  final bool showRemoteBadge;

  @override
  ConsumerState<LibraryInsightList> createState() => _LibraryInsightListState();
}

class _LibraryInsightListState extends ConsumerState<LibraryInsightList>
    with SelectionStateMixin<LibraryInsightList, String> {
  @override
  LibrarySelectionScope get selectionScope => widget.selectionScope;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _headerKey = GlobalKey();
  FolderZoomLayoutMetrics? _latestMetrics;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  bool _isSearchExpanded = false;

  /// 专辑行每次渲染都要 [TimeMachineAlbumEntry.toAlbumSummary]（含 firstWhere 与
  /// 曲目时长求和）。按 stableId 缓存，避免每帧 × 每行重算。
  final Map<String, AlbumSummary> _albumSummaryCache = <String, AlbumSummary>{};

  bool get _isAlbums => widget.type == SectionItemType.albums;

  @override
  void didUpdateWidget(covariant LibraryInsightList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.albums, widget.albums)) {
      _albumSummaryCache.clear();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<LibraryInsightSongEntry> _filterSongs(
    List<LibraryInsightSongEntry> items,
  ) {
    if (_searchQuery.isEmpty) return items;
    final q = _searchQuery.toLowerCase();
    return items.where((entry) {
      final song = entry.song;
      return song.displayName.toLowerCase().contains(q) ||
          (song.artist ?? '').toLowerCase().contains(q) ||
          (song.album ?? '').toLowerCase().contains(q);
    }).toList();
  }

  List<TimeMachineAlbumEntry> _filterAlbums(List<TimeMachineAlbumEntry> items) {
    if (_searchQuery.isEmpty) return items;
    final q = _searchQuery.toLowerCase();
    return items.where((entry) {
      return entry.album.toLowerCase().contains(q) ||
          entry.artist.toLowerCase().contains(q);
    }).toList();
  }

  AlbumSummary _summaryFor(TimeMachineAlbumEntry entry) =>
      _albumSummaryCache.putIfAbsent(entry.stableId, entry.toAlbumSummary);

  /// 收集专辑条目下的全部曲目并去重（多选面板按歌曲维度操作）。
  List<MusicFile> _collectSongs(Iterable<TimeMachineAlbumEntry> entries) {
    final seenPaths = <String>{};
    final songs = <MusicFile>[];
    for (final entry in entries) {
      for (final song in entry.songs) {
        if (seenPaths.add(song.path)) songs.add(song);
      }
    }
    return songs;
  }

  /// 展开搜索。从滚动后浮出的胶囊「更多」里触发时页头已滚出视口，
  /// 必须先把列表滚回顶部，否则输入框出现在看不见的地方。
  void _openSearch() {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
    setState(() => _isSearchExpanded = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocusNode.requestFocus();
    });
  }

  void _openAlbum(TimeMachineAlbumEntry entry) {
    if (widget.onAlbumTap != null) {
      widget.onAlbumTap!(entry);
      return;
    }
    if (entry.songs.isEmpty) return;
    final album = _summaryFor(entry);
    pushAlbumDetailPage<void>(
      context,
      album: album,
      settings: RouteSettings(name: 'album_detail_${album.id}'),
    );
  }

  /// 播放全部 / 随机播放：曲目在点击时才展开，避免每帧把几百张专辑的全部曲目
  /// `expand` 成一个大列表。
  void _playAll(
    List<LibraryInsightSongEntry> songs,
    List<TimeMachineAlbumEntry> albums, {
    bool shuffle = false,
  }) {
    if (shuffle && widget.onShufflePlayOverride != null) {
      widget.onShufflePlayOverride!(songs, albums);
      return;
    }
    if (!shuffle && widget.onPlayAllOverride != null) {
      widget.onPlayAllOverride!(songs, albums);
      return;
    }
    final playable = _isAlbums
        ? albums.expand((entry) => entry.songs).toList()
        : [for (final entry in songs) entry.song];
    if (playable.isEmpty) return;
    if (shuffle) playable.shuffle();
    ref.read(audioServiceProvider).playPlaylist(playable);
  }

  Widget _buildSearchField(ThemeData theme, AppLocalizations l10n) {
    return LibrarySearchField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      hintText: l10n.search,
      query: _searchQuery,
      onChanged: (val) {
        setState(() {
          _searchQuery = val.trim();
        });
      },
      onClear: () {
        _searchController.clear();
        setState(() {
          _searchQuery = '';
        });
      },
    );
  }

  String _timeRangeLabel(AppLocalizations l10n, LibraryTimeRange range) {
    return switch (range) {
      LibraryTimeRange.allTime => l10n.allTime,
      LibraryTimeRange.last7Days => l10n.pastWeek,
      LibraryTimeRange.last30Days => l10n.pastMonth,
      LibraryTimeRange.last90Days => l10n.past90Days,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final audio = ref.read(audioServiceProvider);
    final currentMusic = ref.watch(audioCurrentMusicProvider);

    // 依赖必须在本层的 build 里建立：真正注册发生在下面 LayoutBuilder 的
    // builder 中，那里再去依赖祖先会跨越 build 阶段。
    final headerActionsScope = LibraryHeaderActionsScope.maybeOf(context);

    final visibleSongs = _isAlbums
        ? const <LibraryInsightSongEntry>[]
        : _filterSongs(widget.songs);
    final visibleAlbums = _isAlbums
        ? _filterAlbums(widget.albums)
        : const <TimeMachineAlbumEntry>[];
    final visibleCount = _isAlbums ? visibleAlbums.length : visibleSongs.length;
    final sourceEmpty = _isAlbums ? widget.albums.isEmpty : widget.songs.isEmpty;

    final selectionMode = isSelectionMode;
    final visibleKeys = _isAlbums
        ? [for (final entry in visibleAlbums) entry.stableId]
        : [for (final entry in visibleSongs) entry.song.path];

    final selectedSongs = selectionMode
        ? (_isAlbums
              ? _collectSongs(
                  visibleAlbums.where((entry) => isSelected(entry.stableId)),
                )
              : [
                  for (final entry in visibleSongs)
                    if (isSelected(entry.song.path)) entry.song,
                ])
        : const <MusicFile>[];
    final allSongsInView = selectionMode
        ? (_isAlbums
              ? _collectSongs(visibleAlbums)
              : [for (final entry in visibleSongs) entry.song])
        : const <MusicFile>[];

    final countLabel = _isAlbums
        ? l10n.albumCount(visibleCount)
        : l10n.songCount(visibleCount);

    // 洞察页的「专辑」与「单曲」各自独立记忆视图档位（7 档全开，支持列表与网格切换）。
    final currentScope = _isAlbums
        ? LibraryZoomScope.insightAlbum
        : LibraryZoomScope.song;
    final zoomScale = ref.watch(
      settingsServiceProvider.select((s) => s.zoomScaleFor(currentScope)),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isPortrait =
            MediaQuery.orientationOf(context) == Orientation.portrait;
        final availableWidth = constraints.maxWidth - widget.contentLeftPadding;
        final contentWidth = math.min(availableWidth, kFolderPageMaxWidth);

        final subtitleText =
            _searchQuery.isNotEmpty ? countLabel : widget.subtitle;

        final largeTitleBlock = LibraryLargeTitle(
          title: widget.title,
          countLabel: subtitleText,
          showBackButton: widget.showBackButton,
          onBack: widget.onBack,
        );

        final canPlayAll = _isAlbums
            ? (widget.onPlayAllOverride != null ||
                      widget.onShufflePlayOverride != null
                  ? visibleCount > 0
                  : visibleAlbums.any((e) => e.songs.isNotEmpty))
            : visibleCount > 0;

        final playAllButton = libraryToolbarIconButton(
          tooltip: l10n.playAll,
          icon: AppIcons.pick(AppIcons.play, Icons.play_arrow_rounded),
          onPressed: canPlayAll
              ? () => _playAll(visibleSongs, visibleAlbums)
              : null,
        );

        final shufflePlayButton = libraryToolbarIconButton(
          tooltip: l10n.shufflePlay,
          icon: AppIcons.pick(AppIcons.shuffle, Icons.shuffle_rounded),
          onPressed: canPlayAll
              ? () => _playAll(visibleSongs, visibleAlbums, shuffle: true)
              : null,
        );

        final zoomButton = LibraryZoomButton(scope: currentScope);

        // 竖屏动作行与滚动后浮出的顶栏胶囊共用这一份清单：
        // 播放全部 / 随机 / 搜索在页头常驻，其余（时间范围、排序、视图档位）
        // 与分类页一样折叠进「更多」。
        final resolvedActions = <LibraryToolbarAction>[
          LibraryToolbarAction(
            icon: AppIcons.pick(AppIcons.play, Icons.play_arrow_rounded),
            label: l10n.playAll,
            onPressed: canPlayAll
                ? () => _playAll(visibleSongs, visibleAlbums)
                : null,
          ),
          LibraryToolbarAction(
            icon: AppIcons.pick(AppIcons.shuffle, Icons.shuffle_rounded),
            label: l10n.shufflePlay,
            onPressed: canPlayAll
                ? () => _playAll(visibleSongs, visibleAlbums, shuffle: true)
                : null,
          ),
          LibraryToolbarAction(
            icon: AppIcons.pick(AppIcons.search, Icons.search_rounded),
            label: l10n.search,
            onPressed: _openSearch,
          ),
          ...widget.extraActions,
          LibraryToolbarAction(
            icon: AppIcons.pick(AppIcons.grid, Icons.grid_view_rounded),
            label: l10n.listView,
            wideButton: zoomButton,
            menuEntries: (ctx) => [
              libraryToolbarMenuEntry(
                context: ctx,
                icon: AppIcons.pick(AppIcons.grid, Icons.grid_view_rounded),
                label: l10n.listView,
                onTap: () => showLibraryZoomPopover(ctx, scope: currentScope),
              ),
            ],
          ),
        ];
        headerActionsScope?.controller.register(
          headerActionsScope.tabIndex,
          resolvedActions,
        );
        final headerWidget = FrostedHeaderBar(
            frosted: !isPortrait,
            child: LayoutBuilder(
              builder: (context, headerConstraints) {
                final isWide = !isPortrait || headerConstraints.maxWidth >= 600;

                return Container(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, isWide ? 8 : 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isWide) ...[
                        Row(
                          children: [
                            largeTitleBlock,
                            // 横屏下「单曲 / 专辑」切换紧贴标题右侧，与标题同一行，
                            // 不再单独占一行把列表往下压。
                            //
                            // 只能进 Row 的判据是「真横屏」（!isPortrait），不能用
                            // isWide：竖屏但窗口够宽时 isWide 也为 true，而竖屏下
                            // SectionTypeToggle 是 fullWidth（内部 width: double.infinity），
                            // Row 传给子项的是无界宽约束，会抛
                            // 「BoxConstraints forces an infinite width」并让整棵
                            // viewport 连带 layout/paint 全挂。
                            if (!isPortrait && widget.centerAction != null) ...[
                              const SizedBox(width: 16),
                              widget.centerAction!,
                            ],
                            const SizedBox(width: 16),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 280),
                                  child: _buildSearchField(theme, l10n),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                playAllButton,
                                shufflePlayButton,
                                if (widget.headerTrailing != null) ...[
                                  const SizedBox(width: 6),
                                  widget.headerTrailing!,
                                ],
                                if (widget.headerAction != null) ...[
                                  const SizedBox(width: 6),
                                  widget.headerAction!,
                                ],
                                const SizedBox(width: 6),
                                zoomButton,
                              ],
                            ),
                          ],
                        ),
                        // 竖屏但窗口较宽仍走 isWide 时，切换保持在标题下方整行铺开。
                        if (isPortrait && widget.centerAction != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: widget.centerAction!,
                          ),
                        ],
                      ] else ...[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            largeTitleBlock,
                            const SizedBox(height: 8),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(opacity: animation, child: child);
                              },
                              child: (_isSearchExpanded || _searchQuery.isNotEmpty)
                                  ? Row(
                                      key: const ValueKey('insight_header_search_active'),
                                      children: [
                                        Expanded(child: _buildSearchField(theme, l10n)),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          tooltip: l10n.cancel,
                                          icon: Icon(
                                            AppIcons.pick(AppIcons.close, Icons.close_rounded),
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {
                                              _searchQuery = '';
                                              _isSearchExpanded = false;
                                            });
                                            _searchFocusNode.unfocus();
                                          },
                                        ),
                                      ],
                                    )
                                  : Row(
                                      key: const ValueKey('insight_header_actions_normal'),
                                      children: [
                                        playAllButton,
                                        shufflePlayButton,
                                        libraryToolbarIconButton(
                                          icon: AppIcons.pick(
                                            AppIcons.search,
                                            Icons.search_rounded,
                                          ),
                                          tooltip: l10n.search,
                                          onPressed: _openSearch,
                                        ),
                                        const Spacer(),
                                        // 竖屏一律折叠：时间范围 / 排序 / 视图档位
                                        // 全部进「更多」，与分类页 LibraryActionBar 同口径。
                                        libraryToolbarMoreButton(
                                          actions: () => resolvedActions,
                                        ),
                                      ],
                                    ),
                            ),
                            if (widget.centerAction != null) ...[
                              const SizedBox(height: 8),
                              Center(child: widget.centerAction!),
                            ],
                          ],
                        ),
                      ],
                      if (widget.showTimeRange) ...[
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: [
                              for (int i = 0; i < LibraryTimeRange.values.length; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                ChoiceChip(
                                  label: Text(_timeRangeLabel(l10n, LibraryTimeRange.values[i])),
                                  selected: widget.selectedRange == LibraryTimeRange.values[i],
                                  onSelected: (_) => widget.onRangeChanged?.call(LibraryTimeRange.values[i]),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ] else if (widget.customFilterBar != null) ...[
                        const SizedBox(height: 16),
                        widget.customFilterBar!,
                      ],
                    ],
                  ),
                );
              },
            ),
          );

        final bodySlivers = _buildBodySlivers(
          context: context,
          theme: theme,
          l10n: l10n,
          audio: audio,
          currentMusic: currentMusic,
          visibleSongs: visibleSongs,
          visibleAlbums: visibleAlbums,
          visibleKeys: visibleKeys,
          selectionMode: selectionMode,
          sourceEmpty: sourceEmpty,
          zoomScale: zoomScale,
          contentWidth: contentWidth,
          isPortrait: isPortrait,
        );

        Widget wrapRefresh(Widget scrollView, {double edgeOffset = 0.0}) {
          if (widget.onRefresh == null) return scrollView;
          return RefreshIndicator(
            edgeOffset: edgeOffset,
            onRefresh: widget.onRefresh!,
            child: scrollView,
          );
        }

        final mainContent = Padding(
          padding: EdgeInsets.only(left: widget.contentLeftPadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kFolderPageMaxWidth),
              child: FolderZoomGestureLayer(
                scope: currentScope,
                child: isPortrait
                    ? wrapRefresh(
                        ArtworkRevealScope(
child: CustomScrollView(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          slivers: [
                            if (widget.contentTopPadding > 0)
                              SliverToBoxAdapter(
                                child: SizedBox(height: widget.contentTopPadding),
                              ),
                            SliverToBoxAdapter(
                              child: KeyedSubtree(
                                key: _headerKey,
                                child: headerWidget,
                              ),
                            ),
                            ...bodySlivers,
                          ],
                        ),
),
                        edgeOffset: widget.contentTopPadding,
                      )
                    : FrostedOverlayHeaderStack(
                        topPadding: widget.contentTopPadding,
                        header: headerWidget,
                        bodyBuilder: (context, headerHeight) => wrapRefresh(
                          ArtworkRevealScope(
child: CustomScrollView(
                            controller: _scrollController,
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            slivers: [
                              SliverToBoxAdapter(
                                child: SizedBox(height: headerHeight),
                              ),
                              ...bodySlivers,
                            ],
                          ),
),
                          edgeOffset: headerHeight,
                        ),
                      ),
              ),
            ),
          ),
        );

        final showAlphabetBar = widget.alphabetLabelSelector != null &&
            !_isAlbums &&
            visibleSongs.length >= 12;
        final alphabetIndexMap = showAlphabetBar
            ? buildAlphabetIndexMap(visibleSongs, widget.alphabetLabelSelector!)
            : const <String, int>{};
        final bottomOffset = MiniPlayerUiTuning.getListBottomPadding(
          context,
          hasPlayingMusic: currentMusic != null,
          isSelectionMode: selectionMode,
        );

        return Stack(
          children: [
            NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollStartNotification &&
                    notification.dragDetails != null &&
                    _searchFocusNode.hasFocus) {
                  _searchFocusNode.unfocus();
                }
                if (widget.onLoadMore != null &&
                    notification.metrics.pixels >=
                        notification.metrics.maxScrollExtent - 300) {
                  widget.onLoadMore!();
                }
                return false;
              },
              child: mainContent,
            ),
            if (showAlphabetBar)
              AlphabetIndexBar(
                availableLetters: alphabetIndexMap.keys.toSet(),
                ascending: widget.alphabetSortAscending,
                topPadding:
                    widget.contentTopPadding + (isPortrait ? 12.0 : 72.0),
                bottomPadding: isPortrait
                    ? portraitAlphabetIndexBarBottomPadding(
                        context,
                        topPadding: widget.contentTopPadding + 12.0,
                      )
                    : bottomOffset + 8.0,
                onLetterSelected: (letter) {
                  final metrics = _latestMetrics;
                  final idx = alphabetIndexMap[letter];
                  if (metrics == null ||
                      idx == null ||
                      !_scrollController.hasClients) {
                    return;
                  }
                  final leadingOffset = isPortrait
                      ? widget.contentTopPadding +
                          measureWidgetHeight(_headerKey, fallback: 112.0) +
                          4.0
                      : 4.0;
                  final targetOffset = computeZoomGridItemOffset(
                    itemIndex: idx,
                    metrics: metrics,
                    leadingOffset: leadingOffset,
                  );
                  final maxExtent = _scrollController.position.maxScrollExtent;
                  _scrollController.jumpTo(targetOffset.clamp(0.0, maxExtent));
                },
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                reverseDuration: const Duration(milliseconds: 200),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final offsetAnimation = Tween<Offset>(
                    begin: const Offset(0, 1.0),
                    end: Offset.zero,
                  ).animate(animation);
                  return SlideTransition(position: offsetAnimation, child: child);
                },
                child: isSelectionMode
                    ? LibrarySelectionPanel(
                        key: const ValueKey('library-insight-selection-panel'),
                        selectedSongs: selectedSongs,
                        allSongs: allSongsInView,
                        title: _isAlbums
                            ? l10n.selectedAlbumsCount(selectedCount)
                            : null,
                        onToggleSelectAll: () => toggleSelectAll(visibleKeys),
                        onCancel: cancelSelection,
                      )
                    : const SizedBox.shrink(key: ValueKey('library-insight-selection-panel-hidden')),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildBodySlivers({
    required BuildContext context,
    required ThemeData theme,
    required AppLocalizations l10n,
    required AudioService audio,
    required MusicFile? currentMusic,
    required List<LibraryInsightSongEntry> visibleSongs,
    required List<TimeMachineAlbumEntry> visibleAlbums,
    required List<String> visibleKeys,
    required bool selectionMode,
    required bool sourceEmpty,
    required double zoomScale,
    required double contentWidth,
    required bool isPortrait,
  }) {
    if (sourceEmpty) {
      if (widget.isLoading) {
        return const [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          ),
        ];
      }
      if (widget.loadError != null) {
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  widget.loadError!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ];
      }
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                widget.emptyText,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ];
    }

    final visibleCount = _isAlbums ? visibleAlbums.length : visibleSongs.length;
    if (visibleCount == 0) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AppIcons.pick(AppIcons.search, Icons.search_off_rounded),
                    size: 48,
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.noMatchingResults,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                    icon: Icon(
                      AppIcons.pick(AppIcons.close, Icons.clear_rounded),
                      size: AppIcons.isDesktopPlatform ? 16 : 18,
                    ),
                    label: Text(l10n.clearSearch),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    final slivers = _isAlbums
        ? _buildAlbumSlivers(
            context: context,
            theme: theme,
            l10n: l10n,
            audio: audio,
            currentMusic: currentMusic,
            albums: visibleAlbums,
            visibleKeys: visibleKeys,
            selectionMode: selectionMode,
            zoomScale: zoomScale,
            contentWidth: contentWidth,
            isPortrait: isPortrait,
          )
        : _buildSongSlivers(
            context: context,
            theme: theme,
            l10n: l10n,
            audio: audio,
            currentMusic: currentMusic,
            songs: visibleSongs,
            visibleKeys: visibleKeys,
            selectionMode: selectionMode,
            zoomScale: zoomScale,
            contentWidth: contentWidth,
            isPortrait: isPortrait,
          );
    if (!widget.isLoadingMore) return slivers;
    return [
      ...slivers,
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildSongSlivers({
    required BuildContext context,
    required ThemeData theme,
    required AppLocalizations l10n,
    required AudioService audio,
    required MusicFile? currentMusic,
    required List<LibraryInsightSongEntry> songs,
    required List<String> visibleKeys,
    required bool selectionMode,
    required double zoomScale,
    required double contentWidth,
    required bool isPortrait,
  }) {
    final playableSongs = [for (final entry in songs) entry.song];
    final bottomPadding = MiniPlayerUiTuning.getListBottomPadding(
      context,
      hasPlayingMusic: currentMusic != null,
      isSelectionMode: selectionMode,
    );

    // 手机宽度下不预留行尾宽度：文本列铺满整行。
    final hideTrailing = widget.hideTrailingOnPhone &&
        MediaQuery.sizeOf(context).shortestSide <
            AppOrientationManager.tabletShortestSideBreakpoint;

    return [
      FolderZoomSliverBuilder(
        zoomScale: snapFolderZoomScale(zoomScale),
        width: contentWidth,
        builder: (context, metrics) {
          _latestMetrics = metrics;
          final hPad = folderContentHorizontalPadding(
            isPortrait: isPortrait,
            gridMorph: metrics.gridMorph,
          );

          return SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, 4, hPad, bottomPadding),
            sliver: SliverGrid(
              gridDelegate: SliverAnimatedZoomGridDelegate(metrics: metrics),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final entry = songs[index];
                  final song = entry.song;
                  final isCurrent = currentMusic?.path == song.path;
                  final isAudioPlaying = ref.watch(audioIsPlayingProvider);
                  final isSelected = this.isSelected(song.path);

                  final trailing = (!hideTrailing && widget.songTrailing != null)
                      ? widget.songTrailing!(context, entry)
                      : null;

                  return DraggableSongItem(
                    song: song,
                    enabled: !selectionMode,
                    child: SongZoomItem(
                      key: ValueKey(song.path),
                      song: song,
                      metrics: metrics,
                      isCurrent: isCurrent,
                      isPlaying: isAudioPlaying,
                      isSelected: isSelected,
                      isSelectionMode: selectionMode,
                      selectedPaths: selectedKeys,
                      trailing: trailing,
                      trailingWidth: trailing != null
                          ? widget.songTrailingWidth
                          : null,
                      customCover: widget.songCoverBuilder?.call(context, entry),
                      showRemoteBadge: widget.showRemoteBadge,
                      onTap: () {
                        handleItemTap(
                          index: index,
                          itemKey: song.path,
                          allKeys: visibleKeys,
                          onNormalTap: () {
                            audio.playPlaylist(
                              playableSongs,
                              initialIndex: index,
                            );
                          },
                        );
                      },
                      onLongPress: !widget.enableSelection
                          ? null
                          : () {
                              lastAnchorIndex = index;
                              if (selectionMode) {
                                toggleSelection(song.path);
                              } else {
                                enterSelectionMode(song.path);
                              }
                            },
                      onSecondaryTapDown: (details) {
                        if (selectionMode) return;
                        if (widget.onSongContextMenu != null) {
                          widget.onSongContextMenu!(
                            context,
                            details.globalPosition,
                            entry,
                          );
                          return;
                        }
                        showSongContextMenu(
                          context,
                          details.globalPosition,
                          song: song,
                          songs: [song],
                          mode: SongContextMenuMode.full,
                          onMultiSelect: widget.enableSelection
                              ? () => enterSelectionMode(song.path)
                              : null,
                        );
                      },
                    ),
                  );
                },
                childCount: songs.length,
              ),
            ),
          );
        },
      ),
    ];
  }

  List<Widget> _buildAlbumSlivers({
    required BuildContext context,
    required ThemeData theme,
    required AppLocalizations l10n,
    required AudioService audio,
    required MusicFile? currentMusic,
    required List<TimeMachineAlbumEntry> albums,
    required List<String> visibleKeys,
    required bool selectionMode,
    required double zoomScale,
    required double contentWidth,
    required bool isPortrait,
  }) {
    final bottomPadding = MiniPlayerUiTuning.getListBottomPadding(
      context,
      hasPlayingMusic: currentMusic != null,
      isSelectionMode: selectionMode,
    );

    // 手机宽度下不预留行尾宽度：文本列铺满整行。
    final hideTrailing = widget.hideTrailingOnPhone &&
        MediaQuery.sizeOf(context).shortestSide <
            AppOrientationManager.tabletShortestSideBreakpoint;

    return [
      FolderZoomSliverBuilder(
        zoomScale: snapFolderZoomScale(zoomScale),
        width: contentWidth,
        builder: (context, metrics) {
          _latestMetrics = metrics;
          final hPad = folderContentHorizontalPadding(
            isPortrait: isPortrait,
            gridMorph: metrics.gridMorph,
          );

          return SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, 4, hPad, bottomPadding),
            sliver: SliverGrid(
              gridDelegate: SliverAnimatedZoomGridDelegate(metrics: metrics),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final entry = albums[index];
                  final album = _summaryFor(entry);
                  final isSelected = this.isSelected(entry.stableId);

                  Widget? trailing;
                  if (!hideTrailing) {
                    trailing = widget.albumTrailing != null
                        ? widget.albumTrailing!(context, entry)
                        : Text(
                            l10n.playCountLabel(entry.totalPlayCount),
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          );
                  }

                  final subtitleText = widget.albumSubtitleBuilder != null
                      ? widget.albumSubtitleBuilder!(context, entry)
                      : (entry.artist.isNotEmpty
                          ? '${entry.artist} • ${l10n.songCount(entry.songs.length)}'
                          : l10n.songCount(entry.songs.length));

                  Widget? titlePrefix;
                  if (widget.showRankIndex) {
                    final rankNum = index + 1;
                    final isTop3 = rankNum <= 3;
                    titlePrefix = Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Text(
                        rankNum.toString().padLeft(2, '0'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isTop3
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.5),
                        ),
                      ),
                    );
                  }

                  return DraggableAlbumItem(
                    album: album,
                    enabled: !selectionMode,
                    child: AlbumZoomItem(
                      album: album,
                      metrics: metrics,
                      index: index,
                      isSelected: isSelected,
                      isSelectionMode: selectionMode,
                      enableHero: false,
                      subtitleText: subtitleText,
                      titlePrefix: titlePrefix,
                      trailing: trailing,
                      trailingWidth: trailing != null ? widget.albumTrailingWidth : null,
                      customCover: widget.albumCoverBuilder?.call(context, entry),
                      onTap: () {
                        handleItemTap(
                          index: index,
                          itemKey: entry.stableId,
                          allKeys: visibleKeys,
                          onNormalTap: () => _openAlbum(entry),
                        );
                      },
                      onLongPress: !widget.enableSelection
                          ? null
                          : () {
                              lastAnchorIndex = index;
                              if (selectionMode) {
                                toggleSelection(entry.stableId);
                              } else {
                                enterSelectionMode(entry.stableId);
                              }
                            },
                      onSecondaryTapDown: (details) {
                        if (selectionMode) return;
                        if (widget.onAlbumContextMenu != null) {
                          widget.onAlbumContextMenu!(
                            context,
                            details.globalPosition,
                            entry,
                          );
                          return;
                        }
                        showAlbumContextMenu(
                          context: context,
                          globalPosition: details.globalPosition,
                          ref: ref,
                          album: album,
                          onMultiSelect: widget.enableSelection
                              ? (id) => enterSelectionMode(id)
                              : null,
                          onViewDetails: () => _openAlbum(entry),
                        );
                      },
                      onPlay: () {
                        if (album.songs.isNotEmpty) {
                          audio.playPlaylist(album.songs);
                        } else {
                          _openAlbum(entry);
                        }
                      },
                    ),
                  );
                },
                childCount: albums.length,
              ),
            ),
          );
        },
      ),
    ];
  }
}

