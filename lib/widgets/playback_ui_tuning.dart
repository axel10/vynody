import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/app_orientation_manager.dart';

class PlaybackPageUiTuning {
  PlaybackPageUiTuning._();

  /// 小窗模式是桌面端窗口功能。非桌面平台一律按常规布局渲染，避免设置项
  /// 串味时把整套小窗背景 / 控件树带进移动端渲染树。
  static bool isSmallWindowModeActive({required bool isSmallWindowMode}) {
    if (!Platform.isWindows && !Platform.isMacOS && !Platform.isLinux) {
      return false;
    }
    return isSmallWindowMode;
  }

  static bool isSmallWindow(
    Size size, {
    required bool isWaveformEnabled,
    bool isSmallWindowMode = false,
  }) {
    return isSmallWindowModeActive(isSmallWindowMode: isSmallWindowMode);
  }

  static const Size smallWindowMinSize = Size(360, 360);
  static const Size smallWindowMaxSize = Size(600, 600);
  static const Size smallWindowDefaultSize = Size(360, 360);

  static const double desktopTopSpacer = 32.0;
  static const double statusBannerTop = 12.0;

  static const double lyricsLandscapeLeftPadding = 40.0;
  static const double lyricsPortraitLeftPadding = 8.0;
  static const double normalLandscapeHorizontalPadding = 32.0;
  static const double normalPortraitHorizontalPadding = 8.0;
  static const double lyricsLandscapeRightPadding = 24.0;
  static const double lyricsPortraitRightPadding = 8.0;
  static const double landscapeTopPadding = 32.0;
  static const double landscapeBottomPadding = 32.0;
  static const double portraitTopPadding = 8.0;
  static const double lyricsTopPadding = 8.0;

  static const double appleLyricsVerticalPadding = 10.0; // 苹果样式歌词面板每行歌词之间的间距
  static const double appleLyricsInactiveOpacity = 0.40; // 苹果样式歌词非当前行不透明度（包含翻译及逐字歌词未唱到部分）
  static const double appleLyricsActiveTranslationOpacity = 0.80; // 苹果样式逐字歌词当前行翻译的不透明度（柔和高亮，与主歌词流光层次分明）
  static const double appleLyricsTranslationFontSizePortrait = 11.0; // 苹果样式歌词翻译在竖屏模式下的字体大小
  static const double appleLyricsTranslationFontSizeLandscape = 11.0; // 苹果样式歌词翻译在横屏模式下的字体大小

  static const double appleLyricsTopPaddingPortrait = 50.0; // 苹果样式歌词竖屏顶部边距 (基准值)
  static const double appleLyricsTopPaddingLandscape = 50.0; // 苹果样式歌词横屏顶部边距 (基准值)
  static const double appleLyricsTopPaddingSmallWin = 30.0; // 苹果样式歌词小窗顶部边距 (基准值)

  static const double appleLyricsScrollOffsetPortrait = 25.0; // 苹果样式歌词竖屏滚动偏移量 (基准值)
  static const double appleLyricsScrollOffsetLandscape = 25.0; // 苹果样式歌词横屏滚动偏移量 (基准值)
  static const double appleLyricsScrollOffsetSmallWin = 25.0; // 苹果样式歌词小窗滚动偏移量 (基准值)

  // 苹果样式歌词按字号缩放比例自适应顶部边距与滚动偏移系数
  // 确保在任何屏幕（竖屏/横屏/小窗）及不同字号下，当前歌词上方统一只显示上一句歌词最后一行的一半
  static const double appleLyricsTopPaddingFactor = 20.0; // 顶部内边距系数 (乘以 lyricsFontScale)
  static const double appleLyricsScrollOffsetFactor = 10.0; // 滚动对齐偏移系数 (乘以 lyricsFontScale)
  static const double appleLyricsTopFadeHeightFactor = 12.0; // 顶部渐变遮罩高度系数 (乘以 lyricsFontScale)
  static const double appleLyricsBottomFadeLength = 120.0; // 苹果样式歌词底部渐变过渡区长度

  static double appleLyricsTopPadding(double lyricsFontScale, {bool isSmallWin = false}) {
    return appleLyricsTopPaddingFactor * lyricsFontScale;
  }

  static double appleLyricsScrollOffset(double lyricsFontScale, {bool isSmallWin = false}) {
    return appleLyricsScrollOffsetFactor * lyricsFontScale;
  }

  static double appleLyricsTopFadeHeight(double lyricsFontScale) {
    return appleLyricsTopFadeHeightFactor * lyricsFontScale;
  }

  // 苹果样式歌词高斯模糊相关参数
  static const double appleLyricsBaseBlurSigma = 1.8; // 苹果样式歌词基础模糊强度
  static const double appleLyricsBlurGradientFactor = 0.25; // 苹果样式歌词模糊强度随位置变化系数（从上到下逐渐增强）
  static const double appleLyricsMinBlurSigma = 0.4; // 苹果样式歌词最小模糊强度
  static const double appleLyricsMaxBlurSigma = 4.5; // 苹果样式歌词最大模糊强度

