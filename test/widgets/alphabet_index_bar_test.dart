import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/widgets/alphabet_index_bar.dart';

void main() {
  testWidgets('AlphabetIndexBar renders A-Z and # and triggers callback on tap',
      (tester) async {
    String? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 700,
            child: Stack(
              children: [
                AlphabetIndexBar(
                  availableLetters: const {'A', 'M', 'Z'},
                  onLetterSelected: (letter) {
                    selected = letter;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('A'), findsOneWidget);
    expect(find.text('Z'), findsOneWidget);
    expect(find.text('#'), findsOneWidget);

    await tester.tap(find.text('M'));
    await tester.pump();

    expect(selected, 'M');

    // Wait for bubble hide timer (280ms)
    await tester.pump(const Duration(milliseconds: 350));
  });

  testWidgets('AlphabetIndexBar snaps to nearest available letter and aligns bubble',
      (tester) async {
    String? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 700,
            child: Stack(
              children: [
                AlphabetIndexBar(
                  availableLetters: const {'A', 'Z'},
                  onLetterSelected: (letter) {
                    selected = letter;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // 'Y' is unavailable; nearest available letter is 'Z'
    await tester.tap(find.text('Y'));
    await tester.pump();

    expect(selected, 'Z');
    // Bubble displays the actual snapped letter 'Z' (one in bar + one in bubble)
    expect(find.text('Z'), findsNWidgets(2));

    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 200));
  });

  testWidgets('AlphabetIndexBar reverses letter order when ascending is false',
      (tester) async {
    String? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 700,
            child: Stack(
              children: [
                AlphabetIndexBar(
                  availableLetters: const {'0', 'A', 'Z', '#'},
                  ascending: false,
                  onLetterSelected: (letter) {
                    selected = letter;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final topHashY = tester.getCenter(find.text('#')).dy;
    final middleZY = tester.getCenter(find.text('Z')).dy;
    final middleAY = tester.getCenter(find.text('A')).dy;
    final bottomZeroY = tester.getCenter(find.text('0')).dy;

    expect(topHashY, lessThan(middleZY));
    expect(middleZY, lessThan(middleAY));
    expect(middleAY, lessThan(bottomZeroY));

    await tester.tap(find.text('#'));
    await tester.pump();
    expect(selected, '#');

    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 200));
  });

  testWidgets('AlphabetIndexBar hides when minItemCountMet is false',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 700,
            child: Stack(
              children: [
                AlphabetIndexBar(
                  availableLetters: const {'A', 'B'},
                  minItemCountMet: false,
                  onLetterSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('A'), findsNothing);
  });

  testWidgets(
      'AlphabetIndexBar centers vertically on screen and keeps full spacing in portrait',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              const topPadding = 60.0;
              return Stack(
                children: [
                  AlphabetIndexBar(
                    availableLetters: const {'0', 'A', 'M', 'Z', '#'},
                    topPadding: topPadding,
                    bottomPadding: portraitAlphabetIndexBarBottomPadding(
                      context,
                      topPadding: topPadding,
                    ),
                    onLetterSelected: (_) {},
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    final topLetterCenter = tester.getCenter(find.text('0')).dy;
    final bottomLetterCenter = tester.getCenter(find.text('#')).dy;
    final barCenterY = (topLetterCenter + bottomLetterCenter) / 2;

    // 844 / 2 = 422.0: 索引条中心对齐屏幕垂直中线，且单字母槽位约 24dp（27 * 24 = 648）
    expect(barCenterY, closeTo(422.0, 1.0));
    expect(bottomLetterCenter - topLetterCenter, closeTo(648.0, 2.0));
  });

  group('alphabetIndexBarExtraRightPadding', () {
    test('returns extra padding when outer width equals content width', () {
      final extra = alphabetIndexBarExtraRightPadding(
        outerAvailableWidth: 1000,
        contentWidth: 1000,
        baseRightPadding: 16,
        indexBarRightPadding: 12,
        gap: 6,
      );
      // 12 (barRight) + 22 (barWidth) + 6 (gap) - 0 (naturalMargin) - 16 (base) = 24
      expect(extra, 24.0);
    });

    test('returns 0 when centered content already leaves enough right margin',
        () {
      final extra = alphabetIndexBarExtraRightPadding(
        outerAvailableWidth: 2000,
        contentWidth: 1700,
        baseRightPadding: 16,
        indexBarRightPadding: 12,
        gap: 6,
      );
      // naturalMargin = (2000 - 1700) / 2 = 150 > 40
      expect(extra, 0.0);
    });
  });
}
