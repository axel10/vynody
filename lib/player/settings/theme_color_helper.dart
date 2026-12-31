import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// 播放页支持独立配置配色的背景模式。
enum PaletteBackgroundMode { mesh, blended }

/// 单个背景模式当前启用的配色方案类型。
enum PaletteChoice { algorithm, ai, custom }

/// AI 配色方案的明暗基调分组。
enum PaletteTone { dark, bright }

/// 融合封面模式的横/竖屏双色配色组。
@immutable
class BlendedPaletteColors {
  const BlendedPaletteColors({
    required this.landscapeNear,
    required this.landscapeFar,
    required this.portraitNear,
    required this.portraitFar,
  });

  final Color landscapeNear;
  final Color landscapeFar;
  final Color portraitNear;
  final Color portraitFar;

  Map<String, int> toJson() => <String, int>{
    'landscapeNear': landscapeNear.withAlpha(255).toARGB32(),
    'landscapeFar': landscapeFar.withAlpha(255).toARGB32(),
    'portraitNear': portraitNear.withAlpha(255).toARGB32(),
    'portraitFar': portraitFar.withAlpha(255).toARGB32(),
  };

  static BlendedPaletteColors? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final landNear = raw['landscapeNear'];
    final landFar = raw['landscapeFar'];
    final portNear = raw['portraitNear'];
    final portFar = raw['portraitFar'];
    if (landNear is! int ||
        landFar is! int ||
        portNear is! int ||
        portFar is! int) {
      return null;
    }
    return BlendedPaletteColors(
      landscapeNear: Color(landNear).withAlpha(255),
      landscapeFar: Color(landFar).withAlpha(255),
      portraitNear: Color(portNear).withAlpha(255),
      portraitFar: Color(portFar).withAlpha(255),
    );
  }

  static BlendedPaletteColors? fromThemeColorsMap(Map<String, dynamic> map) {
    final landNear = map[ThemeColorHelper.blendedLandscapeNearKey];
    final landFar = map[ThemeColorHelper.blendedLandscapeFarKey];
    final portNear = map[ThemeColorHelper.blendedPortraitNearKey];
    final portFar = map[ThemeColorHelper.blendedPortraitFarKey];
    if (landNear is int &&
        landFar is int &&
        portNear is int &&
        portFar is int) {
      return BlendedPaletteColors(
        landscapeNear: Color(landNear).withAlpha(255),
        landscapeFar: Color(landFar).withAlpha(255),
        portraitNear: Color(portNear).withAlpha(255),
        portraitFar: Color(portFar).withAlpha(255),
      );
    }
    return null;
  }
}

/// 已保存的单套 AI 动态流变配色方案。
@immutable
class SavedMeshPaletteScheme {
  const SavedMeshPaletteScheme({
    required this.name,
    this.description = '',
    required this.colors,
    this.tone,
    this.isPrimary = false,
  });

  final String name;
  final String description;

  /// 固定长度为 4，依次对应 `mesh1` ~ `mesh4`。
  final List<Color> colors;
  final PaletteTone? tone;
  final bool isPrimary;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'name': name,
    'description': description,
    'colors': colors
        .take(4)
        .map((c) => c.withAlpha(255).toARGB32())
        .toList(growable: false),
    if (tone != null)
      'tone': tone == PaletteTone.bright ? 'bright' : 'dark',
    if (isPrimary) 'isPrimary': true,
  };

  static SavedMeshPaletteScheme? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final rawColors = raw['colors'];
    if (rawColors is! List || rawColors.length < 4) return null;
    final colors = <Color>[];
    for (var i = 0; i < 4; i++) {
      final item = rawColors[i];
      if (item is! int) return null;
      colors.add(Color(item).withAlpha(255));
    }
    final name = raw['name']?.toString().trim() ?? '';
    final description = raw['description']?.toString().trim() ?? '';
    final rawTone = raw['tone']?.toString().toLowerCase();
    final PaletteTone? tone = switch (rawTone) {
      'dark' => PaletteTone.dark,
      'bright' || 'light' => PaletteTone.bright,
      _ => null,
    };
    final isPrimary = raw['isPrimary'] == true;
    return SavedMeshPaletteScheme(
      name: name,
      description: description,
      colors: List<Color>.unmodifiable(colors),
      tone: tone,
      isPrimary: isPrimary,
    );
  }
}

