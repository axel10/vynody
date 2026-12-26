import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:vynody/player/metadata/thumbnail_scheduler.dart';

/// 相邻两张缩略图依次放行的默认间隔。
const Duration kArtworkRevealStaggerInterval = Duration(milliseconds: 22);

/// 严格排队模式下，队首条目尚未就绪时的最大等待时间。
///
/// 超过该时间仍未就绪时临时跳过该条目，避免单张慢图或损坏封面阻塞整屏揭示；
/// 之后该条目一旦就绪，若仍在视口内会立即补放行淡入。
const Duration kArtworkRevealHeadTimeout = Duration(milliseconds: 140);

/// 缩略图在有序揭示队列放行后使用的统一淡入时长。
const Duration kArtworkRevealFadeDuration = Duration(milliseconds: 220);

/// 判定两个缩略图是否处于同一行的垂直容差（dp）。
const double kArtworkRevealRowTolerance = 12.0;

/// 触发高速滚动门控的瞬时速度阈值（px/s）。
const double kArtworkRevealFastScrollVelocity = 1800.0;

/// 高速滚动或大跳变（如索引跳转）后的停稳等待时间。
const Duration kArtworkRevealSettleDelay = Duration(milliseconds: 90);

/// 单个缩略图在 [ArtworkRevealCoordinator] 中的注册句柄。
class ArtworkRevealEntry {
  ArtworkRevealEntry({
    required this.resolveRectInScope,
    required this.onReveal,
    this.revealKey,
  });

  /// 返回当前条目相对于所属 [ArtworkRevealScope] 视口容器的矩形。
  ///
  /// 若组件尚未挂载或尚未完成布局，返回 `null`。
  final Rect? Function() resolveRectInScope;

  /// 当协调器按顺序放行本条目时调用（始终异步触发，不会在 build 中同步调用）。
  final VoidCallback onReveal;

  /// 可选的稳定身份标识（如封面 `diskKey`、歌曲路径、头像 URL）。
  ///
  /// 传入后，协调器会在当前作用域内记住已放行过的 key；列表/网格条目
  /// 滚出视口被回收再滚回来时，命中记录即可直接显示，不再重播淡入。
  final String? revealKey;

  bool isReady = false;
  bool isRevealed = false;
  bool _timedOutInQueue = false;
  DateTime? _waitingHeadSince;
  bool _disposed = false;
  ArtworkRevealCoordinator? _coordinator;

  /// 标记本条目的内容（首帧纹理或无封面兜底）已就绪（幂等）。
  void markReady() {
    if (_disposed || isRevealed || isReady) return;
    isReady = true;
    _coordinator?.notifyReady(this);
  }
}

/// 负责将视口内缩略图按「从上到下、从左到右」严格排队、错峰放行的协调器。
///
/// - 队首未就绪时，后续已就绪条目会等待队首（最多等待 [headReadyTimeout]）；
/// - 仅纳入与当前视口矩形相交的条目，排除 `scrollCacheExtent` 预构建但尚在屏外的条目；
/// - 高速滚动或大跳变期间暂停放行，待减速/停稳后再按当前视口重新排序揭示。
class ArtworkRevealCoordinator {
  ArtworkRevealCoordinator({
    this.staggerInterval = kArtworkRevealStaggerInterval,
    this.headReadyTimeout = kArtworkRevealHeadTimeout,
    this.fastScrollVelocityThreshold = kArtworkRevealFastScrollVelocity,
    this.settleDelay = kArtworkRevealSettleDelay,
    this.rowTolerance = kArtworkRevealRowTolerance,
    Rect? Function()? resolveScopeRect,
    RenderObject? Function()? resolveScopeRenderObject,
    DateTime Function()? now,
  })  : _resolveScopeRect = resolveScopeRect,
        _resolveScopeRenderObject = resolveScopeRenderObject,
        _now = now ?? DateTime.now;

  final Duration staggerInterval;
  final Duration headReadyTimeout;
  final double fastScrollVelocityThreshold;
  final Duration settleDelay;
  final double rowTolerance;

  final Rect? Function()? _resolveScopeRect;
  final RenderObject? Function()? _resolveScopeRenderObject;
  final DateTime Function() _now;

