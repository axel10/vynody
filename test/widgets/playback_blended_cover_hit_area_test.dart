import 'dart:typed_data';
import 'package:audio_core/audio_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/widgets/playback/playback_album_art.dart';
import 'package:vynody/widgets/playback/playback_controls.dart';
import 'package:vynody/widgets/playback/playback_track_info.dart';
import 'package:vynody/widgets/playback_hero_card.dart';

AudioSnapshot _createSnapshot() {
  return AudioSnapshot(
    isPlaying: true,
    isTransitioning: false,
    isLastActionNext: null,
    currentMusic: const MusicFile(
      id: 1,
      name: 'test.mp3',
      path: '/test/music.mp3',
      title: 'Test Title',
      artist: 'Test Artist',
    ),
    position: const Duration(seconds: 10),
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
  AudioSnapshot build() => _createSnapshot();

  @override
  MusicFile? get currentMusic => const MusicFile(
        id: 1,
        name: 'test.mp3',
        path: '/test/music.mp3',
        title: 'Test Title',
        artist: 'Test Artist',
      );

  @override
  List<MusicFile> get queue => const [];

  @override
  List<MusicFile> get playbackQueue => const [];

  @override
  int get currentIndex => 0;

  @override
  bool get isBuffering => false;

  @override
  Duration get duration => const Duration(seconds: 200);

  @override
  Duration get position => const Duration(seconds: 10);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settings = SettingsService(prefs);
  });

  testWidgets(
    'blended landscape normal cover hit area covers full-height edge without overlapping info/controls',
    (tester) async {
      final testAudio = _TestAudioService();
      final container = ProviderContainer(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
          isLowMidEndDeviceProvider.overrideWithValue(false),
          audioSnapshotProvider.overrideWith((ref) => _createSnapshot()),
        ],
      );
      addTearDown(container.dispose);

      await tester.binding.setSurfaceSize(const Size(1280, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: PlaybackHeroCard(
                isMini: false,
                isLandscape: true,
                isLyricsMode: false,
                isBlendedCoverMode: true,
                animateLyricsTransition: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final coverRect = tester.getRect(find.byType(PlaybackAlbumArt));
      final infoRect = tester.getRect(find.byType(PlaybackTrackInfo));
      final controlsRect = tester.getRect(find.byType(PlaybackControls));

      expect(coverRect.left, 0.0);
      expect(coverRect.top, 0.0);
      expect(coverRect.height, 720.0);
      expect(coverRect.width, lessThanOrEqualTo(1280 * 0.56));
      expect(coverRect.right, lessThanOrEqualTo(infoRect.left));
      expect(coverRect.right, lessThanOrEqualTo(controlsRect.left));

      final l10n = AppLocalizations.of(
        tester.element(find.byType(PlaybackAlbumArt)),
      )!;
      await tester.tapAt(
        const Offset(24, 24),
        buttons: kSecondaryMouseButton,
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(l10n.importArtwork), findsOneWidget);
    },
  );

  testWidgets(
    'blended portrait normal cover hit area covers full-width top edge without overlapping info',
    (tester) async {
      final testAudio = _TestAudioService();
      final container = ProviderContainer(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
          isLowMidEndDeviceProvider.overrideWithValue(false),
          audioSnapshotProvider.overrideWith((ref) => _createSnapshot()),
        ],
      );
      addTearDown(container.dispose);

      await tester.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: PlaybackHeroCard(
                isMini: false,
                isLandscape: false,
                isLyricsMode: false,
                isBlendedCoverMode: true,
                animateLyricsTransition: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final coverRect = tester.getRect(find.byType(PlaybackAlbumArt));
      final infoRect = tester.getRect(find.byType(PlaybackTrackInfo));

      expect(coverRect.left, 0.0);
      expect(coverRect.top, 0.0);
      expect(coverRect.width, 400.0);
      expect(coverRect.height, lessThanOrEqualTo(800 * 0.50));
      expect(coverRect.bottom, lessThanOrEqualTo(infoRect.top));

      final l10n = AppLocalizations.of(
        tester.element(find.byType(PlaybackAlbumArt)),
      )!;
      await tester.tapAt(
        const Offset(16, 16),
        buttons: kSecondaryMouseButton,
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(l10n.importArtwork), findsOneWidget);
    },
  );
}
