import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/settings/theme_color_helper.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/artwork_signature.dart';
import 'package:vynody/widgets/playback/blurred_artwork_rasterizer.dart';
import 'package:vynody/widgets/playback_ui_tuning.dart';

/// 播放页背景类型：大屏融合封面（Apple Music TV 风格）。
const int kPlaybackBackgroundBlendedArtwork = 5;

/// 移动端融合封面生效的最小参考长宽比（1.53 可完整兼容宽屏手机，同时拦截 4:3 平板）。
const double kMinBlendedArtworkAspectRatio = 1.53;

/// 桌面端融合封面生效的最小横向视口宽高比阈值（扣除右侧队列抽屉后）。
/// 1.45 可兼容带侧边 Dock 的 MacBook 非全屏最大化窗口及 3:2 横窗，同时拦截 4:3 及更窄窗口。
const double kMinBlendedArtworkWindowAspectRatio = 1.45;

/// 计算播放页的实际可见视口尺寸。
/// 桌面端展开右侧播放队列抽屉且非小窗模式时，需从整窗宽度中扣除抽屉宽度。
Size resolvePlaybackEffectiveViewportSize({
  required Size windowSize,
  required bool isDesktop,
  required bool isSmallWindow,
  required bool isRightQueueDrawerOpen,
  required double rightQueueDrawerWidth,
}) {
  if (!isDesktop || isSmallWindow || !isRightQueueDrawerOpen) {
    return windowSize;
  }
  return Size(
    math.max(0.0, windowSize.width - rightQueueDrawerWidth),
    windowSize.height,
  );
}

/// 判定当前窗口/屏幕形态是否允许启用「融合封面」布局。
///
/// - 小窗模式或无效尺寸一律返回 `false`；
/// - 桌面端不限制是否最大化/全屏或显示器物理比例，仅要求实际可见视口为横向且比例 `>= 1.45`；
/// - 移动端要求非分屏/悬浮窗全屏状态，且当前方向长短边之比 `>= 1.53`。
bool isBlendedArtworkLayoutEligible({
  required bool isDesktop,
  required bool isSmallWindow,
  required bool isMobileWindowedMode,
  required Size viewportSize,
}) {
  if (isSmallWindow) return false;
  if (viewportSize.width <= 0 || viewportSize.height <= 0) return false;

  if (isDesktop) {
    if (viewportSize.width <= viewportSize.height) return false;
    return (viewportSize.width / viewportSize.height) >=
        kMinBlendedArtworkWindowAspectRatio;
  }

  if (isMobileWindowedMode) return false;
  final double longSide = math.max(viewportSize.width, viewportSize.height);
  final double shortSide = math.min(viewportSize.width, viewportSize.height);
  if (shortSide <= 0) return false;
  return (longSide / shortSide) >= kMinBlendedArtworkAspectRatio;
}

/// 融合封面左上角判定为“高亮背景（返回按钮需切换深色前景）”的感知亮度阈值。
const double kBlendedArtworkLightForegroundLuminanceThreshold = 0.62;

/// 封面边缘采样结果。
@immutable
class BlendedArtworkEdgeSample {
  const BlendedArtworkEdgeSample({
    required this.rightEdgeColor,
    required this.bottomEdgeColor,
    this.mostChromaticColor,
    this.topLeftLuminance = 0.0,
  });

  final Color rightEdgeColor;
  final Color bottomEdgeColor;
  final Color? mostChromaticColor;

  /// 左上角区域（返回按钮覆盖带）的平均感知亮度，范围 `[0.0, 1.0]`。
  final double topLeftLuminance;
}

/// 融合封面双色近远端氛围调色盘。
@immutable
class BlendedArtworkPalette {
  const BlendedArtworkPalette({
    required this.seamColor,
    required this.settledNearColor,
    required this.farColor,
  });

  /// 紧贴封面交界边缘的原始衔接色，用于零色差咬合。
  final Color seamColor;

  /// 进入文字排版区后的近端底色；对高亮度边缘自动压低明度以保障白字可读性。
  final Color settledNearColor;

