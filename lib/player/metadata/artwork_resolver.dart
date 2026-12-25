import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:audio_core/audio_core.dart';
import 'package:flutter/foundation.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/metadata/thumbnail_scheduler.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/player/remote/remote_server_storage.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';

/// 统一解析返回的原始封面数据
class RawArtwork {
  final Uint8List? bytes;
  final String? filePath;
  final String? remoteUrl;

  const RawArtwork({
    this.bytes,
    this.filePath,
    this.remoteUrl,
  });

  bool get isEmpty =>
      (bytes == null || bytes!.isEmpty) &&
      (filePath == null || filePath!.isEmpty) &&
      (remoteUrl == null || remoteUrl!.isEmpty);

  bool get isNotEmpty => !isEmpty;
}

/// 统一的封面解析器
/// 负责缩略图与播放页轮播图的封面查找与缓存生成
class ArtworkResolver {
  static final LinkedHashMap<String, String> _thumbnailCache =
      LinkedHashMap<String, String>();
  static final LinkedHashMap<String, String> _remoteUrlCache =
      LinkedHashMap<String, String>();
  static final Set<String> _verifiedPaths = <String>{};

  /// 缩略图解析的全局并发闸门（同一首歌的并发请求会被合并）。
  static final _ThumbnailGate _thumbnailGate = _ThumbnailGate();

  /// 负缓存：明确解析不到封面的歌曲，短期内不再重复走整条重链路。
  ///
  /// 没有这一层时，「没有内嵌封面也没有目录封面」的专辑每次被列表回收后
  /// 重新构建都会再查一次库、再起一个 isolate 解析音频标签，然后照样返回 null。
  static final LinkedHashMap<String, _NegativeArtworkEntry> _negativeCache =
      LinkedHashMap<String, _NegativeArtworkEntry>();

  static const Duration _negativeTtl = Duration(minutes: 5);
  static const int _negativeCacheLimit = 4000;

  static void _cacheThumbnail(String path, String thumbPath) {
    _verifiedPaths.add(thumbPath);
    if (_verifiedPaths.length > 2000) {
      _verifiedPaths.clear();
    }
    _thumbnailCache[path] = thumbPath;
    if (_thumbnailCache.length > 1000) {
      _thumbnailCache.remove(_thumbnailCache.keys.first);
    }
  }

  /// 检查某首曲目当前是否命中负缓存（已确认无封面）。
  static bool isNegativeCached(
    String path, {
    String? thumbnailPath,
    String? artworkPath,
  }) {
    if (RemoteMediaResolver.isRemoteUri(path)) return false;
    final resolvedSongPath = ScannerPathUtils.resolveIosSandboxPath(path);
    final signature = '${thumbnailPath ?? ''}|${artworkPath ?? ''}';
    return _isNegativeCached(resolvedSongPath, signature);
  }

  /// 标记某个缩略图路径解码/读取失败，清除其缓存并加入负缓存，防止重复拉取损坏的图片。
  static void markThumbnailFailed(String path, String failedThumbPath) {
    final resolvedSongPath = ScannerPathUtils.resolveIosSandboxPath(path);
    final resolvedThumb =
        ScannerPathUtils.resolveIosSandboxPath(failedThumbPath);
    _verifiedPaths.remove(resolvedThumb);
    _thumbnailCache.remove(resolvedSongPath);
    final signature = '$failedThumbPath|';
    _recordNegative(resolvedSongPath, signature);
  }

  /// 清除指定曲目的缩略图内存缓存与负缓存（用于底层封面重新生成后的失效）。
  static void invalidateCacheForPath(String path) {
    final resolvedSongPath = ScannerPathUtils.resolveIosSandboxPath(path);
    final cachedThumb = _thumbnailCache.remove(resolvedSongPath);
    if (cachedThumb != null) {
      _verifiedPaths.remove(cachedThumb);
    }
    _negativeCache.remove(resolvedSongPath);
  }

  /// 记录已生成的缩略图路径并清理负缓存，供后台队列或扫描器回填使用。
  static void recordCachedThumbnail(String path, String thumbPath) {
    final resolvedSongPath = ScannerPathUtils.resolveIosSandboxPath(path);
    _negativeCache.remove(resolvedSongPath);
    final resolvedThumb = ScannerPathUtils.resolveIosSandboxPath(thumbPath);
    if (resolvedThumb.isNotEmpty) {
      _cacheThumbnail(resolvedSongPath, resolvedThumb);
    }
  }

