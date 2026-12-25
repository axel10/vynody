import 'dart:async';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';
import '../l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/models/music_folder.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/playback_source.dart';
import 'package:vynody/player/library/music_file_utils.dart';
import 'package:vynody/player/scanner/scanner_service.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/song_context_menu_utils.dart';
import 'package:vynody/widgets/app_context_menu.dart';
import '../dialogs/cue_parse_split_dialog.dart';
import '../dialogs/folder_sort_sheet.dart';
import '../widgets/library_selection_panel.dart';
import '../widgets/folder_header_banner.dart';
import 'folder_search_page.dart';
import '../widgets/song_thumbnail.dart';
import '../widgets/default_cover_art.dart';
import 'package:vynody/utils/folder_helpers.dart';
import 'package:vynody/utils/selection_utils.dart';
import 'package:vynody/utils/song_locator_helper.dart';
import '../widgets/folder_header_nav_bar.dart';
import '../widgets/folder_layout_utils.dart';
import '../widgets/folder_content_slivers.dart';
import '../widgets/folder_zoom_gesture_layer.dart';
import '../widgets/playback_ui_tuning.dart';
import '../widgets/auto_hide_header.dart';
import '../widgets/folder_floating_action_button.dart';
import '../widgets/folder_scan_widgets.dart';
import 'package:vynody/widgets/artwork_reveal_scope.dart';

/// 同一页里两段网格各自的身份（与 `SliverAnimatedZoomGridDelegate.section` 对齐）。
///
/// 子目录与歌曲两段的条目索引都从 0 开始，靠它区分，滚动补偿才能把「子目录网格
/// 换档后的高度变化」算进歌曲列表的位移里。
const Object _kFolderSection = 'folder-detail.folders';
const Object _kSongSection = 'folder-detail.songs';

class FolderDetailView extends ConsumerStatefulWidget {
  const FolderDetailView({
    super.key,
    required this.folder,
    required this.onOpenPlayback,
    required this.isSelectionMode,
    required this.selectedSongPaths,
    required this.selectedFolderPaths,
    required this.onNavigateTo,
    required this.onGoBack,
    required this.onToggleSelectionMode,
    required this.onToggleFolderSelection,
    required this.onToggleSelection,
    required this.onSelectAllVisible,
    required this.onClearAllSelection,
    this.onLocateCurrentSong,
    required this.onShowFolderBottomSheet,
    required this.onShowFolderContextMenu,
    this.highlightedSongPath,
    this.navigationHistory,
  });

  final MusicFolder folder;
  final Future<void> Function()? onOpenPlayback;
  final bool isSelectionMode;
  final Set<String> selectedSongPaths;
  final Set<String> selectedFolderPaths;
  final void Function(MusicFolder) onNavigateTo;
  final VoidCallback onGoBack;
  final VoidCallback onToggleSelectionMode;
  final void Function(String) onToggleFolderSelection;
  final void Function(String) onToggleSelection;
  final VoidCallback onSelectAllVisible;
  final VoidCallback onClearAllSelection;
  final VoidCallback? onLocateCurrentSong;
  final void Function(MusicFolder, {required bool isRoot}) onShowFolderBottomSheet;
  final void Function(MusicFolder, Offset, {required bool isRoot}) onShowFolderContextMenu;
  final String? highlightedSongPath;
  final List<MusicFolder>? navigationHistory;

  @override
  ConsumerState<FolderDetailView> createState() => _FolderDetailViewState();
}

class _FolderDetailViewState extends ConsumerState<FolderDetailView> {
  late final ScrollController _localScrollController;
  final ScrollController _breadcrumbsScrollController = ScrollController();

  /// `LayoutBuilder` 给的列表内容宽度（已扣除 rail / 最大宽度约束）。
  /// 「定位当前播放」用它估算偏移，避免用 `MediaQuery` 宽度高估卡片行高。
  double? _contentCrossAxisExtent;

  /// 挂在标题横幅上：定位当前播放时实测横幅高度，不再靠 `190.0` 估算。
  final GlobalKey _bannerMeasureKey = GlobalKey();
  String? _lastHighlightedPath;
  final ValueNotifier<bool> _isCoverVisible = ValueNotifier<bool>(true);
  final ValueNotifier<double> _scrollProgress = ValueNotifier<double>(0.0);
  final ValueNotifier<bool> _showFloatingActions = ValueNotifier<bool>(false);
  int? _lastSongAnchorIndex;
  int? _lastFolderAnchorIndex;
  late final double _initialZoomScale;
  List<String> _cueFilePaths = const <String>[];
  String? _loadedCueFolderPath;
  int _cueLoadGeneration = 0;

  void _handleLocateCurrentSong() {
    if (widget.onLocateCurrentSong != null) {
      widget.onLocateCurrentSong!();
    } else {
      SongLocatorHelper.locateCurrentPlayingSong(ref, context);
    }
  }

