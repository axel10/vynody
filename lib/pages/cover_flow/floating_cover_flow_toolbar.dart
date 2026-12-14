import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/player/library/library_source_filter.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/app_icons.dart';

import '../../dialogs/library_source_filter_dialog.dart';
import '../../dialogs/sort_options_dialog.dart';
import '../../l10n/app_localizations.dart';

class FloatingCoverFlowToolbar extends StatefulWidget {
  const FloatingCoverFlowToolbar({
    super.key,
    required this.albumCount,
    required this.sortField,
    required this.sortAscending,
    required this.onViewModeToggled,
    required this.onShufflePressed,
    required this.onSortChanged,
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onSearchCleared,
    this.isDesktop = false,
  });

  final int albumCount;
  final AlbumSortField sortField;
  final bool sortAscending;
  final VoidCallback onViewModeToggled;
  final VoidCallback onShufflePressed;
  final void Function(AlbumSortField field, bool sortAscending) onSortChanged;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchCleared;
  final bool isDesktop;

  @override
  State<FloatingCoverFlowToolbar> createState() =>
      _FloatingCoverFlowToolbarState();
}

class _FloatingCoverFlowToolbarState extends State<FloatingCoverFlowToolbar> {
  bool _isSearchExpanded = false;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _isSearchExpanded = widget.searchQuery.isNotEmpty;
  }

  @override
  void didUpdateWidget(covariant FloatingCoverFlowToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery.isNotEmpty && !_isSearchExpanded) {
      _isSearchExpanded = true;
    }
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _expandSearch() {
    setState(() {
      _isSearchExpanded = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  void _collapseSearch() {
    widget.onSearchCleared();
    _searchFocusNode.unfocus();
    setState(() {
      _isSearchExpanded = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    final pillBg = isDark
        ? Colors.black.withValues(alpha: 0.65)
        : Colors.white.withValues(alpha: 0.85);
    final borderColor = theme.colorScheme.outlineVariant.withValues(alpha: 0.35);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left: Album badge with back button
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 0.8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: '${l10n.gridView} (ESC)',
                iconSize: AppIcons.isDesktopPlatform ? 18 : 20,
                visualDensity: VisualDensity.compact,
                onPressed: widget.onViewModeToggled,
                icon: Icon(AppIcons.pick(AppIcons.back, kAppBackIcon)),
              ),
              const SizedBox(width: 2),
              Icon(
                AppIcons.pick(AppIcons.album, Icons.album_rounded),
                size: 16,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                '${l10n.albums} (${widget.albumCount})',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),

        const SizedBox(width: 12),

        // Right: Control buttons (Search, Shuffle, Sort)
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 0.8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeInOutCubic,
                  child: _isSearchExpanded
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(width: 8),
                            Icon(
                              AppIcons.pick(AppIcons.search, Icons.search_rounded),
                              size: AppIcons.isDesktopPlatform ? 16 : 18,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth: 100,
                                maxWidth: widget.isDesktop ? 220 : 160,
                              ),
                              child: Focus(
                                onKeyEvent: (node, event) {
                                  if (event is KeyDownEvent &&
                                      event.logicalKey ==
                                          LogicalKeyboardKey.escape) {
                                    _collapseSearch();
                                    return KeyEventResult.handled;
                                  }
                                  return KeyEventResult.ignored;
                                },
                                child: TextField(
                                  focusNode: _searchFocusNode,
                                  controller: widget.searchController,
                                  onChanged: widget.onSearchChanged,
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: (_) {
                                    _searchFocusNode.unfocus();
                                  },
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 13,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    border: InputBorder.none,
                                    hintText: l10n.searchAlbums,
                                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                                      fontSize: 13,
                                      color: theme.colorScheme.onSurfaceVariant
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: widget.searchQuery.isNotEmpty
                                  ? l10n.clearSearch
                                  : l10n.closeSearch,
                              iconSize: 18,
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 28,
                                minHeight: 28,
                              ),
                              onPressed: () {
                                if (widget.searchQuery.isNotEmpty) {
                                  widget.onSearchCleared();
                                } else {
                                  _collapseSearch();
                                }
                              },
                              icon: Icon(
                                AppIcons.pick(AppIcons.close, Icons.close_rounded),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 16,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              color: borderColor,
                            ),
                          ],
                        )
                      : IconButton(
                          tooltip: l10n.search,
                          iconSize: AppIcons.isDesktopPlatform ? 18 : 20,
                          visualDensity: VisualDensity.compact,
                          onPressed: _expandSearch,
                          icon: Icon(
                            AppIcons.pick(AppIcons.search, Icons.search_rounded),
                          ),
                        ),
                ),
                Consumer(
                  builder: (context, ref, child) {
                    final filter = ref.watch(librarySourceFilterProvider);
                    final isFiltered = filter.type != LibrarySourceType.all;
                    return IconButton(
                      tooltip: l10n.filterBySource,
                      iconSize: AppIcons.isDesktopPlatform ? 18 : 20,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => showLibrarySourceFilterDialog(context),
                      icon: Badge(
                        isLabelVisible: isFiltered,
                        smallSize: 6,
                        child: Icon(
                          AppIcons.pick(AppIcons.sliders, Icons.tune_rounded),
                          color: isFiltered ? theme.colorScheme.primary : null,
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  tooltip: l10n.shuffleAlbumOrder,
                  iconSize: AppIcons.isDesktopPlatform ? 18 : 20,
                  visualDensity: VisualDensity.compact,
                  onPressed: widget.onShufflePressed,
                  icon: Icon(
                    AppIcons.pick(AppIcons.shuffle, Icons.shuffle_rounded),
                  ),
                ),
                IconButton(
                  tooltip: l10n.albumSort,
                  iconSize: AppIcons.isDesktopPlatform ? 18 : 20,
                  visualDensity: VisualDensity.compact,
                  onPressed: () async {
                    final result = await showDialog<SortResult<AlbumSortField>>(
                      context: context,
                      builder: (context) => SortOptionsDialog<AlbumSortField>(
                        title: l10n.albumSort,
                        currentField: widget.sortField,
                        sortAscending: widget.sortAscending,
                        options: [
                          SortOptionItem(
                            value: AlbumSortField.artist,
                            label: l10n.sortArtistAsc,
                            icon: AppIcons.pick(AppIcons.artist, Icons.mic_rounded),
                          ),
                          SortOptionItem(
                            value: AlbumSortField.title,
                            label: l10n.sortTitleAsc,
                            icon: AppIcons.pick(AppIcons.album, Icons.album_rounded),
                          ),
                          SortOptionItem(
                            value: AlbumSortField.trackCount,
                            label: l10n.sortTrackCount,
                            icon: AppIcons.pick(
                              AppIcons.list,
                              Icons.format_list_numbered_rounded,
                            ),
                          ),
                          SortOptionItem(
                            value: AlbumSortField.duration,
                            label: l10n.sortDuration,
                            icon: AppIcons.pick(
                              AppIcons.timer,
                              Icons.access_time_rounded,
                            ),
                          ),
                          SortOptionItem(
                            value: AlbumSortField.recentAdded,
                            label: l10n.sortRecentAdded,
                            icon: AppIcons.pick(
                              AppIcons.plusCircle,
                              Icons.add_circle_outline_rounded,
                            ),
                          ),
                        ],
                      ),
                    );
                    if (result != null) {
                      widget.onSortChanged(result.field, result.sortAscending);
                    }
                  },
                  icon: Icon(AppIcons.pick(AppIcons.sort, Icons.sort_rounded)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
