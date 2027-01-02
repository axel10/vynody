import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_ai_service.dart';
import 'package:vynody/player/lyrics/lyrics_cache_models.dart';
import 'package:vynody/player/lyrics/lyrics_cache_repository.dart';
import 'package:vynody/player/lyrics/lyrics_generation_result.dart';
import 'package:vynody/player/lyrics/lyrics_preheat_controller.dart';
import 'package:vynody/player/lyrics/lyrics_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/settings/settings_service.dart';

class _FakeLyricsCacheRepository extends Fake implements LyricsCacheRepository {
  final Map<String, LyricsCacheRecord> lyrics = {};
  final Map<String, List<LyricsTranslationCacheRecord>> translations = {};

  @override
  Future<LyricsCacheRecord?> getLyricsCache(String cacheKey) async {
    return lyrics[cacheKey];
  }

  @override
  Future<void> saveLyricsCache(LyricsCacheRecord record) async {
    lyrics[record.cacheKey] = record;
  }

  @override
  Future<List<LyricsTranslationCacheRecord>> getLyricsTranslationCaches(
    String cacheKey,
  ) async {
    return List.of(translations[cacheKey] ?? const []);
  }

  @override
  Future<void> saveLyricsTranslationCache(
    LyricsTranslationCacheRecord record,
  ) async {
    final list = translations.putIfAbsent(record.cacheKey, () => []);
    list.removeWhere((item) => item.languageCode == record.languageCode);
    list.add(record);
  }
}

class _FakeLyricsService extends Fake implements LyricsService {
  _FakeLyricsService(this._handler);

  final Future<LyricSelectionResult?> Function(
    LyricsQuery query,
    CancelToken? cancelToken,
  ) _handler;

  int callCount = 0;
  final List<String> fetchedPaths = [];

  @override
  Future<LyricSelectionResult?> fetchBestLyrics({
    required LyricsQuery query,
    bool debugLog = false,
    CancelToken? cancelToken,
  }) {
    callCount++;
    fetchedPaths.add(query.filePath);
    return _handler(query, cancelToken);
  }
}

class _FakeLyricsAiService extends Fake implements LyricsAiService {
  int generateCount = 0;
  int translateCount = 0;

  @override
  String get currentGenerationModelLabel => 'MockAI · gen-model';

  @override
  String get currentTranslationModelLabel => 'MockAI · trans-model';

  @override
  Future<LyricsGenerationResult> generateLyricsFromFile({
    required String filePath,
    String? songTitle,
    String? modelId,
    void Function(String? modelLabel)? onModelLabelChanged,
    void Function(double progress)? onUploadProgress,
    void Function(String stage)? onStageChanged,
    void Function(String partialText, bool isFinal)? onProgress,
    CancelToken? cancelToken,
  }) async {
    generateCount++;
    onStageChanged?.call('uploading');
    onUploadProgress?.call(0.5);
    onStageChanged?.call('generating');
    return LyricsGenerationResult.success('[00:01.00]AI line');
  }

  @override
  Future<String?> translateLyricsStream({
    required String lyrics,
    String targetLanguageCode = 'zh',
    void Function(List<String> translatedLines, String translatedText)? onProgress,
    void Function(String? modelLabel)? onModelLabelChanged,
    void Function(String stage)? onStageChanged,
    String? modelId,
    CancelToken? cancelToken,
  }) async {
    translateCount++;
    onStageChanged?.call('requesting');
    onStageChanged?.call('generating');
    onProgress?.call(['翻译行'], '翻译行');
    return null;
  }
}

class _FakeSettingsService extends Fake
    with ChangeNotifier
    implements SettingsService {
  @override
  LyricsAiModelSelection get translationPrimaryModel =>
      const LyricsAiModelSelection(
        provider: LyricsAiProvider.googleAiStudio,
        modelId: 'gemini-test',
      );
}

