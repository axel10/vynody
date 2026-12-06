import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import 'package:vynody/models/album_summary.dart';
import 'package:vynody/models/artist_summary.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/playback_source.dart';
import 'package:vynody/player/library/album_library.dart';
import 'package:vynody/player/library/artist_library.dart';
import 'package:vynody/player/metadata/theaudiodb_artist_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/app_log.dart';
import '../widgets/album_context_menu.dart';
import '../widgets/album_sections.dart';
import '../widgets/album_zoom_item.dart';
import '../widgets/artist_avatar.dart';
import '../widgets/cover_flip_detail_host.dart';
import '../widgets/cover_flip_route.dart';
import '../widgets/draggable_album_item.dart';
import '../widgets/folder_layout_utils.dart';
import '../widgets/playback/blurred_artwork_rasterizer.dart';
import '../widgets/remote_media_badge.dart';
import '../widgets/library_selection_panel.dart';
import '../widgets/library_selection_scope.dart';
import '../widgets/library_search_field.dart';
import '../widgets/detail_content_scaffold.dart';
import '../widgets/detail_page_shell.dart';
import '../widgets/library_selection_back_guard.dart';
import 'album_detail_page.dart';

/// 供 FLIP 转场关联列表头像与详情页头像的统一标识。
String artistAvatarFlipTag(String artistKey) => 'artist_avatar:$artistKey';

/// 打开艺术家详情页；当当前上下文存在可见的头像锚点且 [enableFlip] 为 true 时，
/// 自动采用 FLIP 原位反向变换动画，否则无缝回退至标准页面路由。
Future<T?> pushArtistDetailPage<T>(
  BuildContext context, {
  required ArtistSummary artist,
  bool enableFlip = true,
  RouteSettings? settings,
}) {
  final effectiveSettings =
      settings ?? const RouteSettings(name: 'artist_detail');
  final CoverFlipOrigin? origin = enableFlip
      ? CoverFlipRegistry.captureOrigin(
          context,
          tag: artistAvatarFlipTag(artist.queryKey),
        )
      : null;
  if (origin != null) {
    // 同 album：新路由首帧被 HeroController 置 offstage、不绘制，
    // 此处提前隐藏会让头像在点击瞬间空掉一帧。隐藏由 CoverFlipDetailHost
    // 量到目标槽位后统一负责。
    return Navigator.of(context).push<T>(
      CoverFlipPageRoute<T>(
        settings: effectiveSettings,
        origin: origin,
        builder: (_) => ArtistDetailPage(artist: artist, avatarOrigin: origin),
      ),
    );
  }
  return Navigator.of(context).push<T>(
    MaterialPageRoute<T>(
      settings: effectiveSettings,
      builder: (_) => ArtistDetailPage(artist: artist),
    ),
  );
}

class ArtistDetailPage extends StatelessWidget {
  const ArtistDetailPage({
    super.key,
    required this.artist,
    this.onGoBack,
    this.avatarOrigin,
  });

  final ArtistSummary artist;
  final VoidCallback? onGoBack;

  /// 头像 FLIP 快照；为空时按普通页面路由方式直接展示。
  final CoverFlipOrigin? avatarOrigin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final origin = avatarOrigin;

    Widget buildShell(CoverFlipSlot? slot) {
      return LibrarySelectionBackGuard(
        child: DetailPageShell(
          title: artist.name,
          parentTitle: l10n?.artists,
          titleKey: const ValueKey('album_title'),
          alwaysFloatingCapsule: true,
          onGoBack: onGoBack,
          contentBuilder: (context, scrollController, topPadding) =>
              ArtistDetailContent(
            artist: artist,
            scrollController: scrollController,
            topPadding: topPadding,
            coverFlipSlot: slot,
          ),
        ),
      );
    }

    if (origin == null) return buildShell(null);