  final Set<ArtworkRevealEntry> _entries = <ArtworkRevealEntry>{};
  final Set<String> _revealedKeys = <String>{};

  Timer? _pumpTimer;
  Timer? _settleTimer;
  DateTime? _lastRevealAt;
  DateTime? _lastScrollUpdateAt;
  bool _isFastScrolling = false;
  bool _evaluateScheduled = false;
  bool _disposed = false;

  /// 当前是否处于高速滚动门控状态。
  bool get isFastScrolling => _isFastScrolling;

  /// 当前已注册条目数量。
  int get entryCount => _entries.length;

  /// 当前作用域内是否已经放行过 [key]。
  bool isKeyRevealed(String? key) => key != null && _revealedKeys.contains(key);

  void _markEntryRevealed(ArtworkRevealEntry entry) {
    entry.isRevealed = true;
    final key = entry.revealKey;
    if (key != null) {
      _revealedKeys.add(key);
    }
  }

  /// 计算 [childContext] 相对于所属 Scope 容器 `RenderBox` 的矩形。
  Rect? rectForContext(BuildContext childContext) {
    final scopeObject = _resolveScopeRenderObject?.call();
    if (scopeObject is! RenderBox || !scopeObject.attached || !scopeObject.hasSize) {
      return null;
    }
    final childObject = childContext.findRenderObject();
    if (childObject is! RenderBox || !childObject.attached || !childObject.hasSize) {
      return null;
    }
    try {
      final topLeft = childObject.localToGlobal(Offset.zero, ancestor: scopeObject);
      return topLeft & childObject.size;
    } catch (_) {
      return null;
    }
  }

  /// 计算 [childContext] 的动态解码优先级（数值越小优先级越高）。
  ///
  /// - 视口内条目：按行分桶 + 横向坐标递增，严格从上到下、从左到右；
  /// - 视口外条目（如 `cacheExtent` 预构建区域）：低于视口内，高于默认与后台扫描；
  /// - 未挂载/未布局条目：返回 [ThumbnailScheduler.defaultPriority]。
  double decodePriorityForContext(BuildContext childContext) {
    final scopeRect = _currentScopeRect();
    final entryRect = rectForContext(childContext);
    if (scopeRect == null || entryRect == null) {
      return ThumbnailScheduler.defaultPriority;
    }
    if (entryRect.overlaps(scopeRect)) {
      final rowBucket = (entryRect.top / rowTolerance).floor();
      return rowBucket * 10000.0 + entryRect.left;
    }
    final dist = entryRect.bottom < scopeRect.top
        ? (scopeRect.top - entryRect.bottom)
        : (entryRect.top - scopeRect.bottom);
    return 10000000.0 + dist.clamp(0.0, 1000000.0);
  }

  /// 注册一个缩略图条目。
  void register(ArtworkRevealEntry entry) {
    if (_disposed) return;
    if (isKeyRevealed(entry.revealKey)) {
      entry.isReady = true;
      entry.isRevealed = true;
      return;
    }
    entry._disposed = false;
    entry._coordinator = this;
    _entries.add(entry);
    scheduleEvaluate();
  }

  /// 注销一个缩略图条目。
  void unregister(ArtworkRevealEntry entry) {
    entry._disposed = true;
    entry._coordinator = null;
    _entries.remove(entry);
  }

  /// 通知协调器某个条目已就绪。
  ///
  /// 绝不在本方法内同步调用 [ArtworkRevealEntry.onReveal]，以免在 `frameBuilder`
  /// 等构建阶段触发 `setState() called during build`。
  void notifyReady(ArtworkRevealEntry entry) {
    if (_disposed || entry._disposed || entry.isRevealed) return;
    if (entry._timedOutInQueue) {
      if (_isFastScrolling) {
        entry._timedOutInQueue = false;
        return;
      }
      if (_isEntryInViewport(entry)) {
        scheduleMicrotask(() {
          if (_disposed || entry._disposed || entry.isRevealed || _isFastScrolling) {
            return;
          }
          if (_isEntryInViewport(entry)) {
            _markEntryRevealed(entry);
            entry.onReveal();
          }
        });
      }
      return;
    }
    scheduleEvaluate();
  }