/// 已保存的单套 AI 融合封面配色方案。
@immutable
class SavedBlendedPaletteScheme {
  const SavedBlendedPaletteScheme({
    required this.name,
    this.description = '',
    required this.colors,
    this.tone,
    this.isPrimary = false,
  });

  final String name;
  final String description;
  final BlendedPaletteColors colors;
  final PaletteTone? tone;
  final bool isPrimary;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'name': name,
    'description': description,
    'colors': colors.toJson(),
    if (tone != null)
      'tone': tone == PaletteTone.bright ? 'bright' : 'dark',
    if (isPrimary) 'isPrimary': true,
  };

  static SavedBlendedPaletteScheme? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final colors = BlendedPaletteColors.fromJson(raw['colors']);
    if (colors == null) return null;
    final name = raw['name']?.toString().trim() ?? '';
    final description = raw['description']?.toString().trim() ?? '';
    final rawTone = raw['tone']?.toString().toLowerCase();
    final PaletteTone? tone = switch (rawTone) {
      'dark' => PaletteTone.dark,
      'bright' || 'light' => PaletteTone.bright,
      _ => null,
    };
    final isPrimary = raw['isPrimary'] == true;
    return SavedBlendedPaletteScheme(
      name: name,
      description: description,
      colors: colors,
      tone: tone,
      isPrimary: isPrimary,
    );
  }
}

/// 单曲配色档案：同时保存算法原色备份、已保存的 AI 配色列表、手动配色与各模式当前启用项。
@immutable
class SongPaletteProfile {
  const SongPaletteProfile({
    this.meshActive = PaletteChoice.algorithm,
    this.blendedActive = PaletteChoice.algorithm,
    this.algoMeshColors,
    this.aiMeshSchemes = const [],
    this.activeAiMeshIndex = 0,
    this.aiBlendedSchemes = const [],
    this.activeAiBlendedIndex = 0,
    this.customMeshColors,
    this.customBlendedColors,
  });

  final PaletteChoice meshActive;
  final PaletteChoice blendedActive;

  /// 算法提取的原始 `mesh1..mesh4` 备份（4 色）。
  final List<Color>? algoMeshColors;

  /// 已保存的 AI 流变配色方案列表（保留最近一次生成的全部方案）。
  final List<SavedMeshPaletteScheme> aiMeshSchemes;
  final int activeAiMeshIndex;

  /// 已保存的 AI 融合封面配色方案列表（保留最近一次生成的全部方案）。
  final List<SavedBlendedPaletteScheme> aiBlendedSchemes;
  final int activeAiBlendedIndex;

  /// 用户手动自定义的动态流变 4 色配色（与 AI 方案独立存储）。
  final List<Color>? customMeshColors;

  /// 用户手动自定义的融合封面横/竖屏双色配色（与 AI 方案独立存储）。
  final BlendedPaletteColors? customBlendedColors;

  bool get hasAiMesh => aiMeshSchemes.isNotEmpty;
  bool get hasAiBlended => aiBlendedSchemes.isNotEmpty;
  bool get hasSavedAiPalette => hasAiMesh || hasAiBlended;
  bool get hasCustomMesh =>
      customMeshColors != null && customMeshColors!.length >= 4;
  bool get hasCustomBlended => customBlendedColors != null;
  bool get hasSavedCustomPalette => hasCustomMesh || hasCustomBlended;
  bool get hasSavedLockedPalette => hasSavedAiPalette || hasSavedCustomPalette;
  bool get isAnyAiActive =>
      (meshActive == PaletteChoice.ai && hasAiMesh) ||
      (blendedActive == PaletteChoice.ai && hasAiBlended);