  void _openSearchPage() {
    Navigator.of(context).push(
      (Platform.isIOS || Platform.isMacOS)
          ? CupertinoPageRoute<void>(
              settings: const RouteSettings(name: 'folder_search'),
              builder: (_) => FolderSearchPage(currentFolder: _effectiveFolder),
            )
          : MaterialPageRoute<void>(
              settings: const RouteSettings(name: 'folder_search'),
              builder: (_) => FolderSearchPage(currentFolder: _effectiveFolder),
            ),
    );
  }

  static MusicFolder? _findFolderInTree(MusicFolder root, String targetPath) {
    if (ScannerPathUtils.pathsEqual(root.path, targetPath)) {
      return root;
    }
    for (final sub in root.subFolders) {
      final found = _findFolderInTree(sub, targetPath);
      if (found != null) return found;
    }
    return null;
  }

  MusicFolder get _effectiveFolder {
    final scanner = ref.read(scannerServiceProvider);
    if (widget.folder.path == 'system') {
      return scanner.systemMediaFolder ?? widget.folder;
    }
    if (widget.folder.path.startsWith('system/')) {
      final systemFolder = scanner.systemMediaFolder;
      if (systemFolder != null) {
        final found = _findFolderInTree(
          systemFolder,
          widget.folder.path,
        );
        if (found != null) return found;
      }
    }
    for (final root in scanner.rootFolders) {
      if (ScannerPathUtils.pathContains(root.path, widget.folder.path)) {
        final found = _findFolderInTree(
          root,
          widget.folder.path,
        );
        if (found != null) return found;
      }
    }
    return widget.folder;
  }

  Future<void> _handleRefresh() async {
    final scanner = ref.read(scannerServiceProvider);
    HapticFeedback.lightImpact();
    final currentPath = _effectiveFolder.path;
    if (currentPath == 'system' || currentPath.startsWith('system/')) {
      await scanner.scanSystemMedia();
    } else {
      await scanner.rescanDirectory(currentPath);
      await _loadCueFilesForCurrentFolder(force: true);
    }
  }

  Future<void> _loadCueFilesForCurrentFolder({bool force = false}) async {
    final folderPath = _effectiveFolder.path;
    if (folderPath == 'system' || folderPath.startsWith('system/')) {
      if (_cueFilePaths.isNotEmpty || _loadedCueFolderPath != folderPath) {
        setState(() {
          _cueFilePaths = const <String>[];
          _loadedCueFolderPath = folderPath;
        });
      }
      return;
    }

    if (!force &&
        _loadedCueFolderPath != null &&
        ScannerPathUtils.pathsEqual(_loadedCueFolderPath!, folderPath)) {
      return;
    }

    final generation = ++_cueLoadGeneration;
    if (_loadedCueFolderPath == null ||
        !ScannerPathUtils.pathsEqual(_loadedCueFolderPath!, folderPath)) {
      setState(() {
        _cueFilePaths = const <String>[];
        _loadedCueFolderPath = folderPath;
      });
    }

    final discovered = <String>[];
    try {
      await for (final entry in ScopedFileAccess.streamEntries(
        folderPath,
        recursive: false,
        extensions: const ['cue'],
      )) {
        if (MusicFileUtils.isAppleDoubleFilePath(entry.path)) {
          continue;
        }
        discovered.add(entry.path);
      }
      discovered.sort(
        (a, b) => p.basename(a).toLowerCase().compareTo(
              p.basename(b).toLowerCase(),
            ),
      );
    } catch (e) {
      debugPrint('[FolderDetailView] Failed to list CUE files in $folderPath: $e');
    }

    if (!mounted || generation != _cueLoadGeneration) return;
    setState(() {
      _cueFilePaths = List<String>.unmodifiable(discovered);
      _loadedCueFolderPath = folderPath;
    });
  }

  Future<void> _showCueContextMenu(
    BuildContext context,
    Offset position,
    String cuePath,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final isDesktop =
        Platform.isWindows || Platform.isMacOS || Platform.isLinux;
    final selected = await AppContextMenu.show<String>(
      context: context,
      position: position,
      items: [
        buildContextMenuItem<String>(
          value: 'parse',
          label: l10n.cueParseAction,
          icon: AppIcons.pick(AppIcons.scissors, Icons.content_cut_rounded),
          context: context,
        ),
        if (isDesktop)
          buildContextMenuItem<String>(
            value: 'open_location',
            label: l10n.openFileLocation,
            icon: AppIcons.pick(AppIcons.folderOpen, Icons.folder_open_rounded),
            context: context,
          ),
      ],
    );
    if (!context.mounted || selected == null) return;
    if (selected == 'parse') {
      await showCueParseSplitModal(context, cuePath: cuePath);
    } else if (selected == 'open_location') {
      await openSongFileLocation(cuePath);
    }
  }

