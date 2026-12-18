import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/lyrics/desktop_lyrics_manager.dart';
import 'package:vynody/player/lyrics/lyrics_ai_service.dart';
import 'package:vynody/player/lyrics/lyrics_cache_repository.dart';
import 'package:vynody/player/lyrics/lyrics_controller_context.dart';
import 'package:vynody/player/lyrics/lyrics_controller_fetch.dart';
import 'package:vynody/player/lyrics/lyrics_controller_state.dart';
import 'package:vynody/player/lyrics/lyrics_controller_utils.dart';
import 'package:vynody/player/lyrics/lyrics_generation_display_state.dart';
import 'package:vynody/player/lyrics/lyrics_generation_phase.dart';
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/settings/settings_service.dart';

class _TestPathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _TestPathProviderPlatform({required this.supportPath});

  final String supportPath;

  @override
  Future<String?> getApplicationSupportPath() async => supportPath;
}

class _StubLyricsService extends LyricsService {
  _StubLyricsService({
    required super.db,
    required super.cacheRepository,
    required this.onFetchBestLyrics,
  });

  final Future<LyricSelectionResult?> Function({
    required LyricsQuery query,
    CancelToken? cancelToken,
  })
  onFetchBestLyrics;

  int fetchCount = 0;

  @override
  Future<LyricSelectionResult?> fetchBestLyrics({
    required LyricsQuery query,
    bool debugLog = false,
    CancelToken? cancelToken,
  }) {
    fetchCount++;
    return onFetchBestLyrics(query: query, cancelToken: cancelToken);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory supportDirectory;
  final db = MetadataDatabase();
  late LyricsCacheRepository cacheRepo;
  late SettingsService settingsService;
  late LyricsAiService lyricsAiService;

  setUpAll(() async {
    supportDirectory = await Directory.systemTemp.createTemp(
      'lyrics_fetch_dedup_test_',
    );
    PathProviderPlatform.instance = _TestPathProviderPlatform(
      supportPath: supportDirectory.path,
    );
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settingsService = SettingsService(prefs);
    lyricsAiService = LyricsAiService(
      readConfig: () => const LyricsAiRuntimeConfig(
        generationPrimaryModel: LyricsAiModelSelection(
          provider: LyricsAiProvider.googleAiStudio,
          modelId: '',
        ),
        generationFallbackModel: LyricsAiModelSelection(
          provider: LyricsAiProvider.googleAiStudio,
          modelId: '',
        ),
        translationPrimaryModel: LyricsAiModelSelection(
          provider: LyricsAiProvider.googleAiStudio,
          modelId: '',
        ),
        translationFallbackModel: LyricsAiModelSelection(
          provider: LyricsAiProvider.googleAiStudio,
          modelId: '',
        ),
        geminiApiKey: '',
        openRouterApiKey: '',
        doubaoApiKey: '',
        deepseekApiKey: '',
        customProviderApiKey: '',
        customProviderBaseUrl: '',
        customProviderName: '',
      ),
    );
    await db.ensureOpen();
    cacheRepo = LyricsCacheRepository(db: db);
  });

  tearDownAll(() async {
    try {
      if (await supportDirectory.exists()) {
        await supportDirectory.delete(recursive: true);
      }
    } catch (_) {}
  });

  ({
    LyricsControllerContext context,
    LyricsFetchCoordinator coordinator,
  })
  buildCoordinator({
    required MusicFile song,
    required LyricsService lyricsService,
  }) {
    var state = const LyricsControllerState();
    late final LyricsControllerContext context;
    context = LyricsControllerContext(
      db: db,
      currentMusic: () => song,
      queue: () => [song],
      currentIndex: () => 0,
      playerDuration: () => const Duration(minutes: 3, seconds: 16),
      isLyricsActive: () => true,
      cacheSongDuration: (_, _) {},
      updateSongInPlaylist: (_) {},
      lyricsCacheRepository: cacheRepo,
      lyricsService: lyricsService,
      settingsService: settingsService,
      lyricsAiService: lyricsAiService,
      getState: () => state,
      setState: (newState) => state = newState,
      clearState: ({bool notify = false, bool preserveTaskState = true}) {},
      setIsLyricsLoading: (value) =>
          state = state.copyWith(isLyricsLoading: value),
      setIsLyricsTranslating: (value) =>
          state = state.copyWith(isLyricsTranslating: value),
      setLyricsTranslationStatus: (value) =>
          state = state.copyWith(lyricsTranslationStatus: value),
      setTranslationDisplayLanguage: (value) =>
          state = state.copyWith(translationDisplayLanguageCode: value),
      setLyricsGenerationStatus: (value) =>
          state = state.copyWith(lyricsGenerationStatus: value),
      setLyricsGenerationDisplayState: (LyricsGenerationDisplayState value) {},
      setHasLyrics: (value) => state = state.copyWith(hasLyrics: value),
      setLyricsSearchAttempted: (value) =>
          state = state.copyWith(lyricsSearchAttempted: value),
      setCurrentLyricsLines: (List<LyricLine> value) =>
          state = state.copyWith(currentLyricsLines: value),
      setCurrentLyricsText: (value) =>
          state = state.copyWith(currentLyricsText: value),
      setLyricsGenerating: (
        bool value, {
        LyricsGenerationPhase? phase,
        double? progress,
      }) => state = state.copyWith(
        isLyricsGenerating: value,
        lyricsGenerationPhase: phase ?? state.lyricsGenerationPhase,
        lyricsGenerationProgress: progress ?? state.lyricsGenerationProgress,
      ),
      startLyricsGenerationStatus: (value) =>
          state = state.copyWith(lyricsGenerationStatus: value),
      clearLyricsGenerationStatus: () =>
          state = state.copyWith(lyricsGenerationStatus: ''),
      watchLyricsCacheForSong: (_) async {},
      bumpRevision: () => state = state.copyWith(revision: state.revision + 1),
      bumpLyricsLayoutRevision: () {},
      isLyricsPanelScrolling: () => false,
      isProUnlocked: () => false,
      logDebug: (_) {},
    );
    final support = LyricsControllerSupport(context);
    final coordinator = LyricsFetchCoordinator(context, support);
    return (context: context, coordinator: coordinator);
  }

  group('DesktopLyricsManager.shouldEnsureLyricsForCurrentSong', () {
    const song = MusicFile(
      path: 'C:/Music/Flamingo.mp3',
      name: 'Flamingo.mp3',
      title: 'Flamingo',
    );

    test('returns true when current song has no lyrics and search not attempted', () {
      expect(
        DesktopLyricsManager.shouldEnsureLyricsForCurrentSong(
          currentMusic: song,
          lyricsState: const LyricsControllerState(),
        ),
        isTrue,
      );
    });

    test('returns false after lyrics search has been attempted with no results', () {
      expect(
        DesktopLyricsManager.shouldEnsureLyricsForCurrentSong(
          currentMusic: song,
          lyricsState: const LyricsControllerState(
            hasLyrics: false,
            isLyricsLoading: false,
            lyricsSearchAttempted: true,
          ),
        ),
        isFalse,
      );
    });

    test('returns false when loading, has lyrics, generating, or no current song', () {
      expect(
        DesktopLyricsManager.shouldEnsureLyricsForCurrentSong(
          currentMusic: null,
          lyricsState: const LyricsControllerState(),
        ),
        isFalse,
      );
      expect(
        DesktopLyricsManager.shouldEnsureLyricsForCurrentSong(
          currentMusic: song,
          lyricsState: const LyricsControllerState(isLyricsLoading: true),
        ),
        isFalse,
      );
      expect(
        DesktopLyricsManager.shouldEnsureLyricsForCurrentSong(
          currentMusic: song,
          lyricsState: const LyricsControllerState(hasLyrics: true),
        ),
        isFalse,
      );
      expect(
        DesktopLyricsManager.shouldEnsureLyricsForCurrentSong(
          currentMusic: song,
          lyricsState: const LyricsControllerState(isLyricsGenerating: true),
        ),
        isFalse,
      );
    });
  });

  group('LyricsFetchCoordinator in-flight deduplication', () {
    test(
      'concurrent ensureLyricsForSong calls during cache lookup only trigger one fetch',
      () async {
        const song = MusicFile(
          path: 'C:/Music/concurrent_ensure_test.mp3',
          name: 'concurrent_ensure_test.mp3',
          title: 'Flamingo',
          durationMillis: 196000,
        );
        final fetchStarted = Completer<void>();
        final fetchCompleter = Completer<LyricSelectionResult?>();
        final lyricsService = _StubLyricsService(
          db: db,
          cacheRepository: cacheRepo,
          onFetchBestLyrics: ({required query, cancelToken}) {
            if (!fetchStarted.isCompleted) {
              fetchStarted.complete();
            }
            return fetchCompleter.future;
          },
        );
        final built = buildCoordinator(
          song: song,
          lyricsService: lyricsService,
        );

        final first = built.coordinator.ensureLyricsForSong(song);
        final second = built.coordinator.ensureLyricsForSong(song);

        await fetchStarted.future;
        expect(lyricsService.fetchCount, 1);
        expect(built.context.lyricsFetchInFlightPath, song.path);

        fetchCompleter.complete(null);
        await Future.wait([first, second]);

        expect(lyricsService.fetchCount, 1);
        expect(built.context.lyricsFetchInFlightPath, isNull);
        expect(built.context.state.lyricsSearchAttempted, isTrue);
      },
    );

    test(
      'canceled fetch finally block does not clear newer request lyricsFetchInFlightPath',
      () async {
        const song = MusicFile(
          path: 'C:/Music/canceled_finally_test.mp3',
          name: 'canceled_finally_test.mp3',
          title: 'Flamingo',
          durationMillis: 196000,
        );
        final firstStarted = Completer<void>();
        final firstCompleter = Completer<LyricSelectionResult?>();
        final secondCompleter = Completer<LyricSelectionResult?>();
        var callIndex = 0;

        final lyricsService = _StubLyricsService(
          db: db,
          cacheRepository: cacheRepo,
          onFetchBestLyrics: ({required query, cancelToken}) {
            callIndex++;
            if (callIndex == 1) {
              if (!firstStarted.isCompleted) {
                firstStarted.complete();
              }
              cancelToken?.whenCancel.then((error) {
                if (!firstCompleter.isCompleted) {
                  firstCompleter.completeError(error);
                }
              });
              return firstCompleter.future;
            }
            return secondCompleter.future;
          },
        );
        final built = buildCoordinator(
          song: song,
          lyricsService: lyricsService,
        );

        final first = built.coordinator.fetchAndLog(song);
        // 让第一个请求完成异步元数据读取并进入 fetchBestLyrics
        await firstStarted.future;

        final second = built.coordinator.fetchAndLog(song);
        await first;

        // 第一个请求已取消并走完 finally，但第二个请求仍在途，in-flight 标记必须保留
        expect(built.context.lyricsFetchInFlightPath, song.path);
        expect(built.context.lyricsFetchCancelToken, isNotNull);

        secondCompleter.complete(null);
        await second;

        expect(built.context.lyricsFetchInFlightPath, isNull);
        expect(built.context.lyricsFetchCancelToken, isNull);
      },
    );
  });
}
