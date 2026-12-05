import 'package:flutter/material.dart';

import '../models/music_file.dart';
import 'folder_layout_utils.dart';
import 'remote_media_badge.dart';
import 'song_thumbnail.dart';
import 'zoom_media_item_content.dart';

/// 流派 / 年份等分类摘要条目的自适应缩放卡片，
/// 随档位在「列表（封面在左）」与「网格（封面在上）」之间连续变形。
class CategoryZoomItem extends StatelessWidget {
  const CategoryZoomItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.songs,
    required this.fallbackIcon,
    required this.metrics,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTapDown,
    this.onToggleSelect,
    this.onPlay,
    this.customCover,
  });

  final String title;
  final String subtitle;
  final List<MusicFile> songs;
  final IconData fallbackIcon;
  final FolderZoomLayoutMetrics metrics;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final void Function(TapDownDetails details)? onSecondaryTapDown;
  final VoidCallback? onToggleSelect;
  final VoidCallback? onPlay;
  final Widget? customCover;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gridMorph = metrics.gridMorph;
    final representativeSong = songs.isNotEmpty ? songs.first : null;

    final Widget rawCover = customCover ??
        (representativeSong != null
            ? RemoteMediaBadge.wrapCover(
                songs: songs,
                title: title,
                top: 4.0,
                right: 4.0,
                child: SongThumbnail.fromSong(
                  representativeSong,
                  size: 250,
                  width: double.infinity,
                  height: double.infinity,
                ),
              )
            : Container(
                color: theme.colorScheme.surfaceContainerHighest,
                alignment: Alignment.center,
                child: Icon(
                  fallbackIcon,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ));

    final cover = ZoomItemCover(
      metrics: metrics,
      isSelected: isSelected,
      isSelectionMode: isSelectionMode,
      onToggleSelect: onToggleSelect ?? onTap,
      onPlay: onPlay,
      child: rawCover,
    );

    final titleColor = isSelectionMode && isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface;
    final isGridTarget = metrics.isGridTarget;
    final isPortrait = metrics.isPortrait;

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

    final listCoverSize = getFolderListCoverSize(metrics.animatedZoomScale);
    final coverProgress = (listCoverSize / 40.0).clamp(0.0, 1.0);
    final selectionOffset = (isSelectionMode && gridMorph < 0.5)
        ? (28.0 * (1.0 - coverProgress))
        : 0.0;

    return ZoomItemScaffold(
      metrics: metrics,
      cover: cover,
      textColumn: ZoomMediaItemContent(
        metrics: metrics,
        titleBuilder: (style, _) => Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
        gridSubtitleText: subtitle,
        portraitSubtitleText: subtitle,
        portraitInfoText: '',
        landscapeSubtitleText: subtitle,
        titleStyle: titleStyle,
        subtitleStyle: subtitleStyle,
        infoStyle: infoStyle,
      ),
      titleColor: titleColor,
      listTitleFontWeight: FontWeight.normal,
      isSelected: isSelected,
      isSelectionMode: isSelectionMode,
      selectionOffset: selectionOffset,
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTapDown: onSecondaryTapDown,
      fallbackLeadingWhenNoCover: isSelectionMode && gridMorph < 0.5
          ? Checkbox(
              value: isSelected,
              onChanged: (_) => (onToggleSelect ?? onTap)?.call(),
              fillColor: WidgetStateProperty.all(Colors.white),
              checkColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            )
          : null,
    );
  }
}
