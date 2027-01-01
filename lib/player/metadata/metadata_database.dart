import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart' hide JsonKey;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/player/lyrics/lyrics_cache_models.dart';
import 'package:vynody/player/scanner/scanner_sorting.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/utils/app_log.dart';
import 'package:vynody/utils/lrc_utils.dart';
export 'package:vynody/player/lyrics/lyrics_cache_models.dart';

part 'metadata_database.freezed.dart';
part 'metadata_database.g.dart';
part 'metadata_drift_database.dart';

class SongSourceFlags {
  static const int rootScan = 1 << 0;
  static const int systemMedia = 1 << 1;
  static const int external = 1 << 2;
  static const int remote = 1 << 3;

  const SongSourceFlags._();
}

/// 封面来源标记（持久化于 `songs.artworkSource`）。
class ArtworkSource {
  /// 自动来源 / 未知（内嵌、目录封面、系统媒体库等）。
  static const int auto = 0;

  /// 用户显式设置的自定义静态封面（含跨设备同步接收）。
  static const int userCustom = 1;

  /// 封面补全来源（MusicBrainz / AcoustID）。
  static const int coverCompletion = 2;

  /// 视频封面首帧静态图。
  static const int videoFirstFrame = 3;

  const ArtworkSource._();
}

/// `artwork_palettes` 表带时间戳的完整记录。
class ArtworkPaletteRecord {
  final String artworkHash;
  final Uint8List profileBlob;
  final int updatedAtMillis;

  const ArtworkPaletteRecord({
    required this.artworkHash,
    required this.profileBlob,
    required this.updatedAtMillis,
  });
}

@freezed
abstract class SongMetadata with _$SongMetadata {
  const SongMetadata._();

  const factory SongMetadata({
    int? id,
    int? mediaId,
    required String path,
    required String title,
    required String album,
    required String artist,
    String? albumArtist,
    int? duration,
    String? artworkPath,
    String? thumbnailPath,
    String? videoCoverPath,
    int? artworkWidth,
    int? artworkHeight,
    int? trackNumber,
    int? discNumber,
    int? discTotal,
    int? sourceFlags,
    Uint8List? themeColorsBlob,
    Uint8List? waveformBlob,
    int? lastModifiedTime,
    int? metadataTextScanned,
    int? metadataImgScanned,
    int? createdAt,
    int? deletedAt,
    List<String>? genres,
    @Default(false) bool isAppModified,
    bool? hasArtwork,
    int? bitrate,
    int? sampleRate,
    int? channels,
    int? bitDepth,
    String? format,
    String? codec,
    int? fileRating,
    int? year,
    double? trackLufs,
    double? trackPeak,
    double? albumLufs,
    double? albumPeak,
    int? loudnessSource,
    int? loudnessAnalyzedAt,
    @Default(0) int artworkSource,
    int? artworkUpdatedAt,
  }) = _SongMetadata;

  bool get isModified => isAppModified;

  Map<String, dynamic> toMap() {
    return {
      'mediaId': mediaId,
      'path': path,
      'title': title,
      'album': album,
      'artist': artist,
      'albumArtist': albumArtist,
      'duration': duration,
      'artworkPath': artworkPath,
      'thumbnailPath': thumbnailPath,
      'videoCoverPath': videoCoverPath,
      'artworkWidth': artworkWidth,
      'artworkHeight': artworkHeight,
      'trackNumber': trackNumber,
      'discNumber': discNumber,
      'discTotal': discTotal,
      'sourceFlags': sourceFlags,
      'themeColorsBlob': themeColorsBlob,
      'waveformBlob': waveformBlob,
      'lastModifiedTime': lastModifiedTime,
      'metadataTextScanned': metadataTextScanned,
      'metadataImgScanned': metadataImgScanned,
      'createdAt': createdAt,
      'deletedAt': deletedAt,
      'genres': genres != null ? jsonEncode(genres) : null,
      'isAppModified': isAppModified ? 1 : 0,
      'hasArtwork': hasArtwork == true ? 1 : (hasArtwork == false ? 0 : null),
      'bitrate': bitrate,
      'sampleRate': sampleRate,
      'channels': channels,
      'bitDepth': bitDepth,
      'format': format,
      'codec': codec,
      'fileRating': fileRating,
      'year': year,
      'trackLufs': trackLufs,
      'trackPeak': trackPeak,
      'albumLufs': albumLufs,
      'albumPeak': albumPeak,
      'loudnessSource': loudnessSource,
      'loudnessAnalyzedAt': loudnessAnalyzedAt,
      'artworkSource': artworkSource,
      'artworkUpdatedAt': artworkUpdatedAt,
    };
  }

