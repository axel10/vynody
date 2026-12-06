import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'playback/playback_cover_flight.dart';

const double _kCoverFlipBackGestureWidth = 20.0;
const double _kCoverFlipMinFlingVelocity = 1.0;
const int _kCoverFlipMaxDroppedSwipePageForwardAnimationTime = 800;
const int _kCoverFlipMaxPageBackAnimationTime = 300;
const int _kCoverFlipMinFlingBackAnimationTime = 120;

/// 封面 FLIP 转场的起点快照。
///
/// 由列表/网格等源页面在推入详情页前捕获，记录源封面在全局窗口坐标系下的矩形、
/// 视觉圆角、窗口尺寸、源纹理分桶尺寸，以及控制源封面显隐的回调。
class CoverFlipOrigin {
  const CoverFlipOrigin({
    required this.tag,
    required this.rect,
    required this.borderRadius,
    required this.windowSize,
    this.sourceBucketSize,
    this.onSetSourceHidden,
  });

  /// 关联同一封面的唯一标识（如 `'album:${album.id}'`）。
  final Object tag;

  /// 源封面在全局窗口坐标系下的视觉矩形。
  final Rect rect;

  /// 源封面的视觉圆角半径（dp）。
  final double borderRadius;

  /// 捕获快照时的窗口逻辑尺寸，用于检测转场或停留期间的窗口缩放/旋转。
  final Size windowSize;

  /// 源封面所使用的缩略图解码分桶尺寸（dp），供目标页首帧直接命中同桶缓存。
  final double? sourceBucketSize;

  /// 飞行期间通知源封面隐藏/恢复的回调。
  final ValueChanged<bool>? onSetSourceHidden;

  /// 控制源封面在飞行期间的显隐状态。
  void setSourceHidden(bool hidden) {
    onSetSourceHidden?.call(hidden);
  }
}

class _CoverFlipSourceEntry {
  _CoverFlipSourceEntry({
    required this.tag,
    required this.contextGetter,
    required this.borderRadiusGetter,
    required this.sourceBucketSizeGetter,
    required this.enabledGetter,
    required this.setHidden,
    required this.lastInteractionSeqGetter,
  });

  Object tag;
  final BuildContext? Function() contextGetter;
  final double Function() borderRadiusGetter;
  final double? Function() sourceBucketSizeGetter;
  final bool Function() enabledGetter;
  final ValueChanged<bool> setHidden;
  final int Function() lastInteractionSeqGetter;
}

/// 维护活跃页面中已挂载封面源锚点的轻量级注册表。
class CoverFlipRegistry {
  CoverFlipRegistry._();

  static final Map<Object, List<_CoverFlipSourceEntry>> _entriesByTag =
      <Object, List<_CoverFlipSourceEntry>>{};

  static int _interactionCounter = 0;

  static int nextInteractionSeq() => ++_interactionCounter;

  static void _register(_CoverFlipSourceEntry entry) {
    final list = _entriesByTag.putIfAbsent(
      entry.tag,
      () => <_CoverFlipSourceEntry>[],
    );
    list.add(entry);
  }

  static void _unregister(_CoverFlipSourceEntry entry) {
    final list = _entriesByTag[entry.tag];
    if (list == null) return;
    list.remove(entry);
    if (list.isEmpty) {
      _entriesByTag.remove(entry.tag);
    }
  }

  static void _updateTag(_CoverFlipSourceEntry entry, Object newTag) {
    if (entry.tag == newTag) return;
    _unregister(entry);
    entry.tag = newTag;
    _register(entry);
  }