  // 苹果样式歌词波浪错峰弹簧滚动参数
  static const int appleLyricsPreScrollLeadMs = 180; // 切行前瞻滚动提前量（仅提前触发滚动，不提前高亮）
  static const double appleLyricsSpringMass = 1.0;
  static const double appleLyricsSpringStiffness = 180.0; // 弹簧刚度（起速干脆、收尾柔和）
  static const double appleLyricsSpringDamping = 25.0; // 弹簧阻尼（接近临界阻尼，约 0.93）
  static const int appleLyricsStaggerStepMs = 42; // 正常播放向后切行时每行递增错峰步长
  static const int appleLyricsStaggerMaxDelayMs = 320; // 错峰最大延迟上限

  // 苹果样式逐字歌词微上抬、长音微缩放、外发光与柔边扫光参数
  static const double appleLyricsWordLiftFactor = 0.08; // 按字号比例计算上抬幅度
  static const double appleLyricsWordLiftMin = 1.5;
  static const double appleLyricsWordLiftMax = 2.8;
  static const int appleLyricsWordLiftMinDurationMs = 220; // 短词最小上抬时长（避免短词迟滞漂浮）
  static const int appleLyricsWordLiftMaxRiseDurationMs = 900; // 上抬阶段最大时长
  static const int appleLyricsWordSustainThresholdMs = 500; // 超过此时长开始视为长拖音
  static const int appleLyricsWordSustainFullMs = 1000; // 达到此时长获得完整长音增强
  static const int appleLyricsWordPostSettleDurationMs = 320; // 单词唱完后微缩放/发光的淡出时长
  static const int appleLyricsWordSettleDurationMs = 300; // 切行时平滑回落时长，与外层 AnimatedDefaultTextStyle 同步
  static const double appleLyricsWordBaseScaleExtra = 0.012; // 普通词轻盈微放大增量
  static const double appleLyricsWordSustainScaleExtra = 0.032; // 长拖音额外微放大增量
  static const double appleLyricsWordBaseGlowIntensity = 0.35; // 普通词亮起时的轻柔辉光强度
  static const double appleLyricsWordSustainGlowExtra = 0.65; // 长拖音额外辉光强度
  static const double appleLyricsWordGlowBlurFactor = 0.28; // 辉光模糊半径系数（乘以 fontSize）
  static const double appleLyricsWordGlowBlurMin = 5.0;
  static const double appleLyricsWordGlowBlurMax = 14.0;
  static const double appleLyricsWordSoftEdgeFactor = 0.85; // 软边宽度系数（乘以 fontSize）
  static const double appleLyricsWordSoftEdgeMin = 10.0;
  static const double appleLyricsWordSoftEdgeMax = 44.0;


  // 歌词自适应字体大小配置参数
  static const double lyricsMinFontScale = 1.3;
  static const double lyricsMaxFontScale = 3.0;
  static const double lyricsBaseScaleSmallScreenWidth = 360.0;
  static const double lyricsBaseScaleLargeScreenWidth = 1000.0;
  static const double lyricsMinBaseScale = 1.15;
  static const double lyricsMaxBaseScale = 1.20;
  static const double lyricsPanelWidthReference = 360.0;
  static const double lyricsPanelWidthGrowFactor = 0.0015;
  static const double lyricsPanelWidthShrinkFactor = 0.0025;
  static const double appleLyricsMaxWidthClamp = 560.0; // 苹果样式歌词模式下用于计算字体缩放的最大面板宽度
  static const double appleLyricsLandscapeMaxWidthClamp = 800.0; // 苹果样式歌词在横屏下用于计算字体缩放的最大面板宽度
  static const double appleLyricsBaseScreenWidth = 1920.0; // 苹果样式歌词高分辨率适配的基准屏幕宽度
  static const double appleLyricsHighResSlope = 0.00015; // 超过基准宽度后苹果样式歌词的增长斜率系数

  /// 苹果样式歌词在横屏下按屏幕高度自适应的缩放倍率。
  /// 手机横屏（<= 420px）保持 1.0，避免字体过大；平板/桌面（>= 640px）平滑过渡至 1.65（1.5 * 1.1）。
  static double appleLyricsLandscapeScaleFactor(
    double screenHeight, {
    required bool isSmallWin,
  }) {
    if (isSmallWin) return 1.1;
    final double heightT = ((screenHeight - 420.0) / (640.0 - 420.0)).clamp(0.0, 1.0);
    return 1.0 + (1.5 * 1.1 - 1.0) * heightT;
  }

  /// 苹果样式歌词在横屏下按屏幕高度自适应的最小字号缩放倍率。
  static double appleLyricsLandscapeMinScaleFactor(
    double screenHeight, {
    required bool isSmallWin,
  }) {
    if (isSmallWin) return 1.1;
    final double heightT = ((screenHeight - 420.0) / (640.0 - 420.0)).clamp(0.0, 1.0);
    return 1.0 + 0.1 * heightT;
  }

