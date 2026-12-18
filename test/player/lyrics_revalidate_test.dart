import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/models/music_lyric.dart';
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
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/lrc_utils.dart';
import 'package:vynody/utils/lyrics_id_utils.dart';

class _TestPathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _TestPathProviderPlatform({required this.supportPath});

  final String supportPath;

  @override
  Future<String?> getTemporaryPath() async => supportPath;

  @override
  Future<String?> getApplicationSupportPath() async => supportPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => supportPath;
}

class _StubProbeLyricsService extends LyricsService {
  _StubProbeLyricsService({
    required super.db,
    required super.cacheRepository,
    required this.onProbe,
  });

  final Future<LyricSelectionResult?> Function({
    required LyricsQuery query,
    CancelToken? cancelToken,
  })
  onProbe;

  int probeCount = 0;
  int fetchBestCount = 0;

  @override
  Future<LyricSelectionResult?> probeAuthoritativeLyrics({
    required LyricsQuery query,
    CancelToken? cancelToken,
  }) {
    probeCount++;
    return onProbe(query: query, cancelToken: cancelToken);
  }

  @override
  Future<LyricSelectionResult?> fetchBestLyrics({
    required LyricsQuery query,
    bool debugLog = false,
    CancelToken? cancelToken,
  }) async {
    fetchBestCount++;
    return null;
  }
}

