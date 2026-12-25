import 'dart:async';
import 'dart:io';

import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';

typedef ThumbnailCancelCallback = void Function();

/// 缩略图任务在等待调度名额期间被取消时抛出的异常。
class ThumbnailCancelledException implements Exception {
  const ThumbnailCancelledException();

  @override
  String toString() => 'ThumbnailCancelledException';
}

/// 缩略图调度任务的取消令牌（纯 Dart 实现，不依赖 Flutter）。
class ThumbnailCancellationToken {
  bool _cancelled = false;
  final List<ThumbnailCancelCallback> _listeners = <ThumbnailCancelCallback>[];

  bool get isCancelled => _cancelled;

  /// 幂等取消任务，并触发所有已注册监听者。
  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    final listeners = List<ThumbnailCancelCallback>.of(_listeners);
    _listeners.clear();
    for (final listener in listeners) {
      listener();
    }
  }

  void addListener(ThumbnailCancelCallback listener) {
    if (_cancelled) {
      listener();
      return;
    }
    _listeners.add(listener);
  }

  void removeListener(ThumbnailCancelCallback listener) {
    _listeners.remove(listener);
  }
}

/// 缩略图解析的**全局**并发闸门。
///
/// 扫描侧的 `ScannerMetadataStore.loadThumbnailForPath` 和浏览侧的
/// `ArtworkResolver.resolveForThumbnail` 跑的是同一种活。两边各自维护计数器时，
/// 实际并发是两份叠起来（2 + 3 = 5），正在播放的歌同时出现在队列窗口和专辑页时，
/// 同一首歌会被两边先后各解析一遍。名额收敛到这里之后，两侧共用同一组槽位。
///
/// 取值依据：
/// - **本地文件**：`clamp(cores ~/ 2, 2, 4)`。留一半核心给 UI 与音频线程；
///   上限压到 4 是内存约束 —— 一张 3000² 封面解码成 RGBA 约 36MB，
///   按核心数全开在移动端会顶到 OOM 阈值。
/// - **远程文件**：固定 2。SMB / WebDAV 走连接池，并发读高了自己抢带宽，
///   反而是同时变慢。
///
/// 优先级语义：数值越小优先级越高；相同优先级按入队顺序（FIFO）获取名额。
/// - 前台可见区域（由 `ArtworkRevealCoordinator` 提供）：远小于 [defaultPriority]；
/// - 未绑定作用域的普通请求：[defaultPriority]；
/// - 后台扫描请求：[backgroundPriority]。
class ThumbnailScheduler {
  ThumbnailScheduler._();

  static final ThumbnailScheduler instance = ThumbnailScheduler._();

  static const int minLocalLimit = 2;
  static const int maxLocalLimit = 4;
  static const int remoteLimit = 2;

  static const double defaultPriority = 50000000.0;
  static const double backgroundPriority = 100000000.0;

  /// 本地文件的并发上限，进程生命周期内固定。
  static final int localLimit = _computeLocalLimit();

  static int _computeLocalLimit() {
    final half = Platform.numberOfProcessors ~/ 2;
    if (half < minLocalLimit) return minLocalLimit;
    if (half > maxLocalLimit) return maxLocalLimit;
    return half;
  }

  final _SlotPool _localPool = _SlotPool(localLimit);
  final _SlotPool _remotePool = _SlotPool(remoteLimit);

  _SlotPool _poolFor(bool remote) => remote ? _remotePool : _localPool;

  /// 该路径是否走远程槽位。
  static bool isRemote(String path) => RemoteMediaResolver.isRemoteUri(path);

  /// 取得一个执行名额。必须在 `finally` 里配对调用 [release]。
  ///
  /// 若 [cancelToken] 在获得名额前被取消，则返回的 Future 会以
  /// [ThumbnailCancelledException] 结束（不占用名额，也无需调用 [release]）。
  Future<void> acquire({
    required bool remote,
    double Function()? priorityResolver,
    double priority = defaultPriority,
    ThumbnailCancellationToken? cancelToken,
  }) =>
      _poolFor(remote).acquire(
        priorityResolver: priorityResolver ?? () => priority,
        cancelToken: cancelToken,
      );

