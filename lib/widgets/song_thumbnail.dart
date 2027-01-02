import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/player/remote/remote_service_providers.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/artwork_resolver.dart';
import 'package:vynody/player/metadata/thumbnail_scheduler.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/models/album_summary.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'artwork_fade.dart';
import 'artwork_reveal_scope.dart';
import 'default_cover_art.dart';

/// 网格条目封面解码尺寸的**兜底值**（dp）。
///
/// 条目侧的真实取值为 `zoomItemThumbnailSizeFor(metrics)`（见
/// `folder_layout_utils.dart`）：网格态的封面边长等于网格卡片宽度，而横屏列数
/// 固定 6/7/8 列、与窗口宽度无关，桌面端卡片会被撑到 180~270dp，按 120 解码
/// 只会得到被放大近两倍的糊图。
///
/// 这里只剩两个用途：不带缩放度量的横幅页兜底，以及 `thumbnailBucketSizeFor`
/// 分桶时的最小档参考。
const double kZoomItemThumbnailSize = 120.0;

/// 缩略图解码尺寸分桶。
///
/// 同一个桶内的请求共用一份 [ResizeImage] key，也就共用 [ImageCache] 里同一条
/// 已解码纹理。**任何想「复用列表/网格已经解码好那张图」的地方都必须走这个函数**，
/// 自己写 `cacheWidth` 会算出一个新 key，命中不了缓存，白解一遍。
double thumbnailBucketSizeFor(double size) {
  if (size <= 60.0) {
    return 60.0;
  } else if (size <= 120.0) {
    return 120.0;
  } else if (size <= 250.0) {
    return 250.0;
  }
  return 400.0;
}

/// 歌曲 / 专辑 / 文件夹的封面缩略图。
///
/// 淡入策略由组件自己统一决定，不提供开关：只要缩略图还没就位（没解析出来、
/// 或解析出来了但还没解码出首帧），该区域保持空白；就位那一刻（无论是封面还是
/// 异步确认无封面后的默认图标）按 [kArtworkFadeInDuration] 淡入。
///
/// 命中已有本地缓存（或已在本次会话中确认无封面的负缓存）时，首帧直接以 1.0 呈现，
/// 不再额外套淡入。所有调用方（歌曲行、文件夹条目、专辑卡片、播放列表封面……）行为一致。
class SongThumbnail extends ConsumerStatefulWidget {
  final String path;
  final int? id;
  final String? thumbnailPath;
  final String? artworkPath;
  final Uint8List? bytes;
  final double size;
  final double? width;
  final double? height;

  final BorderRadius? borderRadius;
  final Widget? fallbackWidget;
  final bool isAlbum;

  /// 图片源（文件路径 <-> 内存字节）切换时保留上一帧画面，避免出现空白帧。
  ///
  /// 列表中行被回收复用时同一位置的 State 会换成另一首歌，此时应保持 false，
  /// 否则会短暂显示上一首的封面；只有始终代表「同一张封面」的场景（迷你播放器）才置 true。
  final bool gaplessPlayback;

  /// Optional override for the thumbnail cache bucket size (dp).
  ///
  /// Defaults to [size] when omitted. Used by FLIP transitions so the detail
  /// cover can immediately hit the source thumbnail's already-decoded cache.
  final double? cacheSize;

  /// Invoked when an image frame finishes loading. The boolean argument is
  /// `true` when the image is already immediately opaque (no fade-in pending).
  final ValueChanged<bool>? onImageLoaded;

  const SongThumbnail({
    super.key,
    required this.path,
    this.id,
    this.thumbnailPath,
    this.artworkPath,
    this.bytes,
    this.size = 40.0,
    this.width,
    this.height,
    this.borderRadius,
    this.fallbackWidget,
    this.isAlbum = false,
    this.gaplessPlayback = false,
    this.cacheSize,
    this.onImageLoaded,
  });

