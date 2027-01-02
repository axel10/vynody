import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/lyrics/lyrics_ai_task_queue.dart';

void main() {
  group('LyricsAiTaskQueue', () {
    test('runs normal tasks serially in FIFO order', () async {
      final queue = LyricsAiTaskQueue();
      final events = <String>[];
      final firstGate = Completer<void>();

      final f1 = queue.enqueue(() async {
        events.add('n1-start');
        await firstGate.future;
        events.add('n1-end');
        return 1;
      });
      final f2 = queue.enqueue(() async {
        events.add('n2-start');
        events.add('n2-end');
        return 2;
      });
      final f3 = queue.enqueue(() async {
        events.add('n3-start');
        events.add('n3-end');
        return 3;
      });

      await Future<void>.delayed(Duration.zero);
      expect(events, ['n1-start']);

      firstGate.complete();
      final results = await Future.wait([f1, f2, f3]);

      expect(results, [1, 2, 3]);
      expect(events, [
        'n1-start',
        'n1-end',
        'n2-start',
        'n2-end',
        'n3-start',
        'n3-end',
      ]);
    });

    test('priority tasks jump ahead of queued normal tasks without aborting active task', () async {
      final queue = LyricsAiTaskQueue();
      final events = <String>[];
      final activeGate = Completer<void>();

      final n1 = queue.enqueue(() async {
        events.add('n1-start');
        await activeGate.future;
        events.add('n1-end');
      });
      final n2 = queue.enqueue(() async {
        events.add('n2');
      });
      final p1 = queue.enqueuePriority(() async {
        events.add('p1');
      });
      final p2 = queue.enqueuePriority(() async {
        events.add('p2');
      });

      await Future<void>.delayed(Duration.zero);
      expect(events, ['n1-start']);

      activeGate.complete();
      await Future.wait([n1, n2, p1, p2]);

      expect(events, ['n1-start', 'n1-end', 'p1', 'p2', 'n2']);
    });

    test('isolates errors so subsequent tasks continue running', () async {
      final queue = LyricsAiTaskQueue();

      final failing = queue.enqueue<String>(() async {
        throw StateError('boom');
      });
      final succeeding = queue.enqueue<String>(() async {
        return 'ok';
      });
      final priorityAfter = queue.enqueuePriority<String>(() async {
        return 'priority-ok';
      });

      await expectLater(failing, throwsStateError);
      expect(await succeeding, 'ok');
      expect(await priorityAfter, 'priority-ok');
    });
  });
}