  factory SongMetadata.fromMap(Map<String, dynamic> map) {
    List<String>? genres;
    if (map['genres'] != null) {
      final decoded = jsonDecode(map['genres'] as String);
      if (decoded is List) {
        genres = decoded.cast<String>();
      }
    }
    return SongMetadata(
      id: map['id'],
      path: map['path'],
      title: map['title'] ?? 'Unknown',
      album: map['album'] ?? 'Unknown',
      artist: map['artist'] ?? 'Unknown',
      albumArtist: map['albumArtist'],
      duration: map['duration'],
      artworkPath: map['artworkPath'],
      thumbnailPath: map['thumbnailPath'],
      videoCoverPath: map['videoCoverPath'],
      artworkWidth: map['artworkWidth'],
      artworkHeight: map['artworkHeight'],
      trackNumber: map['trackNumber'],
      discNumber: map['discNumber'],
      discTotal: map['discTotal'],
      sourceFlags: map['sourceFlags'],
      themeColorsBlob: map['themeColorsBlob'] as Uint8List?,
      waveformBlob: map['waveformBlob'] as Uint8List?,
      lastModifiedTime: map['lastModifiedTime'],
      metadataTextScanned: map['metadataTextScanned'],
      metadataImgScanned: map['metadataImgScanned'],
      createdAt: map['createdAt'],
      deletedAt: map['deletedAt'],
      genres: genres,
      isAppModified: map['isAppModified'] == 1 || map['isAppModified'] == true,
      hasArtwork: map['hasArtwork'] == null
          ? null
          : (map['hasArtwork'] == 1 || map['hasArtwork'] == true),
      bitrate: map['bitrate'],
      sampleRate: map['sampleRate'],
      channels: map['channels'],
      bitDepth: map['bitDepth'],
      format: map['format'],
      codec: map['codec'],
      fileRating: map['fileRating'] as int?,
      year: map['year'] as int?,
      trackLufs: (map['trackLufs'] as num?)?.toDouble(),
      trackPeak: (map['trackPeak'] as num?)?.toDouble(),
      albumLufs: (map['albumLufs'] as num?)?.toDouble(),
      albumPeak: (map['albumPeak'] as num?)?.toDouble(),
      loudnessSource: map['loudnessSource'] as int?,
      loudnessAnalyzedAt: map['loudnessAnalyzedAt'] as int?,
      artworkSource: (map['artworkSource'] as int?) ?? ArtworkSource.auto,
      artworkUpdatedAt: map['artworkUpdatedAt'] as int?,
    );
  }
}

class LibraryInsightSongRecord {
  const LibraryInsightSongRecord({
    required this.song,
    required this.playCount,
    this.lastPlayedAt,
  });

  final SongMetadata song;
  final int playCount;
  final int? lastPlayedAt;
}

class RootScanSweepResult {
  const RootScanSweepResult({
    required this.deletedPaths,
    required this.softDeletedPaths,
  });

  final List<String> deletedPaths;
  final List<String> softDeletedPaths;
}

class AcoustIDCacheRecord {
  final int? id;
  final String fingerprint;
  final int durationSeconds;
  final String resultsJson;
  final int updatedAtMillis;

  const AcoustIDCacheRecord({
    this.id,
    required this.fingerprint,
    required this.durationSeconds,
    required this.resultsJson,
    required this.updatedAtMillis,
  });

  Map<String, dynamic> toMap() {
    return {
      'fingerprint': fingerprint,
      'durationSeconds': durationSeconds,
      'resultsJson': resultsJson,
      'updatedAtMillis': updatedAtMillis,
    };
  }