  /// Factory constructor for a [MusicFile].
  SongThumbnail.fromSong(
    MusicFile song, {
    super.key,
    this.size = 40.0,
    this.width,
    this.height,
    this.borderRadius,
    this.fallbackWidget,
    this.isAlbum = false,
    this.gaplessPlayback = false,
    this.cacheSize,
    this.onImageLoaded,
  })  : path = song.path,
        id = song.id,
        thumbnailPath = song.thumbnailPath,
        artworkPath = song.artworkPath,
        bytes = song.artworkBytes;

  /// Factory constructor for an [AlbumSummary].
  SongThumbnail.fromAlbum(
    AlbumSummary album, {
    super.key,
    this.size = 40.0,
    this.width,
    this.height,
    this.borderRadius,
    this.fallbackWidget,
    this.isAlbum = true,
    this.gaplessPlayback = false,
    this.cacheSize,
    this.onImageLoaded,
  })  : path = album.representativeSong.path,
        id = album.representativeSong.id,
        thumbnailPath = album.representativeSong.thumbnailPath,
        artworkPath = album.representativeSong.artworkPath,
        bytes = album.representativeSong.artworkBytes;

  /// Factory constructor for a [SongMetadata] database record.
  SongThumbnail.fromMetadata(
    SongMetadata metadata, {
    super.key,
    this.size = 40.0,
    this.width,
    this.height,
    this.borderRadius,
    this.fallbackWidget,
    this.isAlbum = false,
    this.gaplessPlayback = false,
    this.cacheSize,
    this.onImageLoaded,
  })  : path = metadata.path,
        id = metadata.id,
        thumbnailPath = metadata.thumbnailPath,
        artworkPath = metadata.artworkPath,
        bytes = null;

  @override
  ConsumerState<SongThumbnail> createState() => _SongThumbnailState();
}

class _SongThumbnailState extends ConsumerState<SongThumbnail> {
  // Android/iOS/Desktop: cache artwork file paths so parent rebuilds don't retrigger fetch.
  String? _artworkFilePath;

  // Remote artwork URL state
  String? _remoteArtworkUrl;

  /// 本次重建是否仍代表同一首歌。
  ///
  /// 播放一首歌时后台会补写/重算封面（thumbnailPath、artworkWidth/Height、内存字节），
  /// 这些变化都会让图片源（FileImage / ResizeImage / MemoryImage）的 key 改变，
  /// 而 [Image] 在源变化 + 非 gapless 时会把 `_imageInfo` 清空，
  /// 于是首帧就是空白 —— 表现为「第一次播放某首歌时列表里那张封面闪一下」。
  /// 同一首歌重绘时保留上一帧；换成另一首歌必须立刻清空，
  /// 否则列表行回收复用会短暂显示上一首的封面。
  bool _keepLastFrame = true;

  /// 本次挂载或更新是否需要淡入展示。
  ///
  /// - 命中已有本地缓存（已有缩略图文件/内存字节）或同步负缓存：false，首帧直接展示，不套淡入；
  /// - 尚未确定是否有封面（进入异步解析等待）：true，结果落定（封面或默认图标）后按
  ///   [kArtworkFadeInDuration] 平滑淡入，避免一帧硬切跳出。
  bool _needsFadeIn = false;

  /// 异步解析（查找 / 生成缩略图）是否仍在进行。
  ///
  /// 为 true 且手上还没有任何图片源时，缩略图区保持空白；结果落定后再统一淡入，
  /// 此时露出的可能是新生成的封面，也可能是默认图标。
  bool _isGenerating = false;

  static final Set<String> _failedRemoteUrls = <String>{};
  bool _queryInFlight = false;
  ThumbnailCancellationToken? _queryCancelToken;

  ArtworkRevealCoordinator? _revealCoordinator;
  ArtworkRevealEntry? _revealEntry;
  bool _revealAllowed = true;
  bool _revealFadeActive = false;
  bool _frameReadyForCurrentSource = false;
  bool _notifiedImageLoaded = false;
  Object? _currentImageSourceKey;

  void _unregisterRevealEntry() {
    final entry = _revealEntry;
    final coordinator = _revealCoordinator;
    if (entry != null && coordinator != null) {
      coordinator.unregister(entry);
    }
    _revealEntry = null;
  }