  /// 为指定 [tag] 捕获当前处于激活路由且屏幕可见的最佳源封面快照。
  static CoverFlipOrigin? captureOrigin(
    BuildContext callerContext, {
    required Object tag,
  }) {
    final entries = _entriesByTag[tag];
    if (entries == null || entries.isEmpty) return null;

    final ModalRoute<dynamic>? callerRoute = callerContext.mounted
        ? ModalRoute.of(callerContext)
        : null;

    _CoverFlipSourceEntry? bestEntry;
    Rect? bestRect;
    Size? bestWindowSize;
    int bestSeq = -1;

    for (int i = entries.length - 1; i >= 0; i--) {
      final entry = entries[i];
      if (!entry.enabledGetter()) continue;

      final ctx = entry.contextGetter();
      if (ctx == null || !ctx.mounted) continue;

      final entryRoute = ModalRoute.of(ctx);
      if (callerRoute != null &&
          entryRoute != null &&
          !identical(callerRoute, entryRoute)) {
        continue;
      }
      if (entryRoute != null && !entryRoute.isCurrent) {
        continue;
      }

      final renderObject = ctx.findRenderObject();
      if (renderObject is! RenderBox ||
          !renderObject.attached ||
          !renderObject.hasSize) {
        continue;
      }

      final localSize = renderObject.size;
      if (localSize.width <= 1.0 || localSize.height <= 1.0) continue;
      if (hasOffstageAncestor(renderObject)) continue;

      final windowSize = MediaQuery.maybeSizeOf(ctx);
      if (windowSize == null ||
          windowSize.width <= 0.0 ||
          windowSize.height <= 0.0) {
        continue;
      }

      final topLeft = renderObject.localToGlobal(Offset.zero);
      final bottomRight = renderObject.localToGlobal(
        Offset(localSize.width, localSize.height),
      );
      if (!topLeft.dx.isFinite ||
          !topLeft.dy.isFinite ||
          !bottomRight.dx.isFinite ||
          !bottomRight.dy.isFinite) {
        continue;
      }

      final rect = Rect.fromPoints(topLeft, bottomRight);
      if (rect.width <= 1.0 || rect.height <= 1.0) continue;
      if (rect.bottom <= 0.0 ||
          rect.top >= windowSize.height ||
          rect.right <= 0.0 ||
          rect.left >= windowSize.width) {
        continue;
      }

      final seq = entry.lastInteractionSeqGetter();
      if (bestEntry == null || seq > bestSeq) {
        bestEntry = entry;
        bestRect = rect;
        bestWindowSize = windowSize;
        bestSeq = seq;
      }
    }

    if (bestEntry == null || bestRect == null || bestWindowSize == null) {
      return null;
    }

    final matchedEntry = bestEntry;
    return CoverFlipOrigin(
      tag: tag,
      rect: bestRect,
      borderRadius: matchedEntry.borderRadiusGetter(),
      windowSize: bestWindowSize,
      sourceBucketSize: matchedEntry.sourceBucketSizeGetter(),
      onSetSourceHidden: matchedEntry.setHidden,
    );
  }

  /// 检测渲染节点是否位于隐藏的 `Offstage` 或非激活 `IndexedStack` 分支内。
  static bool hasOffstageAncestor(RenderObject renderObject) {
    RenderObject child = renderObject;
    RenderObject? parent = child.parent;
    while (parent != null) {
      if (parent is RenderOffstage && parent.offstage) {
        return true;
      }
      if (parent is RenderIndexedStack) {
        final int? activeIndex = parent.index;
        if (activeIndex == null) return true;
        RenderBox? current = parent.firstChild;
        int idx = 0;
        bool isActiveChild = false;
        while (current != null) {
          if (identical(current, child)) {
            isActiveChild = (idx == activeIndex);
            break;
          }
          final parentData = current.parentData;
          current = parentData is ContainerBoxParentData<RenderBox>
              ? parentData.nextSibling
              : null;
          idx++;
        }
        if (!isActiveChild) return true;
      }
      child = parent;
      parent = child.parent;
    }
    return false;
  }
}

/// 标记列表/网格中的封面作为 FLIP 转场起点，并在飞行期间无缝隐藏自身。
class CoverFlipSource extends StatefulWidget {
  const CoverFlipSource({
    super.key,
    required this.tag,
    required this.child,
    this.borderRadius = 12.0,
    this.borderRadiusGetter,
    this.sourceBucketSize,
    this.enabled = true,
  });

  final Object tag;
  final Widget child;
  final double borderRadius;
  final double Function()? borderRadiusGetter;
  final double? sourceBucketSize;
  final bool enabled;

  @override
  State<CoverFlipSource> createState() => _CoverFlipSourceState();
}

class _CoverFlipSourceState extends State<CoverFlipSource> {
  final ValueNotifier<bool> _isHiddenNotifier = ValueNotifier<bool>(false);
  int _lastInteractionSeq = 0;
  late final _CoverFlipSourceEntry _entry;