  /// 铺向屏幕最右侧 / 最底部的远端氛围色。
  final Color farColor;

  static const BlendedArtworkPalette defaultPalette = BlendedArtworkPalette(
    seamColor: Color(0xFF14161C),
    settledNearColor: Color(0xFF14161C),
    farColor: Color(0xFF1E2128),
  );

  /// 将颜色的相对亮度压制到不超过 [maxLuminance]，尽量保留原色相与饱和度。
  static Color clampLuminanceMax(Color color, double maxLuminance) {
    final Color opaque = color.withAlpha(255);
    if (opaque.computeLuminance() <= maxLuminance) return opaque;

    final HSVColor hsv = HSVColor.fromColor(opaque);
    double low = 0.0;
    double high = hsv.value;
    Color best = hsv.withValue(0.0).toColor();
    for (int i = 0; i < 14; i++) {
      final double mid = (low + high) * 0.5;
      final Color candidate = hsv.withValue(mid).toColor();
      if (candidate.computeLuminance() <= maxLuminance) {
        best = candidate;
        low = mid;
      } else {
        high = mid;
      }
    }
    return best;
  }

  /// 若颜色相对亮度低于 [minLuminance]，温和抬升明度（避免深蓝等色在远端塌成纯黑）。
  static Color _ensureMinLuminance(
    Color color,
    double minLuminance, {
    double maxValue = 0.72,
  }) {
    final Color opaque = color.withAlpha(255);
    if (opaque.computeLuminance() >= minLuminance) return opaque;

    final HSVColor hsv = HSVColor.fromColor(opaque);
    if (hsv.value >= maxValue) return opaque;

    double low = hsv.value;
    double high = maxValue;
    Color best = hsv.withValue(maxValue).toColor();
    for (int i = 0; i < 14; i++) {
      final double mid = (low + high) * 0.5;
      final Color candidate = hsv.withValue(mid).toColor();
      if (candidate.computeLuminance() >= minLuminance) {
        best = candidate;
        high = mid;
      } else {
        low = mid;
      }
    }
    return best;
  }

  static double _chromaticScore(Color color) {
    final HSVColor hsv = HSVColor.fromColor(color.withAlpha(255));
    if (hsv.saturation < 0.14) return -1.0;
    final double valueWeight =
        (hsv.value >= 0.18 && hsv.value <= 0.94) ? 1.0 : 0.45;
    return hsv.saturation * valueWeight * (0.4 + 0.6 * hsv.value);
  }

  /// 根据封面边缘采样色、整图主题调色盘与兜底强调色解析双色近远端调色盘。
  factory BlendedArtworkPalette.resolve({
    required Color? edgeColor,
    required Map<String, Color> themeColors,
    Color? fallbackAccent,
  }) {
    final Color seamColor = (edgeColor ?? defaultPalette.seamColor).withAlpha(
      255,
    );
    final double seamLum = seamColor.computeLuminance();
    final HSVColor seamHsv = HSVColor.fromColor(seamColor);

    final Color settledNearColor = seamLum > 0.48
        ? clampLuminanceMax(seamColor, 0.40)
        : seamColor;

    final List<Color?> candidates = <Color?>[
      themeColors['vibrant'],
      themeColors['lightVibrant'],
      themeColors['mesh2'],
      themeColors['muted'],
      themeColors['darkVibrant'],
      themeColors['mesh1'],
      fallbackAccent,
      themeColors['dominant'],
    ];

    Color? bestCandidate;
    double bestScore = -1.0;
    for (final raw in candidates) {
      if (raw == null) continue;
      final Color c = raw.withAlpha(255);
      final double score = _chromaticScore(c);
      if (score > bestScore) {
        bestScore = score;
        bestCandidate = c;
      }
    }

    final Color farColor;
    if (bestCandidate != null && bestScore > 0.0) {
      final HSVColor bestHsv = HSVColor.fromColor(bestCandidate);
      final double hueDiff = ThemeColorHelper.hueDistance(
        bestCandidate,
        seamColor,
      );
      final bool isSameSolidHue =
          seamLum >= 0.04 &&
          seamHsv.value >= 0.18 &&
          hueDiff < 25.0 &&
          seamHsv.saturation >= 0.25;

      if (isSameSolidHue) {
        final double shiftedValue = (seamHsv.value > 0.55)
            ? (seamHsv.value - 0.10).clamp(0.18, 0.72)
            : (seamHsv.value + 0.10).clamp(0.18, 0.72);
        final Color shifted = seamHsv
            .withSaturation(seamHsv.saturation.clamp(0.0, 0.82))
            .withValue(shiftedValue)
            .toColor();
        farColor = clampLuminanceMax(shifted, 0.44);
      } else {
        final Color shaped = bestHsv
            .withSaturation(bestHsv.saturation.clamp(0.0, 0.76))
            .withValue(bestHsv.value.clamp(0.28, 0.56))
            .toColor();
        farColor = clampLuminanceMax(
          _ensureMinLuminance(shaped, 0.06, maxValue: 0.72),
          0.42,
        );
      }
    } else {
      // 全图近似黑白灰无彩色
      if (seamLum < 0.04) {
        farColor = const Color(0xFF1E2128);
      } else {
        final HSVColor nearHsv = HSVColor.fromColor(settledNearColor);
        final double shiftedValue = nearHsv.value < 0.25
            ? (nearHsv.value + 0.07).clamp(0.0, 1.0)
            : (nearHsv.value - 0.08).clamp(0.0, 1.0);
        farColor = clampLuminanceMax(
          nearHsv.withValue(shiftedValue).toColor(),
          0.42,
        );
      }
    }

    return BlendedArtworkPalette(
      seamColor: seamColor,
      settledNearColor: settledNearColor,
      farColor: farColor,
    );
  }

