import 'dart:async';
import 'dart:collection';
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
import 'package:vynody/widgets/playback/video_cover_view.dart';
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

  /// AI 融合封面配色的相对亮度上限（相较算法模式的 0.44 适度放宽，以保留亮调通透感同时防止纯白吞字）。
  static const double aiCustomMaxLuminance = 1;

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
  ///
  /// 若 [themeColors] 中包含对应方向的 AI 融合封面色键，则保留真实采样的
  /// [seamColor] 用于零色差咬合，并使用 AI 配色作为近端底色与远端氛围色
  /// （仍会经过亮度上限夹取以保障白色文字可读性）。
  factory BlendedArtworkPalette.resolve({
    required Color? edgeColor,
    required Map<String, Color> themeColors,
    Color? fallbackAccent,
    bool isLandscape = true,
  }) {
    final Color seamColor = (edgeColor ?? defaultPalette.seamColor).withAlpha(
      255,
    );
    final Color? customNear = isLandscape
        ? themeColors[ThemeColorHelper.blendedLandscapeNearKey]
        : themeColors[ThemeColorHelper.blendedPortraitNearKey];
    final Color? customFar = isLandscape
        ? themeColors[ThemeColorHelper.blendedLandscapeFarKey]
        : themeColors[ThemeColorHelper.blendedPortraitFarKey];
    if (customNear != null && customFar != null) {
      return BlendedArtworkPalette(
        seamColor: seamColor,
        settledNearColor: clampLuminanceMax(customNear, aiCustomMaxLuminance),
        farColor: clampLuminanceMax(customFar, aiCustomMaxLuminance),
      );
    }

    final double seamLum = seamColor.computeLuminance();
    final HSVColor seamHsv = HSVColor.fromColor(seamColor);

    final Color settledNearColor = seamLum > 0.48
        ? clampLuminanceMax(seamColor, 0.40)
        : seamColor;

    final List<Color?> candidates = <Color?>[
      themeColors['vibrant'],
      themeColors['lightVibrant'],
      themeColors[ThemeColorHelper.algoMesh2Key] ?? themeColors['mesh2'],
      themeColors['muted'],
      themeColors['darkVibrant'],
      themeColors[ThemeColorHelper.algoMesh1Key] ?? themeColors['mesh1'],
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

/// 计算融合封面「柔焦羽化衔接带」的 5 段线性渐变 alpha（与原 ShaderMask 一致）。
@visibleForTesting
const List<double> kBlendedBlurMaskStops = <double>[0.0, 0.45, 0.70, 0.88, 1.0];

@visibleForTesting
const List<double> kBlendedBlurMaskAlphas = <double>[
  1.0,
  1.0,
  0.62,
  0.18,
  0.0,
];

/// 计算融合封面「清晰贴边封面」的 7 段 smoothstep 渐变 alpha（与原 ShaderMask 一致）。
@visibleForTesting
const List<double> kBlendedCrispMaskStops = <double>[
  0.0,
  0.66,
  0.72,
  0.79,
  0.86,
  0.93,
  1.0,
];

@visibleForTesting
const List<double> kBlendedCrispMaskAlphas = <double>[
  1.0,
  1.0,
  0.90,
  0.68,
  0.38,
  0.13,
  0.0,
];

/// 按背景三段线性渐变的 [seamStop] 采样指定归一化位置 [positionFraction] 处的背景色。
@visibleForTesting
Color sampleBlendedBackgroundColorAt({
  required BlendedArtworkPalette palette,
  required double seamStop,
  required double positionFraction,
}) {
  final double pos = positionFraction.clamp(0.0, 1.0);
  if (pos <= seamStop) {
    final double t = seamStop > 0.0 ? (pos / seamStop).clamp(0.0, 1.0) : 1.0;
    return Color.lerp(palette.seamColor, palette.settledNearColor, t) ??
        palette.settledNearColor;
  }
  final double tailSpan = 1.0 - seamStop;
  final double t =
      tailSpan > 0.0 ? ((pos - seamStop) / tailSpan).clamp(0.0, 1.0) : 1.0;
  return Color.lerp(palette.settledNearColor, palette.farColor, t) ??
      palette.farColor;
}

/// 生成视频封面上方「顶层渐隐遮罩」的颜色序列，像素级等价于原 `dstIn` 羽化。
@visibleForTesting
List<Color> buildBlendedVideoFeatherOverlayColors({
  required BlendedArtworkPalette palette,
  required double seamStop,
  required double coverExtentRatio,
}) {
  return List<Color>.generate(kBlendedCrispMaskStops.length, (i) {
    final double pos = (kBlendedCrispMaskStops[i] * coverExtentRatio).clamp(
      0.0,
      1.0,
    );
    final Color bg = sampleBlendedBackgroundColorAt(
      palette: palette,
      seamStop: seamStop,
      positionFraction: pos,
    );
    final double overlayAlpha = (1.0 - kBlendedCrispMaskAlphas[i]).clamp(
      0.0,
      1.0,
    );
    return bg.withValues(alpha: overlayAlpha);
  }, growable: false);
}

/// 生成略微越过视频封面边界（`+2dp`）并在边界内侧 [edgeInset] 完成羽化的顶层渐隐遮罩，
/// 以纯实色背景梯度完全覆盖桌面端分数像素 / `Texture` 边界取整可能产生的 1px 接缝。
@visibleForTesting
({List<double> stops, List<Color> colors}) buildBlendedVideoFeatherOverlay({
  required BlendedArtworkPalette palette,
  required double seamStop,
  required double coverExtent,
  required double overlayExtent,
  required double totalExtent,
  double edgeInset = 1.5,
}) {
  final double safeTotal = totalExtent > 0.0 ? totalExtent : 1.0;
  final double safeOverlay = overlayExtent > 0.0 ? overlayExtent : 1.0;
  final double featherEndExtent = math.max(0.0, coverExtent - edgeInset);
  final double featherEndStop = (featherEndExtent / safeOverlay).clamp(0.0, 1.0);

  final List<double> stops = <double>[];
  final List<Color> colors = <Color>[];
  for (int i = 0; i < kBlendedCrispMaskStops.length; i++) {
    final double stop = kBlendedCrispMaskStops[i] * featherEndStop;
    final double pos = ((stop * safeOverlay) / safeTotal).clamp(0.0, 1.0);
    final Color bg = sampleBlendedBackgroundColorAt(
      palette: palette,
      seamStop: seamStop,
      positionFraction: pos,
    );
    final double overlayAlpha = (1.0 - kBlendedCrispMaskAlphas[i]).clamp(
      0.0,
      1.0,
    );
    stops.add(stop);
    colors.add(bg.withValues(alpha: overlayAlpha));
  }

  if (coverExtent > featherEndExtent && coverExtent < safeOverlay) {
    final double seamOverlayStop = (coverExtent / safeOverlay).clamp(
      featherEndStop,
      1.0,
    );
    if (seamOverlayStop > stops.last + 1e-6 && seamOverlayStop < 1.0 - 1e-6) {
      final Color seamBg = sampleBlendedBackgroundColorAt(
        palette: palette,
        seamStop: seamStop,
        positionFraction: (coverExtent / safeTotal).clamp(0.0, 1.0),
      );
      stops.add(seamOverlayStop);
      colors.add(seamBg.withValues(alpha: 1.0));
    }
  }

  if (stops.last < 1.0 - 1e-6) {
    final Color endBg = sampleBlendedBackgroundColorAt(
      palette: palette,
      seamStop: seamStop,
      positionFraction: (safeOverlay / safeTotal).clamp(0.0, 1.0),
    );
    stops.add(1.0);
    colors.add(endBg.withValues(alpha: 1.0));
  }

  return (stops: stops, colors: colors);
}

/// 计算横屏左下角控件衬底 scrim 在归一化坐标 `(x, y)` 处的透明度（`y=0` 为顶部，`y=1` 为底部）。
@visibleForTesting
double sampleBlendedScrimAlpha(double x, double y) {
  double lerpStops(double t, List<double> stops, List<double> values) {
    final double clamped = t.clamp(0.0, 1.0);
    for (int i = 0; i < stops.length - 1; i++) {
      final double s0 = stops[i];
      final double s1 = stops[i + 1];
      if (clamped <= s1) {
        final double span = s1 - s0;
        final double localT = span > 0 ? (clamped - s0) / span : 0.0;
        return values[i] + (values[i + 1] - values[i]) * localT;
      }
    }
    return values.last;
  }

  // 垂直方向：底部 0.68 -> 距底 55% 处 0.38 -> 顶部 0.0
  final double vAlpha = lerpStops(
    1.0 - y,
    const <double>[0.0, 0.55, 1.0],
    const <double>[0.68, 0.38, 0.0],
  );
  // 水平方向：复用清晰封面的 7 段 smoothstep 羽化曲线
  final double hAlpha = lerpStops(
    x,
    kBlendedCrispMaskStops,
    kBlendedCrispMaskAlphas,
  );
  return (vAlpha * hAlpha).clamp(0.0, 1.0);
}

/// 生成 64×64 纯黑预乘 Alpha 衬底图（RGBA8888，显存约 16KB），
/// 彻底消除左下角 scrim 的实时 `ShaderMask` / `saveLayer`。
@visibleForTesting
Uint8List buildBlendedScrimRgbaBytes({int width = 64, int height = 64}) {
  final Uint8List rgba = Uint8List(width * height * 4);
  for (int y = 0; y < height; y++) {
    final double ny = height > 1 ? y / (height - 1) : 0.0;
    for (int x = 0; x < width; x++) {
      final double nx = width > 1 ? x / (width - 1) : 0.0;
      final int alpha = (sampleBlendedScrimAlpha(nx, ny) * 255.0).round().clamp(
        0,
        255,
      );
      final int offset = (y * width + x) * 4;
      // RGB 全为 0，预乘与非预乘字节完全一致
      rgba[offset + 3] = alpha;
    }
  }
  return rgba;
}

/// 融合封面离屏羽化纹理缓存器。
///
/// 将「柔焦衔接带」「清晰贴边封面」「横屏左下角 scrim」的 `BlendMode.dstIn`
/// 渐变遮罩在离屏 `PictureRecorder` 中**一次性烘焙**进 `ui.Image`，
/// 播放页进入/退出动画及每帧合成时均只需普通纹理贴图绘制（0 次实时 `saveLayer`）。
class BlendedArtworkMaskCache {
  BlendedArtworkMaskCache._();

  static final BlendedArtworkMaskCache instance = BlendedArtworkMaskCache._();

  static const int _maxBlurredEntries = 12;
  static const int _maxCrispEntries = 8;
  static const int _scrimSize = 64;

  final LinkedHashMap<String, ui.Image> _blurredCache =
      LinkedHashMap<String, ui.Image>();
  final LinkedHashMap<String, ui.Image> _crispCache =
      LinkedHashMap<String, ui.Image>();
  final Map<String, Future<ui.Image?>> _inFlightBlurred = {};
  final Map<String, Future<ui.Image?>> _inFlightCrisp = {};

  ui.Image? _scrimImage;
  Future<ui.Image?>? _scrimFuture;

  static bool _isAlive(ui.Image image) {
    try {
      return image.width > 0;
    } catch (_) {
      return false;
    }
  }

  ui.Image? getCachedBlurred(String key) {
    final image = _blurredCache[key];
    if (image != null) {
      if (_isAlive(image)) {
        _blurredCache.remove(key);
        _blurredCache[key] = image;
        return image;
      }
      _blurredCache.remove(key);
    }
    return null;
  }

  ui.Image? getCachedCrisp(String key) {
    final image = _crispCache[key];
    if (image != null) {
      if (_isAlive(image)) {
        _crispCache.remove(key);
        _crispCache[key] = image;
        return image;
      }
      _crispCache.remove(key);
    }
    return null;
  }

  ui.Image? getCachedScrim() {
    final img = _scrimImage;
    if (img != null && _isAlive(img)) return img;
    return null;
  }

  Future<ui.Image?> getOrCreateScrim() {
    final cached = getCachedScrim();
    if (cached != null) return Future.value(cached);
    final pending = _scrimFuture;
    if (pending != null) return pending;

    final completer = Completer<ui.Image?>();
    _scrimFuture = completer.future;
    final rgba = buildBlendedScrimRgbaBytes(
      width: _scrimSize,
      height: _scrimSize,
    );
    ui.decodeImageFromPixels(
      rgba,
      _scrimSize,
      _scrimSize,
      ui.PixelFormat.rgba8888,
      (ui.Image image) {
        _scrimImage = image;
        _scrimFuture = null;
        if (!completer.isCompleted) {
          completer.complete(image);
        }
      },
    );
    return completer.future;
  }

  Future<ui.Image?> getOrBakeBlurred({
    required String cacheKey,
    required String rasterizerKey,
    required bool isLandscape,
    Uint8List? artworkBytes,
    String? artworkPath,
    double blurSigma = 26.0,
  }) async {
    final cached = getCachedBlurred(cacheKey);
    if (cached != null) return cached;

    final pending = _inFlightBlurred[cacheKey];
    if (pending != null) return pending;

    final future = _bakeBlurred(
      cacheKey: cacheKey,
      rasterizerKey: rasterizerKey,
      isLandscape: isLandscape,
      artworkBytes: artworkBytes,
      artworkPath: artworkPath,
      blurSigma: blurSigma,
    );
    _inFlightBlurred[cacheKey] = future;
    try {
      return await future;
    } finally {
      _inFlightBlurred.remove(cacheKey);
    }
  }

  Future<ui.Image?> _bakeBlurred({
    required String cacheKey,
    required String rasterizerKey,
    required bool isLandscape,
    Uint8List? artworkBytes,
    String? artworkPath,
    required double blurSigma,
  }) async {
    try {
      final ui.Image? blurred = await BlurredArtworkRasterizer.instance
          .getOrRasterize(
            key: rasterizerKey,
            artworkBytes: artworkBytes,
            artworkPath: artworkPath,
            blurSigma: blurSigma,
          );
      if (blurred == null || !_isAlive(blurred)) return null;

      final ui.Image masked = await _applyLinearMask(
        source: blurred,
        targetWidth: blurred.width,
        targetHeight: blurred.height,
        isLandscape: isLandscape,
        stops: kBlendedBlurMaskStops,
        alphas: kBlendedBlurMaskAlphas,
        filterQuality: FilterQuality.low,
      );
      _insert(_blurredCache, cacheKey, masked, _maxBlurredEntries);
      return masked;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[BlendedArtworkMaskCache] bakeBlurred failed: $e');
      }
      return null;
    }
  }

  Future<ui.Image?> getOrBakeCrisp({
    required String cacheKey,
    required bool isLandscape,
    required int targetWidth,
    required int targetHeight,
    Uint8List? artworkBytes,
    String? artworkPath,
  }) async {
    final cached = getCachedCrisp(cacheKey);
    if (cached != null) return cached;

    final pending = _inFlightCrisp[cacheKey];
    if (pending != null) return pending;

    final future = _bakeCrisp(
      cacheKey: cacheKey,
      isLandscape: isLandscape,
      targetWidth: targetWidth,
      targetHeight: targetHeight,
      artworkBytes: artworkBytes,
      artworkPath: artworkPath,
    );
    _inFlightCrisp[cacheKey] = future;
    try {
      return await future;
    } finally {
      _inFlightCrisp.remove(cacheKey);
    }
  }

  Future<ui.Image?> _bakeCrisp({
    required String cacheKey,
    required bool isLandscape,
    required int targetWidth,
    required int targetHeight,
    Uint8List? artworkBytes,
    String? artworkPath,
  }) async {
    ui.Image? source;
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
      final int origW = descriptor.width;
      final int origH = descriptor.height;
      final int maxEdge = math.max(targetWidth, targetHeight).clamp(64, 1024);

      int decodeW;
      int decodeH;
      if (origW >= origH && origW > 0) {
        decodeW = math.min(origW, maxEdge);
        decodeH = (origH * decodeW / origW).round().clamp(1, origH);
      } else if (origH > 0) {
        decodeH = math.min(origH, maxEdge);
        decodeW = (origW * decodeH / origH).round().clamp(1, origW);
      } else {
        decodeW = maxEdge;
        decodeH = maxEdge;
      }

      final codec = await descriptor.instantiateCodec(
        targetWidth: decodeW,
        targetHeight: decodeH,
      );
      final frame = await codec.getNextFrame();
      source = frame.image;

      final ui.Image masked = await _applyLinearMask(
        source: source,
        targetWidth: targetWidth.clamp(64, 1024),
        targetHeight: targetHeight.clamp(64, 1024),
        isLandscape: isLandscape,
        stops: kBlendedCrispMaskStops,
        alphas: kBlendedCrispMaskAlphas,
        filterQuality: FilterQuality.medium,
      );
      _insert(_crispCache, cacheKey, masked, _maxCrispEntries);
      return masked;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[BlendedArtworkMaskCache] bakeCrisp failed: $e');
      }
      return null;
    } finally {
      source?.dispose();
    }
  }

  static Future<ui.Image> _applyLinearMask({
    required ui.Image source,
    required int targetWidth,
    required int targetHeight,
    required bool isLandscape,
    required List<double> stops,
    required List<double> alphas,
    required FilterQuality filterQuality,
  }) async {
    final Size srcSize = Size(source.width.toDouble(), source.height.toDouble());
    final Size dstSize = Size(targetWidth.toDouble(), targetHeight.toDouble());
    final FittedSizes fitted = applyBoxFit(BoxFit.cover, srcSize, dstSize);
    final Rect srcRect = Alignment.center.inscribe(
      fitted.source,
      Offset.zero & srcSize,
    );
    final Rect dstRect = Alignment.center.inscribe(
      fitted.destination,
      Offset.zero & dstSize,
    );
    final Rect bounds = Offset.zero & dstSize;

    final Offset from = isLandscape
        ? Offset(0, bounds.height * 0.5)
        : Offset(bounds.width * 0.5, 0);
    final Offset to = isLandscape
        ? Offset(bounds.width, bounds.height * 0.5)
        : Offset(bounds.width * 0.5, bounds.height);

    final List<Color> colors = <Color>[
      for (final a in alphas) Color.fromRGBO(0, 0, 0, a),
    ];

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    canvas.saveLayer(bounds, Paint());
    canvas.drawImageRect(
      source,
      srcRect,
      dstRect,
      Paint()..filterQuality = filterQuality,
    );
    canvas.drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.linear(from, to, colors, stops),
    );
    canvas.restore();

    final ui.Picture picture = recorder.endRecording();
    try {
      return await picture.toImage(targetWidth, targetHeight);
    } finally {
      picture.dispose();
    }
  }

  void _insert(
    LinkedHashMap<String, ui.Image> map,
    String key,
    ui.Image image,
    int maxEntries,
  ) {
    final old = map.remove(key);
    if (old != null && !identical(old, image)) {
      old.dispose();
    }
    while (map.length >= maxEntries) {
      final firstKey = map.keys.first;
      final evicted = map.remove(firstKey);
      evicted?.dispose();
    }
    map[key] = image;
  }

  void clear() {
    for (final img in _blurredCache.values) {
      img.dispose();
    }
    _blurredCache.clear();
    for (final img in _crispCache.values) {
      img.dispose();
    }
    _crispCache.clear();
    _inFlightBlurred.clear();
    _inFlightCrisp.clear();
    _scrimImage?.dispose();
    _scrimImage = null;
    _scrimFuture = null;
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
    this.videoCoverPath,
    this.onTopLeftBrightnessChanged,
  });

  final String songKey;
  final bool isLandscape;
  final bool isLyricsMode;
  final bool animateLyricsTransition;
  final bool showLandscapeLeftScrim;
  final Uint8List? cachedBytes;
  final String? artworkPath;
  final String? videoCoverPath;

  /// 当左上角区域（返回按钮下方）是否处于高亮背景的状态变化时触发。
  final ValueChanged<bool>? onTopLeftBrightnessChanged;

  @override
  ConsumerState<BlendedArtworkBackground> createState() =>
      _BlendedArtworkBackgroundState();
}

