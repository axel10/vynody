import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/models/music_lyric.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import '../l10n/app_localizations.dart';
import 'lyrics_interlude_indicator.dart';
import 'playback_ui_tuning.dart';

import 'package:vynody/utils/app_icons.dart';
class LyricsPanelEmptyState extends StatelessWidget {
  const LyricsPanelEmptyState({
    super.key,
    required this.accentColor,
    required this.textColor,
    required this.isLoading,
    required this.isGenerating,
    required this.canGenerateLyrics,
    required this.onGeneratePressed,
    required this.generateButtonLabel,
    required this.onContextMenu,
    required this.bottomSpacerHeight,
    required this.bottomTabBarHeight,
  });

  final Color accentColor;
  final Color textColor;
  final bool isLoading;
  final bool isGenerating;
  final bool canGenerateLyrics;
  final Future<void> Function() onGeneratePressed;
  final String generateButtonLabel;
  final void Function(Offset globalPosition) onContextMenu;
  final double bottomSpacerHeight;
  final double bottomTabBarHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final buttonForegroundColor =
        ThemeData.estimateBrightnessForColor(accentColor) == Brightness.dark
        ? Colors.white
        : Colors.black;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onSecondaryTapDown: (details) => onContextMenu(details.globalPosition),
      onLongPressStart: (details) {
        onContextMenu(details.globalPosition);
      },
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading && !isGenerating) ...[
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                isLoading ? l10n.searchingLyrics : l10n.noLyrics,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: textColor.withValues(alpha: 0.7),
                  fontSize: 16,
                ),
              ),
              if (canGenerateLyrics) ...[
                const SizedBox(height: 14),
                SizedBox(
                  height: 42,
                  child: FilledButton.icon(
                    onPressed: isGenerating ? null : () => onGeneratePressed(),
                    style: FilledButton.styleFrom(
                      backgroundColor: accentColor.withValues(alpha: 0.95),
                      foregroundColor: buttonForegroundColor,
                      disabledBackgroundColor: accentColor.withValues(
                        alpha: 0.95,
                      ),
                      disabledForegroundColor: buttonForegroundColor,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    icon: isGenerating
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: buttonForegroundColor.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          )
                        : Icon(AppIcons.pick(AppIcons.sparkle, Icons.auto_awesome), size: 18),
                    label: Text(generateButtonLabel),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class LyricsPanelTimedLyricsView extends StatefulWidget {
  const LyricsPanelTimedLyricsView({
    super.key,
    required this.lyrics,
    required this.effectiveTranslationLanguage,
    required this.displayLines,
    this.displayEntries,
    this.timelineOffsetMs = 0,
    required this.lineHeights,
    required this.hasTimedLyrics,
    required this.activeIndex,
    required this.lyricsFontScale,
    required this.scrollController,
    required this.scrollBehavior,
    required this.textColor,
    required this.secondaryTextColor,
    required this.onContextMenu,
    required this.bottomSpacerHeight,
    this.bottomTabBarHeight = 0.0,
    this.bottomReserveBase,
    this.bottomReserveProgress,
    this.bottomReserveDelta = 0.0,
    required this.isFocusMode,
    this.onLineTapped,
    required this.scrollDelta,
    required this.scrollTriggerTime,
    required this.isEnteringFocusMode,
    required this.firstVisibleIndex,
    required this.isSmallWin,
    required this.maxWidth,
    required this.isGenerating,
    this.isTranslating = false,
    this.isTranslationAppearing = false,
    this.isTransitioning = false,
    this.isLowMidEnd = false,
    this.lyricsFontFamily = '',
    this.latinFontFamily = '',
    this.cjkFontFamily = '',
    this.showTranslation = true,
    this.showWordByWord = true,
    this.isBlurEnabled = true,
  });

  final bool isBlurEnabled;

  final MusicLyric? lyrics;

  /// 这一帧该画哪一种译文（语言码）。
  ///
  /// **必须由调用方用 `LyricsController.effectiveTranslationLanguageFor()` 算好再传**：
  /// 它是展示语言的唯一入口，行内文字与行高测量必须同源。视图自己从
  /// `state.lyricsTranslationLanguageCode`（全局默认目标语言）重新推导的话，
  /// 会忽略「这首歌选定的译文语言」，表现为「右键切了韩语、面板还是英语」。
  final String effectiveTranslationLanguage;

  final List<LyricLine> displayLines;
  final List<LyricsDisplayEntry>? displayEntries;
  final int timelineOffsetMs;
  final List<double> lineHeights;
  final bool hasTimedLyrics;
  final int activeIndex;
  final double lyricsFontScale;
  final ScrollController scrollController;
  final ScrollBehavior scrollBehavior;
  final Color textColor;
  final Color secondaryTextColor;
  final void Function(Offset globalPosition) onContextMenu;
  final double bottomSpacerHeight;
  final double bottomTabBarHeight;

  /// 底部淡出的基准留白（控制面板收起态）。为空时退回 [bottomSpacerHeight]。
  /// 布局用的 [bottomSpacerHeight] 只跟随终值，淡出则靠这两个参数跟着面板走。
  final double? bottomReserveBase;

  /// 竖屏歌词页「滚动展开控制面板」的进度（0 = 面板收起，1 = 完全展开）。
  final Animation<double>? bottomReserveProgress;

  /// 展开态相对收起态多出来的底部留白。
  final double bottomReserveDelta;
  final bool isFocusMode;
  final ValueChanged<int>? onLineTapped;
  final double scrollDelta;
  final int scrollTriggerTime;
  final bool isEnteringFocusMode;
  final int firstVisibleIndex;
  final bool isSmallWin;
  final double maxWidth;
  final bool isGenerating;
  final bool isTranslating;
  final bool isTranslationAppearing;
  final bool isTransitioning;
  final bool isLowMidEnd;
  final String lyricsFontFamily;
  final String latinFontFamily;
  final String cjkFontFamily;
  final bool showTranslation;
  final bool showWordByWord;

  @override
  State<LyricsPanelTimedLyricsView> createState() =>
      _LyricsPanelTimedLyricsViewState();
}

class _LyricsPanelTimedLyricsViewState
    extends State<LyricsPanelTimedLyricsView> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final effectiveLang = widget.effectiveTranslationLanguage;
    final isPortrait =
        (MediaQuery.orientationOf(context) == Orientation.portrait) ||
        widget.isSmallWin;
    const isLeftAligned = true;
    final isApplePortrait = isPortrait;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onSecondaryTapDown: (details) =>
          widget.onContextMenu(details.globalPosition),
      onLongPressStart: (details) {
        widget.onContextMenu(details.globalPosition);
      },
      child: Column(
        children: [
          Expanded(
            child: _LyricsFadeShaderMask(
              bottomReserveBase:
                  (widget.bottomReserveBase ?? widget.bottomSpacerHeight) +
                  widget.bottomTabBarHeight,
              bottomReserveProgress: widget.bottomReserveProgress,
              bottomReserveDelta: widget.bottomReserveDelta,
              isSmallWin: widget.isSmallWin,
              lyricsFontScale: widget.lyricsFontScale,
              child: ClipRect(
                clipper: const _VerticalOnlyClipper(),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final viewportHeight = constraints.maxHeight;
                    final double topPadding =
                        PlaybackPageUiTuning.appleLyricsTopPadding(
                          widget.lyricsFontScale,
                          isSmallWin: widget.isSmallWin,
                        );
                    final double extraBottomPadding;
                    if (widget.lineHeights.isNotEmpty) {
                      final offset =
                          PlaybackPageUiTuning.appleLyricsScrollOffset(
                            widget.lyricsFontScale,
                            isSmallWin: widget.isSmallWin,
                          );
                      final lastLineHeight = widget.lineHeights.last;
                      extraBottomPadding = math.max(
                        0.0,
                        viewportHeight -
                            topPadding -
                            offset -
                            lastLineHeight -
                            widget.bottomSpacerHeight -
                            widget.bottomTabBarHeight,
                      );
                    } else {
                      extraBottomPadding = math.max(
                        500.0,
                        viewportHeight - (isPortrait ? 25.0 : 100.0),
                      );
                    }

                    final List<LyricsDisplayEntry> effectiveEntries =
                        widget.displayEntries ??
                        List<LyricsDisplayEntry>.generate(
                          widget.displayLines.length,
                          (i) => LyricsDisplayEntry.lyric(
                            line: widget.displayLines[i],
                            originalIndex: i,
                          ),
                          growable: false,
                        );

                    // 预计算所有歌词行的 Y 轴位置，用于视口可见性判定，避免为屏幕外的行生成昂贵的离屏高斯模糊层
                    final int lineCount = effectiveEntries.length;
                    final List<double> lineHeights = widget.lineHeights;
                    final List<double> lineTops = List<double>.filled(
                      lineCount,
                      0.0,
                    );
                    double currentY = topPadding;
                    for (var i = 0; i < lineCount; i++) {
                      lineTops[i] = currentY;
                      currentY += (i < lineHeights.length)
                          ? lineHeights[i]
                          : 40.0;
                    }
                    final bool hasClients = widget.scrollController.hasClients;
                    final double scrollOffset = hasClients
                        ? widget.scrollController.offset
                        : 0.0;
                    final double viewTop = scrollOffset - 50.0;
                    final double viewBottom =
                        scrollOffset + viewportHeight + 50.0;
                    return ScrollConfiguration(
                      behavior: widget.scrollBehavior,
                      child: SingleChildScrollView(
                        controller: widget.scrollController,
                        clipBehavior: Clip.none,
                        physics: widget.hasTimedLyrics
                            ? const BouncingScrollPhysics()
                            : const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                        padding: EdgeInsets.only(
                          top: topPadding,
                          bottom:
                              widget.bottomSpacerHeight +
                              widget.bottomTabBarHeight +
                              extraBottomPadding,
                        ),
                        child: ExcludeSemantics(
                          child: Column(
                            children: List.generate(effectiveEntries.length, (
                              index,
                            ) {
                              final bool optimizeTransition =
                                  widget.isTransitioning && widget.isLowMidEnd;
                              final bool isFar =
                                  optimizeTransition &&
                                  (widget.hasTimedLyrics
                                      ? (index - widget.activeIndex).abs() > 8
                                      : index > 15);

                              if (isFar) {
                                double itemHeight = 40.0;
                                if (index < widget.lineHeights.length) {
                                  itemHeight = widget.lineHeights[index];
                                }
                                return SizedBox(
                                  key: ValueKey('lyric_placeholder_$index'),
                                  height: itemHeight,
                                );
                              }

                              final entry = effectiveEntries[index];
                              final isActive =
                                  widget.hasTimedLyrics &&
                                  index == widget.activeIndex;
                              final basePadding =
                                  PlaybackPageUiTuning.appleLyricsVerticalPadding;
                              final verticalItemPadding =
                                  basePadding * widget.lyricsFontScale;
                              final double effectiveLeftPadding =
                                  isApplePortrait
                                  ? (widget.isSmallWin ? 16.0 : 0.0)
                                  : 24.0;
                              final double effectiveRightPadding = 24.0;

                              if (entry.isInterlude) {
                                final interludeContent = Padding(
                                  padding: EdgeInsets.only(
                                    top: verticalItemPadding,
                                    bottom: verticalItemPadding,
                                    left: effectiveLeftPadding,
                                    right: effectiveRightPadding,
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: LyricsInterludeDotsWidget(
                                      interlude: entry.interlude!,
                                      isActive: isActive,
                                      color: widget.textColor,
                                      fontScale: widget.lyricsFontScale,
                                      timelineOffsetMs: widget.timelineOffsetMs,
                                    ),
                                  ),
                                );

                                final bool isInStaggerRange =
                                    !widget.isGenerating &&
                                    widget.isFocusMode &&
                                    index >= widget.firstVisibleIndex - 10 &&
                                    index <= widget.firstVisibleIndex + 30;

                                return KeyedSubtree(
                                  key: ValueKey('lyric_active_$index'),
                                  child: StaggeredAppleLyricsScrollWrapper(
                                    index: index,
                                    activeIndex: widget.activeIndex,
                                    scrollDelta: widget.scrollDelta,
                                    scrollTriggerTime: widget.scrollTriggerTime,
                                    isEnteringFocusMode:
                                        widget.isEnteringFocusMode,
                                    firstVisibleIndex: widget.firstVisibleIndex,
                                    isTransitioning: widget.isTransitioning,
                                    enabled: isInStaggerRange,
                                    child: RepaintBoundary(
                                      child: interludeContent,
                                    ),
                                  ),
                                );
                              }

                              final line = entry.line!;
                              final originalIndex = entry.originalIndex!;
                              final translated =
                                  widget.lyrics
                                      ?.translatedLineAt(
                                        originalIndex,
                                        effectiveLang,
                                      )
                                      .trim() ??
                                  '';
                              final isHovered = _hoveredIndex == index;
                              final timedLyricFontSize =
                                  16 * widget.lyricsFontScale;
                              final plainLyricFontSize =
                                  18 * widget.lyricsFontScale;
                              final translationFontSize =
                                  (isPortrait
                                          ? PlaybackPageUiTuning
                                                .appleLyricsTranslationFontSizePortrait
                                          : PlaybackPageUiTuning
                                                .appleLyricsTranslationFontSizeLandscape) *
                                  widget.lyricsFontScale;
                              final translatedSpacing =
                                  3 * widget.lyricsFontScale;
                              final fontToUse = widget.lyricsFontFamily.trim();
                              final effectiveFontFamily =
                                  fontToUse.isNotEmpty ? fontToUse : null;
                              final defaultFallback = (!kIsWeb &&
                                       (defaultTargetPlatform ==
                                               TargetPlatform.macOS ||
                                           defaultTargetPlatform ==
                                               TargetPlatform.iOS))
                                   ? const [
                                       'PingFang SC',
                                       'PingFang TC',
                                       'Heiti SC',
                                       'sans-serif',
                                     ]
                                   : const [
                                       'Microsoft YaHei UI',
                                       'Microsoft YaHei',
                                       'PingFang SC',
                                       'Heiti SC',
                                       'Noto Sans CJK SC',
                                       'Noto Sans SC',
                                       'Source Han Sans SC',
                                       'sans-serif',
                                     ];
                              final effectiveFontFamilyFallback =
                                  effectiveFontFamily != null
                                      ? [
                                          ...defaultFallback.where(
                                            (f) => f != effectiveFontFamily,
                                          ),
                                        ]
                                      : null;

                              final lineStyle = widget.hasTimedLyrics
                                  ? Theme.of(
                                      context,
                                    ).textTheme.bodyLarge!.copyWith(
                                      fontFamily: effectiveFontFamily,
                                      fontFamilyFallback:
                                          effectiveFontFamilyFallback,
                                      color: isActive
                                          ? widget.textColor
                                          : (isHovered
                                                ? widget.textColor.withValues(
                                                    alpha: 1.0,
                                                  )
                                                : widget.textColor.withValues(
                                                    alpha: PlaybackPageUiTuning
                                                          .appleLyricsInactiveOpacity,
                                                  )),
                                      fontSize: timedLyricFontSize,
                                      fontWeight: FontWeight.w700,
                                      height: 1.4,
                                      leadingDistribution:
                                          TextLeadingDistribution.even,
                                    )
                                  : Theme.of(
                                      context,
                                    ).textTheme.bodyLarge!.copyWith(
                                      fontFamily: effectiveFontFamily,
                                      fontFamilyFallback:
                                          effectiveFontFamilyFallback,
                                      color: widget.textColor,
                                      fontSize: plainLyricFontSize,
                                      fontWeight: FontWeight.w700,
                                      height: 1.6,
                                      leadingDistribution:
                                          TextLeadingDistribution.even,
                                    );

                              // 面板宽度可能被压到 0（播放抽屉被挤压、转场中间态），
                              // 这里必须夹住，否则 SizedBox 会拿到负宽度触发
                              // 「BoxConstraints has a negative minimum width」。
                              final double layoutMaxWidth = math.max(
                                0.0,
                                widget.maxWidth -
                                    (effectiveLeftPadding +
                                        effectiveRightPadding),
                              );

                              final animatedScaleChild = SizedBox(
                                width: layoutMaxWidth,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: AnimatedDefaultTextStyle(
                                            duration: const Duration(
                                              milliseconds: 300,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            style: lineStyle,
                                            textAlign: TextAlign.left,
                                            child:
                                                (line.words != null &&
                                                    line.words!.isNotEmpty &&
                                                    widget.showWordByWord)
                                                ? WordWordLyricsWidget(
                                                    words: line.words!,
                                                    lineStyle: lineStyle,
                                                    activeColor:
                                                        widget.textColor,
                                                    inactiveColor: widget
                                                        .textColor
                                                        .withValues(
                                                          alpha: isHovered
                                                              ? 1.0
                                                              : PlaybackPageUiTuning
                                                                    .appleLyricsInactiveOpacity,
                                                        ),
                                                    isActive: isActive,
                                                    isLeftAligned:
                                                        isLeftAligned,
                                                    layoutMaxWidth:
                                                        layoutMaxWidth,
                                                  )
                                                : Text(line.text),
                                          ),
                                        ),
                                      ],
                                    ),
                                      if (widget.hasTimedLyrics &&
                                          translated.isNotEmpty &&
                                          widget.showTranslation) ...[
                                        AppleLyricTranslationFadeIn(
                                          key: ValueKey(
                                            'apple_trans_${originalIndex}_$effectiveLang',
                                          ),
                                          animate: widget.isTranslating ||
                                              widget.isTranslationAppearing,
                                          index: index,
                                          activeIndex: widget.activeIndex,
                                          isLeftAligned: isLeftAligned,
                                          child: Column(
                                            mainAxisSize:
                                                MainAxisSize.min,
                                            crossAxisAlignment:
                                                isLeftAligned
                                                ? CrossAxisAlignment.start
                                                : CrossAxisAlignment
                                                      .center,
                                            children: [
                                              SizedBox(
                                                height: translatedSpacing,
                                              ),
                                              Row(
                                                mainAxisAlignment:
                                                    isLeftAligned
                                                    ? MainAxisAlignment
                                                          .start
                                                    : MainAxisAlignment
                                                          .center,
                                                children: [
                                                  Expanded(
                                                    child: Padding(
                                                      padding:
                                                          isLeftAligned
                                                          ? const EdgeInsets.only(
                                                              right: 12,
                                                            )
                                                          : const EdgeInsets.symmetric(
                                                              horizontal:
                                                                  12,
                                                            ),
                                                      child: AnimatedDefaultTextStyle(
                                                        duration:
                                                            const Duration(
                                                              milliseconds:
                                                                  300,
                                                            ),
                                                        curve: Curves
                                                            .easeOutCubic,
                                                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                                          fontFamily:
                                                              effectiveFontFamily,
                                                          fontFamilyFallback:
                                                              effectiveFontFamilyFallback,
                                                          color: isHovered
                                                              ? widget
                                                                    .secondaryTextColor
                                                                    .withValues(
                                                                      alpha:
                                                                          1.0,
                                                                    )
                                                              : (isActive
                                                                    ? (line.words !=
                                                                              null &&
                                                                          line.words!.isNotEmpty &&
                                                                          widget.showWordByWord
                                                                          ? widget.secondaryTextColor.withValues(
                                                                              alpha: PlaybackPageUiTuning.appleLyricsActiveTranslationOpacity,
                                                                            )
                                                                          : widget.secondaryTextColor.withValues(
                                                                              alpha: 1.0,
                                                                            ))
                                                                    : widget
                                                                          .secondaryTextColor),
                                                          fontSize:
                                                              translationFontSize,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          height: 1.3,
                                                          leadingDistribution:
                                                              TextLeadingDistribution
                                                                  .even,
                                                        ),
                                                        textAlign:
                                                            isLeftAligned
                                                            ? TextAlign
                                                                  .left
                                                            : TextAlign
                                                                  .center,
                                                        child: Text(
                                                          translated,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );

                              final double lineTop = lineTops[index];
                              final double lineHeight =
                                  (index < lineHeights.length)
                                  ? lineHeights[index]
                                  : 40.0;
                              final double lineBottom = lineTop + lineHeight;
                              final bool isVisibleInViewport = hasClients
                                  ? (lineBottom >= viewTop &&
                                        lineTop <= viewBottom)
                                  : ((index - widget.activeIndex) >= -3 &&
                                        (index - widget.activeIndex) <= 7);

                              final bool shouldBlur =
                                  widget.isBlurEnabled &&
                                  widget.hasTimedLyrics &&
                                  widget.activeIndex >= 0 &&
                                  widget.isFocusMode &&
                                  !isActive &&
                                  !isHovered &&
                                  isVisibleInViewport &&
                                  !optimizeTransition;
                              final double targetBlur;
                              if (shouldBlur) {
                                final int diff = index - widget.activeIndex;
                                targetBlur =
                                    (PlaybackPageUiTuning
                                                .appleLyricsBaseBlurSigma +
                                            diff *
                                                PlaybackPageUiTuning
                                                    .appleLyricsBlurGradientFactor)
                                        .clamp(
                                          PlaybackPageUiTuning
                                              .appleLyricsMinBlurSigma,
                                          PlaybackPageUiTuning
                                              .appleLyricsMaxBlurSigma,
                                        );
                              } else {
                                targetBlur = 0.0;
                              }

                              final Widget blurredChild;
                              if (widget.isBlurEnabled &&
                                  widget.isFocusMode &&
                                  widget.hasTimedLyrics) {
                                blurredChild =
                                    TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    begin: targetBlur,
                                    end: targetBlur,
                                  ),
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, blurSigma, child) {
                                    // 结构必须恒定：即使 blurSigma 归零也保留
                                    // ImageFiltered 这一层。若在 0 时返回裸 child，
                                    // 跳行时本行 blur 从正数动画到 0（或 0 到正数）
                                    // 会跨越这一步 → 父级类型变化 → 整行子树重建
                                    // → 行内 AppleLyricTranslationFadeIn 丢 State，
                                    // 译文重播淡入（表现为「跳到下一行时译文又出现一次」）。
                                    return ImageFiltered(
                                      imageFilter: ui.ImageFilter.blur(
                                        sigmaX: blurSigma,
                                        sigmaY: blurSigma,
                                      ),
                                      child: child,
                                    );
                                  },
                                  child: animatedScaleChild,
                                );
                              } else {
                                blurredChild = animatedScaleChild;
                              }

                              final lineContent = Padding(
                                padding: EdgeInsets.only(
                                  top: verticalItemPadding,
                                  bottom: verticalItemPadding,
                                  left: effectiveLeftPadding,
                                  right: effectiveRightPadding,
                                ),
                                child: Align(
                                  alignment: isLeftAligned
                                      ? Alignment.centerLeft
                                      : Alignment.center,
                                  child: blurredChild,
                                ),
                              );

                              final Widget itemWidget;
                              if (widget.onLineTapped != null) {
                                itemWidget = RepaintBoundary(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => widget.onLineTapped!(index),
                                    child: lineContent,
                                  ),
                                );
                              } else {
                                itemWidget = RepaintBoundary(
                                  child: lineContent,
                                );
                              }

                              final wrappedItemWidget = MouseRegion(
                                hitTestBehavior: HitTestBehavior.opaque,
                                cursor: widget.hasTimedLyrics
                                    ? SystemMouseCursors.click
                                    : MouseCursor.defer,
                                onEnter: (_) {
                                  setState(() {
                                    _hoveredIndex = index;
                                  });
                                },
                                onExit: (_) {
                                  setState(() {
                                    if (_hoveredIndex == index) {
                                      _hoveredIndex = null;
                                    }
                                  });
                                },
                                child: itemWidget,
                              );

                              Widget contentWidget = wrappedItemWidget;
                              if (widget.isGenerating) {
                                contentWidget = AppleLyricLineFadeIn(
                                  index: index,
                                  animate: true,
                                  isStaggered: false,
                                  child: contentWidget,
                                );
                              }

                              // 错峰滑入只在「附近窗口」内生效，但这一层必须常驻：
                              // 窗口边界随 firstVisibleIndex 移动，若按条件增删包裹层，
                              // 进出窗口的行根类型会变 → 整行子树重建 → 行内
                              // AppleLyricTranslationFadeIn 丢 State、译文重播淡入。
                              final bool isInStaggerRange =
                                  !widget.isGenerating &&
                                  widget.isFocusMode &&
                                  index >= widget.firstVisibleIndex - 10 &&
                                  index <= widget.firstVisibleIndex + 30;

                              final Widget resultWidget =
                                  StaggeredAppleLyricsScrollWrapper(
                                    index: index,
                                    activeIndex: widget.activeIndex,
                                    scrollDelta: widget.scrollDelta,
                                    scrollTriggerTime: widget.scrollTriggerTime,
                                    isEnteringFocusMode:
                                        widget.isEnteringFocusMode,
                                    firstVisibleIndex: widget.firstVisibleIndex,
                                    isTransitioning: widget.isTransitioning,
                                    enabled: isInStaggerRange,
                                    child: contentWidget,
                                  );

                              return KeyedSubtree(
                                key: ValueKey('lyric_active_$index'),
                                child: resultWidget,
                              );
                            }),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalOnlyClipper extends CustomClipper<Rect> {
  const _VerticalOnlyClipper();

  @override
  Rect getClip(Size size) {
    const horizontalInset = 100000.0;
    return Rect.fromLTRB(
      -horizontalInset,
      0,
      size.width + horizontalInset,
      size.height,
    );
  }

  @override
  bool shouldReclip(covariant _VerticalOnlyClipper oldClipper) => false;
}

class _LyricsFadeShaderMask extends StatelessWidget {
  const _LyricsFadeShaderMask({
    required this.bottomReserveBase,
    this.bottomReserveProgress,
    this.bottomReserveDelta = 0.0,
    required this.isSmallWin,
    required this.lyricsFontScale,
    required this.child,
  });

  /// 底部淡出的基准留白（控制面板收起态）。
  final double bottomReserveBase;

  /// 控制面板展开进度；有值时底部淡出跟着面板一起上下移动，而不是一步到位。
  final Animation<double>? bottomReserveProgress;

  /// 展开态相对收起态多出来的留白，按 `base + delta * progress` 参与淡出。
  final double bottomReserveDelta;
  final bool isSmallWin;
  final double lyricsFontScale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Animation<double>? progress = bottomReserveProgress;

    Widget buildMask(double reserve) => ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => _buildFadeShader(bounds, context, reserve),
      // 歌词内容单独成层：淡出遮罩每帧变化时只重做一次合成，
      // 不必把整片歌词重新栅格化。
      child: RepaintBoundary(child: child),
    );

    final Widget maskContent;
    if (progress == null || bottomReserveDelta == 0.0) {
      maskContent = buildMask(bottomReserveBase);
    } else {
      maskContent = ListenableBuilder(
        listenable: progress,
        builder: (context, _) => buildMask(
          bottomReserveBase +
              bottomReserveDelta * progress.value.clamp(0.0, 1.0),
        ),
      );
    }

    return RepaintBoundary(
      child: ExcludeSemantics(child: maskContent),
    );
  }

  ui.Shader _buildFadeShader(
    Rect bounds,
    BuildContext context,
    double reserve,
  ) {
    final height = bounds.height > 0 ? bounds.height : 1.0;
    if (height <= 1.0) {
      return const LinearGradient(
        colors: [Colors.white, Colors.white],
      ).createShader(bounds);
    }

    final topFadeHeight =
        PlaybackPageUiTuning.appleLyricsTopFadeHeight(lyricsFontScale);
    final topFadeEnd = (topFadeHeight / height).clamp(0.0, 1.0);

    final isPortrait =
        (MediaQuery.orientationOf(context) == Orientation.portrait) ||
        isSmallWin;

    final double bottomFadeEndHeight;
    final double bottomFadeStartHeight;

    if (isPortrait) {
      final effectiveBottomReserve = math.max(20.0, reserve);
      bottomFadeEndHeight = effectiveBottomReserve;
      final fadeLength = PlaybackPageUiTuning.appleLyricsBottomFadeLength;
      bottomFadeStartHeight = effectiveBottomReserve + fadeLength;
    } else {
      bottomFadeEndHeight = 0.0;
      bottomFadeStartHeight = math.max(40.0, reserve + 40.0);
    }

    final bottomFadeStart =
        ((bounds.height - bottomFadeStartHeight) / bounds.height).clamp(
          0.0,
          1.0,
        );
    final bottomFadeEnd =
        ((bounds.height - bottomFadeEndHeight) / bounds.height).clamp(0.0, 1.0);

    final tEnd = topFadeEnd;
    final bStart = bottomFadeStart.clamp(tEnd, 1.0);
    final bEnd = bottomFadeEnd.clamp(bStart, 1.0);

    // Ensure stops are in increasing order
    final stops = [0.0, tEnd, bStart, bEnd, 1.0];

    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [
        Colors.transparent,
        Colors.white,
        Colors.white,
        Colors.transparent,
        Colors.transparent,
      ],
      stops: stops,
    ).createShader(bounds);
  }
}

@visibleForTesting
int computeStaggeredLyricsDelayMs({
  required int index,
  required int activeIndex,
  required double scrollDelta,
  required bool isEnteringFocusMode,
}) {
  if (isEnteringFocusMode) {
    // 点击/回到焦点模式时，由目标行及运动前方的行立刻同步带动滚动，
    // 仅让运动后方的行轻微错峰跟进，避免大距离滚动时与前方行挤压重叠。
    if (scrollDelta >= 0) {
      if (index <= activeIndex) return 0;
      return math.min(240, (index - activeIndex) * 15);
    } else {
      if (index >= activeIndex) return 0;
      return math.min(240, (activeIndex - index) * 15);
    }
  }
  if (index > activeIndex) {
    return math.min(300, (index - activeIndex) * 24);
  } else if (index < activeIndex) {
    return math.min(120, (activeIndex - index) * 12);
  } else {
    return 0;
  }
}

/// 苹果歌词面板在滚动 / 切行时给附近行做的「逐行错峰滑入」包装层。
///
/// 这一层**必须常驻**，不允许按条件增删：错峰窗口的边界跟着
/// `firstVisibleIndex` 走，若进出窗口时增删包裹层，行子树根类型变化 →
/// 整行 Element 重建 → 行内 `AppleLyricTranslationFadeIn` 丢 State、译文
/// 重播淡入（表现为「跳到下一行时译文又淡入一次」）。
/// 真正参不参与动画由 [enabled] 决定；未启用时不持有 AnimationController，
/// 只透传 child，避免上千行常驻 ticker。
class StaggeredAppleLyricsScrollWrapper extends StatefulWidget {
  final Widget child;
  final int index;
  final int activeIndex;
  final double scrollDelta;
  final int scrollTriggerTime;
  final bool isEnteringFocusMode;
  final int firstVisibleIndex;
  final bool isTransitioning;
  final bool enabled;

  const StaggeredAppleLyricsScrollWrapper({
    super.key,
    required this.child,
    required this.index,
    required this.activeIndex,
    required this.scrollDelta,
    required this.scrollTriggerTime,
    required this.isEnteringFocusMode,
    required this.firstVisibleIndex,
    required this.isTransitioning,
    this.enabled = true,
  });

  @override
  State<StaggeredAppleLyricsScrollWrapper> createState() =>
      _StaggeredAppleLyricsScrollWrapperState();
}

class _StaggeredAppleLyricsScrollWrapperState
    extends State<StaggeredAppleLyricsScrollWrapper>
    with TickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _animation;
  double _startOffset = 0.0;
  double _currentOffset = 0.0;
  Timer? _delayTimer;

  static const Duration _animationDuration = Duration(milliseconds: 550);

  void _ensureController() {
    if (_controller != null) return;
    final controller = AnimationController(
      vsync: this,
      duration: _animationDuration,
    );
    _controller = controller;
    _animation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutCubic,
    );
  }

  /// 退出错峰窗口（或转场）时彻底释放 ticker，只留下一个空 State。
  void _releaseController() {
    _delayTimer?.cancel();
    _delayTimer = null;
    _controller?.dispose();
    _controller = null;
    _animation = null;
    _currentOffset = 0.0;
    _startOffset = 0.0;
  }

  @override
  void initState() {
    super.initState();
    if (!widget.enabled) return;
    _ensureController();

    final double maxDelta = widget.isEnteringFocusMode ? 1500.0 : 800.0;
    final timePassed =
        DateTime.now().millisecondsSinceEpoch - widget.scrollTriggerTime;
    if (widget.scrollTriggerTime > 0 &&
        !widget.isTransitioning &&
        timePassed < 700 &&
        widget.scrollDelta.abs() <= maxDelta) {
      _startAnimation();
    }
  }

  @override
  void didUpdateWidget(StaggeredAppleLyricsScrollWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget.enabled) {
      _releaseController();
      return;
    }
    if (_controller == null) {
      // 刚刚进入错峰窗口：补建控制器；仅当滚动参数未过期且非转场时才播一次，
      // 避免重新进入焦点模式但尚未 jumpTo 的瞬间重播历史位移。
      _ensureController();
      final double maxDelta = widget.isEnteringFocusMode ? 1500.0 : 800.0;
      final timePassed =
          DateTime.now().millisecondsSinceEpoch - widget.scrollTriggerTime;
      if (widget.scrollTriggerTime > 0 &&
          !widget.isTransitioning &&
          timePassed < 700 &&
          widget.scrollDelta.abs() <= maxDelta) {
        _startAnimation();
      }
      return;
    }

    final double maxDelta = widget.isEnteringFocusMode ? 1500.0 : 800.0;
    if (widget.isTransitioning ||
        widget.scrollTriggerTime <= 0 ||
        widget.scrollDelta.abs() > maxDelta) {
      _delayTimer?.cancel();
      _controller!.stop();
      _currentOffset = 0.0;
      _startOffset = 0.0;
      return;
    }

    if (widget.scrollTriggerTime != oldWidget.scrollTriggerTime &&
        widget.scrollTriggerTime > 0) {
      _startAnimation();
    }
  }

  void _startAnimation() {
    final controller = _controller;
    if (controller == null) return;

    _delayTimer?.cancel();
    controller.stop();

    final double maxDelta = widget.isEnteringFocusMode ? 1500.0 : 800.0;
    if (widget.scrollDelta.abs() > maxDelta || widget.scrollTriggerTime <= 0) {
      _currentOffset = 0.0;
      _startOffset = 0.0;
      return;
    }

    final int delayMs = computeStaggeredLyricsDelayMs(
      index: widget.index,
      activeIndex: widget.activeIndex,
      scrollDelta: widget.scrollDelta,
      isEnteringFocusMode: widget.isEnteringFocusMode,
    );

    _startOffset = widget.scrollDelta + _currentOffset;

    if (delayMs == 0) {
      controller.forward(from: 0.0);
    } else {
      _delayTimer = Timer(Duration(milliseconds: delayMs), () {
        if (mounted) {
          _controller?.forward(from: 0.0);
        }
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 结构必须恒定：ExcludeSemantics > AnimatedBuilder > Transform > child。
    // 未启用时只是不产生位移，绝不删层 —— 少一层就会让 child 换父级而重建。
    final Animation<double> animation =
        _animation ?? const AlwaysStoppedAnimation<double>(0.0);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: animation,
        child: widget.child,
        builder: (context, child) {
          final controller = _controller;
          if (controller != null && !widget.isTransitioning) {
            if (controller.isAnimating) {
              _currentOffset = _startOffset * (1.0 - animation.value);
            } else if (_delayTimer?.isActive ?? false) {
              _currentOffset = _startOffset;
            } else {
              _currentOffset = 0.0;
            }
          } else {
            _currentOffset = 0.0;
          }

          return Transform.translate(
            offset: Offset(0.0, _currentOffset),
            child: child,
          );
        },
      ),
    );
  }
}

class WordWordLyricsWidget extends ConsumerStatefulWidget {
  const WordWordLyricsWidget({
    super.key,
    required this.words,
    required this.lineStyle,
    required this.activeColor,
    required this.inactiveColor,
    required this.isLeftAligned,
    this.isActive = true,
    this.layoutMaxWidth,
  });

  final List<LyricWord> words;
  final TextStyle lineStyle;
  final Color activeColor;
  final Color inactiveColor;
  final bool isLeftAligned;
  final bool isActive;
  final double? layoutMaxWidth;

  @override
  ConsumerState<WordWordLyricsWidget> createState() =>
      _WordWordLyricsWidgetState();
}

class _WordWordLyricsWidgetState extends ConsumerState<WordWordLyricsWidget>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;

  Duration _basePosition = Duration.zero;
  DateTime _baseWallClock = DateTime.now();
  Duration _pausedElapsed = Duration.zero;
  bool _isPlaying = false;
  bool _isBackgroundSuspended = false;
  bool _isInitialized = false;

  /// 最近一次播放速度。纠偏时需要按它换算「本该渲染到的位置」。
  double _speed = 1.0;

  /// 与 provider 的偏差，按 [_correctionWindowMs] 线性摊入。
  /// provider 是 250ms 一跳的阶梯值，直接对齐会整段回退，这里只平滑纠偏。
  Duration _correction = Duration.zero;
  DateTime _correctionAt = DateTime.now();
  static const int _correctionWindowMs = 240;

  /// 纠偏上限：超过就是真的 seek/跳转，直接硬对齐。
  static const int _maxSoftCorrectionMs = 900;

  /// 续接位置与 provider 的最大允许偏差（超过视为 seek / 重播）。
  static const int _resumeMaxGapMs = 400;

  /// 同一行内 State 被重建时（元素被替换）续接上一刻渲染到的位置，
  /// 否则新 State 会以 provider 阶梯值重新起算，肉眼就是「回跳半句」。
  static int? _resumeLineKeyMs;
  static int _resumePositionMs = 0;
  static DateTime _resumeAt = DateTime.fromMillisecondsSinceEpoch(0);

  int get _lineKeyMs => widget.words.isEmpty
      ? 0
      : widget.words.first.timestamp.inMilliseconds;

  Duration? _resumeSnapshot(DateTime now) {
    if (_resumeLineKeyMs != _lineKeyMs) return null;
    final age = now.difference(_resumeAt).inMilliseconds;
    if (age < 0 || age > 1200) return null;
    return Duration(milliseconds: _resumePositionMs + age);
  }

  void _rememberRendered(Duration position, DateTime now) {
    _resumeLineKeyMs = _lineKeyMs;
    _resumePositionMs = position.inMilliseconds;
    _resumeAt = now;
  }

  void _syncBaseline({Duration? seekPosition}) {
    final now = DateTime.now();
    final previousLocal = _isInitialized
        ? _calculateCurrentPosition(_speed)
        : null;
    final Duration target = seekPosition ?? ref.read(audioPositionProvider);

    // 取「续接值」或「当前渲染值」作为锚点，让误差只以纠偏的形式慢慢吃掉。
    var hard = true;
    var anchor = target;
    if (!_isInitialized) {
      final resume = _resumeSnapshot(now);
      // 只有「和当前 provider 相差不大」才认定是同一行内的重建续接；
      // 差值大说明是 seek / 重播，按新位置硬对齐。
      if (resume != null &&
          (resume - target).inMilliseconds.abs() <= _resumeMaxGapMs) {
        anchor = resume;
        hard = false;
      }
    } else if (_isPlaying && previousLocal != null) {
      final errorMs = (target - previousLocal).inMilliseconds;
      if (errorMs.abs() <= _maxSoftCorrectionMs) {
        anchor = previousLocal;
        hard = false;
      }
    }

    _basePosition = anchor;
    _baseWallClock = now;
    _pausedElapsed = Duration.zero;
    _correction = hard ? Duration.zero : target - anchor;
    _correctionAt = now;
    _isInitialized = true;
  }

  Duration _calculateCurrentPosition(double speed) {
    if (!_isInitialized) {
      return ref.read(audioPositionProvider);
    }
    final now = DateTime.now();
    final rawElapsed = _isPlaying
        ? _pausedElapsed + now.difference(_baseWallClock)
        : _pausedElapsed;
    final Duration base;
    if ((speed - 1.0).abs() > 0.001 && speed > 0) {
      final scaledElapsedMs =
          (rawElapsed.inMicroseconds * speed / 1000).round();
      base = _basePosition + Duration(milliseconds: scaledElapsedMs);
    } else {
      base = _basePosition + rawElapsed;
    }
    if (_correction.inMilliseconds == 0) return base;
    final elapsed = now.difference(_correctionAt).inMilliseconds;
    // t=0 时输出必须等于 anchor（接上刚才那一帧），
    // [_correctionWindowMs] 内把差值线性摊完，之后作为恒定偏移叠加，
    // 这样任何时刻都不会出现「一步退回」。
    if (elapsed >= _correctionWindowMs) {
      return base + _correction;
    }
    final progress = elapsed / _correctionWindowMs;
    return base +
        Duration(
          milliseconds: (_correction.inMilliseconds * progress).round(),
        );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker((_) {
      if (mounted && !_isBackgroundSuspended && _isPlaying && widget.isActive) {
        setState(() {});
      }
    });
  }

  void _updateTickerState() {
    if (!_isBackgroundSuspended && _isPlaying && widget.isActive) {
      if (!_ticker.isActive) {
        _ticker.start();
      }
    } else {
      if (_ticker.isActive) {
        _ticker.stop();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final isDesktop = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.macOS);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        (!isDesktop && state == AppLifecycleState.inactive)) {
      if (!_isBackgroundSuspended) {
        _isBackgroundSuspended = true;
        if (_ticker.isActive) {
          _ticker.stop();
        }
      }
    } else if (state == AppLifecycleState.resumed ||
        (isDesktop && state == AppLifecycleState.inactive)) {
      if (_isBackgroundSuspended) {
        _isBackgroundSuspended = false;
        _updateTickerState();
      }
    }
  }


  @override
  void didUpdateWidget(covariant WordWordLyricsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive) {
        _syncBaseline();
      } else {
        _isInitialized = false;
      }
      _updateTickerState();
    } else if (widget.isActive && oldWidget.words != widget.words) {
      _syncBaseline();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validWords = <LyricWord>[];
    for (int i = 0; i < widget.words.length; i++) {
      final w = widget.words[i];
      if (w.text.trim().isEmpty) continue;
      if (validWords.isEmpty) {
        validWords.add(w.copyWith(text: w.text.trimLeft()));
      } else if (w.text.startsWith(RegExp(r'^\s+'))) {
        final last = validWords.removeLast();
        final lastText = last.text.endsWith(' ') ? last.text : '${last.text} ';
        validWords.add(last.copyWith(text: lastText));
        validWords.add(w.copyWith(text: w.text.trimLeft()));
      } else {
        validWords.add(w);
      }
    }

    if (validWords.isEmpty) {
      return Text(
        widget.words.map((w) => w.text).join().trim(),
        style: widget.lineStyle,
        textAlign: widget.isLeftAligned ? TextAlign.left : TextAlign.center,
      );
    }

    final fullText = validWords.map((w) => w.text).join();

    final inactiveChild = Text(
      fullText,
      style: widget.lineStyle.copyWith(color: widget.inactiveColor),
      textAlign: widget.isLeftAligned ? TextAlign.left : TextAlign.center,
    );

    if (!widget.isActive) {
      return ExcludeSemantics(child: inactiveChild);
    }

    final isPlaying = ref.watch(audioIsPlayingProvider);
    final speed =
        ref.watch(audioSnapshotProvider.select((s) => s.playbackSpeed));

    // Listen to major position jump (e.g. user drag seek bar or skip)
    // without triggering rebuilds on normal 120ms kernel ticks:
    ref.listen<Duration>(audioPositionProvider, (previous, next) {
      if (!widget.isActive || !_isInitialized) return;
      final currentPos = _calculateCurrentPosition(speed);
      final jump = (next - currentPos).inMilliseconds.abs();
      if (jump > 300) {
        _syncBaseline(seekPosition: next);
        if (mounted) {
          setState(() {});
        }
      }
    });

    if (!_isInitialized) {
      _syncBaseline();
      _isPlaying = isPlaying;
      _updateTickerState();
    } else if (isPlaying != _isPlaying) {
      if (!isPlaying) {
        _pausedElapsed += DateTime.now().difference(_baseWallClock);
      } else {
        _baseWallClock = DateTime.now();
      }
      _isPlaying = isPlaying;
      _updateTickerState();
    }

    _speed = speed;
    final currentPosition = _calculateCurrentPosition(speed);

    final currentMusic = ref.watch(audioCurrentMusicProvider);
    final timelineOffsetMs =
        currentMusic?.lyrics?.timelineOffset.inMilliseconds ?? 0;
    final currentMs = currentPosition.inMilliseconds - timelineOffsetMs;

    // 记下这一刻渲染到的位置，供同一行的后继 State 续接。
    _rememberRendered(currentPosition, DateTime.now());

    final activeChild = Text(
      fullText,
      style: widget.lineStyle.copyWith(color: widget.activeColor),
      textAlign: widget.isLeftAligned ? TextAlign.left : TextAlign.center,
    );

    final maxWidth = widget.layoutMaxWidth ?? double.infinity;
    final textPainter = TextPainter(
      text: TextSpan(text: fullText, style: widget.lineStyle),
      textDirection: Directionality.of(context),
      textAlign: widget.isLeftAligned ? TextAlign.left : TextAlign.center,
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout(maxWidth: maxWidth.isFinite && maxWidth > 0 ? maxWidth : double.infinity);

    final path = Path();
    int charOffset = 0;
    bool allCompleted = true;
    bool anyStarted = false;

    for (final word in validWords) {
      final wordLen = word.text.length;
      final startMs = word.timestamp.inMilliseconds;
      final durationMs = word.durationMs;

      double progress = 0.0;
      if (currentMs >= startMs + durationMs) {
        progress = 1.0;
      } else if (currentMs >= startMs && durationMs > 0) {
        progress = (currentMs - startMs) / durationMs;
      }

      if (progress < 1.0) {
        allCompleted = false;
      }
      if (progress > 0.0) {
        anyStarted = true;
        final boxes = textPainter.getBoxesForSelection(
          TextSelection(
            baseOffset: charOffset,
            extentOffset: charOffset + wordLen,
          ),
        );

        if (progress >= 1.0) {
          for (final box in boxes) {
            path.addRect(Rect.fromLTRB(box.left, box.top, box.right, box.bottom));
          }
        } else {
          final p = progress.clamp(0.0, 1.0);
          if (boxes.length == 1) {
            final box = boxes.first;
            final isRtl = box.direction == TextDirection.rtl;
            final clipWidth = (box.right - box.left) * p;
            final rect = isRtl
                ? Rect.fromLTRB(box.right - clipWidth, box.top, box.right, box.bottom)
                : Rect.fromLTRB(box.left, box.top, box.left + clipWidth, box.bottom);
            path.addRect(rect);
          } else if (boxes.isNotEmpty) {
            final totalW = boxes.fold<double>(0.0, (sum, b) => sum + (b.right - b.left));
            double remainingClip = totalW * p;
            for (final box in boxes) {
              final w = box.right - box.left;
              final isRtl = box.direction == TextDirection.rtl;
              if (remainingClip >= w) {
                path.addRect(Rect.fromLTRB(box.left, box.top, box.right, box.bottom));
                remainingClip -= w;
              } else if (remainingClip > 0) {
                final rect = isRtl
                    ? Rect.fromLTRB(box.right - remainingClip, box.top, box.right, box.bottom)
                    : Rect.fromLTRB(box.left, box.top, box.left + remainingClip, box.bottom);
                path.addRect(rect);
                remainingClip = 0;
              }
            }
          }
        }
      }

      charOffset += wordLen;
    }

    textPainter.dispose();

    if (!anyStarted) {
      return ExcludeSemantics(child: inactiveChild);
    }

    if (allCompleted) {
      return ExcludeSemantics(child: activeChild);
    }

    return ExcludeSemantics(
      child: Stack(
        alignment: widget.isLeftAligned ? Alignment.centerLeft : Alignment.center,
        children: [
          inactiveChild,
          ClipPath(
            clipper: _KaraokeProgressClipper(path),
            child: activeChild,
          ),
        ],
      ),
    );
  }
}

class _KaraokeProgressClipper extends CustomClipper<Path> {
  final Path path;

  const _KaraokeProgressClipper(this.path);

  @override
  Path getClip(Size size) => path;

  @override
  bool shouldReclip(covariant _KaraokeProgressClipper oldClipper) => true;
}


class WordHighlightText extends StatelessWidget {
  const WordHighlightText({
    super.key,
    required this.text,
    required this.progress,
    required this.style,
    required this.activeColor,
    required this.inactiveColor,
  });

  final String text;
  final double progress;
  final TextStyle style;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0.0) {
      return Text(text, style: style.copyWith(color: inactiveColor));
    }
    if (progress >= 1.0) {
      return Text(text, style: style.copyWith(color: activeColor));
    }

    // Smooth transition from left to right with a soft edge.
    // Map progress so that the soft edge fully clears the text boundary from 0.0 to 1.0.
    const double softEdge = 0.15;
    final double center = -softEdge + progress * (1.0 + 2 * softEdge);
    final double start = (center - softEdge / 2).clamp(0.0, 1.0);
    final double end = (center + softEdge / 2).clamp(0.0, 1.0);

    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) {
        return LinearGradient(
          colors: [activeColor, activeColor, inactiveColor, inactiveColor],
          stops: [0.0, start, end, 1.0],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(bounds);
      },
      child: Text(text, style: style.copyWith(color: Colors.white)),
    );
  }
}

/// 苹果歌词面板在生成歌词时的整行淡入与微位移浮现动画组件
class AppleLyricLineFadeIn extends StatefulWidget {
  final Widget child;
  final bool animate;
  final int index;
  final bool isStaggered;

  const AppleLyricLineFadeIn({
    super.key,
    required this.child,
    this.animate = true,
    required this.index,
    this.isStaggered = true,
  });

  @override
  State<AppleLyricLineFadeIn> createState() => _AppleLyricLineFadeInState();
}

class _AppleLyricLineFadeInState extends State<AppleLyricLineFadeIn>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _opacityAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 6),
      end: Offset.zero,
    ).animate(_opacityAnimation);

    if (widget.animate) {
      if (widget.isStaggered) {
        final delayMs = math.min(300, widget.index * 18);
        if (delayMs > 0) {
          _delayTimer = Timer(Duration(milliseconds: delayMs), () {
            if (mounted) {
              _controller.forward();
            }
          });
        } else {
          _controller.forward();
        }
      } else {
        _controller.forward();
      }
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(AppleLyricLineFadeIn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.animate && !_controller.isCompleted) {
      _delayTimer?.cancel();
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate || _controller.isCompleted) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacityAnimation.value,
          child: Transform.translate(
            offset: _slideAnimation.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// 苹果歌词面板在生成翻译时的逐行翻译淡入与微位移浮现动画组件
class AppleLyricTranslationFadeIn extends StatefulWidget {
  final Widget child;
  final bool animate;
  final int index;
  final int activeIndex;
  final bool isLeftAligned;

  const AppleLyricTranslationFadeIn({
    super.key,
    required this.child,
    this.animate = true,
    required this.index,
    this.activeIndex = -1,
    this.isLeftAligned = true,
  });

  @override
  State<AppleLyricTranslationFadeIn> createState() =>
      _AppleLyricTranslationFadeInState();
}

class _AppleLyricTranslationFadeInState
    extends State<AppleLyricTranslationFadeIn>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _sizeAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;
  Timer? _delayTimer;

  bool get _shouldAnimateSize =>
      widget.activeIndex < 0 || widget.index >= widget.activeIndex;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _sizeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacityAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.1, 1.0, curve: Curves.easeOutCubic),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 4),
      end: Offset.zero,
    ).animate(_opacityAnimation);

    if (widget.animate) {
      if (!_shouldAnimateSize) {
        _controller.value = 1.0;
      } else {
        final baseIndex = widget.activeIndex >= 0 ? widget.activeIndex : 0;
        final delayMs = math.min(
          250,
          math.max(0, widget.index - baseIndex) * 12,
        );
        if (delayMs > 0) {
          _delayTimer = Timer(Duration(milliseconds: delayMs), () {
            if (mounted) {
              _controller.forward();
            }
          });
        } else {
          _controller.forward();
        }
      }
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(AppleLyricTranslationFadeIn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      if (!widget.animate) {
        _delayTimer?.cancel();
        _controller.value = 1.0;
      }
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate || _controller.isCompleted) {
      return widget.child;
    }
    if (!_shouldAnimateSize) {
      return AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Opacity(
            opacity: _opacityAnimation.value,
            child: Transform.translate(
              offset: _slideAnimation.value,
              child: child,
            ),
          );
        },
        child: widget.child,
      );
    }
    return SizeTransition(
      sizeFactor: _sizeAnimation,
      alignment: widget.isLeftAligned ? Alignment.topLeft : Alignment.topCenter,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Opacity(
            opacity: _opacityAnimation.value,
            child: Transform.translate(
              offset: _slideAnimation.value,
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}
