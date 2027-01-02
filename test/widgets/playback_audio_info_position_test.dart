import 'dart:typed_data';
import 'package:audio_core/audio_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktoast/oktoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/playback_utils.dart';
import 'package:vynody/widgets/playback/playback_controls.dart';
import 'package:vynody/widgets/playback/playback_progress_section.dart';
import 'package:vynody/widgets/playback_ui_tuning.dart';
import 'package:vynody/widgets/waveform_progress_bar.dart';

AudioSnapshot _createTestSnapshot() {
  return AudioSnapshot(
    isPlaying: true,
    isTransitioning: false,
    isLastActionNext: null,
    currentMusic: null,
    position: const Duration(seconds: 50),
    duration: const Duration(seconds: 200),
    volume: 1.0,
    isMuted: false,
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

class _TestAudioService extends AudioService {
  @override
  AudioSnapshot build() {
    return _createTestSnapshot();
  }

  @override
  MusicFile? get currentMusic => null;

  @override
  List<MusicFile> get queue => const [];

  @override
  List<MusicFile> get playbackQueue => const [];

  @override
  int get currentIndex => 0;

  @override
  bool get isBuffering => false;

  @override
  Duration get duration => Duration.zero;

  @override
  Duration get position => Duration.zero;

  @override
  bool get isLyricsActive => false;

  @override
  double get volume => 1.0;

  @override
  bool get isMuted => false;

  @override
  AppPlaybackMode get playbackMode => AppPlaybackMode.queue;

  @override
  Uint8List? getCachedArtwork(String? path) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsService settings;
  late _TestAudioService testAudio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'show_playback_audio_info': true,
      'progress_bar_style': 'standard',
    });
    final prefs = await SharedPreferences.getInstance();
    settings = SettingsService(prefs);
    testAudio = _TestAudioService();
  });

  testWidgets('PlaybackProgressSection does not contain PlaybackAudioInfoLabel',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: PlaybackProgressSection(
              currentMusic: null,
              controlsScale: 1.0,
              tLyrics: 0.0,
              isLandscape: false,
              buttonsRowWidth: 320.0,
            ),
          ),
        ),
      ),
    );

    expect(find.byType(PlaybackProgressSection), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PlaybackProgressSection),
        matching: find.byType(PlaybackAudioInfoLabel),
      ),
      findsNothing,
    );
  });

  testWidgets(
      'PlaybackControls places PlaybackAudioInfoLabel below PlaybackProgressSection in portrait standard mode',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
          audioIsPlayingProvider.overrideWith((ref) => false),
        ],
        child: const OKToast(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: PlaybackControls(
                  width: 400.0,
                  layoutWidth: 400.0,
                  controlsScale: 1.0,
                  tLyrics: 0.0,
                  isLandscape: false,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PlaybackControls), findsOneWidget);
    final progressFinder = find.byType(PlaybackProgressSection);
    final audioInfoFinder = find.byType(PlaybackAudioInfoLabel);

    expect(progressFinder, findsOneWidget);
    expect(audioInfoFinder, findsOneWidget);

    final progressBottom = tester.getBottomLeft(progressFinder).dy;
    final audioInfoTop = tester.getTopLeft(audioInfoFinder).dy;

    // Audio info is below the progress section and main controls row
    expect(audioInfoTop, greaterThan(progressBottom));
  });

  testWidgets(
      'PlaybackControls places PlaybackAudioInfoLabel below PlaybackProgressSection in landscape mode',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
          audioIsPlayingProvider.overrideWith((ref) => false),
        ],
        child: const OKToast(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: PlaybackControls(
                  width: 600.0,
                  layoutWidth: 600.0,
                  controlsScale: 1.0,
                  tLyrics: 0.0,
                  isLandscape: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PlaybackControls), findsOneWidget);
    final progressFinder = find.byType(PlaybackProgressSection);
    final audioInfoFinder = find.byType(PlaybackAudioInfoLabel);

    expect(progressFinder, findsOneWidget);
    expect(audioInfoFinder, findsOneWidget);

    final progressBottom = tester.getBottomLeft(progressFinder).dy;
    final audioInfoTop = tester.getTopLeft(audioInfoFinder).dy;

    // Audio info is below the progress section in landscape too
    expect(audioInfoTop, greaterThan(progressBottom));
  });

  testWidgets(
      'PlaybackControls places white overlay time row below waveform and above PlaybackAudioInfoLabel in portrait scrolling waveform mode',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
          audioIsPlayingProvider.overrideWith((ref) => false),
          effectiveProgressBarStyleProvider.overrideWithValue(
            ProgressBarStyle.scrollingWaveform,
          ),
        ],
        child: const OKToast(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: PlaybackControls(
                  width: 400.0,
                  layoutWidth: 400.0,
                  controlsScale: 1.0,
                  tLyrics: 0.0,
                  isLandscape: false,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final waveformLayerFinder = find.byType(PlaybackOverlayProgressTimeLayer);
    final timeRowFinder = find.byType(PlaybackOverlayTimeRow);
    final audioInfoFinder = find.byType(PlaybackAudioInfoLabel);

    expect(waveformLayerFinder, findsOneWidget);
    expect(timeRowFinder, findsOneWidget);
    expect(audioInfoFinder, findsOneWidget);

    final waveformBottom = tester.getBottomLeft(waveformLayerFinder).dy;
    final timeRowTop = tester.getTopLeft(timeRowFinder).dy;
    final timeRowBottom = tester.getBottomLeft(timeRowFinder).dy;
    final audioInfoTop = tester.getTopLeft(audioInfoFinder).dy;

    expect(timeRowTop, greaterThan(waveformBottom));
    expect(audioInfoTop, greaterThan(timeRowBottom));

    final elapsedText = tester.widget<Text>(
      find.descendant(
        of: timeRowFinder,
        matching: find.text(formatDuration(const Duration(seconds: 50))),
      ),
    );
    final durationText = tester.widget<Text>(
      find.descendant(
        of: timeRowFinder,
        matching: find.text(formatDuration(const Duration(seconds: 200))),
      ),
    );
    expect(elapsedText.style?.color, Colors.white);
    expect(durationText.style?.color, Colors.white);
    expect(
      find.descendant(of: timeRowFinder, matching: find.byType(Container)),
      findsNothing,
    );
  });

  testWidgets(
      'PlaybackOverlayProgressTimeLayer dims active waveform color in portrait scrolling overlay mode',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
          audioIsPlayingProvider.overrideWith((ref) => false),
          effectiveProgressBarStyleProvider.overrideWithValue(
            ProgressBarStyle.scrollingWaveform,
          ),
        ],
        child: const OKToast(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: PlaybackControls(
                  width: 400.0,
                  layoutWidth: 400.0,
                  controlsScale: 1.0,
                  tLyrics: 0.0,
                  isLandscape: false,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final waveform = tester.widget<WaveformProgressBar>(
      find.descendant(
        of: find.byType(PlaybackOverlayProgressTimeLayer),
        matching: find.byType(WaveformProgressBar),
      ),
    );
    expect(
      waveform.activeColor,
      Colors.white.withValues(
        alpha: PlaybackHeroCardUiTuning.waveformOverlayActiveOpacity,
      ),
    );
  });

  testWidgets(
      'PlaybackControls fades and scales overlay main controls while scrubbing',
      (tester) async {
    final scrubNotifier = ValueNotifier<double?>(null);
    addTearDown(scrubNotifier.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
          audioIsPlayingProvider.overrideWith((ref) => false),
          effectiveProgressBarStyleProvider.overrideWithValue(
            ProgressBarStyle.scrollingWaveform,
          ),
        ],
        child: OKToast(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: PlaybackControls(
                  width: 400.0,
                  layoutWidth: 400.0,
                  controlsScale: 1.0,
                  tLyrics: 0.0,
                  isLandscape: false,
                  scrubProgressListenable: scrubNotifier,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final ignoreFinder =
        find.byKey(const ValueKey('overlay_main_controls_scrub_ignore_pointer'));
    final opacityFinder =
        find.byKey(const ValueKey('overlay_main_controls_scrub_opacity'));
    final scaleFinder =
        find.byKey(const ValueKey('overlay_main_controls_scrub_scale'));
    final elapsedScaleFinder =
        find.byKey(const ValueKey('overlay_time_elapsed_scrub_scale'));
    final durationScaleFinder =
        find.byKey(const ValueKey('overlay_time_duration_scrub_scale'));
    final audioInfoOpacityFinder =
        find.byKey(const ValueKey('overlay_audio_info_scrub_opacity'));
    final audioInfoScaleFinder =
        find.byKey(const ValueKey('overlay_audio_info_scrub_scale'));

    expect(tester.widget<IgnorePointer>(ignoreFinder).ignoring, isFalse);
    expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 1.0);
    expect(tester.widget<AnimatedScale>(scaleFinder).scale, 1.0);
    expect(tester.widget<AnimatedScale>(elapsedScaleFinder).scale, 1.0);
    expect(
      tester.widget<AnimatedScale>(elapsedScaleFinder).alignment,
      Alignment.centerLeft,
    );
    expect(tester.widget<AnimatedScale>(durationScaleFinder).scale, 1.0);
    expect(
      tester.widget<AnimatedScale>(durationScaleFinder).alignment,
      Alignment.centerRight,
    );
    expect(tester.widget<AnimatedOpacity>(audioInfoOpacityFinder).opacity, 1.0);
    expect(tester.widget<AnimatedScale>(audioInfoScaleFinder).scale, 1.0);

    scrubNotifier.value = 0.4;
    await tester.pump();
    expect(tester.widget<IgnorePointer>(ignoreFinder).ignoring, isTrue);
    expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 0.0);
    expect(
      tester.widget<AnimatedScale>(scaleFinder).scale,
      PlaybackHeroCardUiTuning.waveformOverlayScrubControlsScale,
    );
    expect(
      tester.widget<AnimatedScale>(elapsedScaleFinder).scale,
      PlaybackHeroCardUiTuning.waveformOverlayScrubTimeFontScale,
    );
    expect(
      tester.widget<AnimatedScale>(durationScaleFinder).scale,
      PlaybackHeroCardUiTuning.waveformOverlayScrubTimeFontScale,
    );
    expect(
      tester.widget<AnimatedOpacity>(audioInfoOpacityFinder).opacity,
      PlaybackHeroCardUiTuning.waveformOverlayScrubAudioInfoOpacity,
    );
    expect(
      tester.widget<AnimatedScale>(audioInfoScaleFinder).scale,
      PlaybackHeroCardUiTuning.waveformOverlayScrubAudioInfoFontScale,
    );
    await tester.pumpAndSettle();

    scrubNotifier.value = null;
    await tester.pump();
    expect(tester.widget<IgnorePointer>(ignoreFinder).ignoring, isFalse);
    expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 1.0);
    expect(tester.widget<AnimatedScale>(scaleFinder).scale, 1.0);
    expect(tester.widget<AnimatedScale>(elapsedScaleFinder).scale, 1.0);
    expect(tester.widget<AnimatedScale>(durationScaleFinder).scale, 1.0);
    expect(tester.widget<AnimatedOpacity>(audioInfoOpacityFinder).opacity, 1.0);
    expect(tester.widget<AnimatedScale>(audioInfoScaleFinder).scale, 1.0);
    await tester.pumpAndSettle();
  });
}