  SavedMeshPaletteScheme? get activeAiMeshScheme => aiMeshSchemes.isEmpty
      ? null
      : aiMeshSchemes[activeAiMeshIndex.clamp(0, aiMeshSchemes.length - 1)];

  SavedBlendedPaletteScheme? get activeAiBlendedScheme =>
      aiBlendedSchemes.isEmpty
      ? null
      : aiBlendedSchemes[activeAiBlendedIndex.clamp(
          0,
          aiBlendedSchemes.length - 1,
        )];

  List<Color>? get aiMeshColors => activeAiMeshScheme?.colors;
  String? get aiMeshName => activeAiMeshScheme?.name;
  BlendedPaletteColors? get aiBlendedColors => activeAiBlendedScheme?.colors;
  String? get aiBlendedName => activeAiBlendedScheme?.name;

  SongPaletteProfile copyWith({
    PaletteChoice? meshActive,
    PaletteChoice? blendedActive,
    List<Color>? algoMeshColors,
    List<SavedMeshPaletteScheme>? aiMeshSchemes,
    int? activeAiMeshIndex,
    List<SavedBlendedPaletteScheme>? aiBlendedSchemes,
    int? activeAiBlendedIndex,
    List<Color>? customMeshColors,
    BlendedPaletteColors? customBlendedColors,
  }) {
    return SongPaletteProfile(
      meshActive: meshActive ?? this.meshActive,
      blendedActive: blendedActive ?? this.blendedActive,
      algoMeshColors: algoMeshColors ?? this.algoMeshColors,
      aiMeshSchemes: aiMeshSchemes ?? this.aiMeshSchemes,
      activeAiMeshIndex: activeAiMeshIndex ?? this.activeAiMeshIndex,
      aiBlendedSchemes: aiBlendedSchemes ?? this.aiBlendedSchemes,
      activeAiBlendedIndex: activeAiBlendedIndex ?? this.activeAiBlendedIndex,
      customMeshColors: customMeshColors ?? this.customMeshColors,
      customBlendedColors: customBlendedColors ?? this.customBlendedColors,
    );
  }

  /// 仅保存 AI 生成的配色方案列表，不改动当前已启用的背景模式选项（`meshActive` / `blendedActive`）
  /// 以及用户手动自定义配色。
  SongPaletteProfile withSavedAiSchemes({
    List<SavedMeshPaletteScheme>? aiMeshSchemes,
    List<SavedBlendedPaletteScheme>? aiBlendedSchemes,
  }) {
    final hasNewMesh = aiMeshSchemes != null && aiMeshSchemes.isNotEmpty;
    final hasNewBlended =
        aiBlendedSchemes != null && aiBlendedSchemes.isNotEmpty;
    return copyWith(
      aiMeshSchemes: hasNewMesh
          ? List<SavedMeshPaletteScheme>.unmodifiable(aiMeshSchemes)
          : null,
      activeAiMeshIndex: hasNewMesh ? 0 : null,
      aiBlendedSchemes: hasNewBlended
          ? List<SavedBlendedPaletteScheme>.unmodifiable(aiBlendedSchemes)
          : null,
      activeAiBlendedIndex: hasNewBlended ? 0 : null,
    );
  }
}

class ThemeColorHelper {
  /// 元数据键：记录当前配色来源（写入 JSON blob，值为字符串，会被 [blobToColors] 自然忽略）。
  static const String paletteSourceKey = '__paletteSource';

  /// 配色来源值：由 AI 配色建议生成并锁定，自动扫描/重算不得覆盖。
  static const String paletteSourceAi = 'ai';

  /// 配色来源值：由用户手动自定义并锁定，自动扫描/重算不得覆盖。
  static const String paletteSourceCustom = 'custom';

