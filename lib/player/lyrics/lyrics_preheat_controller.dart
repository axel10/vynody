import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart' show CancelToken, DioException;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_ai_service.dart';
import 'package:vynody/player/lyrics/lyrics_cache_models.dart';
import 'package:vynody/player/lyrics/lyrics_generation_phase.dart';
import 'package:vynody/player/lyrics/lyrics_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/lyrics/timeline/lyrics_timeline.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/language_code_utils.dart';
import 'package:vynody/utils/lrc_utils.dart';

enum LyricsPreheatStep { idle, fetching, generating, translating }

class LyricsPreheatTaskItem {
  const LyricsPreheatTaskItem({
    required this.song,
    required this.useAiFallback,
    required this.generateTranslation,
  });

  final MusicFile song;
  final bool useAiFallback;
  final bool generateTranslation;
}

class LyricsPreheatSummary {
  const LyricsPreheatSummary({
    required this.totalCount,
    required this.processedCount,
    required this.fetchedCount,
    required this.aiGeneratedCount,
    required this.translatedCount,
    required this.skippedCount,
    required this.noLyricsCount,
    required this.failedCount,
    required this.cancelled,
    required this.completedEventId,
  });

  final int totalCount;
  final int processedCount;
  final int fetchedCount;
  final int aiGeneratedCount;
  final int translatedCount;
  final int skippedCount;
  final int noLyricsCount;
  final int failedCount;
  final bool cancelled;
  final int completedEventId;
}

class LyricsPreheatPreviewStats {
  const LyricsPreheatPreviewStats({
    required this.totalCount,
    required this.cachedLyricsCount,
    required this.missingLyricsCount,
    required this.missingTranslationCount,
  });

  final int totalCount;
  final int cachedLyricsCount;
  final int missingLyricsCount;
  final int missingTranslationCount;
}

class LyricsPreheatState {
  const LyricsPreheatState({
    this.isRunning = false,
    this.totalCount = 0,
    this.processedCount = 0,
    this.pendingCount = 0,
    this.currentSong,
    this.currentStep = LyricsPreheatStep.idle,
    this.generationPhase = LyricsGenerationPhase.idle,
    this.generationProgress = 0.0,
    this.modelLabel = '',
    this.retryAttempt = 0,
    this.maxRetryCount = LyricsAiService.maxGenerationRetries,
    this.lastCompletedSummary,
  });

  final bool isRunning;
  final int totalCount;
  final int processedCount;
  final int pendingCount;
  final MusicFile? currentSong;
  final LyricsPreheatStep currentStep;
  final LyricsGenerationPhase generationPhase;
  final double generationProgress;
  final String modelLabel;
  final int retryAttempt;
  final int maxRetryCount;
  final LyricsPreheatSummary? lastCompletedSummary;

  LyricsPreheatState copyWith({
    bool? isRunning,
    int? totalCount,
    int? processedCount,
    int? pendingCount,
    MusicFile? currentSong,
    bool clearCurrentSong = false,
    LyricsPreheatStep? currentStep,
    LyricsGenerationPhase? generationPhase,
    double? generationProgress,
    String? modelLabel,
    int? retryAttempt,
    int? maxRetryCount,
    LyricsPreheatSummary? lastCompletedSummary,
  }) {
    return LyricsPreheatState(
      isRunning: isRunning ?? this.isRunning,
      totalCount: totalCount ?? this.totalCount,
      processedCount: processedCount ?? this.processedCount,
      pendingCount: pendingCount ?? this.pendingCount,
      currentSong: clearCurrentSong ? null : (currentSong ?? this.currentSong),
      currentStep: currentStep ?? this.currentStep,
      generationPhase: generationPhase ?? this.generationPhase,
      generationProgress: generationProgress ?? this.generationProgress,
      modelLabel: modelLabel ?? this.modelLabel,
      retryAttempt: retryAttempt ?? this.retryAttempt,
      maxRetryCount: maxRetryCount ?? this.maxRetryCount,
      lastCompletedSummary: lastCompletedSummary ?? this.lastCompletedSummary,
    );
  }
}

