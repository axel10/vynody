import 'dart:async';
import 'dart:collection';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/utils/artwork_signature.dart';

/// 负责离屏将封面图光栅化渲染为模糊好的 [ui.Image] 静态位图，并进行 LRU 缓存管理。
///
/// 相比于在 Widget 树中使用 [ImageFiltered] / [BackdropFilter]，
/// 预光栅化为 [ui.Image] 后直接通过 [RawImage] 绘制：
/// 1. 彻底消除了每一帧转场动画（如上下滑动、淡入淡出）时 GPU 重复执行大半径高斯模糊的离屏渲染开销；
/// 2. 内存与显存消耗极低（缩放至 ~160px 解码后做高斯模糊，单张位图显存仅约 100KB）；
/// 3. 动画期间仅做标准纹理贴图采样（Texture Blit），Raster 耗时由 30ms+ 降低至 0.5ms 以内。
class BlurredArtworkRasterizer {
  BlurredArtworkRasterizer._();

  static final BlurredArtworkRasterizer instance =
      BlurredArtworkRasterizer._();

  /// 最大缓存条目数。
  ///
  /// 播放页背景与艺术家详情页页头背景共用这一个单例，两边各有自己的一批 key。
  /// 容量太小时，新页面进来会把对方正在显示的位图挤出去，而驱逐会 `dispose()`
  /// 掉那张 `ui.Image` —— 对方 State 仍持着引用，`RawImage` 就会画出已销毁的图。
  /// 单张约 100KB，12 条也才 1.2MB 显存，没必要卡在 6。
  static const int _maxCacheEntries = 12;

  /// 预光栅化位图的目标逻辑基准尺寸（长边）。
  /// 背景模糊不需要过高的物理像素，较小尺寸下等比缩放不仅大幅提升离屏模糊速度，
  /// 且能带来极其柔和细腻的毛玻璃质感。
  static const int _targetRasterDimension = 160;

  final LinkedHashMap<String, ui.Image> _cache =
      LinkedHashMap<String, ui.Image>();

  final Map<String, Future<ui.Image?>> _inFlight = {};

  /// 同步尝试获取已光栅化的模糊图片（若已在缓存中，且未被释放）
  ui.Image? getCached(String key) {
    final image = _cache[key];
    if (image != null) {
      // 检查图像是否已经被底层 dispose
      try {
        if (image.width > 0) {
          // 移动到 LRU 队列最末端
          _cache.remove(key);
          _cache[key] = image;
          return image;
        }
      } catch (_) {
        _cache.remove(key);
      }
    }
    return null;
  }

  /// 异步获取或创建模糊光栅化图片
  Future<ui.Image?> getOrRasterize({
    required String key,
    Uint8List? artworkBytes,
    String? artworkPath,
    double blurSigma = 30.0,
  }) async {
    final cached = getCached(key);
    if (cached != null) {
      return cached;
    }

    if (_inFlight.containsKey(key)) {
      return _inFlight[key];
    }

    final future = _rasterize(
      key: key,
      artworkBytes: artworkBytes,
      artworkPath: artworkPath,
      blurSigma: blurSigma,
    );

    _inFlight[key] = future;

    try {
      final result = await future;
      return result;
    } finally {
      _inFlight.remove(key);
    }
  }

