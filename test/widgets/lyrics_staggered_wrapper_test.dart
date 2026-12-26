import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/widgets/lyrics_panel_views.dart';

/// 用一个只在 initState 计数的 StatefulWidget 当探针：
/// 计数增加就说明这一行的子树被重建了（行内译文淡入会跟着重播）。
class _LineProbe extends StatefulWidget {
  const _LineProbe({required this.onInit});

  final VoidCallback onInit;

  @override
  State<_LineProbe> createState() => _LineProbeState();
}

class _LineProbeState extends State<_LineProbe> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) {
    return const Text('line', textDirection: TextDirection.ltr);
  }
}

Widget _host({
  required bool enabled,
  required int scrollTriggerTime,
  required VoidCallback onProbeInit,
}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Column(
      children: <Widget>[
        StaggeredAppleLyricsScrollWrapper(
          index: 3,
          activeIndex: 2,
          scrollDelta: 40,
          scrollTriggerTime: scrollTriggerTime,
          isEnteringFocusMode: false,
          firstVisibleIndex: 0,
          isTransitioning: false,
          enabled: enabled,
          child: _LineProbe(onInit: onProbeInit),
        ),
      ],
    ),
  );
}

void main() {
  testWidgets('进出错峰窗口不重建行子树（译文淡入不会重播）', (tester) async {
    var probeInits = 0;

    await tester.pumpWidget(
      _host(enabled: true, scrollTriggerTime: 0, onProbeInit: () => probeInits++),
    );
    expect(probeInits, 1);

    // 模拟滚动让 firstVisibleIndex 越过窗口边界：enabled 翻成 false
    await tester.pumpWidget(
      _host(
        enabled: false,
        scrollTriggerTime: 0,
        onProbeInit: () => probeInits++,
      ),
    );
    expect(probeInits, 1, reason: '退出窗口不能重建行子树');

    // 再滚回来：enabled 翻回 true，并按新的滚动参数补播错峰动画
    final int trigger = DateTime.now().millisecondsSinceEpoch;
    await tester.pumpWidget(
      _host(
        enabled: true,
        scrollTriggerTime: trigger,
        onProbeInit: () => probeInits++,
      ),
    );
    expect(probeInits, 1, reason: '重新进入窗口不能重建行子树');

    // 让错峰 Timer 与 550ms 动画跑完，避免残留 Timer
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
  });

  testWidgets('enabled=false 时只透传 child，动画期间位置不偏移', (tester) async {
    await tester.pumpWidget(
      _host(
        enabled: false,
        scrollTriggerTime: DateTime.now().millisecondsSinceEpoch,
        onProbeInit: () {},
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));
    final Transform? transform = tester
        .widgetList<Transform>(find.byType(Transform))
        .cast<Transform?>()
        .firstWhere(
          (t) => t!.transform.getTranslation().y != 0,
          orElse: () => null,
        );
    expect(transform, isNull, reason: '未启用时不应产生任何位移');

    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
  });

  testWidgets('重新进入错峰窗口时，过期的 scrollTriggerTime 不会触发旧位移', (tester) async {
    final int staleTrigger =
        DateTime.now().millisecondsSinceEpoch - 2000;

    await tester.pumpWidget(
      _host(
        enabled: false,
        scrollTriggerTime: staleTrigger,
        onProbeInit: () {},
      ),
    );

    // 模拟点击歌词提前切回 isFocusMode=true 但尚未 jumpTo：enabled 翻回 true，仍携带过期时间戳
    await tester.pumpWidget(
      _host(
        enabled: true,
        scrollTriggerTime: staleTrigger,
        onProbeInit: () {},
      ),
    );

    await tester.pump(const Duration(milliseconds: 16));
    final Transform? movedTransform = tester
        .widgetList<Transform>(find.byType(Transform))
        .cast<Transform?>()
        .firstWhere(
          (t) => t!.transform.getTranslation().y != 0,
          orElse: () => null,
        );
    expect(movedTransform, isNull, reason: '过期时间戳重新启用时不应把歌词凭空向下推移');
  });

  test('进入焦点模式时由点击行及运动前方行同步带动，仅后方行轻微错峰', () {
    // 往上滚动（scrollDelta > 0）：index <= activeIndex 立即动，下方行错峰跟进
    expect(
      computeStaggeredLyricsDelayMs(
        index: 8,
        activeIndex: 10,
        scrollDelta: 300,
        isEnteringFocusMode: true,
      ),
      0,
    );
    expect(
      computeStaggeredLyricsDelayMs(
        index: 10,
        activeIndex: 10,
        scrollDelta: 300,
        isEnteringFocusMode: true,
      ),
      0,
    );
    expect(
      computeStaggeredLyricsDelayMs(
        index: 12,
        activeIndex: 10,
        scrollDelta: 300,
        isEnteringFocusMode: true,
      ),
      30,
    );
    expect(
      computeStaggeredLyricsDelayMs(
        index: 30,
        activeIndex: 10,
        scrollDelta: 300,
        isEnteringFocusMode: true,
      ),
      240,
    );

    // 往下滚动（scrollDelta < 0）：index >= activeIndex 立即动，上方行错峰跟进
    expect(
      computeStaggeredLyricsDelayMs(
        index: 10,
        activeIndex: 10,
        scrollDelta: -300,
        isEnteringFocusMode: true,
      ),
      0,
    );
    expect(
      computeStaggeredLyricsDelayMs(
        index: 13,
        activeIndex: 10,
        scrollDelta: -300,
        isEnteringFocusMode: true,
      ),
      0,
    );
    expect(
      computeStaggeredLyricsDelayMs(
        index: 8,
        activeIndex: 10,
        scrollDelta: -300,
        isEnteringFocusMode: true,
      ),
      30,
    );
  });

  test('正常播放切行时离场行最先移动，新行及下方行按波浪逐级错峰', () {
    // 向后切行（scrollDelta >= 0，内容视觉上移）：上方离场行先动（0ms），新行与下方行逐行递增
    expect(
      computeStaggeredLyricsDelayMs(
        index: 4,
        activeIndex: 5,
        scrollDelta: 60,
        isEnteringFocusMode: false,
      ),
      0,
    );
    expect(
      computeStaggeredLyricsDelayMs(
        index: 5,
        activeIndex: 5,
        scrollDelta: 60,
        isEnteringFocusMode: false,
      ),
      42,
    );
    expect(
      computeStaggeredLyricsDelayMs(
        index: 6,
        activeIndex: 5,
        scrollDelta: 60,
        isEnteringFocusMode: false,
      ),
      84,
    );
    expect(
      computeStaggeredLyricsDelayMs(
        index: 20,
        activeIndex: 5,
        scrollDelta: 60,
        isEnteringFocusMode: false,
      ),
      320,
    );

    // 反向回滚（scrollDelta < 0，内容视觉下移）：下方行先动（0ms），新行及上方行逐行递增
    expect(
      computeStaggeredLyricsDelayMs(
        index: 6,
        activeIndex: 5,
        scrollDelta: -60,
        isEnteringFocusMode: false,
      ),
      0,
    );
    expect(
      computeStaggeredLyricsDelayMs(
        index: 5,
        activeIndex: 5,
        scrollDelta: -60,
        isEnteringFocusMode: false,
      ),
      42,
    );
    expect(
      computeStaggeredLyricsDelayMs(
        index: 4,
        activeIndex: 5,
        scrollDelta: -60,
        isEnteringFocusMode: false,
      ),
      84,
    );
  });

  testWidgets('弹簧错峰滚动由初始位移平滑收敛至 0', (tester) async {
    final int trigger = DateTime.now().millisecondsSinceEpoch;
    await tester.pumpWidget(
      _host(enabled: true, scrollTriggerTime: trigger, onProbeInit: () {}),
    );

    double currentY() {
      final Transform transform = tester.widget<Transform>(
        find.byType(Transform).first,
      );
      return transform.transform.getTranslation().y;
    }

    // 刚触发时保留初始位移（scrollDelta = 40）
    expect(currentY(), closeTo(40.0, 0.01));

    // 经过约 1.5 秒弹簧完全收敛归零
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(currentY(), closeTo(0.0, 0.05));
    expect(tester.takeException(), isNull);
  });
}
