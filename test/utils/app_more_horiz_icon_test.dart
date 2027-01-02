import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/utils/app_icons.dart';

void main() {
  tearDown(() {
    AppIcons.setUseDesktopIcons(null);
  });

  testWidgets('AppMoreHorizIcon renders CustomPaint in desktop icon mode', (
    tester,
  ) async {
    AppIcons.setUseDesktopIcons(true);

    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: AppMoreHorizIcon(size: 20, color: Colors.white70),
        ),
      ),
    );

    expect(find.byType(Icon), findsNothing);
    final paintFinder = find.descendant(
      of: find.byType(AppMoreHorizIcon),
      matching: find.byType(CustomPaint),
    );
    expect(paintFinder, findsOneWidget);
    expect(tester.getSize(paintFinder), const Size.square(20));
  });

  testWidgets('AppMoreHorizIcon inherits IconTheme size when omitted', (
    tester,
  ) async {
    AppIcons.setUseDesktopIcons(true);

    await tester.pumpWidget(
      const MaterialApp(
        home: IconTheme(
          data: IconThemeData(size: 18, color: Colors.red),
          child: Center(child: AppMoreHorizIcon()),
        ),
      ),
    );

    final paintFinder = find.descendant(
      of: find.byType(AppMoreHorizIcon),
      matching: find.byType(CustomPaint),
    );
    expect(paintFinder, findsOneWidget);
    expect(tester.getSize(paintFinder), const Size.square(18));
  });

  testWidgets('AppMoreHorizIcon falls back to Material Icon in mobile mode', (
    tester,
  ) async {
    AppIcons.setUseDesktopIcons(false);

    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: AppMoreHorizIcon(size: 22, color: Colors.white),
        ),
      ),
    );

    final iconFinder = find.descendant(
      of: find.byType(AppMoreHorizIcon),
      matching: find.byType(Icon),
    );
    expect(iconFinder, findsOneWidget);
    final icon = tester.widget<Icon>(iconFinder);
    expect(icon.icon, Icons.more_horiz_rounded);
    expect(icon.size, 22);
    expect(icon.color, Colors.white);
  });
}