  static BlendedArtworkPalette lerp(
    BlendedArtworkPalette a,
    BlendedArtworkPalette b,
    double t,
  ) {
    return BlendedArtworkPalette(
      seamColor: Color.lerp(a.seamColor, b.seamColor, t) ?? b.seamColor,
      settledNearColor:
          Color.lerp(a.settledNearColor, b.settledNearColor, t) ??
          b.settledNearColor,
      farColor: Color.lerp(a.farColor, b.farColor, t) ?? b.farColor,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BlendedArtworkPalette &&
        other.seamColor.toARGB32() == seamColor.toARGB32() &&
        other.settledNearColor.toARGB32() == settledNearColor.toARGB32() &&
        other.farColor.toARGB32() == farColor.toARGB32();
  }

  @override
  int get hashCode => Object.hash(
    seamColor.toARGB32(),
    settledNearColor.toARGB32(),
    farColor.toARGB32(),
  );
}

/// 封面边缘带采样与 LRU 缓存器。
///
/// 将封面解码至 `64×64` 低分辨率 RGBA 像素缓冲区，单次提取右边缘、底边缘均值
/// 及全图最高彩度色桶代表色。
class BlendedArtworkEdgeSampler {
  BlendedArtworkEdgeSampler._();

  static final BlendedArtworkEdgeSampler instance =
      BlendedArtworkEdgeSampler._();

  static const int _sampleSize = 64;
  static const int _maxCacheEntries = 24;

  final LinkedHashMap<String, BlendedArtworkEdgeSample> _cache =
      LinkedHashMap<String, BlendedArtworkEdgeSample>();
  final Map<String, Future<BlendedArtworkEdgeSample?>> _inFlight = {};

  BlendedArtworkEdgeSample? getCached(String key) {
    final existing = _cache.remove(key);
    if (existing != null) {
      _cache[key] = existing;
    }
    return existing;
  }

  Future<BlendedArtworkEdgeSample?> getOrSample({
    required String key,
    Uint8List? artworkBytes,
    String? artworkPath,
  }) async {
    final cached = getCached(key);
    if (cached != null) return cached;

    final pending = _inFlight[key];
    if (pending != null) return pending;

    final future = _sample(
      key: key,
      artworkBytes: artworkBytes,
      artworkPath: artworkPath,
    );
    _inFlight[key] = future;
    try {
      return await future;
    } finally {
      _inFlight.remove(key);
    }
  }

