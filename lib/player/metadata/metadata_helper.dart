import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show RootIsolateToken, BackgroundIsolateBinaryMessenger;
import 'package:audio_core/audio_core.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/audio/loudness_normalization.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/artwork_resolver.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/metadata/artwork_constants.dart';
import 'package:vynody/player/metadata/disc_number_utils.dart';
import 'package:flutter_taglib/flutter_taglib.dart' as taglib;
import 'package:vynody/utils/app_log.dart' as app_log;
import 'package:on_audio_query/on_audio_query.dart';

Future<Map<String, dynamic>?> _buildArtworkFiles({
  required String songPath,
  required Uint8List data,
  required String supportDirPath,
  required bool saveLarge,
  int thumbnailSize = vynodyArtworkThumbnailSize,
}) async {
  try {
    await AudioCoreController.ensureRustLibInitialized();
    final result = await generateTrackArtwork(
      path: songPath,
      artworkBytes: data,
      cacheRootPath: supportDirPath,
      saveLargeArtwork: saveLarge,
      thumbnailSize: thumbnailSize,
      meshStylePreset: MeshStylePreset.stable.index,
      hueCohesion: 0.0,
      paletteBlurRadius: 5.0,
      meshMuddyPenaltyMultiplier: 1.0,
      meshPopulationStrength: 1.0,
      meshContrastStrength: 1.0,
      meshHarmonyStrength: 1.0,
      meshVibrancyStrength: 1.0,
    );
    return {
      'artworkPath': result.artworkPath,
      'thumbnailPath': result.thumbnailPath,
      'width': result.artworkWidth,
      'height': result.artworkHeight,
      'themeColorsBlob': result.themeColorsBlob,
    };
  } catch (e) {
    debugPrint('Error building artwork files via Rust: $e');
    return null;
  }
}

/// 决定写入曲目的主题色 blob。
///
/// 主题色是「当前这张封面」的衍生数据，必须跟着封面一起换：
/// - 封面被清除 → 一并清空，否则背景调色盘还留着已删封面的颜色；
/// - 本次调用带来了新封面的配色（[incoming]）→ 用新的；
/// - 都没发生（纯文本编辑 / 只改曲目信息）→ 沿用库里原有的，避免播放页
///   白白重算一次调色盘。
Uint8List? selectThemeColorsBlob({
  required Uint8List? incoming,
  required Uint8List? existing,
  required bool artworkCleared,
}) {
  if (artworkCleared) return null;
  return incoming ?? existing;
}

/// 能写回的扩展名：只列 flutter_taglib（TagLib 2.x）真正有 `save()` 的容器。
///
/// 判据是 `audio_core/flutter_taglib/src/taglib_config.h` 打开的模块，不是
/// 「以前手写过几个」。清单窄了会把本来能写的格式挡在门外：界面上的
/// 「保存到源文件和 App」直接置灰，右键「保存到文件」也点不动。
///
/// 有意不在清单里的（TagLib 连解析器都没有，读写都不行）：
/// `.aac`（裸 ADTS 流）、`.caf`、`.dff`（DSF 才有扩展支持）、`.mid` / `.midi`
/// （MOD 模块是只读属性）、`.m4p`（DRM 保护）。
const Set<String> writableMetadataExtensions = {
  '.mp3', // MPEG (ID3v2 / APE)
  '.m4a', // MP4
  '.m4b',
  '.mp4',
  '.alac', // 实际是 MP4 容器，靠内容嗅探识别
  '.flac',
  '.ogg', // Ogg Vorbis / FLAC / Speex
  '.opus',
  '.wav', // RIFF
  '.aif', // RIFF::AIFF
  '.aiff',
  '.ape', // Monkey's Audio
  '.dsf', // DSD Stream File
  '.webm', // Matroska
};

/// Checks if a file extension supports writing metadata
bool isMetadataWritable(String filePath) {
  final ext = p.extension(filePath).toLowerCase();
  return writableMetadataExtensions.contains(ext);
}

/// 写回源文件失败时降级为「仅保存到 App」的原因。界面据此给出不同提示。
enum TagWriteFallback {
  /// 写回成功，或调用方本来就只要 App 内保存。
  none,

  /// 当前格式 TagLib 没有写入能力，一开始就没尝试写文件。
  unsupportedFormat,

  /// 文件被其他 App 占用（Android 上常见：媒体扫描器 / 播放器持有写锁）。
  fileOccupied,

  /// 其它写入错误：只读挂载、权限不足、磁盘满等。
  writeFailed,
}

/// `saveSelectedSongMetadata` 的结果。
///
/// 为什么不是 `(SongMetadata, Uint8List?)` 元组：界面必须知道这一条到底
/// **写进文件了没有**。只回元组时，调用方只能拿「我请求了写文件」当结论，
/// 批量编辑里混着不可写的格式就会误报「已保存到源文件和 App」。
class SelectedMetadataSaveResult {
  const SelectedMetadataSaveResult({
    required this.metadata,
    required this.artworkBytes,
    required this.wroteToFile,
    this.fallback = TagWriteFallback.none,
  });

  final SongMetadata metadata;
  final Uint8List? artworkBytes;

  /// 本次是否真的把标签写进了音频文件。
  final bool wroteToFile;

  /// 请求写文件但失败时，降级为 App 内保存的原因。
  final TagWriteFallback fallback;
}

/// Result of saving metadata to file
class SaveMetadataResult {
  final bool success;
  final String? error;
  final int unsupportedCount;
  final int savedCount;
  final List<String> unsupportedFiles;

  SaveMetadataResult({
    required this.success,
    this.error,
    this.unsupportedCount = 0,
    this.savedCount = 0,
    this.unsupportedFiles = const [],
  });
}

class MetadataHelper {
  /// Stores the last error message during metadata saving.
  static String? lastWriteError;

  /// Invalidate cached permission status (e.g. when app resumes or user grants permission)
  static void invalidatePermissionCache() {
    ScopedFileAccess.hasMediaReadPermission(forceRefresh: true);
  }

  /// 统一检查音频媒体权限（底层由 [ScopedFileAccess] 缓存与路由）
  static Future<bool> hasAndroidAudioPermission({bool forceRefresh = false}) {
    return ScopedFileAccess.hasMediaReadPermission(forceRefresh: forceRefresh);
  }

  /// 统一检查当前环境是否有权访问指定的音频文件。
  static Future<bool> canAccessAudioFile(
    String filePath, {
    bool? hasPermission,
  }) async {
    final resolved = ScopedFileAccess.resolvePathSync(filePath);
    final trimmed = resolved.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.startsWith('subsonic://') ||
        trimmed.startsWith('webdav://') ||
        trimmed.startsWith('jellyfin://') ||
        trimmed.startsWith('emby://') ||
        trimmed.startsWith('smb://') ||
        trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('ipod-library://')) {
      return true;
    }
    if (hasPermission == true && !trimmed.startsWith('content://')) {
      return true;
    }