/// Deduplicates songs by normalized lyric cache key, skipping empty paths.
List<MusicFile> deduplicateSongsForPreheat(List<MusicFile> songs) {
  final seen = <String>{};
  final result = <MusicFile>[];
  for (final song in songs) {
    final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
    if (cacheKey.isEmpty || !seen.add(cacheKey)) {
      continue;
    }
    result.add(song);
  }
  return result;
}

class LyricsPreheatController extends Notifier<LyricsPreheatState> {
  LyricsPreheatController({
    this.networkLookupDelay = const Duration(milliseconds: 150),
  });

  final Duration networkLookupDelay;

  final Queue<LyricsPreheatTaskItem> _queue = Queue<LyricsPreheatTaskItem>();
  final Set<String> _queuedOrActiveKeys = <String>{};

  bool _isLoopRunning = false;
  bool _isProcessingItem = false;
  bool _cancelRequested = false;
  CancelToken? _activeCancelToken;

  int _completedEventSerial = 0;
  int _fetchedCount = 0;
  int _aiGeneratedCount = 0;
  int _translatedCount = 0;
  int _skippedCount = 0;
  int _noLyricsCount = 0;
  int _failedCount = 0;
  int _processedCount = 0;
  int _totalCount = 0;

  @override
  LyricsPreheatState build() {
    ref.onDispose(() {
      _cancelRequested = true;
      _activeCancelToken?.cancel('LyricsPreheatController disposed');
      _activeCancelToken = null;
      _queue.clear();
      _queuedOrActiveKeys.clear();
    });
    return const LyricsPreheatState();
  }

  Future<LyricsPreheatPreviewStats> inspectSongs(List<MusicFile> songs) async {
    final uniqueSongs = deduplicateSongsForPreheat(songs);
    final cacheRepo = ref.read(lyricsCacheRepositoryProvider);
    final targetLanguage = LanguageCodeUtils.normalizeLanguageCode(
      ref.read(lyricsTranslationLanguageCodeProvider),
    );

    var cachedLyricsCount = 0;
    var missingLyricsCount = 0;
    var missingTranslationCount = 0;

    for (final song in uniqueSongs) {
      final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
      final cached = await cacheRepo.getLyricsCache(cacheKey);
      final hasLyrics = _hasValidLyricsRecord(cached);
      if (hasLyrics) {
        cachedLyricsCount++;
      } else {
        missingLyricsCount++;
      }

      if (targetLanguage.isEmpty) {
        continue;
      }

      final effectiveTarget = LanguageCodeUtils.normalizeLanguageCode(
        (cached?.selectedTranslationLanguage.trim().isNotEmpty ?? false)
            ? cached!.selectedTranslationLanguage
            : targetLanguage,
      );
      if (effectiveTarget.isEmpty) {
        continue;
      }

      final translations = await cacheRepo.getLyricsTranslationCaches(cacheKey);
      if (!_hasTranslationForLanguage(translations, effectiveTarget)) {
        missingTranslationCount++;
      }
    }

    return LyricsPreheatPreviewStats(
      totalCount: uniqueSongs.length,
      cachedLyricsCount: cachedLyricsCount,
      missingLyricsCount: missingLyricsCount,
      missingTranslationCount: missingTranslationCount,
    );
  }

