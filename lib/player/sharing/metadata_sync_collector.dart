import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/metadata/artwork_resolver.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/sharing/lan_sync_protocol.dart';
import 'package:vynody/player/sharing/metadata_sync_models.dart';
import 'package:vynody/utils/artwork_signature.dart';

/// 发送端收集单个封面 Blob 的来源描述符。
class ArtworkBlobSource {
  final String artworkHash;
  final String blobMd5;
  final int sizeBytes;
  final bool isRawOriginal;
  final String ext;
  final String? filePath;
  final Uint8List? rawBytes;

  const ArtworkBlobSource({
    required this.artworkHash,
    required this.blobMd5,
    required this.sizeBytes,
    required this.isRawOriginal,
    required this.ext,
    this.filePath,
    this.rawBytes,
  });

  Future<Uint8List> readBytes() async {
    if (rawBytes != null) return rawBytes!;
    final path = filePath;
    if (path == null || path.isEmpty) {
      throw StateError('Artwork blob source has no bytes or path: $artworkHash');
    }
    return File(path).readAsBytes(); // scoped_file_access: allow-private-io
  }
}

/// 一次预检收集后保留在发送端的本地查找表，供冲突弹窗预览与按需上传复用。
class MetadataSyncCollectorSession {
  final Set<LanMetadataScope> scopes;
  final MetadataSyncSummary summary;
  final List<LyricsPreflightItem> lyricsItems;
  final List<PalettePreflightItem> paletteItems;
  final List<ArtworkPreflightItem> artworkItems;
  final List<VideoCoverPreflightItem> videoCoverItems;

  /// `lyricsKey -> (song, cacheKey)`
  final Map<String, ({SongMetadata song, String cacheKey})> lyricsTargetsByKey;

  /// `artworkHash -> ArtworkPaletteRecord`
  final Map<String, ArtworkPaletteRecord> paletteRecordsByHash;

  /// `artworkHash -> ArtworkBlobSource`（同时覆盖自定义封面与视频首帧）
  final Map<String, ArtworkBlobSource> artworkSourcesByHash;

  /// `videoCoverHash -> local video file path`
  final Map<String, String> videoPathsByHash;

  /// `artworkHash -> 本地缩略图路径`，供冲突弹窗展示预览图。
  final Map<String, String> previewThumbnailsByHash;

  /// `artworkHash -> 关联曲目标签`，供配色冲突弹窗识别。
  final Map<String, String> paletteSongLabelsByHash;

  const MetadataSyncCollectorSession({
    required this.scopes,
    required this.summary,
    required this.lyricsItems,
    required this.paletteItems,
    required this.artworkItems,
    required this.videoCoverItems,
    required this.lyricsTargetsByKey,
    required this.paletteRecordsByHash,
    required this.artworkSourcesByHash,
    required this.videoPathsByHash,
    required this.previewThumbnailsByHash,
    required this.paletteSongLabelsByHash,
  });

  Map<String, dynamic> buildPreflightPayload(String sessionToken) => {
    'session_token': sessionToken,
    if (scopes.contains(LanMetadataScope.lyrics))
      'lyrics': lyricsItems.map((e) => e.toJson()).toList(growable: false),
    if (scopes.contains(LanMetadataScope.palettes))
      'palettes': paletteItems.map((e) => e.toJson()).toList(growable: false),
    if (scopes.contains(LanMetadataScope.customArtwork))
      'artworks': artworkItems.map((e) => e.toJson()).toList(growable: false),
    if (scopes.contains(LanMetadataScope.videoCover))
      'video_covers': videoCoverItems
          .map((e) => e.toJson())
          .toList(growable: false),
  };
}

/// 发送端元数据收集器：负责发送前体积预估、轻量 preflight 与按需数据提取。
class MetadataSyncCollector {
  MetadataSyncCollector(
    this._db, {
    Future<Uint8List?> Function(String songPath)? rawArtworkBytesReader,
  }) : _rawArtworkBytesReader = rawArtworkBytesReader;