  /// 融合封面横屏近端 / 远端 AI 配色键。
  static const String blendedLandscapeNearKey = 'blendedLandscapeNear';
  static const String blendedLandscapeFarKey = 'blendedLandscapeFar';

  /// 融合封面竖屏近端 / 远端 AI 配色键。
  static const String blendedPortraitNearKey = 'blendedPortraitNear';
  static const String blendedPortraitFarKey = 'blendedPortraitFar';

  /// 算法 `mesh1` / `mesh2` 备份键（仅在动态流变启用 AI 配色时写入顶层，
  /// 供融合封面算法模式读取，避免受 AI `mesh` 色影响）。
  static const String algoMesh1Key = 'algoMesh1';
  static const String algoMesh2Key = 'algoMesh2';

  /// 模式级配色档案元数据键（非 `int`，会被 [blobToColors] 自然忽略）。
  static const String meshActiveKey = '__meshActive';
  static const String blendedActiveKey = '__blendedActive';
  static const String algoMeshKey = '__algoMesh';
  static const String aiMeshKey = '__aiMesh';
  static const String aiMeshNameKey = '__aiMeshName';
  static const String aiBlendedKey = '__aiBlended';
  static const String aiBlendedNameKey = '__aiBlendedName';
  static const String aiMeshSchemesKey = '__aiMeshSchemes';
  static const String aiMeshActiveIndexKey = '__aiMeshActiveIndex';
  static const String aiBlendedSchemesKey = '__aiBlendedSchemes';
  static const String aiBlendedActiveIndexKey = '__aiBlendedActiveIndex';
  static const String customMeshKey = '__customMesh';
  static const String customBlendedKey = '__customBlended';

  static String _choiceToWire(PaletteChoice choice) => switch (choice) {
    PaletteChoice.ai => 'ai',
    PaletteChoice.custom => 'custom',
    PaletteChoice.algorithm => 'algorithm',
  };

  static PaletteChoice _choiceFromWire(dynamic raw) => switch (raw) {
    'ai' => PaletteChoice.ai,
    'custom' => PaletteChoice.custom,
    _ => PaletteChoice.algorithm,
  };

  /// 将颜色格式化为大写 `#RRGGBB` 十六进制字符串。
  static String formatHexRgb(Color color) {
    final value = color.toARGB32() & 0x00FFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  /// 解析用户输入的十六进制色号（支持可选前导 `#`、6 位 `RRGGBB` 或 3 位 `RGB` 简写）。
  /// 输入不合法时返回 `null`。
  static Color? parseHexColor(String raw) {
    var cleaned = raw.trim();
    if (cleaned.startsWith('#')) {
      cleaned = cleaned.substring(1);
    }
    if (cleaned.length == 3) {
      final buffer = StringBuffer();
      for (var i = 0; i < 3; i++) {
        buffer
          ..write(cleaned[i])
          ..write(cleaned[i]);
      }
      cleaned = buffer.toString();
    }
    if (cleaned.length != 6) return null;
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(cleaned)) return null;
    final rgb = int.tryParse(cleaned, radix: 16);
    if (rgb == null) return null;
    return Color(0xFF000000 | rgb);
  }

  static List<Color>? _parseColorList(dynamic raw, {int minLength = 4}) {
    if (raw is! List || raw.length < minLength) return null;
    final colors = <Color>[];
    for (var i = 0; i < minLength; i++) {
      final item = raw[i];
      if (item is! int) return null;
      colors.add(Color(item).withAlpha(255));
    }
    return List<Color>.unmodifiable(colors);
  }

  static List<Color>? _extractMeshFromMap(Map<String, dynamic> map) {
    final m1 = map['mesh1'];
    final m2 = map['mesh2'];
    final m3 = map['mesh3'];
    final m4 = map['mesh4'];
    if (m1 is int && m2 is int && m3 is int && m4 is int) {
      return List<Color>.unmodifiable([
        Color(m1).withAlpha(255),
        Color(m2).withAlpha(255),
        Color(m3).withAlpha(255),
        Color(m4).withAlpha(255),
      ]);
    }
    return null;
  }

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