  static Future<RemoteMediaResolver?> _getDefaultRemoteResolver() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storage = RemoteServerStorage(prefs: prefs);
      return RemoteMediaResolver(storage: storage);
    } catch (_) {
      return null;
    }
  }

  /// 统一的原始封面查找逻辑（真值来源）：
  /// 1. 已有本地大图路径 (artworkPath) 且文件存在
  /// 2. 音频文件内嵌封面 (MetadataHelper.decodeEmbeddedArtwork)
  /// 3. 同级目录封面 (MetadataHelper.findDirectoryCover)
  /// 4. 远程曲目封面 (RemoteMediaResolver.getArtworkBytes / getArtworkUrlFromUri)
  /// 5. Android 系统媒体库 (MetadataHelper.safeQueryArtwork)
  static Future<RawArtwork?> findRawArtwork({
    required String path,
    int? id,
    String? artworkPath,
    AudioCoreController? audioController,
    RemoteMediaResolver? remoteResolver,
    bool readBytesForFile = false,
  }) async {
    final lookup = await _findRawArtworkInternal(
      path: path,
      id: id,
      artworkPath: artworkPath,
      audioController: audioController,
      remoteResolver: remoteResolver,
      readBytesForFile: readBytesForFile,
    );
    return lookup.artwork;
  }

  static Future<_RawArtworkLookup> _findRawArtworkInternal({
    required String path,
    int? id,
    String? artworkPath,
    AudioCoreController? audioController,
    RemoteMediaResolver? remoteResolver,
    bool readBytesForFile = false,
  }) async {
    final resolvedSongPath = ScannerPathUtils.resolveIosSandboxPath(path);
    var hadTransientError = false;

    // 1. 已有本地大图路径 (artworkPath)
    if (artworkPath != null && artworkPath.isNotEmpty) {
      final resolvedArtPath =
          ScannerPathUtils.resolveIosSandboxPath(artworkPath);
      if (await ScopedFileAccess.fileExists(resolvedArtPath)) {
        Uint8List? fileBytes;
        if (readBytesForFile) {
          try {
            fileBytes = await ScopedFileAccess.readBytes(resolvedArtPath);
          } catch (_) {}
        }
        return _RawArtworkLookup(
          artwork: RawArtwork(filePath: resolvedArtPath, bytes: fileBytes),
        );
      }
    }

    final isRemote = RemoteMediaResolver.isRemoteUri(path);

    if (!isRemote) {
      if (path.startsWith('ipod-library://')) {
        if (Platform.isIOS) {
          final persistentId =
              Uri.tryParse(path)?.queryParameters['id']?.trim() ??
              (id != null && id > 0 ? id.toString() : null);
          if (persistentId != null && persistentId.isNotEmpty) {
            try {
              final controller = audioController ?? AudioCoreController();
              final iosBytes = await controller.extractIosMediaArtwork(
                persistentId,
                assetUri: path,
                maxSize: 0,
              );
              if (iosBytes != null && iosBytes.isNotEmpty) {
                return _RawArtworkLookup(
                  artwork: RawArtwork(bytes: iosBytes),
                );
              }
            } catch (e) {
              debugPrint('[ArtworkResolver] Error extracting iOS artwork: $e');
            }
          }
        }
        return const _RawArtworkLookup();
      }

      // 2. 音频内嵌封面 (decodeEmbeddedArtworkResult)
      try {
        final canAccess =
            await MetadataHelper.canAccessAudioFile(resolvedSongPath);
        if (canAccess) {
          final embeddedResult = await ScopedFileAccess.withNativeTarget(
            resolvedSongPath,
            (nativeTarget) =>
                MetadataHelper.decodeEmbeddedArtworkResult(nativeTarget.target),
          );
          if (embeddedResult.bytes != null &&
              embeddedResult.bytes!.isNotEmpty) {
            return _RawArtworkLookup(
              artwork: RawArtwork(bytes: embeddedResult.bytes),
            );
          }
          hadTransientError = hadTransientError || embeddedResult.hadError;
        }
      } catch (e) {
        hadTransientError = true;
        debugPrint('[ArtworkResolver] Error decoding embedded artwork: $e');
      }

      // 3. 文件夹封面 (findDirectoryCoverAsync，如 cover.jpg / folder.jpg)
      try {
        final dirCoverPath =
            await MetadataHelper.findDirectoryCoverAsync(resolvedSongPath);
        if (dirCoverPath != null) {
          Uint8List? fileBytes;
          if (readBytesForFile) {
            try {
              fileBytes = await ScopedFileAccess.readBytes(dirCoverPath);
            } catch (_) {}
          }
          return _RawArtworkLookup(
            artwork: RawArtwork(filePath: dirCoverPath, bytes: fileBytes),
          );
        }
      } catch (e) {
        debugPrint('[ArtworkResolver] Error finding directory cover: $e');
      }

      // 4. Android 系统媒体库 (safeQueryArtwork)
      if (Platform.isAndroid && id != null) {
        try {
          final hasPermission =
              await MetadataHelper.hasAndroidAudioPermission();
          if (hasPermission) {
            final queryBytes = await MetadataHelper.safeQueryArtwork(
              id,
              size: 800,
              hasPermission: hasPermission,
            );
            if (queryBytes != null && queryBytes.isNotEmpty) {
              return _RawArtworkLookup(
                artwork: RawArtwork(bytes: queryBytes),
              );
            }
          }
        } catch (e) {
          debugPrint('[ArtworkResolver] Error querying system artwork: $e');
        }
      }
    } else {
      // 远程曲目解析
      try {
        remoteResolver ??= await _getDefaultRemoteResolver();
        if (remoteResolver != null) {
          final remoteBytes = await remoteResolver.getArtworkBytes(
            path,
            coverArtId: artworkPath,
            size: 800,
          );
          if (remoteBytes != null && remoteBytes.isNotEmpty) {
            return _RawArtworkLookup(
              artwork: RawArtwork(bytes: remoteBytes),
            );
          }

          final remoteUrl = await remoteResolver.getArtworkUrlFromUri(
            path,
            coverArtId: artworkPath,
            size: 800,
          );
          if (remoteUrl != null && remoteUrl.isNotEmpty) {
            return _RawArtworkLookup(
              artwork: RawArtwork(remoteUrl: remoteUrl),
            );
          }
        }
      } catch (e) {
        debugPrint('[ArtworkResolver] Error resolving remote artwork: $e');
      }

      // 尝试流缓存内嵌封面
      try {
        final info = RemoteMediaResolver.parseUri(path);
        if (info != null && audioController != null) {
          final rawKey = '${info.serverId}:${info.trackIdOrPath}';
          final decodedKey =
              '${info.serverId}:${Uri.decodeFull(info.trackIdOrPath)}';
          final encodedKey =
              '${info.serverId}:${Uri.encodeFull(info.trackIdOrPath)}';
          for (final key in {rawKey, decodedKey, encodedKey}) {
            final cacheFile =
                await audioController.streamCacheManager.getCacheFile(key);
            if (await cacheFile.exists() && (await cacheFile.length()) > 0) {
              final embeddedBytes =
                  await MetadataHelper.decodeEmbeddedArtwork(cacheFile.path);
              if (embeddedBytes != null && embeddedBytes.isNotEmpty) {
                return _RawArtworkLookup(
                  artwork: RawArtwork(bytes: embeddedBytes),
                );
              }
            }
          }
        }
      } catch (_) {}
    }

    return _RawArtworkLookup(hadTransientError: hadTransientError);
  }

  /// 缩略图组件专用的封面解析流程（带并发闸门与负缓存）：
  /// 1. 内存缓存命中 / 传入的 thumbnailPath 有效时直接返回（微秒级，不进闸门）；
  /// 2. 命中负缓存直接返回 null，不再查库、不再起 isolate 解析音频标签；
  /// 3. 剩下的重活经 [_thumbnailGate] 排队执行：同一首歌的并发请求合并成一次，
  ///    并发名额由 [ThumbnailScheduler] 与扫描侧共用（本地
  ///    `clamp(cores ~/ 2, 2, 4)`，远程固定 2）；
  /// 4. 没缓存则按照统一逻辑 (findRawArtwork) 查找封面，
  ///    从原图生成缩略图缓存并保存，通知回调后展示。
  @visibleForTesting
  static Future<String?> Function(String path)? debugResolveForThumbnailOverride;

  static Future<String?> resolveForThumbnail({
    required String path,
    int? id,
    String? thumbnailPath,
    String? artworkPath,
    RemoteMediaResolver? remoteResolver,
    void Function(String generatedPath)? onThumbnailGenerated,
    double Function()? priorityResolver,
    ThumbnailCancellationToken? cancelToken,
  }) {
    if (debugResolveForThumbnailOverride != null) {
      return debugResolveForThumbnailOverride!(path);
    }
    if (cancelToken?.isCancelled ?? false) {
      return Future<String?>.value();
    }
    final resolvedSongPath = ScannerPathUtils.resolveIosSandboxPath(path);

    // 快速路径必须留在闸门外：这两步是微秒级同步操作，一旦进队列就会被
    // 队首的重任务拖住，已经缓存过的封面反而变慢。
    final cachedThumb = _tryCachedThumbnail(resolvedSongPath, thumbnailPath);
    if (cachedThumb != null) return Future<String?>.value(cachedThumb);

    // 远程曲目的封面依赖网络，拿不到不等于「这首歌没有封面」，
    // 因此不做负缓存，否则网络恢复后仍会空白一整个 TTL。
    final useNegativeCache = !RemoteMediaResolver.isRemoteUri(path);
    final signature = '${thumbnailPath ?? ''}|${artworkPath ?? ''}';

    if (useNegativeCache && _isNegativeCached(resolvedSongPath, signature)) {
      return Future<String?>.value();
    }

    final isRemote = RemoteMediaResolver.isRemoteUri(path);
    return _thumbnailGate.run(
      '$resolvedSongPath|$signature',
      remote: isRemote,
      priorityResolver: priorityResolver,
      cancelToken: cancelToken,
      task: () async {
        final result = await _resolveThumbnailSlow(
          path: path,
          id: id,
          thumbnailPath: thumbnailPath,
          artworkPath: artworkPath,
          remoteResolver: remoteResolver,
          onThumbnailGenerated: onThumbnailGenerated,
        );
        if (!useNegativeCache) return result.path;
        if (result.path == null || result.path!.isEmpty) {
          if (!result.hadTransientError) {
            _recordNegative(resolvedSongPath, signature);
          }
        } else {
          _negativeCache.remove(resolvedSongPath);
        }
        return result.path;
      },
    );
  }

  /// 同步取「本次会话里已经解析好」的缩略图路径。
  ///
  /// [resolveForThumbnail] 即使命中内存缓存，结果也要隔一个微任务才回到调用方；
  /// 而列表条目被整体重建时（换档收尾、右键唤出菜单触发的重建、行回收复用），
  /// 新挂载的 State 在首帧拿不到任何图片源，只能先画一帧空白再淡入 —— 观感就是
  /// 「封面闪一下」。本地封面因为 `thumbnailPath` 现成看不出来，只有远程曲目
  /// （封面要解析、现生成缩略图）和「无封面落定默认图标」这两类会露出来。
  ///
  /// 有状态组件在初始化时用这个入口同步探一次：命中就当作首帧图片源，
  /// 不再进入待解析分支；没命中照常走异步链路。
  static String? peekCachedThumbnail({
    required String path,
    String? thumbnailPath,
  }) {
    return _tryCachedThumbnail(
      ScannerPathUtils.resolveIosSandboxPath(path),
      thumbnailPath,
    );
  }

  /// 同步快速路径：缩略图内存缓存命中，或传入的 thumbnailPath 文件确实存在。
  static String? _tryCachedThumbnail(
    String resolvedSongPath,
    String? thumbnailPath,
  ) {
    // 1. 检查内存缓存
    if (_thumbnailCache.containsKey(resolvedSongPath)) {
      final cached = _thumbnailCache[resolvedSongPath]!;
      if (_verifiedPaths.contains(cached) || File(cached).existsSync()) { // scoped_file_access: allow-private-io
        _verifiedPaths.add(cached);
        return cached;
      } else {
        _thumbnailCache.remove(resolvedSongPath);
      }
    }

    // 2. 检查传入的 thumbnailPath 是否有效存在
    if (thumbnailPath != null && thumbnailPath.isNotEmpty) {
      final resolvedThumb =
          ScannerPathUtils.resolveIosSandboxPath(thumbnailPath);
      if (_verifiedPaths.contains(resolvedThumb) ||
          File(resolvedThumb).existsSync()) { // scoped_file_access: allow-private-io
        _cacheThumbnail(resolvedSongPath, resolvedThumb);
        return resolvedThumb;
      }
    }
    return null;
  }

  static bool _isNegativeCached(String songPath, String signature) {
    final entry = _negativeCache[songPath];
    if (entry == null) return false;
    if (entry.signature != signature) {
      // 封面来源信息变了（例如扫描补上了 artworkPath），重新解析。
      _negativeCache.remove(songPath);
      return false;
    }
    if (DateTime.now().isAfter(entry.expiresAt)) {
      _negativeCache.remove(songPath);
      return false;
    }
    return true;
  }

  static void _recordNegative(String songPath, String signature) {
    _negativeCache.remove(songPath);
    _negativeCache[songPath] = _NegativeArtworkEntry(
      signature: signature,
      expiresAt: DateTime.now().add(_negativeTtl),
    );
    if (_negativeCache.length > _negativeCacheLimit) {
      _negativeCache.remove(_negativeCache.keys.first);
    }
  }

  /// 重活部分：查库 → [_findRawArtworkInternal] → 生成并落盘缩略图。
  static Future<({String? path, bool hadTransientError})> _resolveThumbnailSlow({
    required String path,
    int? id,
    String? thumbnailPath,
    String? artworkPath,
    RemoteMediaResolver? remoteResolver,
    void Function(String generatedPath)? onThumbnailGenerated,
  }) async {
    final resolvedSongPath = ScannerPathUtils.resolveIosSandboxPath(path);

    // 3. 检查数据库已存在的 thumbnailPath 记录
    try {
      final db = MetadataDatabase();
      final songMeta = await db.getSongMetadata(path);
      final dbThumb = songMeta?.thumbnailPath;
      if (dbThumb != null && dbThumb.isNotEmpty) {
        final resolvedDbThumb =
            ScannerPathUtils.resolveIosSandboxPath(dbThumb);
        if (_verifiedPaths.contains(resolvedDbThumb) ||
            File(resolvedDbThumb).existsSync()) { // scoped_file_access: allow-private-io
          _cacheThumbnail(resolvedSongPath, resolvedDbThumb);
          return (path: resolvedDbThumb, hadTransientError: false);
        }
      }
    } catch (_) {}

    // 检查远程 URL 缓存
    final remoteCacheKey = '${path}_${artworkPath ?? ''}';
    if (_remoteUrlCache.containsKey(remoteCacheKey)) {
      return (path: _remoteUrlCache[remoteCacheKey], hadTransientError: false);
    }

    // 4. 没缓存：按照统一逻辑查找原图封面
    final lookup = await _findRawArtworkInternal(
      path: path,
      id: id,
      artworkPath: artworkPath,
      remoteResolver: remoteResolver,
      readBytesForFile: true,
    );
    final raw = lookup.artwork;

    if (raw == null || raw.isEmpty) {
      return (path: null, hadTransientError: lookup.hadTransientError);
    }

    // 5. 如果原图是远程 URL，记录并返回
    if (raw.remoteUrl != null &&
        (raw.bytes == null || raw.bytes!.isEmpty) &&
        (raw.filePath == null || raw.filePath!.isEmpty)) {
      _remoteUrlCache[remoteCacheKey] = raw.remoteUrl!;
      if (_remoteUrlCache.length > 500) {
        _remoteUrlCache.remove(_remoteUrlCache.keys.first);
      }
      return (path: raw.remoteUrl, hadTransientError: false);
    }

    // 6. 从原图生成缩略图缓存并存储
    Uint8List? sourceBytes = raw.bytes;
    if ((sourceBytes == null || sourceBytes.isEmpty) && raw.filePath != null) {
      try {
        if (await ScopedFileAccess.fileExists(raw.filePath!)) {
          sourceBytes = await ScopedFileAccess.readBytes(raw.filePath!);
        }
      } catch (_) {}
    }

    if (sourceBytes != null && sourceBytes.isNotEmpty) {
      try {
        final artworkInfo = await MetadataHelper.saveArtworkAndThumbnail(
          path,
          sourceBytes,
          saveLarge: false,
        );
        final newThumbPath = artworkInfo?['thumbnailPath'] as String?;
        if (newThumbPath != null && newThumbPath.isNotEmpty) {
          _cacheThumbnail(resolvedSongPath, newThumbPath);
          onThumbnailGenerated?.call(newThumbPath);
          return (path: newThumbPath, hadTransientError: false);
        }
      } catch (e) {
        debugPrint('[ArtworkResolver] Error generating thumbnail cache: $e');
      }
    }

    // 兜底：若生成缩略图失败，有原图路径则退回使用原图路径
    if (raw.filePath != null && await ScopedFileAccess.fileExists(raw.filePath!)) {
      return (path: raw.filePath, hadTransientError: false);
    }

    return (path: null, hadTransientError: lookup.hadTransientError);
  }

  @visibleForTesting
  static Future<RawArtwork?> Function(String path)? debugResolveForCarouselOverride;

  /// 播放页封面轮播图专用的解析流程：
  /// 1. 按照统一逻辑 (findRawArtwork) 查找封面并直接提供原图（包括 bytes、filePath 或 remoteUrl）；
  /// 2. 若未找到原图，回退读取已有缩略图兜底展示。
  static Future<RawArtwork?> resolveForCarousel({
    required String path,
    int? id,
    String? artworkPath,
    String? thumbnailPath,
    AudioCoreController? audioController,
    RemoteMediaResolver? remoteResolver,
  }) async {
    final override = debugResolveForCarouselOverride;
    if (override != null) {
      return override(path);
    }
    // 1. 按照统一逻辑查找原图，并读出 bytes 以供轮播图与背景模糊取色使用
    final raw = await findRawArtwork(
      path: path,
      id: id,
      artworkPath: artworkPath,
      audioController: audioController,
      remoteResolver: remoteResolver,
      readBytesForFile: true,
    );

    if (raw != null && raw.isNotEmpty) {
      return raw;
    }

    // 2. 原图未找到，回退读取已有缩略图兜底展示
    if (thumbnailPath != null && thumbnailPath.isNotEmpty) {
      final resolvedThumb =
          ScannerPathUtils.resolveIosSandboxPath(thumbnailPath);
      final thumbFile = File(resolvedThumb); // scoped_file_access: allow-private-io
      if (thumbFile.existsSync()) {
        try {
          final bytes = await thumbFile.readAsBytes();
          return RawArtwork(bytes: bytes, filePath: resolvedThumb);
        } catch (_) {
          return RawArtwork(filePath: resolvedThumb);
        }
      }
    }

    try {
      final db = MetadataDatabase();
      final songMeta = await db.getSongMetadata(path);
      final dbThumb = songMeta?.thumbnailPath;
      if (dbThumb != null && dbThumb.isNotEmpty) {
        final resolvedDbThumb =
            ScannerPathUtils.resolveIosSandboxPath(dbThumb);
        final thumbFile = File(resolvedDbThumb); // scoped_file_access: allow-private-io
        if (thumbFile.existsSync()) {
          try {
            final bytes = await thumbFile.readAsBytes();
            return RawArtwork(bytes: bytes, filePath: resolvedDbThumb);
          } catch (_) {
            return RawArtwork(filePath: resolvedDbThumb);
          }
        }
      }
    } catch (_) {}

    return null;
  }
}

