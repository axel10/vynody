import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/metadata/thumbnail_scheduler.dart';
import 'package:vynody/widgets/artwork_reveal_scope.dart';

class _RevealTestProbe extends StatefulWidget {
  const _RevealTestProbe({
    required this.id,
    required this.readyOnMount,
    required this.revealedOrder,
  });

  final int id;
  final bool readyOnMount;
  final List<int> revealedOrder;

  @override
  State<_RevealTestProbe> createState() => _RevealTestProbeState();
}

class _RevealTestProbeState extends State<_RevealTestProbe> {
  ArtworkRevealCoordinator? _coordinator;
  ArtworkRevealEntry? _entry;
  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final coordinator = ArtworkRevealScope.maybeOf(context);
    if (!identical(coordinator, _coordinator)) {
      if (_entry != null && _coordinator != null) {
        _coordinator!.unregister(_entry!);
      }
      _coordinator = coordinator;
      if (coordinator != null) {
        _entry = ArtworkRevealEntry(
          resolveRectInScope: () =>
              mounted ? coordinator.rectForContext(context) : null,
          onReveal: () {
            if (!mounted) return;
            widget.revealedOrder.add(widget.id);
            setState(() => _visible = true);
          },
        );
        coordinator.register(_entry!);
        if (widget.readyOnMount) {
          _entry!.markReady();
        }
      }
    }
  }

  @override
  void dispose() {
    if (_entry != null && _coordinator != null) {
      _coordinator!.unregister(_entry!);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: kArtworkRevealFadeDuration,
      child: ColoredBox(
        color: Colors.blue,
        child: Center(child: Text('${widget.id}')),
      ),
    );
  }
}

