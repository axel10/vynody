import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import 'package:vynody/models/artist_summary.dart';
import 'package:vynody/player/library/artist_library.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/playback_source.dart';
import 'package:vynody/player/metadata/theaudiodb_artist_service.dart';
import '../utils/alphabet_index_utils.dart';
import '../widgets/alphabet_index_bar.dart';
import 'artist_detail_page.dart';
import '../widgets/artist_avatar.dart';
import '../widgets/artist_zoom_item.dart';
import '../widgets/draggable_artist_item.dart';
import '../widgets/folder_layout_utils.dart';
import '../widgets/folder_zoom_gesture_layer.dart';
import '../widgets/library_zoom_popover.dart';
import '../widgets/remote_media_badge.dart';
import '../widgets/library_selection_scope.dart';
import '../widgets/library_selection_panel.dart';
import '../models/music_file.dart';
import '../dialogs/sort_options_dialog.dart';
import 'package:vynody/player/settings/settings_service.dart';
import '../widgets/library_action_bar.dart';
import '../widgets/library_category_header.dart';
import '../widgets/library_master_pane_header.dart';
import '../widgets/library_toolbar_buttons.dart';
import '../widgets/artist_context_menu.dart';
import '../widgets/detail_content_scaffold.dart';
import '../widgets/master_detail_scaffold.dart';
import 'main_layout_riverpod.dart';

/// 竖屏艺术家网格与栏头之间的顶部呼吸空间。
///
/// 这两点都要靠它：
/// 1. 不加的话网格第一行直接咬住 `LibraryCategoryHeader` 的底边，视觉上挤成一坨；
///    默认的单列列表路径（[MasterDetailScaffold] 内建 `fromLTRB(16, 16, 16, …)`）
///    本来就有这 16，是自定义 sliver 路径漏掉了。
/// 2. 网格卡片悬停时按 `HoverableCard` 放大到 1.03，会向四外溢出约 `1.5%` 卡高。
///    顶部没有余量时，这一截溢出就顶在滚动区上边缘被切平，看起来就是「放大被裁」。
const double kArtistsGridTopInset = 16.0;

class ArtistsTab extends ConsumerStatefulWidget {
  final double contentTopPadding;
  final double contentLeftPadding;
  final VoidCallback? onBack;

  const ArtistsTab({
    super.key,
    this.contentTopPadding = 0.0,
    this.contentLeftPadding = 0.0,
    this.onBack,
  });

  @override
  ConsumerState<ArtistsTab> createState() => _ArtistsTabState();
}