  Future<BlendedArtworkEdgeSample?> _sample({
    required String key,
    Uint8List? artworkBytes,
    String? artworkPath,
  }) async {
    ui.Image? image;
    try {
      Uint8List? bytes = artworkBytes;
      if ((bytes == null || bytes.isEmpty) &&
          artworkPath != null &&
          artworkPath.isNotEmpty) {
        try {
          if (await ScopedFileAccess.fileExists(artworkPath)) {
            bytes = await ScopedFileAccess.readBytes(artworkPath);
          }
        } catch (_) {}
      }
      if (bytes == null || bytes.isEmpty) return null;

      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      final codec = await descriptor.instantiateCodec(
        targetWidth: _sampleSize,
        targetHeight: _sampleSize,
      );
      final frame = await codec.getNextFrame();
      image = frame.image;

      final ByteData? rawData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (rawData == null) return null;

      final sample = sampleFromRgbaBytes(
        rgba: rawData.buffer.asUint8List(),
        width: image.width,
        height: image.height,
      );
      _insertCache(key, sample);
      return sample;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[BlendedArtworkEdgeSampler] sample failed: $e');
      }
      return null;
    } finally {
      image?.dispose();
    }
  }

  void _insertCache(String key, BlendedArtworkEdgeSample sample) {
    _cache.remove(key);
    while (_cache.length >= _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = sample;
  }

  /// 从 raw RGBA 像素缓冲区提取边缘带抗极值均值色与全图高彩度代表色。
  @visibleForTesting
  static BlendedArtworkEdgeSample sampleFromRgbaBytes({
    required Uint8List rgba,
    required int width,
    required int height,
  }) {
    final int xBandStart = (width * 0.88).floor().clamp(0, width - 1);
    final int yBandStart = (height * 0.88).floor().clamp(0, height - 1);
    final int yInsetStart = (height * 0.09).floor().clamp(0, height - 1);
    final int yInsetEnd = (height * 0.91).ceil().clamp(yInsetStart + 1, height);
    final int xInsetStart = (width * 0.09).floor().clamp(0, width - 1);
    final int xInsetEnd = (width * 0.91).ceil().clamp(xInsetStart + 1, width);

    final List<({int r, int g, int b, double lum})> rightPixels = [];
    for (int y = yInsetStart; y < yInsetEnd; y++) {
      for (int x = xBandStart; x < width; x++) {
        final int offset = (y * width + x) * 4;
        if (offset + 3 >= rgba.length) continue;
        final int r = rgba[offset];
        final int g = rgba[offset + 1];
        final int b = rgba[offset + 2];
        final double lum = _relativeLuminance(r, g, b);
        rightPixels.add((r: r, g: g, b: b, lum: lum));
      }
    }

    final List<({int r, int g, int b, double lum})> bottomPixels = [];
    for (int y = yBandStart; y < height; y++) {
      for (int x = xInsetStart; x < xInsetEnd; x++) {
        final int offset = (y * width + x) * 4;
        if (offset + 3 >= rgba.length) continue;
        final int r = rgba[offset];
        final int g = rgba[offset + 1];
        final int b = rgba[offset + 2];
        final double lum = _relativeLuminance(r, g, b);
        bottomPixels.add((r: r, g: g, b: b, lum: lum));
      }
    }

    final int topLeftXEnd = (width * 0.22).ceil().clamp(1, width);
    final int topLeftYEnd = (height * 0.24).ceil().clamp(1, height);
    double topLeftLumSum = 0.0;
    int topLeftCount = 0;
    for (int y = 0; y < topLeftYEnd; y++) {
      for (int x = 0; x < topLeftXEnd; x++) {
        final int offset = (y * width + x) * 4;
        if (offset + 3 >= rgba.length) continue;
        topLeftLumSum += _relativeLuminance(
          rgba[offset],
          rgba[offset + 1],
          rgba[offset + 2],
        );
        topLeftCount++;
      }
    }
    final double topLeftLuminance =
        topLeftCount > 0 ? topLeftLumSum / topLeftCount : 0.0;

    final Color rightEdge = _robustMeanColor(rightPixels);
    final Color bottomEdge = _robustMeanColor(bottomPixels);
    final Color? mostChromatic = _extractMostChromaticColor(rgba, width, height);

    return BlendedArtworkEdgeSample(
      rightEdgeColor: rightEdge,
      bottomEdgeColor: bottomEdge,
      mostChromaticColor: mostChromatic,
      topLeftLuminance: topLeftLuminance,
    );
  }

  /// 计算颜色的 Rec.709 感知亮度，范围 `[0.0, 1.0]`，与采样器像素亮度口径一致。
  static double perceivedLuminance(Color color) {
    final int argb = color.toARGB32();
    final int r = (argb >> 16) & 0xFF;
    final int g = (argb >> 8) & 0xFF;
    final int b = argb & 0xFF;
    return _relativeLuminance(r, g, b);
  }

  static double _relativeLuminance(int r, int g, int b) {
    return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0;
  }

  static Color _robustMeanColor(
    List<({int r, int g, int b, double lum})> pixels,
  ) {
    if (pixels.isEmpty) return BlendedArtworkPalette.defaultPalette.seamColor;

    int darkCount = 0;
    for (final px in pixels) {
      if (px.lum < 0.25) darkCount++;
    }

    List<({int r, int g, int b, double lum})> working = pixels;
    // 若超过 60% 的边缘像素处于暗调区间，剔除最亮 15% 噪点（如角落白色水印/字样）。
    if (darkCount > pixels.length * 0.60 && pixels.length >= 10) {
      final sorted = List.of(pixels)..sort((a, b) => a.lum.compareTo(b.lum));
      final int keepCount = (sorted.length * 0.85).ceil().clamp(
        1,
        sorted.length,
      );
      working = sorted.sublist(0, keepCount);
    }

    double sumR = 0.0;
    double sumG = 0.0;
    double sumB = 0.0;
    for (final px in working) {
      sumR += px.r;
      sumG += px.g;
      sumB += px.b;
    }
    final int n = working.length;
    return Color.fromARGB(
      255,
      (sumR / n).round().clamp(0, 255),
      (sumG / n).round().clamp(0, 255),
      (sumB / n).round().clamp(0, 255),
    );
  }

  static Color? _extractMostChromaticColor(
    Uint8List rgba,
    int width,
    int height,
  ) {
    const int bucketCount = 24;
    final List<double> weights = List<double>.filled(bucketCount, 0.0);
    final List<double> sumR = List<double>.filled(bucketCount, 0.0);
    final List<double> sumG = List<double>.filled(bucketCount, 0.0);
    final List<double> sumB = List<double>.filled(bucketCount, 0.0);
    final List<double> count = List<double>.filled(bucketCount, 0.0);

    final int totalPixels = width * height;
    for (int i = 0; i < totalPixels; i++) {
      final int offset = i * 4;
      if (offset + 3 >= rgba.length) break;
      final int r = rgba[offset];
      final int g = rgba[offset + 1];
      final int b = rgba[offset + 2];
      final HSVColor hsv = HSVColor.fromColor(Color.fromARGB(255, r, g, b));
      if (hsv.saturation < 0.20 || hsv.value < 0.15 || hsv.value > 0.95) {
        continue;
      }
      final int bucket = (hsv.hue / (360.0 / bucketCount)).floor().clamp(
        0,
        bucketCount - 1,
      );
      final double w = hsv.saturation * hsv.value;
      weights[bucket] += w;
      sumR[bucket] += r;
      sumG[bucket] += g;
      sumB[bucket] += b;
      count[bucket] += 1.0;
    }

    int bestBucket = -1;
    double bestWeight = 0.0;
    for (int i = 0; i < bucketCount; i++) {
      if (weights[i] > bestWeight) {
        bestWeight = weights[i];
        bestBucket = i;
      }
    }
    if (bestBucket < 0 || count[bestBucket] <= 0.0) return null;

    final double n = count[bestBucket];
    return Color.fromARGB(
      255,
      (sumR[bestBucket] / n).round().clamp(0, 255),
      (sumG[bestBucket] / n).round().clamp(0, 255),
      (sumB[bestBucket] / n).round().clamp(0, 255),
    );
  }

  void clear() {
    _cache.clear();
    _inFlight.clear();
  }
}

/// 大屏融合封面三层合成背景组件：
/// 1. 底层：双色/三段近远端线性氛围渐变；
/// 2. 中层：离屏预模糊柔焦羽化衔接带（零实时模糊）；
/// 3. 上层：7 段 smoothstep 非线性渐隐清晰贴边封面。
class BlendedArtworkBackground extends ConsumerStatefulWidget {
  const BlendedArtworkBackground({
    super.key,
    required this.songKey,
    required this.isLandscape,
    required this.isLyricsMode,
    required this.animateLyricsTransition,
    required this.showLandscapeLeftScrim,
    this.cachedBytes,
    this.artworkPath,
    this.onTopLeftBrightnessChanged,
  });

