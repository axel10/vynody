import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/pages/settings_page.dart';
import 'package:vynody/player/audio/android_usb_exclusive_controller.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/playback_utils.dart';
import 'package:vynody/widgets/app_tooltip.dart';
import 'package:vynody/widgets/mini_player_widgets.dart';
import 'package:vynody/widgets/playback/playback_cover_flight.dart';
import 'package:vynody/widgets/waveform_progress_bar.dart';
import 'package:vynody/widgets/playback_ui_tuning.dart';
import '../../l10n/app_localizations.dart';

class ZeroPaddingTrackShape extends RoundedRectSliderTrackShape {
  const ZeroPaddingTrackShape();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double trackHeight = sliderTheme.trackHeight ?? 4.0;
    final double trackLeft = offset.dx;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final double trackWidth = parentBox.size.width;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }
}

/// 标准（非波形）进度条。
///
/// [Slider] 是受控组件：拇指位置完全取自 `value`，自身不保留拖动位置。原实现把
/// `onChanged` 直接接到上层的 `onScrubbing`，而上层只更新了「时间文本预览」的
/// listenable，`value` 仍然由引擎进度驱动 —— 结果就是拖动期间拇指停在按下的
/// 位置不动，只在引擎每 250ms 上报一次进度时闪一下。
///
/// 这里在本地持有拖动值：拖动期间不理会外部进度，松手 seek 后再由外部值接管，
/// 与 [WaveformProgressBar] 的交互模型保持一致。
class _StandardProgressSlider extends StatefulWidget {
  const _StandardProgressSlider({
    required this.value,
    this.onScrubbing,
    this.onSeek,
  });

  final double value;
  final ValueChanged<double>? onScrubbing;
  final ValueChanged<double>? onSeek;

  @override
  State<_StandardProgressSlider> createState() =>
      _StandardProgressSliderState();
}

class _StandardProgressSliderState extends State<_StandardProgressSlider> {
  /// 拖动中的预览值；null 表示未拖动，此时跟随 [widget.value]。
  double? _dragValue;
  bool _isDragging = false;

  /// 松手后外部进度迟迟不更新时的兜底，避免拇指永久停在拖动位置。
  Timer? _handoffTimer;

  /// 外部进度与拖动值视为「已追平」的容差（约占整条轨道的 0.5%）。
  static const double _handoffEpsilon = 0.005;

  @override
  void dispose() {
    _handoffTimer?.cancel();
    super.dispose();
  }

  void _handleChanged(double value) {
    setState(() {
      _isDragging = true;
      _dragValue = value;
    });
    widget.onScrubbing?.call(value);
  }

  void _handleChangeEnd(double value) {
    _isDragging = false;
    widget.onSeek?.call(value);
    _handoffTimer?.cancel();
    _handoffTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() => _dragValue = null);
    });
  }

  @override
  void didUpdateWidget(covariant _StandardProgressSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    final double? dragValue = _dragValue;
    if (dragValue == null || _isDragging) {
      return;
    }
    // 松手后交还控制权：外部进度追平拖动值（seek 生效），或发生换曲之类的大跳变。
    final bool caughtUp = (widget.value - dragValue).abs() <= _handoffEpsilon;
    final bool jumped = (widget.value - oldWidget.value).abs() > 0.2;
    if (caughtUp || jumped) {
      _handoffTimer?.cancel();
      _handoffTimer = null;
      _dragValue = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double displayValue = (_dragValue ?? widget.value).clamp(0.0, 1.0);
    return Slider(
      value: displayValue,
      onChanged: widget.onScrubbing == null ? null : _handleChanged,
      onChangeEnd: widget.onSeek == null ? null : _handleChangeEnd,
    );
  }
}