  /// 从配色 blob 读取模式级配色档案，兼容旧版纯算法及仅含 `__paletteSource: 'ai'` 的 blob。
  static SongPaletteProfile readPaletteProfile(Uint8List? blob) {
    if (blob == null || blob.isEmpty) return const SongPaletteProfile();
    try {
      final decoded = jsonDecode(utf8.decode(blob));
      if (decoded is! Map) return const SongPaletteProfile();
      final map = Map<String, dynamic>.from(decoded);
      final hasProfileKeys =
          map.containsKey(meshActiveKey) ||
          map.containsKey(blendedActiveKey) ||
          map.containsKey(algoMeshKey) ||
          map.containsKey(aiMeshKey) ||
          map.containsKey(aiBlendedKey) ||
          map.containsKey(aiMeshSchemesKey) ||
          map.containsKey(aiBlendedSchemesKey) ||
          map.containsKey(customMeshKey) ||
          map.containsKey(customBlendedKey);

      if (hasProfileKeys) {
        final meshActive = _choiceFromWire(map[meshActiveKey]);
        final blendedActive = _choiceFromWire(map[blendedActiveKey]);
        var algoMesh = _parseColorList(map[algoMeshKey]);

        var aiMeshSchemes = <SavedMeshPaletteScheme>[];
        final rawMeshSchemes = map[aiMeshSchemesKey];
        if (rawMeshSchemes is List) {
          for (final item in rawMeshSchemes) {
            final parsed = SavedMeshPaletteScheme.fromJson(item);
            if (parsed != null) aiMeshSchemes.add(parsed);
          }
        }
        if (aiMeshSchemes.isEmpty) {
          final legacySingleMesh = _parseColorList(map[aiMeshKey]);
          if (legacySingleMesh != null) {
            aiMeshSchemes.add(
              SavedMeshPaletteScheme(
                name: map[aiMeshNameKey] is String
                    ? (map[aiMeshNameKey] as String)
                    : '',
                colors: legacySingleMesh,
              ),
            );
          }
        }
        final rawMeshIndex = map[aiMeshActiveIndexKey];
        final activeAiMeshIndex = (rawMeshIndex is int &&
                aiMeshSchemes.isNotEmpty)
            ? rawMeshIndex.clamp(0, aiMeshSchemes.length - 1)
            : 0;

        var aiBlendedSchemes = <SavedBlendedPaletteScheme>[];
        final rawBlendedSchemes = map[aiBlendedSchemesKey];
        if (rawBlendedSchemes is List) {
          for (final item in rawBlendedSchemes) {
            final parsed = SavedBlendedPaletteScheme.fromJson(item);
            if (parsed != null) aiBlendedSchemes.add(parsed);
          }
        }
        if (aiBlendedSchemes.isEmpty) {
          final legacySingleBlended = BlendedPaletteColors.fromJson(
            map[aiBlendedKey],
          );
          if (legacySingleBlended != null) {
            aiBlendedSchemes.add(
              SavedBlendedPaletteScheme(
                name: map[aiBlendedNameKey] is String
                    ? (map[aiBlendedNameKey] as String)
                    : '',
                colors: legacySingleBlended,
              ),
            );
          }
        }
        final rawBlendedIndex = map[aiBlendedActiveIndexKey];
        final activeAiBlendedIndex = (rawBlendedIndex is int &&
                aiBlendedSchemes.isNotEmpty)
            ? rawBlendedIndex.clamp(0, aiBlendedSchemes.length - 1)
            : 0;

        final customMeshColors = _parseColorList(map[customMeshKey]);
        final customBlendedColors = BlendedPaletteColors.fromJson(
          map[customBlendedKey],
        );

        if (algoMesh == null && meshActive == PaletteChoice.algorithm) {
          algoMesh = _extractMeshFromMap(map);
        }
        final resolvedMeshActive = switch (meshActive) {
          PaletteChoice.ai when aiMeshSchemes.isNotEmpty => PaletteChoice.ai,
          PaletteChoice.custom when customMeshColors != null =>
            PaletteChoice.custom,
          _ => PaletteChoice.algorithm,
        };
        final resolvedBlendedActive = switch (blendedActive) {
          PaletteChoice.ai when aiBlendedSchemes.isNotEmpty => PaletteChoice.ai,
          PaletteChoice.custom when customBlendedColors != null =>
            PaletteChoice.custom,
          _ => PaletteChoice.algorithm,
        };
        return SongPaletteProfile(
          meshActive: resolvedMeshActive,
          blendedActive: resolvedBlendedActive,
          algoMeshColors: algoMesh,
          aiMeshSchemes: List<SavedMeshPaletteScheme>.unmodifiable(
            aiMeshSchemes,
          ),
          activeAiMeshIndex: activeAiMeshIndex,
          aiBlendedSchemes: List<SavedBlendedPaletteScheme>.unmodifiable(
            aiBlendedSchemes,
          ),
          activeAiBlendedIndex: activeAiBlendedIndex,
          customMeshColors: customMeshColors,
          customBlendedColors: customBlendedColors,
        );
      }

      if (map[paletteSourceKey] == paletteSourceAi) {
        final legacyAiMesh = _extractMeshFromMap(map);
        final legacyAiBlended = BlendedPaletteColors.fromThemeColorsMap(map);
        return SongPaletteProfile(
          meshActive: legacyAiMesh != null
              ? PaletteChoice.ai
              : PaletteChoice.algorithm,
          blendedActive: legacyAiBlended != null
              ? PaletteChoice.ai
              : PaletteChoice.algorithm,
          algoMeshColors: null,
          aiMeshSchemes: legacyAiMesh != null
              ? [SavedMeshPaletteScheme(name: '', colors: legacyAiMesh)]
              : const [],
          aiBlendedSchemes: legacyAiBlended != null
              ? [SavedBlendedPaletteScheme(name: '', colors: legacyAiBlended)]
              : const [],
        );
      }

      return SongPaletteProfile(
        algoMeshColors: _extractMeshFromMap(map),
      );
    } catch (_) {
      return const SongPaletteProfile();
    }
  }

