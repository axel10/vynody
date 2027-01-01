import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/player/metadata/artwork_resolver.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody_video_player_linux/vynody_video_player_linux.dart';

class VideoCoverImportResult {
  const VideoCoverImportResult({
    required this.videoCoverPath,
    this.firstFrameBytes,
    this.artworkPath,
    this.thumbnailPath,
    this.artworkWidth,
    this.artworkHeight,
    this.themeColorsBlob,
  });

  final String videoCoverPath;
  final Uint8List? firstFrameBytes;
  final String? artworkPath;
  final String? thumbnailPath;
  final int? artworkWidth;
  final int? artworkHeight;
  final Uint8List? themeColorsBlob;
}

/// Manages importing, staging, first-frame extraction, and cleanup for video
/// covers (currently H.264 MP4).
class VideoCoverService {
  const VideoCoverService._();

  static const List<String> supportedExtensions = <String>['mp4'];
  static const MethodChannel _channel = MethodChannel('vynody/video_cover');
  static int _stagingCounter = 0;

  @visibleForTesting
  static Future<Uint8List?> Function(String videoPath, int maxDimension)?
      debugExtractFirstFrameOverride;

  @visibleForTesting
  static Future<Directory> Function()? debugStorageDirOverride;

  static bool isVideoCoverPath(String? path) {
    if (path == null || path.isEmpty) return false;
    final ext = p.extension(path).toLowerCase().replaceFirst('.', '');
    return supportedExtensions.contains(ext);
  }

  /// Extracts the first video frame as JPEG bytes.
  ///
  /// On Linux this reuses `vynody_video_player_linux` (FFmpeg); on Android,
  /// Apple, and Windows it delegates to the native `vynody/video_cover`
  /// channel.
  static Future<Uint8List?> extractFirstFrameBytes(
    String videoPath, {
    int maxDimension = 1024,
  }) async {
    final override = debugExtractFirstFrameOverride;
    if (override != null) {
      return override(videoPath, maxDimension);
    }
    try {
      if (Platform.isLinux) {
        final frame = await VynodyVideoPlayerLinux().extractFirstFrame(
          videoPath,
          maxDimension: maxDimension,
        );
        if (frame == null || frame.width <= 0 || frame.height <= 0) {
          return null;
        }
        final decoded = img.Image.fromBytes(
          width: frame.width,
          height: frame.height,
          bytes: frame.rgbaBytes.buffer,
          bytesOffset: frame.rgbaBytes.offsetInBytes,
          numChannels: 4,
          order: img.ChannelOrder.rgba,
        );
        return Uint8List.fromList(img.encodeJpg(decoded, quality: 92));
      }

      if (Platform.isAndroid ||
          Platform.isIOS ||
          Platform.isMacOS ||
          Platform.isWindows) {
        return await _channel.invokeMethod<Uint8List>(
          'extractFirstFrame',
          <String, Object?>{
            'path': videoPath,
            'maxDimension': maxDimension,
          },
        );
      }
    } catch (e) {
      debugPrint('[VideoCoverService] extractFirstFrame failed: $e');
    }
    return null;
  }

