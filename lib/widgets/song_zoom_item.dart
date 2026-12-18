import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import '../models/music_file.dart';
import '../l10n/app_localizations.dart';
import '../utils/time_format_utils.dart';
import '../widgets/song_thumbnail.dart';
import '../widgets/playing_equalizer_icon.dart';
import '../player/audio/audio_riverpod.dart';
import '../player/metadata/metadata_database.dart';
import 'remote_media_badge.dart';
import 'system_media_badge.dart';
import 'draggable_song_item.dart';
import 'folder_layout_utils.dart';
import 'library_selection_scope.dart';
import 'zoom_media_item_content.dart';

/// Unified song item widget that smoothly morphs between Compact List,
/// Standard List, Small Grid, and Large Grid based on [FolderZoomLayoutMetrics].
class SongZoomItem extends ConsumerWidget {
  const SongZoomItem({
    super.key,
    required this.song,
    required this.metrics,
    required this.isCurrent,
    required this.isPlaying,
    this.isSelected,
    this.isSelectionMode,
    this.selectedPaths,
    this.isHighlighted = false,
    this.customCover,
    this.showRemoteBadge = false,
    this.showSystemMediaBadge = false,
    this.trailing,
    this.trailingWidth,
    this.dragHandle,
    this.enableDrag = true,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTapDown,
    this.index,
    this.section,
  });

  final MusicFile song;
  final FolderZoomLayoutMetrics metrics;
  final int? index;

  /// 本条目所属的网格段，必须与 `SliverAnimatedZoomGridDelegate.section` 一致。
  ///
  /// 一页里只有一个网格时留空即可；一页挂多个网格（目录 + 歌曲）时，冻结的
  /// 「单侧可见条目」表按段分开，索引才对得上。
  final Object? section;
  final bool isCurrent;
  final bool isPlaying;
  final bool? isSelected;
  final bool? isSelectionMode;
  final Iterable<String>? selectedPaths;
  final bool isHighlighted;

  /// Optional custom cover widget to override default [SongThumbnail.fromSong].
  final Widget? customCover;

  /// Whether to show the remote media badge (cloud icon) in the corner of the cover.
  final bool showRemoteBadge;

  /// Whether to show the system media library badge in the corner of the cover.
  final bool showSystemMediaBadge;

  /// Optional trailing widget in list mode (e.g. favorite button + context menu).
  final Widget? trailing;

  /// Width reserved for [trailing] in list mode. Defaults to 44.0.
  final double? trailingWidth;

  final Widget? dragHandle;
  final bool enableDrag;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final void Function(TapDownDetails)? onSecondaryTapDown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final gridMorph = metrics.gridMorph;
    final isGridTarget = metrics.isGridTarget;

    final isGlobalSelectionActive = ref.watch(
      librarySelectionStateProvider.select(
        (s) => s.isActive && s.scope != LibrarySelectionScope.none,
      ),
    );
    final isGlobalSongSelected = isGlobalSelectionActive
        ? ref.watch(
            librarySelectionStateProvider.select(
              (s) => s.selectedKeys.contains(song.path),
            ),
          )
        : false;

    final effectiveSelectionMode = isSelectionMode ?? isGlobalSelectionActive;
    final effectiveSelected = isSelected ??
        selectedPaths?.contains(song.path) ??
        isGlobalSongSelected;

    VoidCallback? effectiveOnTap = onTap;
    if (effectiveOnTap == null && effectiveSelectionMode) {
      effectiveOnTap = () {
        ref.read(librarySelectionStateProvider.notifier).toggle(song.path);
      };
    }

    final metadata = ref.watch(
      scannerServiceProvider.select((s) => s.metadataMap[song.path]),
    );

    final isMissing = song.isMissing;
    final artist = metadata?.artist ?? song.artist ?? l10n.unknownArtist;
    final album = metadata?.album ?? song.album ?? l10n.unknownAlbum;
    final artistAlbumText = '$artist - $album';

