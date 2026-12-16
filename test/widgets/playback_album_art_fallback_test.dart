import 'dart:typed_data';

import 'package:audio_core/audio_core.dart';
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
import 'package:vynody/widgets/cover_carousel.dart';
import 'package:vynody/widgets/playback/playback_album_art.dart';

final Uint8List _kTinyPng = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

AudioSnapshot _createSnapshot({
  required MusicFile? currentMusic,
  List<MusicFile> playbackQueue = const <MusicFile>[],
  int currentIndex = -1,
}) {
  return AudioSnapshot(
    isPlaying: false,
    isTransitioning: false,
    isLastActionNext: null,
    currentMusic: currentMusic,
    position: Duration.zero,
    duration: const Duration(seconds: 180),
    volume: 100.0,
    isMuted: false,
    playbackQueue: playbackQueue,
    currentIndex: currentIndex,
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

class _TestAlbumArtAudioService extends AudioService {
  _TestAlbumArtAudioService(this._snapshot);

  final AudioSnapshot _snapshot;

  @override
  AudioSnapshot build() => _snapshot;

  @override
  MusicFile? get currentMusic => _snapshot.currentMusic;

  @override
  List<MusicFile> get queue => _snapshot.playbackQueue;

  @override
  List<MusicFile> get playbackQueue => _snapshot.playbackQueue;

  @override
  int get currentIndex => _snapshot.currentIndex;

  @override
  Uint8List? getCachedArtwork(String? path) =>
      _snapshot.currentMusic?.artworkBytes;

  @override
  void setCachedArtwork(
    String path,
    Uint8List bytes, {
    String? thumbnailPath,
  }) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    settings = SettingsService(prefs);
  });

  testWidgets(
    'PlaybackAlbumArt renders CoverCarousel when queue is empty but currentMusic is present',
    (tester) async {
      final initialSong = MusicFile(
        id: 1,
        name: 'restored_song.flac',
        path: '/music/restored_song.flac',
        title: 'Restored Song',
        artist: 'Artist',
        album: 'Album',
        artworkBytes: _kTinyPng,
      );
      final audio = _TestAlbumArtAudioService(
        _createSnapshot(
          currentMusic: initialSong,
          playbackQueue: const <MusicFile>[],
          currentIndex: -1,
        ),
      );

      final container = ProviderContainer(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
          audioServiceProvider.overrideWith((ref) => audio),
          audioServiceStateProvider.overrideWith(() => audio),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SizedBox(
                width: 300,
                height: 300,
                child: PlaybackAlbumArt(currentSize: 280),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CoverCarousel), findsOneWidget);
      final carousel = tester.widget<CoverCarousel>(find.byType(CoverCarousel));
      expect(carousel.playlist.length, 1);
      expect(carousel.playlist.first.path, initialSong.path);
      expect(carousel.currentIndex, 0);
    },
  );

  testWidgets(
    'PlaybackAlbumArt renders fallback placeholder when both queue and currentMusic are empty',
    (tester) async {
      final audio = _TestAlbumArtAudioService(
        _createSnapshot(
          currentMusic: null,
          playbackQueue: const <MusicFile>[],
          currentIndex: -1,
        ),
      );

      final container = ProviderContainer(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
          audioServiceProvider.overrideWith((ref) => audio),
          audioServiceStateProvider.overrideWith(() => audio),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SizedBox(
                width: 300,
                height: 300,
                child: PlaybackAlbumArt(currentSize: 280),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CoverCarousel), findsNothing);
      expect(find.byType(Icon), findsOneWidget);
    },
  );
}
