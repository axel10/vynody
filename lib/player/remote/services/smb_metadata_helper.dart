import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_taglib/flutter_taglib.dart' as taglib;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';

import '../clients/smb_client.dart';
import '../proxy/local_stream_proxy.dart';
import '../proxy/remote_media_resolver.dart';
import '../remote_server_models.dart';
import '../../metadata/disc_number_utils.dart';
import '../../metadata/metadata_database.dart';
import '../../metadata/metadata_helper.dart';

/// Helper for asynchronously extracting and caching audio metadata from SMB servers
/// using lightweight HTTP Range requests through [LocalStreamProxy] via [flutter_taglib].
class SmbMetadataHelper {
  /// Fetches audio metadata for a single SMB file via LocalStreamProxy HTTP Range requests.
  static Future<SongMetadata?> fetchSmbSongMetadata({
    required SmbFile file,
    required RemoteServer server,
  }) async {
    if (!file.isAudio) return null;

    final virtualUri = RemoteMediaResolver.buildSmbUri(server.id, file.share, file.path);
    final fullUrl = await LocalStreamProxy.instance.buildSmbStreamUrl(
      serverId: server.id,
      share: file.share,
      relativePath: file.path,
    );

    if (!taglib.TagLibFile.isSupported) {
      debugPrint('[SMB Metadata] flutter_taglib is not supported on this platform.');
      return null;
    }

    final db = MetadataDatabase();
    SongMetadata? existing;
    try {
      existing = await db.getSongMetadata(virtualUri);
    } catch (_) {}

    final lastModifiedTime = file.lastModified?.millisecondsSinceEpoch ?? 0;

    try {
      final tagData = await taglib.TagLibFile.readMetadataAsync(
        fullUrl,
        audioPropertiesStyle: taglib.TagLibAudioPropertiesStyle.fast,
        readCover: true,
        timeout: const Duration(seconds: 10),
      );

      if (tagData == null) {
        debugPrint(
          '[SMB Metadata] Skip TagLib metadata for "${file.name}": '
          'TagLib returned null (${taglib.TagLibFile.lastError ?? "read failed"}). '
          '${existing != null ? "Keeping existing metadata." : "Falling back to filename."}',
        );
        final fallbackMetadata = _buildFallbackMetadata(
          existing: existing,
          virtualUri: virtualUri,
          fileName: file.name,
          lastModifiedTime: lastModifiedTime,
        );
        await db.insertOrUpdateSong(fallbackMetadata);
        return fallbackMetadata;
      }

      String? savedThumbnailPath;
      try {
        if (!tagData.readError &&
            tagData.hasCover &&
            tagData.coverData != null &&
            tagData.coverData!.isNotEmpty) {
          final coverBytes = tagData.coverData!;
          final md5Hex = md5.convert(coverBytes).toString();
          final supportDir = await getApplicationSupportDirectory();
          final thumbnailsDir = Directory(p.join(supportDir.path, 'thumbnails'));
          if (!thumbnailsDir.existsSync()) {
            await thumbnailsDir.create(recursive: true);
          }
          final thumbFile = File(p.join(thumbnailsDir.path, '${md5Hex}_thumb.jpg'));
          if (!thumbFile.existsSync()) {
            // 原子写入：先写唯一临时文件再 rename，避免并发写同一 MD5 缩略图造成截断/损坏。
            final tempPath =
                '${thumbFile.path}.${DateTime.now().microsecondsSinceEpoch}.tmp';
            final tempFile = File(tempPath);
            try {
              await tempFile.writeAsBytes(coverBytes, flush: true);
              if (!thumbFile.existsSync()) {
                await tempFile.rename(thumbFile.path);
              } else {
                await tempFile.delete();
              }
            } catch (_) {
              try {
                if (tempFile.existsSync()) {
                  await tempFile.delete();
                }
              } catch (_) {}
              rethrow;
            }
          }
          savedThumbnailPath = thumbFile.path;

          await db.insertOrUpdateArtworkCache(
            ArtworkCacheRecord(
              md5: md5Hex,
              thumbnailPath: savedThumbnailPath,
              updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
            ),
          );
        }
      } catch (e) {
        debugPrint('[SMB Metadata] Failed to save cover thumbnail for "${file.name}": $e');
      }

      final songMetadata = mergeTagData(
        existing: existing,
        virtualUri: virtualUri,
        fileName: file.name,
        tagData: tagData,
        savedThumbnailPath: savedThumbnailPath,
        lastModifiedTime: lastModifiedTime,
      );
      await db.insertOrUpdateSong(songMetadata);

      return songMetadata;
    } catch (e) {
      debugPrint('[SMB Metadata] Error reading metadata for "${file.name}": $e. Falling back to filename.');
      final fallbackMetadata = _buildFallbackMetadata(
        existing: existing,
        virtualUri: virtualUri,
        fileName: file.name,
        lastModifiedTime: lastModifiedTime,
      );
      try {
        await db.insertOrUpdateSong(fallbackMetadata);
      } catch (_) {}
      return fallbackMetadata;
    }
  }