class _ArtistsTabState extends ConsumerState<ArtistsTab>
    with SelectionStateMixin<ArtistsTab, String> {
  @override
  LibrarySelectionScope get selectionScope => LibrarySelectionScope.artist;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  ArtistSortField _sortField = ArtistSortField.artist;
  bool _sortAscending = true;

  List<ArtistSummary>? _lastRawArtists;
  String? _lastSearchQuery;
  ArtistSortField? _lastSortField;
  bool? _lastSortAscending;
  List<ArtistSummary>? _cachedFilteredArtists;
  FolderZoomLayoutMetrics? _latestMetrics;

  StreamSubscription<String>? _imageUpdateSub;
  Timer? _debounceInvalidateTimer;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsServiceProvider);
    _sortField = settings.artistSortField;
    _sortAscending = settings.artistSortAscending;
    _imageUpdateSub =
        TheAudioDbArtistService.instance.onArtistImageUpdated.listen((_) {
      _debounceInvalidateTimer?.cancel();
      _debounceInvalidateTimer =
          Timer(const Duration(milliseconds: 2000), () {
        if (mounted) {
          ref.invalidate(artistLibraryProvider);
        }
      });
    });
  }

  @override
  void dispose() {
    _debounceInvalidateTimer?.cancel();
    _imageUpdateSub?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final artistsAsync = ref.watch(artistLibraryProvider);
    final currentMusic = ref.watch(audioCurrentMusicProvider);
    final selectionScope = ref.watch(librarySelectionScopeProvider);
    final isSongSelectionMode = selectionScope == LibrarySelectionScope.library;
    final currentSelection = ref.watch(librarySelectionStateProvider);
    final isSelectionMode = selectionScope == LibrarySelectionScope.artist;
    final artistZoomScale = ref.watch(
      settingsServiceProvider.select((s) => s.artistZoomScale),
    );

    debugPrint(
      '[ArtistsTab] build loading=${artistsAsync.isLoading} '
      'hasValue=${artistsAsync.hasValue} hasError=${artistsAsync.hasError}',
    );
    final l10n = AppLocalizations.of(context)!;
    final artistsLabel = l10n.artists;
    final noArtistsLabel = l10n.noArtists;

    return artistsAsync.when(
      // 播放等写入会让曲库快照重算，派生 provider 会回到「有旧值的 reload」；
      // 若沿用 loading 分支，整页会被加载圈顶掉，看起来就是一直闪。
      skipLoadingOnReload: true,
      loading: () => const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      ),
      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            error.toString(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
      data: (artists) {
        if (!identical(_lastRawArtists, artists) ||
            _lastSearchQuery != _searchQuery ||
            _lastSortField != _sortField ||
            _lastSortAscending != _sortAscending) {
          _lastRawArtists = artists;
          _lastSearchQuery = _searchQuery;
          _lastSortField = _sortField;
          _lastSortAscending = _sortAscending;
          _cachedFilteredArtists = _filterAndSortArtists(artists);
        }
        final visibleArtists = _cachedFilteredArtists!;

        final List<MusicFile> selectedSongs;
        final List<MusicFile> allSongs;

        if (isSelectionMode) {
          selectedSongs = <MusicFile>[];
          final seenSelectedPaths = <String>{};
          for (final artist in visibleArtists) {
            if (isSelected(artist.queryKey)) {
              for (final song in artist.songs) {
                if (seenSelectedPaths.add(song.path)) {
                  selectedSongs.add(song);
                }
              }
            }
          }

          allSongs = <MusicFile>[];
          final seenAllPaths = <String>{};
          for (final artist in visibleArtists) {
            for (final song in artist.songs) {
              if (seenAllPaths.add(song.path)) {
                allSongs.add(song);
              }
            }
          }
        } else {
          selectedSongs = const [];
          allSongs = const [];
        }

        final isLandscape =
            MediaQuery.orientationOf(context) == Orientation.landscape;
        final currentArtistKey = ref.watch(selectedArtistKeyProvider);
        final selectedArtist = visibleArtists.isNotEmpty
            ? visibleArtists.firstWhere(
                (a) => a.queryKey == currentArtistKey,
                orElse: () => visibleArtists.first,
              )
            : null;

        final Widget? selectionPanel = isSelectionMode
            ? LibrarySelectionPanel(
                key: const ValueKey('artist-selection-panel'),
                selectedSongs: selectedSongs,
                allSongs: allSongs,
                title: l10n.selectedArtistsCount(selectedCount),
                onToggleSelectAll: () =>
                    toggleSelectAll(visibleArtists.map((a) => a.queryKey)),
                onCancel: cancelSelection,
              )
            : (isLandscape && isSongSelectionMode
                ? LibrarySelectionPanel(
                    key: const ValueKey('song-selection-panel'),
                    selectedSongs: (selectedArtist?.songs ?? const <MusicFile>[])
                        .where((s) => currentSelection.selectedKeys.contains(s.path))
                        .toList(),
                    allSongs: selectedArtist?.songs ?? const <MusicFile>[],
                    onToggleSelectAll: () {
                      if (selectedArtist != null) {
                        ref.read(librarySelectionStateProvider.notifier).toggleSelectAll(
                          selectedArtist.songs.map((s) => s.path),
                          scope: LibrarySelectionScope.library,
                        );
                      }
                    },
                    onCancel: () {
                      ref.read(librarySelectionStateProvider.notifier).clear();
                    },
                  )
                : null);

        return MasterDetailScaffold<ArtistSummary>(
          items: visibleArtists,
          itemKey: (artist) => artist.queryKey,
          selectedKeyProvider: selectedArtistKeyProvider,
          onKeySelected: (ref, key) =>
              ref.read(selectedArtistKeyProvider.notifier).set(key),
          routeName: 'artist_detail',
          contentTopPadding: widget.contentTopPadding,
          contentLeftPadding: widget.contentLeftPadding,
          masterScrollController: _scrollController,
          hasPlayingMusic: currentMusic != null,
          isSelectionMode: isSelectionMode || (isLandscape && isSongSelectionMode),
          selectionPanel: selectionPanel,
          masterPaneHeaderBuilder: (headerContext) => LibraryMasterPaneHeader(
            searchController: _searchController,
            searchQuery: _searchQuery,
            searchHintText: l10n.searchArtists,
            onSearchChanged: (value) => setState(() {
              _searchQuery = value.trim();
            }),
            onSearchCleared: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
              });
            },
            onSortPressed: () => _openSortDialog(headerContext, l10n),
          ),
          portraitScrollWrapper: (context, child) => FolderZoomGestureLayer(
            scope: LibraryZoomScope.artist,
            child: child,
          ),
          portraitOverlayBuilder: (context, bottomOffset, measureToolbar) {
            final showAlphabetBar = _sortField == ArtistSortField.artist &&
                visibleArtists.length >= 12;
            if (!showAlphabetBar) return const SizedBox.shrink();
            final alphabetIndexMap = buildAlphabetIndexMap(
              visibleArtists,
              (artist) => artist.name,
            );
            final barTopPadding = widget.contentTopPadding + 12.0;
            return AlphabetIndexBar(
              availableLetters: alphabetIndexMap.keys.toSet(),
              ascending: _sortAscending,
              topPadding: barTopPadding,
              bottomPadding: portraitAlphabetIndexBarBottomPadding(
                context,
                topPadding: barTopPadding,
              ),
              onLetterSelected: (letter) {
                final metrics = _latestMetrics;
                final idx = alphabetIndexMap[letter];
                if (metrics == null ||
                    idx == null ||
                    !_scrollController.hasClients) {
                  return;
                }
                final leadingOffset = widget.contentTopPadding +
                    measureToolbar() +
                    kArtistsGridTopInset;
                final targetOffset = computeZoomGridItemOffset(
                  itemIndex: idx,
                  metrics: metrics,
                  leadingOffset: leadingOffset,
                );
                final maxExtent = _scrollController.position.maxScrollExtent;
                _scrollController.jumpTo(targetOffset.clamp(0.0, maxExtent));
              },
            );
          },
          portraitSliverBuilder: (context, items, constraints, bottomOffset) {
            final availableWidth = math.max(
              0.0,
              constraints.maxWidth - widget.contentLeftPadding,
            );
            final contentWidth = math.min(availableWidth, kFolderPageMaxWidth);
            final isPortrait =
                MediaQuery.orientationOf(context) == Orientation.portrait;

            return [
              FolderZoomSliverBuilder(
                zoomScale: snapFolderZoomScale(artistZoomScale),
                width: contentWidth,
                builder: (context, metrics) {
                  _latestMetrics = metrics;
                  final hPad = folderContentHorizontalPadding(
                    isPortrait: isPortrait,
                    gridMorph: metrics.gridMorph,
                  );

                  return SliverPadding(
                    padding: EdgeInsets.only(
                      left: hPad,
                      right: hPad,
                      top: kArtistsGridTopInset,
                    ),
                    sliver: SliverGrid(
                      gridDelegate:
                          SliverAnimatedZoomGridDelegate(metrics: metrics),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final artist = items[index];
                          final isItemSelection = isSelected(artist.queryKey);

                          return DraggableArtistItem(
                            artist: artist,
                            isSelectionMode: isSelectionMode,
                            isSelected: isItemSelection,
                            selectedArtists: isSelectionMode
                                ? items
                                    .where((a) => isSelected(a.queryKey))
                                    .toList()
                                : null,
                            child: ArtistZoomItem(
                              artist: artist,
                              metrics: metrics,
                              isSelected: isItemSelection,
                              isSelectionMode: isSelectionMode,
                              onTap: () {
                                final artistIndex = items.indexOf(artist);
                                handleItemTap(
                                  index: artistIndex >= 0 ? artistIndex : 0,
                                  itemKey: artist.queryKey,
                                  allKeys:
                                      items.map((a) => a.queryKey).toList(),
                                  onNormalTap: () {
                                    pushArtistDetailPage<void>(
                                      context,
                                      artist: artist,
                                    );
                                  },
                                );
                              },
                              onLongPress: () {
                                final artistIndex = items.indexOf(artist);
                                if (artistIndex >= 0) {
                                  lastAnchorIndex = artistIndex;
                                }
                                if (isSelectionMode) {
                                  toggleSelection(artist.queryKey);
                                } else if (!isSongSelectionMode) {
                                  enterSelectionMode(artist.queryKey);
                                }
                              },
                              onToggleSelect: () =>
                                  toggleSelection(artist.queryKey),
                              onMultiSelect: (key) => enterSelectionMode(key),
                            ),
                          );
                        },
                        childCount: items.length,
                      ),
                    ),
                  );
                },
              ),
              SliverToBoxAdapter(child: SizedBox(height: bottomOffset)),
            ];
          },
          masterToolbarBuilder: (context, isWide) => LibraryCategoryHeader(
            onBack: widget.onBack,
            title: artistsLabel,
            countLabel: '${visibleArtists.length} $artistsLabel',
            isWide: isWide,
            // 横屏时搜索与排序都收进左栏（见 masterPaneHeaderBuilder）：
            // 它们在页头右对齐会压在详情栏上方，且和详情自己的搜索挨在一起。
            showSearch: !isWide,
            showSortActionInWide: false,
            searchController: _searchController,
            searchQuery: _searchQuery,
            searchHintText: l10n.searchArtists,
            onSearchChanged: (value) {
              setState(() {
                _searchQuery = value.trim();
              });
            },
            onSearchCleared: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
              });
            },
            onPlayAll: () => _playAllVisible(visibleArtists, shuffle: false),
            onShufflePlay: () => _playAllVisible(visibleArtists, shuffle: true),
            onSortPressed: () => _openSortDialog(context, l10n),
            extraActions: [
              LibraryToolbarAction(
                icon: Icons.grid_view_rounded,
                label: l10n.listView,
                // 横屏为主从分栏，左栏固定为列表，不需要视图模式切换按钮。
                hideInWide: true,
                wideButton: LibraryZoomButton(
                  scope: LibraryZoomScope.artist,
                  buttonSize: LibraryToolbarMetrics.buttonSize,
                ),
                menuEntries: (ctx) => [
                  libraryToolbarMenuEntry(
                    context: ctx,
                    icon: Icons.grid_view_rounded,
                    label: l10n.listView,
                    onTap: () => showLibraryZoomPopover(
                      ctx,
                      scope: LibraryZoomScope.artist,
                    ),
                  ),
                ],
              ),
            ],
          ),
          masterItemBuilder: (context, artist, index, isSelected, isWide, onTap) {
            final isItemSelection = this.isSelected(artist.queryKey);
            return _ArtistListItem(
              artist: artist,
              selected: isWide && isSelected,
              isSelectionMode: isSelectionMode,
              isSelectedInSelectionMode: isItemSelection,
              selectedArtists: isSelectionMode
                  ? visibleArtists
                      .where((a) => this.isSelected(a.queryKey))
                      .toList()
                  : null,
              onTap: () {
                final artistIndex = visibleArtists.indexOf(artist);
                handleItemTap(
                  index: artistIndex >= 0 ? artistIndex : 0,
                  itemKey: artist.queryKey,
                  allKeys: visibleArtists.map((a) => a.queryKey).toList(),
                  onNormalTap: onTap,
                );
              },
              onLongPress: () {
                final artistIndex = visibleArtists.indexOf(artist);
                if (artistIndex >= 0) {
                  lastAnchorIndex = artistIndex;
                }
                if (isSelectionMode) {
                  toggleSelection(artist.queryKey);
                } else if (!isSongSelectionMode) {
                  enterSelectionMode(artist.queryKey);
                }
              },
              onSelectionToggled: () => toggleSelection(artist.queryKey),
              onMultiSelect: (key) => enterSelectionMode(key),
            );
          },
          detailBuilder: (context, artist) => _ArtistDetailPane(
            artist: artist,
            emptyLabel: noArtistsLabel,
            hasBottomPanel: isSelectionMode || (isLandscape && isSongSelectionMode),
          ),
          detailPageBuilder: (context, artist) => ArtistDetailPage(artist: artist),
          emptyMasterBuilder: (context) => Center(
            child: Text(
              noArtistsLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          emptyDetailBuilder: (context) => _ArtistDetailPane(
            artist: null,
            emptyLabel: noArtistsLabel,
            hasBottomPanel: isSelectionMode || (isLandscape && isSongSelectionMode),
          ),
        );
      },
    );
  }

  List<ArtistSummary> _filterAndSortArtists(List<ArtistSummary> artists) {
    final query = _searchQuery.toLowerCase();
    final filtered = artists
        .where(
          (artist) =>
              query.isEmpty ||
              artist.name.toLowerCase().contains(query) ||
              artist.queryKey.toLowerCase().contains(query) ||
              (artist.canonicalName != null &&
                  artist.canonicalName!.toLowerCase().contains(query)) ||
              artist.alternateNames.any(
                (alt) => alt.toLowerCase().contains(query),
              ) ||
              artist.disambiguation?.toLowerCase().contains(query) == true ||
              artist.country?.toLowerCase().contains(query) == true ||
              artist.tags.any((tag) => tag.toLowerCase().contains(query)),
        )
        .toList();

    filtered.sort((a, b) {
      final compare = switch (_sortField) {
        ArtistSortField.artist => compareAlphabetically(a.name, b.name),
        ArtistSortField.songCount => a.songCount.compareTo(b.songCount),
      };
      if (compare != 0) {
        return _sortAscending ? compare : -compare;
      }

      final fallback = compareAlphabetically(a.name, b.name);
      return _sortAscending ? fallback : -fallback;
    });

    return filtered;
  }

  void _playAllVisible(List<ArtistSummary> visibleArtists, {bool shuffle = false}) {
    final songs = <MusicFile>[];
    final seen = <String>{};
    for (final artist in visibleArtists) {
      for (final song in artist.songs) {
        if (seen.add(song.path)) {
          songs.add(song);
        }
      }
    }
    if (songs.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final playlist = shuffle ? (List<MusicFile>.of(songs)..shuffle()) : songs;
    ref.read(audioServiceProvider).playPlaylist(
      playlist,
      source: PlaybackSource(
        type: PlaybackSourceType.artist,
        id: shuffle ? 'all_artists_shuffled' : 'all_artists',
        name: l10n.artists,
      ),
    );
  }

  Future<void> _openSortDialog(BuildContext context, AppLocalizations l10n) async {
    final result = await showDialog<SortResult<ArtistSortField>>(
      context: context,
      builder: (context) => SortOptionsDialog<ArtistSortField>(
        title: l10n.artists,
        currentField: _sortField,
        sortAscending: _sortAscending,
        options: [
          SortOptionItem(
            value: ArtistSortField.artist,
            label: l10n.sortArtistAsc,
            icon: Icons.mic_rounded,
          ),
          SortOptionItem(
            value: ArtistSortField.songCount,
            label: l10n.sortTrackCount,
            icon: Icons.format_list_numbered_rounded,
          ),
        ],
      ),
    );
    if (result != null) {
      setState(() {
        _sortField = result.field;
        _sortAscending = result.sortAscending;
      });
      final settings = ref.read(settingsServiceProvider);
      settings.artistSortField = result.field;
      settings.artistSortAscending = result.sortAscending;
    }
  }
}