    return CoverFlipDetailHost(
      origin: origin,
      targetBorderRadiusResolver: (rect) => rect.width / 2,
      coverBuilder: _buildFlightAvatar,
      contentBuilder: (context, slot) => buildShell(slot),
    );
  }

  /// 飞行封面：圆形，带与页头一致的投影（阴影强度随飞行进度淡入）。
  Widget _buildFlightAvatar(double size, double shadowAlphaScale) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: shadowAlphaScale <= 0.001
            ? const []
            : [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: 0.12 * shadowAlphaScale,
                  ),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: ArtistAvatar(
        diameter: size,
        imagePath: artist.cachedImagePath,
        imageUrl: artist.imageUrl,
      ),
    );
  }
}

class ArtistDetailContent extends ConsumerStatefulWidget {
  const ArtistDetailContent({
    super.key,
    required this.artist,
    this.showSelectionPanel = true,
    this.hasBottomPanel = false,
    this.scrollController,
    this.topPadding = 0.0,
    this.coverFlipSlot,
  });

  final ArtistSummary artist;
  final bool showSelectionPanel;
  final bool hasBottomPanel;
  final ScrollController? scrollController;
  final double topPadding;

  /// 页头头像的 FLIP 槽位；为空时直接绘制头像。
  final CoverFlipSlot? coverFlipSlot;

  @override
  ConsumerState<ArtistDetailContent> createState() => _ArtistDetailContentState();
}

