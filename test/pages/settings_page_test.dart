import 'dart:io';
import 'dart:typed_data';

import 'package:audio_core/audio_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/dialogs/shortcut_settings_dialog.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/pages/settings/sections/about_section.dart';
import 'package:vynody/pages/settings/sections/acoustid_section.dart';
import 'package:vynody/pages/settings/sections/audio_section.dart';
import 'package:vynody/pages/settings/sections/general_section.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/pages/settings/sections/proxy_section.dart';
import 'package:vynody/pages/settings/sections/shortcuts_section.dart';
import 'package:vynody/pages/settings/sections/tags_section.dart';
import 'package:vynody/pages/settings/sections/transcode_section.dart';
import 'package:vynody/pages/settings/settings_search_registry.dart';
import 'package:vynody/pages/settings/widgets/settings_dropdown_tile.dart';
import 'package:vynody/pages/settings/widgets/settings_group_card.dart';
import 'package:vynody/pages/settings/widgets/settings_section_header.dart';
import 'package:vynody/pages/settings_page.dart';
import 'package:vynody/player/metadata/loudness_backfill_service.dart';
import 'package:vynody/player/pro/pro_models.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/settings/shortcut_bindings.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SettingsSection enum provides correct metadata', () {
    // 14 个真实分组 + home 伪条目（首页本身不是一个设置页）。
    expect(SettingsSection.values.length, 15);
    expect(SettingsSection.visibleSections.contains(SettingsSection.general), isTrue);
    expect(SettingsSection.visibleSections.contains(SettingsSection.audio), isTrue);
    expect(SettingsSection.visibleSections.contains(SettingsSection.proxy), isTrue);
    expect(SettingsSection.visibleSections.contains(SettingsSection.lyrics), isTrue);
    expect(SettingsSection.visibleSections.contains(SettingsSection.about), isTrue);
  });

  test('云端备份入口暂不展示，搜索索引也不收录', () {
    expect(SettingsSection.visibleSections.contains(SettingsSection.backup), isFalse);
    expect(
      SettingsSection.homeGroups.values.expand((e) => e).toList(),
      isNot(contains(SettingsSection.backup)),
    );
    expect(
      settingsSearchRegistry.map((item) => item.id),
      isNot(contains('tools.cloud_backup')),
    );
  });

  test('home 卡片分组与侧栏清单同源，且覆盖所有可见分组', () {
    final visible = SettingsSection.visibleSections;

    // 首页只是伪条目，不应出现在任何清单里。
    expect(visible.contains(SettingsSection.home), isFalse);

    // 分组字段必须覆盖每一个真实分组（新增枚举忘了归口会编译失败，这里兜底运行时）。
    for (final section in visible) {
      expect(section.group, isNotNull, reason: '${section.name} 缺少分组归口');
    }

    // 侧栏 = 首页卡片展平，顺序一致 —— 这是「两边漏项」的回归断言。
    final flattened = SettingsSection.homeGroups.values.expand((e) => e).toList();
    expect(flattened, visible);

    // Windows 专属页只在 Windows 上出现。
    expect(
      visible.contains(SettingsSection.windows),
      Platform.isWindows,
    );
  });

  test('每个可见分组在搜索索引里都有条目', () {
    final indexed = settingsSearchRegistry.map((item) => item.section).toSet();
    for (final section in SettingsSection.visibleSections) {
      expect(
        indexed.contains(section),
        isTrue,
        reason: '${section.name} 没有搜索条目，搜索页会搜不到它',
      );
    }
  });

  test('ProFeature.wasapiExclusive exists and provides metadata', () {
    expect(ProFeature.values.contains(ProFeature.wasapiExclusive), isTrue);
    expect(
      ProFeature.wasapiExclusive.icon,
      AppIcons.pick(AppIcons.headphones, Icons.speaker_group_rounded),
    );
  });

  testWidgets('SettingsSectionHeader renders title and description', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SettingsSectionHeader(
            title: 'Test Header',
            description: 'Test Description',
          ),
        ),
      ),
    );

    expect(find.text('Test Header'), findsOneWidget);
    expect(find.text('Test Description'), findsOneWidget);
  });

  testWidgets('SettingsGroupCard renders title, icon and children', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SettingsGroupCard(
            title: 'Group Title',
            icon: Icons.settings,
            children: [Text('Child 1'), Text('Child 2')],
          ),
        ),
      ),
    );

    expect(find.text('Group Title'), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);
    expect(find.text('Child 1'), findsOneWidget);
    expect(find.text('Child 2'), findsOneWidget);
  });

  testWidgets('SettingsDropdownTile renders selection and options with trailing badge', (tester) async {
    String selected = 'opt1';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SettingsDropdownTile<String>(
              title: 'Dropdown Title',
              value: selected,
              options: const [
                SettingsDropdownOption(value: 'opt1', label: 'Option 1'),
                SettingsDropdownOption(
                  value: 'opt2',
                  label: 'Option 2',
                  trailing: Text('PRO_BADGE'),
                ),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() => selected = val);
                }
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Dropdown Title'), findsOneWidget);
    expect(find.text('Option 1'), findsOneWidget);

    // Tapping anywhere on the ListTile (the title) opens the popup menu.
    await tester.tap(find.text('Dropdown Title'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Option 2').last);
    await tester.pumpAndSettle();

    expect(selected, 'opt2');
    expect(find.text('Option 2'), findsOneWidget);
  });

  testWidgets('ShortcutsSection renders correctly', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ShortcutsSection(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ShortcutsSection), findsOneWidget);
  });

  testWidgets('AudioSection renders correctly', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AudioSection(settings: settings),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AudioSection), findsOneWidget);
  });

  testWidgets('TagsSection renders correctly', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TagsSection(settings: settings),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TagsSection), findsOneWidget);
  });

  testWidgets('TranscodeSection renders correctly', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TranscodeSection(settings: settings),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TranscodeSection), findsOneWidget);
  });

  testWidgets('AcoustidSection renders correctly', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AcoustidSection(settings: settings),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AcoustidSection), findsOneWidget);
  });

  testWidgets('AboutSection renders correctly', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AboutSection(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AboutSection), findsOneWidget);
    expect(find.text('Vynody'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/images/logo-apple.png',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('闽ICP备2026047128号-1A'), findsNothing);
  });

  testWidgets('AboutSection displays ICP record number on Apple Store builds', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AboutSection(isAppleStoreOverride: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final icpFinder = find.text('ICP备案号：闽ICP备2026047128号-1A');
    await tester.scrollUntilVisible(
      icpFinder,
      200,
      scrollable: find.byType(Scrollable),
    );
    expect(icpFinder, findsOneWidget);
  });

  test('AppShortcutAction.toggleWasapiExclusive metadata and defaults', () {
    expect(
      AppShortcutAction.values.contains(AppShortcutAction.toggleWasapiExclusive),
      isTrue,
    );
    expect(
      AppShortcutAction.toggleWasapiExclusive.storageKey,
      'toggle_wasapi_exclusive',
    );
    final defaultBinding =
        AppShortcutAction.toggleWasapiExclusive.defaultBinding;
    expect(defaultBinding.shift, isTrue);
  });

  test('hasUsedWasapiExclusive auto-activates when mode is set to wasapi_exclusive', () async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);

    expect(settings.hasUsedWasapiExclusive, isFalse);

    // Setting mode to wasapi_exclusive triggers hasUsedWasapiExclusive
    settings.windowsAudioOutputMode = 'wasapi_exclusive';
    expect(settings.hasUsedWasapiExclusive, isTrue);

    // Resetting mode to shared preserves hasUsedWasapiExclusive
    settings.windowsAudioOutputMode = 'shared';
    expect(settings.hasUsedWasapiExclusive, isTrue);
  });

  testWidgets('SingleShortcutEditDialog renders correctly', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleShortcutEditDialog(
              action: AppShortcutAction.toggleWasapiExclusive,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SingleShortcutEditDialog), findsOneWidget);
    expect(find.byType(ShortcutRecorderField), findsOneWidget);
  });

  testWidgets('GeneralSection renders rewindToStartOnPrevious switch and toggles it', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: GeneralSection(settings: settings),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(settings.rewindToStartOnPrevious, isFalse);

    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    final tileFinder = find.widgetWithText(SwitchListTile, l10n.rewindToStartOnPrevious);
    expect(tileFinder, findsOneWidget);

    final switchTile = tester.widget<SwitchListTile>(tileFinder);
    expect(switchTile.value, isFalse);

    await tester.tap(tileFinder);
    await tester.pumpAndSettle();

    expect(settings.rewindToStartOnPrevious, isTrue);
  });

  testWidgets('GeneralSection renders iconStyle dropdown and switches style', (tester) async {
    addTearDown(() => AppIcons.setUseDesktopIcons(null));
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: GeneralSection(settings: settings),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    expect(find.text(l10n.iconStyle), findsOneWidget);

    await tester.tap(find.text(l10n.iconStyleDesktop));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.iconStyleMobile).last);
    await tester.pumpAndSettle();

    expect(settings.iconStyle, AppIconStyle.mobile);
    expect(AppIcons.isDesktopPlatform, isFalse);
  });

  testWidgets('ProxySection renders correctly', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: ProxySection(settings: settings),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    expect(find.text(l10n.proxySettingsTitle), findsWidgets);
    expect(find.text(l10n.proxyMode), findsOneWidget);
  });

  testWidgets(
    'AudioSection loudness switch starts and stops backfill automatically',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);
      final notifier = _RecordingLoudnessBackfillNotifier();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsServiceProvider.overrideWith((ref) => settings),
            audioServiceProvider.overrideWith((ref) => _FakeAudioService()),
            loudnessBackfillProvider.overrideWith(() => notifier),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ListenableBuilder(
                listenable: settings,
                builder: (context, _) => AudioSection(settings: settings),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final switchFinder = find.byKey(
        const ValueKey<String>('settings_loudness_normalization_switch'),
      );
      await tester.ensureVisible(switchFinder);
      await tester.pumpAndSettle();

      // Enable -> starts backfill automatically.
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(settings.loudnessNormalizationEnabled, isTrue);
      expect(notifier.startBackfillCalls, 1);
      expect(notifier.requestStopCalls, 0);

      // Disable -> requests stop automatically.
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(settings.loudnessNormalizationEnabled, isFalse);
      expect(notifier.requestStopCalls, 1);

      // Re-enable -> resumes backfill automatically with 1 thread by default.
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(settings.loudnessNormalizationEnabled, isTrue);
      expect(notifier.startBackfillCalls, 2);
      expect(notifier.lastThreads, 1);

      // Toggle multithreaded analysis while running -> restarts backfill with 4 threads.
      final multithreadSwitchFinder = find.byKey(
        const ValueKey<String>(
          'settings_loudness_multithreaded_analysis_switch',
        ),
      );
      await tester.ensureVisible(multithreadSwitchFinder);
      await tester.pumpAndSettle();
      expect(settings.loudnessMultithreadedAnalysis, isFalse);

      await tester.tap(multithreadSwitchFinder);
      await tester.pumpAndSettle();
      expect(settings.loudnessMultithreadedAnalysis, isTrue);
      expect(notifier.restartBackfillCalls, 1);
      expect(
        notifier.lastThreads,
        LoudnessBackfillNotifier.multithreadedAnalysisThreads,
      );

      // Toggle multithreaded analysis back off while running -> restarts with 1 thread.
      await tester.tap(multithreadSwitchFinder);
      await tester.pumpAndSettle();
      expect(settings.loudnessMultithreadedAnalysis, isFalse);
      expect(notifier.restartBackfillCalls, 2);
      expect(notifier.lastThreads, 1);
    },
  );

  testWidgets('GeneralSection keeps developer options inside the same SettingsGroupCard', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: ListenableBuilder(
              listenable: settings,
              builder: (context, _) => GeneralSection(settings: settings),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    final advancedCard = find.widgetWithText(SettingsGroupCard, l10n.advanced);
    expect(advancedCard, findsOneWidget);

    final devSwitchInCard = find.descendant(
      of: advancedCard,
      matching: find.widgetWithText(SwitchListTile, l10n.showDeveloperOptions),
    );
    expect(devSwitchInCard, findsOneWidget);

    await tester.ensureVisible(devSwitchInCard);
    await tester.tap(devSwitchInCard);
    await tester.pumpAndSettle();

    expect(settings.showDeveloperOptions, isTrue);
    expect(
      find.descendant(of: advancedCard, matching: find.text(l10n.waveformSegments)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: advancedCard, matching: find.text(l10n.sampleStride)),
      findsOneWidget,
    );
  });

  testWidgets('GeneralSection reset onboarding asks for confirmation and cancel keeps state', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);
    settings.hasShownOnboarding = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: GeneralSection(settings: settings),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    final resetTile = find.widgetWithText(ListTile, l10n.resetOnboarding);
    final resetButton = find.descendant(
      of: resetTile,
      matching: find.widgetWithText(FilledButton, l10n.reset),
    );
    await tester.ensureVisible(resetButton);
    await tester.tap(resetButton);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(l10n.resetOnboardingConfirmTitle),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.resetOnboardingConfirmContent), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, l10n.cancel));
    await tester.pumpAndSettle();

    expect(settings.hasShownOnboarding, isTrue);
    expect(find.byType(AlertDialog), findsNothing);
  });
}