  @override
  void initState() {
    super.initState();
    _initialZoomScale = ref.read(settingsServiceProvider).folderZoomScale;
    final targetOffset = ref.read(scannerServiceProvider).getFolderScrollOffset(_effectiveFolder.path);
    _localScrollController = ScrollController(initialScrollOffset: targetOffset);
    _isCoverVisible.value = targetOffset < 160.0;
    _scrollProgress.value = (targetOffset / 160.0).clamp(0.0, 1.0);
    _localScrollController.addListener(_onScroll);

    final initialHighlight =
        widget.highlightedSongPath ?? ref.read(songHighlightProvider);
    if (initialHighlight != null) {
      _lastHighlightedPath = initialHighlight;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToHighlightedSong(initialHighlight),
      );
    }
    unawaited(_loadCueFilesForCurrentFolder());
  }

  @override
  void didUpdateWidget(FolderDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!ScannerPathUtils.pathsEqual(oldWidget.folder.path, widget.folder.path)) {
      unawaited(_loadCueFilesForCurrentFolder());
    }
    if (widget.highlightedSongPath != null &&
        widget.highlightedSongPath != _lastHighlightedPath) {
      _lastHighlightedPath = widget.highlightedSongPath;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToHighlightedSong(widget.highlightedSongPath),
      );
    }
  }

  void _onScroll() {
    final offset = _localScrollController.offset;
    ref.read(scannerServiceProvider).setFolderScrollOffset(
      widget.folder.path,
      offset,
    );
    final isVisible = offset < 160.0;
    final progress = (offset / 160.0).clamp(0.0, 1.0);
    _scrollProgress.value = progress;
    if (isVisible != _isCoverVisible.value) {
      _isCoverVisible.value = isVisible;
    }
    final shouldShowFab = offset > 70.0;
    if (shouldShowFab != _showFloatingActions.value) {
      _showFloatingActions.value = shouldShowFab;
    }
  }

  @override
  void dispose() {
    _localScrollController.removeListener(_onScroll);
    _localScrollController.dispose();
    _breadcrumbsScrollController.dispose();
    _scrollProgress.dispose();
    _isCoverVisible.dispose();
    _showFloatingActions.dispose();
    super.dispose();
  }

  void _scrollToHighlightedSong([String? targetPath]) {
    if (!mounted) return;
    final songPath = targetPath ??
        widget.highlightedSongPath ??
        ref.read(songHighlightProvider);
    if (songPath == null) return;

    final folder = _effectiveFolder;
    if (_loadedCueFolderPath == null ||
        !ScannerPathUtils.pathsEqual(_loadedCueFolderPath!, folder.path)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_loadCueFilesForCurrentFolder());
        }
      });
    }
    final fileIndex = folder.files.indexWhere((file) => p.equals(file.path, songPath));
    if (fileIndex == -1) return;

    final hasPermission = ref.read(scannerServiceProvider).hasPermission;
    final showPermissionWarning = folder.path == 'system' && !hasPermission;
    final settings = ref.read(settingsServiceProvider);

    // 内容区上方的固定部分（顶栏 + 横幅 + 权限提示）用实测高度，不再写 48/190/200。
    double fileOffset = folderContentTopOffset(
      context: context,
      isPortrait: MediaQuery.orientationOf(context) == Orientation.portrait,
      bannerKey: _bannerMeasureKey,
      hasPermissionWarning: showPermissionWarning,
    );

    final outerWidth =
        _contentCrossAxisExtent ?? MediaQuery.sizeOf(context).width;
    final folderPolicy = FolderZoomPolicy.resolve(
      context: context,
      outerWidth: outerWidth,
      zoomScale: settings.effectiveFolderItemZoomScale,
    );
    final songPolicy = FolderZoomPolicy.resolve(
      context: context,
      outerWidth: outerWidth,
      zoomScale: settings.effectiveFolderSongZoomScale,
    );

    if (folder.subFolders.isNotEmpty) {
      fileOffset += folderPolicy.calculateScrollOffset(
        folderCount: folder.subFolders.length,
        songIndex: 0,
      );
    }
    fileOffset += songPolicy.calculateScrollOffset(
      folderCount: 0,
      songIndex: fileIndex,
    );

    if (_localScrollController.hasClients) {
      final targetOffset = songPolicy.centerInViewport(
        itemOffset: fileOffset,
        viewportDimension: _localScrollController.position.viewportDimension,
        maxScrollExtent: _localScrollController.position.maxScrollExtent,
      );

      _localScrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// 长按与右键菜单里的「多选」共用：选中这一首并按需进入选择态。
  ///
  /// 两处各写一遍容易分叉（一处判 `isSelectionMode`、一处没判），所以收在这里。
  void _enterSongSelection(MusicFile file, List<MusicFile> matchedSongs) {
    final fileIndex = matchedSongs.indexOf(file);
    if (fileIndex != -1) {
      _lastSongAnchorIndex = fileIndex;
    }
    if (!widget.isSelectionMode) {
      widget.onToggleSelectionMode();
    }
    widget.onToggleSelection(file.path);
  }

  List<MusicFile> _getSelectedSongs() {
    final songs = <MusicFile>[];
    final folder = _effectiveFolder;
    if (_loadedCueFolderPath == null ||
        !ScannerPathUtils.pathsEqual(_loadedCueFolderPath!, folder.path)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_loadCueFilesForCurrentFolder());
        }
      });
    }
    songs.addAll(
      folder.allSongs.where(
        (file) => widget.selectedSongPaths.contains(file.path),
      ),
    );
    for (final sub in folder.subFolders) {
      if (widget.selectedFolderPaths.contains(sub.path)) {
        songs.addAll(sub.allSongs);
      }
    }
    final seen = <String>{};
    return songs.where((song) => seen.add(song.path)).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String?>(songHighlightProvider, (previous, next) {
      if (next != null && mounted) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _scrollToHighlightedSong(next),
        );
      }
    });

    final activeHighlightedSongPath =
        widget.highlightedSongPath ?? ref.watch(songHighlightProvider);
    final isPortrait = MediaQuery.orientationOf(context) == Orientation.portrait;
    final theme = Theme.of(context);
    // 订阅结构版本与目录封面版本而不是整个 ScannerService：列表内缩略图
    // 逐张生成时只会刷新各自 SongThumbnail，同时后台目录封面算完时能及时刷新。
    ref.watch(
      scannerServiceProvider.select(
        (s) => (s.structureRevision, s.folderCoverRevision),
      ),
    );
    final folder = _effectiveFolder;
    if (_loadedCueFolderPath == null ||
        !ScannerPathUtils.pathsEqual(_loadedCueFolderPath!, folder.path)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_loadCueFilesForCurrentFolder());
        }
      });
    }
    final scanner = ref.read(scannerServiceProvider);
    final settings = ref.watch(settingsServiceProvider);
    final l10n = AppLocalizations.of(context)!;
    final hasPermission = ref.watch(
      scannerServiceProvider.select((scanner) => scanner.hasPermission),
    );
    final audio = ref.read(audioServiceProvider);
    final currentMusic = ref.watch(audioCurrentMusicProvider);
    final isPlaying = ref.watch(audioIsPlayingProvider);

    final showSelectionPanel =
        widget.isSelectionMode &&
        isUserRootSelectionContext(
          scanner,
          folder,
          scanner.navigationHistory,
        );
    final hasPlayingMusic = currentMusic != null;
    final folderListBottomPadding = MiniPlayerUiTuning.getListBottomPadding(
      context,
      hasPlayingMusic: hasPlayingMusic,
      isSelectionMode: showSelectionPanel,
      selectionPanelHeight: 120.0,
    );

    final representativeSong = scanner.getRepresentativeSongForFolder(folder);
    // 文件夹头图这一条路径需要跟随缩略图生成实时更新，所以单独订阅；
    // 页面主体不因缩略图变化而重建。
    final representativeCoverPath = ref.watch(
      scannerServiceProvider.select(
        (s) => representativeSong == null
            ? null
            : s.metadataMap[representativeSong.path]?.thumbnailPath,
      ),
    );

    final songsCount = folder.songCount;
    final totalDurationMs = folder.totalDurationMs;

    final double headerHeight = FolderNavBarScaffold.getBarHeight(context);

    final Widget scrollBody = LayoutBuilder(
      builder: (context, constraints) {
        final double crossAxisExtent = constraints.maxWidth;
        // 缓存给「定位当前播放」用：它是命令式回调，拿不到这里的约束。
        _contentCrossAxisExtent = crossAxisExtent;
        final double effectiveZoomScale = snapFolderZoomScale(
          folder.subFolders.isEmpty && folder.files.isNotEmpty
              ? settings.effectiveFolderSongZoomScale
              : settings.effectiveFolderItemZoomScale,
        );
        final double bannerThumbnailSize = zoomItemThumbnailSizeForScale(
          zoomScale: effectiveZoomScale,
          width: crossAxisExtent,
          isPortrait: isPortrait,
        );
        return FolderZoomGestureLayer(
          child: FolderZoomSliverBuilder(
            zoomScale: effectiveZoomScale,
            width: crossAxisExtent,
            controller: _localScrollController,
            child: RefreshIndicator(
                edgeOffset: headerHeight,
                onRefresh: _handleRefresh,
                child: ArtworkRevealScope(
child: CustomScrollView(
        key: ValueKey<String>('folder-detail-${folder.path}'),
        controller: _localScrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        scrollCacheExtent: const ScrollCacheExtent.pixels(250.0),
        slivers: [
        if (!isPortrait)
          SliverToBoxAdapter(
            child: SizedBox(height: headerHeight),
          ),
        SliverToBoxAdapter(
          child: KeyedSubtree(
            key: _bannerMeasureKey,
            child: ValueListenableBuilder<bool>(
              valueListenable: _isCoverVisible,
              builder: (context, isCoverVisible, _) {
                return FolderHeaderBanner(
                  title: folder.name,
                  subtitle: _getParentFolderName(folder, scanner),
                  songsCount: songsCount,
                  totalDuration: Duration(milliseconds: totalDurationMs),
                  representativeSong: representativeSong,
                  coverImagePath: representativeSong?.thumbnailPath ?? representativeCoverPath,
                  thumbnailSize: bannerThumbnailSize,
                  topHeader: isPortrait
                      ? _buildBannerBreadcrumbs(
                          context,
                          folder,
                          scanner,
                          headerHeight,
                        )
                      : null,
                  coverWidget: () {
                    final defaultCover = SizedBox(
                      width: 100,
                      height: 100,
                      child: DefaultCoverArt.folder(
                        isSystem: folder.path == 'system',
                        iconSize: 42,
                      ),
                    );
                    if (representativeSong != null) {
                      return SongThumbnail(
                        path: representativeSong.path,
                        id: representativeSong.id,
                        thumbnailPath: representativeSong.thumbnailPath,
                        artworkPath: representativeSong.artworkPath,
                        bytes: representativeSong.artworkBytes,
                        size: 100,
                        width: 100,
                        height: 100,
                        borderRadius: BorderRadius.zero,
                        fallbackWidget: defaultCover,
                      );
                    }
                    return defaultCover;
                  }(),
                  actionButtons: [
                    FolderPlayActionButtons(
                      totalSongsCount: folder.allSongs.length,
                      onPlayAll: () => _handlePlayAll(folder),
                      onShufflePlay: () => _handleShufflePlay(folder),
                    ),
                  ],
                  actionButtonsScrollable: false,
                  onSearch: _openSearchPage,
                  heroTag: 'folder-cover-${folder.path}',
                  isHeroModeEnabled: isCoverVisible &&
                      (settings.folderZoomScale - _initialZoomScale).abs() <=
                          1e-4,
                );
              },
            ),
          ),
        ),
        if (folder.path == 'system' && !hasPermission)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      AppIcons.pick(AppIcons.lock, Icons.lock_outline),
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.noMediaLibraryPermission),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => scanner.checkAndRequestPermissions(),
                      child: Text(l10n.grantPermission),
                    ),
                  ],
                ),
              ),
            ),
          ),
        FolderSubfoldersSliver(
          folders: folder.subFolders,
            zoomScale: settings.effectiveFolderItemZoomScale,
            section: _kFolderSection,
            scanner: scanner,
            isSelectionMode: widget.isSelectionMode,
            selectedFolderPaths: widget.selectedFolderPaths,
            isRoot: false,
            crossAxisExtent: crossAxisExtent,
            onNavigateTo: widget.onNavigateTo,
            onFolderTap: (subfolder, subfolderIndex) {
              SelectionActionHelper.handleItemTap(
                index: subfolderIndex,
                itemKey: subfolder.path,
                items: folder.subFolders,
                keySelector: (f) => f.path,
                isSelectionMode: widget.isSelectionMode,
                selectedKeys: widget.selectedFolderPaths,
                lastAnchorIndex: _lastFolderAnchorIndex,
                onUpdateAnchor: (a) => setState(() => _lastFolderAnchorIndex = a),
                onSetSelection: (keys) {
                  for (final k in keys) {
                    if (!widget.selectedFolderPaths.contains(k)) {
                      widget.onToggleFolderSelection(k);
                    }
                  }
                },
                onToggleSelection: (key) => widget.onToggleFolderSelection(key),
                onEnterSelectionMode: () => widget.onToggleSelectionMode(),
                onNormalTap: () => widget.onNavigateTo(subfolder),
              );
            },
            onFolderLongPress: (subfolder, subfolderIndex) {
              _lastFolderAnchorIndex = subfolderIndex;
              if (!widget.isSelectionMode) {
                widget.onToggleSelectionMode();
              }
              widget.onToggleFolderSelection(subfolder.path);
            },
            onToggleFolderSelection: widget.onToggleFolderSelection,
            onToggleSelectionMode: widget.onToggleSelectionMode,
            onShowFolderBottomSheet: widget.onShowFolderBottomSheet,
            onShowFolderContextMenu: widget.onShowFolderContextMenu,
          ),
          if (folder.subFolders.isNotEmpty && folder.files.isNotEmpty)
            FolderSectionHeaderSliver(
              title: l10n.songsCountFormat(folder.files.length),
            ),
          FolderSongsSliver(
            songs: folder.files,
            zoomScale: settings.effectiveFolderSongZoomScale,
            section: _kSongSection,
            currentSongPath: currentMusic?.path,
            isPlaying: isPlaying,
            isSelectionMode: widget.isSelectionMode,
            selectedSongPaths: widget.selectedSongPaths,
            highlightedSongPath: activeHighlightedSongPath,
            crossAxisExtent: crossAxisExtent,
            onSongTap: (file, fileIndex) async {
              SelectionActionHelper.handleItemTap(
                index: fileIndex,
                itemKey: file.path,
                items: folder.files,
                keySelector: (s) => s.path,
                isSelectionMode: widget.isSelectionMode,
                selectedKeys: widget.selectedSongPaths,
                lastAnchorIndex: _lastSongAnchorIndex,
                onUpdateAnchor: (a) => setState(() => _lastSongAnchorIndex = a),
                onSetSelection: (keys) {
                  for (final k in keys) {
                    if (!widget.selectedSongPaths.contains(k)) {
                      widget.onToggleSelection(k);
                    }
                  }
                },
                onToggleSelection: (key) => widget.onToggleSelection(key),
                onEnterSelectionMode: () => widget.onToggleSelectionMode(),
                onNormalTap: () async {
                  unawaited(() async {
                    try {
                      await audio.playPlaylist(
                        folder.files,
                        initialIndex: fileIndex,
                        source: PlaybackSource(
                          type: PlaybackSourceType.folder,
                          id: folder.path,
                          name: folder.name,
                        ),
                      );
                    } catch (e, st) {
                      debugPrint(
                        'FoldersPage: failed to start folder playback for ${file.path}: $e',
                      );
                      debugPrintStack(stackTrace: st);
                    }
                  }());

                  if (mounted) {
                    widget.onClearAllSelection();
                    if (settings.openPlaybackOnDirectorySongTap) {
                      await widget.onOpenPlayback?.call();
                    }
                  }
                },
              );
            },
            onSongLongPress: (file) =>
                _enterSongSelection(file, folder.files),
            onSongSecondaryTapDown: (file, details) {
              final songsToAdd = (widget.selectedSongPaths.isNotEmpty ||
                      widget.selectedFolderPaths.isNotEmpty)
                  ? _getSelectedSongs()
                  : <MusicFile>[file];
              showSongContextMenu(
                context,
                details.globalPosition,
                song: file,
                songs: songsToAdd,
                mode: SongContextMenuMode.full,
                onMultiSelect: widget.isSelectionMode
                    ? null
                    : () => _enterSongSelection(file, folder.files),
                onAddToPlaylist: () => showAddSongsToPlaylistDialog(
                  context,
                  ref.read(playlistServiceProvider),
                  songsToAdd,
                ),
                onPlayNext: () =>
                    ref.read(audioServiceProvider).enqueueNext(songsToAdd),
                onAddToQueue: () =>
                    ref.read(audioServiceProvider).appendToQueue(songsToAdd),
              );
            },
            bottomPadding: 0,
          ),
        if (_cueFilePaths.isNotEmpty) ...[
          FolderSectionHeaderSliver(
            title: l10n.cueFilesSectionTitle(_cueFilePaths.length),
          ),
          FolderCueFilesSliver(
            cueFilePaths: _cueFilePaths,
            onParseCue: (cuePath) {
              unawaited(showCueParseSplitModal(context, cuePath: cuePath));
            },
            onCueSecondaryTapDown: (cuePath, details) {
              unawaited(
                _showCueContextMenu(context, details.globalPosition, cuePath),
              );
            },
          ),
        ],
        SliverPadding(
          padding: EdgeInsets.only(bottom: folderListBottomPadding),
        ),
      ],
      ),
),
              ),
          ),
        );
      },
    );

    final selectedSongs = showSelectionPanel ? _getSelectedSongs() : <MusicFile>[];

    final page = AutoHideHeaderScope(
      enabled: false,
      forceVisible: widget.isSelectionMode,
      builder: (context, isHeaderVisible) {
        final scaffold = Scaffold(
          body: Stack(
            children: [
              Column(
                children: [
                  if (widget.isSelectionMode && !showSelectionPanel)
                    Container(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      padding: EdgeInsets.only(
                        top: getTitleBarTopPadding(
                          context,
                          defaultWindowPadding: 38.0,
                          statusBarOffset: 8.0,
                        ),
                        bottom: 8,
                        left: 16,
                        right: 16,
                      ),
                      child: Row(
                        children: [
                          Text(l10n.selectedSongs(_getSelectedSongs().length)),
                          const Spacer(),
                          TextButton(
                            onPressed: widget.onToggleSelectionMode,
                            child: Text(l10n.cancel),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: folderPageMaxWidth),
                        child: scrollBody,
                      ),
                    ),
                  ),
                ],
              ),
              if (!isPortrait)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: AutoHideHeader(
                    isVisible: isHeaderVisible,
                    child: _buildBreadcrumbs(folder, scanner, isOverlay: true),
                  ),
                ),
              if (isPortrait)
                FolderFloatingHeaderBar(
                  visibleListenable: _showFloatingActions,
                  isSelectionMode: widget.isSelectionMode,
                  onBack: widget.onGoBack,
                  backTooltip: l10n.goBack,
                  contentMaxWidth: folderPageMaxWidth,
                  trailingAction: Builder(
                    builder: (menuContext) => PopupMenuButton<String>(
                      tooltip: l10n.more,
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        AppIcons.pick(AppIcons.moreVertical, Icons.more_vert_rounded),
                        color: theme.colorScheme.onSurface,
                        size: AppIcons.isDesktopPlatform ? 18 : 20,
                      ),
                      onSelected: (val) {
                        switch (val) {
                          case 'locate':
                            _handleLocateCurrentSong();
                            break;
                          case 'refresh':
                            _handleRefresh();
                            break;
                          case 'sort':
                            _showSortDialog(context, scanner);
                            break;
                          case 'view_mode':
                            showFolderZoomPopover(menuContext);
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        if (currentMusic != null)
                          PopupMenuItem(
                            value: 'locate',
                            child: Row(
                              children: [
                                Icon(
  AppIcons.pick(AppIcons.locate, Icons.my_location_rounded),
  size: AppIcons.isDesktopPlatform ? 18 : 20,
),
                                const SizedBox(width: 12),
                                Text(l10n.locateCurrentSong),
                              ],
                            ),
                          ),
                        PopupMenuItem(
                          value: 'refresh',
                          child: Row(
                            children: [
                              Icon(
  AppIcons.pick(AppIcons.refresh, Icons.refresh_rounded),
  size: AppIcons.isDesktopPlatform ? 18 : 20,
),
                              const SizedBox(width: 12),
                              Text(l10n.refresh),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'sort',
                          child: Row(
                            children: [
                              Icon(
                                AppIcons.pick(AppIcons.sort, Icons.sort),
                                size: AppIcons.isDesktopPlatform ? 18 : 20,
                                color: scanner.hasSortOverrideForFolder(
                                  _effectiveFolder.path,
                                )
                                    ? Theme.of(context).colorScheme.primary
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                l10n.sort,
                                style: scanner.hasSortOverrideForFolder(
                                  _effectiveFolder.path,
                                )
                                    ? TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        fontWeight: FontWeight.bold,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'view_mode',
                          child: Row(
                            children: [
                              LibraryZoomModeIcon(
                                zoomScale: ref.watch(
                                  settingsServiceProvider
                                      .select((s) => s.folderZoomScale),
                                ),
                                isHybrid: ref.watch(
                                  settingsServiceProvider
                                      .select((s) => s.folderHybridView),
                                ),
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                libraryZoomModeLabel(
                                  l10n,
                                  ref.watch(
                                    settingsServiceProvider
                                        .select((s) => s.folderZoomScale),
                                  ),
                                  isHybrid: ref.watch(
                                    settingsServiceProvider
                                        .select((s) => s.folderHybridView),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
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
                  child: showSelectionPanel
                      ? LibrarySelectionPanel(
                          key: const ValueKey('folder-selection-panel'),
                          selectedSongs: selectedSongs,
                          allSongs: folder.allSongs,
                          onToggleSelectAll: () {
                            final isAllSelected =
                                selectedSongs.length == folder.allSongs.length &&
                                folder.allSongs.isNotEmpty;
                            if (isAllSelected) {
                              widget.onClearAllSelection();
                            } else {
                              widget.onSelectAllVisible();
                            }
                          },
                          onCancel: widget.onClearAllSelection,
                          onOpenLocation: (widget.selectedFolderPaths.length == 1 &&
                                  widget.selectedSongPaths.isEmpty)
                              ? () => openFolderLocation(widget.selectedFolderPaths.first)
                              : null,
                          openLocationLabel: (widget.selectedFolderPaths.isNotEmpty &&
                                  widget.selectedSongPaths.isEmpty)
                              ? l10n.openFolderLocation
                              : null,
                        )
                      : const SizedBox.shrink(
                          key: ValueKey('folder-selection-panel-hidden'),
                        ),
                ),
              ),
            ],
          ),
        );

        // PopScope 常驻、仅切换 canPop：避免多选开关导致根节点类型变化，
        // 否则整棵子树（含滚动位置）会被销毁重建。
        return PopScope(
          canPop: !widget.isSelectionMode,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            widget.onClearAllSelection();
          },
          child: scaffold,
        );
      },
    );

    return page;
  }

  String _getParentFolderName(MusicFolder current, ScannerService scanner) {
    final history = widget.navigationHistory ?? scanner.navigationHistory;
    for (int i = history.length - 1; i >= 0; i--) {
      if (!ScannerPathUtils.pathsEqual(history[i].path, current.path)) {
        return history[i].name;
      }
    }
    final chain = scanner.findFolderChain(current.path);
    if (chain != null && chain.length > 1) {
      return chain[chain.length - 2].name;
    }
    if (current.path == 'system') return '';
    for (final root in scanner.rootFolders) {
      if (ScannerPathUtils.pathsEqual(root.path, current.path)) {
        return '';
      }
    }
    final parentDir = p.dirname(current.path);
    if (parentDir.isNotEmpty &&
        parentDir != current.path &&
        parentDir != '.' &&
        parentDir != '/') {
      return p.basename(parentDir);
    }
    return '';
  }

  void _handlePlayAll(MusicFolder folder) {
    if (folder.allSongs.isEmpty) return;
    ref.read(audioServiceProvider).playPlaylist(
      folder.allSongs,
      source: PlaybackSource(
        type: PlaybackSourceType.folder,
        id: folder.path,
        name: folder.name,
      ),
    );
  }

  void _handleShufflePlay(MusicFolder folder) {
    if (folder.allSongs.isEmpty) return;
    ref.read(audioServiceProvider).playPlaylist(
      List.of(folder.allSongs)..shuffle(),
      source: PlaybackSource(
        type: PlaybackSourceType.folder,
        id: folder.path,
        name: folder.name,
      ),
    );
  }

  void _handleSearchAction() {
    _openSearchPage();
  }

  Widget _buildBreadcrumbs(MusicFolder current, ScannerService scanner, {bool isOverlay = false}) {
    return Material(
      type: MaterialType.transparency,
      child: FolderHeaderNavBar(
        isOverlay: isOverlay,
        scrollProgress: _scrollProgress,
        currentFolder: current,
        navigationHistory: widget.navigationHistory ?? scanner.navigationHistory,
        onGoBack: widget.onGoBack,
        onLocateCurrentSong: widget.onLocateCurrentSong,
        onSortPressed: () => _showSortDialog(context, scanner),
        // 此目录脱离全局排序时给排序图标着色，提示它被单独设定过
        isSortHighlighted: scanner.hasSortOverrideForFolder(current.path),
        onClearAllSelection: widget.onClearAllSelection,
        scrollController: _breadcrumbsScrollController,
        onRefresh: _handleRefresh,
        onPlayAll: () => _handlePlayAll(current),
        onShufflePlay: () => _handleShufflePlay(current),
        onSearch: _handleSearchAction,
        totalSongsCount: current.allSongs.length,
      ),
    );
  }

  Widget _buildBannerBreadcrumbs(
    BuildContext context,
    MusicFolder current,
    ScannerService scanner,
    double headerHeight,
  ) {
    final style = FolderNavBarStyle.overlay(context);
    final l10n = AppLocalizations.of(context)!;
    final history = widget.navigationHistory ?? scanner.navigationHistory;
    final currentMusic = ref.watch(audioCurrentMusicProvider);
    final zoomScale = ref.watch(
      settingsServiceProvider.select((s) => s.folderZoomScale),
    );
    final isHybrid = ref.watch(
      settingsServiceProvider.select((s) => s.folderHybridView),
    );
    final isSortOverridden = scanner.hasSortOverrideForFolder(current.path);

    final List<Widget> items = [];

    // 首页图标
    items.add(
      FolderBreadcrumbItem(
        style: style,
        icon: AppIcons.pick(AppIcons.libraryHome, Icons.home_rounded),
        tooltip: l10n.scanDirectory,
        onTap: () {
          scanner.setNavigationState(null, []);
        },
      ),
    );
    items.add(FolderBreadcrumbSeparator(style: style));

    // 历史路径
    for (int i = 0; i < history.length; i++) {
      final h = history[i];
      items.add(
        FolderBreadcrumbItem(
          style: style,
          label: h.name,
          onTap: () {
            scanner.setNavigationState(
              h,
              history.sublist(0, i),
            );
          },
        ),
      );
      items.add(FolderBreadcrumbSeparator(style: style));
    }

    // 当前目录名
    items.add(
      FolderBreadcrumbItem(
        style: style,
        label: current.name,
      ),
    );

    return FolderBannerBreadcrumbBar(
      style: style,
      headerHeight: headerHeight,
      onGoBack: widget.onGoBack,
      backTooltip: l10n.goBack,
      scrollController: _breadcrumbsScrollController,
      breadcrumbItems: items,
      actions: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FolderScanSpinner(style: style),
          Builder(
            builder: (menuContext) => FolderNavActionMenu<String>(
                  style: style,
                  onSelected: (value) {
                    if (value == 'search') {
                      _handleSearchAction();
                    } else if (value == 'locate') {
                      _handleLocateCurrentSong();
                    } else if (value == 'refresh') {
                      _handleRefresh();
                    } else if (value == 'sort') {
                      _showSortDialog(context, scanner);
                    } else if (value == 'view_mode') {
                      showFolderZoomPopover(menuContext);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'search',
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.pick(AppIcons.search, Icons.search_rounded),
                            size: AppIcons.isDesktopPlatform ? 18 : 20,
                          ),
                          const SizedBox(width: 12),
                          Text(l10n.search),
                        ],
                      ),
                    ),
                    if (currentMusic != null)
                      PopupMenuItem(
                        value: 'locate',
                        child: Row(
                          children: [
                            Icon(
  AppIcons.pick(AppIcons.locate, Icons.my_location_rounded),
  size: AppIcons.isDesktopPlatform ? 18 : 20,
),
                            const SizedBox(width: 12),
                            Text(l10n.locateCurrentSong),
                          ],
                        ),
                      ),
                    PopupMenuItem(
                      value: 'refresh',
                      child: Row(
                        children: [
                          Icon(
  AppIcons.pick(AppIcons.refresh, Icons.refresh_rounded),
  size: AppIcons.isDesktopPlatform ? 18 : 20,
),
                          const SizedBox(width: 12),
                          Text(l10n.refresh),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'sort',
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.pick(AppIcons.sort, Icons.sort),
                            size: AppIcons.isDesktopPlatform ? 18 : 20,
                            color: isSortOverridden
                                ? Theme.of(context).colorScheme.primary
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            l10n.sort,
                            style: isSortOverridden
                                ? TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'view_mode',
                      child: Row(
                        children: [
                          LibraryZoomModeIcon(
                            zoomScale: zoomScale,
                            isHybrid: isHybrid,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            libraryZoomModeLabel(
                              l10n,
                              zoomScale,
                              isHybrid: isHybrid,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ),
        ],
      ),
    );
  }

  void _showSortDialog(BuildContext context, ScannerService scanner) {
    showFolderSortSheet(
      context: context,
      scanner: scanner,
      folderPath: _effectiveFolder.path,
    );
  }
}