/// 只订阅「拖动预览进度」的已播放时间文本。
///
/// 滚动波形在拖动期间每个指针事件、抛掷期间每一帧都会上报进度。如果上游用
/// setState 承载这个值，整页（封面轮播 / 歌词 / 可视化 / Dock）都会按指针频率重建。
/// 这里把重建范围收敛到这一个 Text：进度条本身由自己的 CustomPainter repaint 驱动。
class _ScrubAwareTimeBuilder extends StatelessWidget {
  const _ScrubAwareTimeBuilder({
    required this.listenable,
    required this.duration,
    required this.fallback,
    required this.builder,
  });

  /// 拖动中的预览进度（null = 未在拖动）。为 null 时退化为普通值传递。
  final ValueListenable<double?>? listenable;
  final Duration duration;

  /// 非拖动状态下的时间（[overridePosition] 优先于引擎 position）。
  final Duration fallback;
  final Widget Function(Duration value) builder;

  @override
  Widget build(BuildContext context) {
    final listenable = this.listenable;
    if (listenable == null) {
      return builder(fallback);
    }
    return ValueListenableBuilder<double?>(
      valueListenable: listenable,
      builder: (context, scrubValue, _) {
        final int totalMs = duration.inMilliseconds;
        if (scrubValue == null || totalMs <= 0) {
          return builder(fallback);
        }
        return builder(
          Duration(milliseconds: (scrubValue * totalMs).round()),
        );
      },
    );
  }
}

class PlaybackProgressSection extends ConsumerWidget {
  final MusicFile? currentMusic;
  final double controlsScale;
  final double tLyrics;
  final bool isLandscape;
  final double buttonsRowWidth;
  final bool isTransitioning;
  final double? overrideProgress;
  final Duration? overridePosition;
  final List<double>? overrideWaveform;
  final ValueListenable<double?>? scrubProgressListenable;
  final ValueChanged<double>? onScrubbing;
  final ValueChanged<double>? onSeek;