  static double portraitBottomTabBarHeight({
    required bool isLandscape,
    required bool isSmallWin,
    required bool isImmersiveTabBarEnabled,
    required double bottomPadding,
  }) {
    if (isLandscape || isSmallWin) return 0.0;
    return isImmersiveTabBarEnabled ? bottomPadding : 60.0 + bottomPadding;
  }

  static EdgeInsets contentPadding({
    required bool isLandscape,
    required bool isLyricsMode,
    required double bottomPadding,
    required bool reserveBottomNavSpace,
    bool isSmallWin = false,
    bool isMobilePhone = false,
  }) {
    if (isSmallWin || (isLandscape && isMobilePhone)) {
      return EdgeInsets.zero;
    }
    final left = isLyricsMode
        ? (isLandscape ? lyricsLandscapeLeftPadding : lyricsPortraitLeftPadding)
        : (isLandscape
              ? normalLandscapeHorizontalPadding
              : normalPortraitHorizontalPadding);
    final top = isLyricsMode
        ? lyricsTopPadding
        : (isLandscape ? landscapeTopPadding : portraitTopPadding);
    final right = isLyricsMode
        ? (isLandscape
              ? lyricsLandscapeRightPadding
              : lyricsPortraitRightPadding)
        : (isLandscape
              ? normalLandscapeHorizontalPadding
              : normalPortraitHorizontalPadding);
    final bottom = isLandscape
        ? (isLyricsMode ? lyricsTopPadding : landscapeBottomPadding)
        : (reserveBottomNavSpace ? bottomPadding : 0.0);

    return EdgeInsets.fromLTRB(left, top, right, bottom);
  }
}

class PlaybackHeroCardUiTuning {
  PlaybackHeroCardUiTuning._();

  static const Duration transitionDuration = Duration(milliseconds: 400);

  // 竖屏参数 (Portrait parameters)
  static const double pInfoHeight = 80.0;
  static const double pCoverMaxSide = 1000.0;
  static const double pCoverMaxHeightFactor = 0.52; // 竖屏下封面边长占屏幕高度的最大比例
  static const double pNormalCoverInfoMinGap = 26.0; // 竖屏下标题区距离封面底部的最小距离
  static const double portraitControlsWidthFactor =
      1.0; // 竖屏控件区宽度比例 (0.0 - 1.0)
  static const double pControlsHeightFactor = 0.58; // 竖屏控件区最大高度比例 (相对于屏幕高度)
  static const double pLyricsCoverSide = 80.0;
  static const double pLyricsCoverTop = 16.0;
  static const double pLyricsCoverLeft = 24.0;

  // 横屏参数 (Landscape parameters)
  static const double lControlsMinWidth = 440.0;
  static const double lControlsMaxWidth = 1000.0;
  static const double lCoverMinSide = 240.0;
  static const double lCoverMaxSide = 1800.0;
  static const double lNormalCoverSideFactor = 0.72; // 横屏普通模式封面尺寸系数

  // 横屏歌词模式统一调节入口 (Unified tuning entry for landscape lyrics mode)
  static const double lLyricsPreferredCoverSide = 420.0; // 横屏歌词封面基础尺寸
  static const double lLyricsMinStackedCoverSide = 140.0; // 横屏歌词模式下左侧堆叠布局（封面+标题+播控）所需的最小封面边长
  static const double lLyricsBaseControlsScale = 0.8; // 横屏歌词控件区基础缩放倍率 (包含按钮、图标、字体)
  static const double lLyricsMaxCoverExpansion = 120.0; // 窗口空间充裕时封面最大额外扩大尺寸
  static const double lLyricsMaxControlsExpansion = 0.22; // 窗口空间充裕时控件区最大额外放大倍率
  static const double lLyricsVerticalMargin = 28.0; // 横屏歌词模式左侧控件区上下预留边距 (单位：像素，如 28.0px 即上下各留 28px)
  static const double lLyricsMaxHeightFactor = 0.7; // 横屏歌词模式左侧控件区最大高度比例 (相对于物理屏幕高度)

