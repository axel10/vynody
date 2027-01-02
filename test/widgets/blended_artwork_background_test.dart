import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/widgets/playback/blended_artwork_background.dart';
import 'package:vynody/widgets/playback/playback_track_info.dart';
import 'package:vynody/widgets/playback_hero_card.dart';

import 'helpers/mobile_screenshot_harness.dart';

class _FakeThemeColorsMapNotifier extends AudioCurrentThemeColorsMapNotifier {
  final Map<String, Color> _palette;
  _FakeThemeColorsMapNotifier(this._palette);

  @override
  Map<String, Color> build() => _palette;
}

MockAudioService _createMockAudioService(
  MusicFile music,
  StreamController<FftFrame> fftController,
) {
  return MockAudioService(
    snapshot: AudioSnapshot(
      isPlaying: false,
      isTransitioning: false,
      isLastActionNext: null,
      currentMusic: music,
      position: Duration.zero,
      duration: const Duration(seconds: 180),
      volume: 1.0,
      isMuted: false,
      playbackQueue: [music],
      currentIndex: 0,
      isRandomMode: false,
      isShuffleRandomMode: false,
      playbackMode: AppPlaybackMode.queue,
      equalizerConfig: EqualizerConfig(
        enabled: false,
        bandCount: 10,
        preampDb: 0.0,
        bassBoostDb: 0.0,
        bassBoostFrequencyHz: 80.0,
        bassBoostQ: 1.0,
        bandGainsDb: Float32List(10),
      ),
      currentVisualizerOptions: const VisualizerOptimizationOptions(
        frequencyGroups: 100,
      ),
      historyCursor: null,
      deckCursor: null,
      isVisualizerEnabled: false,
      dynamicStartColor: null,
      dynamicEndColor: null,
      isLyricsActive: false,
      sleepTimerRemaining: null,
      sleepTimerDuration: null,
    ),
    visualizerStream: fftController.stream,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('isBlendedArtworkLayoutEligible', () {
    test('desktop allows wide landscape windows regardless of maximized state', () {
      // Floating / non-maximized wide landscape windows
      final allowedSizes = <Size>[
        const Size(1280, 720), // 16:9 (~1.78)
        const Size(1440, 900), // 16:10 (1.60)
        const Size(1512, 945), // MacBook Pro 14" (1.60)
        const Size(1442, 957), // MacBook with side Dock (~1.51)
        const Size(1050, 700), // 3:2 (1.50)
        const Size(1450, 1000), // exact 1.45 boundary
      ];
      for (final size in allowedSizes) {
        expect(
          isBlendedArtworkLayoutEligible(
            isDesktop: true,
            isSmallWindow: false,
            isMobileWindowedMode: false,
            viewportSize: size,
          ),
          isTrue,
          reason: 'Expected $size (ratio ${size.width / size.height}) to be eligible',
        );
      }
    });

    test('desktop rejects narrow, square, portrait, and small window mode', () {
      final rejectedSizes = <Size>[
        const Size(1024, 768), // 4:3 (~1.33)
        const Size(1440, 1000), // 1.44 (just below threshold)
        const Size(800, 800), // square
        const Size(600, 900), // portrait
      ];
      for (final size in rejectedSizes) {
        expect(
          isBlendedArtworkLayoutEligible(
            isDesktop: true,
            isSmallWindow: false,
            isMobileWindowedMode: false,
            viewportSize: size,
          ),
          isFalse,
          reason: 'Expected $size to be rejected',
        );
      }
      expect(
        isBlendedArtworkLayoutEligible(
          isDesktop: true,
          isSmallWindow: true,
          isMobileWindowedMode: false,
          viewportSize: const Size(1920, 1080),
        ),
        isFalse,
      );
    });

    test('mobile allows fullscreen wide phones and rejects iPad 4:3 or split view', () {
      // Phone portrait fullscreen (390x844 => 2.16)
      expect(
        isBlendedArtworkLayoutEligible(
          isDesktop: false,
          isSmallWindow: false,
          isMobileWindowedMode: false,
          viewportSize: const Size(390, 844),
        ),
        isTrue,
      );
      // Phone landscape fullscreen (844x390 => 2.16)
      expect(
        isBlendedArtworkLayoutEligible(
          isDesktop: false,
          isSmallWindow: false,
          isMobileWindowedMode: false,
          viewportSize: const Size(844, 390),
        ),
        isTrue,
      );
      // iPad 4:3 fullscreen
      expect(
        isBlendedArtworkLayoutEligible(
          isDesktop: false,
          isSmallWindow: false,
          isMobileWindowedMode: false,
          viewportSize: const Size(1024, 768),
        ),
        isFalse,
      );
      // Phone split view / Stage Manager
      expect(
        isBlendedArtworkLayoutEligible(
          isDesktop: false,
          isSmallWindow: false,
          isMobileWindowedMode: true,
          viewportSize: const Size(390, 844),
        ),
        isFalse,
      );
    });
  });

  group('resolvePlaybackEffectiveViewportSize', () {
    test('deducts right queue drawer width on desktop when open', () {
      final narrowEffective = resolvePlaybackEffectiveViewportSize(
        windowSize: const Size(1280, 800),
        isDesktop: true,
        isSmallWindow: false,
        isRightQueueDrawerOpen: true,
        rightQueueDrawerWidth: 340,
      );
      expect(narrowEffective, const Size(940, 800));
      expect(
        isBlendedArtworkLayoutEligible(
          isDesktop: true,
          isSmallWindow: false,
          isMobileWindowedMode: false,
          viewportSize: narrowEffective,
        ),
        isFalse,
      );

      final wideEffective = resolvePlaybackEffectiveViewportSize(
        windowSize: const Size(1600, 800),
        isDesktop: true,
        isSmallWindow: false,
        isRightQueueDrawerOpen: true,
        rightQueueDrawerWidth: 340,
      );
      expect(wideEffective, const Size(1260, 800));
      expect(
        isBlendedArtworkLayoutEligible(
          isDesktop: true,
          isSmallWindow: false,
          isMobileWindowedMode: false,
          viewportSize: wideEffective,
        ),
        isTrue,
      );
    });

    test('does not deduct width when drawer is closed, small window mode, or mobile', () {
      const windowSize = Size(1280, 800);
      expect(
        resolvePlaybackEffectiveViewportSize(
          windowSize: windowSize,
          isDesktop: true,
          isSmallWindow: false,
          isRightQueueDrawerOpen: false,
          rightQueueDrawerWidth: 340,
        ),
        windowSize,
      );
      expect(
        resolvePlaybackEffectiveViewportSize(
          windowSize: windowSize,
          isDesktop: true,
          isSmallWindow: true,
          isRightQueueDrawerOpen: true,
          rightQueueDrawerWidth: 340,
        ),
        windowSize,
      );
      expect(
        resolvePlaybackEffectiveViewportSize(
          windowSize: windowSize,
          isDesktop: false,
          isSmallWindow: false,
          isRightQueueDrawerOpen: true,
          rightQueueDrawerWidth: 340,
        ),
        windowSize,
      );
    });

    test('clamps effective width to zero when drawer is wider than window', () {
      final effective = resolvePlaybackEffectiveViewportSize(
        windowSize: const Size(300, 800),
        isDesktop: true,
        isSmallWindow: false,
        isRightQueueDrawerOpen: true,
        rightQueueDrawerWidth: 340,
      );
      expect(effective, const Size(0, 800));
      expect(
        isBlendedArtworkLayoutEligible(
          isDesktop: true,
          isSmallWindow: false,
          isMobileWindowedMode: false,
          viewportSize: effective,
        ),
        isFalse,
      );
    });
  });

  group('BlendedArtworkPalette & EdgeSampler', () {
    test('dark-edge bright-center cover keeps black seam and lifts far ambient glow', () {
      final palette = BlendedArtworkPalette.resolve(
        edgeColor: const Color(0xFF040406),
        themeColors: const {
          'vibrant': Color(0xFF2B6BFF),
        },
      );

      expect(palette.seamColor.computeLuminance(), lessThan(0.01));
      expect(palette.settledNearColor.toARGB32(), palette.seamColor.toARGB32());
      // Far glow should be noticeably lifted out of dead black and retain blue hue
      expect(palette.farColor.computeLuminance(), greaterThanOrEqualTo(0.055));
      final farHsv = HSVColor.fromColor(palette.farColor);
      expect(farHsv.hue, closeTo(222.0, 12.0));
    });

    test('high-luminance lemon cover preserves seam color and darkens settled text zone', () {
      const lemon = Color(0xFFF6F23A);
      final palette = BlendedArtworkPalette.resolve(
        edgeColor: lemon,
        themeColors: const {'vibrant': lemon},
      );

      expect(palette.seamColor.toARGB32(), lemon.toARGB32());
      expect(palette.settledNearColor.computeLuminance(), lessThanOrEqualTo(0.42));
      expect(palette.farColor.computeLuminance(), lessThanOrEqualTo(0.45));
      expect(
        HSVColor.fromColor(palette.settledNearColor).hue,
        closeTo(HSVColor.fromColor(lemon).hue, 5.0),
      );
    });

    test('solid-color cover produces smooth same-hue dual-tone transition', () {
      const coral = Color(0xFFE05A47);
      final palette = BlendedArtworkPalette.resolve(
        edgeColor: coral,
        themeColors: const {'dominant': coral, 'vibrant': coral},
      );

      final seamHue = HSVColor.fromColor(palette.seamColor).hue;
      final farHue = HSVColor.fromColor(palette.farColor).hue;
      expect((seamHue - farHue).abs(), lessThan(10.0));
      expect(palette.farColor.toARGB32(), isNot(equals(palette.seamColor.toARGB32())));
    });

    test('pure dark monochrome cover lifts far tone to subtle slate gray', () {
      final palette = BlendedArtworkPalette.resolve(
        edgeColor: const Color(0xFF020202),
        themeColors: const {
          'dominant': Color(0xFF050505),
          'muted': Color(0xFF101010),
        },
      );

      expect(palette.farColor.toARGB32(), const Color(0xFF1E2128).toARGB32());
    });

    test('edge sampler rejects bright outlier pixels on dark edges', () {
      const int w = 16;
      const int h = 16;
      final rgba = Uint8List(w * h * 4);
      // Fill image with deep black (8, 8, 8)
      for (int i = 0; i < w * h; i++) {
        rgba[i * 4] = 8;
        rgba[i * 4 + 1] = 8;
        rgba[i * 4 + 2] = 8;
        rgba[i * 4 + 3] = 255;
      }
      // Put a bright white corner watermark speck on the right edge (within 10% outlier budget)
      rgba[(4 * w + 15) * 4] = 255;
      rgba[(4 * w + 15) * 4 + 1] = 255;
      rgba[(4 * w + 15) * 4 + 2] = 255;

      // Put vivid magenta block in the center for mostChromaticColor
      for (int y = 5; y <= 10; y++) {
        for (int x = 5; x <= 10; x++) {
          final offset = (y * w + x) * 4;
          rgba[offset] = 220;
          rgba[offset + 1] = 40;
          rgba[offset + 2] = 160;
        }
      }

      final sample = BlendedArtworkEdgeSampler.sampleFromRgbaBytes(
        rgba: rgba,
        width: w,
        height: h,
      );

      expect(sample.rightEdgeColor.computeLuminance(), lessThan(0.01));
      expect(sample.bottomEdgeColor.computeLuminance(), lessThan(0.01));
      expect(sample.mostChromaticColor, isNotNull);
      final chromaHsv = HSVColor.fromColor(sample.mostChromaticColor!);
      expect(chromaHsv.saturation, greaterThan(0.7));
    });

    test('samples top-left region luminance accurately for light and dark covers', () {
      const int w = 64;
      const int h = 64;

      // Pure white cover -> high topLeftLuminance
      final whiteRgba = Uint8List(w * h * 4);
      for (int i = 0; i < w * h * 4; i++) {
        whiteRgba[i] = 255;
      }
      final whiteSample = BlendedArtworkEdgeSampler.sampleFromRgbaBytes(
        rgba: whiteRgba,
        width: w,
        height: h,
      );
      expect(
        whiteSample.topLeftLuminance,
        greaterThanOrEqualTo(kBlendedArtworkLightForegroundLuminanceThreshold),
      );
      expect(whiteSample.topLeftLuminance, closeTo(1.0, 0.001));

      // Pure black cover -> low topLeftLuminance
      final blackRgba = Uint8List(w * h * 4);
      for (int i = 0; i < w * h; i++) {
        blackRgba[i * 4 + 3] = 255;
      }
      final blackSample = BlendedArtworkEdgeSampler.sampleFromRgbaBytes(
        rgba: blackRgba,
        width: w,
        height: h,
      );
      expect(
        blackSample.topLeftLuminance,
        lessThan(kBlendedArtworkLightForegroundLuminanceThreshold),
      );
      expect(blackSample.topLeftLuminance, closeTo(0.0, 0.001));

      // Dark cover with bright white top-left corner -> triggers light-background threshold
      final brightCornerRgba = Uint8List.fromList(blackRgba);
      for (int y = 0; y < 16; y++) {
        for (int x = 0; x < 15; x++) {
          final offset = (y * w + x) * 4;
          brightCornerRgba[offset] = 250;
          brightCornerRgba[offset + 1] = 250;
          brightCornerRgba[offset + 2] = 250;
        }
      }
      final cornerSample = BlendedArtworkEdgeSampler.sampleFromRgbaBytes(
        rgba: brightCornerRgba,
        width: w,
        height: h,
      );
      expect(
        cornerSample.topLeftLuminance,
        greaterThanOrEqualTo(kBlendedArtworkLightForegroundLuminanceThreshold),
      );
      expect(cornerSample.rightEdgeColor.computeLuminance(), lessThan(0.01));
      expect(cornerSample.bottomEdgeColor.computeLuminance(), lessThan(0.01));

      // perceivedLuminance helper consistency
      expect(
        BlendedArtworkEdgeSampler.perceivedLuminance(Colors.white),
        closeTo(1.0, 0.001),
      );
      expect(
        BlendedArtworkEdgeSampler.perceivedLuminance(Colors.black),
        closeTo(0.0, 0.001),
      );
    });
  });

  group('PlaybackHeroCard blended cover behavior', () {
    Widget buildTestHost({
      required Size size,
      required SettingsService settings,
      required MockAudioService audioService,
      required MusicFile music,
      required bool isLandscape,
      required bool isLyricsMode,
      required GlobalKey coverKey,
    }) {
      return ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
          isProUnlockedProvider.overrideWithValue(true),
          audioServiceStateProvider.overrideWith(() => audioService),
          audioServiceProvider.overrideWith((ref) => audioService),
          audioCurrentMusicProvider.overrideWithValue(music),
          audioCurrentThemeColorsMapProvider.overrideWith(
            () => _FakeThemeColorsMapNotifier(const {
              'mesh1': Color(0xFF101828),
              'mesh2': Color(0xFF1A2848),
              'mesh3': Color(0xFF121C30),
              'mesh4': Color(0xFF14203A),
            }),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(size: size),
            child: Scaffold(
              body: SizedBox(
                width: size.width,
                height: size.height,
                child: PlaybackHeroCard(
                  coverKey: coverKey,
                  isMini: false,
                  isLandscape: isLandscape,
                  isLyricsMode: isLyricsMode,
                  isBlendedCoverMode: true,
                  animateLyricsTransition: false,
                ),
              ),
            ),
          ),
        ),
      );
    }

    double findCoverOpacity(WidgetTester tester, GlobalKey coverKey) {
      final coverFinder = find.byKey(coverKey);
      final opacityFinder = find.ancestor(
        of: coverFinder,
        matching: find.byType(Opacity),
      );
      expect(opacityFinder, findsWidgets);
      return tester.widget<Opacity>(opacityFinder.first).opacity;
    }

    double findControlsAnimatedOpacity(WidgetTester tester) {
      final controlsFinder = find.byKey(const ValueKey('controls_sizing_box'));
      final animatedOpacityFinder = find.ancestor(
        of: controlsFinder,
        matching: find.byType(AnimatedOpacity),
      );
      expect(animatedOpacityFinder, findsWidgets);
      return tester
          .widget<AnimatedOpacity>(animatedOpacityFinder.first)
          .opacity;
    }

    double findTrackInfoAnimatedOpacity(WidgetTester tester) {
      final trackInfoFinder = find.byType(PlaybackTrackInfo);
      final animatedOpacityFinder = find.ancestor(
        of: trackInfoFinder,
        matching: find.byType(AnimatedOpacity),
      );
      expect(animatedOpacityFinder, findsWidgets);
      return tester
          .widget<AnimatedOpacity>(animatedOpacityFinder.first)
          .opacity;
    }

    testWidgets('landscape lyrics hides foreground cover and fades controls on inactivity', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);
      settings.isUserInactive = false;

      const music = MusicFile(
        path: '/demo/blended.mp3',
        name: 'blended.mp3',
        title: 'Blended',
        artist: 'Artist',
        album: 'Album',
      );
      final fftController = StreamController<FftFrame>.broadcast();
      addTearDown(fftController.close);
      final audioService = _createMockAudioService(music, fftController);

      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final coverKey = GlobalKey();
      await tester.pumpWidget(
        buildTestHost(
          size: const Size(1280, 720),
          settings: settings,
          audioService: audioService,
          music: music,
          isLandscape: true,
          isLyricsMode: true,
          coverKey: coverKey,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(findCoverOpacity(tester, coverKey), equals(0.0));
      expect(findControlsAnimatedOpacity(tester), equals(1.0));
      expect(findTrackInfoAnimatedOpacity(tester), equals(1.0));

      // User goes inactive -> landscape left controls and track info fade out
      settings.isUserInactive = true;
      await tester.pump();
      expect(findControlsAnimatedOpacity(tester), equals(0.0));
      expect(findTrackInfoAnimatedOpacity(tester), equals(0.0));

      // User moves mouse/touches -> controls and track info reappear
      settings.isUserInactive = false;
      await tester.pump();
      expect(findControlsAnimatedOpacity(tester), equals(1.0));
      expect(findTrackInfoAnimatedOpacity(tester), equals(1.0));
      // Drain the 3s inactivity timer started by SettingsService.isUserInactive = false
      await tester.pump(const Duration(seconds: 4));
      expect(tester.takeException(), isNull);
    });

    testWidgets('portrait blended cover hides foreground cover in normal mode and reveals it in lyrics mode (Option B)', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      const music = MusicFile(
        path: '/demo/portrait_blended.mp3',
        name: 'portrait_blended.mp3',
        title: 'Portrait',
        artist: 'Artist',
        album: 'Album',
      );
      final fftController = StreamController<FftFrame>.broadcast();
      addTearDown(fftController.close);
      final audioService = _createMockAudioService(music, fftController);

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final coverKey = GlobalKey();
      await tester.pumpWidget(
        buildTestHost(
          size: const Size(390, 844),
          settings: settings,
          audioService: audioService,
          music: music,
          isLandscape: false,
          isLyricsMode: false,
          coverKey: coverKey,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(findCoverOpacity(tester, coverKey), equals(0.0));

      // Switch to portrait lyrics mode -> 80x80 foreground cover becomes visible
      await tester.pumpWidget(
        buildTestHost(
          size: const Size(390, 844),
          settings: settings,
          audioService: audioService,
          music: music,
          isLandscape: false,
          isLyricsMode: true,
          coverKey: coverKey,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(findCoverOpacity(tester, coverKey), equals(1.0));
      expect(tester.takeException(), isNull);
    });
  });

  group('BlendedArtworkBackground zero-ShaderMask regression', () {
    test('scrim alpha bytes match vertical x horizontal smoothstep curves', () {
      // Bottom-left: v=0.68, h=1.0 -> 0.68
      expect(sampleBlendedScrimAlpha(0.0, 1.0), closeTo(0.68, 0.001));
      // Top edge: v=0.0 -> 0.0
      expect(sampleBlendedScrimAlpha(0.0, 0.0), closeTo(0.0, 0.001));
      // Right edge: h=0.0 -> 0.0
      expect(sampleBlendedScrimAlpha(1.0, 1.0), closeTo(0.0, 0.001));
      // Mid height (y=0.45 => 1-y=0.55) at left (x<=0.66): v=0.38, h=1.0 -> 0.38
      expect(sampleBlendedScrimAlpha(0.5, 0.45), closeTo(0.38, 0.001));
      // Right smoothstep midpoint (x=0.86 => h=0.38) at bottom (v=0.68)
      expect(sampleBlendedScrimAlpha(0.86, 1.0), closeTo(0.68 * 0.38, 0.001));

      final bytes = buildBlendedScrimRgbaBytes(width: 8, height: 8);
      expect(bytes.length, 8 * 8 * 4);
      // All RGB channels must stay 0 (pure black premultiplied alpha)
      for (int i = 0; i < 64; i++) {
        expect(bytes[i * 4], 0);
        expect(bytes[i * 4 + 1], 0);
        expect(bytes[i * 4 + 2], 0);
      }
      // Bottom-left alpha byte ~ 0.68 * 255 = 173
      expect(bytes[(7 * 8 + 0) * 4 + 3], closeTo(173, 1));
      // Top-left & bottom-right alpha bytes == 0
      expect(bytes[(0 * 8 + 0) * 4 + 3], 0);
      expect(bytes[(7 * 8 + 7) * 4 + 3], 0);
    });

    testWidgets('uses zero ShaderMask widgets in landscape and portrait', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            audioCurrentThemeColorsMapProvider.overrideWith(
              () => _FakeThemeColorsMapNotifier(const {
                'dominant': Color(0xFF101828),
                'vibrant': Color(0xFF2B6BFF),
              }),
            ),
            audioDynamicStartColorProvider.overrideWithValue(
              const Color(0xFF2B6BFF),
            ),
            isLowMidEndDeviceProvider.overrideWithValue(false),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 1280,
                height: 720,
                child: BlendedArtworkBackground(
                  songKey: 'test_song_no_mask',
                  isLandscape: true,
                  isLyricsMode: true,
                  animateLyricsTransition: false,
                  showLandscapeLeftScrim: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(ShaderMask), findsNothing);
      expect(
        find.byType(TweenAnimationBuilder<BlendedArtworkPalette>),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    test('sampleBlendedBackgroundColorAt interpolates across seamStop accurately', () {
      const palette = BlendedArtworkPalette(
        seamColor: Color(0xFF000000),
        settledNearColor: Color(0xFF808080),
        farColor: Color(0xFFFFFFFF),
      );
      const double seamStop = 0.5;

      // Exact endpoints and seamStop
      expect(
        sampleBlendedBackgroundColorAt(
          palette: palette,
          seamStop: seamStop,
          positionFraction: 0.0,
        ).toARGB32(),
        palette.seamColor.toARGB32(),
      );
      expect(
        sampleBlendedBackgroundColorAt(
          palette: palette,
          seamStop: seamStop,
          positionFraction: seamStop,
        ).toARGB32(),
        palette.settledNearColor.toARGB32(),
      );
      expect(
        sampleBlendedBackgroundColorAt(
          palette: palette,
          seamStop: seamStop,
          positionFraction: 1.0,
        ).toARGB32(),
        palette.farColor.toARGB32(),
      );

      // Midpoint before seamStop (0.25 => t = 0.5 between seam and near)
      final beforeSeam = sampleBlendedBackgroundColorAt(
        palette: palette,
        seamStop: seamStop,
        positionFraction: 0.25,
      );
      expect((beforeSeam.r * 255).round(), closeTo(64, 1));

      // Midpoint after seamStop (0.75 => t = 0.5 between near and far)
      final afterSeam = sampleBlendedBackgroundColorAt(
        palette: palette,
        seamStop: seamStop,
        positionFraction: 0.75,
      );
      expect((afterSeam.r * 255).round(), closeTo(192, 1));

      // Clamping outside [0, 1]
      expect(
        sampleBlendedBackgroundColorAt(
          palette: palette,
          seamStop: seamStop,
          positionFraction: -0.5,
        ).toARGB32(),
        palette.seamColor.toARGB32(),
      );
      expect(
        sampleBlendedBackgroundColorAt(
          palette: palette,
          seamStop: seamStop,
          positionFraction: 1.5,
        ).toARGB32(),
        palette.farColor.toARGB32(),
      );
    });

    test('buildBlendedVideoFeatherOverlayColors matches inverted crisp mask alphas and sampled bg colors', () {
      const palette = BlendedArtworkPalette(
        seamColor: Color(0xFF102030),
        settledNearColor: Color(0xFF405060),
        farColor: Color(0xFF90A0B0),
      );
      const double seamStop = 0.5;
      const double coverExtentRatio = 0.5;

      final colors = buildBlendedVideoFeatherOverlayColors(
        palette: palette,
        seamStop: seamStop,
        coverExtentRatio: coverExtentRatio,
      );

      expect(colors.length, kBlendedCrispMaskStops.length);
      for (int i = 0; i < kBlendedCrispMaskStops.length; i++) {
        final stop = kBlendedCrispMaskStops[i];
        final expectedBg = sampleBlendedBackgroundColorAt(
          palette: palette,
          seamStop: seamStop,
          positionFraction: (stop * coverExtentRatio).clamp(0.0, 1.0),
        );
        final expectedAlpha = (1.0 - kBlendedCrispMaskAlphas[i]).clamp(0.0, 1.0);

        if (stop <= 0.66) {
          expect(colors[i].a, closeTo(0.0, 0.001));
        }
        expect(colors[i].a, closeTo(expectedAlpha, 0.001));
        expect(colors[i].r, closeTo(expectedBg.r, 0.005));
        expect(colors[i].g, closeTo(expectedBg.g, 0.005));
        expect(colors[i].b, closeTo(expectedBg.b, 0.005));
      }
      expect(colors.last.a, closeTo(1.0, 0.001));
    });

    test('buildBlendedVideoFeatherOverlay covers fractional cover edge with solid background band', () {
      const palette = BlendedArtworkPalette(
        seamColor: Color(0xFF102030),
        settledNearColor: Color(0xFF405060),
        farColor: Color(0xFF90A0B0),
      );
      const double coverExtent = 716.8;
      const double overlayExtent = 718.8;
      const double totalExtent = 1280.0;
      const double seamStop = 0.56;

      final overlay = buildBlendedVideoFeatherOverlay(
        palette: palette,
        seamStop: seamStop,
        coverExtent: coverExtent,
        overlayExtent: overlayExtent,
        totalExtent: totalExtent,
      );

      expect(overlay.stops.length, overlay.colors.length);
      expect(overlay.stops.first, closeTo(0.0, 1e-6));
      expect(overlay.stops.last, closeTo(1.0, 1e-6));
      for (int i = 1; i < overlay.stops.length; i++) {
        expect(overlay.stops[i], greaterThanOrEqualTo(overlay.stops[i - 1]));
      }

      final double coverEdgeStop = coverExtent / overlayExtent;
      final int firstOpaqueIndex =
          overlay.colors.indexWhere((c) => c.a >= 0.999);
      expect(firstOpaqueIndex, isNot(-1));
      expect(overlay.stops[firstOpaqueIndex], lessThan(coverEdgeStop));
      for (int i = firstOpaqueIndex; i < overlay.colors.length; i++) {
        expect(overlay.colors[i].a, closeTo(1.0, 0.001));
      }

      final expectedEndBg = sampleBlendedBackgroundColorAt(
        palette: palette,
        seamStop: seamStop,
        positionFraction: overlayExtent / totalExtent,
      );
      expect(overlay.colors.last.r, closeTo(expectedEndBg.r, 0.005));
      expect(overlay.colors.last.g, closeTo(expectedEndBg.g, 0.005));
      expect(overlay.colors.last.b, closeTo(expectedEndBg.b, 0.005));
      expect(overlay.colors.last.a, closeTo(1.0, 0.001));
    });

    testWidgets('uses zero ShaderMask widgets when videoCoverPath is provided', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            audioCurrentThemeColorsMapProvider.overrideWith(
              () => _FakeThemeColorsMapNotifier(const {
                'dominant': Color(0xFF101828),
                'vibrant': Color(0xFF2B6BFF),
              }),
            ),
            audioDynamicStartColorProvider.overrideWithValue(
              const Color(0xFF2B6BFF),
            ),
            isLowMidEndDeviceProvider.overrideWithValue(false),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 1280,
                height: 720,
                child: BlendedArtworkBackground(
                  songKey: 'test_song_video_no_mask',
                  isLandscape: true,
                  isLyricsMode: false,
                  animateLyricsTransition: false,
                  showLandscapeLeftScrim: false,
                  artworkPath: '/nonexistent/cover.jpg',
                  videoCoverPath: '/nonexistent/video.mp4',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(ShaderMask), findsNothing);
      expect(
        find.byType(TweenAnimationBuilder<BlendedArtworkPalette>),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('BlendedArtworkPalette.resolve - AI palette overrides', () {
    test('keeps sampled seamColor while applying orientation-specific AI near/far colors', () {
      const rightEdge = Color(0xFF1A2B3C);
      const bottomEdge = Color(0xFF3C2B1A);
      const themeColors = {
        'blendedLandscapeNear': Color(0xFF102030),
        'blendedLandscapeFar': Color(0xFF203850),
        'blendedPortraitNear': Color(0xFF302010),
        'blendedPortraitFar': Color(0xFF503020),
      };

      final landscape = BlendedArtworkPalette.resolve(
        edgeColor: rightEdge,
        themeColors: themeColors,
        isLandscape: true,
      );
      expect(landscape.seamColor, rightEdge);
      expect(landscape.settledNearColor, const Color(0xFF102030));
      expect(landscape.farColor, const Color(0xFF203850));

      final portrait = BlendedArtworkPalette.resolve(
        edgeColor: bottomEdge,
        themeColors: themeColors,
        isLandscape: false,
      );
      expect(portrait.seamColor, bottomEdge);
      expect(portrait.settledNearColor, const Color(0xFF302010));
      expect(portrait.farColor, const Color(0xFF503020));
    });

    test('clamps overly bright AI blended colors with relaxed luminance cap while preserving airy bright tones', () {
      final whitePalette = BlendedArtworkPalette.resolve(
        edgeColor: const Color(0xFF222222),
        themeColors: const {
          'blendedLandscapeNear': Color(0xFFFFFFFF),
          'blendedLandscapeFar': Color(0xFFEEEEEE),
        },
        isLandscape: true,
      );

      expect(whitePalette.seamColor, const Color(0xFF222222));
      expect(
        whitePalette.settledNearColor.computeLuminance(),
        lessThanOrEqualTo(BlendedArtworkPalette.aiCustomMaxLuminance + 0.01),
      );
      expect(
        whitePalette.farColor.computeLuminance(),
        lessThanOrEqualTo(BlendedArtworkPalette.aiCustomMaxLuminance + 0.01),
      );

      // A bright airy color between algorithm cap (0.44) and AI cap (0.54)
      // should not be darkened when chosen via AI palette.
      const airyColor = Color(0xFFBAC0C6); // luminance ~0.51
      expect(airyColor.computeLuminance(), greaterThan(0.44));
      expect(
        airyColor.computeLuminance(),
        lessThanOrEqualTo(BlendedArtworkPalette.aiCustomMaxLuminance),
      );
      final airyPalette = BlendedArtworkPalette.resolve(
        edgeColor: const Color(0xFF222222),
        themeColors: const {
          'blendedLandscapeNear': airyColor,
          'blendedLandscapeFar': airyColor,
        },
        isLandscape: true,
      );
      expect(airyPalette.settledNearColor, airyColor);
      expect(airyPalette.farColor, airyColor);
    });

    test('uses algoMesh1/algoMesh2 when blended is in algorithm mode to avoid AI mesh leakage', () {
      const edge = Color(0xFF0A0C12);
      final beforeAi = BlendedArtworkPalette.resolve(
        edgeColor: edge,
        themeColors: const {
          'mesh1': Color(0xFF1A2B55),
          'mesh2': Color(0xFF2B6BFF),
        },
        isLandscape: true,
      );

      final afterAiOnMeshOnly = BlendedArtworkPalette.resolve(
        edgeColor: edge,
        themeColors: const {
          'mesh1': Color(0xFFFF3333),
          'mesh2': Color(0xFFFF5500),
          'algoMesh1': Color(0xFF1A2B55),
          'algoMesh2': Color(0xFF2B6BFF),
        },
        isLandscape: true,
      );

      expect(
        afterAiOnMeshOnly.farColor.toARGB32(),
        beforeAi.farColor.toARGB32(),
      );
      expect(
        afterAiOnMeshOnly.settledNearColor.toARGB32(),
        beforeAi.settledNearColor.toARGB32(),
      );
    });
  });
}
