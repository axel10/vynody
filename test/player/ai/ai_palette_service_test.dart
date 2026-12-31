import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:vynody/player/ai/ai_palette_service.dart';
import 'package:vynody/player/settings/theme_color_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiPaletteService.parseHexColor', () {
    test('parses valid hex formats and rejects invalid values', () {
      expect(AiPaletteService.parseHexColor('#1a2b3c'), const Color(0xFF1A2B3C));
      expect(AiPaletteService.parseHexColor('1A2B3C'), const Color(0xFF1A2B3C));
      expect(AiPaletteService.parseHexColor('#80112233'), const Color(0xFF112233));
      expect(AiPaletteService.parseHexColor('rgb(1,2,3)'), isNull);
      expect(AiPaletteService.parseHexColor('#12345'), isNull);
      expect(AiPaletteService.parseHexColor(123456), isNull);
    });
  });

  group('AiPaletteService.buildPrompt', () {
    test('includes sampled edge colors, unsatisfactory mesh colors, and language hint', () {
      final prompt = AiPaletteService.buildPrompt(
        const AiPaletteRequestContext(
          songTitle: 'Blue Hour',
          artist: 'Test Artist',
          rightEdgeColor: Color(0xFF112233),
          bottomEdgeColor: Color(0xFF445566),
          currentMeshColors: [
            Color(0xFF101010),
            Color(0xFF202020),
            Color(0xFF303030),
            Color(0xFF404040),
          ],
          languageCode: 'zh',
        ),
      );

      expect(prompt, contains('rightEdgeColor'));
      expect(prompt, contains('#112233'));
      expect(prompt, contains('bottomEdgeColor'));
      expect(prompt, contains('#445566'));
      expect(prompt, contains('#101010'));
      expect(prompt, contains('Simplified Chinese'));
      expect(prompt, contains('STRICTLY 2 schemes'));
      expect(prompt, contains('Dark / Deep Immersive'));
      expect(prompt, contains('Bright / Airy'));
      expect(prompt, contains('blendedLandscape'));
      expect(prompt, contains('blendedPortrait'));
    });
  });

  group('AiPaletteService.parseSchemesFromText', () {
    test('parses fenced JSON response and filters invalid schemes', () {
      const responseText = '''
Here are your palettes:
```json
{
  "schemes": [
    {
      "name": "深邃夜蓝",
      "description": "保留冷色氛围并提升歌词对比度。",
      "mesh": ["#0F172A", "#1E293B", "#172554", "#312E81"],
      "blendedLandscape": { "near": "#101A2C", "far": "#1E3A5F" },
      "blendedPortrait": { "near": "#131C30", "far": "#263B59" }
    },
    {
      "name": "损坏方案",
      "description": "缺少有效色值应被过滤。",
      "mesh": ["not-a-color", "#111111", "#222222", "#333333"],
      "blendedLandscape": { "near": "#111111", "far": "#222222" },
      "blendedPortrait": { "near": "#111111", "far": "#222222" }
    },
    {
      "name": "柔雾青灰",
      "description": "克制的低饱和层次。",
      "mesh": ["#1B262C", "#2C3E50", "#324A5E", "#1F303A"],
      "blendedLandscape": { "near": "#1C2930", "far": "#2D424D" },
      "blendedPortrait": { "near": "#19252B", "far": "#2A3E48" }
    }
  ]
}
```
''';

      final schemes = AiPaletteService.parseSchemesFromText(responseText);
      expect(schemes, hasLength(2));
      expect(schemes.first.name, '深邃夜蓝');
      final map = schemes.first.toThemeColorsMap();
      expect(map['mesh1'], const Color(0xFF0F172A));
      expect(
        map[ThemeColorHelper.blendedLandscapeNearKey],
        const Color(0xFF101A2C),
      );
      expect(
        map[ThemeColorHelper.blendedPortraitFarKey],
        const Color(0xFF263B59),
      );
    });

    test('throws FormatException when no valid schemes exist', () {
      expect(
        () => AiPaletteService.parseSchemesFromText('plain text without json'),
        throwsFormatException,
      );
    });
  });

  group('AiPaletteService payloads', () {
    test('builds Google and OpenAI-compatible multimodal payloads', () {
      final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]);
      final google = AiPaletteService.buildGooglePayload(
        prompt: 'hello',
        jpegBytes: jpeg,
      );
      expect(google['generationConfig']['responseMimeType'], 'application/json');
      final parts = google['contents'][0]['parts'] as List;
      expect(parts[1]['inlineData']['mimeType'], 'image/jpeg');

      final openAi = AiPaletteService.buildOpenAiCompatiblePayload(
        modelId: 'test-vision',
        prompt: 'hello',
        jpegBytes: jpeg,
      );
      expect(openAi['model'], 'test-vision');
      expect(openAi['response_format'], {'type': 'json_object'});
      final content = openAi['messages'][0]['content'] as List;
      expect(
        content[1]['image_url']['url'].toString(),
        startsWith('data:image/jpeg;base64,'),
      );
    });
  });

  group('AiPaletteService.prepareCoverJpeg', () {
    test('downscales oversized cover images to maxDimension', () async {
      final source = img.Image(width: 1024, height: 512);
      img.fill(source, color: img.ColorRgb8(24, 48, 96));
      final pngBytes = Uint8List.fromList(img.encodePng(source));

      final jpegBytes = await AiPaletteService.prepareCoverJpeg(
        pngBytes,
        maxDimension: 512,
      );
      final decoded = img.decodeJpg(jpegBytes);
      expect(decoded, isNotNull);
      expect(decoded!.width, 512);
      expect(decoded.height, 256);
    });
  });
}