  final String songKey;
  final bool isLandscape;
  final bool isLyricsMode;
  final bool animateLyricsTransition;
  final bool showLandscapeLeftScrim;
  final Uint8List? cachedBytes;
  final String? artworkPath;

  /// 当左上角区域（返回按钮下方）是否处于高亮背景的状态变化时触发。
  final ValueChanged<bool>? onTopLeftBrightnessChanged;

  @override
  ConsumerState<BlendedArtworkBackground> createState() =>
      _BlendedArtworkBackgroundState();
}

class _BlendedArtworkBackgroundState
    extends ConsumerState<BlendedArtworkBackground> {
  BlendedArtworkEdgeSample? _edgeSample;
  String? _activeSampleKey;
  Uint8List? _fingerprintSource;
  String? _fingerprintValue;
  bool? _lastReportedTopLeftBright;

  void _reportTopLeftBrightness(bool isBright) {
    final callback = widget.onTopLeftBrightnessChanged;
    if (callback == null || _lastReportedTopLeftBright == isBright) return;
    _lastReportedTopLeftBright = isBright;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onTopLeftBrightnessChanged?.call(isBright);
    });
  }

  @override
  void initState() {
    super.initState();
    _scheduleEdgeSample();
  }

  @override
  void didUpdateWidget(BlendedArtworkBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.songKey != oldWidget.songKey ||
        widget.cachedBytes != oldWidget.cachedBytes ||
        widget.artworkPath != oldWidget.artworkPath) {
      _scheduleEdgeSample();
    }
  }

  String _resolveSampleKey() {
    final Uint8List? bytes = widget.cachedBytes;
    final String signature;
    if (bytes != null && bytes.isNotEmpty) {
      if (!identical(bytes, _fingerprintSource)) {
        _fingerprintSource = bytes;
        _fingerprintValue = artworkBytesSignature(bytes);
      }
      signature = _fingerprintValue!;
    } else {
      signature = artworkFileSignature(widget.artworkPath) ?? 'no_cover';
    }
    return '${widget.songKey}_$signature';
  }

  void _scheduleEdgeSample() {
    final bool hasCover =
        (widget.cachedBytes != null && widget.cachedBytes!.isNotEmpty) ||
        (widget.artworkPath != null && widget.artworkPath!.isNotEmpty);
    if (!hasCover) {
      _activeSampleKey = null;
      _edgeSample = null;
      return;
    }

    final String key = _resolveSampleKey();
    _activeSampleKey = key;

    final cached = BlendedArtworkEdgeSampler.instance.getCached(key);
    if (cached != null) {
      _edgeSample = cached;
      return;
    }

    BlendedArtworkEdgeSampler.instance
        .getOrSample(
          key: key,
          artworkBytes: widget.cachedBytes,
          artworkPath: widget.artworkPath,
        )
        .then((sample) {
          if (!mounted || _activeSampleKey != key) return;
          setState(() {
            _edgeSample = sample;
          });
        });
  }

  Widget _buildCrispArtwork(BuildContext context) {
    final bool isLowMidEnd = ref.read(isLowMidEndDeviceProvider);
    final int cacheWidth = PlaybackArtworkTuning.calculateCoverCacheWidth(
      context,
      isLowMidEnd: isLowMidEnd,
    );

    if (widget.cachedBytes != null && widget.cachedBytes!.isNotEmpty) {
      return Image.memory(
        widget.cachedBytes!,
        width: double.infinity,
        height: double.infinity,
        cacheWidth: cacheWidth,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      );
    }
    if (widget.artworkPath != null && widget.artworkPath!.isNotEmpty) {
      return Image.file(
        File(widget.artworkPath!),
        width: double.infinity,
        height: double.infinity,
        cacheWidth: cacheWidth,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final themeColors = ref.watch(audioCurrentThemeColorsMapProvider);
    final dynamicStart = ref.watch(audioDynamicStartColorProvider);

    final Color? edgeColor = widget.isLandscape
        ? _edgeSample?.rightEdgeColor
        : _edgeSample?.bottomEdgeColor;
    final Color? fallbackAccent =
        _edgeSample?.mostChromaticColor ?? dynamicStart;

    final BlendedArtworkPalette targetPalette = BlendedArtworkPalette.resolve(
      edgeColor: edgeColor,
      themeColors: themeColors,
      fallbackAccent: fallbackAccent,
    );

    final bool hasCover =
        (widget.cachedBytes != null && widget.cachedBytes!.isNotEmpty) ||
        (widget.artworkPath != null && widget.artworkPath!.isNotEmpty);

    // 竖屏歌词模式（方案 B）：贴边封面与柔焦层平滑淡出为双色氛围底色。
    final double artworkLayerOpacity =
        (!widget.isLandscape && widget.isLyricsMode) ? 0.0 : 1.0;

    final double effectiveTopLeftLuminance;
    if (!hasCover) {
      effectiveTopLeftLuminance = 0.0;
    } else if (artworkLayerOpacity == 0.0) {
      effectiveTopLeftLuminance = BlendedArtworkEdgeSampler.perceivedLuminance(
        targetPalette.seamColor,
      );
    } else {
      effectiveTopLeftLuminance = _edgeSample?.topLeftLuminance ?? 0.0;
    }
    _reportTopLeftBrightness(
      effectiveTopLeftLuminance >=
          kBlendedArtworkLightForegroundLuminanceThreshold,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double height = constraints.maxHeight;

        final double coverExtent = widget.isLandscape
            ? math.min(height, width * 0.56)
            : math.min(width * 1.02, height * 0.50);
        final double blurExtent = widget.isLandscape
            ? math.min(width, coverExtent * 1.16)
            : math.min(height, coverExtent * 1.16);
        final double seamStop = widget.isLandscape
            ? (width > 0 ? (coverExtent / width).clamp(0.28, 0.72) : 0.55)
            : (height > 0 ? (coverExtent / height).clamp(0.28, 0.72) : 0.50);

        final Alignment beginAlign = widget.isLandscape
            ? Alignment.centerLeft
            : Alignment.topCenter;
        final Alignment endAlign = widget.isLandscape
            ? Alignment.centerRight
            : Alignment.bottomCenter;

        return Stack(
          fit: StackFit.expand,
          children: [
            // 1. 底层：双色/三段近远端氛围线性渐变
            TweenAnimationBuilder<BlendedArtworkPalette>(
              tween: _BlendedPaletteTween(end: targetPalette),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              builder: (context, palette, _) {
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: beginAlign,
                      end: endAlign,
                      stops: [0.0, seamStop, 1.0],
                      colors: [
                        palette.seamColor,
                        palette.settledNearColor,
                        palette.farColor,
                      ],
                    ),
                  ),
                );
              },
            ),

            // 2. 中层（柔焦羽化衔接带） + 3. 上层（清晰贴边封面）
            Positioned.fill(
              child: AnimatedOpacity(
                duration: widget.animateLyricsTransition
                    ? PlaybackHeroCardUiTuning.transitionDuration
                    : Duration.zero,
                curve: Curves.fastOutSlowIn,
                opacity: artworkLayerOpacity,
                child: hasCover
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned(
                            top: 0,
                            left: 0,
                            width: widget.isLandscape ? blurExtent : width,
                            height: widget.isLandscape ? height : blurExtent,
                            child: ShaderMask(
                              blendMode: BlendMode.dstIn,
                              shaderCallback: (rect) {
                                return LinearGradient(
                                  begin: beginAlign,
                                  end: endAlign,
                                  stops: const [0.0, 0.45, 0.70, 0.88, 1.0],
                                  colors: [
                                    Colors.black,
                                    Colors.black,
                                    Colors.black.withValues(alpha: 0.62),
                                    Colors.black.withValues(alpha: 0.18),
                                    Colors.transparent,
                                  ],
                                ).createShader(rect);
                              },
                              child: StaticBlurredArtwork(
                                key: ValueKey(
                                  'blended_blur_${widget.songKey}',
                                ),
                                songKey: widget.songKey,
                                cachedBytes: widget.cachedBytes,
                                artworkPath: widget.artworkPath,
                                blurSigma: 26.0,
                                fallback: const SizedBox.shrink(),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            left: 0,
                            width: widget.isLandscape ? coverExtent : width,
                            height: widget.isLandscape ? height : coverExtent,
                            child: ShaderMask(
                              blendMode: BlendMode.dstIn,
                              shaderCallback: (rect) {
                                // 7 段 smoothstep 缓动曲线，消除线性渐变起止处的视觉折痕。
                                return LinearGradient(
                                  begin: beginAlign,
                                  end: endAlign,
                                  stops: const [
                                    0.0,
                                    0.66,
                                    0.72,
                                    0.79,
                                    0.86,
                                    0.93,
                                    1.0,
                                  ],
                                  colors: [
                                    Colors.black,
                                    Colors.black,
                                    Colors.black.withValues(alpha: 0.90),
                                    Colors.black.withValues(alpha: 0.68),
                                    Colors.black.withValues(alpha: 0.38),
                                    Colors.black.withValues(alpha: 0.13),
                                    Colors.transparent,
                                  ],
                                ).createShader(rect);
                              },
                              child: _buildCrispArtwork(context),
                            ),
                          ),
                        ],
                      )
                    : Align(
                        alignment: widget.isLandscape
                            ? Alignment.centerLeft
                            : Alignment.topCenter,
                        child: SizedBox(
                          width: widget.isLandscape ? coverExtent : width,
                          height: widget.isLandscape ? height : coverExtent,
                          child: Center(
                            child: Icon(
                              AppIcons.pick(AppIcons.song, Icons.music_note),
                              size: math.min(coverExtent * 0.28, 128.0),
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                        ),
                      ),
              ),
            ),

            // 4. 横屏歌词模式左下角局部控件衬底（与左侧控制栏显隐同步，横向贴合封面范围）
            if (widget.isLandscape)
              Positioned(
                left: 0,
                bottom: 0,
                width: coverExtent,
                height: height * 0.46,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    opacity: widget.showLandscapeLeftScrim ? 1.0 : 0.0,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (rect) {
                        return LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          stops: const [
                            0.0,
                            0.66,
                            0.72,
                            0.79,
                            0.86,
                            0.93,
                            1.0,
                          ],
                          colors: [
                            Colors.black,
                            Colors.black,
                            Colors.black.withValues(alpha: 0.90),
                            Colors.black.withValues(alpha: 0.68),
                            Colors.black.withValues(alpha: 0.38),
                            Colors.black.withValues(alpha: 0.13),
                            Colors.transparent,
                          ],
                        ).createShader(rect);
                      },
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            stops: const [0.0, 0.55, 1.0],
                            colors: [
                              Colors.black.withValues(alpha: 0.68),
                              Colors.black.withValues(alpha: 0.38),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _BlendedPaletteTween extends Tween<BlendedArtworkPalette> {
  _BlendedPaletteTween({required BlendedArtworkPalette end})
    : super(begin: end, end: end);

  @override
  BlendedArtworkPalette lerp(double t) {
    final BlendedArtworkPalette start =
        begin ?? end ?? BlendedArtworkPalette.defaultPalette;
    final BlendedArtworkPalette target = end ?? start;
    return BlendedArtworkPalette.lerp(start, target, t);
  }
}