LyricSelectionResult _selectionResult(
  String lyricsText, {
  String source = 'lrclib',
}) {
  return LyricSelectionResult(
    track: LyricTrack(
      name: 'Track',
      syncedLyrics: lyricsText,
    ),
    fromGetApi: false,
    source: source,
    score: 90,
    breakdown: const LyricScoreBreakdown(
      title: 30,
      artist: 30,
      album: 10,
      duration: 10,
      lyricsQuality: 10,
      instrumentalPenalty: 0,
    ),
    durationDiffSeconds: 0,
    lyricsText: lyricsText,
    syncedLines: const [
      LyricLine(timestamp: Duration(seconds: 1), text: 'Hello'),
    ],
  );
}

MusicFile _song(String path, String title) => MusicFile(
      path: path,
      name: '$title.flac',
      title: title,
      artist: 'Artist',
      album: 'Album',
      durationMillis: 180000,
    );

ProviderContainer _makeContainer({
  required _FakeLyricsCacheRepository cacheRepo,
  required _FakeLyricsService lyricsService,
  required _FakeLyricsAiService aiService,
  String targetLang = 'zh',
  bool isPro = true,
}) {
  return ProviderContainer(
    overrides: [
      lyricsCacheRepositoryProvider.overrideWithValue(cacheRepo),
      lyricsServiceProvider.overrideWithValue(lyricsService),
      lyricsAiServiceProvider.overrideWithValue(aiService),
      settingsServiceProvider.overrideWith((_) => _FakeSettingsService()),
      lyricsTranslationLanguageCodeProvider.overrideWithValue(targetLang),
      isProUnlockedProvider.overrideWithValue(isPro),
      lyricsPreheatProvider.overrideWith(
        () => LyricsPreheatController(networkLookupDelay: Duration.zero),
      ),
    ],
  );
}