  final MetadataDatabase _db;
  final Future<Uint8List?> Function(String songPath)? _rawArtworkBytesReader;

  /// 仅做轻量统计，供配置对话框展示预计条数、去重 Blob 数与预计传输体积。
  Future<MetadataSyncSummary> collectSummary(
    Set<LanMetadataScope> scopes,
  ) async {
    final allSongs =
        scopes.contains(LanMetadataScope.lyrics) ||
            scopes.contains(LanMetadataScope.customArtwork) ||
            scopes.contains(LanMetadataScope.videoCover)
        ? await _db.getAllSongMetadata()
        : const <SongMetadata>[];

    final byScope = <LanMetadataScope, MetadataScopeSummary>{};

    if (scopes.contains(LanMetadataScope.lyrics)) {
      byScope[LanMetadataScope.lyrics] = await _estimateLyrics(allSongs);
    }
    if (scopes.contains(LanMetadataScope.palettes)) {
      byScope[LanMetadataScope.palettes] = await _estimatePalettes();
    }
    if (scopes.contains(LanMetadataScope.customArtwork)) {
      byScope[LanMetadataScope.customArtwork] = _estimateCustomArtworks(
        allSongs,
      );
    }
    if (scopes.contains(LanMetadataScope.videoCover)) {
      byScope[LanMetadataScope.videoCover] = await _estimateVideoCovers(
        allSongs,
      );
    }

    return MetadataSyncSummary(scopes: Set.unmodifiable(scopes), byScope: byScope);
  }