class _RawArtworkLookup {
  const _RawArtworkLookup({
    this.artwork,
    this.hadTransientError = false,
  });

  final RawArtwork? artwork;
  final bool hadTransientError;
}

/// 负缓存条目：记录当时用来解析的封面来源签名，签名不一致就视为过期。
class _NegativeArtworkEntry {
  const _NegativeArtworkEntry({
    required this.signature,
    required this.expiresAt,
  });

  final String signature;
  final DateTime expiresAt;
}

/// 缩略图解析的全局并发闸门。
///
/// 列表滚动时一屏可能同时构建几十张封面，每一张都会走「查库 + 起 isolate
/// 解析音频标签 + 必要时生成缩略图并写库」这条重链路。没有闸门时它们会全部
/// 并发发起，滚动直接掉帧。扫描侧（ScannerMetadataStore）本来就限到 2 并发，
/// 这里给 UI 侧补上同样的约束，并把同一首歌的并发请求合并成一次。
/// 浏览侧的缩略图解析闸门。
///
/// 名额来自 [ThumbnailScheduler]，与扫描侧共用同一组槽位 —— 这样「扫描中浏览
/// 专辑页」不会再叠成 5 路并发。类内只保留**按路径+签名合并同一请求**的单飞逻辑，
/// 保证同一张卡被多处同时渲染时不会起两个 isolate。
class _ThumbnailGateCaller {
  _ThumbnailGateCaller({
    required this.completer,
    this.priorityResolver,
    this.cancelToken,
  });