    try {
      return await ScopedFileAccess.canAccess(trimmed);
    } catch (e) {
      debugPrint('[MetadataHelper] canAccessAudioFile check failed for $filePath: $e');
      return false;
    }
  }

  /// 判断是否为非磁盘文件路径的系统媒体库 URI（如 iOS `ipod-library://`、Android `content://`）。
  static bool isPlatformMediaUri(String path) =>
      path.startsWith('ipod-library://') || path.startsWith('content://');

  /// 将音频路径转换为底层最适合读取的路径（统一委托给 [ScopedFileAccess.resolveReadableUri]）。
  static Future<String> resolveReadTargetPath(String filePath) async {
    final resolvedPath = ScopedFileAccess.resolvePathSync(filePath);
    try {
      return await ScopedFileAccess.resolveReadableUri(resolvedPath);
    } catch (_) {
      return resolvedPath;
    }
  }

  /// 安全查询系统媒体库封面，内部统一校验权限并捕获异常，未授权时静默返回 null
  static Future<Uint8List?> safeQueryArtwork(
    int songId, {
    int size = 800,
    bool? hasPermission,
  }) async {
    if (!Platform.isAndroid) return null;
    try {
      final permitted = hasPermission ?? await hasAndroidAudioPermission();
      if (!permitted) return null;
      return await OnAudioQuery().queryArtwork(
        songId,
        ArtworkType.AUDIO,
        size: size,
      );
    } catch (e) {
      debugPrint('[MetadataHelper] safeQueryArtwork failed for $songId: $e');
      return null;
    }
  }

  static String _resolveText(String? value, String fallback) {
    if (value == null) return fallback;
    return value.trim();
  }

  /// Requests Android write permissions for a batch of songs in a single
  /// system prompt (`MediaStore.createWriteRequest`) before saving tags.
  ///
  /// Returns a map from each requested path/URI to the granted writable
  /// path/URI (or `null` if denied/unavailable). Returns an empty map on
  /// non-Android platforms or when TagLib is unsupported.
  static Future<Map<String, String?>> requestBatchWritePermissions(
    List<({String filePath, String? fallbackMediaUri})> targets,
  ) async {
    if (targets.isEmpty) {
      return const <String, String?>{};
    }
    final uris = <String>{
      for (final target in targets) ...[
        if (target.filePath.trim().isNotEmpty) target.filePath.trim(),
        if (target.fallbackMediaUri != null &&
            target.fallbackMediaUri!.trim().isNotEmpty)
          target.fallbackMediaUri!.trim(),
      ],
    }.toList(growable: false);
    if (uris.isEmpty) return const <String, String?>{};
    final result = await ScopedFileAccess.prepareWriteAccess(uris);
    final grantedCount = result.values.where((v) => v != null).length;
    final nullCount = result.values.where((v) => v == null).length;
    app_log.AppLog.log(
      '[MetadataHelper] requestBatchWritePermissions targets=${targets.length} '
      'uris=${uris.length} resultEntries=${result.length} '
      'granted=$grantedCount null=$nullCount',
      mirrorToConsole: true,
    );
    return result;
  }

  static Future<bool> _writeSelectionMetadataToFile({
    required String filePath,
    required SongMetadata metadata,
    Uint8List? artworkBytes,
    String? lyrics,
    List<TrackMetadataPicture>? pictures,
    String? fallbackMediaUri,
    bool clearTrackNumber = false,
    bool writeYear = false,
    bool clearYear = false,
    bool clearGenres = false,
  }) async {
    lastWriteError = null;
    if (!isMetadataWritable(filePath)) {
      lastWriteError = 'File format is not supported for writing metadata';
      debugPrint('[MetadataHelper] $lastWriteError');
      return false;
    }

    final controller = AudioCoreController();
    if (!controller.isInitialized) {
      try {
        await controller.initialize();
      } catch (e) {
        debugPrint('Failed to initialize audio core for metadata write: $e');
        lastWriteError = 'Failed to initialize audio core: $e';
      }
    }

    final isArtworkCleared = artworkBytes != null && artworkBytes.isEmpty;
    final update = TrackMetadataUpdate(
      title: metadata.title,
      artist: metadata.artist,
      album: metadata.album,
      albumArtist: metadata.albumArtist ?? '',
      trackNumber: metadata.trackNumber,
      genres: metadata.genres ?? const <String>[],
      // Only touch the YEAR/DATE tags when the caller explicitly changed the
      // year, otherwise writing a year would strip an existing DATE tag.
      year: writeYear ? metadata.year : null,
      lyrics: lyrics,
      clearArtwork: isArtworkCleared,
      clearTrackNumber: clearTrackNumber,
      clearGenres: clearGenres,
      clearYear: writeYear && clearYear,
      pictures:
          pictures ??
          (artworkBytes == null || artworkBytes.isEmpty
              ? const <TrackMetadataPicture>[]
              : <TrackMetadataPicture>[
                   TrackMetadataPicture(
                     bytes: artworkBytes,
                     mimeType: 'image/jpeg',
                     pictureType: 'Front Cover',
                   ),
                 ]),
    );

    try {
      // 写标签显式申请一次写租约，租约随写过程成对释放。
      return await ScopedFileAccess.withWriteAccess(<String>[filePath], () async {
        final results = await controller.updateMetadataBatch([
          TrackMetadataWriteRequest(
            path: filePath,
            metadata: update,
            fallbackMediaUri: fallbackMediaUri,
          ),
        ]);
        final success = results.isNotEmpty && results.first;
        if (!success) {
          lastWriteError = taglib.TagLibFile.lastError ?? 'Native updateMetadataBatch operation returned false';
          debugPrint('[MetadataHelper] Save failed: $lastWriteError');
        }
        return success;
      });
    } catch (e) {
      debugPrint('Failed to write selection metadata to file $filePath: $e');
      lastWriteError = e.toString();
      return false;
    }
  }

  /// 测试时可覆盖 `_buildArtworkFiles`，以便在不加载 Rust 动态库的单测中验证
  /// 按指定 MD5 落盘与缓存索引行为。
  @visibleForTesting
  static Future<Map<String, dynamic>?> Function({
    required String songPath,
    required Uint8List data,
    required String supportDirPath,
    required bool saveLarge,
    required int thumbnailSize,
  })? debugBuildArtworkFilesOverride;

  /// 测试时可覆盖支持目录路径，用于隔离临时目录。
  @visibleForTesting
  static Future<Directory> Function()? debugSupportDirOverride;

  static Future<Directory> _resolveSupportDir() =>
      debugSupportDirOverride != null
          ? debugSupportDirOverride!()
          : getApplicationSupportDirectory();

  /// 安全删除共享 MD5 封面缓存文件：若仍有其他未删除曲目引用则跳过。
  static Future<void> deleteArtworkFileIfUnreferenced(
    String? filePath, {
    String? excludingSongPath,
  }) async {
    if (filePath == null || filePath.isEmpty) return;
    try {
      final stillUsed = await MetadataDatabase()
          .isArtworkFileReferencedByOtherSong(
            filePath,
            excludingSongPath: excludingSongPath,
          );
      if (stillUsed) return;
      final file = File(filePath); // scoped_file_access: allow-private-io
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting unreferenced artwork file $filePath: $e');
    }
  }

  static Future<SelectedMetadataSaveResult?> saveSelectedSongMetadata({
    required String filePath,
    required String title,
    required String artist,
    required String album,
    String? albumArtist,
    int? duration,
    int? trackNumber,
    bool clearTrackNumber = false,
    List<String>? genres,
    bool clearGenres = false,
    int? year,
    bool clearYear = false,
    Uint8List? artworkBytes,
    String? artworkPath,
    String? thumbnailPath,
    int? artworkWidth,
    int? artworkHeight,

    /// 本次封面字节对应的主题色（调用方已经把封面落盘时由它带进来）。
    ///
    /// MusicBrainz 补全走的是「先 `saveArtworkAndThumbnail` 落盘，再把产物路径
    /// 传进来」的分支，`needsArtworkSave` 为 false，本方法没有机会重新提取配色；
    /// 不传这一项就会沿用库里旧封面的 blob，表现为「封面换了，背景调色盘不变」。
    Uint8List? artworkThemeColors,
    SongMetadata? existingMetadata,
    bool writeToFile = true,

    /// 写回源文件失败时是否退而求其次、只把修改存进数据库。
    ///
    /// 编辑标签弹窗把它置 true：格式不被 TagLib 支持、文件被别的 App 占着、
    /// 只读挂载这些情况下，用户至少不会「点了保存什么都没发生」。
    bool fallbackToAppOnWriteFailure = false,
    /// 本次改封面应写入的来源标识（默认为用户自定义）。
    /// MusicBrainz / AcoustID 补全调用方应传 [ArtworkSource.coverCompletion]。
    int artworkSource = ArtworkSource.userCustom,
    int? artworkUpdatedAt,
    String? fallbackMediaUri,
  }) async {
    try {
      final db = MetadataDatabase();
      final dbRecord = await db.getSongMetadata(filePath);
      final existing = dbRecord ?? existingMetadata;
      final now = DateTime.now().millisecondsSinceEpoch;

      var resolvedArtworkPath = artworkPath ?? existing?.artworkPath;
      var resolvedThumbnailPath = thumbnailPath ?? existing?.thumbnailPath;
      var resolvedArtworkWidth = artworkWidth ?? existing?.artworkWidth;
      var resolvedArtworkHeight = artworkHeight ?? existing?.artworkHeight;

      final isArtworkCleared = artworkBytes != null && artworkBytes.isEmpty;
      // 清除封面必须成功写回源文件，否则直接中止，避免数据库与源文件状态不一致。
      if (isArtworkCleared && !writeToFile) {
        lastWriteError = !isMetadataWritable(filePath)
            ? 'File format is not supported for writing metadata'
            : (lastWriteError ?? 'Clearing artwork requires writing to source file');
        return null;
      }

      Uint8List? themeColorsBlob = selectThemeColorsBlob(
        incoming: artworkThemeColors,
        existing: existing?.themeColorsBlob,
        artworkCleared: isArtworkCleared,
      );

      if (isArtworkCleared) {
        resolvedArtworkPath = null;
        resolvedThumbnailPath = null;
        resolvedArtworkWidth = null;
        resolvedArtworkHeight = null;
        // 旧封面/缩略图文件延迟到写回源文件成功后再删除，确保写失败中止时本地状态不变。
        // themeColorsBlob 已在上面由 selectThemeColorsBlob 置空，这里不再重复。
      }

      final needsArtworkSave =
          artworkBytes != null &&
          artworkBytes.isNotEmpty &&
          artworkPath == null &&
          thumbnailPath == null &&
          artworkWidth == null &&
          artworkHeight == null;

      String? oldArtworkPathToCleanup;
      if (needsArtworkSave) {
        if (existing?.artworkPath != null && existing!.artworkPath!.isNotEmpty) {
          oldArtworkPathToCleanup = existing.artworkPath;
        }

        final supportDir = await _resolveSupportDir();
        final builder = debugBuildArtworkFilesOverride ?? _buildArtworkFiles;
        final artworkInfo = await builder(
          songPath: filePath,
          data: artworkBytes,
          supportDirPath: supportDir.path,
          // 写回源文件时大图已经进了音频文件，App 目录只需要缩略图。
          // 但允许降级的调用方（编辑弹窗）可能在最后一步写失败，那种情况下
          // 文件里没有新封面，只留缩略图会让播放页大封面变成一张糊图——
          // 所以这条路径统一留大图，代价是每首改过封面的歌多一份本地副本。
          saveLarge: !writeToFile || fallbackToAppOnWriteFailure,
          thumbnailSize: vynodyArtworkThumbnailSize,
        );

        if (artworkInfo != null) {
          resolvedArtworkPath = artworkInfo['artworkPath'] as String?;
          resolvedThumbnailPath = artworkInfo['thumbnailPath'] as String?;
          resolvedArtworkWidth = artworkInfo['width'] as int?;
          resolvedArtworkHeight = artworkInfo['height'] as int?;
          themeColorsBlob = artworkInfo['themeColorsBlob'] as Uint8List?;
        } else {
          debugPrint('Failed to save artwork for selected metadata $filePath');
        }
      }


      int? resolvedSourceFlags = existing?.sourceFlags;
      try {
        final prefs = await SharedPreferences.getInstance();
        final roots = prefs.getStringList('root_paths') ?? [];
        bool isInsideRoot = false;
        for (final root in roots) {
          if (ScannerPathUtils.pathContains(root, filePath)) {
            isInsideRoot = true;
            break;
          }
        }
        if (isInsideRoot) {
          if (resolvedSourceFlags == null) {
            resolvedSourceFlags = SongSourceFlags.rootScan;
          } else {
            resolvedSourceFlags = (resolvedSourceFlags & ~SongSourceFlags.external) | SongSourceFlags.rootScan;
          }
        } else if (resolvedSourceFlags == null) {
          resolvedSourceFlags = SongSourceFlags.external;
        }
      } catch (_) {
        resolvedSourceFlags ??= SongSourceFlags.external;
      }

      final base =
          existing ??
          SongMetadata(
            path: filePath,
            title: p.basenameWithoutExtension(filePath),
            album: 'Unknown Album',
            artist: 'Unknown Artist',
            sourceFlags: resolvedSourceFlags,
          );

      final bool artworkChanged =
          needsArtworkSave ||
          (artworkPath != null && artworkPath != existing?.artworkPath) ||
          (thumbnailPath != null && thumbnailPath != existing?.thumbnailPath);

      var updated = base.copyWith(
        title: _resolveText(title, base.title),
        artist: _resolveText(artist, base.artist),
        albumArtist: albumArtist == null
            ? base.albumArtist
            : (albumArtist.trim().isEmpty ? null : albumArtist.trim()),
        album: _resolveText(album, base.album),
        duration: duration ?? base.duration,
        trackNumber: clearTrackNumber ? null : (trackNumber ?? base.trackNumber),
        artworkPath: resolvedArtworkPath,
        thumbnailPath: resolvedThumbnailPath,
        artworkWidth: resolvedArtworkWidth,
        artworkHeight: resolvedArtworkHeight,
        themeColorsBlob: themeColorsBlob,
        artworkSource: isArtworkCleared
            ? ArtworkSource.auto
            : (artworkChanged ? artworkSource : base.artworkSource),
        artworkUpdatedAt: isArtworkCleared
            ? null
            : (artworkChanged ? (artworkUpdatedAt ?? now) : base.artworkUpdatedAt),
        lastModifiedTime: now,
        metadataTextScanned: now,
        metadataImgScanned: artworkBytes != null
            ? now
            : base.metadataImgScanned,
        createdAt: base.createdAt ??
            ((await ScopedFileAccess.stat(filePath))
                    ?.lastModified
                    ?.millisecondsSinceEpoch ??
                now),
        genres: clearGenres
            ? null
            : (genres == null
                ? base.genres
                : (genres.isEmpty ? null : List<String>.from(genres))),
        year: clearYear ? null : (year ?? base.year),
        isAppModified: true,
        sourceFlags: resolvedSourceFlags,
      );

      final yearChanged =
          clearYear || (year != null && year != base.year);

      var wroteToFile = false;
      var fallback = TagWriteFallback.none;

      if (writeToFile) {
        final fileUpdated = await _writeSelectionMetadataToFile(
          filePath: filePath,
          metadata: updated,
          artworkBytes: artworkBytes,
          fallbackMediaUri: fallbackMediaUri,
          clearTrackNumber: clearTrackNumber,
          writeYear: yearChanged,
          clearYear: clearYear,
          clearGenres: clearGenres,
        );

        if (fileUpdated) {
          wroteToFile = true;
          int mtime = now;
          try {
            final postStat = await ScopedFileAccess.stat(filePath);
            mtime = postStat?.lastModified?.millisecondsSinceEpoch ?? now;
          } catch (_) {}
          updated = updated.copyWith(
            lastModifiedTime: mtime,
            metadataTextScanned: mtime,
            createdAt: mtime,
            isAppModified: false,
          );
        } else if (fallbackToAppOnWriteFailure && !isArtworkCleared) {
          // 写不进文件也要让修改活下来：降级成「仅保存到 App」，原因交给界面讲。
          // 这里特意不把 `isAppModified` 清掉——库里和文件确实不一致，
          // 之后「保存到文件」还应该能重试。
          fallback = !isMetadataWritable(filePath)
              ? TagWriteFallback.unsupportedFormat
              : (lastWriteError == 'file_occupied'
                    ? TagWriteFallback.fileOccupied
                    : TagWriteFallback.writeFailed);
        } else {
          return null;
        }
      }

      await db.insertOrUpdateSong(updated);
      if (isArtworkCleared) {
        await deleteArtworkFileIfUnreferenced(
          existing?.artworkPath,
          excludingSongPath: filePath,
        );
        await deleteArtworkFileIfUnreferenced(
          existing?.thumbnailPath,
          excludingSongPath: filePath,
        );
      } else if (oldArtworkPathToCleanup != null &&
          oldArtworkPathToCleanup != updated.artworkPath) {
        await deleteArtworkFileIfUnreferenced(
          oldArtworkPathToCleanup,
          excludingSongPath: filePath,
        );
      }
      if (isArtworkCleared || needsArtworkSave) {
        ArtworkResolver.invalidateCacheForPath(filePath);
      }
      return SelectedMetadataSaveResult(
        metadata: updated,
        artworkBytes: artworkBytes,
        wroteToFile: wroteToFile,
        fallback: fallback,
      );
    } catch (e) {
      debugPrint('Error saving selected metadata for $filePath: $e');
      return null;
    }
  }

  /// Writes current database metadata and cached artwork of the song back to the physical audio file,
  /// and resets the `isModified` flag in the database.
  static Future<bool> saveDatabaseMetadataToFile(String filePath, {String? fallbackMediaUri}) async {
    try {
      final db = MetadataDatabase();
      final metadata = await db.getSongMetadata(filePath);
      if (metadata == null) {
        debugPrint('[MetadataHelper] Cannot save to file: No database metadata found for $filePath');
        return false;
      }

      Uint8List? artworkBytes;
      if (metadata.artworkPath != null && metadata.artworkPath!.isNotEmpty) {
        if (await ScopedFileAccess.fileExists(metadata.artworkPath!)) {
          artworkBytes = await ScopedFileAccess.readBytes(metadata.artworkPath!);
        }
      }

      // If we don't have artworkBytes locally but we have a thumbnail, we can fall back to the thumbnail
      if (artworkBytes == null && metadata.thumbnailPath != null && metadata.thumbnailPath!.isNotEmpty) {
        final thumbnailFile = File(metadata.thumbnailPath!); // scoped_file_access: allow-private-io
        if (await thumbnailFile.exists()) {
          artworkBytes = await thumbnailFile.readAsBytes();
        }
      }

      final success = await _writeSelectionMetadataToFile(
        filePath: filePath,
        metadata: metadata,
        artworkBytes: artworkBytes,
        fallbackMediaUri: fallbackMediaUri,
      );

      if (success) {
        int mtime = DateTime.now().millisecondsSinceEpoch;
        try {
          final postStat = await ScopedFileAccess.stat(filePath);
          mtime = postStat?.lastModified?.millisecondsSinceEpoch ?? mtime;
        } catch (_) {}
        var updated = metadata.copyWith(
          lastModifiedTime: mtime,
          metadataTextScanned: mtime,
          createdAt: mtime,
          isAppModified: false,
        );

        if (metadata.artworkPath != null && metadata.artworkPath!.isNotEmpty) {
          final oldArtworkPath = metadata.artworkPath!;
          updated = updated.copyWith(artworkPath: null);
          await db.insertOrUpdateSong(updated);
          await deleteArtworkFileIfUnreferenced(
            oldArtworkPath,
            excludingSongPath: filePath,
          );
        } else {
          await db.insertOrUpdateSong(updated);
        }
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('[MetadataHelper] Error saving database metadata to file for $filePath: $e');
      return false;
    }
  }

  static const Set<String> validCoverExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.bmp',
    '.gif',
  };

  static final Map<String, String?> _globalDirCoverCache = {};

  /// 授权状态变化的信号（新增曲库根、外部拖入登记授权）。
  ///
  /// 授权变化后，同一个路径的封面/主题色才第一次读得到。上层（当前播放主题色）
  /// 需要据此重算一次，否则会一直是「无封面 / 无主题色」直到切歌。
  static final ValueNotifier<int> accessRevision = ValueNotifier<int>(0);

  /// 清空目录封面缓存。
  ///
  /// 该表会记住「这个目录没有可用封面」的负结果，而负结果有时只是因为当时没有
  /// 权限（沙盒外、或只有文件级授权）。一旦用户后来把这个目录加入曲库、或重新
  /// 授权，必须清掉，否则整个进程生命周期都读不到封面。
  static void invalidateDirectoryCoverCache() {
    _globalDirCoverCache.clear();
    accessRevision.value++;
  }

  /// 真打开一次再判定「可用」。
  ///
  /// `existsSync()` 只能证明 stat 通过。沙盒里「路径存在但 open 被拒」是常态：
  /// 例如拖入单个外部歌曲后，它的 security scope 只覆盖那个文件，同目录的
  /// `cover.jpeg` 依然 stat 得到、open 报 EPERM，直接交给 `Image.file` 就是红叉。
  static bool isFileReadable(String path) {
    try {
      final handle = File(path).openSync(mode: FileMode.read); // scoped_file_access: allow-private-io
      handle.closeSync();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Searches for cover.xxx (case-insensitive) in the same directory as songPath
  @Deprecated('Use findDirectoryCoverAsync for scoped storage safety')
  static String? findDirectoryCover(
    String songPath, {
    Map<String, String?>? dirCache,
  }) {
    return null;
  }

  /// Async version of [findDirectoryCover] using [ScopedFileAccess] so it works
  /// uniformly across Apple security-scoped sandboxes and Android SAF folders.
  static Future<String?> findDirectoryCoverAsync(
    String songPath, {
    Map<String, String?>? dirCache,
  }) async {
    final resolvedSongPath = ScannerPathUtils.resolveIosSandboxPath(songPath);
    final dirPath = p.dirname(resolvedSongPath);
    if (dirCache != null && dirCache.containsKey(dirPath)) {
      return dirCache[dirPath];
    }
    if (_globalDirCoverCache.containsKey(dirPath)) {
      final cachedResult = _globalDirCoverCache[dirPath];
      if (dirCache != null) {
        dirCache[dirPath] = cachedResult;
      }
      return cachedResult;
    }

    String? result;
    try {
      const candidateNames = [
        'cover.jpg',
        'cover.png',
        'cover.jpeg',
        'cover.webp',
        'folder.jpg',
        'folder.png',
      ];
      for (final name in candidateNames) {
        final candidate = p.join(dirPath, name);
        if (await ScopedFileAccess.fileExists(candidate)) {
          result = candidate;
          break;
        }
      }

      if (result == null && await ScopedFileAccess.directoryExists(dirPath)) {
        final files = await ScopedFileAccess.listFiles(
          dirPath,
          recursive: false,
          extensions: validCoverExtensions
              .map((e) => e.replaceFirst('.', ''))
              .toList(growable: false),
        );
        for (final entryPath in files) {
          final baseName = p.basenameWithoutExtension(entryPath).toLowerCase();
          if (baseName == 'cover' || baseName == 'folder') {
            result = entryPath;
            break;
          }
        }
      }
    } catch (_) {}

    _globalDirCoverCache[dirPath] = result;
    if (dirCache != null) {
      dirCache[dirPath] = result;
    }
    return result;
  }

  /// 深度解析音频文件的元数据和封面信息
  ///
  /// 该方法耗时较长，通常在后台线程（Isolate）中执行，结果会存入数据库以便下次秒开。
  static Future<(SongMetadata, Uint8List?)?> processMetadata(
    String filePath, {
    int? songId,
    bool generateThumbnail = true,
    bool forceRefresh = false,
    int? sourceFlags,
    Map<String, String?>? dirCache,
  }) async {
    if (filePath.startsWith('subsonic://') ||
        filePath.startsWith('webdav://') ||
        filePath.startsWith('jellyfin://') ||
        filePath.startsWith('emby://') ||
        filePath.startsWith('smb://')) {
      return null;
    }
    if (!await canAccessAudioFile(filePath)) {
      debugPrint('processMetadata skipped, cannot access file: $filePath');
      return null;
    }

    final fileStat = await ScopedFileAccess.stat(filePath);
    if (fileStat == null || !fileStat.exists) {
      debugPrint('processMetadata skipped, file missing: $filePath');
      return null;
    }
    final lastModified = fileStat.lastModified?.millisecondsSinceEpoch ?? 0;

    final db = MetadataDatabase();

    // 1. 如果数据库已有记录且已被修改尚未保存，或者修改时间相同，直接返回
    final existing = await db.getSongMetadata(filePath);
    if (!forceRefresh && existing != null && existing.isModified) {
      return (existing, null);
    }
    if (!forceRefresh &&
        existing != null &&
        existing.lastModifiedTime == lastModified &&
        _isMetadataComplete(existing)) {
      final hasArtwork =
          (existing.artworkPath?.isNotEmpty ?? false) ||
          (existing.thumbnailPath?.isNotEmpty ?? false);
      final hasImageScanned = existing.metadataImgScanned == lastModified;
      final dirCover = await findDirectoryCoverAsync(filePath, dirCache: dirCache);
      final hasDirCover = dirCover != null;
      if (!generateThumbnail || hasArtwork || (hasImageScanned && !hasDirCover)) {
        return (existing, null);
      }
    }

    try {
      Uint8List? artworkData;
      String? title;
      String? album;
      String? artist;
      String? albumArtist;
      int? duration;
      int? trackNumber;
      int? discNumber;
      int? discTotal;
      int? bitrate;
      int? sampleRate;
      int? channels;
      int? bitDepth;
      String? format;
      String? codec;
      int? fileRating;
      int? year;
      List<String>? genres;
      bool? hasArtwork;
      ReplayGainParseResult? replayGain;
      // 标签解析是否整体失败。封面字段的取舍依赖它：读取失败时必须保留
      // 库内已有封面路径，不能因为「这次没读到」就当成「文件确实没有封面」。
      bool tagReadFailed = false;

      try {
        final targetPath = await resolveReadTargetPath(filePath);
        // 2. 在 Isolate 中读取文件标签；只有需要缩略图时才取封面字节
        final metadata = await compute(
          generateThumbnail
              ? _readMetadataWithImageIsolateEntryPoint
              : _readMetadataIsolateEntryPoint,
          <String, dynamic>{
            'path': targetPath,
            'token': RootIsolateToken.instance,
          },
        );
        title = metadata.title;
        album = metadata.album;
        artist = metadata.artist;
        albumArtist = metadata.albumArtist;
        duration = metadata.duration?.inMilliseconds;
        trackNumber = metadata.trackNumber;
        discNumber = metadata.discNumber;
        discTotal = metadata.discTotal;
        bitrate = metadata.bitrate;
        sampleRate = metadata.sampleRate;
        channels = metadata.channels;
        bitDepth = metadata.bitDepth;
        format = metadata.format;
        codec = metadata.codec;
        fileRating = metadata.rating;
        year = metadata.year;
        genres = metadata.genres;
        hasArtwork = metadata.hasArtwork;
        replayGain = metadata.replayGain;
        artworkData = metadata.pictures.isNotEmpty
            ? metadata.pictures.first.bytes
            : null;
      } catch (e) {
        tagReadFailed = true;
        debugPrint('TagLib read error for $filePath: $e');
      }

      String? artworkPath;
      String? thumbnailPath;
      int? artworkWidth;
      int? artworkHeight;
      Uint8List? themeColorsBlob;

      if (artworkData != null && generateThumbnail) {
        // 3. 处理封面图：保存原始大图并生成缩略图
        // Windows 下仅生成缩略图，不存大图
        final artworkInfo = await saveArtworkAndThumbnail(
          filePath,
          artworkData,
          saveLarge: false,
        );

        artworkPath = artworkInfo?['artworkPath'] as String?;
        thumbnailPath = artworkInfo?['thumbnailPath'] as String?;
        artworkWidth = artworkInfo?['width'] as int?;
        artworkHeight = artworkInfo?['height'] as int?;
        themeColorsBlob = artworkInfo?['themeColorsBlob'] as Uint8List?;
      } else if (generateThumbnail) {
        final coverPath = await findDirectoryCoverAsync(filePath, dirCache: dirCache);
        if (coverPath != null) {
          try {
            final coverBytes = await ScopedFileAccess.readBytes(coverPath);
            if (coverBytes.isNotEmpty) {
              final artworkInfo = await saveArtworkAndThumbnail(
                filePath,
                coverBytes,
                saveLarge: false,
              );

              artworkPath = artworkInfo?['artworkPath'] as String?;
              thumbnailPath = artworkInfo?['thumbnailPath'] as String?;
              artworkWidth = artworkInfo?['width'] as int?;
              artworkHeight = artworkInfo?['height'] as int?;
              themeColorsBlob = artworkInfo?['themeColorsBlob'] as Uint8List?;
            }
          } catch (e) {
            debugPrint('Failed to process directory cover $coverPath: $e');
          }
        } else if (Platform.isAndroid && songId != null) {
          try {
            final queryBytes = await safeQueryArtwork(
              songId,
              size: 800,
            );
            if (queryBytes != null && queryBytes.isNotEmpty) {
              final artworkInfo = await saveArtworkAndThumbnail(
                filePath,
                queryBytes,
                saveLarge: false,
              );

              artworkPath = artworkInfo?['artworkPath'] as String?;
              thumbnailPath = artworkInfo?['thumbnailPath'] as String?;
              artworkWidth = artworkInfo?['width'] as int?;
              artworkHeight = artworkInfo?['height'] as int?;
              themeColorsBlob = artworkInfo?['themeColorsBlob'] as Uint8List?;
            }
          } catch (e) {
            debugPrint('Failed to fetch system artwork via safeQueryArtwork for $songId: $e');
          }
        }
      }

      // 如果是更新现有记录，保留原有的 createdAt；否则使用当前时间
      int? resolvedSourceFlags = sourceFlags ?? existing?.sourceFlags;
      try {
        final prefs = await SharedPreferences.getInstance();
        final roots = prefs.getStringList('root_paths') ?? [];
        bool isInsideRoot = false;
        for (final root in roots) {
          if (ScannerPathUtils.pathContains(root, filePath)) {
            isInsideRoot = true;
            break;
          }
        }
        if (isInsideRoot) {
          if (resolvedSourceFlags == null) {
            resolvedSourceFlags = SongSourceFlags.rootScan;
          } else {
            resolvedSourceFlags = (resolvedSourceFlags & ~SongSourceFlags.external) | SongSourceFlags.rootScan;
          }
        } else if (resolvedSourceFlags == null) {
          resolvedSourceFlags = SongSourceFlags.external;
        }
      } catch (_) {
        resolvedSourceFlags ??= SongSourceFlags.external;
      }

      final bool readFailed = title == null &&
          artist == null &&
          album == null &&
          duration == null;
      final int? textScannedTime =
          readFailed ? existing?.metadataTextScanned : lastModified;

      // 【整行写入的安全基底】
      // insertOrUpdateSong → _songCompanion 把 SongMetadata 的每一列都写成
      // Value(...)，没有 Value.absent()，所以「构造时没写的字段」等于
      // 「主动把该列清成 NULL」。历史上这里用 new SongMetadata(...) 逐个字段填，
      // 漏了 genres / hasArtwork / waveformBlob / deletedAt 等列，于是每次
      // 重读标签都会把它们洗掉（流派页整专辑消失就是这么来的）。
      // 改成以库内记录为基底 copyWith：没写的列一律保持旧值，以后新增字段
      // 即使忘了在这里处理，最坏结果也只是「沿用旧值」，不会静默清空。
      final base =
          existing ??
          SongMetadata(
            path: filePath,
            title: p.basenameWithoutExtension(filePath),
            album: 'Unknown Album',
            artist: 'Unknown Artist',
          );

      // 封面相关字段：只有本次「确实探测过封面」才采用探测结果。
      // generateThumbnail 为 false 或标签解析整体抛异常、且也没找到目录封面时，
      // 一律沿用旧值，避免一次读取失败就把库里已有的封面路径清空。
      // 若用户已显式自定义/补全/设置了视频封面（artworkSource != 0），自动扫描
      // 一律不得覆盖静态封面字段。
      final bool preserveCustomArtwork =
          existing != null && existing.artworkSource != ArtworkSource.auto;
      final bool artworkProbed =
          !preserveCustomArtwork &&
          generateThumbnail &&
          (!tagReadFailed || artworkPath != null || thumbnailPath != null);

      final song = base.copyWith(
        path: filePath,
        title: title ?? base.title,
        album: album ?? base.album,
        artist: artist ?? base.artist,
        albumArtist: albumArtist ?? base.albumArtist,
        duration: duration ?? base.duration,
        artworkPath: artworkProbed ? artworkPath : base.artworkPath,
        thumbnailPath: artworkProbed ? thumbnailPath : base.thumbnailPath,
        artworkWidth: artworkProbed ? artworkWidth : base.artworkWidth,
        artworkHeight: artworkProbed ? artworkHeight : base.artworkHeight,
        // 主题色是派生数据，重新生成要解码图片再做量化，代价较高；
        // 只有本次真的产出新色且允许更新封面时才覆盖，避免无谓丢色。
        themeColorsBlob: preserveCustomArtwork
            ? base.themeColorsBlob
            : (themeColorsBlob ?? base.themeColorsBlob),
        trackNumber: trackNumber ?? base.trackNumber,
        discNumber: discNumber ?? base.discNumber,
        discTotal: discTotal ?? base.discTotal,
        lastModifiedTime: lastModified,
        metadataTextScanned: textScannedTime,
        metadataImgScanned: generateThumbnail
            ? (readFailed ? base.metadataImgScanned : lastModified)
            : base.metadataImgScanned,
        createdAt: base.createdAt ?? DateTime.now().millisecondsSinceEpoch,
        sourceFlags: resolvedSourceFlags,
        bitrate: bitrate ?? base.bitrate,
        sampleRate: sampleRate ?? base.sampleRate,
        channels: channels ?? base.channels,
        bitDepth: bitDepth ?? base.bitDepth,
        format: format ?? base.format,
        codec: codec ?? base.codec,
        fileRating: fileRating ?? base.fileRating,
        year: year ?? base.year,
        // 流派：标签里读不到时保留库内旧值，宁可留旧也不写空。
        genres: (genres != null && genres.isNotEmpty) ? genres : base.genres,
        hasArtwork: preserveCustomArtwork
            ? base.hasArtwork
            : (hasArtwork ?? base.hasArtwork),
        trackLufs: replayGain?.trackLufs ?? base.trackLufs,
        trackPeak: replayGain?.trackPeak ?? base.trackPeak,
        albumLufs: replayGain?.albumLufs ?? base.albumLufs,
        albumPeak: replayGain?.albumPeak ?? base.albumPeak,
        loudnessSource: (replayGain?.hasAny ?? false)
            ? LoudnessSource.embeddedTag
            : base.loudnessSource,
        loudnessAnalyzedAt: (replayGain?.hasAny ?? false)
            ? DateTime.now().millisecondsSinceEpoch
            : base.loudnessAnalyzedAt,
        // id / mediaId / isAppModified / waveformBlob / deletedAt 有意不覆盖：
        // 它们不是「读文件能得到的列」，必须原样保留。
      );

      // 5. 将解析结果存入数据库
      await db.insertOrUpdateSong(song);
      return (song, artworkData);
    } catch (e) {
      debugPrint('Error processing metadata for $filePath: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> saveArtworkAndThumbnail(
    String songPath,
    Uint8List data, {
    bool saveLarge = false,
    int thumbnailSize = vynodyArtworkThumbnailSize,
  }) async {
    try {
      final md5Hex = await calculateMd5(bytes: data);
      final db = MetadataDatabase();
      final cached = await db.getArtworkCache(md5Hex);
      if (cached != null) {
        final hasThumb = cached.thumbnailPath != null && File(cached.thumbnailPath!).existsSync(); // scoped_file_access: allow-private-io
        final hasArt = cached.artworkPath != null && File(cached.artworkPath!).existsSync(); // scoped_file_access: allow-private-io
        if (hasThumb && (!saveLarge || hasArt)) {
          return {
            'artworkPath': cached.artworkPath,
            'thumbnailPath': cached.thumbnailPath,
            'width': cached.artworkWidth,
            'height': cached.artworkHeight,
            'themeColorsBlob': cached.themeColorsBlob,
          };
        }
      }

      final supportDir = await _resolveSupportDir();
      final builder = debugBuildArtworkFilesOverride ?? _buildArtworkFiles;
      final artworkInfo = await builder(
        songPath: songPath,
        data: data,
        supportDirPath: supportDir.path,
        saveLarge: saveLarge,
        thumbnailSize: thumbnailSize,
      );

      if (artworkInfo != null) {
        final record = ArtworkCacheRecord(
          md5: md5Hex,
          artworkPath: artworkInfo['artworkPath'] as String?,
          thumbnailPath: artworkInfo['thumbnailPath'] as String?,
          artworkWidth: artworkInfo['width'] as int?,
          artworkHeight: artworkInfo['height'] as int?,
          themeColorsBlob: artworkInfo['themeColorsBlob'] as Uint8List?,
          updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        );
        await db.insertOrUpdateArtworkCache(record);
      }

      return artworkInfo;
    } catch (e) {
      debugPrint('Error saving artwork: $e');
      return null;
    }
  }

  /// 按指定的配色主键 MD5（原始封面字节 MD5）落盘封面与缩略图缓存。
  ///
  /// 当 [isPreEncodedWebp] 为 `true` 时，接收到的 [data] 是发送端缓存的
  /// `<expectedArtworkHash>.webp`，其自身 MD5 不等于 [expectedArtworkHash]：
  /// 1. 直接将 [data] 原子写入 `artworks/<expectedArtworkHash>.webp`，不做二次 WebP 编码；
  /// 2. 仅生成缩略图、宽高与 `themeColorsBlob`（不写入 `<blob_md5>` 脏缓存行）；
  /// 3. 将临时缩略图原子重命名为 `thumbnails/<expectedArtworkHash>_thumb.jpg`；
  /// 4. 仅插入一条主键为 [expectedArtworkHash] 的 `artwork_cache` 记录。
  static Future<Map<String, dynamic>?> saveArtworkWithExpectedHash(
    String songPath,
    Uint8List data,
    String expectedArtworkHash, {
    required bool isPreEncodedWebp,
    int thumbnailSize = vynodyArtworkThumbnailSize,
  }) async {
    final normalizedHash = expectedArtworkHash.trim().toLowerCase();
    if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(normalizedHash)) {
      return null;
    }
    try {
      final db = MetadataDatabase();
      final cached = await db.getArtworkCache(normalizedHash);
      if (cached != null) {
        final hasThumb =
            cached.thumbnailPath != null &&
            File(cached.thumbnailPath!).existsSync(); // scoped_file_access: allow-private-io
        final hasArt =
            cached.artworkPath != null &&
            File(cached.artworkPath!).existsSync(); // scoped_file_access: allow-private-io
        if (hasThumb && hasArt) {
          return {
            'artworkPath': cached.artworkPath,
            'thumbnailPath': cached.thumbnailPath,
            'width': cached.artworkWidth,
            'height': cached.artworkHeight,
            'themeColorsBlob': cached.themeColorsBlob,
          };
        }
      }

      if (!isPreEncodedWebp) {
        return saveArtworkAndThumbnail(
          songPath,
          data,
          saveLarge: true,
          thumbnailSize: thumbnailSize,
        );
      }

      final supportDir = await _resolveSupportDir();
      final artworksDir = Directory(p.join(supportDir.path, 'artworks')); // scoped_file_access: allow-private-io
      final thumbnailsDir = Directory(p.join(supportDir.path, 'thumbnails')); // scoped_file_access: allow-private-io
      if (!await artworksDir.exists()) {
        await artworksDir.create(recursive: true);
      }
      if (!await thumbnailsDir.exists()) {
        await thumbnailsDir.create(recursive: true);
      }

      final targetArtworkPath = p.join(artworksDir.path, '$normalizedHash.webp');
      final targetArtworkFile = File(targetArtworkPath); // scoped_file_access: allow-private-io
      if (!await targetArtworkFile.exists()) {
        final tmpArtPath = p.join(
          artworksDir.path,
          '.tmp_${normalizedHash}_${DateTime.now().microsecondsSinceEpoch}.webp',
        );
        final tmpArtFile = File(tmpArtPath); // scoped_file_access: allow-private-io
        try {
          await tmpArtFile.writeAsBytes(data, flush: true);
          await tmpArtFile.rename(targetArtworkPath);
        } catch (_) {
          if (await tmpArtFile.exists()) {
            try {
              await tmpArtFile.delete();
            } catch (_) {}
          }
          rethrow;
        }
      }

      final builder = debugBuildArtworkFilesOverride ?? _buildArtworkFiles;
      final built = await builder(
        songPath: songPath,
        data: data,
        supportDirPath: supportDir.path,
        saveLarge: false,
        thumbnailSize: thumbnailSize,
      );
      if (built == null) {
        return null;
      }

      final targetThumbnailPath = p.join(
        thumbnailsDir.path,
        '${normalizedHash}_thumb.jpg',
      );
      final targetThumbFile = File(targetThumbnailPath); // scoped_file_access: allow-private-io
      final tempThumbPath = built['thumbnailPath'] as String?;
      if (tempThumbPath != null && tempThumbPath.isNotEmpty) {
        final tempThumbFile = File(tempThumbPath); // scoped_file_access: allow-private-io
        if (!p.equals(p.normalize(tempThumbPath), p.normalize(targetThumbnailPath))) {
          if (await targetThumbFile.exists()) {
            if (await tempThumbFile.exists()) {
              try {
                await tempThumbFile.delete();
              } catch (_) {}
            }
          } else if (await tempThumbFile.exists()) {
            await tempThumbFile.rename(targetThumbnailPath);
          }
        }
      }

      final width = built['width'] as int?;
      final height = built['height'] as int?;
      final themeColorsBlob = built['themeColorsBlob'] as Uint8List?;

      await db.insertOrUpdateArtworkCache(
        ArtworkCacheRecord(
          md5: normalizedHash,
          artworkPath: targetArtworkPath,
          thumbnailPath: await targetThumbFile.exists()
              ? targetThumbnailPath
              : tempThumbPath,
          artworkWidth: width,
          artworkHeight: height,
          themeColorsBlob: themeColorsBlob,
          updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        ),
      );

      return {
        'artworkPath': targetArtworkPath,
        'thumbnailPath': await targetThumbFile.exists()
            ? targetThumbnailPath
            : tempThumbPath,
        'width': width,
        'height': height,
        'themeColorsBlob': themeColorsBlob,
      };
    } catch (e) {
      debugPrint('Error saving artwork with expected hash $normalizedHash: $e');
      return null;
    }
  }

  static Future<void> clearThumbnails() async {
    try {
      final supportDir = await getApplicationSupportDirectory();
      final thumbnailsDir = Directory(p.join(supportDir.path, 'thumbnails')); // scoped_file_access: allow-private-io
      if (await thumbnailsDir.exists()) {
        await thumbnailsDir.delete(recursive: true);
        await thumbnailsDir.create(recursive: true);
      }
    } catch (e) {
      debugPrint('Error clearing thumbnails: $e');
    }
  }

  /// 从文件直接读取原始标签，不请求网络，不存入数据库
  static Future<SongMetadata?> readMetadataFromFile(String filePath) async {
    if (filePath.startsWith('subsonic://') ||
        filePath.startsWith('webdav://') ||
        filePath.startsWith('jellyfin://') ||
        filePath.startsWith('emby://') ||
        filePath.startsWith('smb://')) {
      return null;
    }
    if (!await canAccessAudioFile(filePath)) {
      return null;
    }
    try {
      final metadata = await ScopedFileAccess.withReadAccess(filePath, (
        targetPath,
      ) {
        return compute(_readMetadataIsolateEntryPoint, <String, dynamic>{
          'path': targetPath,
          'token': RootIsolateToken.instance,
        });
      });
      final (format, codec) = resolveFormatAndCodec(
        path: filePath,
        rawFormat: metadata.format,
      );

      return SongMetadata(
        path: filePath,
        title: metadata.title ?? p.basenameWithoutExtension(filePath),
        album: metadata.album ?? 'Unknown Album',
        artist: metadata.artist ?? 'Unknown Artist',
        albumArtist: metadata.albumArtist,
        duration: metadata.duration?.inMilliseconds,
        trackNumber: metadata.trackNumber,
        discNumber: metadata.discNumber,
        discTotal: metadata.discTotal,
        hasArtwork: metadata.hasArtwork,
        bitrate: metadata.bitrate,
        sampleRate: metadata.sampleRate,
        channels: metadata.channels,
        bitDepth: metadata.bitDepth,
        format: format,
        codec: codec,
        year: metadata.year,
        genres: metadata.genres,
      );
    } catch (e) {
      debugPrint('Error reading metadata from file $filePath: $e');
      return null;
    }
  }

  /// Loads metadata for playback use.
  ///
  /// This first tries the database cache. If no record exists, it falls back to
  /// reading the audio file itself, then persists the parsed metadata back into
  /// the database through [processMetadata].
  ///
  /// The returned artwork bytes are only populated when the fallback file parse
  /// Reads metadata and embedded artwork from a locally cached file for a remote song URI,
  /// saves the metadata into the database (keyed by [remoteUri]), and returns the metadata.
  static Future<(SongMetadata, Uint8List?)?> processRemoteCachedMetadata(
    String remoteUri,
    String cachedFilePath, {
    bool generateThumbnail = true,
  }) async {
    final file = File(cachedFilePath); // scoped_file_access: allow-private-io
    if (!await file.exists()) {
      return null;
    }
    final db = MetadataDatabase();
    final existing = await db.getSongMetadata(remoteUri);

    try {
      Uint8List? artworkData;
      String? title;
      String? album;
      String? artist;
      int? duration;
      int? trackNumber;

      try {
        final metadata = await compute(
          generateThumbnail
              ? _readMetadataWithImageIsolateEntryPoint
              : _readMetadataIsolateEntryPoint,
          <String, dynamic>{
            'path': cachedFilePath,
            'token': RootIsolateToken.instance,
          },
        );
        title = metadata.title;
        album = metadata.album;
        artist = metadata.artist;
        duration = metadata.duration?.inMilliseconds;
        trackNumber = metadata.trackNumber;
        artworkData = metadata.pictures.isNotEmpty
            ? metadata.pictures.first.bytes
            : null;
      } catch (e) {
        debugPrint('TagLib read error for remote cache $cachedFilePath ($remoteUri): $e');
      }

      String? artworkPath = existing?.artworkPath;
      String? thumbnailPath = existing?.thumbnailPath;
      int? artworkWidth = existing?.artworkWidth;
      int? artworkHeight = existing?.artworkHeight;
      Uint8List? themeColorsBlob = existing?.themeColorsBlob;

      if (artworkData != null && artworkData.isNotEmpty && generateThumbnail) {
        final artworkInfo = await saveArtworkAndThumbnail(
          remoteUri,
          artworkData,
          saveLarge: false,
        );
        if (artworkInfo != null) {
          artworkPath = artworkInfo['artworkPath'] as String?;
          thumbnailPath = artworkInfo['thumbnailPath'] as String?;
          artworkWidth = artworkInfo['width'] as int?;
          artworkHeight = artworkInfo['height'] as int?;
          themeColorsBlob = artworkInfo['themeColorsBlob'] as Uint8List?;
        }
      }

      final resolvedTitle = (title != null && title.trim().isNotEmpty)
          ? title.trim()
          : (existing?.title ?? p.basenameWithoutExtension(remoteUri));
      final resolvedArtist = (artist != null && artist.trim().isNotEmpty)
          ? artist.trim()
          : (existing?.artist ?? 'Unknown Artist');
      final resolvedAlbum = (album != null && album.trim().isNotEmpty)
          ? album.trim()
          : (existing?.album ?? 'Unknown Album');

      // 与 processMetadata 同一条原则：以库内记录为基底 copyWith，
      // 让「没写的列」保持旧值，而不是被整行写入清成 NULL。
      final base =
          existing ??
          SongMetadata(
            path: remoteUri,
            title: p.basenameWithoutExtension(remoteUri),
            album: 'Unknown Album',
            artist: 'Unknown Artist',
          );
      final now = DateTime.now().millisecondsSinceEpoch;

      final song = base.copyWith(
        path: remoteUri,
        title: resolvedTitle,
        album: resolvedAlbum,
        artist: resolvedArtist,
        duration: duration ?? base.duration,
        artworkPath: artworkPath,
        thumbnailPath: thumbnailPath,
        artworkWidth: artworkWidth,
        artworkHeight: artworkHeight,
        trackNumber: trackNumber ?? base.trackNumber,
        themeColorsBlob: themeColorsBlob,
        lastModifiedTime: now,
        metadataImgScanned: now,
        metadataTextScanned: now,
        createdAt: base.createdAt ?? now,
      );

      await db.insertOrUpdateSong(song);
      return (song, artworkData);
    } catch (e) {
      debugPrint('Error processing remote cached metadata for $remoteUri: $e');
      return null;
    }
  }

  /// Loads metadata for the playback pipeline.
  ///
  /// This is optimized for quick playback startup: if the metadata is already
  /// cached in the database, it returns immediately with that metadata (and null
  /// for artwork bytes, which can be hydrated asynchronously). If not cached, it
  /// does a quick scan to extract basic metadata and embedded artwork bytes.
  ///
  /// Returns a tuple of `(SongMetadata, Uint8List?)` where the second element
  /// is non-null only if a fresh scan (not a DB cache hit)
  /// was needed and the file contained embedded artwork.
  static bool _isMetadataComplete(SongMetadata metadata) {
    if (metadata.isModified) {
      return true;
    }
    final hasTitle = metadata.title.trim().isNotEmpty &&
        metadata.title.trim().toLowerCase() != 'unknown';
    final hasArtist = metadata.artist.trim().isNotEmpty &&
        metadata.artist.trim().toLowerCase() != 'unknown' &&
        metadata.artist.trim().toLowerCase() != 'unknown artist';
    final hasAlbum = metadata.album.trim().isNotEmpty &&
        metadata.album.trim().toLowerCase() != 'unknown' &&
        metadata.album.trim().toLowerCase() != 'unknown album';
    final hasDuration = metadata.duration != null && metadata.duration! > 0;
    return hasTitle && (hasArtist || hasAlbum) && hasDuration;
  }

  static Future<(SongMetadata, Uint8List?)?> loadMetadataForPlayback(
    String filePath, {
    bool generateThumbnail = false,
    bool forceRefresh = false,
  }) async {
    final db = MetadataDatabase();
    final cached = await db.getSongMetadata(filePath);
    if (!forceRefresh && cached != null && _isMetadataComplete(cached)) {
      return (cached, null);
    }
    if (filePath.startsWith('subsonic://') ||
        filePath.startsWith('webdav://') ||
        filePath.startsWith('jellyfin://') ||
        filePath.startsWith('emby://') ||
        filePath.startsWith('smb://')) {
      if (cached != null) {
        return (cached, null);
      }
      return null;
    }

    return processMetadata(
      filePath,
      generateThumbnail: generateThumbnail,
      sourceFlags: SongSourceFlags.external,
      forceRefresh: forceRefresh,
    );
  }

  @visibleForTesting
  static Future<({Uint8List? bytes, bool hadError})> Function(String filePath)?
      debugDecodeEmbeddedArtworkOverride;

  static final Map<String, Future<({Uint8List? bytes, bool hadError})>>
      _inFlightEmbeddedArtwork = {};

  /// 解码文件内嵌封面，同时返回是否发生瞬时读取异常（用于避免把读取失败写进负缓存）。
  ///
  /// 同一路径的并发请求会合并为单飞任务，避免重复读取与解码。
  static Future<({Uint8List? bytes, bool hadError})> decodeEmbeddedArtworkResult(
    String filePath,
  ) {
    final override = debugDecodeEmbeddedArtworkOverride;
    if (override != null) {
      final key = ScopedFileAccess.resolvePathSync(filePath);
      final existing = _inFlightEmbeddedArtwork[key];
      if (existing != null) return existing;
      final future = override(filePath).whenComplete(() {
        _inFlightEmbeddedArtwork.remove(key);
      });
      _inFlightEmbeddedArtwork[key] = future;
      return future;
    }

    final key = ScannerPathUtils.normalizePath(
      ScopedFileAccess.resolvePathSync(filePath),
    );
    final existing = _inFlightEmbeddedArtwork[key];
    if (existing != null) return existing;

    final future = _decodeEmbeddedArtworkInternal(filePath).whenComplete(() {
      _inFlightEmbeddedArtwork.remove(key);
    });
    _inFlightEmbeddedArtwork[key] = future;
    return future;
  }

  /// 解码文件内嵌封面，分辨率限制在 [maxWidth] * [maxHeight]
  static Future<Uint8List?> decodeEmbeddedArtwork(String filePath) async {
    final result = await decodeEmbeddedArtworkResult(filePath);
    return result.bytes;
  }

  static Future<({Uint8List? bytes, bool hadError})>
      _decodeEmbeddedArtworkInternal(String filePath) async {
    if (filePath.startsWith('subsonic://') ||
        filePath.startsWith('webdav://') ||
        filePath.startsWith('jellyfin://') ||
        filePath.startsWith('emby://') ||
        filePath.startsWith('smb://')) {
      return (bytes: null, hadError: false);
    }
    if (filePath.startsWith('ipod-library://')) {
      if (!Platform.isIOS) return (bytes: null, hadError: false);
      final persistentId = Uri.tryParse(filePath)?.queryParameters['id']?.trim();
      if (persistentId == null || persistentId.isEmpty) {
        return (bytes: null, hadError: false);
      }
      try {
        final bytes = await AudioCoreController().extractIosMediaArtwork(
          persistentId,
          assetUri: filePath,
          maxSize: 0,
        );
        return (bytes: bytes, hadError: false);
      } catch (e) {
        debugPrint('Error decoding iOS media artwork for $filePath: $e');
        return (bytes: null, hadError: true);
      }
    }
    if (!await canAccessAudioFile(filePath)) {
      return (bytes: null, hadError: false);
    }
    try {
      final targetPath = await resolveReadTargetPath(filePath);
      final metadata = await compute(_readMetadataWithImageIsolateEntryPoint, <String, dynamic>{
        'path': targetPath,
        'token': RootIsolateToken.instance,
      });
      if (metadata.pictures.isEmpty) {
        return (bytes: null, hadError: false);
      }

      return (bytes: metadata.pictures.first.bytes, hadError: false);
    } catch (e) {
      debugPrint('Error decoding embedded artwork for $filePath: $e');
      return (bytes: null, hadError: true);
    }
  }

  /// 探测文件内是否存在内嵌封面，不生成任何缓存文件。
  static Future<bool> hasEmbeddedArtwork(String filePath) async {
    if (filePath.startsWith('subsonic://') ||
        filePath.startsWith('webdav://') ||
        filePath.startsWith('jellyfin://') ||
        filePath.startsWith('emby://') ||
        filePath.startsWith('smb://')) {
      return false;
    }
    if (!await canAccessAudioFile(filePath)) {
      return false;
    }
    try {
      final metadata = await ScopedFileAccess.withReadAccess(filePath, (
        targetPath,
      ) {
        return compute(_readMetadataIsolateEntryPoint, <String, dynamic>{
          'path': targetPath,
          'token': RootIsolateToken.instance,
        });
      });
      return metadata.hasArtwork;
    } catch (_) {
      // Probe-only API: tagless or slightly malformed files should behave like
      // "no artwork" here instead of polluting logs.
      return false;
    }
  }

  static String? _extractAlbumArtist(taglib.TagLibFile tagFile) {
    try {
      final props = tagFile.properties;
      final val = props[taglib.TagProperties.albumArtist]?.firstOrNull ??
          props['ALBUM ARTIST']?.firstOrNull ??
          props['ALBUM_ARTIST']?.firstOrNull;
      final trimmed = val?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        return trimmed;
      }
    } catch (_) {}
    return null;
  }

  static (int? discNumber, int? discTotal) _extractDiscInfo(
    taglib.TagLibFile tagFile,
    String path,
  ) {
    int? discNumber;
    int? discTotal;
    try {
      final props = tagFile.properties;
      final rawDiscNumber = props['DISCNUMBER']?.firstOrNull ??
          props['TPOS']?.firstOrNull;
      final rawDiscTotal = props['DISCTOTAL']?.firstOrNull ??
          props['TOTALDISCS']?.firstOrNull;
      (discNumber, discTotal) = parseDiscTag(
        rawDiscNumber,
        rawDiscTotal: rawDiscTotal,
      );
    } catch (_) {}
    discNumber ??= parseDiscNumberFromPath(path);
    return (discNumber, discTotal);
  }

  /// 把标签里的流派原始文本切成列表。
  ///
  /// 允许的分隔符与批量扫描路径保持一致，避免单文件读取与批量读取
  /// 对同一份标签给出不同的流派分组。
  static List<String>? parseGenreTag(String? rawGenre) {
    final raw = rawGenre?.trim();
    if (raw == null || raw.isEmpty) return null;
    final genres = raw
        .split(RegExp(r'[;,/、\\|]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList(growable: false);
    return genres.isEmpty ? null : genres;
  }

  static Never _throwTagLibNotSupported() {
    final probeError = taglib.TagLibFile.lastSupportProbeError;
    if (probeError != null) {
      throw UnsupportedError('TagLib is not supported: $probeError');
    }
    throw UnsupportedError('TagLib is not supported.');
  }

  static TagLibMetadata readMetadataIsolate(String path) {
    if (!taglib.TagLibFile.isSupported) {
      _throwTagLibNotSupported();
    }
    final tagFile = taglib.TagLibFile.open(path, readOnly: true);
    if (tagFile == null) {
      throw Exception('Failed to open file via TagLib.');
    }
    try {
      final title = tagFile.title;
      final artist = tagFile.artist;
      final album = tagFile.album;
      final albumArtist = _extractAlbumArtist(tagFile);
      final (discNumber, discTotal) = _extractDiscInfo(tagFile, path);
      final duration = tagFile.duration;
      final trackNumber = tagFile.track;
      final hasArtwork = tagFile.hasCover;
      final bitrate = tagFile.bitrate > 0 ? tagFile.bitrate * 1000 : null;
      final sampleRate = tagFile.sampleRate > 0 ? tagFile.sampleRate : null;
      final channels = tagFile.channels > 0 ? tagFile.channels : null;
      final bitDepth = tagFile.bitDepth;
      final format = tagFile.format;
      final rating = tagFile.rating > 0 ? tagFile.rating.clamp(1, 5) : null;

      return TagLibMetadata(
        title: title.isNotEmpty ? title : null,
        album: album.isNotEmpty ? album : null,
        artist: artist.isNotEmpty ? artist : null,
        albumArtist: albumArtist,
        duration: duration.inMilliseconds > 0 ? duration : null,
        trackNumber: trackNumber > 0 ? trackNumber : null,
        discNumber: discNumber,
        discTotal: discTotal,
        hasArtwork: hasArtwork,
        pictures: const [],
        bitrate: bitrate,
        sampleRate: sampleRate,
        channels: channels,
        bitDepth: bitDepth,
        format: format,
        rating: rating,
        genres: parseGenreTag(tagFile.genre),
      );
    } finally {
      tagFile.close();
    }
  }

  static TagLibMetadata readMetadataWithImageIsolate(String path) {
    if (!taglib.TagLibFile.isSupported) {
      _throwTagLibNotSupported();
    }
    final tagFile = taglib.TagLibFile.open(path, readOnly: true);
    if (tagFile == null) {
      throw Exception('Failed to open file via TagLib.');
    }
    try {
      final title = tagFile.title;
      final artist = tagFile.artist;
      final album = tagFile.album;
      final albumArtist = _extractAlbumArtist(tagFile);
      final (discNumber, discTotal) = _extractDiscInfo(tagFile, path);
      final duration = tagFile.duration;
      final trackNumber = tagFile.track;
      final hasArtwork = tagFile.hasCover;
      final pictures = tagFile.pictures;
      final bitrate = tagFile.bitrate > 0 ? tagFile.bitrate * 1000 : null;
      final sampleRate = tagFile.sampleRate > 0 ? tagFile.sampleRate : null;
      final channels = tagFile.channels > 0 ? tagFile.channels : null;
      final bitDepth = tagFile.bitDepth;
      final format = tagFile.format;
      final rating = tagFile.rating > 0 ? tagFile.rating.clamp(1, 5) : null;

      return TagLibMetadata(
        title: title.isNotEmpty ? title : null,
        album: album.isNotEmpty ? album : null,
        artist: artist.isNotEmpty ? artist : null,
        albumArtist: albumArtist,
        duration: duration.inMilliseconds > 0 ? duration : null,
        trackNumber: trackNumber > 0 ? trackNumber : null,
        discNumber: discNumber,
        discTotal: discTotal,
        hasArtwork: hasArtwork,
        pictures: pictures,
        bitrate: bitrate,
        sampleRate: sampleRate,
        channels: channels,
        bitDepth: bitDepth,
        format: format,
        rating: rating,
        genres: parseGenreTag(tagFile.genre),
      );
    } finally {
      tagFile.close();
    }
  }

  static Future<TagLibMetadata> _readMetadataIsolateEntryPoint(
    Map<String, dynamic> args,
  ) async {
    final path = args['path'] as String;
    final token = args['token'] as RootIsolateToken?;

    if (Platform.isAndroid && token != null) {
      BackgroundIsolateBinaryMessenger.ensureInitialized(token);
    }

    if (!taglib.TagLibFile.isSupported) {
      _throwTagLibNotSupported();
    }
    final tagFile = await taglib.TagLibFile.openAsync(path);
    if (tagFile == null) {
      throw Exception('Failed to open file via TagLib.');
    }
    try {
      final title = tagFile.title;
      final artist = tagFile.artist;
      final album = tagFile.album;
      final albumArtist = _extractAlbumArtist(tagFile);
      final (discNumber, discTotal) = _extractDiscInfo(tagFile, path);
      final duration = tagFile.duration;
      final trackNumber = tagFile.track;
      final hasArtwork = tagFile.hasCover;
      final bitrate = tagFile.bitrate > 0 ? tagFile.bitrate * 1000 : null;
      final sampleRate = tagFile.sampleRate > 0 ? tagFile.sampleRate : null;
      final channels = tagFile.channels > 0 ? tagFile.channels : null;
      final bitDepth = tagFile.bitDepth;
      final (format, codec) = resolveFormatAndCodec(path: path, rawFormat: tagFile.format);
      final rating = tagFile.rating > 0 ? tagFile.rating.clamp(1, 5) : null;
      final year = tagFile.year > 0 ? tagFile.year : null;

      return TagLibMetadata(
        title: title.isNotEmpty ? title : null,
        album: album.isNotEmpty ? album : null,
        artist: artist.isNotEmpty ? artist : null,
        albumArtist: albumArtist,
        duration: duration.inMilliseconds > 0 ? duration : null,
        trackNumber: trackNumber > 0 ? trackNumber : null,
        discNumber: discNumber,
        discTotal: discTotal,
        hasArtwork: hasArtwork,
        pictures: const [],
        bitrate: bitrate,
        sampleRate: sampleRate,
        channels: channels,
        bitDepth: bitDepth,
        format: format,
        codec: codec,
        rating: rating,
        year: year,
        genres: parseGenreTag(tagFile.genre),
        replayGain: parseReplayGainTags(tagFile.properties),
      );
    } finally {
      tagFile.close();
    }
  }

  static Future<TagLibMetadata> _readMetadataWithImageIsolateEntryPoint(
    Map<String, dynamic> args,
  ) async {
    final path = args['path'] as String;
    final token = args['token'] as RootIsolateToken?;

    if (Platform.isAndroid && token != null) {
      BackgroundIsolateBinaryMessenger.ensureInitialized(token);
    }

    if (!taglib.TagLibFile.isSupported) {
      _throwTagLibNotSupported();
    }
    final tagFile = await taglib.TagLibFile.openAsync(path);
    if (tagFile == null) {
      throw Exception('Failed to open file via TagLib.');
    }
    try {
      final title = tagFile.title;
      final artist = tagFile.artist;
      final album = tagFile.album;
      final albumArtist = _extractAlbumArtist(tagFile);
      final (discNumber, discTotal) = _extractDiscInfo(tagFile, path);
      final duration = tagFile.duration;
      final trackNumber = tagFile.track;
      final hasArtwork = tagFile.hasCover;
      final pictures = tagFile.pictures;
      final bitrate = tagFile.bitrate > 0 ? tagFile.bitrate * 1000 : null;
      final sampleRate = tagFile.sampleRate > 0 ? tagFile.sampleRate : null;
      final channels = tagFile.channels > 0 ? tagFile.channels : null;
      final bitDepth = tagFile.bitDepth;
      final (format, codec) = resolveFormatAndCodec(path: path, rawFormat: tagFile.format);
      final rating = tagFile.rating > 0 ? tagFile.rating.clamp(1, 5) : null;
      final year = tagFile.year > 0 ? tagFile.year : null;

      return TagLibMetadata(
        title: title.isNotEmpty ? title : null,
        album: album.isNotEmpty ? album : null,
        artist: artist.isNotEmpty ? artist : null,
        albumArtist: albumArtist,
        duration: duration.inMilliseconds > 0 ? duration : null,
        trackNumber: trackNumber > 0 ? trackNumber : null,
        discNumber: discNumber,
        discTotal: discTotal,
        hasArtwork: hasArtwork,
        pictures: pictures,
        bitrate: bitrate,
        sampleRate: sampleRate,
        channels: channels,
        bitDepth: bitDepth,
        format: format,
        codec: codec,
        rating: rating,
        year: year,
        genres: parseGenreTag(tagFile.genre),
        replayGain: parseReplayGainTags(tagFile.properties),
      );
    } finally {
      tagFile.close();
    }
  }

  /// Resolves normalized audio format and codec from file path and optional raw TagLib format string.
  static (String? format, String? codec) resolveFormatAndCodec({
    required String path,
    String? rawFormat,
  }) {
    var ext = p.extension(path).replaceAll('.', '').toLowerCase();
    if (ext.contains('?')) ext = ext.split('?').first;
    String? format = rawFormat?.trim().isNotEmpty == true ? rawFormat!.trim() : null;
    if (format == null || format.isEmpty) {
      if (ext != 'cache' && ext != 'tmp' && ext.isNotEmpty) {
        format = (ext == 'mpeg') ? 'mp3' : (ext == 'mp4' ? 'm4a' : ext);
      }
    }
    String? codec;
    if (format != null) {
      final fLower = format.toLowerCase();
      if (fLower == 'mp3' || fLower == 'mpeg') {
        codec = 'mp3';
      } else if (fLower == 'm4a' || fLower == 'mp4') {
        codec = 'aac';
      } else {
        codec = format;
      }
    }
    return (format, codec);
  }

  static Future<List<ScannedFileMetadata>> readMetadataBatch(
    List<String> filePaths, {
    bool getImage = false,
    int? isolateCount,
  }) async {
    if (filePaths.isEmpty) {
      return const [];
    }

    return ScopedFileAccess.withReadAccessMany(filePaths, (targets) async {
      final resolvedPaths = filePaths
          .map((path) => targets[path] ?? path)
          .toList(growable: false);

      try {
        if (taglib.TagLibFile.isSupported) {
          final batchResults = await taglib.TagLibFile.readBatchAsync(
            resolvedPaths,
            isolateCount: isolateCount ?? 0,
            readCover: getImage,
          );

          final results = <ScannedFileMetadata>[];
          int successCount = 0;
          int failCount = 0;
          int withGenreCount = 0;
          for (final item in batchResults) {
            final metadata = _scannedMetadataFromBatchItem(item);
            if (metadata.isSuccess) {
              successCount++;
              if (metadata.genres?.isNotEmpty ?? false) {
                withGenreCount++;
              }
            } else {
              failCount++;
              if (failCount <= 5) {
                debugPrint('[MetadataHelper] batch item failed: path=${item.path}, error=${item.error}');
              }
            }
            results.add(metadata);
          }
          debugPrint('[MetadataHelper] readMetadataBatch completed: total=${filePaths.length}, success=$successCount, fail=$failCount');
          // 扫描入库阶段「流派读到没有」是判断数据源是否可靠的关键指标：
          // 若 success 远大于 withGenre，说明批次读取没拿到 GENRE，流派缺失
          // 就不该再怀疑播放链路。一次扫描只打一行，不产生噪声。
          app_log.AppLog.log(
            '[ScanGenre] readMetadataBatch total=${filePaths.length} '
            'success=$successCount fail=$failCount withGenre=$withGenreCount',
            mirrorToConsole: true,
          );
          return results;
        }
      } catch (e, stackTrace) {
        debugPrint('[MetadataHelper] TagLib readBatchAsync failed: $e\n$stackTrace');
      }

      return compute(_readMetadataBatchIsolate, <String, dynamic>{
        'paths': resolvedPaths,
        'getImage': getImage,
        'token': RootIsolateToken.instance,
      });
    });
  }

  static ScannedFileMetadata _scannedMetadataFromBatchItem(
    taglib.BatchTagMetadata item,
  ) {
    final originalPath = item.path;
    final (format, codec) = resolveFormatAndCodec(
      path: originalPath,
      rawFormat: item.format,
    );

    int? lastModified;
    try {
      // readMetadataBatch holds withReadAccessMany around this synchronous helper.
      lastModified = File(originalPath).lastModifiedSync().millisecondsSinceEpoch; // scoped_file_access: allow-private-io
    } catch (_) {}

    final isSuccess = item.success;
    final rawGenre = item.genre.trim();
    final List<String>? genres = rawGenre.isNotEmpty
        ? rawGenre
            .split(RegExp(r'[;,/、\\|]'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList()
        : null;
    return ScannedFileMetadata(
      path: originalPath,
      title: item.title.trim().isNotEmpty ? item.title.trim() : null,
      album: item.album.trim().isNotEmpty ? item.album.trim() : null,
      artist: item.artist.trim().isNotEmpty ? item.artist.trim() : null,
      duration: item.duration.inMilliseconds > 0 ? item.duration.inMilliseconds : null,
      trackNumber: item.track > 0 ? item.track : null,
      discNumber: item.discNumber > 0
          ? item.discNumber
          : parseDiscNumberFromPath(originalPath),
      discTotal: item.discTotal > 0 ? item.discTotal : null,
      hasArtwork: item.hasCover,
      artworkBytes: item.coverData,
      lastModifiedTime: lastModified,
      bitrate: item.bitrate > 0 ? item.bitrate * 1000 : null,
      sampleRate: item.sampleRate > 0 ? item.sampleRate : null,
      channels: item.channels > 0 ? item.channels : null,
      bitDepth: item.bitDepth,
      format: format,
      codec: codec,
      fileRating: item.rating > 0 ? item.rating.clamp(1, 5) : null,
      year: item.year > 0 ? item.year : null,
      genres: genres,
      error: isSuccess ? null : (item.error ?? 'Failed to read metadata'),
    );
  }

  static ScannedFileMetadata _scannedMetadataFromTagLibFile(
    String path,
    taglib.TagLibFile tagFile, {
    required bool getImage,
    int? lastModifiedTime,
  }) {
    final (format, codec) = resolveFormatAndCodec(
      path: path,
      rawFormat: tagFile.format,
    );
    final hasArtwork = tagFile.hasCover;
    final rawGenre = tagFile.genre.trim();
    final List<String>? genres = rawGenre.isNotEmpty
        ? rawGenre
            .split(RegExp(r'[;,/、\\|]'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList()
        : null;

    final (discNumber, discTotal) = _extractDiscInfo(tagFile, path);

    return ScannedFileMetadata(
      path: path,
      title: tagFile.title.trim().isNotEmpty ? tagFile.title.trim() : null,
      album: tagFile.album.trim().isNotEmpty ? tagFile.album.trim() : null,
      artist: tagFile.artist.trim().isNotEmpty ? tagFile.artist.trim() : null,
      albumArtist: _extractAlbumArtist(tagFile),
      duration: tagFile.duration.inMilliseconds > 0 ? tagFile.duration.inMilliseconds : null,
      trackNumber: tagFile.track > 0 ? tagFile.track : null,
      discNumber: discNumber,
      discTotal: discTotal,
      hasArtwork: hasArtwork,
      artworkBytes: getImage && hasArtwork ? tagFile.coverData : null,
      lastModifiedTime: lastModifiedTime,
      bitrate: tagFile.bitrate > 0 ? tagFile.bitrate * 1000 : null,
      sampleRate: tagFile.sampleRate > 0 ? tagFile.sampleRate : null,
      channels: tagFile.channels > 0 ? tagFile.channels : null,
      bitDepth: tagFile.bitDepth,
      format: format,
      codec: codec,
      fileRating: tagFile.rating > 0 ? tagFile.rating.clamp(1, 5) : null,
      year: tagFile.year > 0 ? tagFile.year : null,
      genres: genres,
      error: null,
    );
  }

  static Future<List<ScannedFileMetadata>> _readMetadataBatchIsolate(
    Map<String, dynamic> args,
  ) async {
    final paths = (args['paths'] as List).cast<String>();
    final getImage = args['getImage'] as bool? ?? false;
    final token = args['token'] as RootIsolateToken?;

    if (Platform.isAndroid && token != null) {
      BackgroundIsolateBinaryMessenger.ensureInitialized(token);
    }

    final results = <ScannedFileMetadata>[];
    for (final path in paths) {
      // Called inside readMetadataBatch's withReadAccessMany scope.
      final file = File(path); // scoped_file_access: allow-private-io
      try {
        if (!taglib.TagLibFile.isSupported) {
          _throwTagLibNotSupported();
        }
        try {
          if (file.existsSync() && file.lengthSync() == 0) {
            await Future<void>.delayed(const Duration(milliseconds: 50));
          }
        } catch (_) {}

        var tagFile = await taglib.TagLibFile.openAsync(path);
        if (tagFile == null) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          tagFile = await taglib.TagLibFile.openAsync(path);
        }
        if (tagFile == null) {
          throw Exception('Failed to open file via TagLib.');
        }
        try {
          final lastModified = _safeLastModifiedMillis(file);
          results.add(
            _scannedMetadataFromTagLibFile(
              path,
              tagFile,
              getImage: getImage,
              lastModifiedTime: lastModified,
            ),
          );
        } finally {
          tagFile.close();
        }
      } catch (e) {
        final lastModified = _safeLastModifiedMillis(file);
        results.add(
          ScannedFileMetadata(
            path: path,
            lastModifiedTime: lastModified,
            hasArtwork: false,
            error: e.toString(),
          ),
        );
      }
    }
    return results;
  }

  static int? _safeLastModifiedMillis(File file) {
    try {
      return file.lastModifiedSync().millisecondsSinceEpoch;
    } catch (_) {
      return null;
    }
  }

  /// Saves metadata to a single audio file.
  /// Returns true if successful, false if the format is not supported or an error occurred.
  static Future<bool> saveMetadataToFile(
    String filePath, {
    String? title,
    String? artist,
    String? album,
    int? trackNumber,
    List<String>? genres,
    String? o3ics,
    List<taglib.Picture>? pictures,
  }) async {
    if (!isMetadataWritable(filePath)) {
      return false;
    }

    try {
      final firstPictureBytes = (pictures?.isNotEmpty ?? false)
          ? pictures!.first.bytes
          : null;
      final success = await _writeSelectionMetadataToFile(
        filePath: filePath,
        metadata: SongMetadata(
          path: filePath,
          title: title ?? p.basenameWithoutExtension(filePath),
          album: album ?? 'Unknown Album',
          artist: artist ?? 'Unknown Artist',
          trackNumber: trackNumber,
          genres: genres,
        ),
        artworkBytes: firstPictureBytes,
        lyrics: o3ics,
        pictures: pictures
            ?.map(
              (picture) => TrackMetadataPicture(
                bytes: picture.bytes,
                mimeType: picture.mimeType,
                pictureType: picture.pictureType,
              ),
            )
            .toList(),
      );
      return success;
    } catch (e) {
      debugPrint('Error saving metadata to $filePath: $e');
      return false;
    }
  }

  /// Saves metadata for multiple songs.
  /// Returns a result indicating success count, unsupported count, and errors.
  static Future<SaveMetadataResult> saveMetadataToMultipleFiles(
    List<SongMetadata> songs, {
    List<String>? o3icsList,
    List<Uint8List?>? artworkBytesList,
  }) async {
    int savedCount = 0;
    int unsupportedCount = 0;
    final unsupportedFiles = <String>[];

    for (int i = 0; i < songs.length; i++) {
      final song = songs[i];
      final o3ics = o3icsList != null && i < o3icsList.length
          ? o3icsList[i]
          : null;
      final artworkBytes =
          artworkBytesList != null && i < artworkBytesList.length
          ? artworkBytesList[i]
          : null;

      List<taglib.Picture>? pictures;
      if (artworkBytes != null) {
        pictures = [
          taglib.Picture(
            bytes: artworkBytes,
            mimeType: 'image/jpeg',
            pictureType: 'Front Cover',
          ),
        ];
      }

      final success = await saveMetadataToFile(
        song.path,
        title: song.title,
        artist: song.artist,
        album: song.album,
        trackNumber: song.trackNumber,
        genres: song.genres,
        o3ics: o3ics,
        pictures: pictures,
      );

      if (success) {
        savedCount++;
      } else {
        if (isMetadataWritable(song.path)) {
          debugPrint('Failed to save metadata to ${song.path}');
        } else {
          unsupportedCount++;
          unsupportedFiles.add(song.path);
        }
      }
    }

    return SaveMetadataResult(
      success: unsupportedCount == 0,
      unsupportedCount: unsupportedCount,
      savedCount: savedCount,
      unsupportedFiles: unsupportedFiles,
    );
  }

  /// Writes lyrics to a single audio file, preserving existing metadata and artwork.
  static Future<bool> saveLyricsToFile(String filePath, String lyricsText) async {
    lastWriteError = null;
    if (!isMetadataWritable(filePath)) {
      lastWriteError = 'File format is not supported for writing metadata';
      debugPrint('[MetadataHelper] $lastWriteError');
      return false;
    }
    if (!await canAccessAudioFile(filePath)) {
      lastWriteError = 'Cannot access file: no media permission or SAF authorization for $filePath';
      debugPrint('[MetadataHelper] $lastWriteError');
      return false;
    }

    try {
      final db = MetadataDatabase();
      var metadata = await db.getSongMetadata(filePath);
      metadata ??= await readMetadataFromFile(filePath);

      metadata ??= SongMetadata(
        path: filePath,
        title: p.basenameWithoutExtension(filePath),
        album: 'Unknown Album',
        artist: 'Unknown Artist',
      );

      Uint8List? artworkBytes;
      if (metadata.artworkPath != null && metadata.artworkPath!.isNotEmpty) {
        if (await ScopedFileAccess.fileExists(metadata.artworkPath!)) {
          artworkBytes = await ScopedFileAccess.readBytes(metadata.artworkPath!);
        }
      }

      artworkBytes ??= await decodeEmbeddedArtwork(filePath);

      final success = await _writeSelectionMetadataToFile(
        filePath: filePath,
        metadata: metadata,
        artworkBytes: artworkBytes,
        lyrics: lyricsText,
      );

      if (success) {
        final stat = await ScopedFileAccess.stat(filePath);
        final mtime =
            stat?.lastModified?.millisecondsSinceEpoch ??
            DateTime.now().millisecondsSinceEpoch;
        var updated = metadata.copyWith(
          lastModifiedTime: mtime,
          createdAt: mtime,
          isAppModified: false,
        );
        await db.insertOrUpdateSong(updated);
      }

      return success;
    } catch (e) {
      debugPrint('Error saving lyrics to file $filePath: $e');
      lastWriteError = e.toString();
      return false;
    }
  }

  /// Writes lyrics to an external .lrc file in the same directory as the song.
  /// Delegates platform-specific scoping and Android SAF writing to [ScopedFileAccess].
  static Future<bool> saveLyricsToExternalLrc(String songPath, String lyricsText) async {
    lastWriteError = null;

    final directory = p.dirname(songPath);
    final baseName = p.basenameWithoutExtension(songPath);
    final lrcFilePath = p.join(directory, '$baseName.lrc');

    try {
      await ScopedFileAccess.writeString(lrcFilePath, lyricsText);
      return true;
    } catch (e) {
      debugPrint('[MetadataHelper] Failed to save external LRC: $e');
      lastWriteError = e.toString();
      return false;
    }
  }
}

class TagLibMetadata {
  final String? title;
  final String? album;
  final String? artist;
  final String? albumArtist;
  final Duration? duration;
  final int? trackNumber;
  final int? discNumber;
  final int? discTotal;
  final bool hasArtwork;
  final List<taglib.Picture> pictures;
  final int? bitrate;
  final int? sampleRate;
  final int? channels;
  final int? bitDepth;
  final String? format;
  final String? codec;
  final int? rating;
  final int? year;
  final List<String>? genres;
  final ReplayGainParseResult? replayGain;

  TagLibMetadata({
    this.title,
    this.album,
    this.artist,
    this.albumArtist,
    this.duration,
    this.trackNumber,
    this.discNumber,
    this.discTotal,
    required this.hasArtwork,
    required this.pictures,
    this.bitrate,
    this.sampleRate,
    this.channels,
    this.bitDepth,
    this.format,
    this.codec,
    this.rating,
    this.year,
    this.genres,
    this.replayGain,
  });
}

/// Strongly-typed metadata representation produced during batch or isolated scanning.
class ScannedFileMetadata {
  final String path;
  final String? title;
  final String? album;
  final String? artist;
  final String? albumArtist;
  final int? duration;
  final int? trackNumber;
  final int? discNumber;
  final int? discTotal;
  final int? year;
  final List<String>? genres;
  final bool hasArtwork;
  final Uint8List? artworkBytes;
  final int? lastModifiedTime;
  final int? bitrate;
  final int? sampleRate;
  final int? channels;
  final int? bitDepth;
  final String? format;
  final String? codec;
  final int? fileRating;
  final String? error;

  const ScannedFileMetadata({
    required this.path,
    this.title,
    this.album,
    this.artist,
    this.albumArtist,
    this.duration,
    this.trackNumber,
    this.discNumber,
    this.discTotal,
    this.year,
    this.genres,
    this.hasArtwork = false,
    this.artworkBytes,
    this.lastModifiedTime,
    this.bitrate,
    this.sampleRate,
    this.channels,
    this.bitDepth,
    this.format,
    this.codec,
    this.fileRating,
    this.error,
  });

  bool get hasError => error != null;
  bool get isSuccess => error == null;

  Map<String, dynamic> toMap() => {
    'path': path,
    'title': title,
    'album': album,
    'artist': artist,
    'albumArtist': albumArtist,
    'duration': duration,
    'trackNumber': trackNumber,
    'discNumber': discNumber,
    'discTotal': discTotal,
    'year': year,
    'genres': genres,
    'hasArtwork': hasArtwork,
    'artworkBytes': artworkBytes,
    'lastModifiedTime': lastModifiedTime,
    'bitrate': bitrate,
    'sampleRate': sampleRate,
    'channels': channels,
    'bitDepth': bitDepth,
    'format': format,
    'codec': codec,
    'fileRating': fileRating,
    'error': error,
  };

  factory ScannedFileMetadata.fromMap(Map<String, dynamic> map) =>
      ScannedFileMetadata(
        path: map['path'] as String? ?? '',
        title: map['title'] as String?,
        album: map['album'] as String?,
        artist: map['artist'] as String?,
        albumArtist: map['albumArtist'] as String?,
        duration: map['duration'] as int?,
        trackNumber: map['trackNumber'] as int?,
        discNumber: map['discNumber'] as int?,
        discTotal: map['discTotal'] as int?,
        year: map['year'] as int?,
        genres: (map['genres'] as List?)?.map((e) => e.toString()).toList(),
        hasArtwork: (map['hasArtwork'] as bool?) ?? false,
        artworkBytes: map['artworkBytes'] as Uint8List?,
        lastModifiedTime: map['lastModifiedTime'] as int?,
        bitrate: map['bitrate'] as int?,
        sampleRate: map['sampleRate'] as int?,
        channels: map['channels'] as int?,
        bitDepth: map['bitDepth'] as int?,
        format: map['format'] as String?,
        codec: map['codec'] as String?,
        fileRating: map['fileRating'] as int?,
        error: map['error'] as String?,
      );
}


