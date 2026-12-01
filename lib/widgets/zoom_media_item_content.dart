import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'folder_layout_utils.dart';

/// 通用媒体条目（歌曲 / 专辑）的自适应文本内容区。
///
/// 随 [FolderZoomLayoutMetrics] 在以下三种形态间平滑过渡：
/// - 网格态：封面下方两行（标题 + 副标题）；
/// - 竖屏列表态：在紧凑 2 行与标准/大列表 3 行之间连续插值；
/// - 横屏/宽屏列表态：左侧「标题 + 副标题」与右侧多列元数据（中间列、可选编号列、
///   胶囊标签列、末列）水平对齐展示。
class ZoomMediaItemContent extends StatelessWidget {
  const ZoomMediaItemContent({
    super.key,
    required this.metrics,
    this.childIndex,
    this.section,
    required this.titleBuilder,
    required this.gridSubtitleText,
    required this.portraitSubtitleText,
    required this.portraitInfoText,
    required this.landscapeSubtitleText,
    this.landscapeMiddleText,
    this.landscapeMiddleColor,
    this.landscapeTrackText,
    this.landscapeTrackColor,
    this.landscapeBadgeText,
    this.landscapeTrailingText = '',
    this.landscapeTrackColWidth = 36.0,
    this.landscapeBadgeColWidth = 60.0,
    this.landscapeTrailingColWidth = 56.0,
    required this.titleStyle,
    required this.subtitleStyle,
    required this.infoStyle,
  });

  final FolderZoomLayoutMetrics metrics;
  final int? childIndex;
  final Object? section;

  /// 构建第一行标题组件（如纯文本、带均衡器图标或带排名序号）。
  final Widget Function(TextStyle style, double portraitExpandT) titleBuilder;
  final String gridSubtitleText;
  final String portraitSubtitleText;
  final String portraitInfoText;
  final String landscapeSubtitleText;
  final String? landscapeMiddleText;
  final Color? landscapeMiddleColor;
  final String? landscapeTrackText;
  final Color? landscapeTrackColor;
  final String? landscapeBadgeText;
  final String landscapeTrailingText;

  /// 横屏各附加列宽度。当 [landscapeTrackText] 为 null 且不预留音轨列时，
  /// 将 [landscapeTrackColWidth] 设为 `0.0` 即可省去该列空间。
  final double landscapeTrackColWidth;
  final double landscapeBadgeColWidth;
  final double landscapeTrailingColWidth;

  final TextStyle titleStyle;
  final TextStyle subtitleStyle;
  final TextStyle infoStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveMetrics =
        ZoomItemEffectiveMetrics.maybeOf(context) ?? metrics;
    final itemScope = (childIndex == null || section == null)
        ? ZoomableSliverItemScope.maybeOf(context)
        : null;
    final int? resolvedIndex = childIndex ?? itemScope?.index;
    final Object? resolvedSection = section ?? itemScope?.section;
    final listenable = ZoomTransitionScope.maybeListenableOf(context);
    final isPortrait = effectiveMetrics.isPortrait;

    final effTitleFontSize = effectiveMetrics.renderTitleFontSize;
    final effSubFontSize = effectiveMetrics.renderSubtitleFontSize;
    final effInfoFontSize = effectiveMetrics.renderInfoFontSize;

    final effTitleStyle = identical(effectiveMetrics, metrics)
        ? titleStyle
        : titleStyle.copyWith(fontSize: effTitleFontSize);
    final effSubtitleStyle = identical(effectiveMetrics, metrics)
        ? subtitleStyle
        : subtitleStyle.copyWith(fontSize: effSubFontSize);
    final effInfoStyle = identical(effectiveMetrics, metrics)
        ? infoStyle
        : infoStyle.copyWith(fontSize: effInfoFontSize);

    final textScaler = MediaQuery.textScalerOf(context);
    final titleLineHeight = textScaler.scale(effTitleFontSize) * 1.25;
    final subLineHeight = textScaler.scale(effSubFontSize) * 1.2;
    final infoLineHeight = textScaler.scale(effInfoFontSize) * 1.2;
    const titleSubGap = 2.0;
    final titleSubHeight = titleLineHeight + titleSubGap + subLineHeight;