  void release({required bool remote}) => _poolFor(remote).release();

  /// 自动取还名额地执行一次缩略图解析。
  Future<T> run<T>({
    required bool remote,
    required Future<T> Function() task,
    double Function()? priorityResolver,
    double priority = defaultPriority,
    ThumbnailCancellationToken? cancelToken,
  }) async {
    await acquire(
      remote: remote,
      priorityResolver: priorityResolver,
      priority: priority,
      cancelToken: cancelToken,
    );
    try {
      return await task();
    } finally {
      release(remote: remote);
    }
  }
}

class _Waiter {
  _Waiter({
    required this.completer,
    required this.seq,
    required this.priorityResolver,
    this.cancelToken,
  });

  final Completer<void> completer;
  final int seq;
  final double Function() priorityResolver;
  final ThumbnailCancellationToken? cancelToken;
  ThumbnailCancelCallback? cancelListener;
}

/// 固定上限的优先级名额池。
///
/// 释放时从等待队列挑选 `(priorityResolver(), seq)` 字典序最小的未取消任务，
/// 将名额**直接移交**给它（`_active` 不变），避免瞬时并发超出上限。
class _SlotPool {
  _SlotPool(this.limit) : assert(limit > 0);

  final int limit;
  int _active = 0;
  int _nextSeq = 0;
  final List<_Waiter> _waiters = <_Waiter>[];

  Future<void> acquire({
    required double Function() priorityResolver,
    ThumbnailCancellationToken? cancelToken,
  }) {
    if (cancelToken != null && cancelToken.isCancelled) {
      return Future<void>.error(const ThumbnailCancelledException());
    }
    if (_active < limit) {
      _active++;
      return Future<void>.value();
    }
    final completer = Completer<void>();
    final waiter = _Waiter(
      completer: completer,
      seq: _nextSeq++,
      priorityResolver: priorityResolver,
      cancelToken: cancelToken,
    );
    if (cancelToken != null) {
      void listener() {
        _waiters.remove(waiter);
        if (!waiter.completer.isCompleted) {
          waiter.completer.completeError(const ThumbnailCancelledException());
        }
      }
      waiter.cancelListener = listener;
      cancelToken.addListener(listener);
    }
    _waiters.add(waiter);
    return completer.future;
  }

  void release() {
    while (_waiters.isNotEmpty) {
      var bestIndex = -1;
      double bestPriority = double.infinity;
      var bestSeq = 0;

      for (var i = _waiters.length - 1; i >= 0; i--) {
        final w = _waiters[i];
        if (w.completer.isCompleted || (w.cancelToken?.isCancelled ?? false)) {
          _detachCancelListener(w);
          _waiters.removeAt(i);
          if (!w.completer.isCompleted) {
            w.completer.completeError(const ThumbnailCancelledException());
          }
          continue;
        }
        final p = w.priorityResolver();
        if (bestIndex == -1 ||
            p < bestPriority ||
            (p == bestPriority && w.seq < bestSeq)) {
          bestIndex = i;
          bestPriority = p;
          bestSeq = w.seq;
        }
      }

      if (bestIndex == -1) {
        break;
      }

      final next = _waiters.removeAt(bestIndex);
      _detachCancelListener(next);
      if (!next.completer.isCompleted) {
        next.completer.complete();
        return;
      }
    }

    if (_active > 0) {
      _active--;
    }
  }

  void _detachCancelListener(_Waiter waiter) {
    final listener = waiter.cancelListener;
    if (listener != null && waiter.cancelToken != null) {
      waiter.cancelToken!.removeListener(listener);
      waiter.cancelListener = null;
    }
  }
}