  void _registerRevealEntry(ArtworkRevealCoordinator coordinator) {
    _unregisterRevealEntry();
    _revealCoordinator = coordinator;
    final scopedKey = widget.path.isNotEmpty ? 'song:${widget.path}' : null;
    if (coordinator.isKeyRevealed(scopedKey)) {
      _revealAllowed = true;
      _revealFadeActive = false;
      _frameReadyForCurrentSource = true;
      return;
    }
    _revealAllowed = false;
    _revealFadeActive = false;
    _frameReadyForCurrentSource = false;
    final entry = ArtworkRevealEntry(
      revealKey: scopedKey,
      resolveRectInScope: () =>
          mounted ? coordinator.rectForContext(context) : null,
      onReveal: () {
        if (!mounted) return;
        setState(() {
          _revealAllowed = true;
          _revealFadeActive = true;
        });
      },
    );
    _revealEntry = entry;
    coordinator.register(entry);
  }

  void _markRevealReady() {
    if (_revealCoordinator == null || _frameReadyForCurrentSource) return;
    _frameReadyForCurrentSource = true;
    _revealEntry?.markReady();
  }

  @override
  void initState() {
    super.initState();
    _checkOrQueryArtwork(fromInitState: true);
  }

  @override
  void dispose() {
    _queryCancelToken?.cancel();
    _queryCancelToken = null;
    _unregisterRevealEntry();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final coordinator = ArtworkRevealScope.maybeOf(context);
    if (!identical(coordinator, _revealCoordinator)) {
      if (coordinator == null) {
        _unregisterRevealEntry();
        _revealCoordinator = null;
        _revealAllowed = true;
        _revealFadeActive = false;
      } else {
        _registerRevealEntry(coordinator);
      }
    }
    if (_isGenerating &&
        !_queryInFlight &&
        _artworkFilePath == null &&
        _remoteArtworkUrl == null &&
        widget.bytes == null) {
      _queryArtworkAsync();
    }
  }

  void _checkOrQueryArtwork({bool fromInitState = false}) {
    // 快速路径：直接复用已知缩略图路径，不在 UI 线程同步调用 File.existsSync()
    final scanner = ref.read(scannerServiceProvider);
    final resolvedThumbArg =
        widget.thumbnailPath ?? scanner.metadataMap[widget.path]?.thumbnailPath;
    final rawExisting = resolvedThumbArg ?? _artworkFilePath;
    final existingPath = rawExisting != null
        ? ScannerPathUtils.resolveIosSandboxPath(rawExisting)
        : null;
    if (existingPath != null && existingPath.isNotEmpty) {
      _artworkFilePath = existingPath;
      _isGenerating = false;
      if (fromInitState) {
        _needsFadeIn = false;
      }
      return;
    }

    if (widget.bytes != null && widget.bytes!.isNotEmpty) {
      _isGenerating = false;
      if (fromInitState) {
        _needsFadeIn = false;
      }
      return;
    }

    // 已经解析过的封面（进程内缓存）：同步取一次，命中就当成首帧图片源。
    //
    // 不做这一步时，条目被整体重建（右键唤出菜单触发的重建、换档收尾的重挂载、
    // 列表行回收复用）会让远程封面先落进「待解析 → 空白帧」，等异步结果回来再淡入
    // 280ms —— 观感就是「封面闪一下」。本地封面因为 thumbnailPath 现成，走上面的
    // 快速路径，所以只有远程曲目那批看得出来。
    final cachedThumb = ArtworkResolver.peekCachedThumbnail(
      path: widget.path,
      thumbnailPath: resolvedThumbArg,
    );
    if (cachedThumb != null && cachedThumb.isNotEmpty) {
      _artworkFilePath = ScannerPathUtils.resolveIosSandboxPath(cachedThumb);
      _isGenerating = false;
      if (fromInitState) {
        _needsFadeIn = false;
      }
      return;
    }

    // 同步负缓存命中：本次会话已确认无封面，首帧直接落定为默认图标。
    if (ArtworkResolver.isNegativeCached(
      widget.path,
      thumbnailPath: resolvedThumbArg,
      artworkPath: widget.artworkPath,
    )) {
      _isGenerating = false;
      if (fromInitState) {
        _needsFadeIn = false;
      }
      return;
    }

    _isGenerating = true;
    _needsFadeIn = true;
    if (!fromInitState && !_queryInFlight) {
      _queryArtworkAsync();
    }
  }

