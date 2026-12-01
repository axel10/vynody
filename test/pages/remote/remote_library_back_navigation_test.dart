import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/pages/main_layout_riverpod.dart';
import 'package:vynody/pages/remote/remote_library_insight_page.dart';
import 'package:vynody/pages/remote/remote_library_page.dart';
import 'package:vynody/pages/remote/remote_library_sub_host_page.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/remote/clients/remote_media_library_client.dart';
import 'package:vynody/player/remote/remote_library_navigation.dart';
import 'package:vynody/player/remote/remote_server_models.dart';

import '../../widgets/helpers/mobile_screenshot_harness.dart';

void main() {
  final server = RemoteServer(
    id: 's1',
    name: 'Test Server',
    type: RemoteServerType.subsonic,
    url: 'http://127.0.0.1:1',
    username: 'u',
    createdAt: DateTime(2026, 1, 1),
  );

  testWidgets('RemoteLibraryPage.handleBackPressed 弹出洞察页并同步二级宿主状态', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = TestSettingsService(prefs);
    final audioService = MockAudioService(
      snapshot: AudioSnapshot(
        isPlaying: false,
        isTransitioning: false,
        isLastActionNext: null,
        currentMusic: null,
        position: Duration.zero,
        duration: Duration.zero,
        volume: 1.0,
        isMuted: false,
        playbackQueue: const [],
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
        randomHistory: const [],
        randomQueue: const [],
        historyCursor: 0,
        deckCursor: 0,
        isVisualizerEnabled: false,
        dynamicStartColor: null,
        dynamicEndColor: null,
        isLyricsActive: false,
        sleepTimerRemaining: null,
        sleepTimerDuration: null,
      ),
      visualizerStream: const Stream.empty(),
    );
    final pageKey = GlobalKey<RemoteLibraryPageState>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
          audioServiceStateProvider.overrideWith(() => audioService),
          audioServiceProvider.overrideWith((ref) => audioService),
          audioCurrentMusicProvider.overrideWith((ref) => null),
        ],
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RemoteLibraryPage(
            key: pageKey,
            server: server,
            password: 'p',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final state = pageKey.currentState!;
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RemoteLibraryPage)),
    );

    // 1. 停在概览页时没有可弹出的路由，返回 false
    expect(state.handleBackPressed(), isFalse);

    // 2. 从概览页打开洞察页（不经过二级分类宿主，provider 为 null）
    final navigatorElement = find.byWidgetPredicate(
      (w) => w is Navigator && w.key is GlobalKey<NavigatorState>,
    );
    final navContext = tester.element(
      find.descendant(
        of: navigatorElement.first,
        matching: find.byType(Scaffold),
      ).first,
    );
    RemoteLibraryNavUtils.openInsight(
      navContext,
      server: server,
      password: 'p',
      insightType: RemoteInsightType.recentlyPlayed,
    );
    await tester.pumpAndSettle();
    expect(find.byType(RemoteLibraryInsightPage), findsOneWidget);
    expect(container.read(remoteLibraryActiveTabIndexProvider), isNull);

    // 按返回键：应消费返回事件并弹出洞察页
    expect(state.handleBackPressed(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(RemoteLibraryInsightPage), findsNothing);

    // 3. 进入二级分类宿主后按返回键：应弹出宿主并把 provider 重置为 null
    container.read(remoteLibraryActiveTabIndexProvider.notifier).set(0);
    await tester.pumpAndSettle();
    expect(find.byType(RemoteLibrarySubHostPage), findsOneWidget);

    expect(state.handleBackPressed(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(RemoteLibrarySubHostPage), findsNothing);
    expect(container.read(remoteLibraryActiveTabIndexProvider), isNull);
  });
}
