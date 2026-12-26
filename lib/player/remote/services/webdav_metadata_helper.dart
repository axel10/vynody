import 'package:flutter/foundation.dart';
import 'package:flutter_taglib/flutter_taglib.dart' as taglib;
import 'package:path/path.dart' as p;

import '../clients/webdav_client.dart';
import '../proxy/local_stream_proxy.dart';
import '../proxy/remote_media_resolver.dart';
import '../remote_server_models.dart';
import '../../metadata/disc_number_utils.dart';
import '../../metadata/metadata_database.dart';
import '../../metadata/metadata_helper.dart';
import '../../metadata/artwork_constants.dart';
import 'remote_metadata_scan_state.dart';

/// Helper for asynchronously extracting and caching audio metadata from WebDAV and SMB servers
/// using lightweight HTTP Range requests via flutter_taglib.
class RemoteMetadataHelper {
  /// Fetches audio metadata for a single remote file (WebDAV or SMB) via HTTP Range requests.
  static Future<SongMetadata?> fetchSongMetadata({
    required WebDavFile file,
    required RemoteServer server,
    required String password,
    int? sourceFlags,
  }) async {
    if (!file.isAudio) return null;

    if (!taglib.TagLibFile.isSupported) {
      debugPrint('[Remote Metadata] flutter_taglib is not supported on this platform.');
      return null;
    }

    // 「这次尝试过文本解析」的时间戳。远程文件常常没有 mtime（WebDavFile 由
    // 虚拟 URI 反推时 lastModified 为 null），所以不能拿 mtime 当扫描标记，
    // 否则队列补全器每次都会被判定为「没解析过」而反复联网读同一首。
    final int scannedAt = file.lastModified?.millisecondsSinceEpoch ??
        DateTime.now().millisecondsSinceEpoch;

    final String virtualUri;
    final String fullUrl;
    final Map<String, String>? headers;

    if (server.type == RemoteServerType.smb) {
      virtualUri = RemoteMediaResolver.buildRemoteUri(server, file.path);
      final (share, relPath) = RemoteMediaResolver.parseSmbParts(file.path);
      fullUrl = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: server.id,
        share: share,
        relativePath: relPath,
      );
      headers = null;
    } else {
      final client = WebDavClient(server: server, password: password);
      virtualUri = RemoteMediaResolver.buildWebDavUri(server.id, file.path);
      fullUrl = client.buildFullUrl(file.path);
      headers = client.authHeaders;
    }

    final effectiveSourceFlags = sourceFlags ?? SongSourceFlags.remote;
    final db = MetadataDatabase();
    final isIndexedRemote =
        (effectiveSourceFlags & SongSourceFlags.remote) != 0;
    final existing = isIndexedRemote
        ? await db.getSongMetadata(virtualUri)
        : (await db.getRemoteSongMetadata(virtualUri) ??
            await db.getSongMetadata(virtualUri));