  int enqueue({
    required List<MusicFile> songs,
    required bool useAiFallback,
    required bool generateTranslation,
  }) {
    final uniqueSongs = deduplicateSongsForPreheat(songs);
    final itemsToAdd = <LyricsPreheatTaskItem>[];

    for (final song in uniqueSongs) {
      final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
      if (_queuedOrActiveKeys.add(cacheKey)) {
        itemsToAdd.add(
          LyricsPreheatTaskItem(
            song: song,
            useAiFallback: useAiFallback,
            generateTranslation: generateTranslation,
          ),
        );
      }
    }

    if (itemsToAdd.isEmpty) {
      return 0;
    }

    _queue.addAll(itemsToAdd);

    if (!_isLoopRunning) {
      _resetRunCounters();
      _totalCount = itemsToAdd.length;
      _cancelRequested = false;
      state = state.copyWith(
        isRunning: true,
        totalCount: _totalCount,
        processedCount: 0,
        pendingCount: _queue.length,
        currentStep: LyricsPreheatStep.fetching,
        generationPhase: LyricsGenerationPhase.idle,
        generationProgress: 0.0,
        modelLabel: '',
        retryAttempt: 0,
        maxRetryCount: LyricsAiService.maxGenerationRetries,
      );
      unawaited(_runLoop());
    } else {
      _totalCount += itemsToAdd.length;
      state = state.copyWith(
        totalCount: _totalCount,
        pendingCount: _queue.length + (_isProcessingItem ? 1 : 0),
      );
    }

    return itemsToAdd.length;
  }

  void cancel() {
    if (!state.isRunning && !_isLoopRunning) {
      return;
    }
    _cancelRequested = true;
    _activeCancelToken?.cancel('User cancelled lyrics preheat');
    _queue.clear();
  }

  void _resetRunCounters() {
    _fetchedCount = 0;
    _aiGeneratedCount = 0;
    _translatedCount = 0;
    _skippedCount = 0;
    _noLyricsCount = 0;
    _failedCount = 0;
    _processedCount = 0;
    _totalCount = 0;
  }

  Future<void> _runLoop() async {
    if (_isLoopRunning) return;
    _isLoopRunning = true;

    try {
      while (_queue.isNotEmpty && !_cancelRequested && ref.mounted) {
        final item = _queue.removeFirst();
        final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(item.song.path);
        _isProcessingItem = true;

        var usedNetwork = false;
        try {
          if (ref.mounted) {
            state = state.copyWith(
              isRunning: true,
              totalCount: _totalCount,
              processedCount: _processedCount,
              pendingCount: _queue.length + 1,
              currentSong: item.song,
              currentStep: LyricsPreheatStep.fetching,
              generationPhase: LyricsGenerationPhase.idle,
              generationProgress: 0.0,
              modelLabel: '',
              retryAttempt: 0,
              maxRetryCount: LyricsAiService.maxGenerationRetries,
            );
          }

          usedNetwork = await _processItem(item);
        } catch (error) {
          if (_cancelRequested ||
              (error is DioException && CancelToken.isCancel(error))) {
            break;
          }
          _failedCount++;
          debugPrint(
            '[LyricsPreheat] Failed processing "${item.song.displayName}": $error',
          );
        } finally {
          _isProcessingItem = false;
          _queuedOrActiveKeys.remove(cacheKey);
          if (!_cancelRequested) {
            _processedCount++;
          }
        }

        if (_cancelRequested || !ref.mounted) {
          break;
        }

        state = state.copyWith(
          processedCount: _processedCount,
          pendingCount: _queue.length,
        );

        if (usedNetwork &&
            networkLookupDelay > Duration.zero &&
            _queue.isNotEmpty &&
            !_cancelRequested &&
            ref.mounted) {
          await Future<void>.delayed(networkLookupDelay);
        }
      }
    } finally {
      final wasCancelled = _cancelRequested;
      _activeCancelToken = null;
      _queue.clear();
      _queuedOrActiveKeys.clear();
      _isProcessingItem = false;
      _isLoopRunning = false;
      _cancelRequested = false;

      if (ref.mounted) {
        final summary = LyricsPreheatSummary(
          totalCount: _totalCount,
          processedCount: _processedCount,
          fetchedCount: _fetchedCount,
          aiGeneratedCount: _aiGeneratedCount,
          translatedCount: _translatedCount,
          skippedCount: _skippedCount,
          noLyricsCount: _noLyricsCount,
          failedCount: _failedCount,
          cancelled: wasCancelled,
          completedEventId: ++_completedEventSerial,
        );
        state = LyricsPreheatState(
          isRunning: false,
          totalCount: 0,
          processedCount: 0,
          pendingCount: 0,
          lastCompletedSummary: summary,
        );
      }
    }
  }

