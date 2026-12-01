import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../models/album_summary.dart';
import '../pages/album_detail_page.dart' show albumCoverFlipTag;
import 'cover_flip_route.dart';
import 'folder_layout_utils.dart';
import 'remote_media_badge.dart';
import 'song_thumbnail.dart';

/// 专辑条目，随档位在「列表（封面在左）」与「网格（封面在上）」之间连续变形。
class AlbumZoomItem extends StatelessWidget {
  const AlbumZoomItem({
    super.key,
    required this.album,
    required this.metrics,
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

    final listCoverSize = getFolderListCoverSize(metrics.animatedZoomScale);
    final coverProgress = (listCoverSize / 40.0).clamp(0.0, 1.0);
    final selectionOffset = (isSelectionMode && gridMorph < 0.5)
        ? (28.0 * (1.0 - coverProgress))
        : 0.0;

    return ZoomItemScaffold(
      metrics: metrics,
      cover: cover,
      titleText: album.title,
      subtitleText: subtitleText ?? album.artist,
      titlePrefix: titlePrefix,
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