  Future<void> _queryArtworkAsync() async {
    if (_queryInFlight) return;
    _queryInFlight = true;
    final String targetPath = widget.path;
    final token = ThumbnailCancellationToken();
    _queryCancelToken?.cancel();
    _queryCancelToken = token;
    final coordinator = _revealCoordinator;
    try {
      RemoteMediaResolver? remoteResolver;
      if (RemoteMediaResolver.isRemoteUri(targetPath)) {
        remoteResolver = await ref.read(remoteMediaResolverProvider.future);
      }
      if (token.isCancelled || !mounted || widget.path != targetPath) return;
      final scanner = ref.read(scannerServiceProvider);
      final result = await ArtworkResolver.resolveForThumbnail(
        path: targetPath,
        id: widget.id,
        thumbnailPath:
            widget.thumbnailPath ?? scanner.metadataMap[targetPath]?.thumbnailPath,
        artworkPath: widget.artworkPath,
        remoteResolver: remoteResolver,
        cancelToken: token,
        priorityResolver: coordinator != null
            ? () => mounted
                ? coordinator.decodePriorityForContext(context)
                : ThumbnailScheduler.defaultPriority
            : null,
        onThumbnailGenerated: (newThumb) {
          scanner.updateSongThumbnailPath(targetPath, newThumb);
        },
      );
      if (token.isCancelled || !mounted || widget.path != targetPath) return;
      if (result != null && result.isNotEmpty) {
        if (result.startsWith('http://') || result.startsWith('https://')) {
          setState(() {
            _remoteArtworkUrl = result;
            _isGenerating = false;
          });
        } else {
          setState(() {
            _artworkFilePath = result;
            _isGenerating = false;
          });
          scanner.updateSongThumbnailPath(targetPath, result);
        }
      } else {
        setState(() {
          _isGenerating = false;
          _needsFadeIn = true;
        });
      }
    } catch (_) {
      if (!token.isCancelled && mounted && widget.path == targetPath) {
        setState(() {
          _isGenerating = false;
          _needsFadeIn = true;
        });
      }
    } finally {
      if (identical(_queryCancelToken, token)) {
        _queryCancelToken = null;
      }
      _queryInFlight = false;
    }
  }

  double get _bucketedSize =>
      thumbnailBucketSizeFor(widget.cacheSize ?? widget.size);

