import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vynody/dialogs/timeline_adjustment_dialog.dart'
    show kTimelineOffsetHardLimitSeconds;
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/models/music_lyric.dart';
import 'package:vynody/models/music_lyric_translation.dart';
import 'package:vynody/utils/language_code_utils.dart';
import 'package:vynody/utils/lrc_utils.dart';
import 'package:vynody/utils/lyrics_id_utils.dart';
import 'package:vynody/player/lyrics/lyrics_cache_models.dart';
import 'package:vynody/player/lyrics/lyrics_controller_context.dart';
import 'package:vynody/player/lyrics/lyrics_generation_phase.dart';
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/lyrics/sources/lyrics_source_preference.dart';
import 'package:vynody/player/lyrics/timeline/lyrics_timeline.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';

class LyricsControllerSupport {
  LyricsControllerSupport(this._context);

  final LyricsControllerContext _context;

  String lyricsProviderTag() {
    return _context.lyricsAiService.currentGenerationProviderTag;
  }

  void cancelOngoingLyricsFetch({String? reason}) {
    _context.lyricsRequestSerial++;
    _context.lyricsRetrySerial++;
    _context.lyricsFetchCancelToken?.cancel(
      reason ?? 'lyrics generation started',
    );
    _context.lyricsFetchCancelToken = null;
    _context.lyricsFetchInFlightPath = null;
    _context.lyricsRevalidateCancelToken?.cancel(
      reason ?? 'lyrics generation started',
    );
    _context.lyricsRevalidateCancelToken = null;
    _context.lyricsRevalidateInFlightPath = null;
    _context.lyricsDurationPendingTimer?.cancel();
    _context.lyricsDurationPendingTimer = null;
    _context.lyricsDurationPendingPath = null;
    _context.setIsLyricsLoading(false);
  }

  void setGenerationStage(String stage) {
    switch (stage) {
      case 'uploading':
        _context.setLyricsGenerating(
          true,
          phase: LyricsGenerationPhase.uploading,
          progress: 0.0,
        );
        return;
      case 'processing':
        _context.setLyricsGenerating(
          true,
          phase: LyricsGenerationPhase.processing,
          progress: 1.0,
        );
        return;
      case 'requesting':
        _context.setLyricsGenerating(
          true,
          phase: LyricsGenerationPhase.requesting,
          progress: 1.0,
        );
        return;
      case 'generating':
        _context.setLyricsGenerating(
          true,
          phase: LyricsGenerationPhase.generating,
          progress: 1.0,
        );
        return;
      case 'retrying':
        _context.setLyricsGenerating(
          true,
          phase: LyricsGenerationPhase.retrying,
          progress: 1.0,
        );
        return;
      default:
        _context.setLyricsGenerating(
          false,
          phase: LyricsGenerationPhase.idle,
          progress: 0.0,
        );
    }
  }

  String lyricsSourceTextFromLyrics(MusicLyric lyrics) {
    if (lyrics.syncedLines.isNotEmpty) {
      return lyrics.syncedLines.map((line) => line.text).join('\n').trim();
    }
    return LrcUtils.stripTimestamps(lyrics.plainText).trim();
  }

  String lyricsTextWithTimestamps(
    MusicLyric lyrics, {
    bool includeWordTimestamps = true,
  }) {
    if (lyrics.syncedLines.isEmpty) {
      if (!includeWordTimestamps) {
        return LrcUtils.stripWordTimestamps(lyrics.plainText).trim();
      }
      return lyrics.plainText.trim();
    }

    return LrcUtils.formatLyrics(
      lyrics.syncedLines,
      includeWordTimestamps: includeWordTimestamps,
    ).trim();
  }

  String lineSyncedLyricsText(MusicLyric lyrics) {
    return lyricsTextWithTimestamps(lyrics, includeWordTimestamps: false);
  }