  /// 计算横屏歌词模式下是否应切换为「左侧封面常驻，右侧切换播控/歌词」的紧凑布局。
  static bool isCompactLandscapeLyrics({
    required double width,
    required double height,
    required double screenHeight,
    required bool isWaveformEnabled,
    required bool collapseButtonsInLandscapeLyrics,
    required bool showAudioInfo,
    double uiScale = 1.0,
  }) {
    final double lNormalContentWidth = width
        .clamp(0.0, math.max(1600.0, height * 2.5).toDouble())
        .toDouble();
    final double lNormalOffsetX = (width - lNormalContentWidth) / 2;
    final double lColumnWidth = lNormalContentWidth * 0.5;
    final bool isCompactLandscape = height < 480.0 || width < 900.0;
    final double minCoverSide = isCompactLandscape
        ? math.min(lCoverMinSide, height * lNormalCoverSideFactor)
        : lCoverMinSide;
    final double lNormalCoverSide = math
        .min(
          lColumnWidth * lNormalCoverSideFactor,
          height * lNormalCoverSideFactor,
        )
        .clamp(minCoverSide, lCoverMaxSide);
    final double lNormalLeftCenter = lNormalOffsetX + (lNormalContentWidth * 0.25);
    final double lNormalCoverRightEdge =
        (lNormalLeftCenter - (lNormalCoverSide / 2)) + lNormalCoverSide;
    final double lContentRightEdge = lNormalOffsetX + lNormalContentWidth;
    final double lRemainingSpace = math.max(0.0, lContentRightEdge - lNormalCoverRightEdge);
    final double lNormalControlsWidth = ((lNormalContentWidth * 0.24 + 72) *
            math.max(1.0, uiScale * 0.95))
        .clamp(
          lControlsMinWidth,
          lControlsMaxWidth * math.max(1.0, uiScale),
        )
        .clamp(
          0.0,
          lRemainingSpace > 24.0 ? (lRemainingSpace - 24.0) : lRemainingSpace,
        );
    final double minNormalScale = isCompactLandscape ? 0.72 : 0.85;
    final double lNormalControlsScale =
        ((lNormalControlsWidth / lControlsScaleBase) * uiScale)
            .clamp(minNormalScale, 1.8 * uiScale);

    final double highResControlsScale = (width > 1920.0 && height > 600.0)
        ? (1.0 + (width - 1920.0) * 0.00018).clamp(1.0, 1.35)
        : 1.0;
    final double lLyricsSpaceControlsScale = collapseButtonsInLandscapeLyrics
        ? (highResControlsScale * lLyricsBaseControlsScale * uiScale)
        : lNormalControlsScale;
    final double audioInfoHeight =
        showAudioInfo ? (audioInfoGap + PlaybackHeroCardUiTuning.audioInfoHeight) : 0.0;
    final double lLyricsInfoHeight = (collapseButtonsInLandscapeLyrics
            ? landscapeLyricsInfoHeightBase
            : landscapeInfoHeightBase) *
        lLyricsSpaceControlsScale;
    final double lLyricsControlsBaseIdealHeight =
        (collapseButtonsInLandscapeLyrics
                ? ((isWaveformEnabled ? waveformLandscapeHeight : 48.0) +
                    controlsTimeGap +
                    16.0 +
                    controlsRowLandscapeGap +
                    60.0)
                : (controlsTopButtonsHeight +
                    controlsRowLandscapeGap +
                    (isWaveformEnabled ? waveformLandscapeHeight : 48.0) +
                    controlsTimeGap +
                    16.0 +
                    controlsRowLandscapeGap +
                    60.0)) +
            audioInfoHeight;
    final double lLyricsControlsHeight =
        lLyricsControlsBaseIdealHeight * lLyricsSpaceControlsScale;
    final double lLyricsCoverInfoSpacing =
        landscapeLyricsCoverInfoGapBase * lLyricsSpaceControlsScale;
    final double lLyricsInfoControlsSpacing = (collapseButtonsInLandscapeLyrics
            ? landscapeLyricsInfoControlsGapCollapsed
            : landscapeLyricsInfoControlsGap) *
        lLyricsSpaceControlsScale;
    final double nonCoverHeight = lLyricsInfoHeight +
        lLyricsControlsHeight +
        lLyricsCoverInfoSpacing +
        lLyricsInfoControlsSpacing;
    final double lLyricsAvailableHeight =
        math.max(0.0, height - lLyricsVerticalMargin * 2.0);
    final double maxLeftAreaTotalHeight = math.min(
      lLyricsAvailableHeight,
      screenHeight * lLyricsMaxHeightFactor,
    );
    return (maxLeftAreaTotalHeight - nonCoverHeight) <
        lLyricsMinStackedCoverSide;
  }

  static const double appleLyricsRightPanelRatio = 0.5; // 苹果样式下歌词模式占比

  static const double trackTitlePortraitLyricsFont = 20.0;
  static const double trackTitleStandardFont = 24.0;
  static const double trackTitleLandscapeLyricsFont = 21.0;
  static const double minTrackTitleFontSize = 14.0;
  static const double trackArtistPortraitLyricsFont = 14.0;
  static const double trackArtistStandardFont = 16.0;
  static const double trackArtistLandscapeLyricsFont = 19.0;
  static const double minTrackArtistFontSize = 12.0;
  static const double trackInfoLandscapeLyricsGap = 5.0;

  // 横屏歌词模式下标题按钮区尺寸基准参数 (Base dimension for title button area in landscape lyrics mode)
  static const double lLyricsTitleButtonSize = 32.0;

  // 以下参数均基于 lLyricsTitleButtonSize 自动等比例缩放 (The following parameters scale proportionally based on lLyricsTitleButtonSize)
  static const double lLyricsTitleButtonHeight = lLyricsTitleButtonSize;
  static const double lLyricsTitleIconSize = lLyricsTitleButtonSize * (16.0 / 24.0);
  static const double lLyricsSleepTimerButtonWidth = lLyricsTitleButtonSize * (38.0 / 24.0);
  static const double lLyricsSleepTimerButtonHeight = lLyricsTitleButtonSize * (28.0 / 24.0);
  static const double lLyricsSleepTimerFontSize = lLyricsTitleButtonSize * (8.0 / 24.0);