  /// 构建轻量 `preflight` 清单（不含歌词正文、配色 blob 或图片/视频字节）。
  Future<MetadataSyncCollectorSession> collectPreflight(
    Set<LanMetadataScope> scopes,
  ) async {
    final allSongs = await _db.getAllSongMetadata();
    final previewThumbnailsByHash = <String, String>{};
    final paletteSongLabelsByHash = <String, String>{};

    for (final song in allSongs) {
      final hash = resolveArtworkHashSync(
        thumbnailPath: song.thumbnailPath,
        artworkPath: song.artworkPath,
      );
      if (hash == null) continue;
      final thumb = song.thumbnailPath;
      if (thumb != null &&
          thumb.isNotEmpty &&
          !previewThumbnailsByHash.containsKey(hash) &&
          File(thumb).existsSync()) { // scoped_file_access: allow-private-io
        previewThumbnailsByHash[hash] = thumb;
      }
      paletteSongLabelsByHash.putIfAbsent(hash, () => _formatSongLabel(song));
    }

    final lyricsItems = <LyricsPreflightItem>[];
    final lyricsTargetsByKey = <String, ({SongMetadata song, String cacheKey})>{};
    var lyricsBytes = 0;

    if (scopes.contains(LanMetadataScope.lyrics)) {
      final songByCacheKey = <String, SongMetadata>{};
      for (final song in allSongs) {
        songByCacheKey[_lyricsCacheKeyOf(song)] = song;
      }
      final caches = await _db.getLyricsCachesByKeys(songByCacheKey.keys);
      final exportKeys = caches.entries
          .where((e) => e.value.source != LyricsCacheSource.none)
          .map((e) => e.key)
          .toList(growable: false);
      final translationsByKey = exportKeys.isEmpty
          ? const <String, List<LyricsTranslationCacheRecord>>{}
          : await _db.getLyricsTranslationCachesByKeys(exportKeys);

      for (final cacheKey in exportKeys) {
        final song = songByCacheKey[cacheKey];
        final record = caches[cacheKey];
        if (song == null || record == null) continue;
        final translations =
            translationsByKey[cacheKey] ?? const <LyricsTranslationCacheRecord>[];
        lyricsItems.add(
          LyricsPreflightItem(
            key: cacheKey,
            senderPath: song.path,
            title: song.title,
            artist: song.artist,
            album: song.album,
            durationMs: song.duration,
            contentHash: lyricsContentHashOf(record),
            source: record.source.dbValue,
            updatedAtMillis: record.updatedAtMillis,
            translationCount: translations.length,
          ),
        );
        lyricsTargetsByKey[cacheKey] = (song: song, cacheKey: cacheKey);
        lyricsBytes += (record.syncedLyrics?.length ?? 0) * 2 +
            record.syncedLines.length * 64 +
            translations.fold<int>(
              0,
              (sum, t) =>
                  sum +
                  t.translatedText.length +
                  t.translatedLines.fold<int>(0, (s, l) => s + l.length + 4),
            );
      }
    }

    final paletteItems = <PalettePreflightItem>[];
    final paletteRecordsByHash = <String, ArtworkPaletteRecord>{};
    var paletteBytes = 0;
    if (scopes.contains(LanMetadataScope.palettes)) {
      final records = await _db.getAllArtworkPaletteRecords();
      for (final record in records) {
        final hash = record.artworkHash.trim().toLowerCase();
        if (!isValidHex32(hash)) continue;
        if (record.profileBlob.isEmpty ||
            record.profileBlob.length > LanSyncLimits.maxPaletteBlobBytes) {
          continue;
        }
        paletteItems.add(
          PalettePreflightItem(
            artworkHash: hash,
            profileMd5: artworkBytesMd5(record.profileBlob),
            sizeBytes: record.profileBlob.length,
            updatedAtMillis: record.updatedAtMillis,
          ),
        );
        paletteRecordsByHash[hash] = record;
        paletteBytes += record.profileBlob.length;
      }
    }

    final artworkItems = <ArtworkPreflightItem>[];
    final artworkSourcesByHash = <String, ArtworkBlobSource>{};
    var artworkEstimatedBytes = 0;
    var hasEmbeddedFallback = false;

    if (scopes.contains(LanMetadataScope.customArtwork)) {
      for (final song in allSongs) {
        if (song.artworkSource != ArtworkSource.userCustom &&
            song.artworkSource != ArtworkSource.coverCompletion) {
          continue;
        }
        final source = await _resolveCustomArtworkSource(song);
        if (source == null) continue;

        final isNewBlob = !artworkSourcesByHash.containsKey(source.artworkHash);
        if (isNewBlob) {
          artworkSourcesByHash[source.artworkHash] = source;
          artworkEstimatedBytes += source.sizeBytes;
        }
        if (source.isRawOriginal) {
          hasEmbeddedFallback = true;
        }
        final thumb = song.thumbnailPath;
        if (thumb != null &&
            thumb.isNotEmpty &&
            !previewThumbnailsByHash.containsKey(source.artworkHash) &&
            File(thumb).existsSync()) { // scoped_file_access: allow-private-io
          previewThumbnailsByHash[source.artworkHash] = thumb;
        }
        paletteSongLabelsByHash.putIfAbsent(
          source.artworkHash,
          () => _formatSongLabel(song),
        );

        artworkItems.add(
          ArtworkPreflightItem(
            key: song.path,
            senderPath: song.path,
            title: song.title,
            artist: song.artist,
            album: song.album,
            durationMs: song.duration,
            artworkHash: source.artworkHash,
            artworkSource: song.artworkSource,
            updatedAtMillis: song.artworkUpdatedAt ??
                song.metadataImgScanned ??
                song.lastModifiedTime ??
                0,
            blobMd5: source.blobMd5,
            sizeBytes: source.sizeBytes,
            isRawOriginal: source.isRawOriginal,
            ext: source.ext,
          ),
        );
      }
    }

    final videoCoverItems = <VideoCoverPreflightItem>[];
    final videoPathsByHash = <String, String>{};
    final countedVideoFrameHashes = <String>{};
    var videoEstimatedBytes = 0;

    if (scopes.contains(LanMetadataScope.videoCover)) {
      for (final song in allSongs) {
        final videoPath = song.videoCoverPath;
        if (videoPath == null || videoPath.isEmpty) continue;
        final videoFile = File(videoPath); // scoped_file_access: allow-private-io
        if (!videoFile.existsSync()) continue;

        final videoHash = await _resolveVideoHash(videoPath);
        if (videoHash == null) continue;

        final frameSource = await _resolveVideoFirstFrameSource(song);
        if (frameSource == null) continue;

        final videoSize = await videoFile.length();
        final videoExt = normalizeBlobExtension(
          p.extension(videoPath),
          fallback: 'mp4',
        );

        if (!videoPathsByHash.containsKey(videoHash)) {
          videoPathsByHash[videoHash] = videoPath;
          videoEstimatedBytes += videoSize;
        }
        if (!artworkSourcesByHash.containsKey(frameSource.artworkHash)) {
          artworkSourcesByHash[frameSource.artworkHash] = frameSource;
        }
        if (countedVideoFrameHashes.add(frameSource.artworkHash)) {
          videoEstimatedBytes += frameSource.sizeBytes;
        }

        videoCoverItems.add(
          VideoCoverPreflightItem(
            key: song.path,
            senderPath: song.path,
            title: song.title,
            artist: song.artist,
            album: song.album,
            durationMs: song.duration,
            videoCoverHash: videoHash,
            videoSizeBytes: videoSize,
            videoExt: videoExt,
            updatedAtMillis: song.artworkUpdatedAt ??
                song.metadataImgScanned ??
                song.lastModifiedTime ??
                0,
            firstFrameArtworkHash: frameSource.artworkHash,
            firstFrameBlobMd5: frameSource.blobMd5,
            firstFrameSizeBytes: frameSource.sizeBytes,
            firstFrameIsRaw: frameSource.isRawOriginal,
            firstFrameExt: frameSource.ext,
          ),
        );
      }
    }

    final byScope = <LanMetadataScope, MetadataScopeSummary>{
      if (scopes.contains(LanMetadataScope.lyrics))
        LanMetadataScope.lyrics: MetadataScopeSummary(
          scope: LanMetadataScope.lyrics,
          itemCount: lyricsItems.length,
          blobCount: 0,
          estimatedBytes: lyricsBytes,
        ),
      if (scopes.contains(LanMetadataScope.palettes))
        LanMetadataScope.palettes: MetadataScopeSummary(
          scope: LanMetadataScope.palettes,
          itemCount: paletteItems.length,
          blobCount: 0,
          estimatedBytes: paletteBytes,
        ),
      if (scopes.contains(LanMetadataScope.customArtwork))
        LanMetadataScope.customArtwork: MetadataScopeSummary(
          scope: LanMetadataScope.customArtwork,
          itemCount: artworkItems.length,
          blobCount: artworkItems.map((e) => e.artworkHash).toSet().length,
          estimatedBytes: artworkEstimatedBytes,
          hasEmbeddedArtworkFallback: hasEmbeddedFallback,
        ),
      if (scopes.contains(LanMetadataScope.videoCover))
        LanMetadataScope.videoCover: MetadataScopeSummary(
          scope: LanMetadataScope.videoCover,
          itemCount: videoCoverItems.length,
          blobCount: videoPathsByHash.length + countedVideoFrameHashes.length,
          estimatedBytes: videoEstimatedBytes,
        ),
    };

    return MetadataSyncCollectorSession(
      scopes: Set.unmodifiable(scopes),
      summary: MetadataSyncSummary(scopes: Set.unmodifiable(scopes), byScope: byScope),
      lyricsItems: lyricsItems,
      paletteItems: paletteItems,
      artworkItems: artworkItems,
      videoCoverItems: videoCoverItems,
      lyricsTargetsByKey: lyricsTargetsByKey,
      paletteRecordsByHash: paletteRecordsByHash,
      artworkSourcesByHash: artworkSourcesByHash,
      videoPathsByHash: videoPathsByHash,
      previewThumbnailsByHash: previewThumbnailsByHash,
      paletteSongLabelsByHash: paletteSongLabelsByHash,
    );
  }

