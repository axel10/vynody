import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vynody/widgets/cover_flip_detail_host.dart';
import 'package:vynody/widgets/cover_flip_route.dart';

/// 记录被重建次数的内容区。
///
/// 用户可见症状：飞行收尾那一帧整棵 content 被销毁重建 → 页头模糊背景
/// 重走「占位 → 重新检查 → 淡入」（头像落位瞬间背景消失再淡入）、搜索词与
/// 多选态丢失、列表滚回顶部。模糊背景只是最容易看出来的那一个。
class _CountingContent extends StatefulWidget {
  const _CountingContent({required this.onInit, required this.slot});

  final VoidCallback onInit;
  final CoverFlipSlot slot;

  @override
  State<_CountingContent> createState() => _CountingContentState();
}

class _CountingContentState extends State<_CountingContent> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: widget.slot.wrap(
        const ColoredBox(color: Colors.red),
        size: 64,
      ),
    );
  }
}

void main() {
  testWidgets(
      'CoverFlipDetailHost keeps content state across flight completion',
      (tester) async {
    var initCount = 0;

    final origin = CoverFlipOrigin(
      tag: 'cover_flip_detail_host_test',
      rect: const Rect.fromLTWH(20, 20, 60, 60),
      borderRadius: 6,
      windowSize: tester.view.physicalSize,
    );

    final navKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navKey,
        home: const Scaffold(body: Center(child: Text('source'))),
      ),
    );

    unawaited(
      navKey.currentState!.push<void>(
        CoverFlipPageRoute<void>(
          origin: origin,
          builder: (_) => CoverFlipDetailHost(
            origin: origin,
            coverBuilder: (size, shadowAlphaScale) => SizedBox(
              width: size,
              height: size,
              child: const ColoredBox(color: Colors.blue),
            ),
            contentBuilder: (context, slot) => _CountingContent(
              onInit: () => initCount++,
              slot: slot,
            ),
          ),
        ),
      ),
    );

    // 首帧 → 量到槽位 → 飞行中。
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(initCount, 1);

    // 转场收尾：这里曾把 content 的包装层从 `Opacity(child)` 切回裸 `child`，
    // 父级 widget 类型变化让 `updateChild` 判定不可复用，整棵子树重建。
    await tester.pumpAndSettle();
    expect(initCount, 1);
  });
}
