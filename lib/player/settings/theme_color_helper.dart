import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ThemeColorHelper {
  /// 元数据键：记录当前配色来源（写入 JSON blob，值为字符串，会被 [blobToColors] 自然忽略）。
  static const String paletteSourceKey = '__paletteSource';

  /// 配色来源值：由 AI 配色建议生成并锁定，自动扫描/重算不得覆盖。
  static const String paletteSourceAi = 'ai';

  /// 融合封面横屏近端 / 远端 AI 配色键。
  static const String blendedLandscapeNearKey = 'blendedLandscapeNear';
  static const String blendedLandscapeFarKey = 'blendedLandscapeFar';

  /// 融合封面竖屏近端 / 远端 AI 配色键。
  static const String blendedPortraitNearKey = 'blendedPortraitNear';
  static const String blendedPortraitFarKey = 'blendedPortraitFar';

  static Uint8List colorsMapToBlob(
    Map<String, Color> colorsMap, {
    String? source,
  }) {
    final jsonMap = <String, dynamic>{};
    for (final entry in colorsMap.entries) {
      jsonMap[entry.key] = entry.value.toARGB32();
    }
    if (source != null && source.isNotEmpty) {
      jsonMap[paletteSourceKey] = source;
    }
    final jsonStr = jsonEncode(jsonMap);
    return Uint8List.fromList(utf8.encode(jsonStr));
  }

  /// 读取配色 blob 中的来源标记（例如 [paletteSourceAi]）；若无或解析失败则返回 `null`。
  static String? readPaletteSource(Uint8List? blob) {
    if (blob == null || blob.isEmpty) return null;
    try {
      final jsonStr = utf8.decode(blob);
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map) {
        final raw = decoded[paletteSourceKey];
        if (raw is String && raw.isNotEmpty) {
          return raw;
        }
      }
    } catch (_) {}
    return null;
  }

  /// 判断配色 blob 是否为 AI 锁定配色。
  static bool isAiLockedPaletteBlob(Uint8List? blob) =>
      readPaletteSource(blob) == paletteSourceAi;

  static Map<String, Color> blobToColors(Uint8List blob) {
    try {
      final jsonStr = utf8.decode(blob);
      final Map<String, dynamic> decoded = jsonDecode(jsonStr);
      final Map<String, Color> colors = {};

      decoded.forEach((key, value) {
        if (value is int) {
          colors[key] = Color(value);
        }
      });
      return colors;
    } catch (e) {
      return {};
    }
  }

  static Color? resolveMeshColor(
    Map<String, Color> colorsMap,
    List<String> keys, {
    Color? fallback,
  }) {
    for (final key in keys) {
      final color = colorsMap[key];
      if (color != null) return color;
    }
    return fallback;
  }

  static List<Color> resolveMeshColors(
    Map<String, Color> themeColors, {
    Color? dynamicStartColor,
    Color? dynamicEndColor,
  }) {
    if (themeColors.containsKey('mesh1') &&
        themeColors.containsKey('mesh2') &&
        themeColors.containsKey('mesh3') &&
        themeColors.containsKey('mesh4')) {
      return <Color>[
        themeColors['mesh1']!,
        themeColors['mesh2']!,
        themeColors['mesh3']!,
        themeColors['mesh4']!,
      ];
    }

    final color1 = resolveMeshColor(themeColors, const [
      'dominant',
      'vibrant',
    ], fallback: dynamicStartColor ?? Colors.white)!;
    final color2 = resolveMeshColor(themeColors, const [
      'vibrant',
      'muted',
    ], fallback: dynamicEndColor ?? Colors.black)!;
    final color3 = resolveMeshColor(themeColors, const [
      'lightVibrant',
      'lightMuted',
      'muted',
    ], fallback: dynamicStartColor ?? color2)!;
    final color4 = resolveMeshColor(themeColors, const [
      'darkVibrant',
      'darkMuted',
      'muted',
    ], fallback: dynamicEndColor ?? color2)!;

    return [color1, color2, color3, color4];
  }

  static double hueDistance(Color a, Color b) {
    final hueA = HSVColor.fromColor(a).hue;
    final hueB = HSVColor.fromColor(b).hue;
    final diff = (hueA - hueB).abs();
    return diff > 180.0 ? 360.0 - diff : diff;
  }

  static double hueSpread(Color color1, List<Color> otherColors) {
    var total = 0.0;
    for (final color in otherColors) {
      total += hueDistance(color1, color);
    }
    return total;
  }

  static const double defaultHueSpreadThreshold = 888888810.0;
  static bool shouldRebuildPalette(
    List<Color> colors, {
    double threshold = defaultHueSpreadThreshold,
  }) {
    if (colors.length < 4) return false;
    final spread = hueSpread(colors.first, colors.sublist(1));
    return spread > threshold;
  }

  /// 计算流变背景在自动暗色层模式下的透明度。
  ///
  /// 根据当前主题色彩中的最高相对亮度，自适应调整遮罩不透明度：
  /// - 若最高相对亮度 <= 0.22（画面全为深暗色调），返回 0.0（完全不加暗色层）；
  /// - 若最高相对亮度 >= 0.55（画面含有亮浅色或高光），返回基准 [targetOpacity]；
  /// - 位于两者之间时，进行平滑线性过渡。
  static double calculateAutoMeshDarkOpacity(
    List<Color> colors, {
    double targetOpacity = 0.30,
  }) {
    if (colors.isEmpty) return targetOpacity;
    double maxLuminance = 0.0;
    for (final color in colors) {
      final lum = color.computeLuminance();
      if (lum > maxLuminance) {
        maxLuminance = lum;
      }
    }
    const double lowerThreshold = 0.22;
    const double upperThreshold = 0.55;
    if (maxLuminance <= lowerThreshold) return 0.0;
    if (maxLuminance >= upperThreshold) return targetOpacity;
    final t =
        (maxLuminance - lowerThreshold) / (upperThreshold - lowerThreshold);
    return targetOpacity * t;
  }
}