  const PlaybackProgressSection({
    super.key,
    required this.currentMusic,
    required this.controlsScale,
    required this.tLyrics,
    required this.isLandscape,
    required this.buttonsRowWidth,
    this.isTransitioning = false,
    this.overrideProgress,
    this.overridePosition,
    this.overrideWaveform,
    this.scrubProgressListenable,
    this.onScrubbing,
    this.onSeek,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(audioProgressProvider);
    final position = ref.watch(audioPositionProvider);
    final duration = ref.watch(audioDurationProvider);
    final isPlaying = ref.watch(audioIsPlayingProvider);
    final progressBarStyle = ref.watch(effectiveProgressBarStyleProvider);
    final isWaveformEnabled = progressBarStyle != ProgressBarStyle.standard;
    final isScrollingWaveform = progressBarStyle == ProgressBarStyle.scrollingWaveform;
    final isFullWaveform = progressBarStyle == ProgressBarStyle.fullWaveform;
    final isInlineInfo = isLandscape || isFullWaveform || !isWaveformEnabled;
    final currentThemeColorsMap = ref.watch(audioCurrentThemeColorsMapProvider);
    final controlIconColor =
        currentThemeColorsMap['darkVibrant'] ??
        currentThemeColorsMap['darkMuted'] ??
        Colors.black;

    final waveform = overrideWaveform ?? currentMusic?.waveform ?? const [];
    final displayProgress = overrideProgress ?? progress.clamp(0.0, 1.0);

    const double horizontalPadding = 0.0;

    Widget buildStandardSlider(
      BuildContext context,
      double displayProgress,
      double controlsScale, {
      bool noPadding = false,
    }) {
      final double pad = noPadding
          ? horizontalPadding
          : PlaybackHeroCardUiTuning.waveformStandardHorizontalPadding;

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: pad),
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4 * controlsScale,
            trackShape: const ZeroPaddingTrackShape(),
            thumbShape: RoundSliderThumbShape(
              enabledThumbRadius: 7 * controlsScale,
            ),
            overlayShape: RoundSliderOverlayShape(
              overlayRadius: 16 * controlsScale,
            ),
            activeTrackColor: Colors.white,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
            thumbColor: Colors.white,
            overlayColor: Colors.white.withValues(alpha: 0.1),
          ),
          child: _StandardProgressSlider(
            value: displayProgress.clamp(0.0, 1.0),
            onScrubbing: onScrubbing,
            onSeek: onSeek,
          ),
        ),
      );
    }

    return SizedBox(
      width: buttonsRowWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Builder(
            builder: (context) {
              if (isWaveformEnabled) {
                return Builder(
                  builder: (context) {
                    final size = MediaQuery.sizeOf(context);
                    final settings = ref.watch(settingsServiceProvider);
                    final isMinimized = ref.watch(isWindowMinimizedProvider);
                    final bool isSmallWindow =
                        PlaybackPageUiTuning.isSmallWindow(
                          size,
                          isWaveformEnabled: isWaveformEnabled,
                          isSmallWindowMode: settings.isSmallWindowMode,
                        );
                    final double overflowScale = (isLandscape || isFullWaveform)
                        ? 1.0
                        : (isSmallWindow
                              ? 1.0
                              : PlaybackHeroCardUiTuning
                                    .portraitWaveformOverflowScale);

                    final widget = Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: WaveformProgressBar(
                        waveform: waveform,
                        progress: displayProgress,
                        duration: duration,
                        isPlaying: isPlaying,
                        onScrubbing: onScrubbing ?? (_) {},
                        onSeek: onSeek ?? (_) {},
                        isWindowMinimized: isMinimized,
                        isTransitioning: isTransitioning,
                        isScrolling: isScrollingWaveform,
                        height:
                            (isLandscape
                                ? PlaybackHeroCardUiTuning
                                      .waveformLandscapeHeight
                                : PlaybackHeroCardUiTuning
                                      .waveformStaticPortraitHeight) *
                            controlsScale,
                        barWidth: isScrollingWaveform
                            ? (isLandscape
                                    ? PlaybackHeroCardUiTuning
                                          .waveformBarWidthLandscape
                                    : PlaybackHeroCardUiTuning
                                          .waveformBarWidth) /
                                overflowScale
                            : null,
                        barGap: isScrollingWaveform
                            ? (isLandscape
                                    ? PlaybackHeroCardUiTuning
                                          .waveformBarGapLandscape
                                    : PlaybackHeroCardUiTuning
                                          .waveformBarGap) /
                                overflowScale
                            : null,
                      ),
                    );

                    if (!isLandscape && isScrollingWaveform) {
                      return Transform.scale(
                        scaleX: overflowScale,
                        child: widget,
                      );
                    }
                    return widget;
                  },
                );
              }
              return buildStandardSlider(
                context,
                displayProgress,
                controlsScale,
                noPadding: true,
              );
            },
          ),
          SizedBox(
            height:
                (isLandscape ? PlaybackHeroCardUiTuning.controlsTimeGap : 8.0) *
                controlsScale,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: horizontalPadding,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ScrubAwareTimeBuilder(
                  listenable: scrubProgressListenable,
                  duration: duration,
                  fallback: overridePosition ?? position,
                  builder: (elapsed) => isInlineInfo
                      ? Text(
                          formatDuration(elapsed),
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: math.max(
                              PlaybackHeroCardUiTuning.minProgressTimeFontSize,
                              12 * controlsScale,
                            ),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(100),
                            boxShadow: PlaybackHeroCardUiTuning
                                .waveformOverlayTimeCapsuleShadow(controlsScale),
                          ),
                          child: Text(
                            formatDuration(elapsed),
                            style: TextStyle(
                              color: controlIconColor,
                              fontSize: math.max(
                                PlaybackHeroCardUiTuning
                                    .minProgressTimeFontSize,
                                11 * controlsScale,
                              ),
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                ),
                if (isInlineInfo)
                  Text(
                    formatDuration(duration),
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: math.max(
                        PlaybackHeroCardUiTuning.minProgressTimeFontSize,
                        12 * controlsScale,
                      ),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(100),
                      boxShadow: PlaybackHeroCardUiTuning.waveformOverlayTimeCapsuleShadow(
                        controlsScale,
                      ),
                    ),
                    child: Text(
                      formatDuration(duration),
                      style: TextStyle(
                        color: controlIconColor,
                        fontSize: math.max(
                          PlaybackHeroCardUiTuning.minProgressTimeFontSize,
                          11 * controlsScale,
                        ),
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PlaybackAudioInfoLabel extends ConsumerWidget {
  final double controlsScale;
  final bool isLandscape;
  final double tLyrics;
  final AlignmentGeometry? alignment;
  final double? width;

  const PlaybackAudioInfoLabel({
    super.key,
    required this.controlsScale,
    this.isLandscape = false,
    this.tLyrics = 0.0,
    this.alignment,
    this.width,
  });

  Widget _buildUsbExclusiveBadge(
    BuildContext context,
    AppLocalizations l10n,
    double fontSize,
  ) {
    final badgeFontSize = (fontSize * 0.92).clamp(8.5, 10.5);
    final badgeIconSize = (badgeFontSize + 1.5).clamp(10.0, 12.5);
    const badgeBg = Color(0xD9261C0A);
    const badgeBorder = Color(0xCCF59E0B);
    const badgeFg = Color(0xFFFCD34D);

    return AppTooltip(
      message: l10n.androidUsbExclusiveBadgeTooltip,
      child: GestureDetector(
        key: const ValueKey<String>('playback_usb_exclusive_badge'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const SettingsPage(
                initialSection: SettingsSection.audio,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(4.5),
            border: Border.all(
              color: badgeBorder,
              width: 0.85,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                AppIcons.pick(AppIcons.waveform, Icons.graphic_eq_rounded),
                size: badgeIconSize,
                color: badgeFg,
              ),
              const SizedBox(width: 2.5),
              Text(
                l10n.exclusiveModeTitle,
                maxLines: 1,
                overflow: TextOverflow.visible,
                style: TextStyle(
                  fontSize: badgeFontSize,
                  fontWeight: FontWeight.w600,
                  color: badgeFg,
                  height: 1.05,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showAudioInfo = ref.watch(
      settingsServiceProvider.select((s) => s.showPlaybackAudioInfo),
    );
    final showUsbExclusiveBadge = ref.watch(
      showAndroidUsbExclusiveBadgeProvider,
    );
    if (!showAudioInfo && !showUsbExclusiveBadge) {
      return const SizedBox.shrink();
    }

    final details = showAudioInfo ? ref.watch(currentAudioDetailsProvider) : null;
    final text = showAudioInfo ? formatAudioSpec(details) : '';

    final Alignment effectiveAlignment =
        (alignment as Alignment?) ?? Alignment.center;

    const double horizontalPad = 8.0;

    final double fontSize = isLandscape
        ? math.max(
            PlaybackHeroCardUiTuning.minProgressTimeFontSize,
            12 * controlsScale,
          )
        : math.max(
            9.0,
            10.0 * controlsScale,
          );

    final l10n = AppLocalizations.of(context);
    final Widget? badgeWidget = (showUsbExclusiveBadge && l10n != null)
        ? FittedBox(
            fit: BoxFit.scaleDown,
            child: _buildUsbExclusiveBadge(context, l10n, fontSize),
          )
        : null;

    Widget inner;
    if (showAudioInfo && text.isNotEmpty) {
      final specText = Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white70,
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
      );
      inner = badgeWidget != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                badgeWidget,
                const SizedBox(width: 6),
                Flexible(child: specText),
              ],
            )
          : specText;
    } else if (badgeWidget != null) {
      inner = badgeWidget;
    } else {
      inner = const SizedBox.shrink();
    }

    Widget content = SizedBox(
      height: PlaybackHeroCardUiTuning.audioInfoHeight * controlsScale,
      child: Align(
        alignment: effectiveAlignment,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPad),
          child: inner,
        ),
      ),
    );

    if (width != null) {
      content = SizedBox(
        width: width,
        child: content,
      );
    }

    return content;
  }
}

class PlaybackOverlayProgressTimeLayer extends ConsumerWidget {
  final MusicFile? currentMusic;
  final double controlsScale;
  final double totalWidth;
  final double? overrideProgress;
  final Duration? overridePosition;
  final List<double>? overrideWaveform;
  final ValueListenable<double?>? scrubProgressListenable;
  final ValueChanged<double>? onScrubbing;
  final ValueChanged<double>? onSeek;
  final bool isLandscape;
  final bool isTransitioning;
  final double? playButtonRowWidth;

  const PlaybackOverlayProgressTimeLayer({
    super.key,
    required this.currentMusic,
    required this.controlsScale,
    required this.totalWidth,
    required this.isLandscape,
    this.isTransitioning = false,
    this.overrideProgress,
    this.overridePosition,
    this.overrideWaveform,
    this.scrubProgressListenable,
    this.onScrubbing,
    this.onSeek,
    this.playButtonRowWidth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(audioProgressProvider);
    final position = ref.watch(audioPositionProvider);
    final duration = ref.watch(audioDurationProvider);
    final isPlaying = ref.watch(audioIsPlayingProvider);
    final progressBarStyle = ref.watch(effectiveProgressBarStyleProvider);
    final isScrollingWaveform = progressBarStyle == ProgressBarStyle.scrollingWaveform;
    final isFullWaveform = progressBarStyle == ProgressBarStyle.fullWaveform;
    final waveform = overrideWaveform ?? currentMusic?.waveform ?? const [];
    final displayProgress = overrideProgress ?? progress.clamp(0.0, 1.0);
    final currentThemeColorsMap = ref.watch(audioCurrentThemeColorsMapProvider);
    final controlIconColor =
        currentThemeColorsMap['darkVibrant'] ??
        currentThemeColorsMap['darkMuted'] ??
        Colors.black;

    return Stack(
      alignment: Alignment.center,
      children: [
        Builder(
          builder: (context) {
            final size = MediaQuery.sizeOf(context);
            final settings = ref.watch(settingsServiceProvider);
            final isMinimized = ref.watch(isWindowMinimizedProvider);
            final bool isSmallWindow = PlaybackPageUiTuning.isSmallWindow(
              size,
              isWaveformEnabled: true,
              isSmallWindowMode: settings.isSmallWindowMode,
            );
            final double overflowScale = (isSmallWindow || isFullWaveform)
                ? 1.0
                : PlaybackHeroCardUiTuning.portraitWaveformOverflowScale;

            final waveWidget = SizedBox(
              width: totalWidth,
              child: WaveformProgressBar(
                waveform: waveform,
                progress: displayProgress,
                duration: duration,
                isPlaying: isPlaying,
                onScrubbing: onScrubbing ?? (_) {},
                onSeek: onSeek ?? (_) {},
                isWindowMinimized: isMinimized,
                isTransitioning: isTransitioning,
                isScrolling: isScrollingWaveform,
                height:
                    PlaybackHeroCardUiTuning.waveformOverlayHeight *
                    controlsScale,
                barWidth: isScrollingWaveform
                    ? (isLandscape
                            ? PlaybackHeroCardUiTuning
                                  .waveformBarWidthLandscape
                            : PlaybackHeroCardUiTuning.waveformBarWidth) /
                        overflowScale
                    : null,
                barGap: isScrollingWaveform
                    ? (isLandscape
                            ? PlaybackHeroCardUiTuning
                                  .waveformBarGapLandscape
                            : PlaybackHeroCardUiTuning.waveformBarGap) /
                        overflowScale
                    : null,
              ),
            );

            if (isScrollingWaveform && overflowScale != 1.0) {
              return Transform.scale(
                scaleX: overflowScale,
                child: waveWidget,
              );
            }
            return waveWidget;
          },
        ),
        Builder(
          builder: (context) {
            final double mainControlsOverflowOffset = 12.0 * controlsScale;
            final double buttonRowActualWidth =
                (playButtonRowWidth ?? totalWidth) +
                mainControlsOverflowOffset * 2;

            return SizedBox(
              width: buttonRowActualWidth,
              height:
                  PlaybackHeroCardUiTuning.waveformOverlayHeight *
                  controlsScale,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    bottom: PlaybackHeroCardUiTuning.waveformOverlayTimeBottom,
                    child: _ScrubAwareTimeBuilder(
                      listenable: scrubProgressListenable,
                      duration: duration,
                      fallback: overridePosition ?? position,
                      builder: (elapsed) => (isLandscape || isFullWaveform)
                          ? Text(
                              formatDuration(elapsed),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: math.max(
                                  PlaybackHeroCardUiTuning
                                      .minProgressTimeFontSize,
                                  12 * controlsScale,
                                ),
                                fontWeight: FontWeight.bold,
                                shadows: const [
                                  Shadow(color: Colors.black45, blurRadius: 4),
                                ],
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(100),
                                boxShadow: PlaybackHeroCardUiTuning
                                    .waveformOverlayTimeCapsuleShadow(
                                      controlsScale,
                                    ),
                              ),
                              child: Text(
                                formatDuration(elapsed),
                                style: TextStyle(
                                  color: controlIconColor,
                                  fontSize: math.max(
                                    PlaybackHeroCardUiTuning
                                        .minProgressTimeFontSize,
                                    11 * controlsScale,
                                  ),
                                  fontWeight: FontWeight.bold,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: PlaybackHeroCardUiTuning.waveformOverlayTimeBottom,
                    child: (isLandscape || isFullWaveform)
                        ? Text(
                            formatDuration(duration),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: math.max(
                                PlaybackHeroCardUiTuning
                                    .minProgressTimeFontSize,
                                12 * controlsScale,
                              ),
                              fontWeight: FontWeight.bold,
                              shadows: const [
                                Shadow(color: Colors.black45, blurRadius: 4),
                              ],
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(100),
                              boxShadow: PlaybackHeroCardUiTuning.waveformOverlayTimeCapsuleShadow(
                                controlsScale,
                              ),
                            ),
                            child: Text(
                              formatDuration(duration),
                              style: TextStyle(
                                color: controlIconColor,
                                fontSize: math.max(
                                  PlaybackHeroCardUiTuning
                                      .minProgressTimeFontSize,
                                  11 * controlsScale,
                                ),
                                fontWeight: FontWeight.bold,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class MiniPlayerProgressInfo extends ConsumerStatefulWidget {
  final MusicFile? currentMusic;
  final double progress;
  final VoidCallback? onMiniTap;
  final ValueChanged<double>? onScrubbing;
  final ValueChanged<double>? onSeek;

  const MiniPlayerProgressInfo({
    super.key,
    required this.currentMusic,
    required this.progress,
    this.onMiniTap,
    this.onScrubbing,
    this.onSeek,
  });

  @override
  ConsumerState<MiniPlayerProgressInfo> createState() =>
      _MiniPlayerProgressInfoState();
}

class _MiniPlayerProgressInfoState
    extends ConsumerState<MiniPlayerProgressInfo> {
  bool _isHovering = false;
  bool _isDragging = false;
  double? _dragValue;

  bool get _isActive => _isHovering || _isDragging;

  void _onDragStart(DragStartDetails details) {
    setState(() {
      _isDragging = true;
      _dragValue = widget.progress;
    });
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    if (box == null || box.size.width <= 0) return;
    final double localX = details.localPosition.dx;
    final double newProgress = (localX / box.size.width).clamp(0.0, 1.0);
    setState(() {
      _dragValue = newProgress;
    });
    widget.onScrubbing?.call(newProgress);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    if (box == null || box.size.width <= 0) return;
    final double localX = details.localPosition.dx;
    final double newProgress = (localX / box.size.width).clamp(0.0, 1.0);
    setState(() {
      _dragValue = newProgress;
    });
    widget.onScrubbing?.call(newProgress);
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    final finalProgress = _dragValue ?? widget.progress;
    setState(() {
      _isDragging = false;
      _dragValue = null;
    });
    widget.onSeek?.call(finalProgress);
  }

  void _onDragCancel() {
    if (!_isDragging) return;
    setState(() {
      _isDragging = false;
      _dragValue = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final position = ref.watch(audioPositionProvider);
    final duration = ref.watch(audioDurationProvider);
    final currentMusic = widget.currentMusic;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final displayProgress = _isDragging
        ? (_dragValue ?? widget.progress)
        : widget.progress;
    final displayPosition = _isDragging
        ? Duration(
            milliseconds:
                (duration.inMilliseconds * (_dragValue ?? widget.progress))
                    .toInt(),
          )
        : position;

    final subtitle = [
      if (currentMusic?.artist != null && currentMusic!.artist!.isNotEmpty)
        currentMusic.artist,
      if (currentMusic?.album != null && currentMusic!.album!.isNotEmpty)
        currentMusic.album,
    ].join(' - ');

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onMiniTap == null
                  ? null
                  : () {
                      ref
                          .read(playbackCoverFlightControllerProvider)
                          .captureOriginFromContext(context);
                      widget.onMiniTap!();
                    },
              child: SizedBox(
                height: 36,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 200),
                        tween: Tween<double>(begin: 0, end: _isActive ? 5.0 : 0.0),
                        builder: (context, blur, child) {
                          return ImageFiltered(
                            imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 200),
                              opacity: _isActive ? 0.3 : 1.0,
                              child: child,
                            ),
                          );
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const MiniArtwork(),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SizedBox(
                                height: 36,
                                child: Column(
                                  mainAxisAlignment: subtitle.isNotEmpty
                                      ? MainAxisAlignment.spaceBetween
                                      : MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      currentMusic?.displayName ??
                                          AppLocalizations.of(context)!.notSelected,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall!
                                          .copyWith(
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black87,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.bold,
                                            height: 1.15,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (subtitle.isNotEmpty)
                                      Text(
                                        subtitle,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall!
                                            .copyWith(
                                              color: (isDark
                                                      ? Colors.white
                                                      : Colors.black87)
                                                  .withValues(alpha: 0.65),
                                              fontSize: 11.5,
                                              height: 1.15,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: _isActive ? 1.0 : 0.0,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  formatDuration(displayPosition),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall!
                                      .copyWith(
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                ),
                                Text(
                                  formatDuration(duration),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall!
                                      .copyWith(
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) {
                final RenderBox? box =
                    context.findRenderObject() as RenderBox?;
                if (box == null || box.size.width <= 0) return;
                final double localX = details.localPosition.dx;
                final double newProgress =
                    (localX / box.size.width).clamp(0.0, 1.0);
                widget.onScrubbing?.call(newProgress);
                widget.onSeek?.call(newProgress);
              },
              onHorizontalDragStart: _onDragStart,
              onHorizontalDragUpdate: _onDragUpdate,
              onHorizontalDragEnd: _onDragEnd,
              onHorizontalDragCancel: _onDragCancel,
              child: Container(
                height: 14,
                color: Colors.transparent,
                alignment: Alignment.topCenter,
                padding: const EdgeInsets.only(top: 3),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  transform: Matrix4.translationValues(
                    0.0,
                    _isActive ? -1.0 : 0.0,
                    0.0,
                  ),
                  height: _isActive ? 6.0 : 2.5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      minHeight: _isActive ? 6.0 : 2.5,
                      value: displayProgress.clamp(0.0, 1.0),
                      backgroundColor:
                          isDark ? Colors.white24 : Colors.black12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