  final Completer<String?> completer;
  final double Function()? priorityResolver;
  final ThumbnailCancellationToken? cancelToken;
  ThumbnailCancelCallback? cancelListener;
}

class _InFlightThumbnailJob {
  _InFlightThumbnailJob({required this.key});

  final String key;
  final List<_ThumbnailGateCaller> callers = <_ThumbnailGateCaller>[];
  final ThumbnailCancellationToken jobToken = ThumbnailCancellationToken();
  bool finished = false;

  double resolveHighestPriority() {
    var best = double.infinity;
    for (final caller in callers) {
      if (caller.completer.isCompleted ||
          (caller.cancelToken?.isCancelled ?? false)) {
        continue;
      }
      final p = caller.priorityResolver?.call() ??
          ThumbnailScheduler.defaultPriority;
      if (p < best) {
        best = p;
      }
    }
    return best.isFinite ? best : ThumbnailScheduler.defaultPriority;
  }
}

class _ThumbnailGate {
  final Map<String, _InFlightThumbnailJob> _inFlight =
      <String, _InFlightThumbnailJob>{};

  Future<String?> run(
    String key, {
    required bool remote,
    required Future<String?> Function() task,
    double Function()? priorityResolver,
    ThumbnailCancellationToken? cancelToken,
  }) {
    if (cancelToken?.isCancelled ?? false) {
      return Future<String?>.value();
    }

    var job = _inFlight[key];
    final isNew = job == null;
    if (job == null) {
      job = _InFlightThumbnailJob(key: key);
      _inFlight[key] = job;
    }

    final completer = Completer<String?>();
    final caller = _ThumbnailGateCaller(
      completer: completer,
      priorityResolver: priorityResolver,
      cancelToken: cancelToken,
    );
    job.callers.add(caller);

    if (cancelToken != null) {
      final activeJob = job;
      void listener() {
        if (activeJob.finished) return;
        activeJob.callers.remove(caller);
        if (!caller.completer.isCompleted) {
          caller.completer.complete(null);
        }
        if (activeJob.callers.isEmpty) {
          activeJob.jobToken.cancel();
        }
      }
      caller.cancelListener = listener;
      cancelToken.addListener(listener);
    }

    if (isNew) {
      unawaited(_execute(job, remote, task));
    }
    return completer.future;
  }