  Future<ui.Image?> _rasterize({
    required String key,
    Uint8List? artworkBytes,
    String? artworkPath,
    required double blurSigma,
  }) async {
    ui.Image? sourceImage;
    try {
      Uint8List? bytes = artworkBytes;
      if ((bytes == null || bytes.isEmpty) && artworkPath != null) {
        try {
          if (await ScopedFileAccess.fileExists(artworkPath)) {
            bytes = await ScopedFileAccess.readBytes(artworkPath);
          }
        } catch (_) {}
      }

      if (bytes == null || bytes.isEmpty) {
        if (kDebugMode) {
          debugPrint('[BgFlash] rasterize abort: no bytes (key=$key)');
        }
        return null;
      }

      // 1. 在较小尺寸（例如 160px）下解码原始图片，节省 CPU 解码及显存
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      final int origWidth = descriptor.width;
      final int origHeight = descriptor.height;

      int targetW;
      int targetH;
      if (origWidth >= origHeight && origWidth > 0) {
        targetW = _targetRasterDimension;
        targetH = (origHeight * _targetRasterDimension / origWidth).round();
      } else if (origHeight > 0) {
        targetH = _targetRasterDimension;
        targetW = (origWidth * _targetRasterDimension / origHeight).round();
      } else {
        targetW = _targetRasterDimension;
        targetH = _targetRasterDimension;
      }
      targetW = targetW.clamp(32, _targetRasterDimension);
      targetH = targetH.clamp(32, _targetRasterDimension);

      final codec = await descriptor.instantiateCodec(
        targetWidth: targetW,
        targetHeight: targetH,
      );
      final frameInfo = await codec.getNextFrame();
      sourceImage = frameInfo.image;

      // 2. 将等比模糊 sigma 计算出合适比例
      // 原来 800px 尺寸下的 blurSigma（如 24）在 160px 下等比缩小约为 6~10
      final double effectiveSigma =
          (blurSigma * (targetW / 400.0)).clamp(4.0, 30.0);

      // 3. 利用 PictureRecorder + Canvas + ImageFilter.blur 执行离屏光栅化
      // 为防止高斯模糊边缘泛黑/泛白，将原图放大 1.2 倍绘制，使其充满画布边缘
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      final paint = Paint()
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: effectiveSigma,
          sigmaY: effectiveSigma,
          tileMode: TileMode.clamp,
        );

      final double bleedW = targetW * 0.1;
      final double bleedH = targetH * 0.1;
      final dstRect = Rect.fromLTRB(
        -bleedW,
        -bleedH,
        targetW + bleedW,
        targetH + bleedH,
      );
      final srcRect = Rect.fromLTWH(
        0,
        0,
        sourceImage.width.toDouble(),
        sourceImage.height.toDouble(),
      );

      canvas.drawImageRect(
        sourceImage,
        srcRect,
        dstRect,
        paint,
      );

      final picture = recorder.endRecording();
      final blurredImage = await picture.toImage(targetW, targetH);
      picture.dispose();

      _insertCache(key, blurredImage);
      return blurredImage;
    } catch (e, stack) {
      if (kDebugMode) {
        debugPrint('[BlurredArtworkRasterizer] rasterize failed: $e\n$stack');
      }
      return null;
    } finally {
      sourceImage?.dispose();
    }
  }

  void _insertCache(String key, ui.Image image) {
    if (_cache.containsKey(key)) {
      final old = _cache.remove(key);
      if (old != image) {
        if (kDebugMode) {
          debugPrint('[BgFlash] rasterizer replace key=$key (dispose old)');
        }
        old?.dispose();
      }
    }

    while (_cache.length >= _maxCacheEntries) {
      final firstKey = _cache.keys.first;
      final evicted = _cache.remove(firstKey);
      if (kDebugMode) {
        debugPrint('[BgFlash] rasterizer evict $firstKey (capacity)');
      }
      evicted?.dispose();
    }

    _cache[key] = image;
  }

  /// 计算封面内容的轻量指纹，用于让缓存 key 感知「同一首歌换了封面」。
  ///
  /// 实现收到 [artworkBytesSignature]（网格背景的封面纹理判定也用它），
  /// 保证两处缓存对「内容是否变了」的判断完全一致。
  static String fingerprintOf(Uint8List bytes) => artworkBytesSignature(bytes);

  /// 清理所有缓存资源
  void clear() {
    for (final image in _cache.values) {
      image.dispose();
    }
    _cache.clear();
    _inFlight.clear();
  }
}

/// 用于展示静态预光栅化模糊封面的 Widget。
///
/// 具备自动异步生成、瞬时缓存命中、平滑淡入等能力。
/// 彻底替代旧的 [ImageFiltered] 动态滤镜容器。
class StaticBlurredArtwork extends StatefulWidget {
  final String songKey;
  final Uint8List? cachedBytes;
  final String? artworkPath;
  final double blurSigma;
  final Widget fallback;

  const StaticBlurredArtwork({
    super.key,
    required this.songKey,
    this.cachedBytes,
    this.artworkPath,
    this.blurSigma = 30.0,
    required this.fallback,
  });

  @override
  State<StaticBlurredArtwork> createState() => _StaticBlurredArtworkState();
}