  /// 异步调度一次视口排序与放行评估。
  void scheduleEvaluate() {
    if (_disposed || _evaluateScheduled || _isFastScrolling) return;
    _evaluateScheduled = true;
    scheduleMicrotask(() {
      _evaluateScheduled = false;
      _evaluateAndPump();
    });
  }

  /// 比较两个条目左上角坐标：「从上到下（含 [rowTolerance] 行容差）、从左到右」。
  int compareEntryPosition(Offset a, Offset b) {
    final dyDiff = a.dy - b.dy;
    if (dyDiff.abs() > rowTolerance) {
      return dyDiff < 0 ? -1 : 1;
    }
    final dxDiff = a.dx - b.dx;
    if (dxDiff == 0) return 0;
    return dxDiff < 0 ? -1 : 1;
  }

  /// 处理来自垂直滚动容器的 [ScrollNotification]。
  void handleScrollNotification(ScrollNotification notification) {
    if (_disposed) return;
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return;
    }

    if (notification is ScrollUpdateNotification) {
      final delta = (notification.scrollDelta ?? 0.0).abs();
      final currentTime = _now();
      final viewportDimension = notification.metrics.viewportDimension;
      final isLargeJump = (viewportDimension > 0 && delta > viewportDimension * 0.5) ||
          (notification.dragDetails == null && delta > 80.0);

      double velocity = 0.0;
      if (_lastScrollUpdateAt != null) {
        final elapsedMs = currentTime.difference(_lastScrollUpdateAt!).inMilliseconds;
        if (elapsedMs > 0) {
          velocity = delta * 1000.0 / elapsedMs;
        }
      }
      _lastScrollUpdateAt = currentTime;

      if (isLargeJump || velocity >= fastScrollVelocityThreshold) {
        _isFastScrolling = true;
        _pumpTimer?.cancel();
        _pumpTimer = null;
        _settleTimer?.cancel();
        _settleTimer = Timer(settleDelay, _onSettleTimer);
      } else {
        scheduleEvaluate();
      }
    } else if (notification is ScrollEndNotification) {
      _lastScrollUpdateAt = null;
      if (_isFastScrolling) {
        _settleTimer?.cancel();
        _settleTimer = Timer(const Duration(milliseconds: 16), _onSettleTimer);
      } else {
        scheduleEvaluate();
      }
    }
  }

  void _onSettleTimer() {
    _settleTimer = null;
    if (_disposed) return;
    _isFastScrolling = false;
    _evaluateAndPump();
  }

  Rect? _currentScopeRect() {
    final override = _resolveScopeRect;
    if (override != null) {
      return override();
    }
    final scopeObject = _resolveScopeRenderObject?.call();
    if (scopeObject is! RenderBox || !scopeObject.attached || !scopeObject.hasSize) {
      return null;
    }
    return Offset.zero & scopeObject.size;
  }

  bool _isEntryInViewport(ArtworkRevealEntry entry) {
    final scopeRect = _currentScopeRect();
    if (scopeRect == null) return false;
    final entryRect = entry.resolveRectInScope();
    if (entryRect == null) return false;
    return entryRect.overlaps(scopeRect);
  }

  void _schedulePumpAfter(Duration delay) {
    _pumpTimer?.cancel();
    final safeDelay = delay.isNegative ? Duration.zero : delay;
    _pumpTimer = Timer(safeDelay, () {
      _pumpTimer = null;
      _evaluateAndPump();
    });
  }

  void _evaluateAndPump() {
    if (_disposed || _isFastScrolling) return;
    final scopeRect = _currentScopeRect();
    if (scopeRect == null) return;

    final visible = <({ArtworkRevealEntry entry, Rect rect})>[];
    for (final entry in _entries) {
      if (entry._disposed || entry.isRevealed || entry._timedOutInQueue) {
        continue;
      }
      final rect = entry.resolveRectInScope();
      if (rect != null && rect.overlaps(scopeRect)) {
        visible.add((entry: entry, rect: rect));
      }
    }
    if (visible.isEmpty) {
      return;
    }

    visible.sort((a, b) => compareEntryPosition(a.rect.topLeft, b.rect.topLeft));

    final currentTime = _now();
    if (_lastRevealAt != null) {
      final elapsed = currentTime.difference(_lastRevealAt!);
      if (elapsed < staggerInterval) {
        _schedulePumpAfter(staggerInterval - elapsed);
        return;
      }
    }

    for (final item in visible) {
      final head = item.entry;
      if (head.isReady) {
        _markEntryRevealed(head);
        _lastRevealAt = currentTime;
        head.onReveal();
        final hasMore = visible.any(
          (v) =>
              !v.entry._disposed &&
              !v.entry.isRevealed &&
              !v.entry._timedOutInQueue,
        );
        if (hasMore) {
          _schedulePumpAfter(staggerInterval);
        }
        return;
      }

      head._waitingHeadSince ??= currentTime;
      final waitElapsed = currentTime.difference(head._waitingHeadSince!);
      if (waitElapsed >= headReadyTimeout) {
        head._timedOutInQueue = true;
        continue;
      }
      _schedulePumpAfter(headReadyTimeout - waitElapsed);
      return;
    }
  }

  /// 释放所有计时器并清空已注册条目。
  void dispose() {
    _disposed = true;
    _pumpTimer?.cancel();
    _pumpTimer = null;
    _settleTimer?.cancel();
    _settleTimer = null;
    for (final entry in _entries) {
      entry._disposed = true;
      entry._coordinator = null;
    }
    _entries.clear();
    _revealedKeys.clear();
  }
}

