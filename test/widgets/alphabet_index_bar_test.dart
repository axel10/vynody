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

  testWidgets('AlphabetIndexBar snaps to nearest available letter',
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

    await tester.pump(const Duration(milliseconds: 350));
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
}