  /// 仅针对 `neededKeys` 构建完整歌词包（避免传输未匹配或被跳过的歌词正文）。
  Future<List<SongMetadataPackage>> buildLyricsPackagesForKeys(
    MetadataSyncCollectorSession session,
    Set<String> neededKeys,
  ) async {
    if (neededKeys.isEmpty) return const [];
    final targetCacheKeys = neededKeys
        .where((key) => session.lyricsTargetsByKey.containsKey(key))
        .toList(growable: false);
    if (targetCacheKeys.isEmpty) return const [];

    final caches = await _db.getLyricsCachesByKeys(targetCacheKeys);
    final translations = await _db.getLyricsTranslationCachesByKeys(
      targetCacheKeys,
    );
    final packages = <SongMetadataPackage>[];
    for (final cacheKey in targetCacheKeys) {
      final target = session.lyricsTargetsByKey[cacheKey];
      final cacheRecord = caches[cacheKey];
      if (target == null || cacheRecord == null) continue;
      final song = target.song;
      final trans = translations[cacheKey] ?? const [];
      packages.add(
        SongMetadataPackage(
          senderPath: song.path,
          title: song.title,
          artist: song.artist,
          album: song.album,
          durationMs: song.duration,
          lyricsCache: cacheRecord.toMap(),
          translations: trans.map((t) => t.toMap()).toList(growable: false),
          contentHash: lyricsContentHashOf(cacheRecord),
        ),
      );
    }
    return packages;
  }

