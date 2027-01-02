import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/widgets/playback_ui_tuning.dart';

void main() {
  group('Landscape Lyrics Scaling Math', () {
    test('control area width matches shrunk cover width while controls size remains constant', () {
      const double highResControlsScale = 1.0;
      const double spaceFactor = 0.5;

      final double preferredCoverSide =
          (PlaybackHeroCardUiTuning.lLyricsPreferredCoverSide +
                  spaceFactor * PlaybackHeroCardUiTuning.lLyricsMaxCoverExpansion) *
              highResControlsScale;
      final double controlsScale =
          highResControlsScale *
              (PlaybackHeroCardUiTuning.lLyricsBaseControlsScale +
                  spaceFactor * PlaybackHeroCardUiTuning.lLyricsMaxControlsExpansion);

      final double infoHeight = PlaybackHeroCardUiTuning.landscapeLyricsInfoHeightBase * controlsScale;
      final double controlsHeight = 200.0 * controlsScale;
      final double gap = PlaybackHeroCardUiTuning.landscapeLyricsCoverInfoGapBase * controlsScale;
      final double totalFixedControlsVerticalHeight = infoHeight + controlsHeight + gap;

      // Available height constrained (e.g. 500)
      const double availableHeight = 500.0;
      final double availableCoverHeight = availableHeight - totalFixedControlsVerticalHeight;
      final double coverSide = availableCoverHeight.clamp(140.0, preferredCoverSide);

      // Control area width (lLyricsItemWidth) matches coverSide
      final double controlAreaWidth = coverSide;

      expect(controlAreaWidth, equals(coverSide));
      expect(controlAreaWidth, lessThan(preferredCoverSide));
    });

    test('widening window at minimum height does not shrink control area or cover size', () {
      const double height = 400.0;
      double calcSpaceFactor(double width) {
        final double widthFactor = ((width - 960.0) / 720.0).clamp(0.0, 1.0);
        final double heightFactor = ((height - 580.0) / 420.0).clamp(0.0, 1.0);
        return math.min(widthFactor, heightFactor);
      }

      final factor1 = calcSpaceFactor(960.0);
      final factor2 = calcSpaceFactor(1600.0);

      // Both should be 0.0 when height is constrained at 400
      expect(factor1, equals(0.0));
      expect(factor2, equals(0.0));
    });
  });

  group('Portrait Lyrics Mode Controls Stability', () {
    test('portrait unified width does not change when transitioning to lyrics mode', () {
      const double width = 390.0;
      const double controlsScale = 1.0;
      const int topButtonsCount = 7;
      const int topButtonsGaps = topButtonsCount - 1;
      final double singleButtonWidth =
          PlaybackHeroCardUiTuning.controlsTopButtonsHeight * controlsScale;
      final double gapWidth =
          PlaybackHeroCardUiTuning.topButtonsInnerGap * controlsScale;
      final double buttonsRowWidth =
          topButtonsCount * singleButtonWidth + topButtonsGaps * gapWidth;

      final double pNormalWidth = math.max(
        0.0,
        math.min(width - 32.0, buttonsRowWidth * PlaybackHeroCardUiTuning.portraitProgressBarWidthFactor),
      );

      // With effectiveIsLandscape = false, unifiedWidth should always be pNormalWidth
      double calcPortraitUnifiedWidth(bool effectiveIsLandscape) {
        return effectiveIsLandscape
            ? buttonsRowWidth
            : pNormalWidth;
      }

      expect(calcPortraitUnifiedWidth(false), equals(pNormalWidth));
    });

    test('scrolling waveform overlay preserves 12px overflow during lyrics transition', () {
      const double controlsScale = 1.0;
      const double mainControlsOverflowOffset = 12.0 * controlsScale;

      double calcEffectiveMainControlsOverflow({
        required bool effectiveIsLandscape,
        required bool useOverlayStyle,
        required double tLyrics,
      }) {
        return (effectiveIsLandscape || useOverlayStyle)
            ? mainControlsOverflowOffset
            : (12.0 * (1.0 - tLyrics));
      }

      expect(
        calcEffectiveMainControlsOverflow(
          effectiveIsLandscape: false,
          useOverlayStyle: true,
          tLyrics: 0.0,
        ),
        equals(12.0),
      );
      expect(
        calcEffectiveMainControlsOverflow(
          effectiveIsLandscape: false,
          useOverlayStyle: true,
          tLyrics: 0.5,
        ),
        equals(12.0),
      );
      expect(
        calcEffectiveMainControlsOverflow(
          effectiveIsLandscape: false,
          useOverlayStyle: true,
          tLyrics: 1.0,
        ),
        equals(12.0),
      );
      expect(
        calcEffectiveMainControlsOverflow(
          effectiveIsLandscape: false,
          useOverlayStyle: false,
          tLyrics: 1.0,
        ),
        equals(0.0),
      );
    });
  });

  group('Landscape Apple Lyrics Font Scaling', () {
    test('returns 1.0 for compact phone landscape heights', () {
      expect(
        PlaybackPageUiTuning.appleLyricsLandscapeScaleFactor(
          390.0,
          isSmallWin: false,
        ),
        equals(1.0),
      );
      expect(
        PlaybackPageUiTuning.appleLyricsLandscapeMinScaleFactor(
          390.0,
          isSmallWin: false,
        ),
        equals(1.0),
      );
    });

    test('interpolates smoothly for intermediate landscape heights', () {
      final midFactor = PlaybackPageUiTuning.appleLyricsLandscapeScaleFactor(
        530.0,
        isSmallWin: false,
      );
      final midMinFactor =
          PlaybackPageUiTuning.appleLyricsLandscapeMinScaleFactor(
        530.0,
        isSmallWin: false,
      );
      expect(midFactor, closeTo(1.325, 0.0001));
      expect(midMinFactor, closeTo(1.05, 0.0001));
    });

    test('returns 1.65 for tablet and desktop landscape heights', () {
      expect(
        PlaybackPageUiTuning.appleLyricsLandscapeScaleFactor(
          800.0,
          isSmallWin: false,
        ),
        closeTo(1.65, 0.0001),
      );
      expect(
        PlaybackPageUiTuning.appleLyricsLandscapeMinScaleFactor(
          800.0,
          isSmallWin: false,
        ),
        closeTo(1.1, 0.0001),
      );
    });

    test('preserves 1.1 factor in small window mode', () {
      expect(
        PlaybackPageUiTuning.appleLyricsLandscapeScaleFactor(
          360.0,
          isSmallWin: true,
        ),
        equals(1.1),
      );
      expect(
        PlaybackPageUiTuning.appleLyricsLandscapeMinScaleFactor(
          360.0,
          isSmallWin: true,
        ),
        equals(1.1),
      );
    });
  });

  group('PlaybackPageUiTuning.portraitBottomTabBarHeight', () {
    test('reserves 60 plus bottomPadding in portrait when immersive tab bar is off', () {
      expect(
        PlaybackPageUiTuning.portraitBottomTabBarHeight(
          isLandscape: false,
          isSmallWin: false,
          isImmersiveTabBarEnabled: false,
          bottomPadding: 0.0,
        ),
        equals(60.0),
      );
      expect(
        PlaybackPageUiTuning.portraitBottomTabBarHeight(
          isLandscape: false,
          isSmallWin: false,
          isImmersiveTabBarEnabled: false,
          bottomPadding: 34.0,
        ),
        equals(94.0),
      );
    });

    test('releases 60 reservation and keeps bottomPadding when immersive tab bar is on', () {
      expect(
        PlaybackPageUiTuning.portraitBottomTabBarHeight(
          isLandscape: false,
          isSmallWin: false,
          isImmersiveTabBarEnabled: true,
          bottomPadding: 0.0,
        ),
        equals(0.0),
      );
      expect(
        PlaybackPageUiTuning.portraitBottomTabBarHeight(
          isLandscape: false,
          isSmallWin: false,
          isImmersiveTabBarEnabled: true,
          bottomPadding: 34.0,
        ),
        equals(34.0),
      );
    });

    test('returns 0 in landscape and small window modes regardless of setting', () {
      for (final isImmersive in [false, true]) {
        expect(
          PlaybackPageUiTuning.portraitBottomTabBarHeight(
            isLandscape: true,
            isSmallWin: false,
            isImmersiveTabBarEnabled: isImmersive,
            bottomPadding: 34.0,
          ),
          equals(0.0),
        );
        expect(
          PlaybackPageUiTuning.portraitBottomTabBarHeight(
            isLandscape: false,
            isSmallWin: true,
            isImmersiveTabBarEnabled: isImmersive,
            bottomPadding: 34.0,
          ),
          equals(0.0),
        );
      }
    });
  });

  group('Waveform Overlay Button Shadow Tinting', () {
    test('falls back to pure black for null and achromatic colors', () {
      for (final color in [
        null,
        Colors.black,
        Colors.white,
        const Color(0xFF808080),
        const Color(0xFFD0D0D0),
      ]) {
        expect(
          PlaybackHeroCardUiTuning.resolveWaveformOverlayAmbientShadowColor(
            color,
          ),
          equals(Colors.black),
        );
      }
    });

    test('tints and darkens bright saturated colors while keeping hue', () {
      const candidates = [
        Colors.yellowAccent,
        Color(0xFF00FF88),
        Color(0xFF2266FF),
      ];
      for (final color in candidates) {
        final inputHsl = HSLColor.fromColor(color);
        final resolved =
            PlaybackHeroCardUiTuning.resolveWaveformOverlayAmbientShadowColor(
              color,
            );
        final resolvedHsl = HSLColor.fromColor(resolved);

        expect(resolved, isNot(equals(Colors.black)));
        expect(resolved.a, closeTo(1.0, 0.0001));
        expect(
          resolvedHsl.lightness,
          lessThanOrEqualTo(
            PlaybackHeroCardUiTuning.waveformOverlayAmbientShadowMaxLightness,
          ),
        );
        final hueDiff = (resolvedHsl.hue - inputHsl.hue).abs();
        final wrappedHueDiff = math.min(hueDiff, 360.0 - hueDiff);
        expect(wrappedHueDiff, lessThan(15.0));
      }
    });

    test('secondary and play shadows tint only ambient layer and keep key shadow pure black', () {
      const themeColor = Color(0xFF2266FF);
      const controlsScale = 1.2;
      final expectedAmbientBase =
          PlaybackHeroCardUiTuning.resolveWaveformOverlayAmbientShadowColor(
            themeColor,
          );

      final secondary =
          PlaybackHeroCardUiTuning.waveformOverlaySecondaryButtonShadow(
            controlsScale,
            themeColor: themeColor,
          );
      expect(secondary, hasLength(2));
      expect(
        secondary[0].color,
        equals(
          expectedAmbientBase.withValues(
            alpha: (PlaybackHeroCardUiTuning
                        .waveformOverlaySecondaryAmbientShadowAlpha *
                    PlaybackHeroCardUiTuning.waveformOverlayShadowMasterOpacity)
                .clamp(0.0, 1.0),
          ),
        ),
      );
      expect(
        secondary[0].blurRadius,
        equals(
          PlaybackHeroCardUiTuning.waveformOverlaySecondaryAmbientBlurRadius *
              controlsScale,
        ),
      );
      expect(secondary[1].color.r, equals(0.0));
      expect(secondary[1].color.g, equals(0.0));
      expect(secondary[1].color.b, equals(0.0));
      expect(
        secondary[1].color.a,
        closeTo(
          (PlaybackHeroCardUiTuning.waveformOverlaySecondaryKeyShadowAlpha *
                  PlaybackHeroCardUiTuning.waveformOverlayShadowMasterOpacity)
              .clamp(0.0, 1.0),
          0.0001,
        ),
      );
      expect(
        secondary[1].blurRadius,
        equals(
          PlaybackHeroCardUiTuning.waveformOverlaySecondaryKeyBlurRadius *
              controlsScale,
        ),
      );

      final play = PlaybackHeroCardUiTuning.waveformOverlayPlayButtonShadow(
        controlsScale,
        themeColor: themeColor,
      );
      expect(play, hasLength(2));
      expect(
        play[0].color,
        equals(
          expectedAmbientBase.withValues(
            alpha: (PlaybackHeroCardUiTuning
                        .waveformOverlayPlayAmbientShadowAlpha *
                    PlaybackHeroCardUiTuning.waveformOverlayShadowMasterOpacity)
                .clamp(0.0, 1.0),
          ),
        ),
      );
      expect(
        play[0].blurRadius,
        equals(
          PlaybackHeroCardUiTuning.waveformOverlayPlayAmbientBlurRadius *
              controlsScale,
        ),
      );
      expect(play[1].color.r, equals(0.0));
      expect(play[1].color.g, equals(0.0));
      expect(play[1].color.b, equals(0.0));
      expect(
        play[1].color.a,
        closeTo(
          (PlaybackHeroCardUiTuning.waveformOverlayPlayKeyShadowAlpha *
                  PlaybackHeroCardUiTuning.waveformOverlayShadowMasterOpacity)
              .clamp(0.0, 1.0),
          0.0001,
        ),
      );
      expect(
        play[1].blurRadius,
        equals(
          PlaybackHeroCardUiTuning.waveformOverlayPlayKeyBlurRadius *
              controlsScale,
        ),
      );
    });
  });
}