  // static const double controlsRowLandscapeGap = 16.0;
  static const double controlsRowPortraitGap = 8.0;
  static const double topButtonsHorizontalPadding = 0.0; // 顶部按钮行的水平内边距
  static const double topButtonsIconSize = 22.0; // 顶部按钮图标的基础大小
  static const double topButtonsInnerGap = 8.0; // 按钮之间的间距
  // 竖屏下滚动波形进度条高度
  static const double waveformOverlayHeight = 160.0;
  static const double waveformOverlayTimeTopGap = 6.0;
  static const double waveformOverlayTimeRowHeight = 18.0;
  static const double waveformStaticPortraitHeight = 52.0; // 竖屏下静态全景波形进度条的高度
  static const double waveformPortraitLyricsHeight =
      waveformStaticPortraitHeight; // 竖屏下波形进度条的高度（兼容旧引用）
  static const double waveformLandscapeHeight = 74.0; // 横屏下波形进度条的高度
  static const double waveformStandardHorizontalPadding = 16.0;
  static const double waveformStandardTimeRowSpacing = 0.0;
  static const double portraitWaveformOverflowScale =
      1.35; // 竖屏波形进度条溢出缩放 (仅视觉，不影响布局)
  static const double minProgressTimeFontSize = 11.0; // 小窗模式时间文字最小尺寸
  static const double waveformBarWidth = 7.0; // 波形柱子宽度
  static const double waveformBarGap = 2.0; // 波形柱子间隙
  static const double waveformBarWidthLandscape = 4.5; // 横屏下波形柱子宽度
  static const double waveformBarGapLandscape = 2; // 横屏下波形柱子间隙
  static const double audioInfoGap = 6.0; // 播放控制行底部音频信息间隙
  static const double audioInfoHeight = 18.0; // 播放控制行底部音频信息高度
  static const double waveformOverlayAudioInfoGap = 8.0; // 滚动波形时间行下方音频信息间隙
  static const double waveformOverlayAudioInfoHeight = audioInfoHeight; // 兼容旧名称

  // 竖屏滚动波形进度条叠加态已播放波形不透明度与拖动退隐参数
  static const double waveformOverlayActiveOpacity = 0.82;
  static const double waveformOverlayScrubControlsOpacity = 0.0;
  static const double waveformOverlayScrubControlsScale = 0.92;
  static const double waveformOverlayScrubTimeFontScale = 1.25;
  static const double waveformOverlayScrubAudioInfoFontScale = 0.85;
  static const double waveformOverlayScrubAudioInfoOpacity = 0.45;
  static const Duration waveformOverlayScrubFadeOutDuration =
      Duration(milliseconds: 140);
  static const Duration waveformOverlayScrubFadeInDuration =
      Duration(milliseconds: 220);

  // 竖屏滚动波形进度条上悬浮按钮及时间胶囊阴影参数 (Portrait scrolling waveform overlay shadow tuning)
  // 整体阴影不透明度总控系数 (Master shadow opacity multiplier: 0.0 为完全无投影, 1.0 为默认强度)
  static const double waveformOverlayShadowMasterOpacity = 0.7;

  // 外层扩散影主题染影参数（近距贴底影维持纯黑，仅外层扩散影混入深度压暗的主题色）
  static const double waveformOverlayAmbientShadowTintStrength = 0.45;
  static const double waveformOverlayAmbientShadowMaxLightness = 0.16;
  static const double waveformOverlayAmbientShadowMaxSaturation = 0.65;

  // 次级按钮阴影参数 (上一曲/下一曲/功能键)
  static const double waveformOverlaySecondaryAmbientShadowAlpha = 0.28;
  static const double waveformOverlaySecondaryAmbientBlurRadius = 10.0;
  static const double waveformOverlaySecondaryAmbientSpreadRadius = 1.0;
  static const double waveformOverlaySecondaryAmbientOffsetY = 4.0;
  static const double waveformOverlaySecondaryKeyShadowAlpha = 0.16;
  static const double waveformOverlaySecondaryKeyBlurRadius = 3.0;
  static const double waveformOverlaySecondaryKeyOffsetY = 1.0;

  // 主播放/暂停按钮阴影参数
  static const double waveformOverlayPlayAmbientShadowAlpha = 0.35;
  static const double waveformOverlayPlayAmbientBlurRadius = 16.0;
  static const double waveformOverlayPlayAmbientSpreadRadius = 2.0;
  static const double waveformOverlayPlayAmbientOffsetY = 6.0;
  static const double waveformOverlayPlayKeyShadowAlpha = 0.20;
  static const double waveformOverlayPlayKeyBlurRadius = 4.0;
  static const double waveformOverlayPlayKeyOffsetY = 2.0;

