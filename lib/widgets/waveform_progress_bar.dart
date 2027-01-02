import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oktoast/oktoast.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';

class WaveformProgressBar extends ConsumerStatefulWidget {
  final List<double> waveform;
  final double progress;
  final Duration duration;
  final bool isPlaying;
  final Function(double) onSeek;
  final Function(double) onScrubbing;
  final Color activeColor;
  final Color inactiveColor;
  final bool isScrolling;
  final double height;
  final bool showTooltip;
  final double? barWidth;
  final double? barGap;
  final bool isWindowMinimized;
  final bool isTransitioning;

  const WaveformProgressBar({
    super.key,
    required this.waveform,
    required this.progress,
    required this.duration,
    this.isPlaying = false,
    required this.onSeek,
    required this.onScrubbing,
    this.activeColor = Colors.white,
    this.inactiveColor = Colors.white24,
    this.isScrolling = true,
    this.height = 80,
    this.showTooltip = true,
    this.barWidth,
    this.barGap,
    this.isWindowMinimized = false,
    this.isTransitioning = false,
  });

  @override
  ConsumerState<WaveformProgressBar> createState() =>
      _WaveformProgressBarState();
}

class _WaveformProgressBarState extends ConsumerState<WaveformProgressBar>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  /// 鼠标悬停游标位置。用 ValueNotifier 而非 setState：桌面端指针事件可达
  /// 100~1000Hz，而它只驱动一根 2px 的游标线。
  final ValueNotifier<double?> _hoverProgressNotifier = ValueNotifier<double?>(
    null,
  );
  double _dragStartX = 0;
  double _dragStartProgress = 0;
  double _lastDragDistance = 0;

  late AnimationController _animationController;
  late AnimationController _inertiaController;
  late final CurvedAnimation _waveformCurve;
  late List<double> _animatedWaveform;
  List<double> _sourceWaveform = [];
  List<double> _targetWaveform = [];

  /// `_animatedWaveform` 的版本号。该列表被原地复用，新旧 painter 拿到的是
  /// 同一个实例，所以波形内容变化不能靠 listEquals 判断。
  int _waveformRevision = 0;
  final _WaveformPictureCache _pictureCache = _WaveformPictureCache();

  // Smooth progress states
  late final ValueNotifier<double> _smoothProgressNotifier;
  Timer? _progressTimer;

  /// 滚动波形插值的出帧周期（约 30fps）。**驱动源必须是 Timer 而不是 Ticker**：
  /// Ticker.start() 每帧 scheduleFrame，哪怕回调里一行都不执行，引擎仍会
  /// 60fps 走完整 drawFrame / compositeFrame / render(scene)。实测把发布周期
  /// 调到 1s、回调几乎全部 return，GPU 依然是十几 —— 占用与 notifier 写几次
  /// 无关，只与「有没有东西持续请求帧」有关。Timer.periodic 只在需要出帧时
  /// 请求一帧，其余时间引擎静止。背景模糊已静态化、波形已有 RepaintBoundary，
  /// 所以减占用只能从驱动源入手。要调帧率只改这里。
  static const Duration _kScrollingFrameInterval = Duration(milliseconds: 66);
  bool _isDragging = false;
  bool _isInertia = false;
  double _lastInertiaX = 0;
  double _inertiaTotalWaveformWidth = 1.0;
  Timer? _endOfSongSeekTimer;
  bool _suspendedForBackground = false;

  // Double speed fast forward states
  late final AudioService _audioService;
  bool _isDoubleSpeedLocked = false;
  bool _isDoubleSpeedActive = false;
  Offset? _longPressStartOffset;
  double _originalSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _audioService = ref.read(audioServiceProvider);
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _inertiaController = AnimationController.unbounded(vsync: this);
    _inertiaController.addListener(_onInertiaTick);
    _inertiaController.addStatusListener(_onInertiaStatusChanged);

    _waveformCurve = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutQuart,
    );

    // 必须拷贝：_updateAnimatedWaveform 原地写入，而 _getEffectiveWaveform
    // 在波形非空时返回的就是 widget.waveform 本身。
    _animatedWaveform = List<double>.of(_getEffectiveWaveform(widget.waveform));
    _targetWaveform = List.from(_animatedWaveform);
    _sourceWaveform = List.from(_animatedWaveform);

    _animationController.addListener(() {
      setState(() {
        _updateAnimatedWaveform();
      });
    });

    _smoothProgressNotifier = ValueNotifier<double>(
      widget.progress.clamp(0.0, 1.0),
    );
    _updateProgressDriver();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelEndOfSongSeekTimer();
    _waveformCurve.dispose();
    _animationController.dispose();
    _stopInertia();
    _inertiaController.dispose();
    _progressTimer?.cancel();
    _smoothProgressNotifier.dispose();
    _hoverProgressNotifier.dispose();
    _pictureCache.clear();
    if (_isDoubleSpeedActive || _isDoubleSpeedLocked) {
      final audioService = _audioService;
      final originalSpeed = _originalSpeed;
      Future<void>.microtask(() {
        try {
          unawaited(audioService.setPlaybackSpeed(originalSpeed));
        } catch (_) {}
      });
    }
    super.dispose();
  }

  /// 由 [_progressTimer] 驱动，而非 vsync Ticker。每次回调写一次 notifier，
  /// 引擎才出一帧；两次回调之间没有任何东西 scheduleFrame。
  /// delta 取固定周期：Timer 被系统节流时进度会短暂落后，由下面的 lerp 和
  /// `didUpdateWidget` 的快照 snap 拉回，不需要额外测时间戳。
  void _onProgressTimer() {
    if (!mounted) return;

    if (_isDragging || _isInertia || _endOfSongSeekTimer != null) {
      return;
    }

    if (widget.isPlaying && widget.duration.inMicroseconds > 0) {
      final double currentSpeed =
          ref.read(audioSnapshotProvider).playbackSpeed;
      final double deltaProgress =
          (_kScrollingFrameInterval.inMicroseconds * currentSpeed) /
              widget.duration.inMicroseconds;
      double newProgress = _smoothProgressNotifier.value + deltaProgress;

      // Gently nudge towards the target progress to correct any time drift
      newProgress =
          lerpDouble(newProgress, widget.progress, 0.05) ?? newProgress;

      _smoothProgressNotifier.value = newProgress.clamp(0.0, 1.0);
    } else {
      if (_smoothProgressNotifier.value != widget.progress) {
        _smoothProgressNotifier.value = widget.progress.clamp(0.0, 1.0);
      }
    }
  }

  void _updateProgressDriver() {
    // 只有滚动模式需要连续插值：柱子要随进度平移。整条模式的柱子几何
    // 完全固定（已录进 Picture），跟随引擎快照跳动即可。
    // 启动的是 Timer 而非 Ticker —— 后者会每帧 scheduleFrame，把整个播放页
    // 钉在 60fps（与 notifier 实际写几次无关）。
    if (widget.isScrolling &&
        widget.isPlaying &&
        !_isDragging &&
        !_isInertia &&
        _endOfSongSeekTimer == null &&
        !_suspendedForBackground &&
        !widget.isWindowMinimized &&
        !widget.isTransitioning) {
      _progressTimer ??= Timer.periodic(
        _kScrollingFrameInterval,
        (_) => _onProgressTimer(),
      );
    } else {
      _progressTimer?.cancel();
      _progressTimer = null;
    }
  }

  void _cancelEndOfSongSeekTimer() {
    _endOfSongSeekTimer?.cancel();
    _endOfSongSeekTimer = null;
  }

  void _scheduleEndOfSongSeek() {
    _cancelEndOfSongSeekTimer();
    _endOfSongSeekTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _endOfSongSeekTimer = null;
      widget.onSeek(1.0);
      _updateProgressDriver();
    });
  }

  void _startInertia(
    double velocityX,
    double totalWaveformWidth, {
    double dragDistance = 0.0,
  }) {
    _cancelEndOfSongSeekTimer();
    _inertiaController.stop();
    _isInertia = true;
    _isDragging = false;
    _lastInertiaX = 0.0;
    _inertiaTotalWaveformWidth = math.max(1.0, totalWaveformWidth);
    _inertiaController.value = 0.0;

    // Distinguish between short/medium-distance swipes and full long fast flings:
    // - Short to medium swipes (< 180px drag displacement or moderate velocity):
    //   strictly finishes in ~0.2s - 0.45s (never exceeding 0.5s).
    // - Long fast fling (>= 180px drag displacement + >= 1200 px/s velocity):
    //   smooth, continuous glide with ample momentum to traverse across the whole song.
    final double distFactor = ((dragDistance - 180.0) / 140.0).clamp(0.0, 1.0);
    final double speedFactor =
        ((velocityX.abs() - 1200.0) / 1600.0).clamp(0.0, 1.0);
    final double longSwipeIntensity = distFactor * speedFactor;

    final double drag;
    final double dampedVelocity;
    final Tolerance tolerance;

    if (longSwipeIntensity > 0.0) {
      // Long fast swipe: continuous glide capable of traversing the entire song
      final double intensity = math.pow(longSwipeIntensity, 1.2).toDouble();
      drag = lerpDouble(0.005, 0.065, intensity)!;
      final double dragLog = -math.log(drag);
      final double allowedTravel = _inertiaTotalWaveformWidth * 1.25;
      final double maxVelocity = allowedTravel * dragLog;
      final double rawVelocity = velocityX.abs() * (0.6 + 1.4 * intensity);
      final double clampedVel = rawVelocity.clamp(0.0, maxVelocity);
      dampedVelocity = velocityX < 0 ? -clampedVel : clampedVel;
      tolerance = const Tolerance(velocity: 18.0, distance: 0.5);
    } else {
      // Short and medium swipes: high deceleration strictly stopping in <= 0.45s (< 0.5s)
      drag = 0.0003;
      final double clampedVel = (velocityX.abs() * 0.35).clamp(0.0, 900.0);
      dampedVelocity = velocityX < 0 ? -clampedVel : clampedVel;
      tolerance = const Tolerance(velocity: 24.0, distance: 0.5);
    }

    final simulation = FrictionSimulation(
      drag,
      0.0,
      dampedVelocity,
      tolerance: tolerance,
    );

    _inertiaController.animateWith(simulation);
  }

  void _onInertiaTick() {
    if (!_isInertia) return;

    final double currentX = _inertiaController.value;
    final double deltaX = currentX - _lastInertiaX;
    _lastInertiaX = currentX;

    if (_inertiaTotalWaveformWidth <= 0) return;

    // deltaX > 0 means swiping right (waveform moves right, progress decreases)
    final double deltaProgress = -deltaX / _inertiaTotalWaveformWidth;
    final double oldProgress = _smoothProgressNotifier.value;
    final double newProgress = (oldProgress + deltaProgress).clamp(0.0, 1.0);

    _smoothProgressNotifier.value = newProgress;
    widget.onScrubbing(newProgress);

    // When inertia reaches start, stop immediately
    if (newProgress <= 0.0 && deltaProgress < 0) {
      _finishInertia();
      return;
    }

    // When inertia reaches song end, pause and delay seek to give user a chance to drag back
    if (newProgress >= 1.0 && deltaProgress > 0) {
      _stopInertia();
      _smoothProgressNotifier.value = 1.0;
      widget.onScrubbing(1.0);
      _scheduleEndOfSongSeek();
      return;
    }
  }

  void _onInertiaStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      if (_isInertia) {
        _finishInertia();
      }
    }
  }

  void _finishInertia() {
    if (!_isInertia) return;
    _isInertia = false;
    _inertiaController.stop();

    if (_smoothProgressNotifier.value >= 0.999) {
      _scheduleEndOfSongSeek();
    } else {
      widget.onSeek(_smoothProgressNotifier.value);
      _updateProgressDriver();
    }
  }

  void _stopInertia() {
    if (_isInertia) {
      _isInertia = false;
      _inertiaController.stop();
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
      if (!_suspendedForBackground) {
        _suspendedForBackground = true;
        _updateProgressDriver();
      }
    } else if (state == AppLifecycleState.resumed ||
        (isDesktop && state == AppLifecycleState.inactive)) {
      if (_suspendedForBackground) {
        _suspendedForBackground = false;
        _updateProgressDriver();
      }
    }
  }

  List<double> _getEffectiveWaveform(List<double> original) {
    if (original.isEmpty) {
      // 默认提供100个点的全0波形，使其显示为基础高度的平齐状态
      return List.filled(100, 0.0);
    }
    return original;
  }

  void _updateAnimatedWaveform() {
    if (_sourceWaveform.length != _targetWaveform.length) return;

    final double t = _waveformCurve.value;
    // 原地写入：切歌淡入期间这里每帧都会跑到，避免每秒 60 个新 List。
    for (int i = 0; i < _sourceWaveform.length; i++) {
      _animatedWaveform[i] =
          lerpDouble(_sourceWaveform[i], _targetWaveform[i], t) ?? 0.0;
    }
    _waveformRevision++;
  }

  List<double> _resizeWaveform(List<double> source, int newLength) {
    if (source.isEmpty) return List.filled(newLength, 0.0);
    if (source.length == newLength) return List.from(source);

    final List<double> result = List.filled(newLength, 0.0);
    for (int i = 0; i < newLength; i++) {
      double sourceIdx = i * (source.length - 1) / (math.max(1, newLength - 1));
      int idx1 = sourceIdx.floor();
      int idx2 = sourceIdx.ceil();
      double t = sourceIdx - idx1;
      result[i] = lerpDouble(source[idx1], source[idx2], t) ?? 0.0;
    }
    return result;
  }

  @override
  void didUpdateWidget(WaveformProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.waveform, oldWidget.waveform)) {
      _cancelEndOfSongSeekTimer();
      _stopInertia();
      _targetWaveform = _getEffectiveWaveform(widget.waveform);

      // 如果长度不一致，先将当前波形缩放到目标长度，以便进行逐点插值动画
      _sourceWaveform = _resizeWaveform(
        _animatedWaveform,
        _targetWaveform.length,
      );
      _animatedWaveform = List.from(_sourceWaveform);
      _waveformRevision++;

      _animationController.forward(from: 0);
    }

    if (oldWidget.isPlaying != widget.isPlaying) {
      _cancelEndOfSongSeekTimer();
      _stopInertia();
      _isDragging = false;
    }

    // Check if progress or play state changed
    final bool isInteracting =
        _isDragging || _isInertia || _endOfSongSeekTimer != null;
    final double diff = (widget.progress - _smoothProgressNotifier.value).abs();
    final double snapThreshold = widget.duration.inMilliseconds > 0
        ? 1000.0 / widget.duration.inMilliseconds
        : 0.01;

    // Snap immediately on large leaps (seeks/song changes) or when not playing or when transitioning ended
    if (!widget.isTransitioning &&
        (diff > snapThreshold || !widget.isPlaying || isInteracting)) {
      if (!isInteracting) {
        _smoothProgressNotifier.value = widget.progress.clamp(0.0, 1.0);
      }
    } else if (oldWidget.isTransitioning && !widget.isTransitioning) {
      if (!isInteracting) {
        _smoothProgressNotifier.value = widget.progress.clamp(0.0, 1.0);
      }
    }

    // 整条模式没有插值驱动，播放头必须在这里跟随引擎快照。上面的
    // snapThreshold 会把正常播放的小步进（约 200ms / 曲长）全部挡掉，
    // 缺了这段，分割线会永久停在换曲时的位置。
    if (!widget.isScrolling &&
        !isInteracting &&
        !widget.isTransitioning &&
        _smoothProgressNotifier.value != widget.progress) {
      _smoothProgressNotifier.value = widget.progress.clamp(0.0, 1.0);
    }

    _updateProgressDriver();
  }

  @override
  Widget build(BuildContext context) {
    final bool isLongPressEnabled = widget.isScrolling &&
        ref.watch(
          settingsServiceProvider.select(
            (s) => s.enableWaveformLongPressSeek,
          ),
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        // 缩放因子：决定波形的“宽度”
        final double step = width / math.max(1, _animatedWaveform.length);
        final double defaultBarGap = widget.isScrolling
            ? 3.0
            : math.max(1.0, math.min(3.0, step * 0.3));
        final double defaultBarWidth = widget.isScrolling
            ? 7.0
            : math.max(1.5, step - defaultBarGap);
        final double barWidth = widget.barWidth ?? defaultBarWidth;
        final double barGap = widget.barGap ?? defaultBarGap;
        final double totalBarWidth = barWidth + barGap;
        final double totalWaveformWidth =
            _animatedWaveform.length * totalBarWidth;

        // 整条模式下柱子几何与进度无关，这里按需重录成 Picture，
        // 绘制阶段就只剩 clipRect + drawPicture。
        if (!widget.isScrolling) {
          _pictureCache.refresh(
            revision: _waveformRevision,
            size: Size(width, widget.height),
            waveform: _animatedWaveform,
            barWidth: barWidth,
            barGap: barGap,
            activeColor: widget.activeColor,
            inactiveColor: widget.inactiveColor,
          );
        }

        return MouseRegion(
          onHover: (event) {
            if (widget.isScrolling) return;
            _hoverProgressNotifier.value = (event.localPosition.dx / width)
                .clamp(0.0, 1.0);
          },
          onExit: (event) {
            if (widget.isScrolling) return;
            if (_hoverProgressNotifier.value != null) {
              _hoverProgressNotifier.value = null;
            }
          },
          child: GestureDetector(
            onHorizontalDragStart: (details) {
              _cancelEndOfSongSeekTimer();
              _stopInertia();
              _isDragging = true;
              _dragStartX = details.localPosition.dx;
              _lastDragDistance = 0.0;
              _dragStartProgress = _smoothProgressNotifier.value;
              if (!widget.isScrolling) {
                final double newProgress = (details.localPosition.dx / width)
                    .clamp(0.0, 1.0);
                widget.onScrubbing(newProgress);
                _smoothProgressNotifier.value = newProgress;
                _hoverProgressNotifier.value = newProgress;
              } else {
                _smoothProgressNotifier.value =
                    _smoothProgressNotifier.value.clamp(0.0, 1.0);
              }
              _updateProgressDriver();
            },
            onHorizontalDragUpdate: (details) {
              final double deltaX = details.localPosition.dx - _dragStartX;
              _lastDragDistance = deltaX.abs();
              double newProgress;

              if (widget.isScrolling) {
                // 滚动模式下，拖动是“移动波形”
                // 移动的距离 deltaX 对应的进度变化是 deltaX / totalWaveformWidth
                // 向右拖动（deltaX > 0）意味着波形向右移，即播放进度减少
                newProgress =
                    (_dragStartProgress - (deltaX / totalWaveformWidth)).clamp(
                      0.0,
                      1.0,
                    );
              } else {
                newProgress = (details.localPosition.dx / width).clamp(
                  0.0,
                  1.0,
                );
              }

              widget.onScrubbing(newProgress);
              _smoothProgressNotifier.value = newProgress;
              if (!widget.isScrolling) {
                _hoverProgressNotifier.value = newProgress;
              }
            },
            onHorizontalDragEnd: (details) {
              final double velocityX = details.primaryVelocity ?? 0.0;
              const double minInertiaVelocity = 80.0;

              if (widget.isScrolling &&
                  velocityX.abs() >= minInertiaVelocity &&
                  totalWaveformWidth > 0) {
                _startInertia(
                  velocityX,
                  totalWaveformWidth,
                  dragDistance: _lastDragDistance,
                );
              } else {
                _isDragging = false;
                widget.onSeek(_smoothProgressNotifier.value);
                _hoverProgressNotifier.value = null;
                _updateProgressDriver();
              }
            },
            onHorizontalDragCancel: () {
              _cancelEndOfSongSeekTimer();
              _stopInertia();
              _isDragging = false;
              widget.onSeek(_smoothProgressNotifier.value);
              _hoverProgressNotifier.value = null;
              _updateProgressDriver();
            },
            onTapDown: (details) {
              final bool wasInteracting =
                  _isInertia || _endOfSongSeekTimer != null;
              _cancelEndOfSongSeekTimer();
              _stopInertia();
              if (!widget.isScrolling) {
                final double newProgress = (details.localPosition.dx / width)
                    .clamp(0.0, 1.0);
                widget.onScrubbing(newProgress);
                widget.onSeek(newProgress);
                _smoothProgressNotifier.value = newProgress;
              } else if (wasInteracting) {
                widget.onSeek(_smoothProgressNotifier.value);
                _updateProgressDriver();
              }
            },
            onLongPressStart: isLongPressEnabled
                ? (details) {
                    _cancelEndOfSongSeekTimer();
                    _stopInertia();
                    final audioService = ref.read(audioServiceProvider);
                    if (!_isDoubleSpeedLocked) {
                      _originalSpeed = ref
                          .read(audioSnapshotProvider)
                          .playbackSpeed;
                      audioService.setPlaybackSpeed(
                        ref
                            .read(settingsServiceProvider)
                            .waveformLongPressSeekSpeed,
                      );
                      setState(() {
                        _isDoubleSpeedActive = true;
                        _longPressStartOffset = details.localPosition;
                      });
                      showToast(
                        AppLocalizations.of(
                          context,
                        )!.doubleSpeedPlayingSwipeUpToLock,
                        dismissOtherToast: true,
                      );
                    } else {
                      setState(() {
                        _isDoubleSpeedActive = true;
                        _longPressStartOffset = details.localPosition;
                      });
                      showToast(
                        AppLocalizations.of(
                          context,
                        )!.doubleSpeedLockedSwipeDownToUnlock,
                        dismissOtherToast: true,
                      );
                    }
                  }
                : null,
            onLongPressMoveUpdate: isLongPressEnabled
                ? (details) {
                    if (!_isDoubleSpeedActive || _longPressStartOffset == null) {
                      return;
                    }
                    final double deltaY =
                        details.localPosition.dy - _longPressStartOffset!.dy;
                    if (!_isDoubleSpeedLocked) {
                      if (deltaY < -30) {
                        setState(() {
                          _isDoubleSpeedLocked = true;
                          _longPressStartOffset = details.localPosition;
                        });
                        showToast(
                          AppLocalizations.of(
                            context,
                          )!.doubleSpeedLockedSwipeDownToUnlock,
                          dismissOtherToast: true,
                        );
                      }
                    } else {
                      if (deltaY > 30) {
                        final audioService = ref.read(audioServiceProvider);
                        audioService.setPlaybackSpeed(_originalSpeed);
                        setState(() {
                          _isDoubleSpeedLocked = false;
                          _isDoubleSpeedActive = false;
                          _longPressStartOffset = null;
                        });
                        showToast(
                          AppLocalizations.of(context)!.doubleSpeedUnlocked,
                          dismissOtherToast: true,
                        );
                      }
                    }
                  }
                : null,
            onLongPressEnd: isLongPressEnabled
                ? (details) {
                    if (_isDoubleSpeedActive) {
                      if (!_isDoubleSpeedLocked) {
                        final audioService = ref.read(audioServiceProvider);
                        audioService.setPlaybackSpeed(_originalSpeed);
                      }
                      setState(() {
                        _isDoubleSpeedActive = false;
                        _longPressStartOffset = null;
                      });
                    }
                  }
                : null,
            onLongPressCancel: isLongPressEnabled
                ? () {
                    if (_isDoubleSpeedActive) {
                      if (!_isDoubleSpeedLocked) {
                        final audioService = ref.read(audioServiceProvider);
                        audioService.setPlaybackSpeed(_originalSpeed);
                      }
                      setState(() {
                        _isDoubleSpeedActive = false;
                        _longPressStartOffset = null;
                      });
                    }
                  }
                : null,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 波形显示区
                ClipRect(
                  child: SizedBox(
                    height: widget.height,
                    width: double.infinity,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // 波形显示
                        RepaintBoundary(
                          child: CustomPaint(
                            size: Size(width, widget.height),
                            painter: WaveformPainter(
                              waveform: _animatedWaveform,
                              progressNotifier: _smoothProgressNotifier,
                              activeColor: widget.activeColor,
                              inactiveColor: widget.inactiveColor,
                              isScrolling: widget.isScrolling,
                              barWidth: barWidth,
                              barGap: barGap,
                              waveformRevision: _waveformRevision,
                              activePicture: _pictureCache.activePicture,
                              inactivePicture: _pictureCache.inactivePicture,
                            ),
                          ),
                        ),

                        if (widget.showTooltip)
                          ValueListenableBuilder<double?>(
                            valueListenable: _hoverProgressNotifier,
                            builder: (context, hoverProgress, _) {
                              // 只重建这根 2px 游标线，不惊动整棵波形子树。
                              if (hoverProgress == null) {
                                return const SizedBox.shrink();
                              }
                              return Positioned(
                                left: hoverProgress * width,
                                top: 10,
                                bottom: 10,
                                child: Container(
                                  width: 2,
                                  color: widget.activeColor.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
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

class WaveformPainter extends CustomPainter {
  final List<double> waveform;
  final ValueListenable<double>? progressNotifier;
  final double _progress;
  final Color activeColor;
  final Color inactiveColor;
  final bool isScrolling;
  final double barWidth;
  final double barGap;
  final int waveformRevision;
  final Picture? activePicture;
  final Picture? inactivePicture;

  WaveformPainter({
    required this.waveform,
    this.progressNotifier,
    double progress = 0.0,
    required this.activeColor,
    required this.inactiveColor,
    required this.isScrolling,
    required this.barWidth,
    required this.barGap,
    this.waveformRevision = 0,
    this.activePicture,
    this.inactivePicture,
  }) : _progress = progress,
       super(repaint: progressNotifier);

  double get progress => progressNotifier?.value ?? _progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (waveform.isEmpty) return;

    final double currentProgress = progress.clamp(0.0, 1.0);
    // 播放头位置：滚动模式下恒在视口中央，整条模式下随进度移动。
    final double playheadX = isScrolling
        ? size.width / 2
        : size.width * currentProgress;

    if (!isScrolling && activePicture != null && inactivePicture != null) {
      _paintPicturePair(
        canvas,
        size,
        currentProgress,
        playheadX,
        activePicture!,
        inactivePicture!,
      );
      return;
    }

    _paintLiveBars(canvas, size, currentProgress, playheadX);
  }

  /// 几何不变（整条模式）时走这里：每帧只有 2 次 clipRect + 2 次 drawPicture，
  /// 零 Path 构建、零 RRect 分配。播放头处的分割由 clip 精确切分，不再需要
  /// 单独处理跨界柱子。
  void _paintPicturePair(
    Canvas canvas,
    Size size,
    double currentProgress,
    double playheadX,
    Picture active,
    Picture inactive,
  ) {
    if (currentProgress <= 0.0) {
      canvas.drawPicture(inactive);
      return;
    }
    if (currentProgress >= 1.0) {
      canvas.drawPicture(active);
      return;
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(playheadX, 0, size.width, size.height));
    canvas.drawPicture(inactive);
    canvas.restore();

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, playheadX, size.height));
    canvas.drawPicture(active);
    canvas.restore();
  }

  /// 几何每帧变化（滚动模式）时走这里：只遍历屏内可见的柱子，构建一条 Path。
  void _paintLiveBars(
    Canvas canvas,
    Size size,
    double currentProgress,
    double playheadX,
  ) {
    final double centerY = size.height / 2;
    final double maxBarHeight = size.height * 0.9;
    final double totalBarWidth = barWidth + barGap;

    // 计算当前进度对应的索引（浮点数，用于精确偏移）
    final double currentIdx = currentProgress * (waveform.length - 1);
    final double viewCenterX = size.width / 2;
    final double stepWidth = isScrolling
        ? totalBarWidth
        : (size.width / math.max(1, waveform.length));

    // 计算起点与终点索引，仅绘制屏幕内可见的波形条
    int startIndex = 0;
    int endIndex = waveform.length;

    if (isScrolling) {
      final double startFloat =
          currentIdx - (viewCenterX + barWidth) / stepWidth;
      startIndex = math.max(0, startFloat.floor());

      final double endFloat =
          currentIdx + (size.width - viewCenterX) / stepWidth;
      endIndex = math.min(waveform.length, endFloat.ceil() + 1);
    }

    final double barRadius = barWidth / 2;
    final Path path = Path();

    for (int i = startIndex; i < endIndex; i++) {
      final double x = isScrolling
          ? (viewCenterX + (i - currentIdx) * stepWidth)
          : (i * stepWidth + math.max(0.0, (stepWidth - barWidth) / 2));
      if (x + barWidth < 0 || x > size.width) continue;

      final double barHeight = math.max(barWidth, waveform[i] * maxBarHeight);
      final double y = centerY - barHeight / 2;

      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, barHeight),
          Radius.circular(barRadius),
        ),
      );
    }

    final activePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = activeColor;
    final inactivePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = inactiveColor;

    if (currentProgress <= 0.0) {
      canvas.drawPath(path, inactivePaint);
      return;
    }
    if (currentProgress >= 1.0) {
      canvas.drawPath(path, activePaint);
      return;
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(playheadX, 0, size.width, size.height));
    canvas.drawPath(path, inactivePaint);
    canvas.restore();

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, playheadX, size.height));
    canvas.drawPath(path, activePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant WaveformPainter oldDelegate) {
    // 进度不是重绘条件：progress 由 progressNotifier 驱动（super(repaint:)），
    // 这里读到的永远是同一时刻的值，比较恒等。
    return oldDelegate.waveformRevision != waveformRevision ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor ||
        oldDelegate.isScrolling != isScrolling ||
        oldDelegate.barWidth != barWidth ||
        oldDelegate.barGap != barGap ||
        oldDelegate.activePicture != activePicture ||
        oldDelegate.inactivePicture != inactivePicture;
  }
}

/// 整条模式（`isScrolling == false`）下，柱子的几何只与波形内容、尺寸、柱宽
/// 有关，与播放进度无关。这里把整条波形录成两张 Picture（激活色 / 未激活色，
/// 几何完全相同），每帧只做「clip 到播放头两侧 + drawPicture」，避免每帧重建
/// N 个 RRect 与两条 Path。
class _WaveformPictureCache {
  Picture? _active;
  Picture? _inactive;

  int? _revision;
  Size? _size;
  double? _barWidth;
  double? _barGap;
  Color? _activeColor;
  Color? _inactiveColor;

  Picture? get activePicture => _active;
  Picture? get inactivePicture => _inactive;

  bool _matches(
    int revision,
    Size size,
    double barWidth,
    double barGap,
    Color activeColor,
    Color inactiveColor,
  ) {
    return _active != null &&
        _inactive != null &&
        _revision == revision &&
        _size == size &&
        _barWidth == barWidth &&
        _barGap == barGap &&
        _activeColor == activeColor &&
        _inactiveColor == inactiveColor;
  }

  void refresh({
    required int revision,
    required Size size,
    required List<double> waveform,
    required double barWidth,
    required double barGap,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    if (_matches(revision, size, barWidth, barGap, activeColor, inactiveColor)) {
      return;
    }

    _release();

    final double centerY = size.height / 2;
    final double maxBarHeight = size.height * 0.9;
    final double stepWidth = size.width / math.max(1, waveform.length);
    final double barRadius = barWidth / 2;

    final Path path = Path();
    for (int i = 0; i < waveform.length; i++) {
      final double x = i * stepWidth + math.max(0.0, (stepWidth - barWidth) / 2);
      if (x + barWidth < 0 || x > size.width) continue;

      final double barHeight = math.max(barWidth, waveform[i] * maxBarHeight);
      final double y = centerY - barHeight / 2;

      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, barHeight),
          Radius.circular(barRadius),
        ),
      );
    }

    _active = _record(path, activeColor);
    _inactive = _record(path, inactiveColor);

    _revision = revision;
    _size = size;
    _barWidth = barWidth;
    _barGap = barGap;
    _activeColor = activeColor;
    _inactiveColor = inactiveColor;
  }

  Picture _record(Path path, Color color) {
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.fill
        ..color = color,
    );
    return recorder.endRecording();
  }

  void _release() {
    _active?.dispose();
    _inactive?.dispose();
    _active = null;
    _inactive = null;
  }

  void clear() {
    _release();
    _revision = null;
    _size = null;
  }
}