/// 为子树内的垂直滚动容器提供按「从上到下、从左到右」严格排队揭示的作用域。
class ArtworkRevealScope extends StatefulWidget {
  const ArtworkRevealScope({
    super.key,
    required this.child,
    this.staggerInterval = kArtworkRevealStaggerInterval,
    this.headReadyTimeout = kArtworkRevealHeadTimeout,
    this.fastScrollVelocityThreshold = kArtworkRevealFastScrollVelocity,
    this.settleDelay = kArtworkRevealSettleDelay,
    this.rowTolerance = kArtworkRevealRowTolerance,
    this.now,
  });

  final Widget child;
  final Duration staggerInterval;
  final Duration headReadyTimeout;
  final double fastScrollVelocityThreshold;
  final Duration settleDelay;
  final double rowTolerance;
  final DateTime Function()? now;

  /// 获取最近的 [ArtworkRevealCoordinator]；若子树外未包裹 [ArtworkRevealScope] 则返回 `null`。
  static ArtworkRevealCoordinator? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ArtworkRevealInherited>()
        ?.coordinator;
  }

  /// 让子树（如详情页 FLIP 槽位封面）绕过外层 [ArtworkRevealScope]，避免转场闪烁。
  static Widget bypass({Key? key, required Widget child}) {
    return _ArtworkRevealInherited(
      key: key,
      coordinator: null,
      child: child,
    );
  }

  @override
  State<ArtworkRevealScope> createState() => _ArtworkRevealScopeState();
}

class _ArtworkRevealScopeState extends State<ArtworkRevealScope> {
  late ArtworkRevealCoordinator _coordinator;

  @override
  void initState() {
    super.initState();
    _coordinator = _createCoordinator();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _coordinator.scheduleEvaluate();
      }
    });
  }

  ArtworkRevealCoordinator _createCoordinator() {
    return ArtworkRevealCoordinator(
      staggerInterval: widget.staggerInterval,
      headReadyTimeout: widget.headReadyTimeout,
      fastScrollVelocityThreshold: widget.fastScrollVelocityThreshold,
      settleDelay: widget.settleDelay,
      rowTolerance: widget.rowTolerance,
      resolveScopeRenderObject: () => mounted ? context.findRenderObject() : null,
      now: widget.now,
    );
  }

  @override
  void dispose() {
    _coordinator.dispose();
    super.dispose();
  }

  bool _handleScroll(ScrollNotification notification) {
    _coordinator.handleScrollNotification(notification);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _handleScroll,
      child: _ArtworkRevealInherited(
        coordinator: _coordinator,
        child: widget.child,
      ),
    );
  }
}

class _ArtworkRevealInherited extends InheritedWidget {
  const _ArtworkRevealInherited({
    super.key,
    required this.coordinator,
    required super.child,
  });

  final ArtworkRevealCoordinator? coordinator;

  @override
  bool updateShouldNotify(_ArtworkRevealInherited oldWidget) {
    return !identical(oldWidget.coordinator, coordinator);
  }
}