  /// 解析外层环境扩散影的压暗主题色基准。
  ///
  /// 无彩色（纯白/纯灰/纯黑）或空值直接回退纯黑；彩色则限制 HSL 饱和度与亮度上限后
  /// 再按比例混入纯黑，避免在白色波形上退化为彩色光晕。
  static Color resolveWaveformOverlayAmbientShadowColor(Color? themeColor) {
    if (themeColor == null) return Colors.black;
    final hsl = HSLColor.fromColor(themeColor);
    if (hsl.saturation <= 0.01) return Colors.black;
    final clampedColor = hsl
        .withSaturation(
          math.min(hsl.saturation, waveformOverlayAmbientShadowMaxSaturation),
        )
        .withLightness(
          math.min(hsl.lightness, waveformOverlayAmbientShadowMaxLightness),
        )
        .toColor();
    return Color.lerp(
      Colors.black,
      clampedColor,
      waveformOverlayAmbientShadowTintStrength,
    )!.withValues(alpha: 1.0);
  }

  /// 次级按钮双层阴影生成方法
  static List<BoxShadow> waveformOverlaySecondaryButtonShadow(
    double controlsScale, {
    Color? themeColor,
  }) => [
    BoxShadow(
      color: resolveWaveformOverlayAmbientShadowColor(themeColor).withValues(
        alpha: (waveformOverlaySecondaryAmbientShadowAlpha * waveformOverlayShadowMasterOpacity).clamp(0.0, 1.0),
      ),
      blurRadius: waveformOverlaySecondaryAmbientBlurRadius * controlsScale,
      spreadRadius: waveformOverlaySecondaryAmbientSpreadRadius * controlsScale,
      offset: Offset(0, waveformOverlaySecondaryAmbientOffsetY * controlsScale),
    ),
    BoxShadow(
      color: Colors.black.withValues(
        alpha: (waveformOverlaySecondaryKeyShadowAlpha * waveformOverlayShadowMasterOpacity).clamp(0.0, 1.0),
      ),
      blurRadius: waveformOverlaySecondaryKeyBlurRadius * controlsScale,
      offset: Offset(0, waveformOverlaySecondaryKeyOffsetY * controlsScale),
    ),
  ];

  /// 主播放/暂停按钮双层阴影生成方法
  static List<BoxShadow> waveformOverlayPlayButtonShadow(
    double controlsScale, {
    Color? themeColor,
  }) => [
    BoxShadow(
      color: resolveWaveformOverlayAmbientShadowColor(themeColor).withValues(
        alpha: (waveformOverlayPlayAmbientShadowAlpha * waveformOverlayShadowMasterOpacity).clamp(0.0, 1.0),
      ),
      blurRadius: waveformOverlayPlayAmbientBlurRadius * controlsScale,
      spreadRadius: waveformOverlayPlayAmbientSpreadRadius * controlsScale,
      offset: Offset(0, waveformOverlayPlayAmbientOffsetY * controlsScale),
    ),
    BoxShadow(
      color: Colors.black.withValues(
        alpha: (waveformOverlayPlayKeyShadowAlpha * waveformOverlayShadowMasterOpacity).clamp(0.0, 1.0),
      ),
      blurRadius: waveformOverlayPlayKeyBlurRadius * controlsScale,
      offset: Offset(0, waveformOverlayPlayKeyOffsetY * controlsScale),
    ),
  ];

  // 控件区理想高度计算及缩放基准 (Ideal height calculation and scaling base)
  // 减小此值会让按钮和文字在相同屏幕宽度下显得更大
  static const double pControlsScaleBase = 375.0; // 竖屏缩放基准
  static const double pControlsMinScale = 0.9; // 竖屏缩放下限
  static const double pControlsMaxScale = 1.45; // 竖屏缩放上限（适配 iPad / 平板大屏）
  static const double pControlsContentMaxHeightFactor = 0.38; // 竖屏下方内容区占屏幕总高度的最大比例上限

  /// 计算竖屏模式下的控件区缩放比例（同时受屏幕宽度和可用高度双重约束）
  static double portraitControlsScale(
    double width, {
    double? height,
    bool isSmallWindow = false,
  }) {
    final double scaleFactor = isSmallWindow ? 0.82 : 1.0;
    final double scaleByWidth = width / pControlsScaleBase;

    double maxScale = pControlsMaxScale;
    if (height != null && height > 0) {
      // 竖屏下方内容区（标题+控件区）基础基准高度约为 316.0
      // 限制下方内容区占屏幕总高度比例不超过 pControlsContentMaxHeightFactor (38%)
      // 确保优先保留约 50% 空间给封面及呼吸留白，防止低分辨率/矮屏下控件区挤压封面
      const double baseTotalContentHeight = 316.0;
      final double scaleByHeight =
          (height * pControlsContentMaxHeightFactor) / baseTotalContentHeight;
      maxScale = math.min(maxScale, scaleByHeight);
    }

    return scaleByWidth.clamp(
          pControlsMinScale,
          math.max(pControlsMinScale, maxScale),
        ) *
        scaleFactor;
  }