    try {
      final tagData = await taglib.TagLibFile.readMetadataAsync(
        fullUrl,
        headers: headers,
        audioPropertiesStyle: taglib.TagLibAudioPropertiesStyle.fast,
        readCover: true,
        timeout: const Duration(seconds: 10),
      );

      if (tagData == null) {
        debugPrint(
          '[Remote Metadata] Skip TagLib metadata for "${file.name}": '
          'TagLib returned null (${taglib.TagLibFile.lastError ?? "read failed"}). '
          '${existing != null ? "Keeping existing metadata." : "Falling back to filename."}',
        );
        final fallbackMetadata = buildFailureMetadata(
          existing: existing,
          virtualUri: virtualUri,
          fileName: file.name,
          lastModifiedTime: file.lastModified?.millisecondsSinceEpoch ?? 0,
          failureMarker: remoteMetadataFailureMarker(),
          sourceFlags: effectiveSourceFlags,
        );
        await db.insertOrUpdateSong(fallbackMetadata);
        return fallbackMetadata;
      }

      // TagLib 在 HTTP range 读取失败/短读时不会报错，而是把读不全的标签整块丢掉：
      // success 仍是 true、时长可能还有，但标题/艺术家/专辑/封面集体变空。
      // 这种情况绝不能再写正数的扫描标记，否则这条记录会永久停在 Unknown。
      final bool readError = tagData.readError;
      if (readError) {
        debugPrint(
          '[Remote Metadata] Partial read for "${file.name}" '
          '(bytes were not fully read); marking for retry.',
        );
      }

      String? savedThumbnailPath;
      String? savedArtworkPath;
      int? artworkWidth;
      int? artworkHeight;
      Uint8List? themeColorsBlob;
      try {
        // 短读情况下封面字节可能残缺，跳过保存以避免覆盖已有正常封面。
        if (!readError &&
            tagData.hasCover &&
            tagData.coverData != null &&
            tagData.coverData!.isNotEmpty) {
          final coverBytes = tagData.coverData!;
          final artInfo = await MetadataHelper.saveArtworkAndThumbnail(
            virtualUri,
            coverBytes,
            saveLarge: false,
            thumbnailSize: vynodyArtworkThumbnailSize,
          );
          if (artInfo != null) {
            savedThumbnailPath = artInfo['thumbnailPath'] as String?;
            savedArtworkPath = artInfo['artworkPath'] as String?;
            artworkWidth = artInfo['width'] as int?;
            artworkHeight = artInfo['height'] as int?;
            themeColorsBlob = artInfo['themeColorsBlob'] as Uint8List?;
          }
        }
      } catch (e) {
        debugPrint('[Remote Metadata] Failed to save cover thumbnail for "${file.name}": $e');
      }

      final songMetadata = mergeTagData(
        existing: existing,
        virtualUri: virtualUri,
        fileName: file.name,
        tagData: tagData,
        lastModifiedTime: file.lastModified?.millisecondsSinceEpoch ?? 0,
        scannedAt: scannedAt,
        imgScannedAt: readError
            ? null
            : (file.lastModified?.millisecondsSinceEpoch ??
                DateTime.now().millisecondsSinceEpoch),
        sourceFlags: effectiveSourceFlags,
        savedThumbnailPath: savedThumbnailPath,
        savedArtworkPath: savedArtworkPath,
        artworkWidth: artworkWidth,
        artworkHeight: artworkHeight,
        themeColorsBlob: themeColorsBlob,
      );

      await db.insertOrUpdateSong(songMetadata);

      return songMetadata;
    } catch (e) {
      debugPrint(
        '[Remote Metadata] Error reading metadata for "${file.name}": $e. '
        '${existing != null ? "Keeping existing metadata." : "Falling back to filename."}',
      );
      final fallbackMetadata = buildFailureMetadata(
        existing: existing,
        virtualUri: virtualUri,
        fileName: file.name,
        lastModifiedTime: file.lastModified?.millisecondsSinceEpoch ?? 0,
        failureMarker: remoteMetadataFailureMarker(),
        sourceFlags: effectiveSourceFlags,
      );
      try {
        await db.insertOrUpdateSong(fallbackMetadata);
      } catch (_) {}
      return fallbackMetadata;
    }
  }

  /// Merges freshly parsed remote [tagData] on top of an [existing] DB row so
  /// columns not returned by `readMetadataAsync` (e.g. `createdAt`, `codec`,
  /// `fileRating`, loudness) and previously scanned values on partial reads are
  /// preserved instead of being overwritten with `NULL` / `Unknown`.
  @visibleForTesting
  static SongMetadata mergeTagData({
    required SongMetadata? existing,
    required String virtualUri,
    required String fileName,
    required taglib.BatchTagMetadata tagData,
    required int lastModifiedTime,
    required int scannedAt,
    required int? imgScannedAt,
    required int sourceFlags,
    String? savedThumbnailPath,
    String? savedArtworkPath,
    int? artworkWidth,
    int? artworkHeight,
    Uint8List? themeColorsBlob,
  }) {
    final fallbackTitle = p.basenameWithoutExtension(fileName);
    final rawTitle = tagData.title.trim();
    final rawArtist = tagData.artist.trim();
    final rawAlbumArtist = tagData.albumArtist.trim();
    final rawAlbum = tagData.album.trim();
    final rawFormat = tagData.format.trim();
    final parsedGenres = MetadataHelper.parseGenreTag(tagData.genre);
    final durationMs = tagData.duration.inMilliseconds;
    final hasNewArtwork = savedThumbnailPath != null || savedArtworkPath != null;

    String pickText(String incoming, String? prev, String fallback) {
      if (incoming.isNotEmpty) return incoming;
      final existingTrimmed = prev?.trim();
      if (existingTrimmed != null && existingTrimmed.isNotEmpty) {
        return existingTrimmed;
      }
      return fallback;
    }

    final resolvedTitle = pickText(
      rawTitle,
      existing?.title,
      fallbackTitle.isNotEmpty ? fallbackTitle : fileName,
    );
    final resolvedArtist = pickText(rawArtist, existing?.artist, 'Unknown');
    final resolvedAlbum = pickText(rawAlbum, existing?.album, 'Unknown');
    final resolvedAlbumArtist = rawAlbumArtist.isNotEmpty
        ? rawAlbumArtist
        : existing?.albumArtist;
    final resolvedDuration = durationMs > 0 ? durationMs : existing?.duration;
    final resolvedTrackNumber =
        tagData.track > 0 ? tagData.track : existing?.trackNumber;
    final resolvedDiscNumber = tagData.discNumber > 0
        ? tagData.discNumber
        : (existing?.discNumber ?? parseDiscNumberFromPath(virtualUri));
    final resolvedDiscTotal =
        tagData.discTotal > 0 ? tagData.discTotal : existing?.discTotal;
    final resolvedYear = tagData.year > 0 ? tagData.year : existing?.year;
    final resolvedBitrate =
        tagData.bitrate > 0 ? tagData.bitrate : existing?.bitrate;
    final resolvedSampleRate =
        tagData.sampleRate > 0 ? tagData.sampleRate : existing?.sampleRate;
    final resolvedChannels =
        tagData.channels > 0 ? tagData.channels : existing?.channels;
    final resolvedBitDepth =
        (tagData.bitDepth != null && tagData.bitDepth! > 0)
            ? tagData.bitDepth
            : existing?.bitDepth;
    final resolvedFormat = rawFormat.isNotEmpty ? rawFormat : existing?.format;
    final resolvedGenres = parsedGenres ?? existing?.genres;
    final resolvedLastModified = lastModifiedTime > 0
        ? lastModifiedTime
        : (existing?.lastModifiedTime ?? 0);
    final resolvedTextScanned =
        tagData.readError ? kRemoteMetadataNotFullyRead : scannedAt;
    final resolvedImgScanned =
        tagData.readError ? existing?.metadataImgScanned : imgScannedAt;

    if (existing != null) {
      return existing.copyWith(
        path: virtualUri,
        title: resolvedTitle,
        album: resolvedAlbum,
        artist: resolvedArtist,
        albumArtist: resolvedAlbumArtist,
        duration: resolvedDuration,
        trackNumber: resolvedTrackNumber,
        discNumber: resolvedDiscNumber,
        discTotal: resolvedDiscTotal,
        year: resolvedYear,
        bitrate: resolvedBitrate,
        sampleRate: resolvedSampleRate,
        channels: resolvedChannels,
        bitDepth: resolvedBitDepth,
        format: resolvedFormat,
        genres: resolvedGenres,
        thumbnailPath:
            hasNewArtwork ? savedThumbnailPath : existing.thumbnailPath,
        artworkPath: hasNewArtwork ? savedArtworkPath : existing.artworkPath,
        artworkWidth: hasNewArtwork ? artworkWidth : existing.artworkWidth,
        artworkHeight: hasNewArtwork ? artworkHeight : existing.artworkHeight,
        themeColorsBlob:
            hasNewArtwork ? themeColorsBlob : existing.themeColorsBlob,
        lastModifiedTime: resolvedLastModified,
        metadataTextScanned: resolvedTextScanned,
        metadataImgScanned: resolvedImgScanned,
        sourceFlags: existing.sourceFlags ?? sourceFlags,
      );
    }

    return SongMetadata(
      path: virtualUri,
      title: resolvedTitle,
      album: resolvedAlbum,
      artist: resolvedArtist,
      albumArtist: resolvedAlbumArtist,
      duration: resolvedDuration,
      trackNumber: resolvedTrackNumber,
      discNumber: resolvedDiscNumber,
      discTotal: resolvedDiscTotal,
      year: resolvedYear,
      bitrate: resolvedBitrate,
      sampleRate: resolvedSampleRate,
      channels: resolvedChannels,
      bitDepth: resolvedBitDepth,
      format: resolvedFormat,
      genres: resolvedGenres,
      thumbnailPath: savedThumbnailPath,
      artworkPath: savedArtworkPath,
      artworkWidth: artworkWidth,
      artworkHeight: artworkHeight,
      themeColorsBlob: themeColorsBlob,
      lastModifiedTime: resolvedLastModified,
      metadataTextScanned: resolvedTextScanned,
      metadataImgScanned: resolvedImgScanned,
      sourceFlags: sourceFlags,
    );
  }

  /// Builds metadata when remote tag reading fails or returns `null`.
  /// Preserves all existing metadata fields if the song is already in the DB,
  /// updating only [metadataTextScanned] to [failureMarker].
  @visibleForTesting
  static SongMetadata buildFailureMetadata({
    required SongMetadata? existing,
    required String virtualUri,
    required String fileName,
    required int lastModifiedTime,
    required int failureMarker,
    required int sourceFlags,
  }) {
    if (existing != null) {
      return existing.copyWith(
        path: virtualUri,
        metadataTextScanned: failureMarker,
        sourceFlags: existing.sourceFlags ?? sourceFlags,
      );
    }

    final fallbackTitle = p.basenameWithoutExtension(fileName);
    return SongMetadata(
      path: virtualUri,
      title: fallbackTitle.isNotEmpty ? fallbackTitle : fileName,
      album: 'Unknown',
      artist: 'Unknown',
      duration: null,
      trackNumber: null,
      thumbnailPath: null,
      lastModifiedTime: lastModifiedTime,
      metadataTextScanned: failureMarker,
      sourceFlags: sourceFlags,
    );
  }

  /// Concurrently processes a list of remote audio files (WebDAV or SMB) with a pool of workers.
  static Future<void> processBatchMetadata({
    required List<WebDavFile> files,
    required RemoteServer server,
    required String password,
    required void Function(String virtualUri, SongMetadata metadata, WebDavFile file) onMetadataLoaded,
    void Function(WebDavFile file)? onFileStart,
    int concurrency = 3,
    bool Function()? isCancelled,
  }) async {
    final audioFiles = files.where((f) => f.isAudio).toList();
    if (audioFiles.isEmpty) return;

    final queue = List<WebDavFile>.from(audioFiles);
    final workerCount = concurrency.clamp(1, 4);

    Future<void> worker() async {
      while (queue.isNotEmpty) {
        if (isCancelled?.call() == true) return;
        final file = queue.removeAt(0);
        onFileStart?.call(file);

        final meta = await fetchSongMetadata(
          file: file,
          server: server,
          password: password,
        );

        if (isCancelled?.call() == true) return;

        if (meta != null) {
          final virtualUri = RemoteMediaResolver.buildRemoteUri(server, file.path);
          onMetadataLoaded(virtualUri, meta, file);
        }
      }
    }

    final workers = List.generate(
      workerCount.clamp(1, queue.length),
      (_) => worker(),
    );
    await Future.wait(workers);
  }
}

/// Backwards compatibility alias for WebDavMetadataHelper
typedef WebDavMetadataHelper = RemoteMetadataHelper;

