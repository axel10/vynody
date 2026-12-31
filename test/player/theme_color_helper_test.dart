import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/settings/theme_color_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeColorHelper - calculateAutoMeshDarkOpacity', () {
    test('returns targetOpacity for empty color list', () {
      final opacity = ThemeColorHelper.calculateAutoMeshDarkOpacity(
        [],
        targetOpacity: 0.30,
      );
      expect(opacity, 0.30);
    });

    test('returns 0.0 when all colors are dark (luminance <= 0.22)', () {
      final darkColors = [
        const Color(0xFF0F172A), // very dark slate
        const Color(0xFF1E1E1E), // dark gray
        const Color(0xFF050505), // near black
        const Color(0xFF1A1F2C), // dark blue-gray
      ];
      final opacity = ThemeColorHelper.calculateAutoMeshDarkOpacity(
        darkColors,
        targetOpacity: 0.30,
      );
      expect(opacity, 0.0);
    });

    test('returns targetOpacity when there is high luminance color (>= 0.55)', () {
      final brightColors = [
        const Color(0xFF0F172A),
        Colors.white, // luminance 1.0
        const Color(0xFF1E1E1E),
      ];
      final opacity = ThemeColorHelper.calculateAutoMeshDarkOpacity(
        brightColors,
        targetOpacity: 0.30,
      );
      expect(opacity, 0.30);
    });

    test('interpolates smoothly between lower and upper luminance thresholds', () {
      // Color with luminance around ~0.385 (between 0.22 and 0.55)
      final midColor = const Color(0xFF9E9E9E); // gray
      final opacity = ThemeColorHelper.calculateAutoMeshDarkOpacity(
        [midColor],
        targetOpacity: 0.30,
      );
      expect(opacity, greaterThan(0.0));
      expect(opacity, lessThan(0.30));
    });
  });

  group('SettingsService - Dynamic Mesh Dark Layer Settings', () {
    test('defaults and updates playbackMeshBackgroundNormalOpacity and autoDarkLayer', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      // Default values
      expect(settings.playbackMeshBackgroundNormalOpacity, 0.0);
      expect(settings.playbackMeshGradientNormalOpacity, 0.15);
      expect(settings.playbackMeshBackgroundLyricsOpacity, 0.1);
      expect(settings.playbackMeshGradientLyricsOpacity, 0.25);
      expect(settings.playbackMeshBackgroundSpeed, 0.4);
      expect(settings.playbackMeshGradientSpeed, 0.4);
      expect(settings.playbackMeshBackgroundAutoDarkLayer, false);

      // Updates
      settings.playbackMeshBackgroundNormalOpacity = 0.45;
      settings.playbackMeshGradientNormalOpacity = 0.30;
      settings.playbackMeshBackgroundLyricsOpacity = 0.25;
      settings.playbackMeshGradientLyricsOpacity = 0.35;
      settings.playbackMeshBackgroundSpeed = 0.8;
      settings.playbackMeshBackgroundAutoDarkLayer = true;

      expect(settings.playbackMeshBackgroundNormalOpacity, 0.45);
      expect(settings.playbackMeshGradientNormalOpacity, 0.30);
      expect(settings.playbackMeshBackgroundLyricsOpacity, 0.25);
      expect(settings.playbackMeshGradientLyricsOpacity, 0.35);
      expect(settings.playbackMeshBackgroundSpeed, 0.8);
      expect(settings.playbackMeshBackgroundAutoDarkLayer, true);

      // Reset visualizer appearance
      settings.resetVisualizerAppearance();
      expect(settings.playbackMeshBackgroundNormalOpacity, 0.0);
      expect(settings.playbackMeshGradientNormalOpacity, 0.15);
      expect(settings.playbackMeshBackgroundLyricsOpacity, 0.1);
      expect(settings.playbackMeshGradientLyricsOpacity, 0.25);
      expect(settings.playbackMeshBackgroundSpeed, 0.4);
      expect(settings.playbackMeshBackgroundAutoDarkLayer, false);
    });
  });

  group('ThemeColorHelper - palette source & AI lock', () {
    test('serializes AI source marker without polluting blobToColors map', () {
      const colors = {
        'mesh1': Color(0xFF102030),
        'mesh2': Color(0xFF203040),
        'mesh3': Color(0xFF304050),
        'mesh4': Color(0xFF405060),
        ThemeColorHelper.blendedLandscapeNearKey: Color(0xFF112233),
        ThemeColorHelper.blendedLandscapeFarKey: Color(0xFF223344),
        ThemeColorHelper.blendedPortraitNearKey: Color(0xFF334455),
        ThemeColorHelper.blendedPortraitFarKey: Color(0xFF445566),
      };

      final blob = ThemeColorHelper.colorsMapToBlob(
        colors,
        source: ThemeColorHelper.paletteSourceAi,
      );

      expect(
        ThemeColorHelper.readPaletteSource(blob),
        ThemeColorHelper.paletteSourceAi,
      );
      expect(ThemeColorHelper.isAiLockedPaletteBlob(blob), isTrue);

      final parsed = ThemeColorHelper.blobToColors(blob);
      expect(parsed.containsKey(ThemeColorHelper.paletteSourceKey), isFalse);
      expect(parsed['mesh1'], const Color(0xFF102030));
      expect(
        parsed[ThemeColorHelper.blendedLandscapeNearKey],
        const Color(0xFF112233),
      );
      expect(
        parsed[ThemeColorHelper.blendedPortraitFarKey],
        const Color(0xFF445566),
      );
    });

    test('returns null source and false lock for legacy blobs without marker', () {
      final legacyBlob = ThemeColorHelper.colorsMapToBlob(const {
        'dominant': Color(0xFF111111),
      });

      expect(ThemeColorHelper.readPaletteSource(legacyBlob), isNull);
      expect(ThemeColorHelper.isAiLockedPaletteBlob(legacyBlob), isFalse);
      expect(ThemeColorHelper.readPaletteSource(null), isNull);
      expect(ThemeColorHelper.isAiLockedPaletteBlob(null), isFalse);
    });

    test('mode-scoped AI mesh only preserves algoMesh backup and isolates blended mode', () {
      const algoMesh = [
        Color(0xFF111111),
        Color(0xFF222222),
        Color(0xFF333333),
        Color(0xFF444444),
      ];
      const aiMesh = [
        Color(0xFFAA1111),
        Color(0xFFBB2222),
        Color(0xFFCC3333),
        Color(0xFFDD4444),
      ];
      const baseColors = {
        'dominant': Color(0xFF010203),
        'mesh1': Color(0xFF111111),
        'mesh2': Color(0xFF222222),
        'mesh3': Color(0xFF333333),
        'mesh4': Color(0xFF444444),
      };

      const profile = SongPaletteProfile(
        meshActive: PaletteChoice.ai,
        blendedActive: PaletteChoice.algorithm,
        algoMeshColors: algoMesh,
        aiMeshSchemes: [
          SavedMeshPaletteScheme(
            name: '深海暗调',
            description: '沉稳深蓝',
            colors: aiMesh,
          ),
        ],
      );
      final blob = ThemeColorHelper.buildPaletteBlob(baseColors, profile);

      final parsedColors = ThemeColorHelper.blobToColors(blob);
      expect(parsedColors['mesh1'], aiMesh[0]);
      expect(parsedColors['mesh4'], aiMesh[3]);
      expect(parsedColors[ThemeColorHelper.algoMesh1Key], algoMesh[0]);
      expect(parsedColors[ThemeColorHelper.algoMesh2Key], algoMesh[1]);
      expect(
        parsedColors.containsKey(ThemeColorHelper.blendedLandscapeNearKey),
        isFalse,
      );
      expect(
        parsedColors.containsKey(ThemeColorHelper.blendedPortraitFarKey),
        isFalse,
      );

      final roundTripped = ThemeColorHelper.readPaletteProfile(blob);
      expect(roundTripped.meshActive, PaletteChoice.ai);
      expect(roundTripped.blendedActive, PaletteChoice.algorithm);
      expect(roundTripped.algoMeshColors, algoMesh);
      expect(roundTripped.aiMeshColors, aiMesh);
      expect(roundTripped.aiMeshName, '深海暗调');
      expect(roundTripped.aiMeshSchemes.first.description, '沉稳深蓝');
      expect(roundTripped.hasAiBlended, isFalse);
      expect(ThemeColorHelper.isAiLockedPaletteBlob(blob), isTrue);
    });

    test('mode-scoped AI blended only leaves mesh in algorithm mode', () {
      const algoMesh = [
        Color(0xFF123456),
        Color(0xFF234567),
        Color(0xFF345678),
        Color(0xFF456789),
      ];
      const aiBlended = BlendedPaletteColors(
        landscapeNear: Color(0xFF102030),
        landscapeFar: Color(0xFF203040),
        portraitNear: Color(0xFF304050),
        portraitFar: Color(0xFF405060),
      );
      const baseColors = {
        'mesh1': Color(0xFF123456),
        'mesh2': Color(0xFF234567),
        'mesh3': Color(0xFF345678),
        'mesh4': Color(0xFF456789),
      };

      const profile = SongPaletteProfile(
        meshActive: PaletteChoice.algorithm,
        blendedActive: PaletteChoice.ai,
        algoMeshColors: algoMesh,
        aiBlendedSchemes: [
          SavedBlendedPaletteScheme(name: '暮光亮调', colors: aiBlended),
        ],
      );
      final blob = ThemeColorHelper.buildPaletteBlob(baseColors, profile);
      final parsedColors = ThemeColorHelper.blobToColors(blob);

      expect(parsedColors['mesh1'], algoMesh[0]);
      expect(parsedColors['mesh2'], algoMesh[1]);
      expect(parsedColors.containsKey(ThemeColorHelper.algoMesh1Key), isFalse);
      expect(
        parsedColors[ThemeColorHelper.blendedLandscapeNearKey],
        aiBlended.landscapeNear,
      );
      expect(
        parsedColors[ThemeColorHelper.blendedPortraitFarKey],
        aiBlended.portraitFar,
      );

      final roundTripped = ThemeColorHelper.readPaletteProfile(blob);
      expect(roundTripped.meshActive, PaletteChoice.algorithm);
      expect(roundTripped.blendedActive, PaletteChoice.ai);
      expect(roundTripped.aiBlendedName, '暮光亮调');
    });

    test('switching mesh back to algorithm keeps saved AI palettes and lock', () {
      const algoMesh = [
        Color(0xFF111111),
        Color(0xFF222222),
        Color(0xFF333333),
        Color(0xFF444444),
      ];
      const aiMesh = [
        Color(0xFFAA1111),
        Color(0xFFBB2222),
        Color(0xFFCC3333),
        Color(0xFFDD4444),
      ];
      const aiBlended = BlendedPaletteColors(
        landscapeNear: Color(0xFF102030),
        landscapeFar: Color(0xFF203040),
        portraitNear: Color(0xFF304050),
        portraitFar: Color(0xFF405060),
      );
      const switchedBack = SongPaletteProfile(
        meshActive: PaletteChoice.algorithm,
        blendedActive: PaletteChoice.ai,
        algoMeshColors: algoMesh,
        aiMeshSchemes: [SavedMeshPaletteScheme(name: '', colors: aiMesh)],
        aiBlendedSchemes: [
          SavedBlendedPaletteScheme(name: '', colors: aiBlended),
        ],
      );

      final blob = ThemeColorHelper.buildPaletteBlob(const {}, switchedBack);
      final colors = ThemeColorHelper.blobToColors(blob);
      expect(colors['mesh1'], algoMesh[0]);
      expect(colors[ThemeColorHelper.blendedLandscapeNearKey], aiBlended.landscapeNear);
      expect(ThemeColorHelper.hasSavedAiPalette(blob), isTrue);
      expect(ThemeColorHelper.isAiLockedPaletteBlob(blob), isTrue);

      // Even if both modes are switched back to algorithm, lock & saved AI remain.
      final bothAlgo = switchedBack.copyWith(blendedActive: PaletteChoice.algorithm);
      final bothAlgoBlob = ThemeColorHelper.buildPaletteBlob(const {}, bothAlgo);
      final bothAlgoColors = ThemeColorHelper.blobToColors(bothAlgoBlob);
      expect(bothAlgoColors['mesh1'], algoMesh[0]);
      expect(
        bothAlgoColors.containsKey(ThemeColorHelper.blendedLandscapeNearKey),
        isFalse,
      );
      expect(ThemeColorHelper.hasSavedAiPalette(bothAlgoBlob), isTrue);
      expect(ThemeColorHelper.isAiLockedPaletteBlob(bothAlgoBlob), isTrue);
    });

    test('preserves both dark and bright AI schemes and switches active index', () {
      const darkMesh = [
        Color(0xFF101828),
        Color(0xFF182438),
        Color(0xFF203048),
        Color(0xFF283C58),
      ];
      const brightMesh = [
        Color(0xFF406898),
        Color(0xFF5078A8),
        Color(0xFF6088B8),
        Color(0xFF7098C8),
      ];
      const profile = SongPaletteProfile(
        meshActive: PaletteChoice.ai,
        aiMeshSchemes: [
          SavedMeshPaletteScheme(
            name: '暗夜沉静',
            description: '深邃暗调',
            colors: darkMesh,
            tone: PaletteTone.dark,
            isPrimary: true,
          ),
          SavedMeshPaletteScheme(
            name: '晴空明朗',
            description: '明快亮调',
            colors: brightMesh,
            tone: PaletteTone.bright,
            isPrimary: false,
          ),
        ],
        activeAiMeshIndex: 0,
      );

      final blob = ThemeColorHelper.buildPaletteBlob(const {}, profile);
      final colors0 = ThemeColorHelper.blobToColors(blob);
      expect(colors0['mesh1'], darkMesh[0]);

      final parsed = ThemeColorHelper.readPaletteProfile(blob);
      expect(parsed.aiMeshSchemes.length, 2);
      expect(parsed.activeAiMeshIndex, 0);
      expect(parsed.aiMeshSchemes[0].tone, PaletteTone.dark);
      expect(parsed.aiMeshSchemes[0].isPrimary, isTrue);
      expect(parsed.aiMeshSchemes[1].name, '晴空明朗');
      expect(parsed.aiMeshSchemes[1].tone, PaletteTone.bright);
      expect(parsed.aiMeshSchemes[1].isPrimary, isFalse);

      final switched = parsed.copyWith(activeAiMeshIndex: 1);
      final switchedBlob = ThemeColorHelper.buildPaletteBlob(const {}, switched);
      final colors1 = ThemeColorHelper.blobToColors(switchedBlob);
      expect(colors1['mesh1'], brightMesh[0]);

      final parsedSwitched = ThemeColorHelper.readPaletteProfile(switchedBlob);
      expect(parsedSwitched.aiMeshSchemes.length, 2);
      expect(parsedSwitched.activeAiMeshIndex, 1);
      expect(parsedSwitched.aiMeshSchemes[0].colors, darkMesh);
    });

    test('reads legacy single-slot __aiMesh/__aiBlended blob format', () {
      final legacyBlob = ThemeColorHelper.colorsMapToBlob(const {
        'mesh1': Color(0xFF112233),
        'mesh2': Color(0xFF223344),
        'mesh3': Color(0xFF334455),
        'mesh4': Color(0xFF445566),
      });
      final decoded = jsonDecode(utf8.decode(legacyBlob)) as Map<String, dynamic>;
      decoded[ThemeColorHelper.meshActiveKey] = 'ai';
      decoded[ThemeColorHelper.blendedActiveKey] = 'ai';
      decoded[ThemeColorHelper.aiMeshKey] = [
        const Color(0xFFAA1111).toARGB32(),
        const Color(0xFFBB2222).toARGB32(),
        const Color(0xFFCC3333).toARGB32(),
        const Color(0xFFDD4444).toARGB32(),
      ];
      decoded[ThemeColorHelper.aiMeshNameKey] = '旧版方案';
      decoded[ThemeColorHelper.aiBlendedKey] = const BlendedPaletteColors(
        landscapeNear: Color(0xFF102030),
        landscapeFar: Color(0xFF203040),
        portraitNear: Color(0xFF304050),
        portraitFar: Color(0xFF405060),
      ).toJson();
      decoded[ThemeColorHelper.aiBlendedNameKey] = '旧版融合';
      final bytes = Uint8List.fromList(utf8.encode(jsonEncode(decoded)));

      final profile = ThemeColorHelper.readPaletteProfile(bytes);
      expect(profile.meshActive, PaletteChoice.ai);
      expect(profile.blendedActive, PaletteChoice.ai);
      expect(profile.aiMeshSchemes.length, 1);
      expect(profile.aiMeshName, '旧版方案');
      expect(profile.aiBlendedSchemes.length, 1);
      expect(profile.aiBlendedName, '旧版融合');
    });

    test('reads legacy AI blob without new profile keys for backward compatibility', () {
      final legacyAiBlob = ThemeColorHelper.colorsMapToBlob(
        const {
          'mesh1': Color(0xFF102030),
          'mesh2': Color(0xFF203040),
          'mesh3': Color(0xFF304050),
          'mesh4': Color(0xFF405060),
          ThemeColorHelper.blendedLandscapeNearKey: Color(0xFF112233),
          ThemeColorHelper.blendedLandscapeFarKey: Color(0xFF223344),
          ThemeColorHelper.blendedPortraitNearKey: Color(0xFF334455),
          ThemeColorHelper.blendedPortraitFarKey: Color(0xFF445566),
        },
        source: ThemeColorHelper.paletteSourceAi,
      );

      final profile = ThemeColorHelper.readPaletteProfile(legacyAiBlob);
      expect(profile.meshActive, PaletteChoice.ai);
      expect(profile.blendedActive, PaletteChoice.ai);
      expect(profile.algoMeshColors, isNull);
      expect(profile.hasAiMesh, isTrue);
      expect(profile.hasAiBlended, isTrue);
      expect(profile.aiMeshColors![0], const Color(0xFF102030));
      expect(
        profile.aiBlendedColors!.portraitFar,
        const Color(0xFF445566),
      );
    });
  });

  group('ThemeColorHelper - custom palette & hex helpers', () {
    test('serializes and restores independent custom mesh and blended palettes', () {
      const algoMesh = [
        Color(0xFF111111),
        Color(0xFF222222),
        Color(0xFF333333),
        Color(0xFF444444),
      ];
      const customMesh = [
        Color(0xFF1A2B3C),
        Color(0xFF2B3C4D),
        Color(0xFF3C4D5E),
        Color(0xFF4D5E6F),
      ];
      const customBlended = BlendedPaletteColors(
        landscapeNear: Color(0xFF102030),
        landscapeFar: Color(0xFF203040),
        portraitNear: Color(0xFF304050),
        portraitFar: Color(0xFF405060),
      );

      // Mesh custom only
      const meshOnly = SongPaletteProfile(
        meshActive: PaletteChoice.custom,
        blendedActive: PaletteChoice.algorithm,
        algoMeshColors: algoMesh,
        customMeshColors: customMesh,
      );
      final meshBlob = ThemeColorHelper.buildPaletteBlob(const {}, meshOnly);
      expect(
        ThemeColorHelper.readPaletteSource(meshBlob),
        ThemeColorHelper.paletteSourceCustom,
      );
      expect(ThemeColorHelper.isAiLockedPaletteBlob(meshBlob), isTrue);
      expect(ThemeColorHelper.hasSavedAiPalette(meshBlob), isFalse);

      final meshColors = ThemeColorHelper.blobToColors(meshBlob);
      expect(meshColors['mesh1'], customMesh[0]);
      expect(meshColors['mesh4'], customMesh[3]);
      expect(meshColors[ThemeColorHelper.algoMesh1Key], algoMesh[0]);
      expect(meshColors[ThemeColorHelper.algoMesh2Key], algoMesh[1]);
      expect(
        meshColors.containsKey(ThemeColorHelper.blendedLandscapeNearKey),
        isFalse,
      );

      final parsedMeshOnly = ThemeColorHelper.readPaletteProfile(meshBlob);
      expect(parsedMeshOnly.meshActive, PaletteChoice.custom);
      expect(parsedMeshOnly.blendedActive, PaletteChoice.algorithm);
      expect(parsedMeshOnly.customMeshColors, customMesh);
      expect(parsedMeshOnly.customBlendedColors, isNull);

      // Blended custom only
      const blendedOnly = SongPaletteProfile(
        meshActive: PaletteChoice.algorithm,
        blendedActive: PaletteChoice.custom,
        algoMeshColors: algoMesh,
        customBlendedColors: customBlended,
      );
      final blendedBlob = ThemeColorHelper.buildPaletteBlob(
        const {},
        blendedOnly,
      );
      expect(ThemeColorHelper.isAiLockedPaletteBlob(blendedBlob), isTrue);
      final blendedColors = ThemeColorHelper.blobToColors(blendedBlob);
      expect(blendedColors['mesh1'], algoMesh[0]);
      expect(
        blendedColors[ThemeColorHelper.blendedLandscapeNearKey],
        customBlended.landscapeNear,
      );
      expect(
        blendedColors[ThemeColorHelper.blendedPortraitFarKey],
        customBlended.portraitFar,
      );
      final parsedBlendedOnly = ThemeColorHelper.readPaletteProfile(
        blendedBlob,
      );
      expect(parsedBlendedOnly.meshActive, PaletteChoice.algorithm);
      expect(parsedBlendedOnly.blendedActive, PaletteChoice.custom);
      expect(
        parsedBlendedOnly.customBlendedColors!.portraitNear,
        customBlended.portraitNear,
      );
    });

    test('coexists with AI schemes without overwriting when switching modes', () {
      const algoMesh = [
        Color(0xFF111111),
        Color(0xFF222222),
        Color(0xFF333333),
        Color(0xFF444444),
      ];
      const aiMesh = [
        Color(0xFFAA1111),
        Color(0xFFBB2222),
        Color(0xFFCC3333),
        Color(0xFFDD4444),
      ];
      const customMesh = [
        Color(0xFF11AA22),
        Color(0xFF22BB33),
        Color(0xFF33CC44),
        Color(0xFF44DD55),
      ];

      const profile = SongPaletteProfile(
        meshActive: PaletteChoice.custom,
        algoMeshColors: algoMesh,
        aiMeshSchemes: [SavedMeshPaletteScheme(name: 'AI', colors: aiMesh)],
        customMeshColors: customMesh,
      );
      final blob = ThemeColorHelper.buildPaletteBlob(const {}, profile);
      expect(
        ThemeColorHelper.readPaletteSource(blob),
        ThemeColorHelper.paletteSourceAi,
      );
      expect(ThemeColorHelper.isAiLockedPaletteBlob(blob), isTrue);

      final parsed = ThemeColorHelper.readPaletteProfile(blob);
      expect(parsed.meshActive, PaletteChoice.custom);
      expect(parsed.aiMeshColors, aiMesh);
      expect(parsed.customMeshColors, customMesh);

      final aiActive = ThemeColorHelper.resolveActiveColors(
        const {},
        parsed.copyWith(meshActive: PaletteChoice.ai),
      );
      expect(aiActive['mesh1'], aiMesh[0]);
      expect(aiActive[ThemeColorHelper.algoMesh1Key], algoMesh[0]);

      final algoActive = ThemeColorHelper.resolveActiveColors(
        const {},
        parsed.copyWith(meshActive: PaletteChoice.algorithm),
      );
      expect(algoActive['mesh1'], algoMesh[0]);
      expect(algoActive.containsKey(ThemeColorHelper.algoMesh1Key), isFalse);
    });

    test('falls back to algorithm when active choice lacks saved custom colors', () {
      final raw = Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            ThemeColorHelper.meshActiveKey: 'custom',
            ThemeColorHelper.blendedActiveKey: 'custom',
            'mesh1': const Color(0xFF112233).toARGB32(),
            'mesh2': const Color(0xFF223344).toARGB32(),
            'mesh3': const Color(0xFF334455).toARGB32(),
            'mesh4': const Color(0xFF445566).toARGB32(),
          }),
        ),
      );
      final parsed = ThemeColorHelper.readPaletteProfile(raw);
      expect(parsed.meshActive, PaletteChoice.algorithm);
      expect(parsed.blendedActive, PaletteChoice.algorithm);
    });

    test('formatHexRgb and parseHexColor handle edge cases', () {
      expect(ThemeColorHelper.formatHexRgb(const Color(0x801A2B3C)), '#1A2B3C');
      expect(ThemeColorHelper.formatHexRgb(const Color(0xFF00050A)), '#00050A');

      expect(ThemeColorHelper.parseHexColor('#1e293b'), const Color(0xFF1E293B));
      expect(ThemeColorHelper.parseHexColor('  1E293B  '), const Color(0xFF1E293B));
      expect(ThemeColorHelper.parseHexColor('#abc'), const Color(0xFFAABBCC));
      expect(ThemeColorHelper.parseHexColor('f0a'), const Color(0xFFFF00AA));

      expect(ThemeColorHelper.parseHexColor(''), isNull);
      expect(ThemeColorHelper.parseHexColor('#12345'), isNull);
      expect(ThemeColorHelper.parseHexColor('#1234567'), isNull);
      expect(ThemeColorHelper.parseHexColor('#GGGGGG'), isNull);
      expect(ThemeColorHelper.parseHexColor('not-a-color'), isNull);
    });
  });
}
