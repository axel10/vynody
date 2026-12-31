import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/dialogs/ai_palette_suggestion_dialog.dart';
import 'package:vynody/l10n/app_localizations.dart';

void main() {
  Widget buildTestApp(void Function(AiPaletteOverwriteAction? result) onResult) {
    return MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          return Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  final result = await showAiPaletteOverwriteConfirmDialog(
                    context,
                  );
                  onResult(result);
                },
                child: const Text('open'),
              ),
            ),
          );
        },
      ),
    );
  }

  testWidgets('renders all three actions and returns viewExisting', (
    tester,
  ) async {
    AiPaletteOverwriteAction? result;
    await tester.pumpWidget(buildTestApp((r) => result = r));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('已有 AI 配色方案'), findsOneWidget);
    expect(find.text('查看已有配色'), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);
    expect(find.text('继续生成'), findsOneWidget);

    await tester.tap(find.text('查看已有配色'));
    await tester.pumpAndSettle();
    expect(result, AiPaletteOverwriteAction.viewExisting);
  });

  testWidgets('returns cancel when cancel button is tapped', (tester) async {
    AiPaletteOverwriteAction? result;
    await tester.pumpWidget(buildTestApp((r) => result = r));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(result, AiPaletteOverwriteAction.cancel);
  });

  testWidgets('returns continueGenerate when confirm button is tapped', (
    tester,
  ) async {
    AiPaletteOverwriteAction? result;
    await tester.pumpWidget(buildTestApp((r) => result = r));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('继续生成'));
    await tester.pumpAndSettle();
    expect(result, AiPaletteOverwriteAction.continueGenerate);
  });
}