  /// 判断配色 blob 是否包含已保存的 AI 配色（无论当前是否启用）。
  static bool hasSavedAiPalette(Uint8List? blob) =>
      readPaletteProfile(blob).hasSavedAiPalette;

  /// 判断配色 blob 是否为锁定配色（AI 或用户手动配色，包含仅保存但暂时切回算法模式的情形）。
  static bool isAiLockedPaletteBlob(Uint8List? blob) {
    final source = readPaletteSource(blob);
    return source == paletteSourceAi ||
        source == paletteSourceCustom ||
        readPaletteProfile(blob).hasSavedLockedPalette;
  }

  /// 根据当前档案解析顶层激活色值映射，确保流变与融合封面互不串味。
  static Map<String, Color> resolveActiveColors(
    Map<String, Color> baseColors,
    SongPaletteProfile profile,
  ) {
    final resolved = Map<String, Color>.from(baseColors)
      ..remove(blendedLandscapeNearKey)
      ..remove(blendedLandscapeFarKey)
      ..remove(blendedPortraitNearKey)
      ..remove(blendedPortraitFarKey)
      ..remove(algoMesh1Key)
      ..remove(algoMesh2Key);

    if (profile.meshActive == PaletteChoice.ai && profile.hasAiMesh) {
      final aiMesh = profile.aiMeshColors!;
      resolved['mesh1'] = aiMesh[0].withAlpha(255);
      resolved['mesh2'] = aiMesh[1].withAlpha(255);
      resolved['mesh3'] = aiMesh[2].withAlpha(255);
      resolved['mesh4'] = aiMesh[3].withAlpha(255);
      if (profile.algoMeshColors != null &&
          profile.algoMeshColors!.length >= 2) {
        resolved[algoMesh1Key] = profile.algoMeshColors![0].withAlpha(255);
        resolved[algoMesh2Key] = profile.algoMeshColors![1].withAlpha(255);
      } else {
        if (baseColors['mesh1'] != null) {
          resolved[algoMesh1Key] = baseColors['mesh1']!.withAlpha(255);
        }
        if (baseColors['mesh2'] != null) {
          resolved[algoMesh2Key] = baseColors['mesh2']!.withAlpha(255);
        }
      }
    } else if (profile.meshActive == PaletteChoice.custom &&
        profile.hasCustomMesh) {
      final customMesh = profile.customMeshColors!;
      resolved['mesh1'] = customMesh[0].withAlpha(255);
      resolved['mesh2'] = customMesh[1].withAlpha(255);
      resolved['mesh3'] = customMesh[2].withAlpha(255);
      resolved['mesh4'] = customMesh[3].withAlpha(255);
      if (profile.algoMeshColors != null &&
          profile.algoMeshColors!.length >= 2) {
        resolved[algoMesh1Key] = profile.algoMeshColors![0].withAlpha(255);
        resolved[algoMesh2Key] = profile.algoMeshColors![1].withAlpha(255);
      } else {
        if (baseColors['mesh1'] != null) {
          resolved[algoMesh1Key] = baseColors['mesh1']!.withAlpha(255);
        }
        if (baseColors['mesh2'] != null) {
          resolved[algoMesh2Key] = baseColors['mesh2']!.withAlpha(255);
        }
      }
    } else if (profile.algoMeshColors != null &&
        profile.algoMeshColors!.length >= 4) {
      final algoMesh = profile.algoMeshColors!;
      resolved['mesh1'] = algoMesh[0].withAlpha(255);
      resolved['mesh2'] = algoMesh[1].withAlpha(255);
      resolved['mesh3'] = algoMesh[2].withAlpha(255);
      resolved['mesh4'] = algoMesh[3].withAlpha(255);
    }

    if (profile.blendedActive == PaletteChoice.ai && profile.hasAiBlended) {
      final blended = profile.aiBlendedColors!;
      resolved[blendedLandscapeNearKey] = blended.landscapeNear.withAlpha(255);
      resolved[blendedLandscapeFarKey] = blended.landscapeFar.withAlpha(255);
      resolved[blendedPortraitNearKey] = blended.portraitNear.withAlpha(255);
      resolved[blendedPortraitFarKey] = blended.portraitFar.withAlpha(255);
    } else if (profile.blendedActive == PaletteChoice.custom &&
        profile.hasCustomBlended) {
      final blended = profile.customBlendedColors!;
      resolved[blendedLandscapeNearKey] = blended.landscapeNear.withAlpha(255);
      resolved[blendedLandscapeFarKey] = blended.landscapeFar.withAlpha(255);
      resolved[blendedPortraitNearKey] = blended.portraitNear.withAlpha(255);
      resolved[blendedPortraitFarKey] = blended.portraitFar.withAlpha(255);
    }

    return resolved;
  }