class _ArtistListItem extends ConsumerStatefulWidget {
  const _ArtistListItem({
    required this.artist,
    required this.selected,
    required this.onTap,
    this.isSelectionMode = false,
    this.isSelectedInSelectionMode = false,
    this.selectedArtists,
    this.onSelectionToggled,
    this.onLongPress,
    this.onMultiSelect,
  });

  final ArtistSummary artist;
  final bool selected;
  final VoidCallback onTap;
  final bool isSelectionMode;
  final bool isSelectedInSelectionMode;
  final List<ArtistSummary>? selectedArtists;
  final VoidCallback? onSelectionToggled;
  final VoidCallback? onLongPress;
  final void Function(String artistKey)? onMultiSelect;

  @override
  ConsumerState<_ArtistListItem> createState() => _ArtistListItemState();
}

class _ArtistListItemState extends ConsumerState<_ArtistListItem> {
  String? _cachedImagePath;
  StreamSubscription<String>? _sub;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _cachedImagePath = widget.artist.cachedImagePath;
    _sub = TheAudioDbArtistService.instance.onArtistImageUpdated
        .listen((queryKey) {
      if (queryKey == widget.artist.queryKey && mounted) {
        _refreshImage();
      }
    });
    _scheduleFetchIfNeeded();
  }

  void _scheduleFetchIfNeeded() {
    if (_cachedImagePath != null &&
        _cachedImagePath!.isNotEmpty &&
        File(_cachedImagePath!).existsSync()) {
      return;
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      TheAudioDbArtistService.instance
          .fetchAndCacheArtistImage(widget.artist)
          .then((path) {
        if (!mounted) return;
        if (path != null && path.isNotEmpty && path != _cachedImagePath) {
          setState(() {
            _cachedImagePath = path;
          });
        }
      });
    });
  }

  Future<void> _refreshImage() async {
    final path = await TheAudioDbArtistService.instance
        .fetchAndCacheArtistImage(widget.artist);
    if (!mounted) return;
    if (path != null && path.isNotEmpty && path != _cachedImagePath) {
      setState(() {
        _cachedImagePath = path;
      });
    }
  }

  @override
  void didUpdateWidget(covariant _ArtistListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.artist.queryKey != oldWidget.artist.queryKey) {
      _cachedImagePath = widget.artist.cachedImagePath;
      _scheduleFetchIfNeeded();
    } else if (widget.artist.cachedImagePath != null &&
        widget.artist.cachedImagePath != _cachedImagePath) {
      _cachedImagePath = widget.artist.cachedImagePath;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final artist = widget.artist;
    final songCountLabel = l10n.songCount(artist.songCount);
    final subtitleParts = <String>[
      songCountLabel,
      if (artist.hasDistinctCanonicalName) artist.canonicalName!.trim(),
      if ((artist.country?.trim().isNotEmpty ?? false)) artist.country!.trim(),
    ];
    if (artist.disambiguation?.trim().isNotEmpty ?? false) {
      subtitleParts.add(artist.disambiguation!.trim());
    }

    final isItemHighlighted = widget.isSelectionMode
        ? widget.isSelectedInSelectionMode
        : widget.selected;
    final backgroundColor = isItemHighlighted
        ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.7)
        : Colors.transparent;

    final displayImagePath = _cachedImagePath ?? artist.cachedImagePath;

    return DraggableArtistItem(
      artist: artist,
      isSelectionMode: widget.isSelectionMode,
      isSelected: isItemHighlighted,
      selectedArtists: widget.selectedArtists,
      child: RepaintBoundary(
        child: Material(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onSecondaryTapDown: (details) {
              if (!widget.isSelectionMode) {
                showArtistContextMenu(
                  context: context,
                  globalPosition: details.globalPosition,
                  ref: ref,
                  artist: artist,
                  onMultiSelect: widget.onMultiSelect,
                  showViewDetails: false,
                );
              }
            },
            onLongPress: () {
              if (widget.onLongPress != null) {
                widget.onLongPress!();
              } else if (!widget.isSelectionMode) {
                showArtistBottomSheet(
                  context: context,
                  ref: ref,
                  artist: artist,
                  onMultiSelect: widget.onMultiSelect,
                );
              }
            },
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              enableFeedback: false,
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                child: Row(
                  children: [
                    if (widget.isSelectionMode)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: widget.isSelectedInSelectionMode,
                            onChanged: (_) =>
                                widget.onSelectionToggled?.call(),
                          ),
                        ),
                      ),
                    ArtistAvatar(
                      diameter: 38,
                      imagePath: displayImagePath,
                      imageUrl: artist.imageUrl,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  artist.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: isItemHighlighted
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                              RemoteMediaBadge.pillTrailing(
                                songs: artist.songs,
                                title: artist.name,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitleParts.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArtistDetailPane extends StatelessWidget {
  const _ArtistDetailPane({
    required this.artist,
    required this.emptyLabel,
    this.hasBottomPanel = false,
  });

  final ArtistSummary? artist;
  final String emptyLabel;
  final bool hasBottomPanel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentArtist = artist;
    if (currentArtist == null) {
      return DetailEmptyPane(
        icon: ArtistMicIcon(
          size: 56,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        label: emptyLabel,
      );
    }

    return ArtistDetailContent(
      artist: currentArtist,
      showSelectionPanel: false,
      hasBottomPanel: hasBottomPanel,
    );
  }
}