  factory AcoustIDCacheRecord.fromMap(Map<String, dynamic> map) {
    return AcoustIDCacheRecord(
      id: map['id'] as int?,
      fingerprint: map['fingerprint'] as String? ?? '',
      durationSeconds: (map['durationSeconds'] as int?) ?? 0,
      resultsJson: map['resultsJson'] as String? ?? '[]',
      updatedAtMillis:
          (map['updatedAtMillis'] as int?) ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}

class ArtworkCacheRecord {
  final int? id;
  final String md5;
  final String? artworkPath;
  final String? thumbnailPath;
  final int? artworkWidth;
  final int? artworkHeight;
  final Uint8List? themeColorsBlob;
  final int updatedAtMillis;

  const ArtworkCacheRecord({
    this.id,
    required this.md5,
    this.artworkPath,
    this.thumbnailPath,
    this.artworkWidth,
    this.artworkHeight,
    this.themeColorsBlob,
    required this.updatedAtMillis,
  });

  Map<String, dynamic> toMap() {
    return {
      'md5': md5,
      'artworkPath': artworkPath,
      'thumbnailPath': thumbnailPath,
      'artworkWidth': artworkWidth,
      'artworkHeight': artworkHeight,
      'themeColorsBlob': themeColorsBlob,
      'updatedAtMillis': updatedAtMillis,
    };
  }

  factory ArtworkCacheRecord.fromMap(Map<String, dynamic> map) {
    return ArtworkCacheRecord(
      id: map['id'] as int?,
      md5: map['md5'] as String? ?? '',
      artworkPath: map['artworkPath'] as String?,
      thumbnailPath: map['thumbnailPath'] as String?,
      artworkWidth: map['artworkWidth'] as int?,
      artworkHeight: map['artworkHeight'] as int?,
      themeColorsBlob: map['themeColorsBlob'] as Uint8List?,
      updatedAtMillis:
          (map['updatedAtMillis'] as int?) ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}

class ReleaseCoverCacheRecord {
  final int? id;
  final String releaseId;
  final String? largeUrl;
  final String? thumbnailUrl;
  final int updatedAtMillis;

  const ReleaseCoverCacheRecord({
    this.id,
    required this.releaseId,
    this.largeUrl,
    this.thumbnailUrl,
    required this.updatedAtMillis,
  });

  Map<String, dynamic> toMap() {
    return {
      'releaseId': releaseId,
      'largeUrl': largeUrl,
      'thumbnailUrl': thumbnailUrl,
      'updatedAtMillis': updatedAtMillis,
    };
  }

  factory ReleaseCoverCacheRecord.fromMap(Map<String, dynamic> map) {
    return ReleaseCoverCacheRecord(
      id: map['id'] as int?,
      releaseId: map['releaseId'] as String? ?? '',
      largeUrl: map['largeUrl'] as String?,
      thumbnailUrl: map['thumbnailUrl'] as String?,
      updatedAtMillis:
          (map['updatedAtMillis'] as int?) ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}

class ArtistCacheRecord {
  final int? id;
  final String queryKey;
  final String? artistId;
  final String? artistName;
  final String? sortName;
  final String? disambiguation;
  final String? country;
  final String? imageFileTitle;
  final String? imageUrl;
  final String? thumbnailUrl;
  final String? areaName;
  final String? beginDate;
  final String? endDate;
  final String? tagsJson;
  final String? rawSearchJson;
  final String? rawDetailJson;
  final bool noData;
  final bool imageFetchCompleted;
  final int updatedAtMillis;

  const ArtistCacheRecord({
    this.id,
    required this.queryKey,
    this.artistId,
    this.artistName,
    this.sortName,
    this.disambiguation,
    this.country,
    this.imageFileTitle,
    this.imageUrl,
    this.thumbnailUrl,
    this.areaName,
    this.beginDate,
    this.endDate,
    this.tagsJson,
    this.rawSearchJson,
    this.rawDetailJson,
    required this.noData,
    this.imageFetchCompleted = false,
    required this.updatedAtMillis,
  });

  Map<String, dynamic> toMap() {
    return {
      'queryKey': queryKey,
      'artistId': artistId,
      'artistName': artistName,
      'sortName': sortName,
      'disambiguation': disambiguation,
      'country': country,
      'imageFileTitle': imageFileTitle,
      'imageUrl': imageUrl,
      'thumbnailUrl': thumbnailUrl,
      'areaName': areaName,
      'beginDate': beginDate,
      'endDate': endDate,
      'tagsJson': tagsJson,
      'rawSearchJson': rawSearchJson,
      'rawDetailJson': rawDetailJson,
      'noData': noData,
      'imageFetchCompleted': imageFetchCompleted,
      'updatedAtMillis': updatedAtMillis,
    };
  }

  factory ArtistCacheRecord.fromMap(Map<String, dynamic> map) {
    return ArtistCacheRecord(
      id: map['id'] as int?,
      queryKey: map['queryKey'] as String? ?? '',
      artistId: map['artistId'] as String?,
      artistName: map['artistName'] as String?,
      sortName: map['sortName'] as String?,
      disambiguation: map['disambiguation'] as String?,
      country: map['country'] as String?,
      imageFileTitle: map['imageFileTitle'] as String?,
      imageUrl: map['imageUrl'] as String?,
      thumbnailUrl: map['thumbnailUrl'] as String?,
      areaName: map['areaName'] as String?,
      beginDate: map['beginDate'] as String?,
      endDate: map['endDate'] as String?,
      tagsJson: map['tagsJson'] as String?,
      rawSearchJson: map['rawSearchJson'] as String?,
      rawDetailJson: map['rawDetailJson'] as String?,
      noData: (map['noData'] as int? ?? 0) != 0,
      imageFetchCompleted: (map['imageFetchCompleted'] as int? ?? 0) != 0,
      updatedAtMillis:
          (map['updatedAtMillis'] as int?) ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }

  ArtistCacheRecord copyWith({
    int? id,
    String? queryKey,
    String? artistId,
    String? artistName,
    String? sortName,
    String? disambiguation,
    String? country,
    String? imageFileTitle,
    String? imageUrl,
    String? thumbnailUrl,
    String? areaName,
    String? beginDate,
    String? endDate,
    String? tagsJson,
    String? rawSearchJson,
    String? rawDetailJson,
    bool? noData,
    bool? imageFetchCompleted,
    int? updatedAtMillis,
  }) {
    return ArtistCacheRecord(
      id: id ?? this.id,
      queryKey: queryKey ?? this.queryKey,
      artistId: artistId ?? this.artistId,
      artistName: artistName ?? this.artistName,
      sortName: sortName ?? this.sortName,
      disambiguation: disambiguation ?? this.disambiguation,
      country: country ?? this.country,
      imageFileTitle: imageFileTitle ?? this.imageFileTitle,
      imageUrl: imageUrl ?? this.imageUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      areaName: areaName ?? this.areaName,
      beginDate: beginDate ?? this.beginDate,
      endDate: endDate ?? this.endDate,
      tagsJson: tagsJson ?? this.tagsJson,
      rawSearchJson: rawSearchJson ?? this.rawSearchJson,
      rawDetailJson: rawDetailJson ?? this.rawDetailJson,
      noData: noData ?? this.noData,
      imageFetchCompleted: imageFetchCompleted ?? this.imageFetchCompleted,
      updatedAtMillis: updatedAtMillis ?? this.updatedAtMillis,
    );
  }
}

class ArtistImageCacheRecord {
  final int? id;
  final String artistId;
  final String imagePath;
  final String? sourceUrl;
  final int? width;
  final int? height;
  final int updatedAtMillis;

  const ArtistImageCacheRecord({
    this.id,
    required this.artistId,
    required this.imagePath,
    this.sourceUrl,
    this.width,
    this.height,
    required this.updatedAtMillis,
  });

  Map<String, dynamic> toMap() {
    return {
      'artistId': artistId,
      'imagePath': imagePath,
      'sourceUrl': sourceUrl,
      'width': width,
      'height': height,
      'updatedAtMillis': updatedAtMillis,
    };
  }

  factory ArtistImageCacheRecord.fromMap(Map<String, dynamic> map) {
    return ArtistImageCacheRecord(
      id: map['id'] as int?,
      artistId: map['artistId'] as String? ?? '',
      imagePath: map['imagePath'] as String? ?? '',
      sourceUrl: map['sourceUrl'] as String?,
      width: map['width'] as int?,
      height: map['height'] as int?,
      updatedAtMillis:
          (map['updatedAtMillis'] as int?) ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}

class MetadataDatabase {
  static final MetadataDatabase _instance = MetadataDatabase._internal();
  static final MetadataDriftDatabase _db = MetadataDriftDatabase.instance;

  factory MetadataDatabase() => _instance;

  MetadataDatabase._internal();

  Future<void> ensureOpen() => _db.customSelect('SELECT 1').get();

  Future<void> close() => _db.close();

  Stream<List<SongMetadata>> watchAllSongMetadata() =>
      _db.watchAllSongMetadata();

  Stream<SongMetadata?> watchSongMetadata(String path) =>
      _db.watchSongMetadata(path);

  Future<void> insertOrUpdateSong(
    SongMetadata song, {
    int? rootScanSessionId,
  }) => _db.insertOrUpdateSong(song, rootScanSessionId: rootScanSessionId);

  Future<void> insertOrUpdateSongsMerged(
    Iterable<SongMetadata> songs, {
    int? rootScanSessionId,
  }) => _db.insertOrUpdateSongsMerged(
    songs,
    rootScanSessionId: rootScanSessionId,
  );

  Future<void> insertOrUpdateLyricsCache(LyricsCacheRecord record) =>
      _db.insertOrUpdateLyricsCache(record);

  Future<LyricsCacheRecord?> getLyricsCache(String cacheKey) =>
      _db.getLyricsCache(cacheKey);

  Stream<LyricsCacheRecord?> watchLyricsCache(String cacheKey) =>
      _db.watchLyricsCache(cacheKey);

  Future<List<LyricsCacheRecord>> getLyricsCaches(String cacheKey) =>
      _db.getLyricsCaches(cacheKey);

  /// 批量取歌词缓存（发送端用），避免逐首查询。
  Future<Map<String, LyricsCacheRecord>> getLyricsCachesByKeys(
    Iterable<String> cacheKeys,
  ) => _db.getLyricsCachesByKeys(cacheKeys);

  Future<List<LyricsCacheRecord>> getLyricsCachesByPrefix(String prefix) =>
      _db.getLyricsCachesByPrefix(prefix);

  Stream<List<LyricsCacheRecord>> watchLyricsCaches(String cacheKey) =>
      _db.watchLyricsCaches(cacheKey);

  Future<void> setSelectedTranslationLanguage(
    String cacheKey,
    String languageCode,
  ) => _db.setSelectedTranslationLanguage(cacheKey, languageCode);

  Future<String> getSelectedTranslationLanguage(String cacheKey) =>
      _db.getSelectedTranslationLanguage(cacheKey);

  Future<void> insertOrUpdateLyricsTranslationCache(
    LyricsTranslationCacheRecord record,
  ) => _db.insertOrUpdateLyricsTranslationCache(record);

  Future<List<LyricsTranslationCacheRecord>> getLyricsTranslationCaches(
    String cacheKey,
  ) => _db.getLyricsTranslationCaches(cacheKey);

  /// 批量取多语言译文（发送端用），避免逐首查询。
  Future<Map<String, List<LyricsTranslationCacheRecord>>>
  getLyricsTranslationCachesByKeys(Iterable<String> cacheKeys) =>
      _db.getLyricsTranslationCachesByKeys(cacheKeys);

  Stream<List<LyricsTranslationCacheRecord>> watchLyricsTranslationCaches(
    String cacheKey,
  ) => _db.watchLyricsTranslationCaches(cacheKey);

  Future<int> insertLyricsHistory(LyricsHistoriesCompanion companion) =>
      _db.insertLyricsHistory(companion);

  Future<List<LyricsHistory>> getLyricsHistories(
    String cacheKey, {
    int limit = 30,
  }) =>
      _db.getLyricsHistories(cacheKey, limit: limit);

  Future<void> trimLyricsHistories(String cacheKey, {int maxCount = 30}) =>
      _db.trimLyricsHistories(cacheKey, maxCount: maxCount);

  Future<int> clearLyricsHistoriesByKey(String cacheKey) =>
      _db.clearLyricsHistoriesByKey(cacheKey);

  Future<void> insertOrUpdateAcoustIDCache(AcoustIDCacheRecord record) =>
      _db.insertOrUpdateAcoustIDCache(record);

  Future<AcoustIDCacheRecord?> getAcoustIDCache(String fingerprint) =>
      _db.getAcoustIDCache(fingerprint);

  Future<void> insertOrUpdateReleaseCoverCache(
    ReleaseCoverCacheRecord record,
  ) => _db.insertOrUpdateReleaseCoverCache(record);

  Future<ReleaseCoverCacheRecord?> getReleaseCoverCache(String releaseId) =>
      _db.getReleaseCoverCache(releaseId);

  Future<void> insertOrUpdateArtworkCache(ArtworkCacheRecord record) =>
      _db.insertOrUpdateArtworkCache(record);

  Future<ArtworkCacheRecord?> getArtworkCache(String md5) =>
      _db.getArtworkCache(md5);

  Future<void> insertOrUpdateArtistCache(ArtistCacheRecord record) =>
      _db.insertOrUpdateArtistCache(record);

  Future<ArtistCacheRecord?> getArtistCache(String queryKey) =>
      _db.getArtistCache(queryKey);

  Future<Map<String, ArtistCacheRecord>> getArtistCachesByKeys(
    Iterable<String> queryKeys,
  ) => _db.getArtistCachesByKeys(queryKeys);

  Future<List<ArtistCacheRecord>> getAllArtistCaches() =>
      _db.getAllArtistCaches();

  Future<void> insertOrUpdateArtistImageCache(ArtistImageCacheRecord record) =>
      _db.insertOrUpdateArtistImageCache(record);

  Future<ArtistImageCacheRecord?> getArtistImageCache(String artistId) =>
      _db.getArtistImageCache(artistId);

  Future<Map<String, ArtistImageCacheRecord>> getArtistImageCachesByIds(
    Iterable<String> artistIds,
  ) => _db.getArtistImageCachesByIds(artistIds);

  Future<SongMetadata?> getSongMetadata(String path) =>
      _db.getSongMetadata(path);

  Future<SongMetadata?> getRemoteSongMetadata(String virtualUri) =>
      _db.getRemoteSongMetadata(virtualUri);

  Future<void> insertOrUpdateRemoteSong(
    SongMetadata song, {
    String? coverArtId,
    String? suffix,
    int? bitRate,
    String? cachedFilePath,
  }) => _db.insertOrUpdateRemoteSong(
    song,
    coverArtId: coverArtId,
    suffix: suffix,
    bitRate: bitRate,
    cachedFilePath: cachedFilePath,
  );

  Future<void> deleteRemoteSongsByServerId(String serverId) =>
      _db.deleteRemoteSongsByServerId(serverId);

  Future<List<SongMetadata>> getRemoteSongsByServerId(String serverId) =>
      _db.getRemoteSongsByServerId(serverId);

  Future<void> saveRemoteLibraryCache({
    required String serverId,
    required String category,
    required String dataJson,
    int? count,
  }) =>
      _db.saveRemoteLibraryCache(
        serverId: serverId,
        category: category,
        dataJson: dataJson,
        count: count,
      );

  Future<({String dataJson, int? count, int updatedAtMillis})?> getRemoteLibraryCache({
    required String serverId,
    required String category,
  }) =>
      _db.getRemoteLibraryCache(
        serverId: serverId,
        category: category,
      );

  Future<void> clearRemoteLibraryCache({
    required String serverId,
    String? category,
  }) =>
      _db.clearRemoteLibraryCache(
        serverId: serverId,
        category: category,
      );

  Future<List<SongMetadata>> getAllSongMetadata() => _db.getAllSongMetadata();

  Future<List<SongMetadata>> getSongsUnderPath(String rootPath) =>
      _db.getSongsUnderPath(rootPath);

  Future<void> updateSongLoudness({
    required String path,
    double? trackLufs,
    double? trackPeak,
    double? albumLufs,
    double? albumPeak,
    required int loudnessSource,
    int? loudnessAnalyzedAt,
  }) => _db.updateSongLoudness(
    path: path,
    trackLufs: trackLufs,
    trackPeak: trackPeak,
    albumLufs: albumLufs,
    albumPeak: albumPeak,
    loudnessSource: loudnessSource,
    loudnessAnalyzedAt: loudnessAnalyzedAt,
  );

  Future<List<SongMetadata>> getLocalSongsNeedingLoudnessAnalysis({
    bool includeFailed = false,
  }) =>
      _db.getLocalSongsNeedingLoudnessAnalysis(includeFailed: includeFailed);

  Future<({int total, int analyzed, int failed})> getLocalLoudnessStats() =>
      _db.getLocalLoudnessStats();

  Future<int> getSongCountUnderPath(String rootPath) =>
      _db.getSongCountUnderPath(rootPath);

  Future<int> getSongDurationUnderPath(String rootPath) =>
      _db.getSongDurationUnderPath(rootPath);

  Future<SongMetadata?> getFirstSongWithArtworkUnderPath(String rootPath) =>
      _db.getFirstSongWithArtworkUnderPath(rootPath);

  Future<SongMetadata?> getRepresentativeSongUnderPath(
    String rootPath, {
    SortCriteria criteria = SortCriteria.filename,
    SortOrder order = SortOrder.ascending,
  }) =>
      _db.getRepresentativeSongUnderPath(
        rootPath,
        criteria: criteria,
        order: order,
      );

  Future<void> batchWriteFolderStats(
    Iterable<FolderStatsSnapshot> stats, {
    bool statsValid = true,
  }) =>
      _db.batchWriteFolderStats(stats, statsValid: statsValid);

  Future<void> batchWriteFolderCovers(Map<String, FolderCoverSnapshot> covers) =>
      _db.batchWriteFolderCovers(covers);

  Future<void> clearFolderEntryCovers(Iterable<String> folderPaths) =>
      _db.clearFolderEntryCovers(folderPaths);

  Future<List<FolderEntry>> loadAllFolderEntries() =>
      _db.loadAllFolderEntries();

  Future<Map<String, FolderStatsSnapshot>> getFolderStatsForPaths(
    Iterable<String> folderPaths,
  ) => _db.getFolderStatsForPaths(folderPaths);

  Future<Map<String, FolderCoverSnapshot>> getFolderCoversForPaths(
    Iterable<String> folderPaths,
  ) => _db.getFolderCoversForPaths(folderPaths);

  Future<Map<String, SongMetadata>> getAllFolderRepresentativeMetadata() =>
      _db.getAllFolderRepresentativeMetadata();

  Future<SongMetadata?> getFolderRepresentativeMetadata(String folderPath) =>
      _db.getFolderRepresentativeMetadata(folderPath);

  Future<void> removeFolderEntriesUnderRoots(Iterable<String> rootPaths) =>
      _db.removeFolderEntriesUnderRoots(rootPaths);

  Future<List<SongMetadata>> getSystemMediaSongs() =>
      _db.getSystemMediaSongs();

  Future<List<SongMetadata>> searchSongs(String query, {String? folderPath}) =>
      _db.searchSongs(query, folderPath: folderPath);

  Future<List<String>> searchFolderPaths(String query) =>
      _db.searchFolderPaths(query);

  Future<Map<String, SongMetadata>> getSongMetadataByPaths(
    Iterable<String> paths,
  ) => _db.getSongMetadataByPaths(paths);

  Future<List<SongMetadata>> findRemoteSongsByRemoteId(String remoteId) =>
      _db.findRemoteSongsByRemoteId(remoteId);

  Future<List<SongMetadata>> findSongsByTitleAndArtist({
    required String title,
    String? artist,
  }) =>
      _db.findSongsByTitleAndArtist(title: title, artist: artist);

  Future<void> recordSongPlayback({
    required String songPath,
    required int playedAt,
    int? playedDurationMillis,
    int? songDurationMillis,
    String? source,
  }) => _db.recordSongPlayback(
    songPath: songPath,
    playedAt: playedAt,
    playedDurationMillis: playedDurationMillis,
    songDurationMillis: songDurationMillis,
    source: source,
  );

  Stream<List<LibraryInsightSongRecord>> watchRecentlyAddedSongs({
    int? startAtMillis,
    int? limit = 500,
  }) => _db.watchRecentlyAddedSongs(
        startAtMillis: startAtMillis,
        limit: limit,
      );

  Stream<List<LibraryInsightSongRecord>> watchMostPlayedSongs({
    int? startAtMillis,
    int? limit = 500,
  }) => _db.watchMostPlayedSongs(
        startAtMillis: startAtMillis,
        limit: limit,
      );

  Stream<List<LibraryInsightSongRecord>> watchRecentlyPlayedSongs({
    int? startAtMillis,
    int? limit = 500,
  }) => _db.watchRecentlyPlayedSongs(
        startAtMillis: startAtMillis,
        limit: limit,
      );

  Future<int> syncSongSourcePresence({
    required int sourceMask,
    required Iterable<String> presentPaths,
    Iterable<String>? scopeRoots,
  }) => _db.syncSongSourcePresence(
    sourceMask: sourceMask,
    presentPaths: presentPaths,
        scopeRoots: scopeRoots,
      );

  Future<void> markRootScanSeenWithToken(
    Iterable<String> paths, {
    required int scanToken,
    required int sourceMask,
  }) => _db.markRootScanSeenWithToken(
    paths,
    scanToken: scanToken,
    sourceMask: sourceMask,
  );

  Future<RootScanSweepResult> sweepRootScanState({
    required int scanToken,
    required int sourceMask,
    required Iterable<String> activeRoots,
  }) => _db.sweepRootScanState(
    scanToken: scanToken,
    sourceMask: sourceMask,
    activeRoots: activeRoots,
  );

  Future<void> bindSongToRoot(String songPath, String rootPath) =>
      _db.bindSongToRoot(songPath, rootPath);

  Future<void> bindSongsToRootBatch(
    Iterable<String> songPaths,
    String rootPath,
  ) => _db.bindSongsToRootBatch(songPaths, rootPath);

  Future<void> unbindRootPaths(Iterable<String> rootPaths) =>
      _db.unbindRootPaths(rootPaths);

  Future<RootScanSweepResult> sweepOrphanSongs({int chunkSize = 2000}) =>
      _db.sweepOrphanSongs(chunkSize: chunkSize);

  Future<void> deleteSongByPath(String path) => _db.deleteSongByPath(path);

  Future<void> softDeleteSongsUnderPath(
    String rootPath, {
    int? maxCreatedAt,
  }) =>
      _db.softDeleteSongsUnderPath(rootPath, maxCreatedAt: maxCreatedAt);

  Future<void> clearAll() => _db.clearAllSongs();

  Future<void> clearSongsExceptExternal() => _db.clearSongsExceptExternal();

  Future<void> clearWaveformCache() => _db.clearWaveformCache();

  Future<void> clearLyricsCache() => _db.clearLyricsCache();

  Future<void> clearLyricsCacheByKey(String cacheKey) =>
      _db.clearLyricsCacheByKey(cacheKey);

  Future<void> clearLyricsTranslationCache() =>
      _db.clearLyricsTranslationCache();

  Future<void> clearLyricsTranslationCacheByKey(String cacheKey) =>
      _db.clearLyricsTranslationCacheByKey(cacheKey);

  Future<List<LyricsCacheRecord>> getAllLyricsCaches() =>
      _db.getAllLyricsCaches();

  Future<List<LyricsTranslationCacheRecord>> getAllLyricsTranslationCaches() =>
      _db.getAllLyricsTranslationCaches();

  Future<Map<String, int>> getAllSongRatings() => _db.getAllSongRatings();

  Future<Map<String, int>> getAllFileRatings() => _db.getAllFileRatings();

  Stream<Map<String, int>> watchAllFileRatings() => _db.watchAllFileRatings();

  Future<void> setSongRating(String songPath, int rating) =>
      _db.setSongRating(songPath, rating);

  Future<void> deleteSongRating(String songPath) =>
      _db.deleteSongRating(songPath);

  Future<void> clearAllSongRatings() => _db.clearAllSongRatings();

  Future<Map<String, Uint8List>> getAllArtworkPalettes() =>
      _db.getAllArtworkPalettes();

  Future<List<ArtworkPaletteRecord>> getAllArtworkPaletteRecords() =>
      _db.getAllArtworkPaletteRecords();

  Future<Uint8List?> getArtworkPalette(String artworkHash) =>
      _db.getArtworkPalette(artworkHash);

  Future<void> upsertArtworkPalette(
    String artworkHash,
    Uint8List profileBlob,
  ) => _db.upsertArtworkPalette(artworkHash, profileBlob);

  Future<void> upsertArtworkPaletteWithTimestamp(
    String artworkHash,
    Uint8List profileBlob,
    int updatedAtMillis,
  ) => _db.upsertArtworkPaletteWithTimestamp(
    artworkHash,
    profileBlob,
    updatedAtMillis,
  );

  Future<void> upsertArtworkPalettesBatch(List<ArtworkPaletteRecord> records) =>
      _db.upsertArtworkPalettesBatch(records);

  Future<void> deleteArtworkPalette(String artworkHash) =>
      _db.deleteArtworkPalette(artworkHash);

  Future<SongMetadata?> updateSongArtworkFields({
    required String path,
    String? artworkPath,
    String? thumbnailPath,
    int? artworkWidth,
    int? artworkHeight,
    Uint8List? themeColorsBlob,
    bool? hasArtwork,
    required int artworkSource,
    int? artworkUpdatedAt,
    bool updateVideoCoverPath = false,
    String? videoCoverPath,
  }) => _db.updateSongArtworkFields(
    path: path,
    artworkPath: artworkPath,
    thumbnailPath: thumbnailPath,
    artworkWidth: artworkWidth,
    artworkHeight: artworkHeight,
    themeColorsBlob: themeColorsBlob,
    hasArtwork: hasArtwork,
    artworkSource: artworkSource,
    artworkUpdatedAt: artworkUpdatedAt,
    updateVideoCoverPath: updateVideoCoverPath,
    videoCoverPath: videoCoverPath,
  );

  Future<bool> isArtworkFileReferencedByOtherSong(
    String filePath, {
    String? excludingSongPath,
  }) => _db.isArtworkFileReferencedByOtherSong(
    filePath,
    excludingSongPath: excludingSongPath,
  );

  Future<int> enqueueScrobble(ScrobbleQueuesCompanion entry) =>
      _db.enqueueScrobble(entry);

  Future<List<ScrobbleQueue>> takePendingScrobbles({int limit = 50}) =>
      _db.takePendingScrobbles(limit: limit);

  Future<void> deleteScrobbles(Iterable<int> ids) => _db.deleteScrobbles(ids);

  Future<void> markScrobblesFailed(Iterable<int> ids, String error) =>
      _db.markScrobblesFailed(ids, error);

  Future<int> countPendingScrobbles() => _db.countPendingScrobbles();

  Future<void> purgeDeadScrobbles() => _db.purgeDeadScrobbles();

  Future<void> healIosSandboxPaths() => _db.healIosSandboxPaths();

  Future<void> migrateIosPathPrefixes(
    Map<String, String> prefixReplacements,
  ) => _db.migrateIosPathPrefixes(prefixReplacements);

  /// 把一个根目录下的所有记录迁到新路径。
  ///
  /// 不含平台语义：Linux 的挂载点变化、Apple 的容器 UUID 变化、Flatpak 的
  /// portal documentId 重挂载都走这里。
  Future<void> migrateRootPath(String oldRoot, String newRoot) async {
    if (oldRoot == newRoot) return;
    debugPrint('[PathMigration] root path change detected.');
    debugPrint('[PathMigration] Old root: $oldRoot');
    debugPrint('[PathMigration] New root: $newRoot');

    // 1. Update songs table
    await _db.customStatement(
      'UPDATE songs SET path = REPLACE(path, ?, ?), '
      'artworkPath = REPLACE(artworkPath, ?, ?), '
      'thumbnailPath = REPLACE(thumbnailPath, ?, ?) '
      'WHERE path LIKE ? OR artworkPath LIKE ? OR thumbnailPath LIKE ?',
      <Object>[
        oldRoot,
        newRoot,
        oldRoot,
        newRoot,
        oldRoot,
        newRoot,
        '$oldRoot%',
        '$oldRoot%',
        '$oldRoot%',
      ],
    );

    // 2. Update song_play_history table
    await _db.customStatement(
      'UPDATE song_play_history SET songPath = REPLACE(songPath, ?, ?) '
      'WHERE songPath LIKE ?',
      <Object>[oldRoot, newRoot, '$oldRoot%'],
    );

    // 2.1 Update song_ratings table
    await _db.customStatement(
      'UPDATE song_ratings SET songPath = REPLACE(songPath, ?, ?) '
      'WHERE songPath LIKE ?',
      <Object>[oldRoot, newRoot, '$oldRoot%'],
    );

    // 3. Update lyrics_cache table (cacheKey contains the filePath as prefix, e.g. filePath|title|...)
    await _db.customStatement(
      'UPDATE lyrics_cache SET cacheKey = REPLACE(cacheKey, ?, ?) '
      'WHERE cacheKey LIKE ?',
      <Object>[oldRoot, newRoot, '$oldRoot%'],
    );

    // 4. Update lyrics_translation_cache table
    await _db.customStatement(
      'UPDATE lyrics_translation_cache SET cacheKey = REPLACE(cacheKey, ?, ?) '
      'WHERE cacheKey LIKE ?',
      <Object>[oldRoot, newRoot, '$oldRoot%'],
    );

    // 5. Update artist_image_cache table
    await _db.customStatement(
      'UPDATE artist_image_cache SET imagePath = REPLACE(imagePath, ?, ?) '
      'WHERE imagePath LIKE ?',
      <Object>[oldRoot, newRoot, '$oldRoot%'],
    );

    final prefs = await SharedPreferences.getInstance();

    // 6. Migrate playlists (file + legacy SharedPreferences)
    try {
      final appSupportDir = await getApplicationSupportDirectory();
      final playlistsFile = File(p.join(appSupportDir.path, 'playlists.json'));
      String? playlistsJson;
      if (await playlistsFile.exists()) {
        playlistsJson = await playlistsFile.readAsString();
      } else {
        playlistsJson = prefs.getString('playlists');
      }
      if (playlistsJson != null && playlistsJson.trim().isNotEmpty) {
        final List<dynamic> jsonList = jsonDecode(playlistsJson);
        bool changed = false;
        for (final playlist in jsonList) {
          if (playlist is Map<String, dynamic>) {
            final songs = playlist['songs'];
            if (songs is List) {
              for (final song in songs) {
                if (song is Map<String, dynamic>) {
                  final path = song['path'];
                  if (path is String && path.startsWith(oldRoot)) {
                    song['path'] = path.replaceFirst(oldRoot, newRoot);
                    changed = true;
                  }
                  final thumbnailPath = song['thumbnailPath'];
                  if (thumbnailPath is String &&
                      thumbnailPath.startsWith(oldRoot)) {
                    song['thumbnailPath'] = thumbnailPath.replaceFirst(
                      oldRoot,
                      newRoot,
                    );
                    changed = true;
                  }
                }
              }
            }
          }
        }
        if (changed || !await playlistsFile.exists()) {
          final parent = playlistsFile.parent;
          if (!parent.existsSync()) {
            await parent.create(recursive: true);
          }
          final tmpFile = File('${playlistsFile.path}.tmp');
          await tmpFile.writeAsString(jsonEncode(jsonList), flush: true);
          if (await playlistsFile.exists()) {
            await playlistsFile.delete();
          }
          await tmpFile.rename(playlistsFile.path);
          debugPrint('[PathMigration] Migrated playlists file.');
        }
        if (prefs.containsKey('playlists')) {
          await prefs.remove('playlists');
        }
      }
    } catch (e) {
      debugPrint('[PathMigration] Failed to migrate playlists: $e');
    }

    // 7. Migrate playback_session (file + legacy SharedPreferences)
    try {
      final appSupportDir = await getApplicationSupportDirectory();
      final sessionFile = File(p.join(appSupportDir.path, 'playback_session.json'));
      String? rawSession;
      if (await sessionFile.exists()) {
        rawSession = await sessionFile.readAsString();
      } else {
        rawSession = prefs.getString('playback_session_v1');
      }
      if (rawSession != null && rawSession.trim().isNotEmpty) {
        final decoded = jsonDecode(rawSession);
        if (decoded is Map<String, dynamic>) {
          bool changed = false;
          final queue = decoded['queue'];
          if (queue is List) {
            for (final song in queue) {
              if (song is Map<String, dynamic>) {
                final path = song['path'];
                if (path is String && path.startsWith(oldRoot)) {
                  song['path'] = path.replaceFirst(oldRoot, newRoot);
                  changed = true;
                }
                final thumbnailPath = song['thumbnailPath'];
                if (thumbnailPath is String &&
                    thumbnailPath.startsWith(oldRoot)) {
                  song['thumbnailPath'] = thumbnailPath.replaceFirst(
                    oldRoot,
                    newRoot,
                  );
                  changed = true;
                }
              }
            }
          }
          if (changed || !await sessionFile.exists()) {
            final parent = sessionFile.parent;
            if (!parent.existsSync()) {
              await parent.create(recursive: true);
            }
            final tmpFile = File('${sessionFile.path}.tmp');
            await tmpFile.writeAsString(jsonEncode(decoded), flush: true);
            if (await sessionFile.exists()) {
              await sessionFile.delete();
            }
            await tmpFile.rename(sessionFile.path);
            debugPrint('[PathMigration] Migrated playback_session file.');
          }
          if (prefs.containsKey('playback_session_v1')) {
            await prefs.remove('playback_session_v1');
          }
        }
      }
    } catch (e) {
      debugPrint('[PathMigration] Failed to migrate playback_session: $e');
    }
  }
}


String _normalizePath(String path) {
  final trimmed = path.trim();
  if (RemoteMediaResolver.isRemoteUri(trimmed) ||
      ScannerPathUtils.isPlatformMediaUri(trimmed)) {
    return trimmed;
  }
  var normalized = p.normalize(trimmed);
  if (Platform.isWindows) {
    normalized = normalized.replaceAll('/', r'\');
    if (normalized.length > 3 && normalized.endsWith(r'\')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
  } else if (normalized.length > 1 && normalized.endsWith('/')) {
    normalized = normalized.substring(0, normalized.length - 1);
  }
  return normalized;
}

String _pathLookupKey(String path) {
  final normalized = _normalizePath(path);
  return Platform.isWindows ? normalized.toLowerCase() : normalized;
}

bool _pathsEqual(String left, String right) {
  final normalizedLeft = _normalizePath(left);
  final normalizedRight = _normalizePath(right);
  if (Platform.isWindows) {
    return normalizedLeft.toLowerCase() == normalizedRight.toLowerCase();
  }
  return normalizedLeft == normalizedRight;
}

bool _isWithinAnyRoot(String path, List<String> roots) {
  for (final root in roots) {
    if (_pathsEqual(path, root)) return true;
    if (Platform.isWindows) {
      if (p.isWithin(root.toLowerCase(), path.toLowerCase())) return true;
    } else if (p.isWithin(root, path)) {
      return true;
    }
  }
  return false;
}

int? _mergeSourceFlags(int? existing, int? incoming) {
  const recognizedSourceMask =
      SongSourceFlags.rootScan |
      SongSourceFlags.systemMedia |
      SongSourceFlags.remote;
  if (incoming == null) {
    if (existing == null) return null;
    var flags = existing;
    if ((flags & recognizedSourceMask) != 0) {
      flags &= ~SongSourceFlags.external;
    }
    return flags;
  }
  if (existing == null) {
    var flags = incoming;
    if ((flags & recognizedSourceMask) != 0) {
      flags &= ~SongSourceFlags.external;
    }
    return flags;
  }
  var merged = existing | incoming;
  if ((merged & recognizedSourceMask) != 0) {
    merged &= ~SongSourceFlags.external;
  }
  return merged;
}

