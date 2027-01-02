import 'dart:typed_data';

import 'package:audio_core/audio_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/dialogs/custom_palette_editor_dialog.dart';
import 'package:vynody/dialogs/palette_scheme_picker_dialog.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/settings/theme_color_helper.dart';
import 'package:vynody/widgets/playback/blended_artwork_background.dart';

AudioSnapshot _createSnapshot(MusicFile song) {
  return AudioSnapshot(
    isPlaying: false,
    isTransitioning: false,
    isLastActionNext: null,
    currentMusic: song,
    position: Duration.zero,
    duration: const Duration(seconds: 180),
    volume: 100.0,
    isMuted: false,
    playbackQueue: <MusicFile>[song],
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
    playbackSpeed: 1.0,
  );
}

class _TestPaletteAudioService extends AudioService {
  _TestPaletteAudioService(this._snapshot);

  final AudioSnapshot _snapshot;
  final List<Map<String, Color>> previewedColors = <Map<String, Color>>[];

  @override
  AudioSnapshot build() => _snapshot;

  @override
  MusicFile? get currentMusic => _snapshot.currentMusic;

  @override
  Uint8List? getCachedArtwork(String? path) => null;

  @override
  Future<SongPaletteProfile> getPaletteProfileForSong(
    MusicFile song, {
    Uint8List? artworkBytes,
  }) async {
    return const SongPaletteProfile();
  }

  @override
  void previewThemeColors(Map<String, Color> colors) {
    previewedColors.add(colors);
  }
}

void main() {
  const testSong = MusicFile(
    id: 1,
    name: 'palette_song.flac',
    path: '/music/palette_song.flac',
    title: 'Palette Song',
    artist: 'Artist',
    album: 'Album',
  );

  const testBlendedColors = BlendedPaletteColors(
    landscapeNear: Color(0xFF112233),
    landscapeFar: Color(0xFF445566),
    portraitNear: Color(0xFFAABBCC),
    portraitFar: Color(0xFFDDEEFF),
  );

  group('supportsPlaybackPaletteSchemes', () {
    test('returns true only for 动态流变 v1 and 融合封面', () {
      expect(supportsPlaybackPaletteSchemes(0), isFalse);
      expect(
        supportsPlaybackPaletteSchemes(kPlaybackBackgroundMeshGradient),
        isTrue,
      );
      expect(supportsPlaybackPaletteSchemes(2), isFalse);
      expect(supportsPlaybackPaletteSchemes(3), isFalse);
      expect(supportsPlaybackPaletteSchemes(4), isFalse);
      expect(
        supportsPlaybackPaletteSchemes(kPlaybackBackgroundBlendedArtwork),
        isTrue,
      );
    });
  });

  group('resolveInitialCustomPaletteSlot', () {
    test('always selects slot 0 for mesh mode', () {
      expect(
        resolveInitialCustomPaletteSlot(
          mode: PaletteBackgroundMode.mesh,
          isLandscape: true,
        ),
        0,
      );
      expect(
        resolveInitialCustomPaletteSlot(
          mode: PaletteBackgroundMode.mesh,
          isLandscape: false,
        ),
        0,
      );
    });

    test('selects matching orientation group for blended mode', () {
      expect(
        resolveInitialCustomPaletteSlot(
          mode: PaletteBackgroundMode.blended,
          isLandscape: true,
        ),
        0,
      );
      expect(
        resolveInitialCustomPaletteSlot(
          mode: PaletteBackgroundMode.blended,
          isLandscape: false,
        ),
        2,
      );
    });
  });

  group('showCustomPaletteEditorDialog initial orientation group', () {
    Future<void> pumpAndOpenEditor(
      WidgetTester tester, {
      required Size surfaceSize,
      bool? isLandscape,
    }) async {
      tester.view.physicalSize = surfaceSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final audio = _TestPaletteAudioService(_createSnapshot(testSong));
      final container = ProviderContainer(
        overrides: [
          audioServiceProvider.overrideWith((ref) => audio),
          audioServiceStateProvider.overrideWith(() => audio),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Consumer(
              builder: (context, ref, _) {
                return Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        showCustomPaletteEditorDialog(
                          context: context,
                          ref: ref,
                          song: testSong,
                          mode: PaletteBackgroundMode.blended,
                          coverBytes: null,
                          edgeSample: null,
                          initialMeshColors: const <Color>[
                            Color(0xFF101010),
                            Color(0xFF202020),
                            Color(0xFF303030),
                            Color(0xFF404040),
                          ],
                          initialBlendedColors: testBlendedColors,
                          originalThemeColors: const <String, Color>{},
                          baseProfile: const SongPaletteProfile(),
                          isLandscape: isLandscape,
                        );
                      },
                      child: const Text('open'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('selects landscapeNear when isLandscape is true', (
      tester,
    ) async {
      await pumpAndOpenEditor(
        tester,
        surfaceSize: const Size(1200, 800),
        isLandscape: true,
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(
        textField.controller?.text,
        ThemeColorHelper.formatHexRgb(testBlendedColors.landscapeNear),
      );
    });

    testWidgets('selects portraitNear when isLandscape is false', (
      tester,
    ) async {
      await pumpAndOpenEditor(
        tester,
        surfaceSize: const Size(1200, 800),
        isLandscape: false,
      );

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(
        textField.controller?.text,
        ThemeColorHelper.formatHexRgb(testBlendedColors.portraitNear),
      );
    });

    testWidgets(
      'selects portraitNear when isLandscape is omitted on portrait viewport',
      (tester) async {
        await pumpAndOpenEditor(
          tester,
          surfaceSize: const Size(430, 932),
        );

        final textField = tester.widget<TextField>(find.byType(TextField));
        expect(
          textField.controller?.text,
          ThemeColorHelper.formatHexRgb(testBlendedColors.portraitNear),
        );
      },
    );
  });

  group('showPaletteSchemePickerDialog dispose restoration', () {
    testWidgets(
      'dismissing without applying does not throw and restores original colors',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settings = SettingsService(prefs);

        const originalColor = Color(0xFF123456);
        final snapshot = _createSnapshot(testSong).copyWith(
          currentThemeColorsMap: const <String, Color>{
            'primary': originalColor,
          },
        );
        final audio = _TestPaletteAudioService(snapshot);
        final container = ProviderContainer(
          overrides: [
            audioServiceProvider.overrideWith((ref) => audio),
            audioServiceStateProvider.overrideWith(() => audio),
            settingsServiceProvider.overrideWith((ref) => settings),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: const Locale('zh'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Consumer(
                builder: (context, ref, _) {
                  return Scaffold(
                    body: Center(
                      child: ElevatedButton(
                        onPressed: () {
                          showPaletteSchemePickerDialog(
                            context,
                            ref,
                            testSong,
                          );
                        },
                        child: const Text('open picker'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('open picker'));
        await tester.pumpAndSettle();

        // Dismiss the dialog without applying.
        final navigator = tester.state<NavigatorState>(find.byType(Navigator));
        navigator.pop();
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(audio.previewedColors, isNotEmpty);
        expect(audio.previewedColors.last['primary'], equals(originalColor));
      },
    );
  });
}