  /// Processes a single song through cache -> standard lookup -> optional AI
  /// generation -> optional AI translation. Returns true if an online lyrics
  /// lookup was made (used to apply gentle pacing between requests).
  Future<bool> _processItem(LyricsPreheatTaskItem item) async {
    final song = item.song;
    final cacheKey = ScannerPathUtils.normalizeLyricCacheKey(song.path);
    if (cacheKey.isEmpty) {
      _skippedCount++;
      return false;
    }

    final cacheRepo = ref.read(lyricsCacheRepositoryProvider);
    final lyricsService = ref.read(lyricsServiceProvider);
    final lyricsAiService = ref.read(lyricsAiServiceProvider);
    final aiQueue = ref.read(lyricsAiTaskQueueProvider);
    final settingsService = ref.read(settingsServiceProvider);

    final songCancelToken = CancelToken();
    _activeCancelToken = songCancelToken;

    try {
      final meta = await _resolveQueryMetadata(song);
      if (_cancelRequested || !ref.mounted) return false;

      final query = LyricsQuery(
        filePath: song.path,
        fileName: song.name,
        title: meta.title,
        artist: meta.artist,
        album: meta.album,
        duration: meta.duration,
      );

      final cached = await cacheRepo.getLyricsCache(cacheKey);
      if (_cancelRequested || !ref.mounted) return false;

      var resolvedLyricsText = '';
      var resolvedSyncedLines = const <LyricLine>[];
      var selectedTranslationLang = cached?.selectedTranslationLanguage ?? '';
      var hadLyricsInitially = false;
      var didWorkOnSong = false;
      var usedNetwork = false;
      var songFailed = false;

      if (_hasValidLyricsRecord(cached)) {
        hadLyricsInitially = true;
        resolvedLyricsText = _lyricsTextFromRecord(cached!);
        resolvedSyncedLines = cached.syncedLines;
        final parsedCached = LrcUtils.parseLyricsWithTranslation(
          resolvedLyricsText,
        );
        if (parsedCached.hasTranslation) {
          final appLang = LanguageCodeUtils.currentAppLanguageCode().isNotEmpty
              ? LanguageCodeUtils.currentAppLanguageCode()
              : 'zh';
          await _persistEmbeddedTranslationIfAbsent(
            cacheKey: cacheKey,
            languageCode: appLang,
            translatedLines: parsedCached.translatedLines!,
          );
        }
      } else {
        final result = await lyricsService.fetchBestLyrics(
          query: query,
          cancelToken: songCancelToken,
        );
        if (_cancelRequested || !ref.mounted) return false;

        if (result == null ||
            LyricsCacheSource.fromExternalSourceTag(result.source) ==
                LyricsCacheSource.lrclib) {
          usedNetwork = true;
        }

        final rawLyricsText = result?.lyricsText ?? '';
        if (result != null && rawLyricsText.trim().isNotEmpty) {
          final parsedResult = LrcUtils.parseLyricsWithTranslation(
            rawLyricsText,
          );
          final effectiveSyncedLines = _buildLyricsLines(
            parsedResult.syncedLines.isNotEmpty
                ? parsedResult.syncedLines
                : result.syncedLines,
            rawLyricsText,
          );

          final unifiedRecord = LyricsCacheRecord(
            cacheKey: query.cacheKey,
            source: LyricsCacheSource.fromExternalSourceTag(result.source),
            isSynced: effectiveSyncedLines.any((line) => line.isTimed),
            syncedLyrics: rawLyricsText,
            syncedLines: effectiveSyncedLines,
            timelineOffsetMillis: result.timelineOffset.inMilliseconds,
            updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
          );
          await cacheRepo.saveLyricsCache(unifiedRecord);

          if (parsedResult.hasTranslation) {
            final appLang =
                LanguageCodeUtils.currentAppLanguageCode().isNotEmpty
                ? LanguageCodeUtils.currentAppLanguageCode()
                : 'zh';
            await _persistEmbeddedTranslationIfAbsent(
              cacheKey: query.cacheKey,
              languageCode: appLang,
              translatedLines: parsedResult.translatedLines!,
            );
          }

          try {
            await LyricsTimelineService.instance.ensureInitialSnapshot(
              cacheKey: song.path,
              lyrics: rawLyricsText,
              translation: parsedResult.translatedLines?.join('\n'),
              timelineOffsetMillis: result.timelineOffset.inMilliseconds,
              description: _timelineSourceLabel(result.source),
            );
          } catch (e) {
            debugPrint(
              '[LyricsPreheat] Failed to record initial timeline snapshot: $e',
            );
          }

          resolvedLyricsText = rawLyricsText;
          resolvedSyncedLines = effectiveSyncedLines;
          _fetchedCount++;
          didWorkOnSong = true;
        }
      }

      if (_cancelRequested || !ref.mounted) return usedNetwork;

      final canUseAi =
          AppFeatures.enableAi && ref.read(isProUnlockedProvider);

      if (resolvedLyricsText.trim().isEmpty && item.useAiFallback && canUseAi) {
        final generated = await aiQueue.enqueue(() async {
          if (_cancelRequested || songCancelToken.isCancelled || !ref.mounted) {
            return null;
          }
          state = state.copyWith(
            currentStep: LyricsPreheatStep.generating,
            generationPhase: LyricsGenerationPhase.uploading,
            generationProgress: 0.0,
            modelLabel: lyricsAiService.currentGenerationModelLabel,
            retryAttempt: 0,
            maxRetryCount: LyricsAiService.maxGenerationRetries,
          );

          final result = await lyricsAiService.generateLyricsFromFile(
            filePath: song.path,
            songTitle: meta.title,
            onModelLabelChanged: (modelLabel) {
              if (!ref.mounted || _cancelRequested) return;
              state = state.copyWith(modelLabel: modelLabel ?? '');
            },
            onUploadProgress: (progress) {
              if (!ref.mounted || _cancelRequested) return;
              state = state.copyWith(
                generationPhase: LyricsGenerationPhase.uploading,
                generationProgress: progress.clamp(0.0, 1.0),
              );
            },
            onStageChanged: (stage) {
              if (!ref.mounted || _cancelRequested) return;
              final nextPhase = _phaseFromStage(stage);
              final nextRetry = stage == 'retrying'
                  ? state.retryAttempt + 1
                  : state.retryAttempt;
              state = state.copyWith(
                generationPhase: nextPhase,
                generationProgress: _progressForStage(stage),
                retryAttempt: nextRetry,
              );
            },
            cancelToken: songCancelToken,
          );
          return result;
        });

        if (_cancelRequested || songCancelToken.isCancelled || !ref.mounted) {
          return false;
        }

        usedNetwork = false;
        if (generated != null &&
            generated.isSuccess &&
            (generated.text?.trim().isNotEmpty ?? false)) {
          final normalizedText = generated.text!.trim();
          final parsedLines = LrcUtils.parseTimedLyrics(normalizedText);
          final effectiveLines = parsedLines.isNotEmpty
              ? parsedLines
              : _buildLyricsLines(const [], normalizedText);
          final isSynced = effectiveLines.any((line) => line.isTimed);

          final record = LyricsCacheRecord(
            cacheKey: query.cacheKey,
            source: LyricsCacheSource.aiGenerate,
            isSynced: isSynced,
            syncedLyrics: normalizedText,
            syncedLines: effectiveLines,
            timelineOffsetMillis: 0,
            updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
          );
          await cacheRepo.saveLyricsCache(record);

          try {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(
              'selected_lyric_source_${record.cacheKey}',
              record.source.dbValue,
            );
          } catch (e) {
            debugPrint(
              '[LyricsPreheat] Failed to save selected lyric source pref: $e',
            );
          }

          try {
            await LyricsTimelineService.instance.recordSnapshot(
              cacheKey: song.path,
              actionType: LyricsTimelineActionType.aiGenerate,
              description: 'AI Generated',
              lyrics: normalizedText,
              timelineOffsetMillis: 0,
            );
          } catch (e) {
            debugPrint(
              '[LyricsPreheat] Failed to record AI timeline snapshot: $e',
            );
          }

          resolvedLyricsText = normalizedText;
          resolvedSyncedLines = effectiveLines;
          _aiGeneratedCount++;
          didWorkOnSong = true;
        } else {
          _failedCount++;
          songFailed = true;
          didWorkOnSong = true;
        }
      }

      if (resolvedLyricsText.trim().isEmpty) {
        if (!songFailed && !_cancelRequested) {
          _noLyricsCount++;
        }
        return usedNetwork;
      }

      if (item.generateTranslation && canUseAi && !_cancelRequested) {
        final targetLanguage = LanguageCodeUtils.normalizeLanguageCode(
          selectedTranslationLang.trim().isNotEmpty
              ? selectedTranslationLang
              : ref.read(lyricsTranslationLanguageCodeProvider),
        );
        if (targetLanguage.isNotEmpty) {
          final existingTranslations = await cacheRepo
              .getLyricsTranslationCaches(cacheKey);
          if (_cancelRequested || !ref.mounted) return false;

          if (!_hasTranslationForLanguage(
            existingTranslations,
            targetLanguage,
          )) {
            final sourceLyrics = _lyricsSourceForTranslation(
              resolvedLyricsText,
              resolvedSyncedLines,
            );
            if (sourceLyrics.isNotEmpty) {
              final outcome = await aiQueue.enqueue(() async {
                if (_cancelRequested ||
                    songCancelToken.isCancelled ||
                    !ref.mounted) {
                  return (
                    errorMessage: 'cancelled',
                    translatedLines: const <String>[],
                    translatedText: '',
                  );
                }

                state = state.copyWith(
                  currentStep: LyricsPreheatStep.translating,
                  generationPhase: LyricsGenerationPhase.requesting,
                  generationProgress: 0.0,
                  modelLabel: lyricsAiService.currentTranslationModelLabel,
                  retryAttempt: 0,
                  maxRetryCount: LyricsAiService.maxGenerationRetries,
                );

                var latestLines = const <String>[];
                var latestText = '';
                final errorMessage = await lyricsAiService
                    .translateLyricsStream(
                      lyrics: sourceLyrics,
                      targetLanguageCode: targetLanguage,
                      onModelLabelChanged: (modelLabel) {
                        if (!ref.mounted || _cancelRequested) return;
                        state = state.copyWith(modelLabel: modelLabel ?? '');
                      },
                      onStageChanged: (stage) {
                        if (!ref.mounted || _cancelRequested) return;
                        final nextPhase = switch (stage) {
                          'requesting' => LyricsGenerationPhase.requesting,
                          'generating' => LyricsGenerationPhase.generating,
                          _ => state.generationPhase,
                        };
                        state = state.copyWith(
                          generationPhase: nextPhase,
                          generationProgress: _progressForStage(stage),
                        );
                      },
                      onProgress: (lines, text) {
                        latestLines = lines;
                        latestText = text;
                      },
                      cancelToken: songCancelToken,
                    );

                return (
                  errorMessage: errorMessage,
                  translatedLines: latestLines,
                  translatedText: latestText,
                );
              });

              if (_cancelRequested ||
                  songCancelToken.isCancelled ||
                  !ref.mounted) {
                return false;
              }

              usedNetwork = false;
              final hasContent =
                  outcome.translatedLines.any(
                    (line) => line.trim().isNotEmpty,
                  ) ||
                  outcome.translatedText.trim().isNotEmpty;
              if (outcome.errorMessage == null && hasContent) {
                final normalizedLines = outcome.translatedLines
                    .map((line) => line.trim())
                    .toList(growable: false);
                await cacheRepo.saveLyricsTranslationCache(
                  LyricsTranslationCacheRecord(
                    cacheKey: cacheKey,
                    languageCode: targetLanguage,
                    translatedText: outcome.translatedText,
                    translatedLines: normalizedLines,
                    provider: settingsService
                        .translationPrimaryModel
                        .provider
                        .storageValue,
                    updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
                  ),
                );
                _translatedCount++;
                didWorkOnSong = true;
              } else if (outcome.errorMessage != 'cancelled') {
                _failedCount++;
                didWorkOnSong = true;
              }
            }
          }
        }
      }

      if (hadLyricsInitially && !didWorkOnSong && !_cancelRequested) {
        _skippedCount++;
      }

      return usedNetwork;
    } finally {
      if (_activeCancelToken == songCancelToken) {
        _activeCancelToken = null;
      }
    }
  }