class _ArtistDetailContentState extends ConsumerState<ArtistDetailContent>
    with
        SelectionStateMixin<ArtistDetailContent, String>,
        SongSelectionMixin<ArtistDetailContent> {
  @override
  LibrarySelectionScope get selectionScope => LibrarySelectionScope.library;

  String? _cachedImagePath;
  String? _backgroundImagePath;
  bool _isCheckingBackground = false;

  /// 页头背景的兜底图路径（艺术家头像 / 代表封面）。
  ///
  /// 一旦解析出结果就锁住：详情页自己异步补到的头像（`_cachedImagePath`）只该
  /// 更新页头那个圆形头像，不该在飞行落位之后把背景换成另一张图 —— 那一下换图
  /// 就是用户看到的「背景封面瞬间消失再淡入」。只有 Fanart 到达才允许替换背景。
  /// 为 null 表示暂时没有可用兜底图，下次 build 会再试一次（允许「从无到有」补图）。
  String? _heroFallbackPath;
  StreamSubscription<String>? _imageUpdateSub;
  StreamSubscription<String>? _backgroundUpdateSub;

  final AlbumSectionsCache _albumCache = AlbumSectionsCache();

  /// 艺术家内搜索：默认收起，点页头下方的放大镜展开。
  final TextEditingController _queryController = TextEditingController();
  final FocusNode _queryFocus = FocusNode();
  bool _searchOpen = false;
  String _query = '';

  /// 输入防抖。一位艺术家可能挂着几十张专辑全集，
  /// 每敲一个字都重建一遍分组会掉帧。
  Timer? _queryDebounce;

  @override
  void initState() {
    super.initState();
    _cachedImagePath = widget.artist.cachedImagePath;
    _backgroundImagePath = TheAudioDbArtistService.instance
        .getCachedBackgroundPathSync(widget.artist.queryKey);
    _isCheckingBackground = _backgroundImagePath == null;
    _imageUpdateSub = TheAudioDbArtistService.instance.onArtistImageUpdated
        .listen((queryKey) {
      if (queryKey == widget.artist.queryKey && mounted) {
        _refreshImage();
      }
    });
    _backgroundUpdateSub = TheAudioDbArtistService
        .instance.onArtistBackgroundUpdated
        .listen((queryKey) {
      if (queryKey == widget.artist.queryKey && mounted) {
        _fetchArtistBackgroundIfNeeded();
      }
    });
    _fetchArtistImageIfNeeded();
    _fetchArtistBackgroundIfNeeded();
  }

  @override
  void dispose() {
    _queryDebounce?.cancel();
    _queryController.dispose();
    _queryFocus.dispose();
    _imageUpdateSub?.cancel();
    _backgroundUpdateSub?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ArtistDetailContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.artist.queryKey != widget.artist.queryKey) {
      // 换艺术家时别把上一位的搜索词带过来。
      _queryDebounce?.cancel();
      _queryController.clear();
      _query = '';
      _searchOpen = false;
      _cachedImagePath = widget.artist.cachedImagePath;
      _backgroundImagePath = TheAudioDbArtistService.instance
          .getCachedBackgroundPathSync(widget.artist.queryKey);
      _isCheckingBackground = _backgroundImagePath == null;
      _heroFallbackPath = null;
      _fetchArtistImageIfNeeded();
      _fetchArtistBackgroundIfNeeded();
    } else if (widget.artist.cachedImagePath != null &&
        widget.artist.cachedImagePath != _cachedImagePath) {
      _cachedImagePath = widget.artist.cachedImagePath;
    }
  }

  /// 当前搜索词命中后的分组，空词时原样返回。
  ///
  /// 命中口径统一走 [filterAlbumSections]：整页都是这位艺术家，
  /// 再按歌手名过滤没有意义，但口径保持一致可以少一套分支。
  List<AlbumSection> _visibleSections(List<AlbumSection> sections) =>
      filterAlbumSections(sections, _query);

  void _onQueryChanged(String value) {
    _queryDebounce?.cancel();
    _queryDebounce = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      final next = value.trim();
      if (next == _query) return;
      setState(() => _query = next);
    });
  }

  void _toggleSearch() {
    final open = !_searchOpen;
    setState(() {
      _queryDebounce?.cancel();
      _searchOpen = open;
      if (!open) {
        // 收起必须连带清空，否则列表还停在旧结果上，看起来像数据丢了。
        _queryController.clear();
        _query = '';
      }
    });
    if (open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _queryFocus.requestFocus();
      });
    } else {
      _queryFocus.unfocus();
    }
  }

  void _clearQuery() {
    _queryDebounce?.cancel();
    _queryController.clear();
    setState(() => _query = '');
    _queryFocus.requestFocus();
  }

  Future<void> _refreshImage() async {
    final imagePath = await TheAudioDbArtistService.instance
        .fetchAndCacheArtistImage(widget.artist, priority: true);
    if (!mounted) return;
    if (imagePath != null &&
        imagePath.isNotEmpty &&
        imagePath != _cachedImagePath) {
      await _precacheFileImage(imagePath);
      if (!mounted) return;
      setState(() {
        _cachedImagePath = imagePath;
      });
      ref.invalidate(artistLibraryProvider);
    }
  }

  Future<void> _fetchArtistImageIfNeeded() async {
    if (_cachedImagePath != null &&
        _cachedImagePath!.isNotEmpty &&
        File(_cachedImagePath!).existsSync()) {
      return;
    }
    final imagePath = await TheAudioDbArtistService.instance
        .fetchAndCacheArtistImage(widget.artist, priority: true);
    if (!mounted) return;
    if (imagePath != null &&
        imagePath.isNotEmpty &&
        imagePath != _cachedImagePath) {
      await _precacheFileImage(imagePath);
      if (!mounted) return;
      setState(() {
        _cachedImagePath = imagePath;
      });
      ref.invalidate(artistLibraryProvider);
    }
  }

  Future<void> _precacheFileImage(String path) async {
    if (!mounted) return;
    try {
      await precacheImage(FileImage(File(path)), context);
    } catch (_) {}
  }

  Future<void> _fetchArtistBackgroundIfNeeded() async {
    if (_backgroundImagePath != null &&
        _backgroundImagePath!.isNotEmpty &&
        File(_backgroundImagePath!).existsSync()) {
      if (_isCheckingBackground && mounted) {
        setState(() => _isCheckingBackground = false);
      }
      return;
    }

    // 先快速检查本地磁盘缓存，避免有 Fanart 时首帧闪现模糊兜底图
    final diskPath = await TheAudioDbArtistService.instance
        .getCachedArtistBackgroundPath(widget.artist.queryKey);
    if (!mounted) return;
    if (diskPath != null && diskPath.isNotEmpty) {
      await _precacheFileImage(diskPath);
      if (!mounted) return;
      setState(() {
        _backgroundImagePath = diskPath;
        _isCheckingBackground = false;
      });
      return;
    }

    if (_isCheckingBackground) {
      setState(() => _isCheckingBackground = false);
    }

    final bgPath = await TheAudioDbArtistService.instance
        .fetchAndCacheArtistBackground(widget.artist, priority: true);
    if (!mounted) return;
    if (bgPath != null &&
        bgPath.isNotEmpty &&
        bgPath != _backgroundImagePath) {
      await _precacheFileImage(bgPath);
      if (!mounted) return;
      setState(() {
        _backgroundImagePath = bgPath;
      });
    }
  }

  String? _resolveFallbackBackgroundPath() {
    final candidates = <String?>[
      _cachedImagePath ?? widget.artist.cachedImagePath,
      widget.artist.representativeSong.artworkPath,
      widget.artist.representativeSong.thumbnailPath,
    ];
    for (final path in candidates) {
      if (path != null && path.trim().isNotEmpty && File(path).existsSync()) {
        return path;
      }
    }
    return null;
  }

  /// 页头背景：有 Fanart 直接铺图，没有则用代表封面的静态模糊位图。
  ///
  /// 背景层必须**常驻**。「有 Fanart 但还在异步查磁盘」时只放一个空占位作为
  /// [AnimatedSwitcher] 的 child，确认完再把真图淡入；若改成「返回 null → 有图时
  /// 再挂载」，页头背景槽会在飞行收尾那一帧凭空增删，触发整页重绘、把背景一起
  /// 重算一遍（表现为头像落位瞬间背景闪一下）。
  ///
  /// [AnimatedSwitcher] 的 child key 只区分三种**模式**（空 / 模糊 / Fanart），
  /// 不带图片路径：同模式内换图交给 [StaticBlurredArtwork] 自己的交叉淡化处理
  /// （新位图就绪前它保留上一张），按路径做 key 会让新 child 从空 fallback 起步，
  /// 表现为「旧图消失 → 空一帧 → 新图淡入」。
  Widget? _buildHeroBackground(
    BuildContext context,
    bool isPortrait,
    double heroHeight,
  ) {
    if (!isPortrait) return null;
    final hasFanart = _backgroundImagePath != null &&
        _backgroundImagePath!.isNotEmpty &&
        File(_backgroundImagePath!).existsSync();
    // 有 Fanart 但还没确认（异步查磁盘中）：先占位，避免先闪一帧模糊兜底图。
    final bool holdForFanart = !hasFanart && _isCheckingBackground;
    // 兜底图只在首次解析时锁定，异步补到的头像不改背景（见 `_heroFallbackPath`）。
    final String? imagePath = hasFanart
        ? _backgroundImagePath
        : _heroFallbackPath ??= _resolveFallbackBackgroundPath();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = theme.scaffoldBackgroundColor;

    final Widget imageLayer;
    if (holdForFanart || imagePath == null) {
      imageLayer = const SizedBox.expand(
        key: ValueKey<String>('artist_hero_bg:none'),
      );
    } else if (hasFanart) {
      imageLayer = SizedBox.expand(
        key: const ValueKey<String>('artist_hero_bg:fanart'),
        child: Image.file(
          File(imagePath),
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.35),
          // Fanart 路径只在换艺术家时变；换图期间保留上一帧，避免空白。
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      );
    } else {
      // 静态模糊：离屏预光栅化成 160px 位图后用 RawImage 贴。
      // 飞行收尾那一帧整页重绘时只剩一次纹理 blit，不再重跑 28σ 全尺寸高斯模糊。
      imageLayer = SizedBox.expand(
        key: const ValueKey<String>('artist_hero_bg:blur'),
        child: StaticBlurredArtwork(
          songKey: 'artist_hero_bg:${widget.artist.queryKey}',
          artworkPath: imagePath,
          blurSigma: 28,
          fallback: const SizedBox.expand(),
        ),
      );
    }

    return ClipRect(
      child: SizedBox(
        height: heroHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: imageLayer,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.35, 0.72, 1.0],
                  colors: [
                    bgColor.withValues(alpha: isDark ? 0.35 : 0.45),
                    bgColor.withValues(alpha: isDark ? 0.50 : 0.62),
                    bgColor.withValues(alpha: isDark ? 0.85 : 0.90),
                    bgColor,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PlaybackSource get _artistSource => PlaybackSource(
        type: PlaybackSourceType.artist,
        id: widget.artist.queryKey,
        name: widget.artist.name,
      );

  List<AlbumSummary> _buildAlbums(
    List<AlbumSection> sections,
    List<AlbumSummary>? libraryAlbums,
    String artistName,
  ) {
    final libraryMap = <String, AlbumSummary>{};
    if (libraryAlbums != null) {
      for (final album in libraryAlbums) {
        libraryMap[album.id] = album;
      }
    }

    return sections.map((section) {
      final firstSong = section.songs.firstOrNull;
      final effectiveArtist =
          (firstSong?.albumArtist ?? firstSong?.artist ?? artistName).trim();
      final expectedId =
          '${section.title.toLowerCase()}::${effectiveArtist.toLowerCase()}';

      final matched = libraryMap[expectedId];
      if (matched != null) return matched;

      if (libraryAlbums != null) {
        final titleMatched = libraryAlbums.firstWhereOrNull(
          (a) => a.title.toLowerCase() == section.title.toLowerCase(),
        );
        if (titleMatched != null) return titleMatched;
      }

      final albumYears = <int>{};
      for (final s in section.songs) {
        if (s.year != null && s.year! > 0) {
          albumYears.add(s.year!);
        }
      }

      return AlbumSummary(
        id: expectedId,
        title: section.title,
        artist: effectiveArtist.isNotEmpty ? effectiveArtist : artistName,
        songs: section.songs,
        representativeSong: section.representativeSong,
        totalDurationMillis: section.totalDurationMillis,
        minYear: albumYears.isEmpty ? null : albumYears.reduce(math.min),
        maxYear: albumYears.isEmpty ? null : albumYears.reduce(math.max),
      );
    }).toList();
  }

  void _openAlbumDetail(AlbumSummary album) {
    AppLog.log(
      '[NavTrace] ArtistDetailPage _openAlbumDetail: pushing AlbumDetailPage for album="${album.title}" (id=${album.id})',
      mirrorToConsole: true,
    );
    if (!mounted) return;
    pushAlbumDetailPage<void>(context, album: album);
  }

  List<Widget> _buildPortraitAlbumGridSlivers({
    required BuildContext context,
    required WidgetRef ref,
    required List<AlbumSummary> albums,
    required double contentWidth,
    required double albumZoomScale,
  }) {
    final audio = ref.read(audioServiceProvider);

    return [
      FolderZoomSliverBuilder(
        zoomScale: snapFolderZoomScale(albumZoomScale),
        width: contentWidth,
        builder: (context, metrics) {
          final hPad = folderContentHorizontalPadding(
            isPortrait: true,
            gridMorph: metrics.gridMorph,
          );

          return SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: hPad),
            sliver: SliverGrid(
              gridDelegate: SliverAnimatedZoomGridDelegate(metrics: metrics),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final album = albums[index];
                  return DraggableAlbumItem(
                    album: album,
                    enabled: true,
                    child: AlbumZoomItem(
                      album: album,
                      metrics: metrics,
                      isSelected: false,
                      isSelectionMode: false,
                      enableHero: true,
                      onTap: () => _openAlbumDetail(album),
                      onSecondaryTapDown: (details) {
                        showAlbumContextMenu(
                          context: context,
                          globalPosition: details.globalPosition,
                          ref: ref,
                          album: album,
                        );
                      },
                      onPlay: () => audio.playPlaylist(
                        album.songs,
                        source: PlaybackSource(
                          type: PlaybackSourceType.album,
                          id: album.id,
                          name: album.title,
                        ),
                      ),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final audio = ref.read(audioServiceProvider);
    final currentMusic = ref.watch(audioCurrentMusicProvider);

    _albumCache.update(widget.artist.songs, l10n.unknownAlbum);
    final sections = _albumCache.sections;
    final displaySongs = _albumCache.allSongs;

    final visibleSections = _visibleSections(sections);
    final visibleSongs = identical(visibleSections, sections)
        ? displaySongs
        : [
            for (final section in visibleSections) ...section.songs,
          ];

    final selectedSongs = isSelectionMode
        ? getSelectedSongs(visibleSongs)
        : const <MusicFile>[];

    final libraryAlbums = ref.watch(albumLibraryProvider).asData?.value;
    final albumZoomScale = ref.watch(
      settingsServiceProvider.select((s) => s.albumZoomScale),
    );
    final albums = _buildAlbums(
      visibleSections,
      libraryAlbums,
      widget.artist.name,
    );

    return DetailContentScaffold(
      scrollController: widget.scrollController,
      topPadding: widget.topPadding,
      hasPlayingMusic: currentMusic != null,
      hasBottomPanel: widget.hasBottomPanel,
      isSelectionMode: isSelectionMode,
      showSelectionPanel: widget.showSelectionPanel,
      portraitZoomScope: LibraryZoomScope.album,
      isSearchOpen: _searchOpen,
      searchField: DetailSearchBox(
        isOpen: _searchOpen,
        child: LibrarySearchField(
          controller: _queryController,
          focusNode: _queryFocus,
          hintText: l10n.searchInArtist,
          query: _query,
          onChanged: _onQueryChanged,
          onClear: _clearQuery,
        ),
      ),
      headerBackgroundBuilder: _buildHeroBackground,
      headerBuilder: (context, isPortrait) => _buildArtistHeader(
        l10n: l10n,
        audio: audio,
        visibleSongs: visibleSongs,
        isPortrait: isPortrait,
      ),
      bodySliversBuilder: (context, isPortrait, contentWidth) {
        if (sections.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(l10n.emptyList, style: theme.textTheme.titleMedium),
              ),
            ),
          ];
        }
        if (visibleSections.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: DetailNoMatchView(
                message: l10n.noMatchingInArtist,
                onClear: _clearQuery,
              ),
            ),
          ];
        }
        if (isPortrait) {
          return _buildPortraitAlbumGridSlivers(
            context: context,
            ref: ref,
            albums: albums,
            contentWidth: contentWidth,
            albumZoomScale: albumZoomScale,
          );
        }
        return [
          for (int i = 0; i < visibleSections.length; i++) ...[
            if (i > 0) const SliverToBoxAdapter(child: SizedBox(height: 36)),
            AlbumSectionSliver(
              section: visibleSections[i],
              currentMusicPath: currentMusic?.path,
              onSongTap: (section, songIndex) {
                final song = section.songs[songIndex];
                final globalIndex = section.startIndex + songIndex;
                handleSongTap(
                  index: globalIndex,
                  songPath: song.path,
                  allSongs: visibleSongs,
                  onNormalTap: () {
                    audio.playPlaylist(
                      visibleSongs,
                      initialIndex: globalIndex,
                      source: _artistSource,
                    );
                  },
                );
              },
              onSongLongPress: (section, song) {
                final songIndex = section.songs.indexOf(song);
                if (songIndex != -1) {
                  lastAnchorIndex = section.startIndex + songIndex;
                }
                if (!isSelectionMode) {
                  enterSongSelectionMode(song.path);
                }
              },
              isSelectionMode: isSelectionMode,
              selectedSongPaths: selectedSongPaths,
              onOpenAlbum: i < albums.length
                  ? () => _openAlbumDetail(albums[i])
                  : null,
              onAlbumSecondaryTapDown: i < albums.length
                  ? (_, details) {
                      if (!isSelectionMode) {
                        showAlbumContextMenu(
                          context: context,
                          globalPosition: details.globalPosition,
                          ref: ref,
                          album: albums[i],
                        );
                      }
                    }
                  : null,
              onAlbumLongPress: i < albums.length
                  ? () {
                      if (!isSelectionMode) {
                        showAlbumBottomSheet(
                          context: context,
                          ref: ref,
                          album: albums[i],
                        );
                      }
                    }
                  : null,
            ),
          ],
        ];
      },
      selectionPanel: LibrarySelectionPanel(
        key: const ValueKey('library-selection-panel'),
        selectedSongs: selectedSongs,
        allSongs: visibleSongs,
        onToggleSelectAll: () => toggleSelectAllSongs(visibleSongs),
        onCancel: cancelSongSelection,
      ),
    );
  }

  /// 页头头像：竖屏带投影，作为 FLIP 转场的目标槽位。
  Widget _buildAvatarSlot(double size, {required bool isPortrait}) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: isPortrait
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : const [],
      ),
      child: ArtistAvatar(
        diameter: size,
        imagePath: _cachedImagePath ?? widget.artist.cachedImagePath,
        imageUrl: widget.artist.imageUrl,
      ),
    );

    final slot = widget.coverFlipSlot;
    if (slot == null) return avatar;
    return slot.wrap(avatar, size: size);
  }

  Widget _buildArtistHeader({
    required AppLocalizations l10n,
    required dynamic audio,
    required List<MusicFile> visibleSongs,
    required bool isPortrait,
  }) {
    final songCountLabel =
        l10n.songCount(_query.isEmpty ? widget.artist.songCount : visibleSongs.length);
    final metaParts = <String>[
      songCountLabel,
      if ((widget.artist.country?.trim().isNotEmpty ?? false))
        widget.artist.country!.trim(),
      if ((widget.artist.areaName?.trim().isNotEmpty ?? false))
        widget.artist.areaName!.trim(),
      if (widget.artist.tags.isNotEmpty)
        widget.artist.tags.take(3).join(', '),
    ];

    final subtitles = <DetailHeaderSubtitle>[
      if (widget.artist.hasDistinctCanonicalName)
        DetailHeaderSubtitle(
          widget.artist.canonicalName!.trim(),
          isEmphasized: true,
          topSpacing: 2,
        ),
      if (widget.artist.disambiguation?.trim().isNotEmpty ?? false)
        DetailHeaderSubtitle(
          widget.artist.disambiguation!.trim(),
          topSpacing: 2,
        ),
      if (metaParts.isNotEmpty) DetailHeaderSubtitle(metaParts.join(' · ')),
    ];

    return DetailHeader(
      title: widget.artist.name,
      titleTrailing: RemoteMediaBadge.pillTrailing(
        songs: widget.artist.songs,
        title: widget.artist.name,
      ),
      subtitles: subtitles,
      avatarBuilder: (size) {
        return _buildAvatarSlot(size, isPortrait: isPortrait);
      },
      onPlayAll: () =>
          audio.playPlaylist(visibleSongs, source: _artistSource),
      onShufflePlay: () => audio.playPlaylist(
        List.of(visibleSongs)..shuffle(),
        source: _artistSource,
      ),
      searchToggle: DetailSearchToggleButton(
        isOpen: _searchOpen,
        onPressed: _toggleSearch,
      ),
    );
  }
}