Future<LyricsPreheatSummary> _waitForSummary(
  ProviderContainer container, {
  int previousEventId = 0,
}) async {
  final existing = container.read(lyricsPreheatProvider).lastCompletedSummary;
  if (existing != null && existing.completedEventId > previousEventId) {
    return existing;
  }
  final completer = Completer<LyricsPreheatSummary>();
  final sub = container.listen<LyricsPreheatState>(
    lyricsPreheatProvider,
    (prev, next) {
      final summary = next.lastCompletedSummary;
      if (summary != null &&
          summary.completedEventId > previousEventId &&
          !completer.isCompleted) {
        completer.complete(summary);
      }
    },
  );
  try {
    return await completer.future.timeout(const Duration(seconds: 5));
  } finally {
    sub.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LyricsPreheatController', () {
    test('cache hit skips fetch and AI generation, translates only when missing', () async {
      final cacheRepo = _FakeLyricsCacheRepository();
      final song1 = _song('/music/s1.flac', 'Song 1');
      final song2 = _song('/music/s2.flac', 'Song 2');
      final key1 = ScannerPathUtils.normalizeLyricCacheKey(song1.path);
      final key2 = ScannerPathUtils.normalizeLyricCacheKey(song2.path);

      cacheRepo.lyrics[key1] = LyricsCacheRecord(
        cacheKey: key1,
        source: LyricsCacheSource.lrclib,
        isSynced: true,
        syncedLyrics: '[00:01.00]Cached line 1',
        syncedLines: const [
          LyricLine(timestamp: Duration(seconds: 1), text: 'Cached line 1'),
        ],
        timelineOffsetMillis: 0,
        updatedAtMillis: 1,
      );
      cacheRepo.lyrics[key2] = LyricsCacheRecord(
        cacheKey: key2,
        source: LyricsCacheSource.lrclib,
        isSynced: true,
        syncedLyrics: '[00:01.00]Cached line 2',
        syncedLines: const [
          LyricLine(timestamp: Duration(seconds: 1), text: 'Cached line 2'),
        ],
        timelineOffsetMillis: 0,
        updatedAtMillis: 1,
      );
      cacheRepo.translations[key2] = [
        LyricsTranslationCacheRecord(
          cacheKey: key2,
          languageCode: 'zh',
          translatedText: '已有译文',
          translatedLines: ['已有译文'],
          provider: 'google_ai_studio',
          updatedAtMillis: 1,
        ),
      ];

      final lyricsService = _FakeLyricsService((_, _) async => null);
      final aiService = _FakeLyricsAiService();
      final container = _makeContainer(
        cacheRepo: cacheRepo,
        lyricsService: lyricsService,
        aiService: aiService,
      );
      addTearDown(container.dispose);

      container.read(lyricsPreheatProvider.notifier).enqueue(
            songs: [song1, song2],
            useAiFallback: true,
            generateTranslation: true,
          );
      final summary = await _waitForSummary(container);

      expect(lyricsService.callCount, 0);
      expect(aiService.generateCount, 0);
      expect(aiService.translateCount, 1);
      expect(summary.translatedCount, 1);
      expect(summary.skippedCount, 1);
      expect(cacheRepo.translations[key1], isNotEmpty);
    });

    test('standard lookup hit persists bilingual embedded translation and skips AI generation', () async {
      final cacheRepo = _FakeLyricsCacheRepository();
      final song = _song('/music/bilingual.flac', 'Bilingual');
      final key = ScannerPathUtils.normalizeLyricCacheKey(song.path);
      final bilingualLrc =
          '[00:01.00]Hello world\n[00:01.00]你好世界\n[00:05.00]Goodbye\n[00:05.00]再见';

      final lyricsService = _FakeLyricsService(
        (_, _) async => _selectionResult(bilingualLrc, source: 'embedded'),
      );
      final aiService = _FakeLyricsAiService();
      final container = _makeContainer(
        cacheRepo: cacheRepo,
        lyricsService: lyricsService,
        aiService: aiService,
      );
      addTearDown(container.dispose);

      container.read(lyricsPreheatProvider.notifier).enqueue(
            songs: [song],
            useAiFallback: true,
            generateTranslation: true,
          );
      final summary = await _waitForSummary(container);

      expect(summary.fetchedCount, 1);
      expect(summary.aiGeneratedCount, 0);
      expect(aiService.generateCount, 0);
      expect(cacheRepo.lyrics[key]?.source, LyricsCacheSource.embedded);
      expect(cacheRepo.translations[key], isNotEmpty);
    });

    test('lookup miss with useAiFallback runs AI generation and optional translation', () async {
      final cacheRepo = _FakeLyricsCacheRepository();
      final song = _song('/music/missing.flac', 'Missing');
      final key = ScannerPathUtils.normalizeLyricCacheKey(song.path);

      final lyricsService = _FakeLyricsService((_, _) async => null);
      final aiService = _FakeLyricsAiService();
      final container = _makeContainer(
        cacheRepo: cacheRepo,
        lyricsService: lyricsService,
        aiService: aiService,
      );
      addTearDown(container.dispose);

      container.read(lyricsPreheatProvider.notifier).enqueue(
            songs: [song],
            useAiFallback: true,
            generateTranslation: true,
          );
      final summary = await _waitForSummary(container);

      expect(lyricsService.callCount, 1);
      expect(aiService.generateCount, 1);
      expect(aiService.translateCount, 1);
      expect(summary.aiGeneratedCount, 1);
      expect(summary.translatedCount, 1);
      expect(cacheRepo.lyrics[key]?.source, LyricsCacheSource.aiGenerate);
      expect(cacheRepo.translations[key]?.single.languageCode, 'zh-cn');
      expect(summary.processedCount, 1);
    });

    test('lookup miss with useAiFallback false skips AI and counts noLyrics', () async {
      final cacheRepo = _FakeLyricsCacheRepository();
      final song = _song('/music/no_ai.flac', 'NoAi');

      final lyricsService = _FakeLyricsService((_, _) async => null);
      final aiService = _FakeLyricsAiService();
      final container = _makeContainer(
        cacheRepo: cacheRepo,
        lyricsService: lyricsService,
        aiService: aiService,
      );
      addTearDown(container.dispose);

      container.read(lyricsPreheatProvider.notifier).enqueue(
            songs: [song],
            useAiFallback: false,
            generateTranslation: true,
          );
      final summary = await _waitForSummary(container);

      expect(aiService.generateCount, 0);
      expect(aiService.translateCount, 0);
      expect(summary.noLyricsCount, 1);
      expect(summary.failedCount, 0);
    });

    test('deduplicates and appends new songs while running', () async {
      final cacheRepo = _FakeLyricsCacheRepository();
      final song1 = _song('/music/a.flac', 'A');
      final song2 = _song('/music/b.flac', 'B');
      final song3 = _song('/music/c.flac', 'C');
      final gate = Completer<void>();

      final lyricsService = _FakeLyricsService((query, _) async {
        if (query.filePath == song1.path) {
          await gate.future;
        }
        return _selectionResult('[00:01.00]Lyric for ${query.title}');
      });
      final aiService = _FakeLyricsAiService();
      final container = _makeContainer(
        cacheRepo: cacheRepo,
        lyricsService: lyricsService,
        aiService: aiService,
      );
      addTearDown(container.dispose);

      final notifier = container.read(lyricsPreheatProvider.notifier);
      expect(
        notifier.enqueue(
          songs: [song1, song1, song2],
          useAiFallback: false,
          generateTranslation: false,
        ),
        2,
      );
      await Future<void>.delayed(Duration.zero);

      expect(
        notifier.enqueue(
          songs: [song2, song3],
          useAiFallback: false,
          generateTranslation: false,
        ),
        1,
      );
      expect(container.read(lyricsPreheatProvider).totalCount, 3);

      gate.complete();
      final summary = await _waitForSummary(container);
      expect(summary.totalCount, 3);
      expect(summary.fetchedCount, 3);
    });

    test('cancel aborts active token, clears remaining queue, and sets cancelled true', () async {
      final cacheRepo = _FakeLyricsCacheRepository();
      final song1 = _song('/music/c1.flac', 'C1');
      final song2 = _song('/music/c2.flac', 'C2');
      CancelToken? capturedToken;
      final started = Completer<void>();
      final waitForCancel = Completer<void>();

      final lyricsService = _FakeLyricsService((query, cancelToken) async {
        capturedToken = cancelToken;
        cancelToken?.whenCancel.then((_) {
          if (!waitForCancel.isCompleted) waitForCancel.complete();
        });
        if (!started.isCompleted) started.complete();
        await waitForCancel.future;
        return null;
      });
      final aiService = _FakeLyricsAiService();
      final container = _makeContainer(
        cacheRepo: cacheRepo,
        lyricsService: lyricsService,
        aiService: aiService,
      );
      addTearDown(container.dispose);

      final notifier = container.read(lyricsPreheatProvider.notifier);
      notifier.enqueue(
        songs: [song1, song2],
        useAiFallback: false,
        generateTranslation: false,
      );
      await started.future;

      notifier.cancel();
      final summary = await _waitForSummary(container);

      expect(capturedToken?.isCancelled, isTrue);
      expect(summary.cancelled, isTrue);
      expect(summary.processedCount, 0);
      expect(lyricsService.callCount, 1);
      expect(container.read(lyricsPreheatProvider).isRunning, isFalse);
    });

    test('per-song failure does not abort subsequent songs', () async {
      final cacheRepo = _FakeLyricsCacheRepository();
      final badSong = _song('/music/bad.flac', 'Bad');
      final goodSong = _song('/music/good.flac', 'Good');

      final lyricsService = _FakeLyricsService((query, _) async {
        if (query.filePath == badSong.path) {
          throw Exception('network error');
        }
        return _selectionResult('[00:01.00]Good lyric');
      });
      final aiService = _FakeLyricsAiService();
      final container = _makeContainer(
        cacheRepo: cacheRepo,
        lyricsService: lyricsService,
        aiService: aiService,
      );
      addTearDown(container.dispose);

      container.read(lyricsPreheatProvider.notifier).enqueue(
            songs: [badSong, goodSong],
            useAiFallback: false,
            generateTranslation: false,
          );
      final summary = await _waitForSummary(container);

      expect(summary.failedCount, 1);
      expect(summary.fetchedCount, 1);
      expect(summary.cancelled, isFalse);
    });
  });
}