  @override
  void initState() {
    super.initState();
    _entry = _CoverFlipSourceEntry(
      tag: widget.tag,
      contextGetter: () => mounted ? context : null,
      borderRadiusGetter: () =>
          widget.borderRadiusGetter?.call() ?? widget.borderRadius,
      sourceBucketSizeGetter: () => widget.sourceBucketSize,
      enabledGetter: () => widget.enabled,
      setHidden: _setHidden,
      lastInteractionSeqGetter: () => _lastInteractionSeq,
    );
    CoverFlipRegistry._register(_entry);
  }

  @override
  void didUpdateWidget(CoverFlipSource oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tag != widget.tag) {
      CoverFlipRegistry._updateTag(_entry, widget.tag);
      if (_isHiddenNotifier.value) {
        _isHiddenNotifier.value = false;
      }
    }
    if (!widget.enabled && _isHiddenNotifier.value) {
      _isHiddenNotifier.value = false;
    }
  }

  void _setHidden(bool hidden) {
    if (!mounted) return;
    if (_isHiddenNotifier.value != hidden) {
      _isHiddenNotifier.value = hidden;
    }
  }

  @override
  void dispose() {
    CoverFlipRegistry._unregister(_entry);
    _isHiddenNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        _lastInteractionSeq = CoverFlipRegistry.nextInteractionSeq();
      },
      child: ValueListenableBuilder<bool>(
        valueListenable: _isHiddenNotifier,
        child: widget.child,
        builder: (context, hidden, child) {
          // 包装层必须常驻：隐藏/恢复若切换根 widget 类型（`child` ↔ `Opacity`），
          // Flutter 会按 runtimeType 失配把整棵子树重建 —— `SongThumbnail` 的
          // State 被销毁，封面重走「解析 → 待解析空白 → 淡入」，表现为点进详情、
          // 返回列表时那张封面闪一下（远程封面 / 会话内刚生成尚未落库的缩略图
          // 尤其明显，它们的图片来源只存在 State 里）。恒定 `Opacity` 后 hide/show
          // 只改 alpha；alpha=255 时 `RenderOpacity` 直接绘制子节点，不建图层。
          return Opacity(
            opacity: hidden ? 0.0 : 1.0,
            child: child,
          );
        },
      ),
    );
  }
}