  /// 仅针对 `neededHashes` 序列化配色方案。
  List<Map<String, dynamic>> buildPalettesPayload(
    MetadataSyncCollectorSession session,
    Set<String> neededHashes,
  ) {
    final result = <Map<String, dynamic>>[];
    for (final hash in neededHashes) {
      final record = session.paletteRecordsByHash[hash.toLowerCase()];
      if (record == null) continue;
      result.add({
        'artwork_hash': record.artworkHash.toLowerCase(),
        'profile_base64': base64Encode(record.profileBlob),
        'updated_at_millis': record.updatedAtMillis,
      });
    }
    return result;
  }

  Future<MetadataScopeSummary> _estimateLyrics(List<SongMetadata> songs) async {
    final cacheKeys = songs.map(_lyricsCacheKeyOf).toList(growable: false);
    final caches = await _db.getLyricsCachesByKeys(cacheKeys);
    final exportKeys = caches.entries
        .where((e) => e.value.source != LyricsCacheSource.none)
        .map((e) => e.key)
        .toList(growable: false);
    if (exportKeys.isEmpty) {
      return const MetadataScopeSummary(scope: LanMetadataScope.lyrics);
    }
    final translations = await _db.getLyricsTranslationCachesByKeys(exportKeys);
    var estimated = 0;
    for (final key in exportKeys) {
      final record = caches[key]!;
      estimated += (record.syncedLyrics?.length ?? 0) * 2 +
          record.syncedLines.length * 64 +
          (translations[key] ?? const []).fold<int>(
            0,
            (sum, t) =>
                sum +
                t.translatedText.length +
                t.translatedLines.fold<int>(0, (s, l) => s + l.length + 4),
          );
    }
    return MetadataScopeSummary(
      scope: LanMetadataScope.lyrics,
      itemCount: exportKeys.length,
      blobCount: 0,
      estimatedBytes: estimated,
    );
  }

  Future<MetadataScopeSummary> _estimatePalettes() async {
    final records = await _db.getAllArtworkPaletteRecords();
    var bytes = 0;
    var count = 0;
    for (final record in records) {
      if (!isValidHex32(record.artworkHash)) continue;
      if (record.profileBlob.isEmpty ||
          record.profileBlob.length > LanSyncLimits.maxPaletteBlobBytes) {
        continue;
      }
      count++;
      bytes += record.profileBlob.length;
    }
    return MetadataScopeSummary(
      scope: LanMetadataScope.palettes,
      itemCount: count,
      blobCount: 0,
      estimatedBytes: bytes,
    );
  }