  Future<void> _execute(
    _InFlightThumbnailJob job,
    bool remote,
    Future<String?> Function() task,
  ) async {
    try {
      final result = await ThumbnailScheduler.instance.run(
        remote: remote,
        task: task,
        priorityResolver: job.resolveHighestPriority,
        cancelToken: job.jobToken,
      );
      job.finished = true;
      for (final caller in List<_ThumbnailGateCaller>.of(job.callers)) {
        _detachCallerListener(caller);
        if (!caller.completer.isCompleted) {
          caller.completer.complete(result);
        }
      }
    } on ThumbnailCancelledException {
      job.finished = true;
      for (final caller in List<_ThumbnailGateCaller>.of(job.callers)) {
        _detachCallerListener(caller);
        if (!caller.completer.isCompleted) {
          caller.completer.complete(null);
        }
      }
    } catch (error, stackTrace) {
      job.finished = true;
      for (final caller in List<_ThumbnailGateCaller>.of(job.callers)) {
        _detachCallerListener(caller);
        if (!caller.completer.isCompleted) {
          caller.completer.completeError(error, stackTrace);
        }
      }
    } finally {
      job.finished = true;
      job.callers.clear();
      if (identical(_inFlight[job.key], job)) {
        _inFlight.remove(job.key);
      }
    }
  }

  void _detachCallerListener(_ThumbnailGateCaller caller) {
    final listener = caller.cancelListener;
    if (listener != null && caller.cancelToken != null) {
      caller.cancelToken!.removeListener(listener);
      caller.cancelListener = null;
    }
  }
}