  static Future<Directory> _resolveVideoCoversDir() async {
    final base = debugStorageDirOverride != null
        ? await debugStorageDirOverride!()
        : await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'video_covers'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Copies [sourcePath] into the app's private `video_covers` directory,
  /// deduplicated by content SHA-256 hash. Streams chunks into a temporary
  /// file so large videos are not buffered whole in memory.
  static Future<String> stageVideoCover(String sourcePath) async {
    final dir = await _resolveVideoCoversDir();
    final normalizedSource = p.normalize(sourcePath);
    if (p.isWithin(dir.path, normalizedSource) &&
        File(normalizedSource).existsSync()) { // scoped_file_access: allow-private-io
      return normalizedSource;
    }

    final rawExt = p.extension(sourcePath).toLowerCase();
    final ext = rawExt.isEmpty ? '.mp4' : rawExt;
    final tempPath = p.join(
      dir.path,
      '.staging_${DateTime.now().microsecondsSinceEpoch}_${_stagingCounter++}.tmp',
    );
    final tempFile = File(tempPath); // scoped_file_access: allow-private-io
    IOSink? sink;
    Digest? digest;
    final hashSink = sha256.startChunkedConversion(
      _SingleValueSink<Digest>((value) => digest = value),
    );
    var totalBytes = 0;

    try {
      sink = tempFile.openWrite();
      await for (final chunk in ScopedFileAccess.openRead(sourcePath)) {
        if (chunk.isEmpty) continue;
        totalBytes += chunk.length;
        hashSink.add(chunk);
        sink.add(chunk);
      }
      hashSink.close();
      await sink.flush();
      await sink.close();
      sink = null;

      if (totalBytes == 0 || digest == null) {
        throw StateError('Video cover file is empty: $sourcePath');
      }

      final hash = digest!.toString().substring(0, 32);
      final destPath = p.join(dir.path, '$hash$ext');
      final destFile = File(destPath); // scoped_file_access: allow-private-io
      if (await destFile.exists()) {
        await tempFile.delete();
        return destPath;
      }
      await tempFile.rename(destPath);
      return destPath;
    } catch (_) {
      if (sink != null) {
        try {
          await sink.close();
        } catch (_) {}
      }
      try {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {}
      rethrow;
    }
  }

  /// Stages a video cover, extracts its first frame to populate the static
  /// artwork/thumbnail/theme cache, and persists `videoCoverPath` in the DB.
  static Future<VideoCoverImportResult> importVideoCoverForSong({
    required String songPath,
    required String sourceVideoPath,
    String? stagedVideoPath,
    Uint8List? preExtractedFrameBytes,
    bool markAppModified = true,
    int? artworkUpdatedAt,
    String? expectedFirstFrameHash,
    bool firstFrameIsPreEncodedWebp = false,
  }) async {
    final finalVideoPath = stagedVideoPath ?? await stageVideoCover(sourceVideoPath);
    final frameBytes =
        preExtractedFrameBytes ?? await extractFirstFrameBytes(finalVideoPath);

    String? artworkPath;
    String? thumbnailPath;
    int? artworkWidth;
    int? artworkHeight;
    Uint8List? themeColorsBlob;
    if (frameBytes != null && frameBytes.isNotEmpty) {
      final info = expectedFirstFrameHash != null &&
              expectedFirstFrameHash.isNotEmpty
          ? await MetadataHelper.saveArtworkWithExpectedHash(
              songPath,
              frameBytes,
              expectedFirstFrameHash,
              isPreEncodedWebp: firstFrameIsPreEncodedWebp,
            )
          : await MetadataHelper.saveArtworkAndThumbnail(
              songPath,
              frameBytes,
              saveLarge: true,
            );
      artworkPath = info?['artworkPath'] as String?;
      thumbnailPath = info?['thumbnailPath'] as String?;
      artworkWidth = info?['width'] as int?;
      artworkHeight = info?['height'] as int?;
      themeColorsBlob = info?['themeColorsBlob'] as Uint8List?;
    }

    final db = MetadataDatabase();
    final existing = await db.getSongMetadata(songPath);
    if (existing != null) {
      final oldArtworkPath = existing.artworkPath;
      final effectiveUpdatedAt =
          artworkUpdatedAt ?? DateTime.now().millisecondsSinceEpoch;
      if (markAppModified) {
        final updated = existing.copyWith(
          videoCoverPath: finalVideoPath,
          artworkPath: artworkPath ?? existing.artworkPath,
          thumbnailPath: thumbnailPath ?? existing.thumbnailPath,
          artworkWidth: artworkWidth ?? existing.artworkWidth,
          artworkHeight: artworkHeight ?? existing.artworkHeight,
          themeColorsBlob: themeColorsBlob ?? existing.themeColorsBlob,
          hasArtwork: frameBytes != null && frameBytes.isNotEmpty
              ? true
              : existing.hasArtwork,
          artworkSource: ArtworkSource.videoFirstFrame,
          artworkUpdatedAt: effectiveUpdatedAt,
          isAppModified: true,
        );
        await db.insertOrUpdateSong(updated);
      } else {
        await db.updateSongArtworkFields(
          path: songPath,
          artworkPath: artworkPath ?? existing.artworkPath,
          thumbnailPath: thumbnailPath ?? existing.thumbnailPath,
          artworkWidth: artworkWidth ?? existing.artworkWidth,
          artworkHeight: artworkHeight ?? existing.artworkHeight,
          themeColorsBlob: themeColorsBlob ?? existing.themeColorsBlob,
          hasArtwork: frameBytes != null && frameBytes.isNotEmpty
              ? true
              : existing.hasArtwork,
          artworkSource: ArtworkSource.videoFirstFrame,
          artworkUpdatedAt: effectiveUpdatedAt,
          updateVideoCoverPath: true,
          videoCoverPath: finalVideoPath,
        );
      }
      if (oldArtworkPath != null &&
          oldArtworkPath.isNotEmpty &&
          artworkPath != null &&
          oldArtworkPath != artworkPath) {
        await MetadataHelper.deleteArtworkFileIfUnreferenced(
          oldArtworkPath,
          excludingSongPath: songPath,
        );
      }
      if (existing.videoCoverPath != null &&
          existing.videoCoverPath != finalVideoPath) {
        await deleteIfUnreferenced(existing.videoCoverPath!);
      }
    }

    ArtworkResolver.invalidateCacheForPath(songPath);
    if (thumbnailPath != null && thumbnailPath.isNotEmpty) {
      ArtworkResolver.recordCachedThumbnail(songPath, thumbnailPath);
    }

    return VideoCoverImportResult(
      videoCoverPath: finalVideoPath,
      firstFrameBytes: frameBytes,
      artworkPath: artworkPath,
      thumbnailPath: thumbnailPath,
      artworkWidth: artworkWidth,
      artworkHeight: artworkHeight,
      themeColorsBlob: themeColorsBlob,
    );
  }

  /// Clears `videoCoverPath` for a song and cleans up the managed file if no
  /// other song references it.
  static Future<void> clearVideoCoverForSong(String songPath) async {
    final db = MetadataDatabase();
    final existing = await db.getSongMetadata(songPath);
    if (existing == null || existing.videoCoverPath == null) return;
    final oldPath = existing.videoCoverPath!;
    await db.insertOrUpdateSong(
      existing.copyWith(
        videoCoverPath: null,
        artworkSource: ArtworkSource.auto,
        artworkUpdatedAt: null,
      ),
    );
    await deleteIfUnreferenced(oldPath);
    ArtworkResolver.invalidateCacheForPath(songPath);
  }

  /// Deletes [videoPath] if it resides inside the managed `video_covers`
  /// directory and is no longer referenced by any non-deleted song row.
  static Future<void> deleteIfUnreferenced(String videoPath) async {
    if (videoPath.isEmpty) return;
    try {
      final dir = await _resolveVideoCoversDir();
      if (!p.isWithin(dir.path, p.normalize(videoPath))) {
        return;
      }
      final allSongs = await MetadataDatabase().getAllSongMetadata();
      final stillUsed = allSongs.any((s) => s.videoCoverPath == videoPath);
      if (stillUsed) return;
      final file = File(videoPath); // scoped_file_access: allow-private-io
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('[VideoCoverService] cleanup failed for $videoPath: $e');
    }
  }
}

class _SingleValueSink<T> implements Sink<T> {
  _SingleValueSink(this._onValue);

  final void Function(T value) _onValue;

  @override
  void add(T data) => _onValue(data);

  @override
  void close() {}
}