/// 配合详情页内部 FLIP 动画使用的页面路由。
///
/// 正常推入与点击返回时不对整页施加平移或整体淡入，使目标封面能够从第一帧起由
/// [CoverFlipOrigin] 的位置直接飞入目标槽位；在支持边缘侧滑返回的平台（iOS /
/// macOS / Android）上挂载左缘水平拖拽手势，侧滑期间切换为跟手横向平移退场，
/// 并确保源封面恢复可见。
class CoverFlipPageRoute<T> extends PageRouteBuilder<T> {
  CoverFlipPageRoute({
    super.settings,
    required this.origin,
    required WidgetBuilder builder,
    super.transitionDuration = const Duration(milliseconds: 360),
    super.reverseTransitionDuration = const Duration(milliseconds: 300),
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              child,
        );

  final CoverFlipOrigin origin;

  final ValueNotifier<bool> _swipeBackInProgressNotifier =
      ValueNotifier<bool>(false);
  final ValueNotifier<bool> _secondaryParallaxEnabledNotifier =
      ValueNotifier<bool>(false);
  CoverFlipPageRoute<dynamic>? _observedNextFlipRoute;
  Route<dynamic>? _nextRoute;
  bool _isDisposed = false;

  /// 当前是否正处于边缘侧滑退场（包括松手后的回弹/滑出动画阶段）。
  bool get isSwipeBackInProgress => _swipeBackInProgressNotifier.value;

  /// 侧滑状态变化通知，供转场包装层监听。
  ValueListenable<bool> get swipeBackInProgressListenable =>
      _swipeBackInProgressNotifier;

  /// 判断给定 [route] 是否为正在执行侧滑退场的 [CoverFlipPageRoute]。
  static bool isSwipeBackInProgressOf(ModalRoute<dynamic>? route) =>
      route is CoverFlipPageRoute && route.isSwipeBackInProgress;

  void _setSwipeBackInProgress(bool value) {
    if (_isDisposed) return;
    if (_swipeBackInProgressNotifier.value != value) {
      _swipeBackInProgressNotifier.value = value;
    }
    if (value) {
      origin.setSourceHidden(false);
    }
  }

  void _syncSecondaryParallax() {
    if (_isDisposed) return;
    final bool enabled = _observedNextFlipRoute != null
        ? _observedNextFlipRoute!.isSwipeBackInProgress
        : _nextRoute is PageRoute;
    if (_secondaryParallaxEnabledNotifier.value != enabled) {
      _secondaryParallaxEnabledNotifier.value = enabled;
    }
  }

  @override
  void didChangeNext(Route<dynamic>? nextRoute) {
    super.didChangeNext(nextRoute);
    _observedNextFlipRoute?.swipeBackInProgressListenable
        .removeListener(_syncSecondaryParallax);
    _observedNextFlipRoute = null;
    _nextRoute = nextRoute;
    if (nextRoute is CoverFlipPageRoute) {
      _observedNextFlipRoute = nextRoute;
      nextRoute.swipeBackInProgressListenable
          .addListener(_syncSecondaryParallax);
    }
    _syncSecondaryParallax();
  }

  bool _supportsBackGesture(BuildContext context) {
    switch (Theme.of(context).platform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.android:
        return true;
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        return false;
    }
  }

  bool _canStartPopGesture(BuildContext context) {
    return _supportsBackGesture(context) &&
        popGestureEnabled &&
        isCurrent &&
        navigator != null &&
        !navigator!.userGestureInProgress;
  }

  _CoverFlipBackGestureController<T> _startPopGesture() {
    assert(popGestureEnabled);
    assert(navigator != null);
    assert(controller != null);
    _setSwipeBackInProgress(true);
    return _CoverFlipBackGestureController<T>(
      navigator: navigator!,
      controller: controller!,
      getIsActive: () => isActive,
      getIsCurrent: () => isCurrent,
      onFinished: () => _setSwipeBackInProgress(false),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // 包装层结构必须保持恒定，禁止按平台或侧滑状态切换根 widget 类型，
    // 否则详情页子树会在手势起止瞬间被销毁重建。
    return _CoverFlipSwipeTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      swipeBackListenable: _swipeBackInProgressNotifier,
      secondaryParallaxListenable: _secondaryParallaxEnabledNotifier,
      supportsBackGesture: _supportsBackGesture(context),
      child: _CoverFlipBackGestureDetector<T>(
        enabledCallback: () => _canStartPopGesture(context),
        onStartPopGesture: _startPopGesture,
        child: child,
      ),
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _observedNextFlipRoute?.swipeBackInProgressListenable
        .removeListener(_syncSecondaryParallax);
    _observedNextFlipRoute = null;
    _nextRoute = null;
    origin.setSourceHidden(false);
    _swipeBackInProgressNotifier.dispose();
    _secondaryParallaxEnabledNotifier.dispose();
    super.dispose();
  }
}

class _CoverFlipSwipeTransition extends StatefulWidget {
  const _CoverFlipSwipeTransition({
    required this.animation,
    required this.secondaryAnimation,
    required this.swipeBackListenable,
    required this.secondaryParallaxListenable,
    required this.supportsBackGesture,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final ValueListenable<bool> swipeBackListenable;
  final ValueListenable<bool> secondaryParallaxListenable;
  final bool supportsBackGesture;
  final Widget child;

  @override
  State<_CoverFlipSwipeTransition> createState() =>
      _CoverFlipSwipeTransitionState();
}

class _CoverFlipSwipeTransitionState extends State<_CoverFlipSwipeTransition> {
  late Listenable _listenable;

  @override
  void initState() {
    super.initState();
    _listenable = Listenable.merge([
      widget.animation,
      widget.secondaryAnimation,
      widget.swipeBackListenable,
      widget.secondaryParallaxListenable,
    ]);
  }

  @override
  void didUpdateWidget(covariant _CoverFlipSwipeTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation ||
        oldWidget.secondaryAnimation != widget.secondaryAnimation ||
        oldWidget.swipeBackListenable != widget.swipeBackListenable ||
        oldWidget.secondaryParallaxListenable !=
            widget.secondaryParallaxListenable) {
      _listenable = Listenable.merge([
        widget.animation,
        widget.secondaryAnimation,
        widget.swipeBackListenable,
        widget.secondaryParallaxListenable,
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _listenable,
      child: widget.child,
      builder: (context, child) {
        final bool isSwiping = widget.swipeBackListenable.value;
        final bool isSecondaryParallax = !isSwiping &&
            widget.supportsBackGesture &&
            widget.secondaryParallaxListenable.value;
        final double progress = widget.animation.value.clamp(0.0, 1.0);
        final double secondaryProgress =
            widget.secondaryAnimation.value.clamp(0.0, 1.0);
        final bool isRtl = Directionality.of(context) == TextDirection.rtl;
        final double primarySlideDx = isSwiping ? (1.0 - progress) : 0.0;
        final double secondarySlideDx =
            isSecondaryParallax ? (-secondaryProgress / 3.0) : 0.0;
        final double totalDx = primarySlideDx + secondarySlideDx;
        final double signedDx = isRtl ? -totalDx : totalDx;
        final double scrimAlpha =
            isSwiping ? (0.12 * progress).clamp(0.0, 0.12) : 0.0;
        final double shadowAlpha =
            isSwiping ? (0.14 * progress).clamp(0.0, 0.14) : 0.0;

        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: scrimAlpha <= 0.0
                      ? Colors.transparent
                      : Colors.black.withValues(alpha: scrimAlpha),
                ),
              ),
            ),
            FractionalTranslation(
              translation: Offset(signedDx, 0.0),
              child: DecoratedBox(
                position: DecorationPosition.background,
                decoration: shadowAlpha <= 0.0
                    ? const BoxDecoration()
                    : BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: shadowAlpha),
                            blurRadius: 18.0,
                            offset: Offset(isRtl ? 4.0 : -4.0, 0.0),
                          ),
                        ],
                      ),
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CoverFlipBackGestureDetector<T> extends StatefulWidget {
  const _CoverFlipBackGestureDetector({
    required this.enabledCallback,
    required this.onStartPopGesture,
    required this.child,
  });

  final Widget child;
  final ValueGetter<bool> enabledCallback;
  final ValueGetter<_CoverFlipBackGestureController<T>> onStartPopGesture;

  @override
  State<_CoverFlipBackGestureDetector<T>> createState() =>
      _CoverFlipBackGestureDetectorState<T>();
}

class _CoverFlipBackGestureDetectorState<T>
    extends State<_CoverFlipBackGestureDetector<T>> {
  _CoverFlipBackGestureController<T>? _backGestureController;
  late final HorizontalDragGestureRecognizer _recognizer;

  @override
  void initState() {
    super.initState();
    _recognizer = HorizontalDragGestureRecognizer(debugOwner: this)
      ..onStart = _handleDragStart
      ..onUpdate = _handleDragUpdate
      ..onEnd = _handleDragEnd
      ..onCancel = _handleDragCancel;
  }

  @override
  void dispose() {
    _recognizer.dispose();
    final controller = _backGestureController;
    _backGestureController = null;
    if (controller != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.abort();
      });
    }
    super.dispose();
  }

  void _handleDragStart(DragStartDetails details) {
    assert(mounted);
    assert(_backGestureController == null);
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    assert(mounted);
    final double? width = context.size?.width;
    if (width == null || width <= 0.0) return;
    final double delta = details.primaryDelta ?? 0.0;
    final double logicalDelta = _convertToLogical(delta / width);
    var controller = _backGestureController;
    if (controller == null) {
      if (logicalDelta <= 0.0 || !widget.enabledCallback()) return;
      controller = widget.onStartPopGesture();
      _backGestureController = controller;
    }
    controller.dragUpdate(logicalDelta);
  }

  void _handleDragEnd(DragEndDetails details) {
    assert(mounted);
    final controller = _backGestureController;
    _backGestureController = null;
    if (controller == null) return;
    final double? width = context.size?.width;
    final double velocity = (width != null && width > 0.0)
        ? details.velocity.pixelsPerSecond.dx / width
        : 0.0;
    controller.dragEnd(_convertToLogical(velocity));
  }

  void _handleDragCancel() {
    assert(mounted);
    final controller = _backGestureController;
    _backGestureController = null;
    if (controller == null) return;
    controller.dragEnd(0.0);
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (widget.enabledCallback()) {
      _recognizer.addPointer(event);
    }
  }

  double _convertToLogical(double value) {
    return switch (Directionality.of(context)) {
      TextDirection.rtl => -value,
      TextDirection.ltr => value,
    };
  }

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasDirectionality(context));
    final double dragAreaWidth = switch (Directionality.of(context)) {
      TextDirection.rtl => MediaQuery.paddingOf(context).right,
      TextDirection.ltr => MediaQuery.paddingOf(context).left,
    };
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        PositionedDirectional(
          start: 0.0,
          width: math.max(dragAreaWidth, _kCoverFlipBackGestureWidth),
          top: 0.0,
          bottom: 0.0,
          child: Listener(
            onPointerDown: _handlePointerDown,
            behavior: HitTestBehavior.translucent,
          ),
        ),
      ],
    );
  }
}

