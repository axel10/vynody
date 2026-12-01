import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/album_summary.dart';
import '../pages/album_detail_page.dart' show albumCoverFlipTag;
import 'cover_flip_route.dart';
import 'folder_layout_utils.dart';
import 'remote_media_badge.dart';
import 'song_thumbnail.dart';
import 'zoom_media_item_content.dart';

/// 专辑条目，随档位在「列表（封面在左）」与「网格（封面在上）」之间连续变形。
class AlbumZoomItem extends StatelessWidget {
  const AlbumZoomItem({
    super.key,
    required this.album,
    required this.metrics,
    this.index,
    this.section,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.enableHero = true,
    this.trailing,
    this.trailingWidth,
    this.subtitleText,
    this.titlePrefix,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTapDown,
    this.onPlay,
    this.onToggleSelect,
    this.customCover,
  });

  final AlbumSummary album;
  final FolderZoomLayoutMetrics metrics;
  final int? index;
  final Object? section;
  final bool isSelected;
  final bool isSelectionMode;
  final bool enableHero;
  final Widget? trailing;
  final double? trailingWidth;
  final String? subtitleText;
  final Widget? titlePrefix;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final void Function(TapDownDetails details)? onSecondaryTapDown;

  /// 网格档位下封面右下角的悬浮播放按钮。
  final VoidCallback? onPlay;

  /// 多选态下直接切换选中（未提供时回落到 [onTap]）。
  final VoidCallback? onToggleSelect;

  /// 自定义封面（如远程媒体库专辑封面）；为 null 时使用本地 [SongThumbnail.fromAlbum]。
  final Widget? customCover;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gridMorph = metrics.gridMorph;

    final Widget coverWidget;
    if (customCover != null) {
      coverWidget = customCover!;
    } else {
      final thumbnail = SongThumbnail.fromAlbum(
        album,
        size: 250,
        width: double.infinity,
        height: double.infinity,
      );

      coverWidget = RemoteMediaBadge.wrapCover(
        songs: album.songs,
        title: album.title,
        top: 4.0,
        right: 4.0,
        child: thumbnail,
      );
    }

    final double coverBorderRadius = lerpDouble(8.0, 12.0, gridMorph) ?? 12.0;
    final cover = CoverFlipSource(
      tag: albumCoverFlipTag(album.id),
      borderRadius: coverBorderRadius,
      borderRadiusGetter: () => lerpDouble(8.0, 12.0, gridMorph) ?? 12.0,
      sourceBucketSize: 250.0,
      enabled: enableHero && !isSelectionMode,
      child: ZoomItemCover(
        metrics: metrics,
        isSelected: isSelected,
        isSelectionMode: isSelectionMode,
        onToggleSelect: onToggleSelect ?? onTap,
        onPlay: onPlay,
        child: coverWidget,
      ),
    );

    final titleColor = isSelectionMode && isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface;
    final l10n = AppLocalizations.of(context)!;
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

    final songCountText = l10n.songCount(album.trackCount);
    final yearText = album.yearRangeText;
    final genresText = album.genresText;
    final portraitInfoText = [
      songCountText,
      ?yearText,
      ?genresText,
    ].join(' | ');
    final double badgeColWidth =
        (yearText != null && yearText.length > 6) ? 92.0 : 60.0;

    final listCoverSize = getFolderListCoverSize(metrics.animatedZoomScale);
    final coverProgress = (listCoverSize / 40.0).clamp(0.0, 1.0);
    final selectionOffset = (isSelectionMode && gridMorph < 0.5)
        ? (28.0 * (1.0 - coverProgress))
        : 0.0;

    return ZoomItemScaffold(
      metrics: metrics,
      index: index,
      section: section,
      cover: cover,
      textColumn: ZoomMediaItemContent(
        metrics: metrics,
        childIndex: index,
        section: section,
        titleBuilder: (style, _) {
          final titleText = Text(
            album.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          );
          if (titlePrefix == null) {
            return titleText;
          }
          return Row(
            children: [
              titlePrefix!,
              Expanded(child: titleText),
            ],
          );
        },
        gridSubtitleText: subtitleText ?? album.artist,
        portraitSubtitleText: album.artist,
        portraitInfoText: portraitInfoText,
        landscapeSubtitleText: album.artist,
        landscapeMiddleText: genresText,
        landscapeBadgeText: yearText,
        landscapeTrailingText: songCountText,
        landscapeTrackColWidth: 0.0,
        landscapeBadgeColWidth: badgeColWidth,
        landscapeTrailingColWidth: 76.0,
        titleStyle: titleStyle,
        subtitleStyle: subtitleStyle,
        infoStyle: infoStyle,
      ),
      trailing: trailing,
      trailingWidth: trailingWidth,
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