class _StaticBlurredArtworkState extends State<StaticBlurredArtwork>
    with SingleTickerProviderStateMixin {
  ui.Image? _blurredImage;

  /// 交叉淡化时垫在下方的上一张位图。
  ///
  /// 同一首歌换封面源（如「服务器封面」→「缓存文件内嵌封面」）会得到不同的缓存
  /// key，两张图内容并不相同。直接换 [RawImage] 的 image 是硬切，观感上就是
  /// 「背景闪一下」；这里保留上一张并做一次短暂交叉淡化。
  ui.Image? _outgoingImage;

  /// 必须在 [initState] 里创建，不能写成 `late final` 的延迟初始化。
  ///
  /// 只显示过一张位图（从未交叉淡化）的实例，若沿用延迟初始化，`dispose()` 里
  /// 的 `_crossFade.dispose()` 会成为第一次求值：此时 element 已 deactivate，
  /// `createTicker` 去查 `TickerMode` 祖先会触发
  /// 「Looking up a deactivated widget's ancestor is unsafe」。
  late final AnimationController _crossFade;

  /// 当前展示的位图对应的缓存 key，用于丢弃过期的异步结果。
  String? _activeKey;

  /// 上一次计算指纹所用的 bytes 实例及其结果（bytes 实例变更时才重算）。
  Uint8List? _fingerprintSource;
  String? _fingerprintValue;

  void _trace(String message) {
    if (kDebugMode) {
      debugPrint('[BgFlash] blurred artwork | $message');
    }
  }

  @override
  void initState() {
    super.initState();
    _crossFade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1.0,
    );
    _trace(
      'init key=${widget.key} song=${widget.songKey} '
      'bytes=${widget.cachedBytes?.length ?? 0} path=${widget.artworkPath}',
    );
    _loadBlurredImage();
  }

  @override
  void didUpdateWidget(StaticBlurredArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.songKey != oldWidget.songKey ||
        widget.cachedBytes != oldWidget.cachedBytes ||
        widget.artworkPath != oldWidget.artworkPath ||
        widget.blurSigma != oldWidget.blurSigma) {
      final nextKey = _resolveCacheKey();
      if (nextKey == _activeKey && _blurredImage != null) {
        return;
      }
      if (kDebugMode) {
        final reasons = <String>[
          if (widget.songKey != oldWidget.songKey) 'songKey',
          if (widget.cachedBytes != oldWidget.cachedBytes)
            'bytes(${oldWidget.cachedBytes?.length ?? 0}->'
                '${widget.cachedBytes?.length ?? 0})',
          if (widget.artworkPath != oldWidget.artworkPath) 'artworkPath',
          if (widget.blurSigma != oldWidget.blurSigma) 'sigma',
        ];
        _trace('update ${reasons.join(",")} song=${widget.songKey}');
      }
      _loadBlurredImage();
    }
  }

  /// 解析缓存 key。
  ///
  /// key 必须带上封面「内容」指纹，只带 songKey 会让播放中替换封面后
  /// 仍命中旧位图（`didUpdateWidget` 触发了，但 `getCached` 直接返回老图）。
  String _resolveCacheKey() {
    final int sigma = widget.blurSigma.toInt();
    final Uint8List? bytes = widget.cachedBytes;
    final String signature;
    if (bytes != null && bytes.isNotEmpty) {
      if (!identical(bytes, _fingerprintSource)) {
        _fingerprintSource = bytes;
        _fingerprintValue = BlurredArtworkRasterizer.fingerprintOf(bytes);
      }
      signature = _fingerprintValue!;
    } else {
      // 冷启动尚未预载 bytes 时只能拿文件兜底：长度 + 最后修改时间，
      // 原地覆盖封面文件同样能换 key。
      signature = artworkFileSignature(widget.artworkPath) ?? 'no_bytes';
    }
    return '${widget.songKey}_sigma_${sigma}_$signature';
  }

  void _loadBlurredImage() {
    final key = _resolveCacheKey();
    _activeKey = key;

    final cached = BlurredArtworkRasterizer.instance.getCached(key);
    if (cached != null) {
      _trace('cache hit key=$key shown=${identityHashCode(_blurredImage)} '
          '-> ${identityHashCode(cached)}');
      _applyImage(cached);
      return;
    }

    _trace('cache miss key=$key (start rasterize)');
    // 缓存未命中时异步生成。注意这里**不清空** _blurredImage：
    // 新位图就绪前继续显示上一张，否则会露出一帧黑色 fallback。
    BlurredArtworkRasterizer.instance
        .getOrRasterize(
      key: key,
      artworkBytes: widget.cachedBytes,
      artworkPath: widget.artworkPath,
      blurSigma: widget.blurSigma,
    )
        .then((image) {
      if (!mounted || _activeKey != key) {
        _trace('discard stale result key=$key');
        return;
      }
      if (image == null) {
        // 光栅化拿不到任何封面字节（最典型的是「清除封面」）：必须撤掉上一张
        // 位图，否则 `_applyImage(null)` 会直接返回，界面永远停在那张已经
        // 被删掉的封面上。
        _clearImage();
        return;
      }
      _trace('apply key=$key image=${identityHashCode(image)}');
      _applyImage(image);
    });
  }

  void _clearImage() {
    if (_blurredImage == null && _outgoingImage == null) return;
    setState(() {
      _blurredImage = null;
      _outgoingImage = null;
    });
  }

  void _applyImage(ui.Image? image) {
    if (image == null || identical(image, _blurredImage)) return;

    if (_blurredImage == null) {
      // 该层首次拿到位图，由外层层淡入负责过渡，无需交叉淡化。
      setState(() => _blurredImage = image);
      return;
    }

    setState(() {
      _outgoingImage = _blurredImage;
      _blurredImage = image;
    });

    _crossFade.forward(from: 0).then((_) {
      if (!mounted || _outgoingImage == null) return;
      setState(() => _outgoingImage = null);
    });
  }

  @override
  void dispose() {
    _crossFade.dispose();
    super.dispose();
  }

  Widget _buildImage(ui.Image image) {
    return RawImage(
      image: image,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.low,
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = _blurredImage;
    if (image == null) {
      return widget.fallback;
    }

    final outgoing = _outgoingImage;
    if (outgoing == null) {
      return _buildImage(image);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        _buildImage(outgoing),
        FadeTransition(opacity: _crossFade, child: _buildImage(image)),
      ],
    );
  }
}