  String lyricsIdForSong(MusicFile song, {String? sourceLyrics}) {
    final existingId = song.lyrics?.id.trim() ?? '';
    if (existingId.isNotEmpty) return existingId;

    final text =
        (sourceLyrics ??
                lyricsSourceTextFromLyrics(song.lyrics ?? const MusicLyric()))
            .trim();
    if (text.isEmpty) return '';
    return LyricsIdUtils.fromLyricsText(text);
  }

  Future<String> lyricsCacheKeyForSong(MusicFile song) async {
    final query = await buildLyricsQueryForSong(song);
    return query?.cacheKey ?? '';
  }

  MusicLyric lyricsFromCacheRecord(
    LyricsCacheRecord record, {
    Map<String, MusicLyricTranslation> translations =
        const <String, MusicLyricTranslation>{},
  }) {
    final lyricsText = _lyricsTextFromRecord(record);
    return MusicLyric(
      id: LyricsIdUtils.fromLyricsText(lyricsText),
      syncedLines: record.syncedLines,
      plainText: lyricsText,
      source: record.source.musicLyricSource,
      timelineOffset: Duration(milliseconds: record.timelineOffsetMillis),
      translations: translations,
    );
  }

  Map<String, MusicLyricTranslation> translationsFromCacheRecords(
    Iterable<LyricsTranslationCacheRecord> records,
  ) {
    return {
      for (final record in records)
        record.languageCode: MusicLyricTranslation(
          languageCode: record.languageCode,
          translatedText: record.translatedText,
          translatedLines: record.translatedLines,
          provider: record.provider,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(
            record.updatedAtMillis,
          ),
        ),
    };
  }

  /// 只由文件路径推导的缓存键。
  ///
  /// [LyricsQuery.cacheKey] 同样只依赖 filePath，但构造 [LyricsQuery] 得先拿到
  /// duration；刚切歌、播放器时长还没回填的那几秒里这条路走不通。缓存查询不该
  /// 被 duration 卡住，所以这里给一个不依赖时长的独立入口。
  String lyricsCacheKeyForPath(String path) {
    if (path.trim().isEmpty) return '';
    return ScannerPathUtils.normalizeLyricCacheKey(path);
  }

  Future<LyricsCacheRecord?> readCachedLyricsRecordByPath(String path) {
    final cacheKey = lyricsCacheKeyForPath(path);
    if (cacheKey.isEmpty) return Future<LyricsCacheRecord?>.value();
    return _context.lyricsCacheRepository.getLyricsCache(cacheKey);
  }

  /// 从候选记录里挑出应当展示的一条。
  ///
  /// 唯一实现是 [pickPreferredLyricsRecord]，「换源」弹窗的当前项高亮也走它，
  /// 保证「实际显示」与「弹窗打勾」永远一致。
  LyricsCacheRecord? pickPreferredCacheRecord(
    List<LyricsCacheRecord> records, {
    LyricsSourcePreference? preference,
  }) {
    return pickPreferredLyricsRecord(records, preference: preference);
  }

  /// 把一条缓存记录合成为当前展示状态并写回队列。
  ///
  /// 网络/本地查询落地与缓存变更同步都走这里，保证两条路径产出同一份
  /// [MusicLyric]：source 语义、行列表与 timelineOffset 只有一套规则，
  /// 之后 watch 再触发覆盖时才是幂等的。
  bool applyLyricsRecordToCurrent({
    required String songPath,
    required LyricsCacheRecord record,
    Map<String, MusicLyricTranslation> translations =
        const <String, MusicLyricTranslation>{},
  }) {
    final effectiveTranslations = _mergeTranslationsWithoutRegression(
      songPath: songPath,
      incoming: translations,
    );
    final nextLyrics = lyricsFromCacheRecord(
      record,
      translations: effectiveTranslations,
    );
    final hasAnyLyrics = nextLyrics.plainText.trim().isNotEmpty ||
        nextLyrics.syncedLines.isNotEmpty ||
        nextLyrics.translations.isNotEmpty;

    final updatedSong = replaceSongIfPath(
      songPath,
      (queueSong) => queueSong.copyWith(lyrics: nextLyrics),
    );
    if (updatedSong == null) return false;
    if (_context.currentMusic()?.path != songPath) return true;

    _context.setHasLyrics(hasAnyLyrics);
    _context.setIsLyricsLoading(false);
    _context.setLyricsSearchAttempted(true);
    _context.setCurrentLyricsLines(nextLyrics.syncedLines);
    _context.setCurrentLyricsText(nextLyrics.plainText);
    if (!_context.state.isLyricsTranslating) {
      _context.setLyricsTranslationStatus('');
    }
    return true;
  }

