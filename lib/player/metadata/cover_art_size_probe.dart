import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:vynody/utils/network_client.dart';

typedef CoverArtHeadFetcher = Future<int?> Function(
  String url,
  CancelToken? cancelToken,
);

/// 通过 HTTP HEAD 请求探测远端封面原图的文件体积（字节数）。
///
/// 具备以下特性，避免标签补全列表展开大量条目时对 Cover Art Archive / archive.org 造成请求风暴：
/// - 内存正/负缓存：已成功拿到体积或明确返回 404/410 的 URL 不再重复请求；
/// - 并发限流：同时最多发出 [maxConcurrentRequests] 个 HEAD 请求；
/// - 同 URL 去重：多个卡片引用同一原图 URL 时共享单次请求；
/// - 排队可取消：等待中的条目若在发包前取消，不会占用并发槽位。
class CoverArtSizeProbe {
  CoverArtSizeProbe({
    CoverArtHeadFetcher? fetcher,
    this.maxConcurrentRequests = 4,
  }) : _fetcher = fetcher ?? _defaultHeadFetch;

  static final CoverArtSizeProbe instance = CoverArtSizeProbe();

  final CoverArtHeadFetcher _fetcher;
  final int maxConcurrentRequests;

  final Map<String, int?> _cache = {};
  final Map<String, _SharedProbeTask> _inFlight = {};
  final Queue<_QueuedProbeJob> _queue = Queue<_QueuedProbeJob>();
  int _activeCount = 0;

  /// 若已命中缓存，立即同步返回结果（`null` 表示已知无封面或无体积信息）。
  bool hasCached(String url) => _cache.containsKey(url);

  int? getCached(String url) => _cache[url];

  /// 探测 [url] 对应的文件字节数。
  ///
  /// 返回 `null` 表示目标无封面、无法获取 `Content-Length` 或请求被取消/失败。
  Future<int?> probe(String url, {CancelToken? cancelToken}) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return Future<int?>.value(null);

    if (_cache.containsKey(trimmed)) {
      return Future<int?>.value(_cache[trimmed]);
    }

    if (cancelToken?.isCancelled == true) {
      return Future<int?>.value(null);
    }

    final existing = _inFlight[trimmed];
    if (existing != null) {
      return existing.attach(cancelToken);
    }

    final task = _SharedProbeTask(url: trimmed);
    _inFlight[trimmed] = task;
    final future = task.attach(cancelToken);

    final job = _QueuedProbeJob(task: task);
    _queue.addLast(job);
    _pumpQueue();

    return future;
  }

  void _pumpQueue() {
    while (_activeCount < maxConcurrentRequests && _queue.isNotEmpty) {
      final job = _queue.removeFirst();
      final task = job.task;

      if (task.allWaitersCancelled) {
        _inFlight.remove(task.url);
        task.complete(null);
        continue;
      }

      _activeCount++;
      unawaited(_runTask(task));
    }
  }

  Future<void> _runTask(_SharedProbeTask task) async {
    int? result;
    var shouldCache = false;
    try {
      result = await _fetcher(task.url, task.requestCancelToken);
      if (!task.requestCancelToken.isCancelled) {
        shouldCache = true;
      }
    } on _CoverNotFoundException {
      result = null;
      shouldCache = true;
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 404 || statusCode == 410) {
        result = null;
        shouldCache = true;
      }
      // 取消、超时、5xx 或网络异常不写入负缓存，允许后续重试。
    } catch (_) {
      // 未知异常不写入负缓存。
    } finally {
      _activeCount--;
      if (shouldCache) {
        _cache[task.url] = result;
      }
      if (identical(_inFlight[task.url], task)) {
        _inFlight.remove(task.url);
      }
      task.complete(result);
      _pumpQueue();
    }
  }

  @visibleForTesting
  void reset() {
    _cache.clear();
    for (final task in _inFlight.values) {
      task.cancelRequest();
    }
    _inFlight.clear();
    _queue.clear();
    _activeCount = 0;
  }

  static Future<int?> _defaultHeadFetch(
    String url,
    CancelToken? cancelToken,
  ) async {
    final response = await NetworkClient.instance.head<void>(
      url,
      options: Options(
        followRedirects: true,
        maxRedirects: 5,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        validateStatus: (status) =>
            status != null && ((status >= 200 && status < 400) || status == 404 || status == 410),
      ),
      cancelToken: cancelToken,
    );

    final statusCode = response.statusCode;
    if (statusCode == 404 || statusCode == 410) {
      throw const _CoverNotFoundException();
    }

    final rawLength = response.headers.value(Headers.contentLengthHeader);
    if (rawLength == null || rawLength.trim().isEmpty) return null;
    final parsed = int.tryParse(rawLength.trim());
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }
}

class _CoverNotFoundException implements Exception {
  const _CoverNotFoundException();
}

class _QueuedProbeJob {
  _QueuedProbeJob({required this.task});

  final _SharedProbeTask task;
}

class _SharedProbeTask {
  _SharedProbeTask({required this.url});

  final String url;
  final CancelToken requestCancelToken = CancelToken();
  final List<_ProbeWaiter> _waiters = [];
  bool _completed = false;

  bool get allWaitersCancelled =>
      _waiters.isEmpty || _waiters.every((waiter) => waiter.isCancelled);

  Future<int?> attach(CancelToken? cancelToken) {
    final waiter = _ProbeWaiter(cancelToken: cancelToken);
    _waiters.add(waiter);

    if (cancelToken != null) {
      if (cancelToken.isCancelled) {
        waiter.cancel();
        _cancelRequestIfUnused();
      } else {
        unawaited(
          cancelToken.whenCancel.then((_) {
            waiter.cancel();
            _cancelRequestIfUnused();
          }),
        );
      }
    }

    return waiter.completer.future;
  }

  void _cancelRequestIfUnused() {
    if (!_completed && allWaitersCancelled && !requestCancelToken.isCancelled) {
      requestCancelToken.cancel('All cover size probe waiters cancelled');
    }
  }

  void cancelRequest() {
    if (!requestCancelToken.isCancelled) {
      requestCancelToken.cancel('Probe reset');
    }
    complete(null);
  }

  void complete(int? value) {
    if (_completed) return;
    _completed = true;
    for (final waiter in _waiters) {
      waiter.complete(value);
    }
  }
}

class _ProbeWaiter {
  _ProbeWaiter({this.cancelToken});

  final CancelToken? cancelToken;
  final Completer<int?> completer = Completer<int?>();
  bool isCancelled = false;

  void cancel() {
    if (isCancelled) return;
    isCancelled = true;
    if (!completer.isCompleted) {
      completer.complete(null);
    }
  }

  void complete(int? value) {
    if (!completer.isCompleted) {
      completer.complete(isCancelled ? null : value);
    }
  }
}