void main() {
  group('ArtworkRevealCoordinator', () {
    testWidgets('乱序注册与就绪时，仍按从上到下、从左到右（含行容差）放行', (tester) async {
      var now = DateTime(2026, 1, 1, 0, 0, 0);
      final revealed = <String>[];
      final coordinator = ArtworkRevealCoordinator(
        staggerInterval: const Duration(milliseconds: 22),
        headReadyTimeout: const Duration(milliseconds: 140),
        rowTolerance: 12.0,
        resolveScopeRect: () => const Rect.fromLTWH(0, 0, 400, 600),
        now: () => now,
      );
      addTearDown(coordinator.dispose);

      Future<void> advance(Duration d) async {
        now = now.add(d);
        await tester.pump(d);
      }

      ArtworkRevealEntry makeEntry(String id, Rect rect) {
        return ArtworkRevealEntry(
          resolveRectInScope: () => rect,
          onReveal: () => revealed.add(id),
        );
      }

      // 故意乱序注册；r0_a 与 r0_b 的 dy 相差 8dp（在 12dp 容差内，应视为同行）
      final r1b = makeEntry('r1_b', const Rect.fromLTWH(200, 120, 100, 100));
      final r0b = makeEntry('r0_b', const Rect.fromLTWH(200, 8, 100, 100));
      final r1a = makeEntry('r1_a', const Rect.fromLTWH(10, 125, 100, 100));
      final r0a = makeEntry('r0_a', const Rect.fromLTWH(10, 0, 100, 100));

      for (final e in [r1b, r0b, r1a, r0a]) {
        coordinator.register(e);
      }
      // 反向全部 markReady
      for (final e in [r1b, r0b, r1a, r0a]) {
        e.markReady();
      }

      await advance(Duration.zero);
      expect(revealed, ['r0_a']);

      await advance(const Duration(milliseconds: 21));
      expect(revealed, ['r0_a']);

      await advance(const Duration(milliseconds: 1));
      expect(revealed, ['r0_a', 'r0_b']);

      await advance(const Duration(milliseconds: 22));
      expect(revealed, ['r0_a', 'r0_b', 'r1_a']);

      await advance(const Duration(milliseconds: 22));
      expect(revealed, ['r0_a', 'r0_b', 'r1_a', 'r1_b']);
    });

    testWidgets('严格排队：队首未就绪时阻塞后续已就绪条目，就绪后按间隔推进', (tester) async {
      var now = DateTime(2026, 1, 1, 0, 0, 0);
      final revealed = <String>[];
      final coordinator = ArtworkRevealCoordinator(
        staggerInterval: const Duration(milliseconds: 22),
        headReadyTimeout: const Duration(milliseconds: 140),
        resolveScopeRect: () => const Rect.fromLTWH(0, 0, 400, 600),
        now: () => now,
      );
      addTearDown(coordinator.dispose);

      Future<void> advance(Duration d) async {
        now = now.add(d);
        await tester.pump(d);
      }

      final first = ArtworkRevealEntry(
        resolveRectInScope: () => const Rect.fromLTWH(0, 0, 100, 100),
        onReveal: () => revealed.add('first'),
      );
      final second = ArtworkRevealEntry(
        resolveRectInScope: () => const Rect.fromLTWH(120, 0, 100, 100),
        onReveal: () => revealed.add('second'),
      );
      final third = ArtworkRevealEntry(
        resolveRectInScope: () => const Rect.fromLTWH(240, 0, 100, 100),
        onReveal: () => revealed.add('third'),
      );

      coordinator
        ..register(first)
        ..register(second)
        ..register(third);
      second.markReady();
      third.markReady();

      await advance(Duration.zero);
      expect(revealed, isEmpty);

      await advance(const Duration(milliseconds: 80));
      expect(revealed, isEmpty);

      first.markReady();
      await advance(Duration.zero);
      expect(revealed, ['first']);

      await advance(const Duration(milliseconds: 22));
      expect(revealed, ['first', 'second']);

      await advance(const Duration(milliseconds: 22));
      expect(revealed, ['first', 'second', 'third']);
    });

    testWidgets('队首超时防卡死：超时后后续按序放行，慢队首随后就绪也能补放行', (tester) async {
      var now = DateTime(2026, 1, 1, 0, 0, 0);
      final revealed = <String>[];
      final coordinator = ArtworkRevealCoordinator(
        staggerInterval: const Duration(milliseconds: 22),
        headReadyTimeout: const Duration(milliseconds: 140),
        resolveScopeRect: () => const Rect.fromLTWH(0, 0, 400, 600),
        now: () => now,
      );
      addTearDown(coordinator.dispose);

      Future<void> advance(Duration d) async {
        now = now.add(d);
        await tester.pump(d);
      }

      final slowHead = ArtworkRevealEntry(
        resolveRectInScope: () => const Rect.fromLTWH(0, 0, 100, 100),
        onReveal: () => revealed.add('slow'),
      );
      final second = ArtworkRevealEntry(
        resolveRectInScope: () => const Rect.fromLTWH(120, 0, 100, 100),
        onReveal: () => revealed.add('second'),
      );
      final third = ArtworkRevealEntry(
        resolveRectInScope: () => const Rect.fromLTWH(240, 0, 100, 100),
        onReveal: () => revealed.add('third'),
      );

      coordinator
        ..register(slowHead)
        ..register(second)
        ..register(third);
      second.markReady();
      third.markReady();

      await advance(Duration.zero);
      expect(revealed, isEmpty);

      await advance(const Duration(milliseconds: 139));
      expect(revealed, isEmpty);

      await advance(const Duration(milliseconds: 1));
      expect(revealed, ['second']);

      await advance(const Duration(milliseconds: 22));
      expect(revealed, ['second', 'third']);

      // 慢队首稍后就绪，仍在视口内时应立即补放行（异步）
      slowHead.markReady();
      await advance(Duration.zero);
      expect(revealed, ['second', 'third', 'slow']);
    });

    testWidgets('视口裁切：视口外条目不阻塞也不放行，移入视口后再按序放行', (tester) async {
      var now = DateTime(2026, 1, 1, 0, 0, 0);
      final revealed = <String>[];
      var offscreenRect = const Rect.fromLTWH(0, 700, 100, 100);
      final coordinator = ArtworkRevealCoordinator(
        staggerInterval: const Duration(milliseconds: 22),
        headReadyTimeout: const Duration(milliseconds: 140),
        resolveScopeRect: () => const Rect.fromLTWH(0, 0, 400, 600),
        now: () => now,
      );
      addTearDown(coordinator.dispose);

      Future<void> advance(Duration d) async {
        now = now.add(d);
        await tester.pump(d);
      }

      // 位于视口上方/下方外的未就绪或已就绪条目
      final aboveUnready = ArtworkRevealEntry(
        resolveRectInScope: () => const Rect.fromLTWH(0, -150, 100, 100),
        onReveal: () => revealed.add('above'),
      );
      final inside = ArtworkRevealEntry(
        resolveRectInScope: () => const Rect.fromLTWH(0, 10, 100, 100),
        onReveal: () => revealed.add('inside'),
      );
      final belowReady = ArtworkRevealEntry(
        resolveRectInScope: () => offscreenRect,
        onReveal: () => revealed.add('below'),
      );

      coordinator
        ..register(aboveUnready)
        ..register(inside)
        ..register(belowReady);
      inside.markReady();
      belowReady.markReady();

      await advance(Duration.zero);
      expect(revealed, ['inside']);

      await advance(const Duration(milliseconds: 200));
      expect(revealed, ['inside']);

      // 滑入视口后触发评估
      offscreenRect = const Rect.fromLTWH(0, 400, 100, 100);
      coordinator.scheduleEvaluate();
      await advance(Duration.zero);
      expect(revealed, ['inside', 'below']);
    });

    testWidgets('高速滚动门控：高速更新期间暂停放行，停止或超过 settleDelay 后按序放行', (tester) async {
      var now = DateTime(2026, 1, 1, 0, 0, 0);
      final revealed = <String>[];
      final coordinator = ArtworkRevealCoordinator(
        staggerInterval: const Duration(milliseconds: 22),
        headReadyTimeout: const Duration(milliseconds: 140),
        fastScrollVelocityThreshold: 1800.0,
        settleDelay: const Duration(milliseconds: 90),
        resolveScopeRect: () => const Rect.fromLTWH(0, 0, 400, 600),
        now: () => now,
      );
      addTearDown(coordinator.dispose);

      Future<void> advance(Duration d) async {
        now = now.add(d);
        await tester.pump(d);
      }

      ScrollMetrics metrics({double pixels = 0}) => FixedScrollMetrics(
            minScrollExtent: 0,
            maxScrollExtent: 5000,
            pixels: pixels,
            viewportDimension: 600,
            axisDirection: AxisDirection.down,
            devicePixelRatio: 1.0,
          );

      await tester.pumpWidget(const SizedBox.shrink());
      final ctx = tester.element(find.byType(SizedBox));

      // 模拟无拖拽大跳变（如字母索引 jumpTo）进入高速滚动门控
      coordinator.handleScrollNotification(
        ScrollUpdateNotification(
          metrics: metrics(pixels: 1200),
          context: ctx,
          scrollDelta: 400,
        ),
      );
      expect(coordinator.isFastScrolling, isTrue);

      final a = ArtworkRevealEntry(
        resolveRectInScope: () => const Rect.fromLTWH(0, 0, 100, 100),
        onReveal: () => revealed.add('a'),
      );
      final b = ArtworkRevealEntry(
        resolveRectInScope: () => const Rect.fromLTWH(120, 0, 100, 100),
        onReveal: () => revealed.add('b'),
      );
      coordinator
        ..register(a)
        ..register(b);
      a.markReady();
      b.markReady();

      await advance(const Duration(milliseconds: 50));
      expect(revealed, isEmpty);

      // 滚动结束，短延迟后解除门控并按序放行
      coordinator.handleScrollNotification(
        ScrollEndNotification(
          metrics: metrics(pixels: 1200),
          context: ctx,
        ),
      );
      await advance(const Duration(milliseconds: 16));
      expect(coordinator.isFastScrolling, isFalse);
      expect(revealed, ['a']);

      await advance(const Duration(milliseconds: 22));
      expect(revealed, ['a', 'b']);

      // 再次触发高速滚动，验证未结束时依赖 settleDelay 自动解除
      final c = ArtworkRevealEntry(
        resolveRectInScope: () => const Rect.fromLTWH(240, 0, 100, 100),
        onReveal: () => revealed.add('c'),
      );
      coordinator.handleScrollNotification(
        ScrollUpdateNotification(
          metrics: metrics(pixels: 1800),
          context: ctx,
          scrollDelta: 350,
        ),
      );
      expect(coordinator.isFastScrolling, isTrue);
      coordinator.register(c);
      c.markReady();

      await advance(const Duration(milliseconds: 89));
      expect(revealed, ['a', 'b']);

      await advance(const Duration(milliseconds: 1));
      expect(coordinator.isFastScrolling, isFalse);
      expect(revealed, ['a', 'b', 'c']);
    });

    testWidgets('GridView 集成：同步就绪的子项按从上到下、从左到右依次显现', (tester) async {
      var now = DateTime(2026, 1, 1, 0, 0, 0);
      final revealedOrder = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 400,
              child: ArtworkRevealScope(
                staggerInterval: const Duration(milliseconds: 25),
                now: () => now,
                child: GridView.builder(
                  cacheExtent: 0,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                  ),
                  itemCount: 6,
                  itemBuilder: (context, index) => _RevealTestProbe(
                    id: index,
                    readyOnMount: true,
                    revealedOrder: revealedOrder,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // 首帧后仅放行第 0 项
      await tester.pump();
      expect(revealedOrder, [0]);

      for (var expected = 1; expected < 6; expected++) {
        now = now.add(const Duration(milliseconds: 25));
        await tester.pump(const Duration(milliseconds: 25));
        expect(
          revealedOrder,
          List<int>.generate(expected + 1, (i) => i),
        );
      }

      // 完成淡入动画避免 pending timer
      now = now.add(kArtworkRevealFadeDuration);
      await tester.pump(kArtworkRevealFadeDuration);
      expect(revealedOrder, [0, 1, 2, 3, 4, 5]);
    });

    testWidgets('ArtworkRevealScope.bypass 使子树拿不到协调器', (tester) async {
      ArtworkRevealCoordinator? insideScope;
      ArtworkRevealCoordinator? insideBypass;

      await tester.pumpWidget(
        MaterialApp(
          home: ArtworkRevealScope(
            child: Column(
              children: [
                Builder(
                  builder: (context) {
                    insideScope = ArtworkRevealScope.maybeOf(context);
                    return const SizedBox.shrink();
                  },
                ),
                ArtworkRevealScope.bypass(
                  child: Builder(
                    builder: (context) {
                      insideBypass = ArtworkRevealScope.maybeOf(context);
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(insideScope, isNotNull);
      expect(insideBypass, isNull);
    });

    testWidgets('decodePriorityForContext 视口内按从上到下从左到右递增且小于视口外与默认值', (tester) async {
      final contexts = <int, BuildContext>{};
      ArtworkRevealCoordinator? coordinator;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 150,
              child: ArtworkRevealScope(
                child: GridView.builder(
                  cacheExtent: 200,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1,
                  ),
                  itemCount: 6,
                  itemBuilder: (context, index) => Builder(
                    builder: (childContext) {
                      coordinator ??= ArtworkRevealScope.maybeOf(childContext);
                      contexts[index] = childContext;
                      return const SizedBox.expand();
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();

      final p0 = coordinator!.decodePriorityForContext(contexts[0]!);
      final p1 = coordinator!.decodePriorityForContext(contexts[1]!);
      final p2 = coordinator!.decodePriorityForContext(contexts[2]!);
      final p3 = coordinator!.decodePriorityForContext(contexts[3]!);
      final pOffscreen = coordinator!.decodePriorityForContext(contexts[4]!);

      expect(p0, lessThan(p1));
      expect(p1, lessThan(p2));
      expect(p2, lessThan(p3));
      expect(p3, lessThan(pOffscreen));
      expect(pOffscreen, lessThan(ThumbnailScheduler.defaultPriority));
    });

    testWidgets('相同 revealKey 放行注销后再次注册不再排队或重复触发 onReveal', (tester) async {
      var now = DateTime(2026, 1, 1, 0, 0, 0);
      final revealed = <String>[];
      final coordinator = ArtworkRevealCoordinator(
        staggerInterval: const Duration(milliseconds: 22),
        headReadyTimeout: const Duration(milliseconds: 140),
        resolveScopeRect: () => const Rect.fromLTWH(0, 0, 400, 600),
        now: () => now,
      );
      addTearDown(coordinator.dispose);

      final first = ArtworkRevealEntry(
        revealKey: 'album:1',
        resolveRectInScope: () => const Rect.fromLTWH(0, 0, 100, 100),
        onReveal: () => revealed.add('first'),
      );
      coordinator.register(first);
      first.markReady();

      await tester.pump();
      expect(revealed, ['first']);
      expect(coordinator.isKeyRevealed('album:1'), isTrue);

      // 模拟条目滚出视口被 dispose
      coordinator.unregister(first);

      // 模拟滚回视口创建全新 entry
      final recycled = ArtworkRevealEntry(
        revealKey: 'album:1',
        resolveRectInScope: () => const Rect.fromLTWH(0, 0, 100, 100),
        onReveal: () => revealed.add('recycled'),
      );
      coordinator.register(recycled);
      expect(recycled.isRevealed, isTrue);
      expect(recycled.isReady, isTrue);
      expect(coordinator.entryCount, 0);

      // 另一张未揭示过的新条目仍正常排队放行
      final other = ArtworkRevealEntry(
        revealKey: 'album:2',
        resolveRectInScope: () => const Rect.fromLTWH(120, 0, 100, 100),
        onReveal: () => revealed.add('other'),
      );
      coordinator.register(other);
      other.markReady();

      now = now.add(const Duration(milliseconds: 22));
      await tester.pump(const Duration(milliseconds: 22));
      expect(revealed, ['first', 'other']);
      expect(coordinator.isKeyRevealed('album:2'), isTrue);
    });
  });
}