  /// 数据库快照不允许把内存里更完整的译文「冲掉」。
  ///
  /// 流式翻译时每一行都会写一次翻译缓存，写库又会触发歌词缓存 watch 回灌整份
  /// 歌词记录；只要回灌的译文比内存里旧/少（写入未落盘、读了旧行），整份覆盖就会
  /// 让所有已出现的译文行消失一帧，每行的淡入 State 随之重建 —— 表现就是
  /// 「每生成一行，所有已生成译文行重新播放一次进入动画」。
  /// 这里按语言取「非空行数更多」的一方，空快照在翻译进行中直接沿用内存版本。
  Map<String, MusicLyricTranslation> _mergeTranslationsWithoutRegression({
    required String songPath,
    required Map<String, MusicLyricTranslation> incoming,
  }) {
    final existing = songForPath(songPath)?.lyrics?.translations;
    if (existing == null || existing.isEmpty) return incoming;

    final isTranslating = _context.isLyricsTranslationBusyForSong(songPath);
    final merged = <String, MusicLyricTranslation>{...incoming};
    for (final entry in existing.entries) {
      final candidate = merged[entry.key];
      if (candidate == null) {
        if (isTranslating) merged[entry.key] = entry.value;
        continue;
      }
      if (_filledLineCount(entry.value) > _filledLineCount(candidate)) {
        merged[entry.key] = entry.value;
      }
    }
    return merged;
  }

