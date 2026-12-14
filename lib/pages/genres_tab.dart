import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/playback_source.dart';
import 'package:vynody/player/library/genre_library.dart';
import 'package:vynody/player/settings/settings_service.dart';
import '../utils/alphabet_index_utils.dart';
import '../utils/app_icons.dart';
import '../widgets/alphabet_index_bar.dart';
import '../dialogs/sort_options_dialog.dart';
import '../widgets/category_zoom_item.dart';
import '../widgets/folder_layout_utils.dart';
import '../widgets/folder_zoom_gesture_layer.dart';
import '../widgets/library_action_bar.dart';
import '../widgets/library_category_header.dart';
import '../widgets/library_master_pane_header.dart';
import '../widgets/library_toolbar_buttons.dart';
import '../widgets/library_zoom_popover.dart';
import 'genre_detail_page.dart';
import '../widgets/master_detail_scaffold.dart';
import '../widgets/library_selection_scope.dart';
import '../widgets/library_selection_panel.dart';
import '../widgets/draggable_genre_item.dart';
import '../widgets/genre_context_menu.dart';
import 'main_layout_riverpod.dart';

class GenresTab extends ConsumerStatefulWidget {
  final double contentTopPadding;
  final double contentLeftPadding;
  final VoidCallback? onBack;

  const GenresTab({
    super.key,
    this.contentTopPadding = 0.0,
    this.contentLeftPadding = 0.0,
    this.onBack,
  });

  @override
  ConsumerState<GenresTab> createState() => _GenresTabState();
}