  static const double lControlsScaleBase = 550.0; // 横屏缩放基准
  static const double controlsTopButtonsHeight = 44.0; // 减小顶部按钮高度
  static const double controlsMainButtonsHeight = 72.0;
  static const double controlsTimeRowHeight = 24.0;
  static const double controlsTimeGap = 8.0;
  static const double progressBarWidthFactor = 1.0; // 进度条宽度比例（相对于按钮区）
  static const double portraitProgressBarWidthFactor = 1.0; // 竖屏进度条宽度比例
  static const double landscapeInfoControlsGap = 14.0; // 横屏普通模式下标题区到控件区的距离
  static const double landscapeLyricsInfoControlsGap = 12.0; // 横屏歌词模式下标题区到控件区(7按钮行)的距离
  static const double landscapeLyricsInfoControlsGapCollapsed = 14.0; // 横屏歌词模式收起7按钮行时标题区距离波形进度条的距离
  static const double landscapeInfoHeightBase = 52.0;
  static const double landscapeLyricsInfoHeightBase = 64.0;
  static const double landscapeLyricsInfoHeightSmall = 46.0;
  static const double landscapeLyricsTitleScaleSmall = 0.85;
  static const double landscapeLyricsCoverInfoGapBase = 24.0;
  static const double controlsRowLandscapeGap = 12.0; // 顶部按钮到进度条的间距
  static const double controlsRowLandscapeMainGap = 16.0; // 进度条/时间行到主播放控制行的间距 (横屏普通模式)

  static const double portraitBottomReservedSpace = 0;
}

class MiniPlayerUiTuning {
  MiniPlayerUiTuning._();

  /// 迷你播放器自身高度估计值 (包含阴影与内边距)
  static const double miniPlayerCardHeight = 74.0;

  /// 迷你播放器底部基础外边距
  static const double miniPlayerBottomMargin = 20.0;

  /// 列表滚动到底部时预留给卡片/Dock上方的呼吸安全间距 (确保完全露出不被遮挡)
  static const double contentBreathingGap = 16.0;

  /// 无播放状态下的默认底部内边距 (无常驻 Dock 栏时保底)
  static const double defaultInactiveBottomPadding = 24.0;

  /// 获取悬浮 Dock 栏自身相对于屏幕底部的定位间距 (与 FloatingDockBottomBar 保持严格一致)
  static double getDockSafeBottom(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    final isTablet = MediaQuery.sizeOf(context).shortestSide >=
        AppOrientationManager.tabletShortestSideBreakpoint;

    if (isTablet) {
      return bottomPadding > 0 ? (bottomPadding + 8.0) : 28.0;
    } else if (isIOS) {
      return bottomPadding > 0
          ? (bottomPadding - 14.0).clamp(12.0, double.infinity)
          : 12.0;
    } else {
      return bottomPadding > 0 ? bottomPadding : 12.0;
    }
  }

  /// 获取悬浮 Dock 栏自身的高度 (展开 Mini 播放器 vs 仅 Tab 导航栏)
  static double getDockHeight(BuildContext context, {required bool hasPlayingMusic}) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >=
        AppOrientationManager.tabletShortestSideBreakpoint;
    if (hasPlayingMusic) {
      // Mini 播放器 Header (54/64) + 实时进度条 (28) + Tab 导航栏 (52/56)
      return isTablet ? 148.0 : 134.0;
    } else {
      // 仅 Tab 导航栏 (52/56)
      return isTablet ? 56.0 : 52.0;
    }
  }

  /// 统一计算列表/网格的底部内边距 (Bottom Inset)
  /// [hasPlayingMusic]: 是否有正在播放或加载的音乐
  /// [isSelectionMode]: 是否处于多选模式 (如果有多选工具栏)
  /// [selectionPanelHeight]: 多选工具栏高度 (默认 0.0)
  /// [hasDockBottomBar]: 当前页面是否存在常驻底部 Dock 栏（默认 true，竖屏模式下主 Tab 及被 MiniPlayerWrapper 包裹的二级页面均有）
  static double getListBottomPadding(
    BuildContext context, {
    required bool hasPlayingMusic,
    bool isSelectionMode = false,
    double selectionPanelHeight = 0.0,
    bool hasDockBottomBar = true,
  }) {
    final safeAreaBottom = MediaQuery.paddingOf(context).bottom;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    if (isSelectionMode) {
      // 多选模式下 Mini 播放器会被隐藏，底部预留多选工具栏高度与安全间距
      final panelHeight =
          selectionPanelHeight > 0 ? selectionPanelHeight : 220.0;
      return panelHeight;
    }

    if (!isLandscape && hasDockBottomBar) {
      // 竖屏常驻 Dock 栏模式：Dock 顶部占用高度 = safeBottom + dockHeight
      final dockHeight = getDockHeight(context, hasPlayingMusic: hasPlayingMusic);
      final safeBottom = getDockSafeBottom(context);
      return dockHeight + safeBottom + contentBreathingGap;
    }

    if (hasPlayingMusic) {
      // 横屏模式（侧边栏 + 居中浮动灵动岛 MiniCard）或未带 Dock 的特殊页面
      final baseHeight = isLandscape ? 110.0 : 130.0;
      return baseHeight + contentBreathingGap + safeAreaBottom;
    } else {
      return defaultInactiveBottomPadding + safeAreaBottom;
    }
  }
}

