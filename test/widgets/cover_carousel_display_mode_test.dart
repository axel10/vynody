import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/widgets/cover_carousel.dart';
import 'package:vynody/widgets/playback/video_cover_view.dart';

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

class _TestCarouselAudioService extends AudioService {
  _TestCarouselAudioService(this._song);

  final MusicFile _song;

  @override
  AudioSnapshot build() => throw UnimplementedError();

  @override
  MusicFile? get currentMusic => _song;

  @override
  Uint8List? getCachedArtwork(String? path) => _kTinyPng;

  @override
  void setCachedArtwork(
    String path,
    Uint8List bytes, {
    String? thumbnailPath,
  }) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PlaybackCoverDisplayMode settings', () {
    test('defaults to contain, persists updates, and resets in resetVisualizerAppearance', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.playbackCoverDisplayMode, PlaybackCoverDisplayMode.contain);
      expect(settings.playbackCoverDisplayMode.boxFit, BoxFit.contain);

      settings.playbackCoverDisplayMode = PlaybackCoverDisplayMode.cover;
      expect(settings.playbackCoverDisplayMode, PlaybackCoverDisplayMode.cover);
      expect(settings.playbackCoverDisplayMode.boxFit, BoxFit.cover);

      final reloaded = SettingsService(prefs);
      expect(reloaded.playbackCoverDisplayMode, PlaybackCoverDisplayMode.cover);

      reloaded.resetVisualizerAppearance();
      expect(reloaded.playbackCoverDisplayMode, PlaybackCoverDisplayMode.contain);
    });

    test('fromStorageValue falls back to default for null or unknown values', () {
      expect(
        PlaybackCoverDisplayModeX.fromStorageValue(null),
        PlaybackCoverDisplayMode.contain,
      );
      expect(
        PlaybackCoverDisplayModeX.fromStorageValue('unknown_mode'),
        PlaybackCoverDisplayMode.contain,
      );
      expect(
        PlaybackCoverDisplayModeX.fromStorageValue('cover'),
        PlaybackCoverDisplayMode.cover,
      );
    });
  });

  group('CoverCarousel display mode widget', () {
    testWidgets('uses BoxFit.contain by default and switches to BoxFit.cover when configured', (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      final song = MusicFile(
        id: 1,
        name: 'wide_cover.flac',
        path: '/music/wide_cover.flac',
        title: 'Wide Cover',
        artist: 'Artist',
        album: 'Album',
        artworkBytes: _kTinyPng,
        artworkWidth: 1600,
        artworkHeight: 900,
      );
      final audio = _TestCarouselAudioService(song);

      final container = ProviderContainer(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SizedBox(
                width: 300,
                height: 300,
                child: CoverCarousel(
                  playlist: <MusicFile>[song],
                  currentIndex: 0,
                  audioService: audio,
                  displaySize: 300,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final containImage = tester.widget<Image>(find.byType(Image).first);
      expect(containImage.fit, BoxFit.contain);

      settings.playbackCoverDisplayMode = PlaybackCoverDisplayMode.cover;
      await tester.pump();

      final coverImage = tester.widget<Image>(find.byType(Image).first);
      expect(coverImage.fit, BoxFit.cover);
    });

    testWidgets('mounts VideoCoverView only when enableVideoCover is true', (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      final song = MusicFile(
        id: 2,
        name: 'video_cover.flac',
        path: '/music/video_cover.flac',
        title: 'Video Cover',
        artist: 'Artist',
        album: 'Album',
        artworkBytes: _kTinyPng,
        videoCoverPath: '/nonexistent/cover.mp4',
      );
      final audio = _TestCarouselAudioService(song);

      final container = ProviderContainer(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
        ],
      );
      addTearDown(container.dispose);

      Widget buildCarousel({required bool enableVideoCover}) {
        return UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SizedBox(
                width: 300,
                height: 300,
                child: CoverCarousel(
                  playlist: <MusicFile>[song],
                  currentIndex: 0,
                  audioService: audio,
                  displaySize: 300,
                  enableVideoCover: enableVideoCover,
                ),
              ),
            ),
          ),
        );
      }

      await tester.pumpWidget(buildCarousel(enableVideoCover: true));
      await tester.pump();
      expect(find.byType(VideoCoverView), findsOneWidget);

      await tester.pumpWidget(buildCarousel(enableVideoCover: false));
      await tester.pump();
      expect(find.byType(VideoCoverView), findsNothing);
    });
  });
}