  /// 将基础色值与模式级配色档案序列化为向后兼容的 JSON blob。
  static Uint8List buildPaletteBlob(
    Map<String, Color> baseColors,
    SongPaletteProfile profile,
  ) {
    final activeColors = resolveActiveColors(baseColors, profile);
    final jsonMap = <String, dynamic>{};
    for (final entry in activeColors.entries) {
      jsonMap[entry.key] = entry.value.toARGB32();
    }
    jsonMap[meshActiveKey] = _choiceToWire(profile.meshActive);
    jsonMap[blendedActiveKey] = _choiceToWire(profile.blendedActive);
    if (profile.algoMeshColors != null && profile.algoMeshColors!.length >= 4) {
      jsonMap[algoMeshKey] = profile.algoMeshColors!
          .take(4)
          .map((c) => c.withAlpha(255).toARGB32())
          .toList(growable: false);
    }
    if (profile.hasAiMesh) {
      jsonMap[aiMeshSchemesKey] = profile.aiMeshSchemes
          .map((s) => s.toJson())
          .toList(growable: false);
      jsonMap[aiMeshActiveIndexKey] = profile.activeAiMeshIndex.clamp(
        0,
        profile.aiMeshSchemes.length - 1,
      );
    }
    if (profile.hasAiBlended) {
      jsonMap[aiBlendedSchemesKey] = profile.aiBlendedSchemes
          .map((s) => s.toJson())
          .toList(growable: false);
      jsonMap[aiBlendedActiveIndexKey] = profile.activeAiBlendedIndex.clamp(
        0,
        profile.aiBlendedSchemes.length - 1,
      );
    }
    if (profile.hasCustomMesh) {
      jsonMap[customMeshKey] = profile.customMeshColors!
          .take(4)
          .map((c) => c.withAlpha(255).toARGB32())
          .toList(growable: false);
    }
    if (profile.hasCustomBlended) {
      jsonMap[customBlendedKey] = profile.customBlendedColors!.toJson();
    }
    if (profile.hasSavedAiPalette) {
      jsonMap[paletteSourceKey] = paletteSourceAi;
    } else if (profile.hasSavedCustomPalette) {
      jsonMap[paletteSourceKey] = paletteSourceCustom;
    }
    return Uint8List.fromList(utf8.encode(jsonEncode(jsonMap)));
  }