    final trackNumber = metadata?.trackNumber ?? song.trackNumber;
    final trackStr = (trackNumber != null && trackNumber > 0)
        ? trackNumber.toString().padLeft(2, '0')
        : null;
    final durationStr =
        (metadata?.duration ?? song.durationMillis).toFormattedDuration();
    // 远程曲目的 path 是虚拟 URI（subsonic://<server>/<id>、jellyfin://…），
    // 不带扩展名；真实后缀在 name 里（`<title>.<suffix>`）。两者都取不到就当作
    // 未知，直接把格式这一段以及横屏表格的格式列整列去掉，不要显示 UNKNOWN。
    final pathExt = _fileExtensionOf(song.path);
    final ext = pathExt.isNotEmpty ? pathExt : _fileExtensionOf(song.name);
    final formatStr = ext.isEmpty ? null : ext.toUpperCase();
    final durationFormatText = [
      ?trackStr,
      durationStr,
      ?formatStr,
    ].join(' | ');

    // 封面
    final thumbnail = SongThumbnail.fromSong(
      song,
      size: zoomItemThumbnailSizeFor(metrics),
      width: double.infinity,
      height: double.infinity,
      borderRadius: BorderRadius.zero,
    );

    final isSystemMedia = showSystemMediaBadge &&
        !RemoteMediaHelper.isRemote(song) &&
        (song.path.startsWith('ipod-library://') ||
            ((metadata?.sourceFlags ?? 0) & SongSourceFlags.systemMedia) != 0 ||
            ref.watch(
              scannerServiceProvider.select(
                (s) => s.isSystemMediaSong(song.path),
              ),
            ));

    final coverWidget = ExcludeSemantics(
      child: Opacity(
        opacity: isMissing ? 0.35 : 1.0,
        child: SystemMediaBadge.wrapCover(
          show: isSystemMedia,
          fit: StackFit.expand,
          top: lerpDouble(2.5, 4.0, gridMorph)!,
          right: lerpDouble(2.5, 4.0, gridMorph)!,
          iconSize: lerpDouble(10.0, 13.0, gridMorph)!,
          padding: lerpDouble(2.5, 4.0, gridMorph)!,
          child: RemoteMediaBadge.wrapCover(
            showRemoteBadge: showRemoteBadge,
            fit: StackFit.expand,
            song: song,
            title: song.displayName,
            top: 4.0,
            right: 4.0,
            child: customCover ?? thumbnail,
          ),
        ),
      ),
    );

    final cover = ZoomItemCover(
      metrics: metrics,
      isSelected: effectiveSelected,
      isSelectionMode: effectiveSelectionMode,
      isHighlighted: isHighlighted,
      onToggleSelect: effectiveOnTap,
      child: coverWidget,
    );