class _GenresTabState extends ConsumerState<GenresTab>
    with SelectionStateMixin<GenresTab, String> {
  @override
  LibrarySelectionScope get selectionScope => LibrarySelectionScope.genre;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  FolderZoomLayoutMetrics? _latestMetrics;
  String _searchQuery = '';
  GenreSortField _sortField = GenreSortField.genre;
  bool _sortAscending = true;

  List<GenreSummary>? _lastRawGenres;
  String? _lastSearchQuery;
  GenreSortField? _lastSortField;
  bool? _lastSortAscending;
  List<GenreSummary>? _cachedFilteredGenres;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsServiceProvider);
    _sortField = settings.genreSortField;
    _sortAscending = settings.genreSortAscending;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<GenreSummary> _filterAndSortGenres(List<GenreSummary> genres) {
    final query = _searchQuery.toLowerCase();
    final filtered = genres
        .where(
          (genre) =>
              query.isEmpty || genre.name.toLowerCase().contains(query),
        )
        .toList();

    filtered.sort((a, b) {
      final compare = switch (_sortField) {
        GenreSortField.genre => compareAlphabetically(a.name, b.name),
        GenreSortField.songCount => a.songCount.compareTo(b.songCount),
      };
      if (compare != 0) {
        return _sortAscending ? compare : -compare;
      }
      final fallback = compareAlphabetically(a.name, b.name);
      return _sortAscending ? fallback : -fallback;
    });

    return filtered;
  }

  void _playAllVisible(List<GenreSummary> visibleGenres, {bool shuffle = false}) {
    final songs = <MusicFile>[];
    final seen = <String>{};
    for (final genre in visibleGenres) {
      for (final song in genre.songs) {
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
        type: PlaybackSourceType.genre,
        id: shuffle ? 'all_genres_shuffled' : 'all_genres',
        name: l10n.genres,
      ),
    );
  }

  Future<void> _openSortDialog(BuildContext context, AppLocalizations l10n) async {
    final result = await showDialog<SortResult<GenreSortField>>(
      context: context,
      builder: (context) => SortOptionsDialog<GenreSortField>(
        title: l10n.genres,
        currentField: _sortField,
        sortAscending: _sortAscending,
        options: [
          SortOptionItem(
            value: GenreSortField.genre,
            label: l10n.genres,
            icon: AppIcons.pick(AppIcons.genre, Icons.style_rounded),
          ),
          SortOptionItem(
            value: GenreSortField.songCount,
            label: l10n.sortTrackCount,
            icon: AppIcons.pick(AppIcons.list, Icons.format_list_numbered_rounded),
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
      settings.genreSortField = result.field;
      settings.genreSortAscending = result.sortAscending;
    }
  }

  @override
  Widget build(BuildContext context) {
    final genresAsync = ref.watch(genreLibraryProvider);
    final currentMusic = ref.watch(audioCurrentMusicProvider);
    final selectionScope = ref.watch(librarySelectionScopeProvider);
    final isSongSelectionMode = selectionScope == LibrarySelectionScope.library;
    final currentSelection = ref.watch(librarySelectionStateProvider);
    final isSelectionMode = selectionScope == LibrarySelectionScope.genre;

    final l10n = AppLocalizations.of(context)!;
    final genresLabel = l10n.genres;
    final noGenresLabel = l10n.emptyList;

    return genresAsync.when(
      // 曲库快照重算时保留上一次的列表，避免整页闪加载圈。
      skipLoadingOnReload: true,
      loading: () => const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            error.toString(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
      data: (genres) {
        if (!identical(_lastRawGenres, genres) ||
            _lastSearchQuery != _searchQuery ||
            _lastSortField != _sortField ||
            _lastSortAscending != _sortAscending) {
          _lastRawGenres = genres;
          _lastSearchQuery = _searchQuery;
          _lastSortField = _sortField;
          _lastSortAscending = _sortAscending;
          _cachedFilteredGenres = _filterAndSortGenres(genres);
        }
        final visibleGenres = _cachedFilteredGenres!;

        final List<MusicFile> selectedSongs;
        final List<MusicFile> allSongs;

        if (isSelectionMode) {
          selectedSongs = <MusicFile>[];
          final seenSelectedPaths = <String>{};
          for (final genre in visibleGenres) {
            if (isSelected(genre.queryKey)) {
              for (final song in genre.songs) {
                if (seenSelectedPaths.add(song.path)) {
                  selectedSongs.add(song);
                }
              }
            }
          }

          allSongs = <MusicFile>[];
          final seenAllPaths = <String>{};
          for (final genre in visibleGenres) {
            for (final song in genre.songs) {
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
        final genreZoomScale = ref.watch(
          settingsServiceProvider.select((s) => s.genreZoomScale),
        );
        final isMasterDetail = ref.watch(
          settingsServiceProvider.select((s) => s.genreMasterDetail),
        );
        final useSplitSelection = isLandscape && isMasterDetail;
        final currentGenreKey = ref.watch(selectedGenreKeyProvider);
        final selectedGenre = visibleGenres.isNotEmpty
            ? visibleGenres.firstWhere(
                (g) => g.queryKey == currentGenreKey,
                orElse: () => visibleGenres.first,
              )
            : null;

        final Widget? selectionPanel = isSelectionMode
            ? LibrarySelectionPanel(
                key: const ValueKey('genre-selection-panel'),
                selectedSongs: selectedSongs,
                allSongs: allSongs,
                title: l10n.selectedItemsCount(selectedCount),
                onToggleSelectAll: () =>
                    toggleSelectAll(visibleGenres.map((g) => g.queryKey)),
                onCancel: cancelSelection,
              )
            : (useSplitSelection && isSongSelectionMode
                ? LibrarySelectionPanel(
                    key: const ValueKey('song-selection-panel'),
                    selectedSongs: (selectedGenre?.songs ?? const <MusicFile>[])
                        .where((s) => currentSelection.selectedKeys.contains(s.path))
                        .toList(),
                    allSongs: selectedGenre?.songs ?? const <MusicFile>[],
                    onToggleSelectAll: () {
                      if (selectedGenre != null) {
                        ref.read(librarySelectionStateProvider.notifier).toggleSelectAll(
                              selectedGenre.songs.map((s) => s.path),
                              scope: LibrarySelectionScope.library,
                            );
                      }
                    },
                    onCancel: () {
                      ref.read(librarySelectionStateProvider.notifier).clear();
                    },
                  )
                : null);

        return MasterDetailScaffold<GenreSummary>(
          enableSplitView: isMasterDetail,
          items: visibleGenres,
          itemKey: (genre) => genre.queryKey,
          selectedKeyProvider: selectedGenreKeyProvider,
          onKeySelected: (ref, key) =>
              ref.read(selectedGenreKeyProvider.notifier).set(key),
          routeName: 'genre_detail',
          contentTopPadding: widget.contentTopPadding,
          contentLeftPadding: widget.contentLeftPadding,
          masterScrollController: _scrollController,
          hasPlayingMusic: currentMusic != null,
          isSelectionMode:
              isSelectionMode || (useSplitSelection && isSongSelectionMode),
          selectionPanel: selectionPanel,
          portraitScrollWrapper: (context, child) => FolderZoomGestureLayer(
            scope: LibraryZoomScope.genre,
            child: child,
          ),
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
                zoomScale: snapFolderZoomScale(genreZoomScale),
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
                      top: 16.0,
                    ),
                    sliver: SliverGrid(
                      gridDelegate:
                          SliverAnimatedZoomGridDelegate(metrics: metrics),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final genre = items[index];
                          final isItemSelection = isSelected(genre.queryKey);

                          return DraggableGenreItem(
                            genre: genre,
                            isSelectionMode: isSelectionMode,
                            isSelected: isItemSelection,
                            selectedGenres: isSelectionMode
                                ? items
                                    .where((g) => isSelected(g.queryKey))
                                    .toList()
                                : null,
                            child: CategoryZoomItem(
                              title: genre.name,
                              subtitle:
                                  '${l10n.songCount(genre.songCount)} · ${l10n.albumCount(genre.albumCount)}',
                              songs: genre.songs,
                              fallbackIcon: AppIcons.pick(AppIcons.genre, Icons.category_rounded),
                              metrics: metrics,
                              isSelected: isItemSelection,
                              isSelectionMode: isSelectionMode,
                              onTap: () {
                                handleItemTap(
                                  index: index,
                                  itemKey: genre.queryKey,
                                  allKeys: items.map((g) => g.queryKey).toList(),
                                  onNormalTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      settings: const RouteSettings(
                                        name: 'genre_detail',
                                      ),
                                      builder: (_) => GenreDetailPage(
                                        genre: genre,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              onLongPress: () {
                                lastAnchorIndex = index;
                                if (isSelectionMode) {
                                  toggleSelection(genre.queryKey);
                                } else if (!isSongSelectionMode) {
                                  enterSelectionMode(genre.queryKey);
                                }
                              },
                              onSecondaryTapDown: (details) {
                                if (!isSelectionMode) {
                                  showGenreContextMenu(
                                    context: context,
                                    globalPosition: details.globalPosition,
                                    ref: ref,
                                    genre: genre,
                                    onMultiSelect: (key) =>
                                        enterSelectionMode(key),
                                    showViewDetails: false,
                                  );
                                }
                              },
                              onToggleSelect: () =>
                                  toggleSelection(genre.queryKey),
                              onPlay: genre.songs.isEmpty
                                  ? null
                                  : () => ref
                                      .read(audioServiceProvider)
                                      .playPlaylist(
                                        genre.songs,
                                        source: PlaybackSource(
                                          type: PlaybackSourceType.genre,
                                          id: genre.name,
                                          name: genre.name,
                                        ),
                                      ),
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
          masterPaneHeaderBuilder: (headerContext) => LibraryMasterPaneHeader(
            searchController: _searchController,
            searchQuery: _searchQuery,
            searchHintText: l10n.search,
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
          masterToolbarBuilder: (context, isWide) => LibraryCategoryHeader(
            onBack: widget.onBack,
            title: genresLabel,
            countLabel: '${visibleGenres.length} $genresLabel',
            isWide: isWide,
            // 横屏主从分栏时搜索与排序都收进左栏（见 masterPaneHeaderBuilder）；
            // 关闭主从分栏后在横屏页头内展开展示。
            showSearch: !(isWide && isMasterDetail),
            showSortActionInWide: !isMasterDetail,
            searchController: _searchController,
            searchQuery: _searchQuery,
            searchHintText: l10n.search,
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
            onPlayAll: () => _playAllVisible(visibleGenres, shuffle: false),
            onShufflePlay: () => _playAllVisible(visibleGenres, shuffle: true),
            onSortPressed: () => _openSortDialog(context, l10n),
            extraActions: [
              LibraryToolbarAction(
                icon: AppIcons.pick(AppIcons.grid, Icons.grid_view_rounded),
                label: l10n.listView,
                wideButton: LibraryZoomButton(
                  scope: LibraryZoomScope.genre,
                  buttonSize: LibraryToolbarMetrics.buttonSize,
                ),
                menuEntries: (ctx) => [
                  libraryToolbarMenuEntry(
                    context: ctx,
                    icon: AppIcons.pick(AppIcons.grid, Icons.grid_view_rounded),
                    label: l10n.listView,
                    onTap: () => showLibraryZoomPopover(
                      ctx,
                      scope: LibraryZoomScope.genre,
                    ),
                  ),
                ],
              ),
            ],
          ),
          masterItemBuilder: (context, genre, index, isSelected, isWide, onTap) {
            final isItemSelection = this.isSelected(genre.queryKey);
            final item = _GenreListItem(
              genre: genre,
              selected: isWide && isSelected,
              isSelectionMode: isSelectionMode,
              isSelectedInSelectionMode: isItemSelection,
              selectedGenres: isSelectionMode
                  ? visibleGenres
                      .where((g) => this.isSelected(g.queryKey))
                      .toList()
                  : null,
              onTap: () {
                final genreIndex = visibleGenres.indexOf(genre);
                handleItemTap(
                  index: genreIndex >= 0 ? genreIndex : 0,
                  itemKey: genre.queryKey,
                  allKeys: visibleGenres.map((g) => g.queryKey).toList(),
                  onNormalTap: onTap,
                );
              },
              onLongPress: () {
                final genreIndex = visibleGenres.indexOf(genre);
                if (genreIndex >= 0) {
                  lastAnchorIndex = genreIndex;
                }
                if (isSelectionMode) {
                  toggleSelection(genre.queryKey);
                } else if (!isSongSelectionMode) {
                  enterSelectionMode(genre.queryKey);
                }
              },
              onSelectionToggled: () => toggleSelection(genre.queryKey),
              onMultiSelect: (key) => enterSelectionMode(key),
            );
            return item;
          },
          portraitOverlayBuilder: (context, bottomOffset, measureToolbar) {
            final showAlphabetBar = _sortField == GenreSortField.genre &&
                visibleGenres.length >= 12;
            if (!showAlphabetBar) return const SizedBox.shrink();
            final alphabetIndexMap = buildAlphabetIndexMap(
              visibleGenres,
              (genre) => genre.name,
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
                final leadingOffset =
                    widget.contentTopPadding + measureToolbar() + 16.0;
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
          detailBuilder: (context, genre) => GenreDetailContent(
            genre: genre,
            showSelectionPanel: false,
            hasBottomPanel: isSelectionMode || (isLandscape && isSongSelectionMode),
          ),
          detailPageBuilder: (context, genre) => GenreDetailPage(genre: genre),
          emptyMasterBuilder: (context) => Center(
            child: Text(
              noGenresLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          emptyDetailBuilder: (context) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppIcons.pick(AppIcons.genre, Icons.style_outlined),
                  size: 56,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  noGenresLabel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GenreListItem extends ConsumerWidget {
  const _GenreListItem({
    required this.genre,
    required this.selected,
    required this.onTap,
    this.onLongPress,
    this.isSelectionMode = false,
    this.isSelectedInSelectionMode = false,
    this.selectedGenres,
    this.onSelectionToggled,
    this.onMultiSelect,
  });

  final GenreSummary genre;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isSelectionMode;
  final bool isSelectedInSelectionMode;
  final List<GenreSummary>? selectedGenres;
  final VoidCallback? onSelectionToggled;
  final void Function(String genreKey)? onMultiSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isItemHighlighted =
        isSelectionMode ? isSelectedInSelectionMode : selected;
    final backgroundColor = isItemHighlighted
        ? (isSelectionMode
            ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.5)
            : theme.colorScheme.primaryContainer.withValues(alpha: 0.6))
        : Colors.transparent;

    return DraggableGenreItem(
      genre: genre,
      isSelectionMode: isSelectionMode,
      isSelected: isItemHighlighted,
      selectedGenres: selectedGenres,
      child: RepaintBoundary(
        child: Material(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onSecondaryTapDown: (details) {
              if (!isSelectionMode) {
                showGenreContextMenu(
                  context: context,
                  globalPosition: details.globalPosition,
                  ref: ref,
                  genre: genre,
                  onMultiSelect: onMultiSelect,
                  showViewDetails: false,
                );
              }
            },
            onLongPress: () {
              if (onLongPress != null) {
                onLongPress!();
              } else if (!isSelectionMode) {
                showGenreBottomSheet(
                  context: context,
                  ref: ref,
                  genre: genre,
                  onMultiSelect: onMultiSelect,
                );
              }
            },
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    if (isSelectionMode) ...[
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          value: isSelectedInSelectionMode,
                          onChanged: (_) {
                            if (onSelectionToggled != null) {
                              onSelectionToggled!();
                            } else {
                              onTap();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            genre.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                              color: selected ? theme.colorScheme.primary : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${l10n.songCount(genre.songCount)} · ${l10n.albumCount(genre.albumCount)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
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