class _RecordingLoudnessBackfillNotifier extends LoudnessBackfillNotifier {
  int startBackfillCalls = 0;
  int restartBackfillCalls = 0;
  int requestStopCalls = 0;
  int? lastThreads;

  @override
  LoudnessBackfillState build() => const LoudnessBackfillState();

  @override
  Future<void> refreshStats() async {}

  @override
  Future<void> startBackfill({
    bool Function()? isPlaying,
    List<LoudnessPriorityTarget> Function()? priorityTargets,
    bool includeFailed = false,
    int threads = 1,
  }) async {
    startBackfillCalls += 1;
    lastThreads = threads;
    state = state.copyWith(isRunning: true, isStopping: false);
  }

  @override
  Future<void> restartBackfill({
    bool Function()? isPlaying,
    List<LoudnessPriorityTarget> Function()? priorityTargets,
    bool includeFailed = false,
    int threads = 1,
    bool Function()? shouldContinue,
  }) async {
    restartBackfillCalls += 1;
    lastThreads = threads;
    state = state.copyWith(isRunning: true, isStopping: false);
  }

  @override
  void requestStop() {
    requestStopCalls += 1;
    if (!state.isRunning) return;
    state = state.copyWith(isStopping: true);
  }
}

class _FakeAudioService extends AudioService {
  @override
  AudioSnapshot build() => AudioSnapshot(
        isPlaying: false,
        isTransitioning: false,
        isLastActionNext: null,
        currentMusic: null,
        position: Duration.zero,
        duration: Duration.zero,
        volume: 1.0,
        isMuted: false,
        currentIndex: 0,
        isRandomMode: false,
        isShuffleRandomMode: false,
        playbackMode: AppPlaybackMode.queue,
        equalizerConfig: EqualizerConfig(
          enabled: false,
          bandCount: 10,
          preampDb: 0.0,
          bassBoostDb: 0.0,
          bassBoostFrequencyHz: 80.0,
          bassBoostQ: 1.0,
          bandGainsDb: Float32List(10),
        ),
        currentVisualizerOptions: const VisualizerOptimizationOptions(
          frequencyGroups: 100,
        ),
        historyCursor: null,
        deckCursor: null,
        isVisualizerEnabled: false,
        dynamicStartColor: null,
        dynamicEndColor: null,
        isLyricsActive: false,
        sleepTimerRemaining: null,
        sleepTimerDuration: null,
        playbackSpeed: 1.0,
      );

  @override
  bool get isPlaying => false;

  @override
  MusicFile? get currentMusic => null;
}