    // 拖拽把手与行尾内容
    final isDesktop =
        !kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux);

    Widget? trailingWidget;
    if (effectiveSelectionMode) {
      if (dragHandle != null) {
        trailingWidget = IconTheme(
          data: theme.iconTheme.copyWith(
            color: isCurrent && !isMissing
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
          child: dragHandle!,
        );
      }
    } else if (trailing != null) {
      trailingWidget = trailing;
    } else if (isDesktop) {
      if (dragHandle != null) {
        trailingWidget = IconTheme(
          data: theme.iconTheme.copyWith(
            color: isCurrent && !isMissing
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
          ),
          child: dragHandle!,
        );
      }
    }

    // 字体样式与平滑字号：
    // 统一使用插件提供的锁定整数字号（render*FontSize），避免过渡期每帧改字号
    // 触发底层文字引擎重建字形图集（CreateGlyphAtlas）；视觉上的连续字号缩放由
    // ZoomItemScaffold 内的 ZoomScaledTextBox 在 GPU 矩阵层平滑完成。
    final isPortrait = metrics.isPortrait;
    final titleSize = metrics.renderTitleFontSize;
    final subSize = metrics.renderSubtitleFontSize;
    final infoSize = metrics.renderInfoFontSize;

    final titleColor = isMissing
        ? theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.55)
        : isCurrent
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurface;
    final subtitleColor = isMissing
        ? theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)
        : isCurrent && !isGridTarget
            ? theme.colorScheme.primary.withValues(alpha: 0.8)
            : theme.colorScheme.onSurfaceVariant;
    final infoColor = isMissing
        ? theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4)
        : isCurrent
            ? theme.colorScheme.primary.withValues(alpha: 0.6)
            : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7);

    final titleStyle = (!isGridTarget
            ? (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
                fontWeight: isCurrent && !isMissing
                    ? FontWeight.bold
                    : FontWeight.normal,
              )
            : ((isPortrait
                        ? theme.textTheme.titleSmall
                        : theme.textTheme.titleMedium) ??
                    const TextStyle())
                .copyWith(fontWeight: FontWeight.w600))
        .copyWith(
      color: titleColor,
      fontSize: titleSize,
      height: 1.25,
    );

    final subtitleStyle =
        (theme.textTheme.bodySmall ?? const TextStyle()).copyWith(
      fontSize: subSize,
      height: 1.2,
      color: subtitleColor,
    );

    final infoStyle = (theme.textTheme.bodySmall ?? const TextStyle()).copyWith(
      fontSize: infoSize,
      height: 1.2,
      color: infoColor,
    );

    final listCoverSize = getFolderListCoverSize(metrics.animatedZoomScale);
    final coverProgress = (listCoverSize / 40.0).clamp(0.0, 1.0);
    final selectionOffset = (effectiveSelectionMode && gridMorph < 0.5)
        ? (28.0 * (1.0 - coverProgress))
        : 0.0;

    final Widget? fallbackLeading = effectiveSelectionMode && gridMorph < 0.5
        ? Checkbox(
            value: effectiveSelected,
            onChanged: (_) => effectiveOnTap?.call(),
            fillColor: WidgetStateProperty.all(Colors.white),
            checkColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          )
        : null;

    final scaffold = ZoomItemScaffold(
      metrics: metrics,
      index: index,
      section: section,
      cover: cover,
      textColumn: ZoomMediaItemContent(
        metrics: metrics,
        childIndex: index,
        section: section,
        titleBuilder: (style, portraitExpandT) {
          final titleText = Text(
            song.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          );
          if (!isCurrent || isMissing) {
            return titleText;
          }
          final eqSize = effectiveMetricsOrDefault(metrics, portraitExpandT);
          return _SongTitleWithEqualizer(
            equalizer: PlayingEqualizerIcon(
              color: theme.colorScheme.primary,
              size: eqSize.size,
              isPlaying: isPlaying,
            ),
            eqSize: eqSize.size,
            eqGap: eqSize.gap,
            title: titleText,
          );
        },
        gridSubtitleText: artistAlbumText,
        portraitSubtitleText: artistAlbumText,
        portraitInfoText: durationFormatText,
        landscapeSubtitleText: artist,
        landscapeMiddleText: album,
        landscapeMiddleColor: isMissing
            ? theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4)
            : theme.colorScheme.onSurfaceVariant,
        landscapeTrackText: trackStr,
        landscapeTrackColor: isCurrent
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
        landscapeBadgeText: formatStr,
        landscapeTrailingText: durationStr,
        titleStyle: titleStyle,
        subtitleStyle: subtitleStyle,
        infoStyle: infoStyle,
      ),
      isSelected: effectiveSelected,
      isSelectionMode: effectiveSelectionMode,
      isHighlighted: isHighlighted,
      selectionOffset: selectionOffset,
      trailing: trailingWidget,
      trailingWidth: trailingWidth ?? (trailingWidget != null ? 44.0 : 0.0),
      fallbackLeadingWhenNoCover: fallbackLeading,
      onTap: effectiveOnTap,
      onLongPress: onLongPress,
      onSecondaryTapDown: onSecondaryTapDown,
    );

    final String songA11yLabel = [
      ?trackStr,
      song.displayName,
      artistAlbumText,
      durationStr,
    ].join(', ');

    return Semantics(
      container: true,
      button: true,
      onTap: isMissing ? null : effectiveOnTap,
      label: songA11yLabel,
      selected: effectiveSelectionMode ? effectiveSelected : null,
      enabled: !isMissing,
      child: ExcludeSemantics(
        child: DraggableSongItem(
          song: song,
          enabled: !isMissing && enableDrag,
          isSelected: effectiveSelected,
          isSelectionMode: effectiveSelectionMode,
          selectedPaths: selectedPaths,
          child: scaffold,
        ),
      ),
    );
  }
}
({double size, double gap}) effectiveMetricsOrDefault(
  FolderZoomLayoutMetrics metrics,
  double portraitExpandT,
) {
  if (metrics.renderAsGrid || !metrics.isPortrait) {
    return (size: 16.0, gap: 6.0);
  }
  return (
    size: lerpDouble(15.0, 16.0, portraitExpandT)!,
    gap: lerpDouble(5.0, 6.0, portraitExpandT)!,
  );
}