  @override
  void didUpdateWidget(SongThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 只有还是同一首歌时才允许保留上一帧；换歌必须清空（列表行回收复用场景）。
    _keepLastFrame = oldWidget.path == widget.path;
    // Reset so we retry if the path/id/artworkPath changes (e.g. list recycling).
    if (oldWidget.path != widget.path ||
        oldWidget.id != widget.id ||
        oldWidget.artworkPath != widget.artworkPath ||
        oldWidget.thumbnailPath != widget.thumbnailPath) {
      final isSameSong = oldWidget.path == widget.path;
      if (!isSameSong) {
        _queryCancelToken?.cancel();
        _queryCancelToken = null;
        _queryInFlight = false;
        _artworkFilePath = null;
        _remoteArtworkUrl = null;
        _isGenerating = false;
        _needsFadeIn = false;
        _notifiedImageLoaded = false;
        final coordinator = _revealCoordinator;
        if (coordinator != null) {
          _registerRevealEntry(coordinator);
        }
        _checkOrQueryArtwork(fromInitState: true);
        if (_isGenerating && !_queryInFlight) {
          _queryArtworkAsync();
        }
      } else {
        final hadCover = _artworkFilePath != null || widget.bytes != null;
        _artworkFilePath = null;
        _remoteArtworkUrl = null;
        _checkOrQueryArtwork();
        final nowHasCover = _artworkFilePath != null || widget.bytes != null;
        if (!hadCover && nowHasCover) {
          _needsFadeIn = true;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final metadata = ref.watch(
      scannerServiceProvider.select(
        (scanner) => scanner.metadataMap[widget.path],
      ),
    );
    final rawImagePath = (widget.thumbnailPath != null && widget.thumbnailPath!.isNotEmpty)
        ? widget.thumbnailPath
        : (_artworkFilePath != null && _artworkFilePath!.isNotEmpty)
            ? _artworkFilePath
            : metadata?.thumbnailPath;
    final resolvedImagePath = rawImagePath != null
        ? ScannerPathUtils.resolveIosSandboxPath(rawImagePath)
        : null;
    final imagePath = (resolvedImagePath != null && resolvedImagePath.isNotEmpty)
        ? resolvedImagePath
        : null;

    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final double adjustedSize = (widget.size * dpr).round() / dpr;
    final double layoutWidth = widget.width ?? adjustedSize;
    final double layoutHeight = widget.height ?? adjustedSize;
    final int cachePixels = (_bucketedSize * dpr).round();

    final artWidth = metadata?.artworkWidth;
    final artHeight = metadata?.artworkHeight;
    final int? targetCacheWidth;
    final int? targetCacheHeight;
    if (artWidth != null && artHeight != null && artWidth > 0 && artHeight > 0) {
      if (artWidth >= artHeight) {
        targetCacheWidth = null;
        targetCacheHeight = cachePixels;
      } else {
        targetCacheWidth = cachePixels;
        targetCacheHeight = null;
      }
    } else {
      targetCacheWidth = cachePixels;
      targetCacheHeight = null;
    }

    final radius = widget.borderRadius ?? BorderRadius.circular(4);
    final bool gaplessPlayback = widget.gaplessPlayback || _keepLastFrame;

    Widget applyRadiusClip(Widget child) {
      if (radius == BorderRadius.zero) return child;
      return ClipRRect(borderRadius: radius, child: child);
    }

    final bool hasValidRemoteUrl = _remoteArtworkUrl != null &&
        _remoteArtworkUrl!.isNotEmpty &&
        !_failedRemoteUrls.contains(_remoteArtworkUrl!);
    final bool hasBytes = widget.bytes != null && widget.bytes!.isNotEmpty;
    final bool hasImage = imagePath != null;

    final bool hasSource = hasBytes || hasImage || hasValidRemoteUrl;
    if (hasSource && _isGenerating) {
      _isGenerating = false;
    }

    // 解析（查找/生成）还没结束、手上也没有任何图片源：缩略图区保持空白，
    // 等结果落定后再统一淡入 —— 落定的结果可能是封面，也可能是默认图标。
    // 首批已有本地缓存的条目挂载即就绪，直接展示无需淡入。
    final bool isPending = _isGenerating && !hasSource;

    final Object? imageSourceKey = isPending
        ? null
        : hasBytes
            ? widget.bytes
            : hasImage
                ? imagePath
                : hasValidRemoteUrl
                    ? _remoteArtworkUrl
                    : _fallbackSourceKey;
    if (imageSourceKey != _currentImageSourceKey) {
      _currentImageSourceKey = imageSourceKey;
      _frameReadyForCurrentSource = false;
      _notifiedImageLoaded = false;
    }

    final bool shouldFadeIn = _needsFadeIn && !isPending;

    final Widget content;
    if (isPending) {
      content = SizedBox(
        width: layoutWidth,
        height: layoutHeight,
      );
    } else if (hasBytes) {
      content = applyRadiusClip(
        Image.memory(
          widget.bytes!,
          width: layoutWidth,
          height: layoutHeight,
          fit: BoxFit.cover,
          cacheWidth: targetCacheWidth,
          cacheHeight: targetCacheHeight,
          gaplessPlayback: gaplessPlayback,
          excludeFromSemantics: true,
          frameBuilder: _revealFrameBuilder,
          errorBuilder: (_, _, _) {
            _markRevealReady();
            return _fallbackIcon(layoutWidth, layoutHeight, radius);
          },
        ),
      );
    } else if (hasImage) {
      final file = File(imagePath);
      content = applyRadiusClip(
        Image.file(
          file,
          width: layoutWidth,
          height: layoutHeight,
          fit: BoxFit.cover,
          cacheWidth: targetCacheWidth,
          cacheHeight: targetCacheHeight,
          gaplessPlayback: gaplessPlayback,
          filterQuality: FilterQuality.low,
          excludeFromSemantics: true,
          frameBuilder: _revealFrameBuilder,
          errorBuilder: (_, _, _) {
            if (_artworkFilePath != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _artworkFilePath != null) {
                  setState(() {
                    _artworkFilePath = null;
                    _isGenerating = true;
                    _needsFadeIn = true;
                  });
                  _queryArtworkAsync();
                }
              });
            } else {
              _markRevealReady();
            }
            return _fallbackIcon(layoutWidth, layoutHeight, radius);
          },
        ),
      );
    } else if (hasValidRemoteUrl) {
      content = applyRadiusClip(
        Image.network(
          _remoteArtworkUrl!,
          width: layoutWidth,
          height: layoutHeight,
          fit: BoxFit.cover,
          cacheWidth: targetCacheWidth,
          cacheHeight: targetCacheHeight,
          gaplessPlayback: gaplessPlayback,
          filterQuality: FilterQuality.low,
          excludeFromSemantics: true,
          frameBuilder: _revealFrameBuilder,
          errorBuilder: (_, _, _) {
            if (_remoteArtworkUrl != null) {
              _failedRemoteUrls.add(_remoteArtworkUrl!);
            }
            _markRevealReady();
            return _fallbackIcon(layoutWidth, layoutHeight, radius);
          },
        ),
      );
    } else {
      _markRevealReady();
      content = _fallbackIcon(layoutWidth, layoutHeight, radius);
    }

    final bool hasRevealScope = _revealCoordinator != null;
    final bool isVisible =
        hasRevealScope ? (!isPending && _revealAllowed) : !isPending;
    final Duration fadeDuration = hasRevealScope
        ? ((isVisible && _revealFadeActive)
            ? kArtworkRevealFadeDuration
            : Duration.zero)
        : (shouldFadeIn ? kArtworkFadeInDuration : Duration.zero);

    // 由外层这唯一一层 AnimatedOpacity 统一管理淡入：
    // - 有 ArtworkRevealScope 时：由协调器按从上到下、从左到右严格排队放行后统一淡入；
    // - 无 ArtworkRevealScope 时：保持原有行为（命中本地/负缓存首帧直接展示，异步落定后淡入）。
    return AnimatedOpacity(
      opacity: isVisible ? 1.0 : 0.0,
      duration: fadeDuration,
      curve: Curves.easeOutCubic,
      onEnd: () {
        _needsFadeIn = false;
        _revealFadeActive = false;
      },
      child: content,
    );
  }

  static const Object _fallbackSourceKey = Object();

  /// 帧到达或同步命中缓存时通知有序揭示协调器就绪；画面本身原样交给 [Image] 管理。
  Widget _revealFrameBuilder(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasSynchronouslyLoaded,
  ) {
    if (frame != null || wasSynchronouslyLoaded) {
      _markRevealReady();
      if (!_notifiedImageLoaded) {
        _notifiedImageLoaded = true;
        widget.onImageLoaded?.call(wasSynchronouslyLoaded && !_needsFadeIn);
      }
    }
    return child;
  }

  Widget _fallbackIcon(double width, double height, BorderRadius radius) {
    if (widget.fallbackWidget != null) {
      return SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: radius,
          child: widget.fallbackWidget!,
        ),
      );
    }
    return SizedBox(
      width: width,
      height: height,
      child: widget.isAlbum
          ? DefaultCoverArt.album(borderRadius: radius)
          : DefaultCoverArt.song(borderRadius: radius),
    );
  }
}