class _BlendedArtworkBackgroundState
    extends ConsumerState<BlendedArtworkBackground> {
  BlendedArtworkEdgeSample? _edgeSample;
  ui.Image? _blurredMaskedImage;
  ui.Image? _crispMaskedImage;
  ui.Image? _scrimImage;
  String? _activeSampleKey;
  String? _activeBlurredKey;
  String? _activeCrispKey;
  String? _lastCoverSignature;
  Uint8List? _fingerprintSource;
  String? _fingerprintValue;
  bool? _lastReportedTopLeftBright;
  bool _isVideoCoverReady = false;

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
    _lastCoverSignature = _resolveSignature();
    _scheduleEdgeSample();
    _scheduleBlurredMask();
    _ensureScrimImage();
  }

  @override
  void didUpdateWidget(BlendedArtworkBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    final String nextSignature = _resolveSignature();
    final bool signatureChanged = nextSignature != _lastCoverSignature;
    if (signatureChanged) {
      _lastCoverSignature = nextSignature;
      _scheduleEdgeSample();
    }
    if (signatureChanged || widget.isLandscape != oldWidget.isLandscape) {
      _scheduleBlurredMask();
    }
    if (widget.videoCoverPath != oldWidget.videoCoverPath) {
      _isVideoCoverReady = false;
    }
    if (widget.isLandscape && _scrimImage == null) {
      _ensureScrimImage();
    }
  }

  bool get _hasCover =>
      (widget.cachedBytes != null && widget.cachedBytes!.isNotEmpty) ||
      (widget.artworkPath != null && widget.artworkPath!.isNotEmpty);

  String _resolveSignature() {
    final Uint8List? bytes = widget.cachedBytes;
    if (bytes != null && bytes.isNotEmpty) {
      if (!identical(bytes, _fingerprintSource)) {
        _fingerprintSource = bytes;
        _fingerprintValue = artworkBytesSignature(bytes);
      }
      return _fingerprintValue!;
    }
    return artworkFileSignature(widget.artworkPath) ?? 'no_cover';
  }

  String _resolveSampleKey() {
    return _resolveSignature();
  }

  void _ensureScrimImage() {
    if (!widget.isLandscape) return;
    final cached = BlendedArtworkMaskCache.instance.getCachedScrim();
    if (cached != null) {
      _scrimImage = cached;
      return;
    }
    BlendedArtworkMaskCache.instance.getOrCreateScrim().then((img) {
      if (!mounted || img == null) return;
      if (!identical(_scrimImage, img)) {
        setState(() {
          _scrimImage = img;
        });
      }
    });
  }

  void _scheduleBlurredMask() {
    if (!_hasCover) {
      _activeBlurredKey = null;
      _blurredMaskedImage = null;
      return;
    }
    final String signature = _resolveSignature();
    final String rasterizerKey = 'blended_sigma_26_$signature';
    final String orient = widget.isLandscape ? 'h' : 'v';
    final String cacheKey = '${rasterizerKey}_mask_$orient';
    if (_activeBlurredKey == cacheKey && _blurredMaskedImage != null) {
      return;
    }
    _activeBlurredKey = cacheKey;

    final cached = BlendedArtworkMaskCache.instance.getCachedBlurred(cacheKey);
    if (cached != null) {
      _blurredMaskedImage = cached;
      return;
    }

    BlendedArtworkMaskCache.instance
        .getOrBakeBlurred(
          cacheKey: cacheKey,
          rasterizerKey: rasterizerKey,
          isLandscape: widget.isLandscape,
          artworkBytes: widget.cachedBytes,
          artworkPath: widget.artworkPath,
          blurSigma: 26.0,
        )
        .then((image) {
          if (!mounted || _activeBlurredKey != cacheKey || image == null) {
            return;
          }
          setState(() {
            _blurredMaskedImage = image;
          });
        });
  }

  void _scheduleCrispMask({
    required double targetLogicalWidth,
    required double targetLogicalHeight,
    required int maxCacheWidth,
  }) {
    if (!_hasCover || targetLogicalWidth <= 0 || targetLogicalHeight <= 0) {
      _activeCrispKey = null;
      _crispMaskedImage = null;
      return;
    }

    final double rawAspect = targetLogicalWidth / targetLogicalHeight;
    // 以 0.05 步长量化宽高比，避免窗口微调/动画时反复重建缓存
    final int aspectBucket = (rawAspect * 20.0).round().clamp(4, 100);
    final double quantizedAspect = aspectBucket / 20.0;

    final int maxEdge = maxCacheWidth.clamp(128, 1024);
    final int targetW;
    final int targetH;
    if (quantizedAspect >= 1.0) {
      targetW = maxEdge;
      targetH = (maxEdge / quantizedAspect).round().clamp(64, maxEdge);
    } else {
      targetH = maxEdge;
      targetW = (maxEdge * quantizedAspect).round().clamp(64, maxEdge);
    }

    final String signature = _resolveSignature();
    final String orient = widget.isLandscape ? 'h' : 'v';
    final String cacheKey =
        'blended_crisp_${signature}_${orient}_${targetW}x$targetH';
    if (_activeCrispKey == cacheKey && _crispMaskedImage != null) return;
    _activeCrispKey = cacheKey;

    final cached = BlendedArtworkMaskCache.instance.getCachedCrisp(cacheKey);
    if (cached != null) {
      _crispMaskedImage = cached;
      return;
    }

    BlendedArtworkMaskCache.instance
        .getOrBakeCrisp(
          cacheKey: cacheKey,
          isLandscape: widget.isLandscape,
          targetWidth: targetW,
          targetHeight: targetH,
          artworkBytes: widget.cachedBytes,
          artworkPath: widget.artworkPath,
        )
        .then((image) {
          if (!mounted || _activeCrispKey != cacheKey || image == null) return;
          setState(() {
            _crispMaskedImage = image;
          });
        });
  }

  void _scheduleEdgeSample() {
    if (!_hasCover) {
      _activeSampleKey = null;
      _edgeSample = null;
      return;
    }

    final String key = _resolveSampleKey();
    if (_activeSampleKey == key && _edgeSample != null) {
      return;
    }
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
      isLandscape: widget.isLandscape,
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

        final double crispWidth = widget.isLandscape ? coverExtent : width;
        final double crispHeight = widget.isLandscape ? height : coverExtent;
        final bool isLowMidEnd = ref.read(isLowMidEndDeviceProvider);
        final int maxCacheWidth =
            PlaybackArtworkTuning.calculateCoverCacheWidth(
              context,
              isLowMidEnd: isLowMidEnd,
            );
        _scheduleCrispMask(
          targetLogicalWidth: crispWidth,
          targetLogicalHeight: crispHeight,
          maxCacheWidth: maxCacheWidth,
        );

        final ui.Image? blurredMasked = _blurredMaskedImage;
        final ui.Image? crispMasked = _crispMaskedImage;
        final ui.Image? scrimImage = _scrimImage;
        final String? currentVideoPath = widget.videoCoverPath;
        final bool hasVideoCover =
            currentVideoPath != null && currentVideoPath.isNotEmpty;
        final bool hideStaticArtwork = hasVideoCover && _isVideoCoverReady;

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

            // 2. 中层（离屏预羽化柔焦衔接带） + 3. 上层（离屏预羽化清晰贴边封面）
            //    全程 0 个 ShaderMask / 0 次实时 saveLayer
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
                          if (blurredMasked != null)
                            Positioned(
                              top: 0,
                              left: 0,
                              width: widget.isLandscape ? blurExtent : width,
                              height: widget.isLandscape ? height : blurExtent,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 220),
                                opacity: hideStaticArtwork ? 0.0 : 1.0,
                                child: RawImage(
                                  image: blurredMasked,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                  filterQuality: FilterQuality.low,
                                ),
                              ),
                            ),
                          if (crispMasked != null)
                            Positioned(
                              top: 0,
                              left: 0,
                              width: crispWidth,
                              height: crispHeight,
                              child: RawImage(
                                image: crispMasked,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                                filterQuality: FilterQuality.medium,
                              ),
                            ),
                          if (hasVideoCover) ...[
                            Positioned(
                              top: 0,
                              left: 0,
                              width: crispWidth,
                              height: crispHeight,
                              child: IgnorePointer(
                                child: VideoCoverView(
                                  videoPath: currentVideoPath,
                                  fallback: const SizedBox.shrink(),
                                  shouldPlay: artworkLayerOpacity > 0.0,
                                  fit: BoxFit.cover,
                                  onReadyChanged: (ready) {
                                    if (!mounted ||
                                        widget.videoCoverPath !=
                                            currentVideoPath) {
                                      return;
                                    }
                                    if (_isVideoCoverReady != ready) {
                                      setState(
                                        () => _isVideoCoverReady = ready,
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              width: widget.isLandscape
                                  ? math.min(width, crispWidth + 2.0)
                                  : width,
                              height: widget.isLandscape
                                  ? height
                                  : math.min(height, crispHeight + 2.0),
                              child: IgnorePointer(
                                child: TweenAnimationBuilder<
                                  BlendedArtworkPalette
                                >(
                                  tween: _BlendedPaletteTween(
                                    end: targetPalette,
                                  ),
                                  duration: const Duration(milliseconds: 600),
                                  curve: Curves.easeInOut,
                                  builder: (context, palette, _) {
                                    final double totalExtent =
                                        widget.isLandscape ? width : height;
                                    final double overlayExtent =
                                        widget.isLandscape
                                            ? math.min(width, crispWidth + 2.0)
                                            : math.min(
                                                height,
                                                crispHeight + 2.0,
                                              );
                                    final overlay =
                                        buildBlendedVideoFeatherOverlay(
                                          palette: palette,
                                          seamStop: seamStop,
                                          coverExtent: coverExtent,
                                          overlayExtent: overlayExtent,
                                          totalExtent: totalExtent,
                                        );
                                    return DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: beginAlign,
                                          end: endAlign,
                                          stops: overlay.stops,
                                          colors: overlay.colors,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ],
                      )
                    : Align(
                        alignment: widget.isLandscape
                            ? Alignment.centerLeft
                            : Alignment.topCenter,
                        child: SizedBox(
                          width: crispWidth,
                          height: crispHeight,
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

            // 4. 横屏歌词模式左下角局部控件衬底（预生成 64x64 透明渐变纹理，0 次实时 saveLayer）
            if (widget.isLandscape && scrimImage != null)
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
                    child: RawImage(
                      image: scrimImage,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.low,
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
