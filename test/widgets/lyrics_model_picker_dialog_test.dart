import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/pages/settings/dialogs/lyrics_model_picker_dialog.dart';
import 'package:vynody/player/ai/custom_ai_protocol.dart';
import 'package:vynody/player/ai/lyrics_model_catalog_service.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/settings/settings_service.dart';

class _FakeLyricsModelCatalogService extends LyricsModelCatalogService {
  @override
  Future<LyricsModelCatalogResult> fetchModels({
    required LyricsAiProvider provider,
    required LyricsAiModelPurpose purpose,
    String apiKey = '',
    String baseUrl = '',
    CustomAiProtocolOverride protocolOverride = CustomAiProtocolOverride.auto,
  }) async {
    return LyricsModelCatalogResult(
      success: true,
      message: '已获取 2 个模型',
      models: [
        LyricsModelInfo(
          id: 'gemini-3.1-flash-lite',
          displayName: 'Gemini 3.1 Flash Lite',
          provider: provider,
        ),
        LyricsModelInfo(
          id: 'gemini-2.5-flash',
          displayName: 'Gemini 2.5 Flash',
          provider: provider,
        ),
      ],
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late SettingsService settings;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    settings = SettingsService(prefs);
    settings.geminiApiKey = 'test-gemini-key';
    settings.openRouterApiKey = 'test-openrouter-key';
    container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settings),
        lyricsModelCatalogServiceProvider.overrideWithValue(
          _FakeLyricsModelCatalogService(),
        ),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  Future<void> openPickerDialog(
    WidgetTester tester, {
    required Size surfaceSize,
  }) async {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => ElevatedButton(
                onPressed: () {
                  showDialog<LyricsAiModelSelection>(
                    context: context,
                    builder: (_) => LyricsModelPickerDialog(
                      ref: ref,
                      purpose: LyricsAiModelPurpose.generation,
                      slot: LyricsAiModelSlot.primary,
                      initialSelection: const LyricsAiModelSelection(
                        provider: LyricsAiProvider.googleAiStudio,
                        modelId: 'gemini-3.1-flash-lite',
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('narrow mobile viewport uses full-width dropdown without overflow',
      (tester) async {
    await openPickerDialog(tester, surfaceSize: const Size(390, 844));

    expect(
      find.byWidgetPredicate((widget) => widget is DropdownButtonFormField),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate((widget) => widget is PopupMenuButton),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide desktop viewport uses compact single-line platform selector',
      (tester) async {
    await openPickerDialog(tester, surfaceSize: const Size(900, 800));

    expect(
      find.byWidgetPredicate((widget) => widget is PopupMenuButton),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate((widget) => widget is DropdownButtonFormField),
      findsNothing,
    );

    final labelSize = tester.getSize(find.text('平台'));
    expect(labelSize.height, lessThan(30));
    expect(tester.takeException(), isNull);
  });
}
