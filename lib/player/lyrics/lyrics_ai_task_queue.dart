import 'dart:async';
import 'dart:collection';

/// Serial task queue for AI lyrics requests with two FIFO lanes.
///
/// Interactive playback-page actions use [enqueuePriority] so they execute
/// ahead of queued background preheat items once the currently running request
/// finishes.
class LyricsAiTaskQueue {
  final Queue<_QueuedTask> _priorityQueue = Queue<_QueuedTask>();
  final Queue<_QueuedTask> _normalQueue = Queue<_QueuedTask>();
  bool _isDraining = false;

  Future<T> enqueue<T>(Future<T> Function() task) {
    return _enqueueTo(_normalQueue, task);
  }

  Future<T> enqueuePriority<T>(Future<T> Function() task) {
    return _enqueueTo(_priorityQueue, task);
  }

  Future<T> _enqueueTo<T>(
    Queue<_QueuedTask> target,
    Future<T> Function() task,
  ) {
    final completer = Completer<T>();
    target.add(
      _QueuedTask(() async {
        try {
          final result = await task();
          if (!completer.isCompleted) {
            completer.complete(result);
          }
        } catch (error, stackTrace) {
          if (!completer.isCompleted) {
            completer.completeError(error, stackTrace);
          }
        }
      }),
    );

    if (!_isDraining) {
      unawaited(_drain());
    }

    return completer.future;
  }

  Future<void> _drain() async {
    _isDraining = true;
    try {
      while (_priorityQueue.isNotEmpty || _normalQueue.isNotEmpty) {
        final next = _priorityQueue.isNotEmpty
            ? _priorityQueue.removeFirst()
            : _normalQueue.removeFirst();
        await next.run();
      }
    } finally {
      _isDraining = false;
      if (_priorityQueue.isNotEmpty || _normalQueue.isNotEmpty) {
        unawaited(_drain());
      }
    }
  }
}

class _QueuedTask {
  const _QueuedTask(this.run);

  final Future<void> Function() run;
}