  MetadataScopeSummary _estimateCustomArtworks(List<SongMetadata> songs) {
    final seenHashes = <String>{};
    var itemCount = 0;
    var estimatedBytes = 0;
    var hasEmbeddedFallback = false;

    for (final song in songs) {
      if (song.artworkSource != ArtworkSource.userCustom &&
          song.artworkSource != ArtworkSource.coverCompletion) {
        continue;
      }
      final artPath = song.artworkPath;
      if (artPath != null && artPath.isNotEmpty) {
        final file = File(artPath); // scoped_file_access: allow-private-io
        if (file.existsSync()) {
          final hash = extractArtworkHashFromPath(artPath);
          if (hash != null) {
            itemCount++;
            if (seenHashes.add(hash)) {
              estimatedBytes += file.lengthSync();
            }
          }
          continue;
        }
      }
      // 已写回源文件导致 artworkPath 为空：不把 500px 缩略图当大图计入，
      // 仅标记将在 preflight 阶段读取内嵌原图。
      itemCount++;
      hasEmbeddedFallback = true;
    }

    return MetadataScopeSummary(
      scope: LanMetadataScope.customArtwork,
      itemCount: itemCount,
      blobCount: seenHashes.length,
      estimatedBytes: estimatedBytes,
      hasEmbeddedArtworkFallback: hasEmbeddedFallback,
    );
  }

  Future<MetadataScopeSummary> _estimateVideoCovers(
    List<SongMetadata> songs,
  ) async {
    final seenVideos = <String>{};
    final seenFrames = <String>{};
    var itemCount = 0;
    var estimatedBytes = 0;

    for (final song in songs) {
      final videoPath = song.videoCoverPath;
      if (videoPath == null || videoPath.isEmpty) continue;
      final videoFile = File(videoPath); // scoped_file_access: allow-private-io
      if (!videoFile.existsSync()) continue;
      final videoHash = await _resolveVideoHash(videoPath);
      if (videoHash == null) continue;
      final artPath = song.artworkPath;
      if (artPath == null || artPath.isEmpty) continue;
      final artFile = File(artPath); // scoped_file_access: allow-private-io
      if (!artFile.existsSync()) continue;
      final frameHash = extractArtworkHashFromPath(artPath);
      if (frameHash == null) continue;

      itemCount++;
      if (seenVideos.add(videoHash)) {
        estimatedBytes += await videoFile.length();
      }
      if (seenFrames.add(frameHash)) {
        estimatedBytes += await artFile.length();
      }
    }

    return MetadataScopeSummary(
      scope: LanMetadataScope.videoCover,
      itemCount: itemCount,
      blobCount: seenVideos.length + seenFrames.length,
      estimatedBytes: estimatedBytes,
    );
  }