enum _TitleEqSlot { equalizer, title }

/// 标题行带播放均衡器：宽度不足 40dp 时在纯布局阶段收起均衡器，避免窄容器溢出，
/// 同时免去内层 `LayoutBuilder` 重建。
class _SongTitleWithEqualizer extends StatelessWidget {
  const _SongTitleWithEqualizer({
    required this.equalizer,
    required this.eqSize,
    required this.eqGap,
    required this.title,
  });

  final Widget equalizer;
  final double eqSize;
  final double eqGap;
  final Widget title;

  @override
  Widget build(BuildContext context) {
    return CustomMultiChildLayout(
      delegate: _SongTitleWithEqualizerDelegate(eqSize: eqSize, eqGap: eqGap),
      children: [
        LayoutId(
          id: _TitleEqSlot.equalizer,
          child: ClipRect(child: equalizer),
        ),
        LayoutId(id: _TitleEqSlot.title, child: title),
      ],
    );
  }
}

class _SongTitleWithEqualizerDelegate extends MultiChildLayoutDelegate {
  _SongTitleWithEqualizerDelegate({
    required this.eqSize,
    required this.eqGap,
  });

  final double eqSize;
  final double eqGap;

  @override
  void performLayout(Size size) {
    final bool showEq = size.width >= 40.0;
    if (hasChild(_TitleEqSlot.equalizer)) {
      if (showEq) {
        layoutChild(
          _TitleEqSlot.equalizer,
          BoxConstraints.tightFor(width: eqSize, height: eqSize),
        );
        positionChild(
          _TitleEqSlot.equalizer,
          Offset(0.0, ((size.height - eqSize) / 2.0).clamp(0.0, size.height)),
        );
      } else {
        layoutChild(
          _TitleEqSlot.equalizer,
          const BoxConstraints.tightFor(width: 0.0, height: 0.0),
        );
        positionChild(_TitleEqSlot.equalizer, Offset.zero);
      }
    }
    if (hasChild(_TitleEqSlot.title)) {
      final double textLeft = showEq ? (eqSize + eqGap) : 0.0;
      final double textWidth = math.max(0.0, size.width - textLeft);
      layoutChild(
        _TitleEqSlot.title,
        BoxConstraints.tightFor(width: textWidth, height: size.height),
      );
      positionChild(_TitleEqSlot.title, Offset(textLeft, 0.0));
    }
  }

  @override
  bool shouldRelayout(_SongTitleWithEqualizerDelegate oldDelegate) =>
      oldDelegate.eqSize != eqSize || oldDelegate.eqGap != eqGap;
}

/// 取扩展名（去掉前导点，保持原大小写）。取不到返回空串。
///
/// 本地文件的 path 带真实后缀；远程曲目的 path 是虚拟 URI
/// （`subsonic://<server>/<id>`），没有后缀，只能退回 name（`<title>.<suffix>`）。
String _fileExtensionOf(String value) {
  if (value.isEmpty) return '';
  final ext = p.extension(value);
  return ext.startsWith('.') ? ext.substring(1) : ext;
}
