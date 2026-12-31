import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:vynody/player/ai/custom_ai_protocol.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/settings/theme_color_helper.dart';
import 'package:vynody/utils/network_client.dart';

/// AI 返回的单套播放页配色方案。
///
/// 同时覆盖「流变 Mesh 背景（4 色）」与「融合封面（横屏 2 色 + 竖屏 2 色）」。
@immutable
class AiPaletteScheme {
  const AiPaletteScheme({
    required this.name,
    required this.description,
    required this.meshColors,
    required this.blendedLandscapeNear,
    required this.blendedLandscapeFar,
    required this.blendedPortraitNear,
    required this.blendedPortraitFar,
    this.tone = PaletteTone.dark,
    this.isPrimary = false,
  });

  final String name;
  final String description;

  /// 固定长度为 4，依次对应 `mesh1` ~ `mesh4`。
  final List<Color> meshColors;

  /// 横屏融合封面近端（紧接右边缘采样色之后）底色。
  final Color blendedLandscapeNear;

  /// 横屏融合封面远端（右侧氛围区）底色。
  final Color blendedLandscapeFar;

  /// 竖屏融合封面近端（紧接底边缘采样色之后）底色。
  final Color blendedPortraitNear;

  /// 竖屏融合封面远端（底部氛围区）底色。
  final Color blendedPortraitFar;

  /// 所属明暗基调分组（暗调 / 亮调）。
  final PaletteTone tone;

  /// 是否为所属明暗分组的首选推荐方案。
  final bool isPrimary;