  /// Merges freshly parsed SMB tags onto [existing] so columns not present on
  /// [tagData] (cover paths, codec, loudness, etc.) are preserved instead of
  /// being cleared by a full-row overwrite.
  @visibleForTesting
  static SongMetadata mergeTagData({
    required SongMetadata? existing,
    required String virtualUri,
    required String fileName,
    required taglib.BatchTagMetadata tagData,
    String? savedThumbnailPath,
    int? lastModifiedTime,
  }) {
    final fallbackTitle = p.basenameWithoutExtension(fileName);

    String pickText(String incoming, String? prev, String fallback) {
      final incomingTrimmed = incoming.trim();
      if (incomingTrimmed.isNotEmpty) return incomingTrimmed;
      final prevTrimmed = prev?.trim();
      if (prevTrimmed != null && prevTrimmed.isNotEmpty) return prevTrimmed;
      return fallback;
    }

    final rawAlbumArtist = tagData.albumArtist.trim();
    final resolvedAlbumArtist =
        rawAlbumArtist.isNotEmpty ? rawAlbumArtist : existing?.albumArtist;
    final durationMs = tagData.duration.inMilliseconds;
    final resolvedDuration =
        durationMs > 0 ? durationMs : existing?.duration;
    final resolvedTrackNumber =
        tagData.track > 0 ? tagData.track : existing?.trackNumber;
    final resolvedDiscNumber = tagData.discNumber > 0
        ? tagData.discNumber
        : (existing?.discNumber ?? parseDiscNumberFromPath(virtualUri));
    final resolvedDiscTotal = tagData.discTotal > 0
        ? tagData.discTotal
        : existing?.discTotal;
    final resolvedYear = tagData.year > 0 ? tagData.year : existing?.year;
    final resolvedGenres =
        MetadataHelper.parseGenreTag(tagData.genre) ?? existing?.genres;
    final resolvedRating = tagData.rating > 0
        ? tagData.rating.clamp(1, 5)
        : existing?.fileRating;
    final resolvedLastModified = (lastModifiedTime != null &&
            lastModifiedTime > 0)
        ? lastModifiedTime
        : (existing?.lastModifiedTime ?? 0);
    final resolvedThumbnailPath =
        savedThumbnailPath ?? existing?.thumbnailPath;

    if (existing != null) {
      return existing.copyWith(
        path: virtualUri,
        title: pickText(
          tagData.title,
          existing.title,
          fallbackTitle.isNotEmpty ? fallbackTitle : fileName,
        ),
        album: pickText(tagData.album, existing.album, 'Unknown'),
        artist: pickText(tagData.artist, existing.artist, 'Unknown'),
        albumArtist: resolvedAlbumArtist,
        duration: resolvedDuration,
        trackNumber: resolvedTrackNumber,
        discNumber: resolvedDiscNumber,
        discTotal: resolvedDiscTotal,
        year: resolvedYear,
        genres: resolvedGenres,
        thumbnailPath: resolvedThumbnailPath,
        fileRating: resolvedRating,
        lastModifiedTime: resolvedLastModified,
        sourceFlags: existing.sourceFlags ?? SongSourceFlags.remote,
      );
    }

    return SongMetadata(
      path: virtualUri,
      title: pickText(
        tagData.title,
        null,
        fallbackTitle.isNotEmpty ? fallbackTitle : fileName,
      ),
      album: pickText(tagData.album, null, 'Unknown'),
      artist: pickText(tagData.artist, null, 'Unknown'),
      albumArtist: resolvedAlbumArtist,
      duration: resolvedDuration,
      trackNumber: resolvedTrackNumber,
      discNumber: resolvedDiscNumber,
      discTotal: resolvedDiscTotal,
      year: resolvedYear,
      genres: resolvedGenres,
      thumbnailPath: resolvedThumbnailPath,
      fileRating: resolvedRating,
      lastModifiedTime: resolvedLastModified,
      sourceFlags: SongSourceFlags.remote,
    );
  }

  static SongMetadata _buildFallbackMetadata({
    required SongMetadata? existing,
    required String virtualUri,
    required String fileName,
    required int? lastModifiedTime,
  }) {
    final resolvedLastModified = (lastModifiedTime != null &&
            lastModifiedTime > 0)
        ? lastModifiedTime
        : (existing?.lastModifiedTime ?? 0);
    if (existing != null) {
      return existing.copyWith(
        path: virtualUri,
        lastModifiedTime: resolvedLastModified,
        sourceFlags: existing.sourceFlags ?? SongSourceFlags.remote,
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
      lastModifiedTime: resolvedLastModified,
      sourceFlags: SongSourceFlags.remote,
    );
  }

  /// Concurrently processes a list of SMB audio files with a pool of workers.
  static Future<void> processBatchMetadata({
    required List<SmbFile> files,
    required RemoteServer server,
    required void Function(String virtualUri, SongMetadata metadata) onMetadataLoaded,
    int concurrency = 3,
    bool Function()? isCancelled,
  }) async {
    final audioFiles = files.where((f) => f.isAudio).toList();
    if (audioFiles.isEmpty) return;

    final queue = List<SmbFile>.from(audioFiles);
    final workerCount = concurrency.clamp(1, 4);

    Future<void> worker() async {
      while (queue.isNotEmpty) {
        if (isCancelled?.call() == true) return;
        final file = queue.removeAt(0);

        final meta = await fetchSmbSongMetadata(
          file: file,
          server: server,
        );

        if (isCancelled?.call() == true) return;

        if (meta != null) {
          final virtualUri = RemoteMediaResolver.buildSmbUri(server.id, file.share, file.path);
          onMetadataLoaded(virtualUri, meta);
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