  Future<({String title, String? artist, String? album, Duration? duration})>
  _resolveQueryMetadata(MusicFile song) async {
    var title = _normalizedField(song.title);
    var artist = _normalizedField(song.artist);
    var album = _normalizedField(song.album);
    Duration? duration = (song.durationMillis != null && song.durationMillis! > 0)
        ? Duration(milliseconds: song.durationMillis!)
        : null;

    if (title == null || artist == null || album == null || duration == null) {
      try {
        final db = ref.read(lyricsControllerDependenciesProvider).db;
        final dbMetadata = await db.getSongMetadata(song.path);
        if (dbMetadata != null) {
          title ??= _normalizedField(dbMetadata.title);
          artist ??= _normalizedField(dbMetadata.artist);
          album ??= _normalizedField(dbMetadata.album);
          if (duration == null &&
              dbMetadata.duration != null &&
              dbMetadata.duration! > 0) {
            duration = Duration(milliseconds: dbMetadata.duration!);
          }
        }
      } catch (e) {
        debugPrint('[LyricsPreheat] Failed to read DB metadata: $e');
      }
    }

    if ((title == null ||
            artist == null ||
            album == null ||
            duration == null) &&
        !RemoteMediaResolver.isRemoteUri(song.path)) {
      try {
        final fileMetadata = await MetadataHelper.readMetadataFromFile(
          song.path,
        );
        if (fileMetadata != null) {
          title ??= _normalizedField(fileMetadata.title);
          artist ??= _normalizedField(fileMetadata.artist);
          album ??= _normalizedField(fileMetadata.album);
          if (duration == null &&
              fileMetadata.duration != null &&
              fileMetadata.duration! > 0) {
            duration = Duration(milliseconds: fileMetadata.duration!);
          }
        }
      } catch (e) {
        debugPrint('[LyricsPreheat] Failed to read file metadata: $e');
      }
    }

    final fallbackTitle = song.displayName.trim().isNotEmpty
        ? song.displayName.trim()
        : song.name.trim();

    return (
      title: title ?? fallbackTitle,
      artist: artist,
      album: album,
      duration: duration,
    );
  }