/// 播放页封面图片尺寸与解码缓存统一配置与调节入口
class PlaybackArtworkTuning {
  PlaybackArtworkTuning._();

  /// 计算播放页封面圆角半径，参考 Apple Music 的紧凑圆角比例。
  static double coverBorderRadius(double? displaySize) {
    if (displaySize == null) return 12.0;
    return math.min(12.0, displaySize * 0.10);
  }

  /// 计算播放页封面阴影，参考 Apple Music 的柔和扩散环境投影。
  static List<BoxShadow> coverBoxShadows({
    double? displaySize,
    double scale = 1.0,
    double alphaScale = 1.0,
    double centerFocus = 1.0,
    bool isAnimating = false,
  }) {
    if (alphaScale <= 0.001) return const [];
    final double sizeFactor = displaySize != null
        ? (displaySize / 280.0).clamp(0.45, 1.15)
        : 1.0;
    if (isAnimating) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.28 * alphaScale),
          blurRadius: 32.0 * sizeFactor,
          offset: Offset(0, 12.0 * sizeFactor),
        ),
      ];
    }
    return [
      // 大范围柔和环境扩散阴影
      BoxShadow(
        color: Colors.black.withValues(
          alpha: (0.14 + 0.14 * centerFocus) * alphaScale,
        ),
        blurRadius: 44.0 * scale * sizeFactor,
        spreadRadius: 2.0 * scale * sizeFactor,
        offset: Offset(0, 14.0 * scale * sizeFactor),
      ),
      // 中距离柔焦层次阴影
      BoxShadow(
        color: Colors.black.withValues(
          alpha: (0.08 + 0.10 * centerFocus) * alphaScale,
        ),
        blurRadius: 18.0 * scale * sizeFactor,
        spreadRadius: -2.0 * scale * sizeFactor,
        offset: Offset(0, 6.0 * scale * sizeFactor),
      ),
    ];
  }

  /// 基础备用分辨率
  static const int defaultCacheWidth = 800;

  /// 移动端普通机型最小/最大解码缓存宽度 (px)
  static const int minCacheWidthMobile = 400;
  static const int maxCacheWidthMobile = 1200;

  /// 移动端低配机型最大缓存宽度（严格控制显存占用，杜绝 OOM）
  static const int maxCacheWidthLowEnd = 800;

  /// 桌面端最小/最大解码缓存宽度（完美覆盖 4K/2K/Retina 高分屏与宽屏大窗口）
  static const int minCacheWidthDesktop = 800;
  static const int maxCacheWidthDesktop = 2048;

  /// 尺寸分桶步长（px），避免窗口微小缩放时导致 Flutter ImageCache 频繁 Miss 反复解码
  static const double bucketStep = 400.0;

  /// 系统媒体库（如 Android on_audio_query）封面查询基准分辨率
  static const int systemArtworkQuerySize = 800;

  /// 估算封面在当前屏幕尺寸下的标准逻辑展示尺寸 (dp)
  static double estimateCoverLogicalSize(Size screenSize, {bool? isLandscape}) {
    final bool landscape =
        isLandscape ?? (screenSize.width > screenSize.height);
    if (landscape) {
      return (math.min(screenSize.width * 0.45, screenSize.height * 0.72))
          .clamp(240.0, 1000.0);
    } else {
      return (screenSize.width - 48.0).clamp(240.0, 600.0);
    }
  }

  /// 统一计算播放页封面（CoverCarousel）及背景模糊图（PlaybackPage）的解码缓存宽度 (cacheWidth)
  ///
  /// 该函数保证在相同屏幕/窗口环境下，CoverCarousel 与 PlaybackPage 背景模糊图计算出的
  /// cacheWidth 绝对完全一致，从而 100% 命中 Flutter ImageCache，实现解码显存纹理单次复用。
  /// 同时在 4K、2K 和 Retina 屏上根据设备像素比 (dpr) 自适应提升分辨率至最高 2048px，彻底解决 4K 屏模糊问题。
  static int calculateCoverCacheWidth(
    BuildContext context, {
    double? logicalSize,
    bool isLowMidEnd = false,
    bool? isDesktop,
  }) {
    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final bool desktop = isDesktop ??
        (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

    if (desktop) {
      // 桌面端高分屏适配（4K / 2K / Retina）
      final double targetLogical =
          logicalSize ?? estimateCoverLogicalSize(MediaQuery.sizeOf(context));
      final double rawSize = targetLogical * dpr;
      final int bucket = (rawSize / bucketStep).ceil() * bucketStep.toInt();
      return bucket.clamp(minCacheWidthDesktop, maxCacheWidthDesktop);
    } else {
      if (isLowMidEnd) {
        return maxCacheWidthLowEnd;
      }
      final double targetLogical =
          logicalSize ?? estimateCoverLogicalSize(MediaQuery.sizeOf(context));
      final double rawSize = targetLogical * dpr;
      final int bucket = (rawSize / bucketStep).ceil() * bucketStep.toInt();
      return bucket.clamp(minCacheWidthMobile, maxCacheWidthMobile);
    }
  }
}