  Future<ArtworkBlobSource?> _resolveCustomArtworkSource(
    SongMetadata song,
  ) async {
    final artPath = song.artworkPath;
    if (artPath != null && artPath.isNotEmpty) {
      final file = File(artPath); // scoped_file_access: allow-private-io
      if (await file.exists()) {
        final artworkHash = extractArtworkHashFromPath(artPath);
        if (artworkHash != null && isValidHex32(artworkHash)) {
          final bytes = await file.readAsBytes();
          if (bytes.isNotEmpty) {
            return ArtworkBlobSource(
              artworkHash: artworkHash,
              blobMd5: artworkBytesMd5(bytes),
              sizeBytes: bytes.length,
              isRawOriginal: false,
              ext: normalizeBlobExtension(p.extension(artPath), fallback: 'webp'),
              filePath: artPath,
            );
          }
        }
      }
    }

    // artworkPath 缺失（例如写回音频文件后被删除）：回退读取内嵌原图，
    // 绝不使用 500px `_thumb.jpg` 冒充大图传输。
    try {
      Uint8List? rawBytes;
      if (_rawArtworkBytesReader != null) {
        rawBytes = await _rawArtworkBytesReader(song.path);
      } else {
        final raw = await ArtworkResolver.findRawArtwork(
          path: song.path,
          id: song.mediaId,
          artworkPath: null,
          readBytesForFile: true,
        );
        rawBytes = raw?.bytes;
        if ((rawBytes == null || rawBytes.isEmpty) &&
            raw?.filePath != null &&
            File(raw!.filePath!).existsSync()) { // scoped_file_access: allow-private-io
          rawBytes = await File(raw.filePath!).readAsBytes(); // scoped_file_access: allow-private-io
        }
      }
      if (rawBytes == null || rawBytes.isEmpty) return null;
      final md5Hex = artworkBytesMd5(rawBytes);
      return ArtworkBlobSource(
        artworkHash: md5Hex,
        blobMd5: md5Hex,
        sizeBytes: rawBytes.length,
        isRawOriginal: true,
        ext: _sniffImageExt(rawBytes),
        rawBytes: rawBytes,
      );
    } catch (e) {
      debugPrint(
        '[MetadataSyncCollector] Failed reading raw artwork for ${song.path}: $e',
      );
      return null;
    }
  }

  Future<ArtworkBlobSource?> _resolveVideoFirstFrameSource(
    SongMetadata song,
  ) async {
    final artPath = song.artworkPath;
    if (artPath == null || artPath.isEmpty) return null;
    final file = File(artPath); // scoped_file_access: allow-private-io
    if (!await file.exists()) return null;
    final artworkHash = extractArtworkHashFromPath(artPath);
    if (artworkHash == null || !isValidHex32(artworkHash)) return null;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return null;
    return ArtworkBlobSource(
      artworkHash: artworkHash,
      blobMd5: artworkBytesMd5(bytes),
      sizeBytes: bytes.length,
      isRawOriginal: false,
      ext: normalizeBlobExtension(p.extension(artPath), fallback: 'webp'),
      filePath: artPath,
    );
  }

  Future<String?> _resolveVideoHash(String videoPath) async {
    final fromName = extractArtworkHashFromPath(videoPath);
    if (fromName != null && isValidHex32(fromName)) {
      return fromName;
    }
    try {
      final file = File(videoPath); // scoped_file_access: allow-private-io
      if (!await file.exists()) return null;
      Digest? digest;
      final sink = sha256.startChunkedConversion(
        _SingleDigestSink((value) => digest = value),
      );
      await for (final chunk in file.openRead()) {
        sink.add(chunk);
      }
      sink.close();
      if (digest == null) return null;
      return digest!.toString().substring(0, 32).toLowerCase();
    } catch (e) {
      debugPrint('[MetadataSyncCollector] Video hash failed for $videoPath: $e');
      return null;
    }
  }

  static String _lyricsCacheKeyOf(SongMetadata song) {
    return LyricsQuery(
      filePath: song.path,
      fileName: p.basename(song.path),
      title: song.title,
      artist: song.artist,
      album: song.album,
      duration: song.duration != null
          ? Duration(milliseconds: song.duration!)
          : null,
    ).cacheKey;
  }

  static String _formatSongLabel(SongMetadata song) {
    final artist = song.artist.trim();
    final title = song.title.trim();
    if (artist.isEmpty) return title;
    return '$title — $artist';
  }

  static String _sniffImageExt(Uint8List bytes) {
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'webp';
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpg';
    }
    return 'jpg';
  }
}

class _SingleDigestSink implements Sink<Digest> {
  _SingleDigestSink(this._onValue);

  final void Function(Digest value) _onValue;

  @override
  void add(Digest data) => _onValue(data);

  @override
  void close() {}
}