  int _filledLineCount(MusicLyricTranslation translation) {
    var count = 0;
    for (final line in translation.translatedLines) {
      if (line.trim().isNotEmpty) count++;
    }
    return count;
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

  void clearLyricsStateForPath(String path) {
    final queue = _context.queue();
    for (var i = 0; i < queue.length; i++) {
      if (queue[i].path != path) continue;
      if (queue[i].lyrics == null) continue;
      final updated = copySongWithLyrics(queue[i], null);
      _context.updateSongInPlaylist(updated);
    }

    _context.clearPendingLyricsTranslationUpdatesForSong(path);
    _context.clearState(notify: false);
  }

  void clearTranslationStateForPath(String path) {
    final queue = _context.queue();
    for (var i = 0; i < queue.length; i++) {
      final queuedSong = queue[i];
      if (queuedSong.path != path) continue;
      final lyrics = queuedSong.lyrics;
      if (lyrics == null || lyrics.translations.isEmpty) continue;
      final updated = queuedSong.copyWith(
        lyrics: lyrics.copyWith(
          translations: const <String, MusicLyricTranslation>{},
        ),
      );
      _context.updateSongInPlaylist(updated);
    }

    _context.clearPendingLyricsTranslationUpdatesForSong(path);
  }

  Future<void> updateLyricsTimelineOffsetForCurrentSong(
    Duration timelineOffset, {
    bool recordTimeline = true,
  }) async {
    final song = _context.currentMusic();
    if (song == null) return;

    final lyrics = song.lyrics;
    if (lyrics == null) return;

    final normalizedOffset = normalizeTimelineOffset(timelineOffset);
    if (lyrics.timelineOffset == normalizedOffset) return;

    final previousOffset = lyrics.timelineOffset.inMilliseconds;
    final newOffset = normalizedOffset.inMilliseconds;

    final updatedLyrics = lyrics.copyWith(timelineOffset: normalizedOffset);
    final updatedSong = replaceCurrentSongIfPath(
      song.path,
      (currentSong) => currentSong.copyWith(lyrics: updatedLyrics),
    );
    if (updatedSong == null) return;

    if (recordTimeline && lyrics.plainText.trim().isNotEmpty) {
      final offsetDiff = newOffset - previousOffset;
      final offsetText = '${offsetDiff >= 0 ? "+" : ""}${offsetDiff}ms';
      unawaited(
        LyricsTimelineService.instance.recordSnapshot(
          cacheKey: song.path,
          actionType: LyricsTimelineActionType.timelineAdjust,
          description: 'Offset $offsetText',
          lyrics: lyrics.plainText,
          timelineOffsetMillis: newOffset,
          previousLyrics: lyrics.plainText,
          previousOffsetMillis: previousOffset,
        ),
      );
    }

    _context.bumpRevision();
    await saveLyricsCacheForSong(updatedSong);
  }

  /// 将当前时间轴偏移写入歌词时间戳，并将偏移量重置为 0，同时记录到歌词时间线。
  Future<bool> applyTimelineOffsetToLyricsForCurrentSong(
    Duration timelineOffset,
  ) async {
    final song = _context.currentMusic();
    if (song == null) return false;

    final lyrics = song.lyrics;
    if (lyrics == null || !lyrics.isSynced || lyrics.syncedLines.isEmpty) {
      return false;
    }

    final normalizedOffset = normalizeTimelineOffset(timelineOffset);
    if (normalizedOffset == Duration.zero) return false;

    final previousOffsetMillis = lyrics.timelineOffset.inMilliseconds;
    final previousLyrics = lyrics.plainText.trim().isNotEmpty
        ? lyrics.plainText
        : lyricsTextWithTimestamps(lyrics);

    final shiftedLines = LrcUtils.shiftLyricLines(
      lyrics.syncedLines,
      normalizedOffset,
    );
    final shiftedText = LrcUtils.shiftLyricsTimestamps(
      previousLyrics,
      normalizedOffset,
    );

    final updatedLyrics = lyrics.copyWith(
      id: LyricsIdUtils.fromLyricsText(shiftedText),
      syncedLines: shiftedLines,
      plainText: shiftedText,
      timelineOffset: Duration.zero,
    );
    final updatedSong = replaceCurrentSongIfPath(
      song.path,
      (currentSong) => currentSong.copyWith(lyrics: updatedLyrics),
    );
    if (updatedSong == null) return false;

    _context.setCurrentLyricsLines(updatedLyrics.syncedLines);
    _context.setCurrentLyricsText(updatedLyrics.plainText);
    _context.bumpRevision();
    _context.bumpLyricsLayoutRevision();
    await saveLyricsCacheForSong(updatedSong);

    final offsetMs = normalizedOffset.inMilliseconds;
    final offsetText = '${offsetMs >= 0 ? "+" : ""}${offsetMs}ms';
    await LyricsTimelineService.instance.recordSnapshot(
      cacheKey: song.path,
      actionType: LyricsTimelineActionType.timelineAdjust,
      description: 'Apply offset $offsetText',
      lyrics: shiftedText,
      timelineOffsetMillis: 0,
      previousLyrics: previousLyrics,
      previousOffsetMillis: previousOffsetMillis,
    );
    return true;
  }

  Future<void> fillLyricsForCurrentSong(
    String lyricsText, {
    LyricsCacheSource source = LyricsCacheSource.manualAdjust,
    bool recordTimeline = true,
  }) async {
    final song = _context.currentMusic();
    if (song == null) return;

    final previousLyrics = song.lyrics?.plainText ?? '';
    final previousOffset = song.lyrics?.timelineOffset.inMilliseconds ?? 0;

    cancelOngoingLyricsFetch(
      reason: source == LyricsCacheSource.lrclib
          ? 'user selected online lyrics'
          : 'user manually filled lyrics',
    );

    final normalizedText = lyricsText.replaceAll('\r\n', '\n').trim();

    final query =
        await buildLyricsQueryForSong(song) ??
        LyricsQuery(
          filePath: song.path,
          fileName: song.name,
          title: lyricsTitleForQuery(song),
          artist: lyricsArtistForQuery(song),
          album: lyricsAlbumForQuery(song),
        );
    final cacheKey = query.cacheKey;

    if (_context.currentMusic()?.path != song.path) return;

    final parsedResult = LrcUtils.parseLyricsWithTranslation(normalizedText);
    final translationsMap = <String, MusicLyricTranslation>{};
    if (song.lyrics?.translations != null) {
      translationsMap.addAll(song.lyrics!.translations);
    }
    if (parsedResult.hasTranslation) {
      final preferredLang = LanguageCodeUtils.currentAppLanguageCode();
      final langCode = preferredLang.isNotEmpty ? preferredLang : 'zh';
      translationsMap[langCode] = MusicLyricTranslation(
        languageCode: langCode,
        translatedLines: parsedResult.translatedLines!,
        translatedText: parsedResult.translatedLines!.join('\n'),
        provider: 'embedded_lrc',
        updatedAt: DateTime.now(),
      );
    }

    final filledLyrics = MusicLyric(
      id: LyricsIdUtils.fromLyricsText(normalizedText),
      syncedLines: parsedResult.syncedLines.isNotEmpty
          ? parsedResult.syncedLines
          : buildLyricsLines(const [], normalizedText),
      plainText: normalizedText,
      source: source.musicLyricSource,
      timelineOffset: song.lyrics?.timelineOffset ?? Duration.zero,
      translations: translationsMap,
    );

    final updatedSong = replaceCurrentSongIfPath(
      song.path,
      (currentSong) => currentSong.copyWith(lyrics: filledLyrics),
    );
    if (updatedSong == null) return;

    if (cacheKey.isNotEmpty) {
      await _context.lyricsCacheRepository.clearLyricsCacheTolerant(query);
    }

    _context.setHasLyrics(normalizedText.isNotEmpty);
    _context.setIsLyricsLoading(false);
    _context.setIsLyricsTranslating(false);
    _context.setLyricsTranslationStatus('');
    _context.clearLyricsGenerationStatus();
    _context.setLyricsSearchAttempted(true);
    _context.setCurrentLyricsLines(filledLyrics.syncedLines);
    _context.setCurrentLyricsText(filledLyrics.plainText);
    _context.setLyricsGenerating(
      false,
      phase: LyricsGenerationPhase.idle,
      progress: 0.0,
    );

    _context.bumpRevision();
    _context.bumpLyricsLayoutRevision();

    try {
      await _context.lyricsCacheRepository.saveLyricsCache(
        LyricsCacheRecord(
          cacheKey: cacheKey,
          source: source,
          isSynced: filledLyrics.isSynced,
          syncedLyrics: filledLyrics.plainText,
          syncedLines: filledLyrics.syncedLines,
          timelineOffsetMillis: filledLyrics.timelineOffset.inMilliseconds,
          updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      debugPrint(
        '[LyricsController] fillLyricsForCurrentSong: successfully saved lyricsCache for "$cacheKey", source=${source.dbValue}, length=${filledLyrics.plainText.length}',
      );
      if (parsedResult.hasTranslation && cacheKey.isNotEmpty) {
        final preferredLang = LanguageCodeUtils.currentAppLanguageCode();
        final langCode = preferredLang.isNotEmpty ? preferredLang : 'zh';
        await _context.lyricsCacheRepository.saveLyricsTranslationCache(
          LyricsTranslationCacheRecord(
            cacheKey: cacheKey,
            languageCode: langCode,
            translatedText: parsedResult.translatedLines!.join('\n'),
            translatedLines: parsedResult.translatedLines!,
            provider: 'embedded_lrc',
            updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
          ),
        );
      }
      final prefs = await SharedPreferences.getInstance();
      // 只存来源。旧格式 `source|languageCode` 的第二段恒为空，已在 schema 49
      // 一并废弃；读取端仍兼容带 `|` 的历史值。
      await prefs.setString('selected_lyric_source_$cacheKey', source.dbValue);
    } catch (e) {
      debugPrint('[LyricsController] Failed to cache manual lyrics: $e');
    }

    if (recordTimeline) {
      final actionType = source == LyricsCacheSource.lrclib
          ? LyricsTimelineActionType.onlineMatch
          : (source == LyricsCacheSource.external
              ? LyricsTimelineActionType.importFile
              : LyricsTimelineActionType.manualEdit);
      final desc = source == LyricsCacheSource.lrclib
          ? 'Online Match'
          : (source == LyricsCacheSource.external
              ? 'Imported'
              : 'Manual Edit');

      unawaited(
        LyricsTimelineService.instance.recordSnapshot(
          cacheKey: song.path,
          actionType: actionType,
          description: desc,
          lyrics: filledLyrics.plainText,
          translation: parsedResult.translatedLines?.join('\n'),
          timelineOffsetMillis: filledLyrics.timelineOffset.inMilliseconds,
          previousLyrics: previousLyrics,
          previousOffsetMillis: previousOffset,
        ),
      );
    }
  }

  Future<({String title, String? artist, String? album, Duration? duration})>
      resolveLyricsQueryMetadata(MusicFile song) async {
    // 优先直接从物理音频文件标签解析，避免切歌时序和数据库延迟导致的元数据/时长脏数据
    final fileMetadata = await MetadataHelper.readMetadataFromFile(song.path);

    var title = normalizedLyricsField(fileMetadata?.title);
    var artist = normalizedLyricsField(fileMetadata?.artist);
    var album = normalizedLyricsField(fileMetadata?.album);
    Duration? duration = (fileMetadata?.duration != null && fileMetadata!.duration! > 0)
        ? Duration(milliseconds: fileMetadata.duration!)
        : null;

    if (duration != null) {
      _context.cacheSongDuration(song.path, duration.inMilliseconds);
    }

    // 若直接读文件未获取完整（如网络流媒体或不支持标签），从数据库补齐
    if (title == null || artist == null || album == null || duration == null) {
      final dbMetadata = await _context.db.getSongMetadata(song.path);
      if (dbMetadata != null) {
        title ??= normalizedLyricsField(dbMetadata.title);
        artist ??= normalizedLyricsField(dbMetadata.artist);
        album ??= normalizedLyricsField(dbMetadata.album);
        if (duration == null && dbMetadata.duration != null && dbMetadata.duration! > 0) {
          duration = Duration(milliseconds: dbMetadata.duration!);
        }
      }
    }

    // 兜底回退：当前歌曲对象或播放器
    var currentSong = _context.currentMusic();
    if (currentSong != null && currentSong.path != song.path) {
      currentSong = null;
    }

    title ??= normalizedLyricsField(currentSong?.title) ??
        normalizedLyricsField(song.title) ??
        lyricsTitleForQuery(song);
    artist ??= normalizedLyricsField(currentSong?.artist) ??
        normalizedLyricsField(song.artist);
    album ??= normalizedLyricsField(currentSong?.album) ??
        normalizedLyricsField(song.album);
    duration ??= await resolveLyricsDuration(song);

    return (
      title: title,
      artist: artist,
      album: album,
      duration: duration,
    );
  }

  Future<LyricsQuery?> buildLyricsQueryForSong(MusicFile song) async {
    final meta = await resolveLyricsQueryMetadata(song);
    if (meta.duration == null) {
      logDebug(
        'lyrics query build failed -> title="${song.displayName}" '
        'path="${song.path}" reason=no_duration '
        'songDuration=${song.durationMillis} playerDuration=${_context.playerDuration()}',
      );
      return null;
    }

    return LyricsQuery(
      filePath: song.path,
      fileName: song.name,
      title: meta.title,
      artist: meta.artist,
      album: meta.album,
      duration: meta.duration,
    );
  }

  List<LyricLine> buildLyricsLines(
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
    if (lines.isEmpty) return const [];

    return lines
        .map(
          (line) =>
              LyricLine(timestamp: Duration.zero, text: line, isTimed: false),
        )
        .toList(growable: false);
  }

  String lyricsTitleForQuery(MusicFile song) {
    final displayName = song.displayName.trim();
    return displayName.isNotEmpty ? displayName : song.name.trim();
  }

  Duration? lyricsDurationForQuery(MusicFile song) {
    final durationMillis = song.durationMillis;
    if (durationMillis != null && durationMillis > 0) {
      return Duration(milliseconds: durationMillis);
    }
    return null;
  }

  Future<Duration?> resolveLyricsDuration(MusicFile song) async {
    // 优先物理文件标签时长
    final fileMetadata = await MetadataHelper.readMetadataFromFile(song.path);
    final fileDuration = fileMetadata?.duration;
    if (fileDuration != null && fileDuration > 0) {
      _context.cacheSongDuration(song.path, fileDuration);
      return Duration(milliseconds: fileDuration);
    }

    final dbMetadata = await _context.db.getSongMetadata(song.path);
    final dbDuration = dbMetadata?.duration;
    if (dbDuration != null && dbDuration > 0) {
      _context.cacheSongDuration(song.path, dbDuration);
      return Duration(milliseconds: dbDuration);
    }

    final direct = lyricsDurationForQuery(song);
    if (direct != null &&
        song.durationMillis != null &&
        song.durationMillis! > 0) {
      return direct;
    }

    final currentMusic = _context.currentMusic();
    if (currentMusic != null && currentMusic.path == song.path) {
      final playerDuration = _context.playerDuration();
      if (playerDuration > Duration.zero) {
        return playerDuration;
      }
    }

    return null;
  }

  String? lyricsArtistForQuery(MusicFile song) {
    return normalizedLyricsField(song.artist);
  }

  String? lyricsAlbumForQuery(MusicFile song) {
    return normalizedLyricsField(song.album);
  }

  String? normalizedLyricsField(String? value) {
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

  MusicFile? replaceCurrentSongIfPath(
    String path,
    MusicFile Function(MusicFile song) update,
  ) {
    final index = _context.currentIndex();
    final queue = _context.queue();
    if (index < 0 || index >= queue.length) return null;

    final currentSong = queue[index];
    if (currentSong.path != path) return null;

    final updatedSong = update(currentSong);
    if (updatedSong == currentSong) return updatedSong;
    _context.updateSongInPlaylist(updatedSong);
    return updatedSong;
  }

  MusicFile? replaceSongIfPath(
    String path,
    MusicFile Function(MusicFile song) update,
  ) {
    final queue = _context.queue();
    for (var i = 0; i < queue.length; i++) {
      final queuedSong = queue[i];
      if (queuedSong.path != path) continue;

      final updatedSong = update(queuedSong);
      if (updatedSong == queuedSong) {
        return updatedSong;
      }
      _context.updateSongInPlaylist(updatedSong);
      return updatedSong;
    }
    return null;
  }

  MusicFile? songForPath(String path) {
    final queue = _context.queue();
    for (final song in queue) {
      if (song.path == path) {
        return song;
      }
    }
    return null;
  }

  MusicFile copySongWithLyrics(MusicFile song, MusicLyric? lyrics) {
    return MusicFile(
      path: song.path,
      name: song.name,
      title: song.title,
      artist: song.artist,
      album: song.album,
      trackNumber: song.trackNumber,
      id: song.id,
      mediaUri: song.mediaUri,
      thumbnailPath: song.thumbnailPath,
      artworkPath: song.artworkPath,
      artworkWidth: song.artworkWidth,
      artworkHeight: song.artworkHeight,
      durationMillis: song.durationMillis,
      themeColorsBlob: song.themeColorsBlob,
      waveformBlob: song.waveformBlob,
      artworkBytes: song.artworkBytes,
      lastModifiedTime: song.lastModifiedTime,
      lyrics: lyrics,
    );
  }

  Future<void> saveLyricsCacheForSong(MusicFile song) async {
    final lyrics = song.lyrics;
    if (lyrics == null) return;

    final query = await buildLyricsQueryForSong(song);
    if (query == null) return;

    final plainLyrics = lyrics.plainText.trim();

    try {
      await _context.lyricsCacheRepository.saveLyricsCache(
        LyricsCacheRecord(
          cacheKey: query.cacheKey,
          source: LyricsCacheSource.fromMusicLyricSource(lyrics.source),
          isSynced: lyrics.isSynced,
          syncedLyrics: lyrics.syncedLines.isNotEmpty
              ? lyricsTextWithTimestamps(lyrics)
              : (plainLyrics.isEmpty ? null : plainLyrics),
          syncedLines: lyrics.syncedLines,
          timelineOffsetMillis: lyrics.timelineOffset.inMilliseconds,
          updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        ),
      );
    } catch (e) {
      debugPrint('[LyricsController] Failed to cache timeline offset: $e');
    }
  }

  Duration normalizeTimelineOffset(Duration timelineOffset) {
    final limitMillis = (kTimelineOffsetHardLimitSeconds * 1000).round();
    final clampedMillis = timelineOffset.inMilliseconds.clamp(
      -limitMillis,
      limitMillis,
    );
    final snappedMillis = ((clampedMillis / 100).round() * 100).toInt();
    return Duration(milliseconds: snappedMillis);
  }

  Future<void> restoreCachedTranslations(MusicFile song) async {
    final lyrics = song.lyrics;
    if (lyrics == null) return;

    final query = await buildLyricsQueryForSong(song);
    if (query == null) return;

    try {
      final cachedTranslations = await _context.lyricsCacheRepository
          .getLyricsTranslationCaches(query.cacheKey);
      debugPrint(
        '[LyricsController] restoreCachedTranslations: path="${song.path}", cacheKey="${query.cacheKey}", '
        'cachedRecordsCount=${cachedTranslations.length}',
      );
      if (cachedTranslations.isEmpty) return;

      // 排序偏好与展示侧同源：这首歌选定的译文语言优先，空则全局默认。
      final preferredLanguageCode = _context.preferredTranslationLanguage;
      cachedTranslations.sort((a, b) {
        final aPreferred = a.languageCode == preferredLanguageCode;
        final bPreferred = b.languageCode == preferredLanguageCode;
        if (aPreferred != bPreferred) {
          return aPreferred ? -1 : 1;
        }
        return b.updatedAtMillis.compareTo(a.updatedAtMillis);
      });

      final updatedTranslations = Map<String, MusicLyricTranslation>.from(
        lyrics.translations,
      );
      var changed = false;

      for (final record in cachedTranslations) {
        if (updatedTranslations.containsKey(record.languageCode)) continue;
        final translation = MusicLyricTranslation(
          languageCode: record.languageCode,
          translatedText: record.translatedText,
          translatedLines: record.translatedLines,
          provider: record.provider,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(
            record.updatedAtMillis,
          ),
        );
        final existing = updatedTranslations[record.languageCode];
        if (existing == translation) continue;
        updatedTranslations[record.languageCode] = translation;
        changed = true;
      }

      if (!changed) {
        debugPrint('[LyricsController] restoreCachedTranslations: no new translations to merge');
        return;
      }

      final queue = _context.queue();
      for (var i = 0; i < queue.length; i++) {
        final queuedSong = queue[i];
        if (queuedSong.path != song.path) continue;
        final queuedLyrics = queuedSong.lyrics;
        if (queuedLyrics == null) continue;
        final updated = queuedSong.copyWith(
          lyrics: queuedLyrics.copyWith(translations: updatedTranslations),
        );
        _context.updateSongInPlaylist(updated);
      }

      debugPrint(
        '[LyricsController] restoreCachedTranslations: successfully restored translations: ${updatedTranslations.keys.toList()}',
      );
      _context.bumpRevision();
      _context.bumpLyricsLayoutRevision();
    } catch (e) {
      debugPrint('[LyricsController] Failed to restore translated lyrics: $e');
    }
  }

  void logDebug(String message) {
    _context.logDebug(message);
  }
}
