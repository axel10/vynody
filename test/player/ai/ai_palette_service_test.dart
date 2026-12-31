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
      expect(prompt, contains('STRICTLY 6 schemes'));
      expect(prompt, contains('Dark / Deep Immersive'));
      expect(prompt, contains('Bright / Airy'));
      expect(prompt, contains('"tone": "dark"'));
      expect(prompt, contains('"tone": "bright"'));
      expect(prompt, contains('"isPrimary": true'));
      expect(prompt, contains('blendedLandscape'));
      expect(prompt, contains('blendedPortrait'));
      expect(prompt, contains('Apple Music'));
      expect(prompt, contains('solid color'));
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

    test('parses 3 dark + 3 bright schemes, promotes primary first, and normalizes priorities', () {
      const responseText = '''
{
  "schemes": [
    {
      "name": "暗调备选A",
      "description": "d1",
      "tone": "dark",
      "isPrimary": false,
      "mesh": ["#0F172A", "#1E293B", "#172554", "#312E81"],
      "blendedLandscape": { "near": "#101A2C", "far": "#1E3A5F" },
      "blendedPortrait": { "near": "#131C30", "far": "#263B59" }
    },
    {
      "name": "暗调首选",
      "description": "d0",
      "tone": "dark",
      "isPrimary": true,
      "mesh": ["#0C1322", "#162033", "#1A2942", "#223350"],
      "blendedLandscape": { "near": "#0E1628", "far": "#1C2E4C" },
      "blendedPortrait": { "near": "#10192D", "far": "#203455" }
    },
    {
      "name": "暗调备选B",
      "description": "d2",
      "tone": "dark",
      "isPrimary": true,
      "mesh": ["#121826", "#1C2536", "#232F46", "#2B3A54"],
      "blendedLandscape": { "near": "#141B2B", "far": "#24324A" },
      "blendedPortrait": { "near": "#161E30", "far": "#283750" }
    },
    {
      "name": "亮调A",
      "description": "b0",
      "tone": "bright",
      "isPrimary": false,
      "mesh": ["#4F7CAC", "#5E8EC0", "#6B9BD2", "#78A9DF"],
      "blendedLandscape": { "near": "#46709E", "far": "#5A88B8" },
      "blendedPortrait": { "near": "#4A75A4", "far": "#608FBF" }
    },
    {
      "name": "亮调B",
      "description": "b1",
      "tone": "bright",
      "isPrimary": false,
      "mesh": ["#5A7D7C", "#6A8F8E", "#7AA1A0", "#89B3B2"],
      "blendedLandscape": { "near": "#507271", "far": "#638887" },
      "blendedPortrait": { "near": "#547776", "far": "#688E8D" }
    },
    {
      "name": "亮调C",
      "description": "b2",
      "tone": "bright",
      "isPrimary": false,
      "mesh": ["#7A6C9D", "#8A7CAF", "#9A8CC1", "#AA9CD3"],
      "blendedLandscape": { "near": "#6E6091", "far": "#8172A6" },
      "blendedPortrait": { "near": "#736596", "far": "#8677AB" }
    }
  ]
}
''';

      final schemes = AiPaletteService.parseSchemesFromText(responseText);
      expect(schemes, hasLength(6));

      final darks = schemes.where((s) => s.tone == PaletteTone.dark).toList();
      final brights = schemes
          .where((s) => s.tone == PaletteTone.bright)
          .toList();
      expect(darks, hasLength(3));
      expect(brights, hasLength(3));

      // First marked primary in dark group stays first & primary; duplicate is demoted.
      expect(darks.first.name, '暗调首选');
      expect(darks.first.isPrimary, isTrue);
      expect(darks.where((s) => s.isPrimary), hasLength(1));

      // When no primary is specified in bright group, first one is promoted.
      expect(brights.first.name, '亮调A');
      expect(brights.first.isPrimary, isTrue);
      expect(brights.where((s) => s.isPrimary), hasLength(1));
    });

    test('infers tone from average mesh HSV value when omitted', () {
      const responseText = '''
{
  "schemes": [
    {
      "name": "无标记亮",
      "description": "",
      "mesh": ["#6699CC", "#77AADD", "#88BBEE", "#99CCFF"],
      "blendedLandscape": { "near": "#5588BB", "far": "#6699CC" },
      "blendedPortrait": { "near": "#5588BB", "far": "#6699CC" }
    },
    {
      "name": "无标记暗",
      "description": "",
      "mesh": ["#0A1020", "#10182C", "#162038", "#1C2844"],
      "blendedLandscape": { "near": "#0D1426", "far": "#152038" },
      "blendedPortrait": { "near": "#0D1426", "far": "#152038" }
    }
  ]
}
''';

      final schemes = AiPaletteService.parseSchemesFromText(responseText);
      expect(schemes, hasLength(2));
      expect(schemes[0].name, '无标记暗');
      expect(schemes[0].tone, PaletteTone.dark);
      expect(schemes[0].isPrimary, isTrue);
      expect(schemes[1].name, '无标记亮');
      expect(schemes[1].tone, PaletteTone.bright);
      expect(schemes[1].isPrimary, isTrue);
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