    if (effectiveMetrics.renderAsGrid) {
      return _buildGridCaption(
        effectiveMetrics: effectiveMetrics,
        titleLineHeight: titleLineHeight,
        subLineHeight: subLineHeight,
        effTitleStyle: effTitleStyle,
        effSubtitleStyle: effSubtitleStyle,
        listenable: listenable,
        resolvedIndex: resolvedIndex,
        resolvedSection: resolvedSection,
      );
    }
    if (isPortrait) {
      return _buildPortraitList(
        context: context,
        effectiveMetrics: effectiveMetrics,
        titleLineHeight: titleLineHeight,
        subLineHeight: subLineHeight,
        infoLineHeight: infoLineHeight,
        effTitleStyle: effTitleStyle,
        effSubtitleStyle: effSubtitleStyle,
        effInfoStyle: effInfoStyle,
        listenable: listenable,
        resolvedIndex: resolvedIndex,
        resolvedSection: resolvedSection,
      );
    }
    return _buildLandscapeTable(
      theme: theme,
      effectiveMetrics: effectiveMetrics,
      titleSubHeight: titleSubHeight,
      titleLineHeight: titleLineHeight,
      subLineHeight: subLineHeight,
      effTitleStyle: effTitleStyle,
      effSubtitleStyle: effSubtitleStyle,
      effInfoStyle: effInfoStyle,
      effInfoSize: effInfoFontSize,
      listenable: listenable,
      resolvedIndex: resolvedIndex,
      resolvedSection: resolvedSection,
    );
  }

  Widget _buildGridCaption({
    required FolderZoomLayoutMetrics effectiveMetrics,
    required double titleLineHeight,
    required double subLineHeight,
    required TextStyle effTitleStyle,
    required TextStyle effSubtitleStyle,
    required ZoomTransitionListenable? listenable,
    required int? resolvedIndex,
    required Object? resolvedSection,
  }) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: titleLineHeight,
          child: titleBuilder(effTitleStyle, 1.0),
        ),
        const SizedBox(height: 2.0),
        SizedBox(
          height: subLineHeight,
          child: Text(
            gridSubtitleText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: effSubtitleStyle,
          ),
        ),
      ],
    );

    return CustomSingleChildLayout(
      delegate: _MediaGridAlignLayoutDelegate(
        metrics: effectiveMetrics,
        listenable: listenable,
        childIndex: resolvedIndex,
        section: resolvedSection,
      ),
      child: column,
    );
  }

  Widget _buildPortraitList({
    required BuildContext context,
    required FolderZoomLayoutMetrics effectiveMetrics,
    required double titleLineHeight,
    required double subLineHeight,
    required double infoLineHeight,
    required TextStyle effTitleStyle,
    required TextStyle effSubtitleStyle,
    required TextStyle effInfoStyle,
    required ZoomTransitionListenable? listenable,
    required int? resolvedIndex,
    required Object? resolvedSection,
  }) {
    final t = (1.0 - effectiveMetrics.compactMorph).clamp(0.0, 1.0);
    final bool needsCompactMeasure = t < 1.0 ||
        (effectiveMetrics.startEndpointMetrics?.compactMorph ?? 0.0) > 0.0 ||
        (effectiveMetrics.targetEndpointMetrics?.compactMorph ?? 0.0) > 0.0;

    final double measuredInfoWidth = !needsCompactMeasure
        ? 0.0
        : _measureMediaInfoWidth(
            portraitInfoText,
            effInfoStyle,
            Directionality.of(context),
          );

    final titleChild = titleBuilder(effTitleStyle, t);

    final subtitleChild = Text(
      portraitSubtitleText,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: effSubtitleStyle,
    );

    final rawInfoChild = Align(
      alignment: Alignment.centerLeft,
      child: Text(
        portraitInfoText,
        style: effInfoStyle.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );

    final Widget infoChild;
    if (listenable != null) {
      infoChild = AnimatedBuilder(
        animation: listenable,
        child: rawInfoChild,
        builder: (context, cachedChild) {
          final active = resolveLiveMediaMetrics(
            fallback: effectiveMetrics,
            listenable: listenable,
            childIndex: resolvedIndex,
            section: resolvedSection,
          );
          final double opacity = _mediaPortraitInfoFade(active.gridMorph);
          return Opacity(opacity: opacity, child: cachedChild);
        },
      );
    } else {
      final double opacity =
          _mediaPortraitInfoFade(effectiveMetrics.gridMorph);
      infoChild = opacity >= 0.999
          ? rawInfoChild
          : Opacity(opacity: opacity, child: rawInfoChild);
    }

    return CustomMultiChildLayout(
      delegate: _PortraitMediaListLayoutDelegate(
        metrics: effectiveMetrics,
        titleLineHeight: titleLineHeight,
        subLineHeight: subLineHeight,
        infoLineHeight: infoLineHeight,
        measuredInfoWidth: measuredInfoWidth,
        hasInfo: portraitInfoText.isNotEmpty,
        listenable: listenable,
        childIndex: resolvedIndex,
        section: resolvedSection,
      ),
      children: [
        LayoutId(id: _PortraitMediaSlot.title, child: titleChild),
        LayoutId(id: _PortraitMediaSlot.subtitle, child: subtitleChild),
        LayoutId(id: _PortraitMediaSlot.info, child: infoChild),
      ],
    );
  }

  Widget _buildLandscapeTable({
    required ThemeData theme,
    required FolderZoomLayoutMetrics effectiveMetrics,
    required double titleSubHeight,
    required double titleLineHeight,
    required double subLineHeight,
    required TextStyle effTitleStyle,
    required TextStyle effSubtitleStyle,
    required TextStyle effInfoStyle,
    required double effInfoSize,
    required ZoomTransitionListenable? listenable,
    required int? resolvedIndex,
    required Object? resolvedSection,
  }) {
    final hasBadge =
        landscapeBadgeText != null && landscapeBadgeText!.isNotEmpty;
    final hasTrackCol = landscapeTrackColWidth > 0.0;
    final hasTrailingCol =
        landscapeTrailingColWidth > 0.0 && landscapeTrailingText.isNotEmpty;

    final titleChild = titleBuilder(effTitleStyle, 1.0);
    final subtitleChild = Text(
      landscapeSubtitleText,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: effSubtitleStyle,
    );

    final rawExtraColumns = CustomMultiChildLayout(
      delegate: _LandscapeMediaExtraColumnsDelegate(
        hasTrack: hasTrackCol,
        hasBadge: hasBadge,
        hasTrailing: hasTrailingCol,
        trackColWidth: landscapeTrackColWidth,
        badgeColWidth: landscapeBadgeColWidth,
        trailingColWidth: landscapeTrailingColWidth,
        subLineHeight: subLineHeight,
      ),
      children: [
        LayoutId(
          id: _LandscapeExtraSlot.middle,
          child: Text(
            landscapeMiddleText ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: effSubtitleStyle.copyWith(
              color: landscapeMiddleColor ?? theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (hasTrackCol)
          LayoutId(
            id: _LandscapeExtraSlot.track,
            child: Center(
              child: landscapeTrackText != null
                  ? Text(
                      landscapeTrackText!,
                      style: effInfoStyle.copyWith(
                        color: landscapeTrackColor ??
                            theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.7),
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        if (hasBadge)
          LayoutId(
            id: _LandscapeExtraSlot.badge,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  landscapeBadgeText!,
                  style: effInfoStyle.copyWith(
                    fontSize: (effInfoSize - 1.0).clamp(10.0, 12.0),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.85),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        if (hasTrailingCol)
          LayoutId(
            id: _LandscapeExtraSlot.trailing,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                landscapeTrailingText,
                maxLines: 1,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: effInfoStyle.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
      ],
    );

    final Widget extraColumnsChild;
    if (listenable != null) {
      extraColumnsChild = AnimatedBuilder(
        animation: listenable,
        child: rawExtraColumns,
        builder: (context, cachedChild) {
          final active = resolveLiveMediaMetrics(
            fallback: effectiveMetrics,
            listenable: listenable,
            childIndex: resolvedIndex,
            section: resolvedSection,
          );
          final double opacity = _mediaLandscapeExtraFade(active.gridMorph);
          return Opacity(opacity: opacity, child: cachedChild);
        },
      );
    } else {
      final double opacity =
          _mediaLandscapeExtraFade(effectiveMetrics.gridMorph);
      extraColumnsChild = opacity >= 0.999
          ? rawExtraColumns
          : Opacity(opacity: opacity, child: rawExtraColumns);
    }

    return CustomMultiChildLayout(
      delegate: _LandscapeMediaTableLayoutDelegate(
        metrics: effectiveMetrics,
        hasTrack: hasTrackCol,
        hasBadge: hasBadge,
        hasTrailing: hasTrailingCol,
        trackColWidth: landscapeTrackColWidth,
        badgeColWidth: landscapeBadgeColWidth,
        trailingColWidth: landscapeTrailingColWidth,
        titleSubHeight: titleSubHeight,
        titleLineHeight: titleLineHeight,
        subLineHeight: subLineHeight,
        listenable: listenable,
        childIndex: resolvedIndex,
        section: resolvedSection,
      ),
      children: [
        LayoutId(id: _LandscapeMediaSlot.title, child: titleChild),
        LayoutId(id: _LandscapeMediaSlot.subtitle, child: subtitleChild),
        LayoutId(
          id: _LandscapeMediaSlot.extraColumns,
          child: extraColumnsChild,
        ),
      ],
    );
  }
}

/// 解析条目在过渡期间的实时度量。
FolderZoomLayoutMetrics resolveLiveMediaMetrics({
  required FolderZoomLayoutMetrics fallback,
  required ZoomTransitionListenable? listenable,
  required int? childIndex,
  required Object? section,
}) {
  final live = listenable?.metrics;
  if (live == null) return fallback;
  if (childIndex != null) {
    return live
        .resolveItemTransition(childIndex, section: section)
        .effectiveMetrics;
  }
  if (!fallback.isTransitioning && live.isTransitioning) {
    return fallback;
  }
  return live;
}

double _mediaPortraitInfoFade(double gridMorph) {
  if (gridMorph <= 0.001) return 1.0;
  return (1.0 - gridMorph / kFolderZoomContentHandoffLower).clamp(0.0, 1.0);
}

const double _kLandscapeExtraFadeEnd = 0.35;

double _mediaLandscapeExtraFade(double gridMorph) {
  if (gridMorph <= 0.001) return 1.0;
  return (1.0 - gridMorph / _kLandscapeExtraFadeEnd).clamp(0.0, 1.0);
}

double _mediaLandscapeTitleExpand(double gridMorph) {
  if (gridMorph <= _kLandscapeExtraFadeEnd) return 0.0;
  final span = kFolderZoomContentHandoffLower - _kLandscapeExtraFadeEnd;
  if (span <= 0.0) return 1.0;
  return ((gridMorph - _kLandscapeExtraFadeEnd) / span).clamp(0.0, 1.0);
}

class _MediaGridAlignLayoutDelegate extends SingleChildLayoutDelegate {
  _MediaGridAlignLayoutDelegate({
    required this.metrics,
    this.listenable,
    this.childIndex,
    this.section,
  }) : super(relayout: listenable);

  final FolderZoomLayoutMetrics metrics;
  final ZoomTransitionListenable? listenable;
  final int? childIndex;
  final Object? section;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints(
      minWidth: constraints.maxWidth,
      maxWidth: constraints.maxWidth,
      minHeight: 0.0,
      maxHeight: double.infinity,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final active = resolveLiveMediaMetrics(
      fallback: metrics,
      listenable: listenable,
      childIndex: childIndex,
      section: section,
    );
    final double g = active.gridMorph.clamp(0.0, 1.0);
    final double vAlign = lerpDouble(0.5, 0.0, g)!;
    final double top =
        ((size.height - childSize.height) * vAlign).clamp(0.0, size.height);
    return Offset(0.0, top);
  }

  @override
  bool shouldRelayout(_MediaGridAlignLayoutDelegate oldDelegate) {
    return !identical(oldDelegate.metrics, metrics) ||
        oldDelegate.childIndex != childIndex ||
        oldDelegate.section != section ||
        !identical(oldDelegate.listenable, listenable);
  }
}

enum _PortraitMediaSlot { title, subtitle, info }

class _PortraitMediaListLayoutDelegate extends MultiChildLayoutDelegate {
  _PortraitMediaListLayoutDelegate({
    required this.metrics,
    required this.titleLineHeight,
    required this.subLineHeight,
    required this.infoLineHeight,
    required this.measuredInfoWidth,
    required this.hasInfo,
    this.listenable,
    this.childIndex,
    this.section,
  }) : super(relayout: listenable);

  final FolderZoomLayoutMetrics metrics;
  final double titleLineHeight;
  final double subLineHeight;
  final double infoLineHeight;
  final double measuredInfoWidth;
  final bool hasInfo;
  final ZoomTransitionListenable? listenable;
  final int? childIndex;
  final Object? section;

  @override
  void performLayout(Size size) {
    final active = resolveLiveMediaMetrics(
      fallback: metrics,
      listenable: listenable,
      childIndex: childIndex,
      section: section,
    );
    final double g = active.gridMorph.clamp(0.0, 1.0);
    final double t = (1.0 - active.compactMorph).clamp(0.0, 1.0);
    final double vAlign = lerpDouble(0.5, 0.0, g)!;

    final double infoFade = hasInfo ? _mediaPortraitInfoFade(g) : 0.0;
    final double infoWeight = infoFade * infoFade;

    final double W = size.width;
    final double H = size.height;

    final double compactInfoWidth = (!hasInfo || t >= 1.0)
        ? 0.0
        : math.min(measuredInfoWidth, math.max(0.0, W * 0.45));
    final double compactTitleWidth = compactInfoWidth > 0.0
        ? math.max(0.0, W - compactInfoWidth - 12.0)
        : W;

    const double compactSubGap = 3.0;
    final double compactBlockHeight =
        titleLineHeight + compactSubGap + subLineHeight;
    final double compactTitleTop =
        ((H - compactBlockHeight) * vAlign).clamp(0.0, H);
    final double compactInfoTop = ((H - infoLineHeight) * vAlign).clamp(0.0, H);
    final double compactInfoLeft = math.max(0.0, W - compactInfoWidth);

    const double standardGap = 2.0;
    final double twoLineBlockHeight =
        titleLineHeight + standardGap + subLineHeight;
    final double standardBlockHeight =
        twoLineBlockHeight + (standardGap + infoLineHeight) * infoWeight;
    final double standardTitleTop =
        ((H - standardBlockHeight) * vAlign).clamp(0.0, H);
    final double standardSubTop =
        standardTitleTop + titleLineHeight + standardGap;
    final double standardInfoTop = standardSubTop + subLineHeight + standardGap;

    final double yt = math.pow(t, 0.5).toDouble();
    final double xt = math.pow(t, 1.8).toDouble();

    final double titleTop = lerpDouble(compactTitleTop, standardTitleTop, t)!;
    final double titleWidth = lerpDouble(compactTitleWidth, W, yt)!;
    final double subGap = lerpDouble(compactSubGap, standardGap, t)!;
    final double subTop = titleTop + titleLineHeight + subGap;
    final double subWidth = titleWidth;

    final double infoTop = lerpDouble(compactInfoTop, standardInfoTop, yt)!;
    final double infoLeft = lerpDouble(compactInfoLeft, 0.0, xt)!;
    final double infoWidth = math.max(compactInfoWidth, W - infoLeft);

    if (hasChild(_PortraitMediaSlot.title)) {
      layoutChild(
        _PortraitMediaSlot.title,
        BoxConstraints.tightFor(width: titleWidth, height: titleLineHeight),
      );
      positionChild(_PortraitMediaSlot.title, Offset(0.0, titleTop));
    }
    if (hasChild(_PortraitMediaSlot.subtitle)) {
      layoutChild(
        _PortraitMediaSlot.subtitle,
        BoxConstraints.tightFor(width: subWidth, height: subLineHeight),
      );
      positionChild(_PortraitMediaSlot.subtitle, Offset(0.0, subTop));
    }
    if (hasChild(_PortraitMediaSlot.info)) {
      layoutChild(
        _PortraitMediaSlot.info,
        BoxConstraints.tightFor(
          width: hasInfo ? infoWidth : 0.0,
          height: hasInfo ? infoLineHeight : 0.0,
        ),
      );
      positionChild(_PortraitMediaSlot.info, Offset(infoLeft, infoTop));
    }
  }

  @override
  bool shouldRelayout(_PortraitMediaListLayoutDelegate oldDelegate) {
    return !identical(oldDelegate.metrics, metrics) ||
        oldDelegate.titleLineHeight != titleLineHeight ||
        oldDelegate.subLineHeight != subLineHeight ||
        oldDelegate.infoLineHeight != infoLineHeight ||
        oldDelegate.measuredInfoWidth != measuredInfoWidth ||
        oldDelegate.hasInfo != hasInfo ||
        oldDelegate.childIndex != childIndex ||
        oldDelegate.section != section ||
        !identical(oldDelegate.listenable, listenable);
  }
}

enum _LandscapeMediaSlot { title, subtitle, extraColumns }

enum _LandscapeExtraSlot { middle, track, badge, trailing }

({
  double titleArtistWidth,
  double middleLeft,
  double middleWidth,
  double trackLeft,
  double badgeLeft,
  double trailingLeft,
}) _computeLandscapeColumns(
  double W, {
  required bool hasTrack,
  required bool hasBadge,
  required bool hasTrailing,
  required double trackColWidth,
  required double badgeColWidth,
  required double trailingColWidth,
}) {
  const colGap = 16.0;
  final effectiveTrailingWidth = hasTrailing ? trailingColWidth : 0.0;
  final effectiveBadgeWidth = hasBadge ? badgeColWidth : 0.0;
  final effectiveTrackWidth = hasTrack ? trackColWidth : 0.0;

  double cursor = W;
  final trailingLeft = cursor - effectiveTrailingWidth;
  if (hasTrailing) {
    cursor = trailingLeft - colGap;
  }

  final badgeLeft = cursor - effectiveBadgeWidth;
  if (hasBadge) {
    cursor = badgeLeft - colGap;
  }

  final trackLeft = cursor - effectiveTrackWidth;
  if (hasTrack) {
    cursor = trackLeft - colGap;
  }

  final middleAvailable = math.max(0.0, cursor);
  final double middleWidth;
  final double titleArtistWidth;

  if (middleAvailable > 320.0) {
    middleWidth = (middleAvailable * 0.35).clamp(120.0, 320.0);
    titleArtistWidth = math.max(0.0, middleAvailable - middleWidth - colGap);
  } else if (middleAvailable > 180.0) {
    middleWidth = (middleAvailable * 0.30).clamp(60.0, 120.0);
    titleArtistWidth = math.max(0.0, middleAvailable - middleWidth - 8.0);
  } else {
    middleWidth = 0.0;
    titleArtistWidth = middleAvailable;
  }

  final middleLeft = titleArtistWidth + colGap;
  return (
    titleArtistWidth: titleArtistWidth,
    middleLeft: middleLeft,
    middleWidth: middleWidth,
    trackLeft: trackLeft,
    badgeLeft: badgeLeft,
    trailingLeft: trailingLeft,
  );
}

class _LandscapeMediaTableLayoutDelegate extends MultiChildLayoutDelegate {
  _LandscapeMediaTableLayoutDelegate({
    required this.metrics,
    required this.hasTrack,
    required this.hasBadge,
    required this.hasTrailing,
    required this.trackColWidth,
    required this.badgeColWidth,
    required this.trailingColWidth,
    required this.titleSubHeight,
    required this.titleLineHeight,
    required this.subLineHeight,
    this.listenable,
    this.childIndex,
    this.section,
  }) : super(relayout: listenable);

  final FolderZoomLayoutMetrics metrics;
  final bool hasTrack;
  final bool hasBadge;
  final bool hasTrailing;
  final double trackColWidth;
  final double badgeColWidth;
  final double trailingColWidth;
  final double titleSubHeight;
  final double titleLineHeight;
  final double subLineHeight;
  final ZoomTransitionListenable? listenable;
  final int? childIndex;
  final Object? section;

  @override
  void performLayout(Size size) {
    final active = resolveLiveMediaMetrics(
      fallback: metrics,
      listenable: listenable,
      childIndex: childIndex,
      section: section,
    );
    final double g = active.gridMorph.clamp(0.0, 1.0);
    final double vAlign = lerpDouble(0.5, 0.0, g)!;
    final double expandT = _mediaLandscapeTitleExpand(g);

    final double W = size.width;
    final double H = size.height;
    final cols = _computeLandscapeColumns(
      W,
      hasTrack: hasTrack,
      hasBadge: hasBadge,
      hasTrailing: hasTrailing,
      trackColWidth: trackColWidth,
      badgeColWidth: badgeColWidth,
      trailingColWidth: trailingColWidth,
    );
    final double titleArtistWidth =
        lerpDouble(cols.titleArtistWidth, W, expandT)!.clamp(0.0, W);

    final double topBaseline = ((H - titleSubHeight) * vAlign).clamp(0.0, H);
    final double secondLineTop = topBaseline + titleLineHeight + 2.0;

    if (hasChild(_LandscapeMediaSlot.title)) {
      layoutChild(
        _LandscapeMediaSlot.title,
        BoxConstraints.tightFor(
          width: titleArtistWidth,
          height: titleLineHeight,
        ),
      );
      positionChild(_LandscapeMediaSlot.title, Offset(0.0, topBaseline));
    }
    if (hasChild(_LandscapeMediaSlot.subtitle)) {
      layoutChild(
        _LandscapeMediaSlot.subtitle,
        BoxConstraints.tightFor(
          width: titleArtistWidth,
          height: subLineHeight,
        ),
      );
      positionChild(_LandscapeMediaSlot.subtitle, Offset(0.0, secondLineTop));
    }
    if (hasChild(_LandscapeMediaSlot.extraColumns)) {
      layoutChild(
        _LandscapeMediaSlot.extraColumns,
        BoxConstraints.tightFor(width: W, height: H),
      );
      positionChild(_LandscapeMediaSlot.extraColumns, Offset.zero);
    }
  }

  @override
  bool shouldRelayout(_LandscapeMediaTableLayoutDelegate oldDelegate) {
    return !identical(oldDelegate.metrics, metrics) ||
        oldDelegate.hasTrack != hasTrack ||
        oldDelegate.hasBadge != hasBadge ||
        oldDelegate.hasTrailing != hasTrailing ||
        oldDelegate.trackColWidth != trackColWidth ||
        oldDelegate.badgeColWidth != badgeColWidth ||
        oldDelegate.trailingColWidth != trailingColWidth ||
        oldDelegate.titleSubHeight != titleSubHeight ||
        oldDelegate.titleLineHeight != titleLineHeight ||
        oldDelegate.subLineHeight != subLineHeight ||
        oldDelegate.childIndex != childIndex ||
        oldDelegate.section != section ||
        !identical(oldDelegate.listenable, listenable);
  }
}

class _LandscapeMediaExtraColumnsDelegate extends MultiChildLayoutDelegate {
  _LandscapeMediaExtraColumnsDelegate({
    required this.hasTrack,
    required this.hasBadge,
    required this.hasTrailing,
    required this.trackColWidth,
    required this.badgeColWidth,
    required this.trailingColWidth,
    required this.subLineHeight,
  });

  final bool hasTrack;
  final bool hasBadge;
  final bool hasTrailing;
  final double trackColWidth;
  final double badgeColWidth;
  final double trailingColWidth;
  final double subLineHeight;

  @override
  void performLayout(Size size) {
    final double W = size.width;
    final double H = size.height;
    final cols = _computeLandscapeColumns(
      W,
      hasTrack: hasTrack,
      hasBadge: hasBadge,
      hasTrailing: hasTrailing,
      trackColWidth: trackColWidth,
      badgeColWidth: badgeColWidth,
      trailingColWidth: trailingColWidth,
    );

    if (hasChild(_LandscapeExtraSlot.middle)) {
      if (cols.middleWidth > 20.0) {
        layoutChild(
          _LandscapeExtraSlot.middle,
          BoxConstraints.tightFor(
            width: cols.middleWidth,
            height: subLineHeight,
          ),
        );
        positionChild(
          _LandscapeExtraSlot.middle,
          Offset(cols.middleLeft, ((H - subLineHeight) / 2.0).clamp(0.0, H)),
        );
      } else {
        layoutChild(
          _LandscapeExtraSlot.middle,
          const BoxConstraints.tightFor(width: 0.0, height: 0.0),
        );
        positionChild(_LandscapeExtraSlot.middle, Offset.zero);
      }
    }

    if (hasChild(_LandscapeExtraSlot.track)) {
      layoutChild(
        _LandscapeExtraSlot.track,
        BoxConstraints.tightFor(width: trackColWidth, height: H),
      );
      positionChild(_LandscapeExtraSlot.track, Offset(cols.trackLeft, 0.0));
    }

    if (hasChild(_LandscapeExtraSlot.badge)) {
      layoutChild(
        _LandscapeExtraSlot.badge,
        BoxConstraints.tightFor(width: badgeColWidth, height: H),
      );
      positionChild(_LandscapeExtraSlot.badge, Offset(cols.badgeLeft, 0.0));
    }

    if (hasChild(_LandscapeExtraSlot.trailing)) {
      layoutChild(
        _LandscapeExtraSlot.trailing,
        BoxConstraints.tightFor(width: trailingColWidth, height: H),
      );
      positionChild(
        _LandscapeExtraSlot.trailing,
        Offset(cols.trailingLeft, 0.0),
      );
    }
  }

  @override
  bool shouldRelayout(_LandscapeMediaExtraColumnsDelegate oldDelegate) {
    return oldDelegate.hasTrack != hasTrack ||
        oldDelegate.hasBadge != hasBadge ||
        oldDelegate.hasTrailing != hasTrailing ||
        oldDelegate.trackColWidth != trackColWidth ||
        oldDelegate.badgeColWidth != badgeColWidth ||
        oldDelegate.trailingColWidth != trailingColWidth ||
        oldDelegate.subLineHeight != subLineHeight;
  }
}

class _InfoWidthCacheKey {
  const _InfoWidthCacheKey({
    required this.text,
    required this.fontSize,
    required this.fontWeight,
    required this.textDirection,
  });

  final String text;
  final double fontSize;
  final FontWeight? fontWeight;
  final TextDirection textDirection;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _InfoWidthCacheKey &&
          other.text == text &&
          other.fontSize == fontSize &&
          other.fontWeight == fontWeight &&
          other.textDirection == textDirection;

  @override
  int get hashCode => Object.hash(text, fontSize, fontWeight, textDirection);
}

final _infoWidthCache = <_InfoWidthCacheKey, double>{};
const int _kMaxInfoWidthCacheSize = 1000;

double _measureMediaInfoWidth(
  String text,
  TextStyle style,
  TextDirection textDirection,
) {
  if (text.isEmpty) return 0.0;
  final key = _InfoWidthCacheKey(
    text: text,
    fontSize: style.fontSize ?? 12.0,
    fontWeight: style.fontWeight,
    textDirection: textDirection,
  );
  final cached = _infoWidthCache[key];
  if (cached != null) return cached;

  final textPainter = TextPainter(
    text: TextSpan(
      text: text,
      style: style.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
    textDirection: textDirection,
    maxLines: 1,
  )..layout();
  final measuredWidth = (textPainter.width + 2.0).ceilToDouble();
  textPainter.dispose();

  if (_infoWidthCache.length >= _kMaxInfoWidthCacheSize) {
    _infoWidthCache.clear();
  }
  _infoWidthCache[key] = measuredWidth;
  return measuredWidth;
}