LyricSelectionResult _selectionResult({
  required String source,
  required String lyricsText,
  String title = 'Song',
}) {
  final lines = LrcUtils.parseTimedLyrics(lyricsText);
  final isSynced = lines.any((line) => line.isTimed);
  return LyricSelectionResult(
    track: LyricTrack(
      lyricsId: LyricsIdUtils.fromLyricsText(lyricsText),
      name: title,
      trackName: title,
      instrumental: false,
      plainLyrics: isSynced ? null : lyricsText,
      syncedLyrics: isSynced ? lyricsText : null,
    ),
    fromGetApi: false,
    source: source,
    score: 100.0,
    breakdown: const LyricScoreBreakdown(
      title: 0,
      artist: 0,
      album: 0,
      duration: 0,
      lyricsQuality: 5,
      instrumentalPenalty: 0,
    ),
    durationDiffSeconds: 0,
    syncedLines: lines,
    lyricsText: lyricsText,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory supportDirectory;
  final db = MetadataDatabase();
  late LyricsCacheRepository cacheRepo;
  late SettingsService settingsService;
  late LyricsAiService lyricsAiService;
  var pathSeq = 0;

  MusicFile nextSong({
    String title = 'Revalidate Song',
    MusicLyric? lyrics,
  }) {
    pathSeq++;
    return MusicFile(
      path: 'C:/Music/revalidate_$pathSeq.mp3',
      name: 'revalidate_$pathSeq.mp3',
      title: title,
      durationMillis: 180000,
      lyrics: lyrics,
    );
  }

  setUpAll(() async {
    supportDirectory = await Directory.systemTemp.createTemp(
      'lyrics_revalidate_test_',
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

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settingsService = SettingsService(prefs);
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
    List<MusicFile> queue,
    void Function(MusicFile) setCurrentSong,
    LyricsControllerState Function() getState,
  })
  buildHarness({
    required MusicFile initialSong,
    required LyricsService lyricsService,
  }) {
    var state = const LyricsControllerState();
    final queue = <MusicFile>[initialSong];
    var current = initialSong;

    late final LyricsControllerContext context;
    context = LyricsControllerContext(
      db: db,
      currentMusic: () => current,
      queue: () => List<MusicFile>.unmodifiable(queue),
      currentIndex: () =>
          queue.indexWhere((element) => element.path == current.path),
      playerDuration: () => const Duration(minutes: 3),
      isLyricsActive: () => true,
      cacheSongDuration: (_, _) {},
      updateSongInPlaylist: (updated) {
        final idx = queue.indexWhere((item) => item.path == updated.path);
        if (idx >= 0) {
          queue[idx] = updated;
        }
        if (current.path == updated.path) {
          current = updated;
        }
      },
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
    return (
      context: context,
      coordinator: coordinator,
      queue: queue,
      setCurrentSong: (song) {
        if (!queue.any((item) => item.path == song.path)) {
          queue.add(song);
        }
        current = song;
      },
      getState: () => state,
    );
  }

  group('Lyrics SWR background revalidation', () {
    test(
      'SQLite cache hit displays cached lyrics first, then updates UI & DB when source changes',
      () async {
        final song = nextSong();
        final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
        const oldLrc = '[00:01.00]Old embedded line';
        const newLrc = '[00:01.00]Updated embedded line';

        await cacheRepo.saveLyricsCache(
          LyricsCacheRecord(
            cacheKey: cacheKey,
            source: LyricsCacheSource.embedded,
            selectedTranslationLanguage: 'zh',
            isSynced: true,
            syncedLyrics: oldLrc,
            syncedLines: LrcUtils.parseTimedLyrics(oldLrc),
            timelineOffsetMillis: 600,
            updatedAtMillis: 100,
          ),
        );

        final probeGate = Completer<LyricSelectionResult?>();
        final lyricsService = _StubProbeLyricsService(
          db: db,
          cacheRepository: cacheRepo,
          onProbe: ({required query, cancelToken}) => probeGate.future,
        );
        final harness = buildHarness(
          initialSong: song,
          lyricsService: lyricsService,
        );

        await harness.coordinator.ensureLyricsForSong(song);

        // 1. 立即展示旧缓存，不阻塞、不置 loading
        expect(harness.getState().hasLyrics, isTrue);
        expect(harness.getState().isLyricsLoading, isFalse);
        expect(harness.getState().currentLyricsText, oldLrc);
        expect(lyricsService.fetchBestCount, 0);

        // 2. 后台探测返回新歌词
        probeGate.complete(
          _selectionResult(source: 'embedded', lyricsText: newLrc),
        );
        await harness.coordinator.activeRevalidationFuture;

        expect(lyricsService.probeCount, 1);
        expect(harness.getState().currentLyricsText, newLrc);
        expect(harness.queue.first.lyrics?.plainText, newLrc);
        expect(harness.queue.first.lyrics?.timelineOffset, Duration.zero);

        final updatedDb = await cacheRepo.getLyricsCache(cacheKey);
        expect(updatedDb?.syncedLyrics, newLrc);
        expect(updatedDb?.source, LyricsCacheSource.embedded);
        expect(updatedDb?.timelineOffsetMillis, 0);
        expect(updatedDb?.selectedTranslationLanguage, 'zh');
      },
    );

    test(
      'queue memory hit displays queued lyrics immediately, then updates UI, queue & DB when source changes',
      () async {
        const oldLrc = '[00:01.00]Old queued lrc';
        const newLrc = '[00:01.00]New sidecar lrc';
        final song = nextSong(
          lyrics: MusicLyric(
            id: LyricsIdUtils.fromLyricsText(oldLrc),
            syncedLines: LrcUtils.parseTimedLyrics(oldLrc),
            plainText: oldLrc,
            source: 'external',
          ),
        );
        final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
        await cacheRepo.saveLyricsCache(
          LyricsCacheRecord(
            cacheKey: cacheKey,
            source: LyricsCacheSource.external,
            isSynced: true,
            syncedLyrics: oldLrc,
            syncedLines: LrcUtils.parseTimedLyrics(oldLrc),
            timelineOffsetMillis: 0,
            updatedAtMillis: 100,
          ),
        );

        final probeGate = Completer<LyricSelectionResult?>();
        final lyricsService = _StubProbeLyricsService(
          db: db,
          cacheRepository: cacheRepo,
          onProbe: ({required query, cancelToken}) => probeGate.future,
        );
        final harness = buildHarness(
          initialSong: song,
          lyricsService: lyricsService,
        );

        await harness.coordinator.ensureLyricsForSong(song);

        expect(harness.getState().currentLyricsText, oldLrc);

        probeGate.complete(
          _selectionResult(source: 'local_lrc', lyricsText: newLrc),
        );
        await harness.coordinator.activeRevalidationFuture;

        expect(lyricsService.probeCount, 1);
        expect(harness.getState().currentLyricsText, newLrc);
        expect(harness.queue.first.lyrics?.plainText, newLrc);
        final updatedDb = await cacheRepo.getLyricsCache(cacheKey);
        expect(updatedDb?.syncedLyrics, newLrc);
      },
    );

    test(
      'cached lrclib upgrades when authoritative source is later available',
      () async {
        final song = nextSong();
        final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
        const onlineLrc = '[00:01.00]Online fallback line';
        const sidecarLrc = '[00:01.00]Added local sidecar line';

        await cacheRepo.saveLyricsCache(
          LyricsCacheRecord(
            cacheKey: cacheKey,
            source: LyricsCacheSource.lrclib,
            isSynced: true,
            syncedLyrics: onlineLrc,
            syncedLines: LrcUtils.parseTimedLyrics(onlineLrc),
            timelineOffsetMillis: 0,
            updatedAtMillis: 100,
          ),
        );

        final lyricsService = _StubProbeLyricsService(
          db: db,
          cacheRepository: cacheRepo,
          onProbe: ({required query, cancelToken}) async =>
              _selectionResult(source: 'local_lrc', lyricsText: sidecarLrc),
        );
        final harness = buildHarness(
          initialSong: song,
          lyricsService: lyricsService,
        );

        await harness.coordinator.ensureLyricsForSong(song);
        await harness.coordinator.activeRevalidationFuture;

        expect(lyricsService.probeCount, 1);
        expect(harness.getState().currentLyricsText, sidecarLrc);
        final updatedDb = await cacheRepo.getLyricsCache(cacheKey);
        expect(updatedDb?.source, LyricsCacheSource.external);
        expect(updatedDb?.syncedLyrics, sidecarLrc);
      },
    );

    test(
      'unchanged source content does not overwrite cache and preserves timelineOffsetMillis',
      () async {
        final song = nextSong();
        final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
        const lrc = '[00:01.00]Same line';

        await cacheRepo.saveLyricsCache(
          LyricsCacheRecord(
            cacheKey: cacheKey,
            source: LyricsCacheSource.external,
            isSynced: true,
            syncedLyrics: lrc,
            syncedLines: LrcUtils.parseTimedLyrics(lrc),
            timelineOffsetMillis: 450,
            updatedAtMillis: 12345,
          ),
        );

        final lyricsService = _StubProbeLyricsService(
          db: db,
          cacheRepository: cacheRepo,
          onProbe: ({required query, cancelToken}) async =>
              _selectionResult(source: 'remote_server', lyricsText: '$lrc\r\n'),
        );
        final harness = buildHarness(
          initialSong: song,
          lyricsService: lyricsService,
        );

        await harness.coordinator.ensureLyricsForSong(song);
        await harness.coordinator.activeRevalidationFuture;

        expect(lyricsService.probeCount, 1);
        final dbRecord = await cacheRepo.getLyricsCache(cacheKey);
        expect(dbRecord?.timelineOffsetMillis, 450);
        expect(dbRecord?.updatedAtMillis, 12345);
      },
    );

    test(
      'manualAdjust cache skips background revalidation completely',
      () async {
        final song = nextSong();
        final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
        const manualLrc = '[00:01.00]User edited lyrics';

        await cacheRepo.saveLyricsCache(
          LyricsCacheRecord(
            cacheKey: cacheKey,
            source: LyricsCacheSource.manualAdjust,
            isSynced: true,
            syncedLyrics: manualLrc,
            syncedLines: LrcUtils.parseTimedLyrics(manualLrc),
            timelineOffsetMillis: 0,
            updatedAtMillis: 100,
          ),
        );

        final lyricsService = _StubProbeLyricsService(
          db: db,
          cacheRepository: cacheRepo,
          onProbe: ({required query, cancelToken}) async => _selectionResult(
            source: 'embedded',
            lyricsText: '[00:01.00]Should not overwrite',
          ),
        );
        final harness = buildHarness(
          initialSong: song,
          lyricsService: lyricsService,
        );

        await harness.coordinator.ensureLyricsForSong(song);
        await harness.coordinator.activeRevalidationFuture;

        expect(lyricsService.probeCount, 0);
        expect(harness.getState().currentLyricsText, manualLrc);
      },
    );

    test(
      'aiGenerate and aiKaraoke caches skip background revalidation completely',
      () async {
        for (final aiSource in [
          LyricsCacheSource.aiGenerate,
          LyricsCacheSource.aiKaraoke,
        ]) {
          final song = nextSong();
          final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
          const aiLrc = '[00:01.00]AI generated line';

          await cacheRepo.saveLyricsCache(
            LyricsCacheRecord(
              cacheKey: cacheKey,
              source: aiSource,
              isSynced: true,
              syncedLyrics: aiLrc,
              syncedLines: LrcUtils.parseTimedLyrics(aiLrc),
              timelineOffsetMillis: 0,
              updatedAtMillis: 100,
            ),
          );

          final lyricsService = _StubProbeLyricsService(
            db: db,
            cacheRepository: cacheRepo,
            onProbe: ({required query, cancelToken}) async => _selectionResult(
              source: 'embedded',
              lyricsText: '[00:01.00]Should not overwrite',
            ),
          );
          final harness = buildHarness(
            initialSong: song,
            lyricsService: lyricsService,
          );

          await harness.coordinator.ensureLyricsForSong(song);
          await harness.coordinator.activeRevalidationFuture;

          expect(lyricsService.probeCount, 0);
          expect(harness.getState().currentLyricsText, aiLrc);
        }
      },
    );

    test(
      'explicit selected_lyric_source preference skips background revalidation even for external/embedded/lrclib',
      () async {
        for (final source in [
          LyricsCacheSource.external,
          LyricsCacheSource.embedded,
          LyricsCacheSource.lrclib,
        ]) {
          final song = nextSong();
          final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
          const cachedLrc = '[00:01.00]User chosen source';

          await cacheRepo.saveLyricsCache(
            LyricsCacheRecord(
              cacheKey: cacheKey,
              source: source,
              isSynced: true,
              syncedLyrics: cachedLrc,
              syncedLines: LrcUtils.parseTimedLyrics(cachedLrc),
              timelineOffsetMillis: 0,
              updatedAtMillis: 100,
            ),
          );

          SharedPreferences.setMockInitialValues({
            'selected_lyric_source_$cacheKey': source.dbValue,
          });

          final lyricsService = _StubProbeLyricsService(
            db: db,
            cacheRepository: cacheRepo,
            onProbe: ({required query, cancelToken}) async => _selectionResult(
              source: 'embedded',
              lyricsText: '[00:01.00]Should not overwrite',
            ),
          );
          final harness = buildHarness(
            initialSong: song,
            lyricsService: lyricsService,
          );

          await harness.coordinator.ensureLyricsForSong(song);
          await harness.coordinator.activeRevalidationFuture;

          expect(lyricsService.probeCount, 0);
          expect(harness.getState().currentLyricsText, cachedLrc);
        }
      },
    );

    test('probe returning null keeps existing cached lyrics intact', () async {
      final song = nextSong();
      final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
      const cachedLrc = '[00:01.00]Existing cached line';

      await cacheRepo.saveLyricsCache(
        LyricsCacheRecord(
          cacheKey: cacheKey,
          source: LyricsCacheSource.external,
          isSynced: true,
          syncedLyrics: cachedLrc,
          syncedLines: LrcUtils.parseTimedLyrics(cachedLrc),
          timelineOffsetMillis: 200,
          updatedAtMillis: 100,
        ),
      );

      final lyricsService = _StubProbeLyricsService(
        db: db,
        cacheRepository: cacheRepo,
        onProbe: ({required query, cancelToken}) async => null,
      );
      final harness = buildHarness(
        initialSong: song,
        lyricsService: lyricsService,
      );

      await harness.coordinator.ensureLyricsForSong(song);
      await harness.coordinator.activeRevalidationFuture;

      expect(lyricsService.probeCount, 1);
      expect(harness.getState().currentLyricsText, cachedLrc);
      final dbRecord = await cacheRepo.getLyricsCache(cacheKey);
      expect(dbRecord?.syncedLyrics, cachedLrc);
      expect(dbRecord?.timelineOffsetMillis, 200);
    });

    test(
      'switching songs while probe is in flight cancels/ignores stale probe result',
      () async {
        final songA = nextSong(title: 'Song A');
        final songB = nextSong(title: 'Song B');
        final keyA = ScannerPathUtils.normalizeLyricCacheKey(songA.path);
        final keyB = ScannerPathUtils.normalizeLyricCacheKey(songB.path);
        const lrcA = '[00:01.00]Cached A';
        const lrcB = '[00:01.00]Cached B';
        const updatedLrcA = '[00:01.00]Updated A';

        await cacheRepo.saveLyricsCache(
          LyricsCacheRecord(
            cacheKey: keyA,
            source: LyricsCacheSource.embedded,
            isSynced: true,
            syncedLyrics: lrcA,
            syncedLines: LrcUtils.parseTimedLyrics(lrcA),
            timelineOffsetMillis: 0,
            updatedAtMillis: 100,
          ),
        );
        await cacheRepo.saveLyricsCache(
          LyricsCacheRecord(
            cacheKey: keyB,
            source: LyricsCacheSource.embedded,
            isSynced: true,
            syncedLyrics: lrcB,
            syncedLines: LrcUtils.parseTimedLyrics(lrcB),
            timelineOffsetMillis: 0,
            updatedAtMillis: 100,
          ),
        );

        final probeAStarted = Completer<void>();
        final probeAGate = Completer<LyricSelectionResult?>();
        CancelToken? tokenA;

        final lyricsService = _StubProbeLyricsService(
          db: db,
          cacheRepository: cacheRepo,
          onProbe: ({required query, cancelToken}) {
            if (query.filePath == songA.path) {
              tokenA = cancelToken;
              if (!probeAStarted.isCompleted) {
                probeAStarted.complete();
              }
              return probeAGate.future;
            }
            return Future.value(
              _selectionResult(source: 'embedded', lyricsText: lrcB),
            );
          },
        );
        final harness = buildHarness(
          initialSong: songA,
          lyricsService: lyricsService,
        );

        await harness.coordinator.ensureLyricsForSong(songA);
        await probeAStarted.future;

        // 切到 songB，songA 的后台检查应被取消且后续结果被忽略
        harness.setCurrentSong(songB);
        await harness.coordinator.ensureLyricsForSong(songB);
        expect(tokenA?.isCancelled, isTrue);

        probeAGate.complete(
          _selectionResult(source: 'embedded', lyricsText: updatedLrcA),
        );
        await harness.coordinator.activeRevalidationFuture;

        expect(harness.getState().currentLyricsText, lrcB);
        final dbA = await cacheRepo.getLyricsCache(keyA);
        expect(dbA?.syncedLyrics, lrcA);
      },
    );
  });
}