class _CoverFlipBackGestureController<T> {
  _CoverFlipBackGestureController({
    required this.navigator,
    required this.controller,
    required this.getIsActive,
    required this.getIsCurrent,
    required this.onFinished,
  }) {
    navigator.didStartUserGesture();
  }

  final AnimationController controller;
  final NavigatorState navigator;
  final ValueGetter<bool> getIsActive;
  final ValueGetter<bool> getIsCurrent;
  final VoidCallback onFinished;

  bool _finished = false;

  void _finish() {
    if (_finished) return;
    _finished = true;
    if (navigator.mounted) {
      navigator.didStopUserGesture();
    }
    onFinished();
  }

  void abort() {
    _finish();
  }

  void dragUpdate(double delta) {
    controller.value -= delta;
  }

  void dragEnd(double velocity) {
    const Curve animationCurve = Curves.fastLinearToSlowEaseIn;
    final bool isCurrent = getIsCurrent();
    final bool animateForward;

    if (!isCurrent) {
      animateForward = getIsActive();
    } else if (velocity.abs() >= _kCoverFlipMinFlingVelocity) {
      animateForward = velocity <= 0;
    } else {
      animateForward = controller.value > 0.5;
    }

    if (animateForward) {
      final int droppedPageForwardAnimationTime = math.min(
        lerpDouble(
          _kCoverFlipMaxDroppedSwipePageForwardAnimationTime,
          0,
          controller.value,
        )!
            .floor(),
        _kCoverFlipMaxPageBackAnimationTime,
      );
      controller.animateTo(
        1.0,
        duration: Duration(milliseconds: droppedPageForwardAnimationTime),
        curve: animationCurve,
      );
    } else {
      if (isCurrent) {
        navigator.pop();
      }
      if (controller.isAnimating) {
        final int distanceTime = math.min(
          lerpDouble(
            0,
            _kCoverFlipMaxDroppedSwipePageForwardAnimationTime,
            controller.value,
          )!
              .floor(),
          _kCoverFlipMaxPageBackAnimationTime,
        );
        final int droppedPageBackAnimationTime;
        if (velocity >= _kCoverFlipMinFlingVelocity && distanceTime > 0) {
          final int velocityTime = ((controller.value / velocity) * 1000)
              .round()
              .clamp(
                _kCoverFlipMinFlingBackAnimationTime,
                _kCoverFlipMaxPageBackAnimationTime,
              );
          droppedPageBackAnimationTime = math.min(distanceTime, velocityTime);
        } else {
          droppedPageBackAnimationTime = distanceTime;
        }
        controller.animateBack(
          0.0,
          duration: Duration(milliseconds: droppedPageBackAnimationTime),
          curve: animationCurve,
        );
      }
    }

    if (controller.isAnimating) {
      late AnimationStatusListener animationStatusCallback;
      animationStatusCallback = (AnimationStatus status) {
        controller.removeStatusListener(animationStatusCallback);
        _finish();
      };
      controller.addStatusListener(animationStatusCallback);
    } else {
      _finish();
    }
  }
}

/// FLIP 封面飞行的几何计算辅助方法（委托给 [PlaybackCoverFlightGeometry]）。
class CoverFlipMath {
  CoverFlipMath._();

  static ({
    Matrix4 transform,
    double localBorderRadius,
    double scale,
    Rect currentRect,
  }) computeTransform({
    required Rect startRect,
    required double startBorderRadius,
    required Rect endRect,
    required double endBorderRadius,
    required double progress,
  }) {
    return PlaybackCoverFlightGeometry.computeCoverFlightTransform(
      startRect: startRect,
      startBorderRadius: startBorderRadius,
      endRect: endRect,
      endBorderRadius: endBorderRadius,
      progress: progress,
    );
  }
}