  AiPaletteScheme copyWith({
    PaletteTone? tone,
    bool? isPrimary,
  }) {
    return AiPaletteScheme(
      name: name,
      description: description,
      meshColors: meshColors,
      blendedLandscapeNear: blendedLandscapeNear,
      blendedLandscapeFar: blendedLandscapeFar,
      blendedPortraitNear: blendedPortraitNear,
      blendedPortraitFar: blendedPortraitFar,
      tone: tone ?? this.tone,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  /// 转换为可直接写入 `themeColorsBlob` 的颜色键映射。
  Map<String, Color> toThemeColorsMap() {
    assert(meshColors.length >= 4);
    return <String, Color>{
      'mesh1': meshColors[0].withAlpha(255),
      'mesh2': meshColors[1].withAlpha(255),
      'mesh3': meshColors[2].withAlpha(255),
      'mesh4': meshColors[3].withAlpha(255),
      ThemeColorHelper.blendedLandscapeNearKey: blendedLandscapeNear.withAlpha(
        255,
      ),
      ThemeColorHelper.blendedLandscapeFarKey: blendedLandscapeFar.withAlpha(
        255,
      ),
      ThemeColorHelper.blendedPortraitNearKey: blendedPortraitNear.withAlpha(
        255,
      ),
      ThemeColorHelper.blendedPortraitFarKey: blendedPortraitFar.withAlpha(255),
    };
  }
}

/// 发起 AI 配色建议请求时的上下文信息。
@immutable
class AiPaletteRequestContext {
  const AiPaletteRequestContext({
    this.songTitle,
    this.artist,
    this.album,
    this.rightEdgeColor,
    this.bottomEdgeColor,
    this.currentMeshColors = const [],
    this.languageCode = 'zh',
  });

  final String? songTitle;
  final String? artist;
  final String? album;
  final Color? rightEdgeColor;
  final Color? bottomEdgeColor;
  final List<Color> currentMeshColors;
  final String languageCode;
}

class AiPaletteException implements Exception {
  const AiPaletteException(this.message);
  final String message;

  @override
  String toString() => message;
}

Uint8List _resizeCoverToJpegWorker(
  ({Uint8List bytes, int maxDimension, int quality}) args,
) {
  final decoded = img.decodeImage(args.bytes);
  if (decoded == null) {
    throw const FormatException('Unable to decode cover image.');
  }
  final maxSide = decoded.width > decoded.height
      ? decoded.width
      : decoded.height;
  final resized = maxSide > args.maxDimension
      ? (decoded.width >= decoded.height
            ? img.copyResize(decoded, width: args.maxDimension)
            : img.copyResize(decoded, height: args.maxDimension))
      : decoded;
  return Uint8List.fromList(img.encodeJpg(resized, quality: args.quality));
}

/// AI 视觉配色建议服务。
class AiPaletteService {
  AiPaletteService({NetworkClient? client})
    : _client = client ?? NetworkClient.instance;

  final NetworkClient _client;

  static const String _doubaoChatCompletionsUrl =
      'https://ark.cn-beijing.volces.com/api/v3/chat/completions';

  /// 将封面字节缩放至最大边 [maxDimension] 并编码为 JPEG，降低 Token 与网络开销。
  static Future<Uint8List> prepareCoverJpeg(
    Uint8List rawBytes, {
    int maxDimension = 512,
    int quality = 85,
  }) {
    return compute(
      _resizeCoverToJpegWorker,
      (bytes: rawBytes, maxDimension: maxDimension, quality: quality),
    );
  }

  /// 将颜色格式化为大写 `#RRGGBB`。
  static String colorToHex(Color color) {
    final argb = color.toARGB32();
    final rgb = argb & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  /// 严格解析 `#RRGGBB` / `RRGGBB` / `#AARRGGBB` 十六进制色值。
  static Color? parseHexColor(dynamic raw) {
    if (raw is! String) return null;
    var cleaned = raw.trim();
    if (cleaned.startsWith('#')) {
      cleaned = cleaned.substring(1);
    } else if (cleaned.toLowerCase().startsWith('0x')) {
      cleaned = cleaned.substring(2);
    }
    if (!RegExp(r'^[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$').hasMatch(cleaned)) {
      return null;
    }
    if (cleaned.length == 6) {
      cleaned = 'FF$cleaned';
    }
    final parsed = int.tryParse(cleaned, radix: 16);
    if (parsed == null) return null;
    return Color(parsed).withAlpha(255);
  }

  /// 构建结构化的多模态配色提示词。
  static String buildPrompt(AiPaletteRequestContext ctx) {
    final isZh = ctx.languageCode.toLowerCase().startsWith('zh');
    final metaLines = <String>[
      if (ctx.songTitle?.trim().isNotEmpty ?? false)
        'Title: ${ctx.songTitle!.trim()}',
      if (ctx.artist?.trim().isNotEmpty ?? false)
        'Artist: ${ctx.artist!.trim()}',
      if (ctx.album?.trim().isNotEmpty ?? false) 'Album: ${ctx.album!.trim()}',
    ];
    final rightEdgeHex = ctx.rightEdgeColor != null
        ? colorToHex(ctx.rightEdgeColor!)
        : null;
    final bottomEdgeHex = ctx.bottomEdgeColor != null
        ? colorToHex(ctx.bottomEdgeColor!)
        : null;
    final currentMeshHexes = ctx.currentMeshColors
        .take(4)
        .map(colorToHex)
        .toList(growable: false);

    final buffer = StringBuffer()
      ..writeln(
        'You are a senior visual designer crafting full-screen music player background palettes based on an album cover image.',
      )
      ..writeln()
      ..writeln('Player UI context:')
      ..writeln(
        '- The app has two background modes that both place WHITE lyrics and translucent frosted controls on top:',
      )
      ..writeln(
        '  1. Flowing Mesh Background: 4 soft colors (mesh1..mesh4) blended across the entire screen. Even for minimalist covers, keep subtle tonal variation across the 4 colors so the animated mesh breathes softly.',
      )
      ..writeln(
        '  2. Blended Artwork Background (Apple Music TV style): the artwork sits on the left edge (landscape) or top edge (portrait). The app keeps the real sampled cover edge color strictly at the seam to avoid any visible gap, then transitions into "near" (text area) and "far" (outer ambient area).',
      )
      ..writeln()
      ..writeln('Aesthetic direction (Apple Music editorial restraint):')
      ..writeln(
        '- Embrace Apple Music\'s refined, restrained editorial aesthetic: honor the cover\'s original visual language and negative space instead of forcing showy multi-hue gradients.',
      )
      ..writeln(
        '- For Blended Artwork Background, a visible gradient is NOT required. If the cover features a large solid color block or minimalist flat backdrop (and its luminance keeps white lyrics legible), let "near" and "far" be IDENTICAL or nearly identical to the sampled edge color so the right/bottom panel extends cleanly as a seamless solid color field.',
      )
      ..writeln(
        '- Exception for near-white / very pale solid backdrops: do NOT leave the panel near-white; gently settle from the bright seam into a slightly deeper, harmonious solid or subtly shaded tone so white lyrics remain clearly legible.',
      )
      ..writeln(
        '- When the cover is visually complex or richly lit, use a smooth, restrained tonal transition between "near" and "far".',
      )
      ..writeln(
        '- On solid-color covers, prefer the faithful flat/near-flat solid continuation for the primary recommendation ("isPrimary": true), while the 2 alternatives ("isPrimary": false) may explore subtle ambient gradients or secondary cover hues.',
      )
      ..writeln()
      ..writeln('Hard constraints:')
      ..writeln(
        '- ALL 8 colors per scheme are FULL-BLEED BACKGROUND tones, NOT UI accent/button colors.',
      )
      ..writeln(
        '- Prioritize white lyric legibility: avoid near-white, washed-out pastel, or neon backgrounds. Keep colors rich, harmonious, and free of muddy gray-brown artifacts.',
      )
      ..writeln(
        '- Return STRICTLY 6 schemes split into 2 tone groups (3 per group):',
      )
      ..writeln(
        '  1. Dark / Deep Immersive ("tone": "dark"): low luminance/value (roughly HSV V 0.12–0.32), calm and enveloping, providing high contrast for white lyrics. Provide 3 distinct schemes: mark EXACTLY 1 as "isPrimary": true (your best primary recommendation) and 2 as "isPrimary": false (distinct artistic alternatives).',
      )
      ..writeln(
        '  2. Bright / Airy ("tone": "bright"): medium-high luminance/value (roughly HSV V 0.42–0.68), vivid and open to preserve the cover\'s bright mood while still keeping white lyrics clearly legible (no near-white tones). Provide 3 distinct schemes: mark EXACTLY 1 as "isPrimary": true (your best primary recommendation) and 2 as "isPrimary": false (distinct artistic alternatives).',
      )
      ..writeln(
        '- For blendedLandscapeNear/Far, flow naturally from the sampled right edge color so landscape feels seamless.',
      )
      ..writeln(
        '- For blendedPortraitNear/Far, flow naturally from the sampled bottom edge color so portrait feels seamless.',
      );

    if (metaLines.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('Track metadata:')
        ..writeln(metaLines.join(' | '));
    }

    if (rightEdgeHex != null || bottomEdgeHex != null) {
      buffer
        ..writeln()
        ..writeln('Real sampled artwork edge colors (kept at the seam):');
      if (rightEdgeHex != null) {
        buffer.writeln('- rightEdgeColor (landscape seam): $rightEdgeHex');
      }
      if (bottomEdgeHex != null) {
        buffer.writeln('- bottomEdgeColor (portrait seam): $bottomEdgeHex');
      }
    }

    if (currentMeshHexes.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln(
          'Current algorithm mesh colors (user is NOT satisfied with these; avoid simply repeating them): ${currentMeshHexes.join(', ')}',
        );
    }

    final langHint = isZh
        ? 'Write "name" (2-6 Chinese characters) and "description" (one concise, refined Chinese sentence) in Simplified Chinese.'
        : 'Write "name" (2-4 words) and "description" (one concise sentence) in English.';

    buffer
      ..writeln()
      ..writeln(langHint)
      ..writeln()
      ..writeln('Respond ONLY with valid JSON matching this exact schema (no markdown commentary):')
      ..writeln('''
{
  "schemes": [
    {
      "name": "...",
      "description": "...",
      "tone": "dark",
      "isPrimary": true,
      "mesh": ["#RRGGBB", "#RRGGBB", "#RRGGBB", "#RRGGBB"],
      "blendedLandscape": { "near": "#RRGGBB", "far": "#RRGGBB" },
      "blendedPortrait": { "near": "#RRGGBB", "far": "#RRGGBB" }
    }
  ]
}''');

    return buffer.toString();
  }

  /// 构造 Google AI Studio `generateContent` 请求体（便于单元测试验证）。
  static Map<String, dynamic> buildGooglePayload({
    required String prompt,
    required Uint8List jpegBytes,
  }) {
    return {
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': prompt},
            {
              'inlineData': {
                'mimeType': 'image/jpeg',
                'data': base64Encode(jpegBytes),
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.7,
        'responseMimeType': 'application/json',
      },
    };
  }

  /// 构造 OpenAI / OpenRouter / 豆包兼容 `chat/completions` 请求体（便于单元测试验证）。
  static Map<String, dynamic> buildOpenAiCompatiblePayload({
    required String modelId,
    required String prompt,
    required Uint8List jpegBytes,
    bool includeJsonResponseFormat = true,
  }) {
    final dataUri = 'data:image/jpeg;base64,${base64Encode(jpegBytes)}';
    return {
      'model': modelId,
      'temperature': 0.7,
      if (includeJsonResponseFormat) 'response_format': {'type': 'json_object'},
      'messages': [
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': prompt},
            {
              'type': 'image_url',
              'image_url': {'url': dataUri},
            },
          ],
        },
      ],
    };
  }

  /// 容错解析模型返回的文本为配色方案列表。
  static List<AiPaletteScheme> parseSchemesFromText(String rawText) {
    final jsonString = _extractJsonPayload(rawText);
    if (jsonString == null) {
      throw const FormatException('Model response does not contain valid JSON.');
    }

    final decoded = jsonDecode(jsonString);
    final List<dynamic>? rawList;
    if (decoded is Map && decoded['schemes'] is List) {
      rawList = decoded['schemes'] as List;
    } else if (decoded is List) {
      rawList = decoded;
    } else {
      rawList = null;
    }
    if (rawList == null || rawList.isEmpty) {
      throw const FormatException('No palette schemes found in JSON response.');
    }

    final schemes = <AiPaletteScheme>[];
    for (var i = 0; i < rawList.length; i++) {
      final item = rawList[i];
      if (item is! Map) continue;

      final meshRaw = item['mesh'];
      if (meshRaw is! List || meshRaw.length < 4) continue;
      final meshColors = <Color>[];
      var validMesh = true;
      for (var m = 0; m < 4; m++) {
        final parsed = parseHexColor(meshRaw[m]);
        if (parsed == null) {
          validMesh = false;
          break;
        }
        meshColors.add(parsed);
      }
      if (!validMesh) continue;

      final landscapeMap = item['blendedLandscape'];
      final portraitMap = item['blendedPortrait'];
      final landNear = landscapeMap is Map
          ? parseHexColor(landscapeMap['near'])
          : null;
      final landFar = landscapeMap is Map
          ? parseHexColor(landscapeMap['far'])
          : null;
      final portNear = portraitMap is Map
          ? parseHexColor(portraitMap['near'])
          : null;
      final portFar = portraitMap is Map
          ? parseHexColor(portraitMap['far'])
          : null;

      if (landNear == null ||
          landFar == null ||
          portNear == null ||
          portFar == null) {
        continue;
      }

      final name = item['name']?.toString().trim() ?? '';
      final description = item['description']?.toString().trim() ?? '';
      final rawTone = item['tone']?.toString().trim().toLowerCase();
      final PaletteTone tone;
      if (rawTone == 'dark') {
        tone = PaletteTone.dark;
      } else if (rawTone == 'bright' || rawTone == 'light') {
        tone = PaletteTone.bright;
      } else {
        final avgValue =
            meshColors
                .map((c) => HSVColor.fromColor(c).value)
                .reduce((a, b) => a + b) /
            meshColors.length;
        tone = avgValue < 0.38 ? PaletteTone.dark : PaletteTone.bright;
      }
      final isPrimary =
          item['isPrimary'] == true ||
          item['recommended'] == true ||
          item['priority']?.toString().trim().toLowerCase() == 'primary';
      schemes.add(
        AiPaletteScheme(
          name: name.isNotEmpty ? name : 'Scheme ${schemes.length + 1}',
          description: description,
          meshColors: List<Color>.unmodifiable(meshColors),
          blendedLandscapeNear: landNear,
          blendedLandscapeFar: landFar,
          blendedPortraitNear: portNear,
          blendedPortraitFar: portFar,
          tone: tone,
          isPrimary: isPrimary,
        ),
      );
    }

    if (schemes.isEmpty) {
      throw const FormatException('All returned palette schemes were invalid.');
    }

    List<AiPaletteScheme> normalizeToneGroup(List<AiPaletteScheme> group) {
      if (group.isEmpty) return const [];
      var primaryIndex = group.indexWhere((s) => s.isPrimary);
      if (primaryIndex < 0) primaryIndex = 0;
      final normalized = <AiPaletteScheme>[
        group[primaryIndex].copyWith(isPrimary: true),
        for (var i = 0; i < group.length; i++)
          if (i != primaryIndex) group[i].copyWith(isPrimary: false),
      ];
      return normalized;
    }

    final darkGroup = normalizeToneGroup(
      schemes.where((s) => s.tone == PaletteTone.dark).toList(growable: false),
    );
    final brightGroup = normalizeToneGroup(
      schemes
          .where((s) => s.tone == PaletteTone.bright)
          .toList(growable: false),
    );
    return <AiPaletteScheme>[...darkGroup, ...brightGroup];
  }

  static String? _extractJsonPayload(String rawText) {
    var trimmed = rawText.trim();
    if (trimmed.isEmpty) return null;

    final fenceMatch = RegExp(
      r'```(?:json)?\s*([\s\S]*?)\s*```',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (fenceMatch != null) {
      trimmed = fenceMatch.group(1)!.trim();
    }

    if ((trimmed.startsWith('{') && trimmed.endsWith('}')) ||
        (trimmed.startsWith('[') && trimmed.endsWith(']'))) {
      return trimmed;
    }

    final firstBrace = trimmed.indexOf('{');
    final lastBrace = trimmed.lastIndexOf('}');
    if (firstBrace >= 0 && lastBrace > firstBrace) {
      return trimmed.substring(firstBrace, lastBrace + 1);
    }

    final firstBracket = trimmed.indexOf('[');
    final lastBracket = trimmed.lastIndexOf(']');
    if (firstBracket >= 0 && lastBracket > firstBracket) {
      return trimmed.substring(firstBracket, lastBracket + 1);
    }

    return null;
  }

  /// 向用户配置的视觉模型发起请求，生成暗调与亮调共 6 套配色方案。
  Future<List<AiPaletteScheme>> suggestPalettes({
    required Uint8List coverBytes,
    required LyricsAiModelSelection selection,
    required SettingsService settings,
    required AiPaletteRequestContext context,
    CancelToken? cancelToken,
  }) async {
    final modelId = selection.modelId.trim();
    if (modelId.isEmpty) {
      throw const AiPaletteException('Missing AI palette model selection.');
    }
    final apiKey = settings.apiKeyForSelection(selection).trim();
    if (apiKey.isEmpty) {
      throw const AiPaletteException('Missing API key for AI palette model.');
    }

    final jpegBytes = await prepareCoverJpeg(coverBytes);
    final prompt = buildPrompt(context);

    try {
      final String responseText;
      if (selection.provider == LyricsAiProvider.googleAiStudio) {
        responseText = await _callGoogle(
          baseUrl: '',
          apiKey: apiKey,
          modelId: modelId,
          prompt: prompt,
          jpegBytes: jpegBytes,
          cancelToken: cancelToken,
        );
      } else if (selection.provider == LyricsAiProvider.custom) {
        final profile = settings.resolveCustomProvider(
          selection.customProviderId,
        );
        final baseUrl = profile?.baseUrl.trim() ?? '';
        if (baseUrl.isEmpty) {
          throw const AiPaletteException('Missing custom provider base URL.');
        }
        final protocol = resolveCustomAiProtocol(
          baseUrl,
          protocolOverride:
              profile?.protocolOverride ?? CustomAiProtocolOverride.auto,
        );
        if (protocol == CustomAiProtocol.googleAiStudio) {
          responseText = await _callGoogle(
            baseUrl: baseUrl,
            apiKey: apiKey,
            modelId: modelId,
            prompt: prompt,
            jpegBytes: jpegBytes,
            cancelToken: cancelToken,
          );
        } else {
          responseText = await _callOpenAiCompatible(
            url: CustomAiEndpoints.openAiChatCompletionsUrl(baseUrl),
            apiKey: apiKey,
            modelId: modelId,
            prompt: prompt,
            jpegBytes: jpegBytes,
            cancelToken: cancelToken,
            includeJsonResponseFormat: false,
          );
        }
      } else if (selection.provider == LyricsAiProvider.doubao) {
        responseText = await _callOpenAiCompatible(
          url: _doubaoChatCompletionsUrl,
          apiKey: apiKey,
          modelId: modelId,
          prompt: prompt,
          jpegBytes: jpegBytes,
          cancelToken: cancelToken,
          includeJsonResponseFormat: false,
        );
      } else {
        // OpenRouter or other OpenAI-compatible built-in providers.
        responseText = await _callOpenAiCompatible(
          url: CustomAiEndpoints.openAiChatCompletionsUrl(''),
          apiKey: apiKey,
          modelId: modelId,
          prompt: prompt,
          jpegBytes: jpegBytes,
          cancelToken: cancelToken,
          includeJsonResponseFormat: true,
        );
      }

      return parseSchemesFromText(responseText);
    } on AiPaletteException {
      rethrow;
    } on DioException catch (e) {
      throw AiPaletteException(_formatDioError(e));
    } on FormatException catch (e) {
      throw AiPaletteException('Failed to parse AI palette response: ${e.message}');
    }
  }

  Future<String> _callGoogle({
    required String baseUrl,
    required String apiKey,
    required String modelId,
    required String prompt,
    required Uint8List jpegBytes,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.post(
      CustomAiEndpoints.googleGenerateContentUrl(baseUrl, modelId),
      queryParameters: {'key': apiKey},
      options: Options(headers: const {'Content-Type': 'application/json'}),
      data: buildGooglePayload(prompt: prompt, jpegBytes: jpegBytes),
      cancelToken: cancelToken,
    );
    final data = response.data;
    if (data is Map) {
      final candidates = data['candidates'];
      if (candidates is List && candidates.isNotEmpty) {
        final content = candidates.first is Map
            ? candidates.first['content']
            : null;
        final parts = content is Map ? content['parts'] : null;
        if (parts is List) {
          final buffer = StringBuffer();
          for (final part in parts) {
            if (part is Map && part['text'] is String) {
              buffer.write(part['text']);
            }
          }
          if (buffer.isNotEmpty) return buffer.toString();
        }
      }
    }
    throw const FormatException('Empty response from Google AI Studio.');
  }

  Future<String> _callOpenAiCompatible({
    required String url,
    required String apiKey,
    required String modelId,
    required String prompt,
    required Uint8List jpegBytes,
    required bool includeJsonResponseFormat,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.post(
      url,
      options: Options(
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
      ),
      data: buildOpenAiCompatiblePayload(
        modelId: modelId,
        prompt: prompt,
        jpegBytes: jpegBytes,
        includeJsonResponseFormat: includeJsonResponseFormat,
      ),
      cancelToken: cancelToken,
    );
    final data = response.data;
    if (data is Map) {
      final choices = data['choices'];
      if (choices is List && choices.isNotEmpty) {
        final message = choices.first is Map ? choices.first['message'] : null;
        final content = message is Map ? message['content'] : null;
        if (content is String && content.trim().isNotEmpty) {
          return content;
        }
        if (content is List) {
          final buffer = StringBuffer();
          for (final part in content) {
            if (part is Map && part['text'] is String) {
              buffer.write(part['text']);
            }
          }
          if (buffer.isNotEmpty) return buffer.toString();
        }
      }
    }
    throw const FormatException('Empty response from AI provider.');
  }

  String _formatDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map) {
      final errorMap = data['error'];
      if (errorMap is Map) {
        final msg = errorMap['message']?.toString().trim();
        if (msg != null && msg.isNotEmpty) {
          return statusCode == null ? msg : '[$statusCode] $msg';
        }
      } else if (data['message'] is String) {
        final msg = (data['message'] as String).trim();
        if (msg.isNotEmpty) {
          return statusCode == null ? msg : '[$statusCode] $msg';
        }
      }
    }
    final message = error.message?.trim();
    if (message != null && message.isNotEmpty) {
      return statusCode == null ? message : '[$statusCode] $message';
    }
    return statusCode == null
        ? 'Network request failed.'
        : 'Request failed (HTTP $statusCode).';
  }
}
