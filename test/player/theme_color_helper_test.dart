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
  });
}