  Future<void> _persistEmbeddedTranslationIfAbsent({
    required String cacheKey,
    required String languageCode,
    required List<String> translatedLines,
  }) async {
    if (cacheKey.isEmpty || translatedLines.isEmpty) return;
    try {
      final cacheRepo = ref.read(lyricsCacheRepositoryProvider);
      final existing = await cacheRepo.getLyricsTranslationCaches(cacheKey);
      if (_hasTranslationForLanguage(existing, languageCode)) {
        return;
      }
      await cacheRepo.saveLyricsTranslationCache(
        LyricsTranslationCacheRecord(
          cacheKey: cacheKey,
          languageCode: languageCode,
          translatedText: translatedLines.join('\n'),
          translatedLines: translatedLines,
          provider: 'embedded_lrc',
          updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    } catch (e) {
      debugPrint('[LyricsPreheat] Failed to cache embedded translation: $e');
    }
  }

  bool _hasValidLyricsRecord(LyricsCacheRecord? record) {
    if (record == null || record.source == LyricsCacheSource.none) {
      return false;
    }
    final hasText = record.syncedLyrics?.trim().isNotEmpty ?? false;
    return hasText || record.syncedLines.isNotEmpty;
  }

  bool _hasTranslationForLanguage(
    List<LyricsTranslationCacheRecord> records,
    String languageCode,
  ) {
    final target = LanguageCodeUtils.normalizeLanguageCode(languageCode);
    for (final record in records) {
      if (LanguageCodeUtils.normalizeLanguageCode(record.languageCode) !=
          target) {
        continue;
      }
      final hasLines = record.translatedLines.any(
        (line) => line.trim().isNotEmpty,
      );
      if (hasLines || record.translatedText.trim().isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  String _lyricsTextFromRecord(LyricsCacheRecord record) {
    final syncedLyrics = record.syncedLyrics?.trim();
    if (syncedLyrics != null && syncedLyrics.isNotEmpty) {
      return syncedLyrics;
    }
    if (record.syncedLines.isEmpty) return '';
    return record.syncedLines
        .map((line) => line.text)
        .where((line) => line.trim().isNotEmpty)
        .join('\n')
        .trim();
  }

  List<LyricLine> _buildLyricsLines(
    List<LyricLine> syncedLines,
    String fallbackPlainLyrics,
  ) {
    if (syncedLines.isNotEmpty) {
      return LrcUtils.refineWordDurations(syncedLines);
    }
    if (fallbackPlainLyrics.trim().isEmpty) {
      return const [];
    }
    final timedLines = LrcUtils.parseTimedLyrics(fallbackPlainLyrics);
    if (timedLines.isNotEmpty) {
      return timedLines;
    }
    final lines = fallbackPlainLyrics.split(RegExp(r'\r?\n'));
    return lines
        .map(
          (line) =>
              LyricLine(timestamp: Duration.zero, text: line, isTimed: false),
        )
        .toList(growable: false);
  }

  String _lyricsSourceForTranslation(
    String rawText,
    List<LyricLine> syncedLines,
  ) {
    if (syncedLines.any((line) => line.isTimed)) {
      return LrcUtils.formatLineSyncedLyrics(syncedLines).trim();
    }
    return LrcUtils.stripWordTimestamps(rawText).trim();
  }

  String? _normalizedField(String? value) {
    final text = value?.trim();
    if (text == null || text.isEmpty) {
      return null;
    }
    final lower = text.toLowerCase();
    if (lower == 'unknown' ||
        lower == 'unknown artist' ||
        lower == 'unknown album') {
      return null;
    }
    return text;
  }

  String _timelineSourceLabel(String source) {
    return switch (source) {
      'embedded' => 'Embedded',
      'local_lrc' => 'Local LRC',
      'remote_lrc' => 'Remote LRC',
      'remote_server' => 'Remote Media Server',
      _ => 'Online',
    };
  }

  LyricsGenerationPhase _phaseFromStage(String stage) {
    return switch (stage) {
      'downloading' => LyricsGenerationPhase.uploading,
      'transcoding' => LyricsGenerationPhase.transcoding,
      'uploading' => LyricsGenerationPhase.uploading,
      'processing' => LyricsGenerationPhase.processing,
      'requesting' => LyricsGenerationPhase.requesting,
      'generating' => LyricsGenerationPhase.generating,
      'retrying' => LyricsGenerationPhase.retrying,
      _ => LyricsGenerationPhase.idle,
    };
  }

  double _progressForStage(String stage) {
    return switch (stage) {
      'downloading' => 0.0,
      'transcoding' => 0.0,
      'uploading' => 0.0,
      'processing' => 1.0,
      'requesting' => 1.0,
      'generating' => 1.0,
      'retrying' => 1.0,
      _ => 0.0,
    };
  }
}