  /// 仅将模式级配色档案编码为独立 JSON blob（不混入单曲算法 `baseColors`），
  /// 用于 `artwork_palettes` 表按封面 MD5 持久化存储。
  static Uint8List encodePaletteProfile(SongPaletteProfile profile) {
    final jsonMap = <String, dynamic>{
      meshActiveKey: _choiceToWire(profile.meshActive),
      blendedActiveKey: _choiceToWire(profile.blendedActive),
    };
    if (profile.hasAiMesh) {
      jsonMap[aiMeshSchemesKey] = profile.aiMeshSchemes
          .map((s) => s.toJson())
          .toList(growable: false);
      jsonMap[aiMeshActiveIndexKey] = profile.activeAiMeshIndex.clamp(
        0,
        profile.aiMeshSchemes.length - 1,
      );
    }
    if (profile.hasAiBlended) {
      jsonMap[aiBlendedSchemesKey] = profile.aiBlendedSchemes
          .map((s) => s.toJson())
          .toList(growable: false);
      jsonMap[aiBlendedActiveIndexKey] = profile.activeAiBlendedIndex.clamp(
        0,
        profile.aiBlendedSchemes.length - 1,
      );
    }
    if (profile.hasCustomMesh) {
      jsonMap[customMeshKey] = profile.customMeshColors!
          .take(4)
          .map((c) => c.withAlpha(255).toARGB32())
          .toList(growable: false);
    }
    if (profile.hasCustomBlended) {
      jsonMap[customBlendedKey] = profile.customBlendedColors!.toJson();
    }
    if (profile.hasSavedAiPalette) {
      jsonMap[paletteSourceKey] = paletteSourceAi;
    } else if (profile.hasSavedCustomPalette) {
      jsonMap[paletteSourceKey] = paletteSourceCustom;
    }
    return Uint8List.fromList(utf8.encode(jsonEncode(jsonMap)));
  }

  /// 从独立配色档案 blob 解码 [SongPaletteProfile]。
  static SongPaletteProfile decodePaletteProfile(Uint8List? blob) =>
      readPaletteProfile(blob);

  static Map<String, Color> blobToColors(Uint8List blob) {
    try {
      final jsonStr = utf8.decode(blob);
      final Map<String, dynamic> decoded = jsonDecode(jsonStr);
      final Map<String, Color> colors = {};

      decoded.forEach((key, value) {
        if (!key.startsWith('__') && value is int) {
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
