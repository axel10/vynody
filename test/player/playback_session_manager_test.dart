import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/playback_session_manager.dart';
import 'package:vynody/player/library/playlist_service.dart';

class FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final Directory tempDir;
  FakePathProviderPlatform(this.tempDir);

  @override
  Future<String?> getApplicationSupportPath() async => tempDir.path;

  @override
  Future<String?> getApplicationDocumentsPath() async => tempDir.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testTempDir;
  late SharedPreferences prefs;

  setUp(() async {
    testTempDir = Directory.systemTemp.createTempSync('playback_session_test_');
    PathProviderPlatform.instance = FakePathProviderPlatform(testTempDir);
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  tearDown(() {
    try {
      if (testTempDir.existsSync()) {
        testTempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  group('PlaybackSessionManager', () {
    final sampleMusic = MusicFile(
      path: '/test/music/song1.mp3',
      name: 'Song 1',
      title: 'Title 1',
      artist: 'Artist 1',
      album: 'Album 1',
      durationMillis: 180000,
    );

    final sampleSession = PlaybackSessionData(
      queue: [sampleMusic],
      currentIndex: 0,
      positionMs: 45000,
      playbackMode: AppPlaybackMode.queueLoop,
      randomPlayback: const RandomPlaybackData(
        enabled: false,
        history: [],
        historyCursor: null,
        deck: [],
        deckCursor: null,
        deckSignature: null,
        stashedNextTrackId: null,
        stashedForTrackId: null,
      ),
    );

    test('saves session to playback_session.json and removes legacy prefs key', () async {
      final manager = PlaybackSessionManager();

      // Pre-set legacy key
      await prefs.setString('playback_session_v1', '{"legacy": true}');

      await manager.saveToPrefs(prefs, sampleSession);

      final sessionFile = File(p.join(testTempDir.path, 'playback_session.json'));
      expect(await sessionFile.exists(), isTrue);

      // Verify file content
      final content = jsonDecode(await sessionFile.readAsString()) as Map<String, dynamic>;
      expect(content['version'], 1);
      expect(content['currentIndex'], 0);
      expect(content['positionMs'], 45000);

      // Verify legacy prefs key removed
      expect(prefs.containsKey('playback_session_v1'), isFalse);
    });

    test('saves and synchronously loads lightweight playback head separately from queue file', () async {
      final manager = PlaybackSessionManager();
      await manager.saveToPrefs(prefs, sampleSession);

      // Delete the large queue file to prove loadHeadSync does not depend on it
      final sessionFile = File(p.join(testTempDir.path, 'playback_session.json'));
      if (await sessionFile.exists()) {
        await sessionFile.delete();
      }

      final head = manager.loadHeadSync(prefs);
      expect(head, isNotNull);
      expect(head!.song.path, sampleMusic.path);
      expect(head.song.title, sampleMusic.title);
      expect(head.positionMs, 45000);
      expect(head.durationMs, 180000);
      expect(head.playbackMode, AppPlaybackMode.queueLoop);

      await manager.clearFromPrefs(prefs);
      expect(manager.loadHeadSync(prefs), isNull);
    });

    test('saveToPrefs falls back to PlaybackSessionData.durationMs when song.durationMillis is null', () async {
      final manager = PlaybackSessionManager();
      final songWithoutDuration = MusicFile(
        path: '/test/music/no_duration.mp3',
        name: 'No Duration',
        title: 'No Duration',
      );
      final sessionWithEngineDuration = PlaybackSessionData(
        queue: [songWithoutDuration],
        currentIndex: 0,
        positionMs: 30000,
        durationMs: 210000,
        playbackMode: AppPlaybackMode.queue,
        randomPlayback: sampleSession.randomPlayback,
      );

      await manager.saveToPrefs(prefs, sessionWithEngineDuration);

      final head = manager.loadHeadSync(prefs);
      expect(head, isNotNull);
      expect(head!.song.path, songWithoutDuration.path);
      expect(head.positionMs, 30000);
      expect(head.durationMs, 210000);
    });

    test('saveHeadToPrefs writes playback_head_v1 without creating playback_session.json', () async {
      final manager = PlaybackSessionManager();
      await manager.saveHeadToPrefs(
        prefs,
        song: sampleMusic,
        positionMs: 65000,
        durationMs: 0,
        playbackMode: AppPlaybackMode.singleLoop,
      );

      final sessionFile = File(p.join(testTempDir.path, 'playback_session.json'));
      expect(await sessionFile.exists(), isFalse);

      final head = manager.loadHeadSync(prefs);
      expect(head, isNotNull);
      expect(head!.song.path, sampleMusic.path);
      expect(head.positionMs, 65000);
      expect(head.durationMs, 180000);
      expect(head.playbackMode, AppPlaybackMode.singleLoop);
    });

    test('saveToPrefs persists waveformBlob in playback_head_v1 only and loadHeadSync restores waveform', () async {
      final manager = PlaybackSessionManager();
      final waveformBytes = Float32List.fromList([0.1, 0.5, 0.9, 0.3]).buffer.asUint8List();
      final songWithWaveform = sampleMusic.copyWith(waveformBlob: waveformBytes);
      final sessionWithWaveform = PlaybackSessionData(
        queue: [songWithWaveform],
        currentIndex: 0,
        positionMs: 45000,
        durationMs: 180000,
        playbackMode: AppPlaybackMode.queue,
        randomPlayback: sampleSession.randomPlayback,
      );

      await manager.saveToPrefs(prefs, sessionWithWaveform);

      final head = manager.loadHeadSync(prefs);
      expect(head, isNotNull);
      expect(head!.song.waveformBlob, isNotNull);
      expect(head.song.waveformBlob, equals(waveformBytes));
      expect(head.song.waveform, hasLength(4));

      final sessionFile = File(p.join(testTempDir.path, 'playback_session.json'));
      final content = jsonDecode(await sessionFile.readAsString()) as Map<String, dynamic>;
      final queueJson = content['queue'] as List<dynamic>;
      final firstSongJson = queueJson.first as Map<String, dynamic>;
      expect(firstSongJson.containsKey('waveformBlob'), isFalse);
    });

    test('loads session from playback_session.json', () async {
      final manager = PlaybackSessionManager();
      await manager.saveToPrefs(prefs, sampleSession);

      final loaded = await manager.loadFromPrefs(prefs);
      expect(loaded, isNotNull);
      expect(loaded!.queue.length, 1);
      expect(loaded.queue.first.path, sampleMusic.path);
      expect(loaded.currentIndex, 0);
      expect(loaded.positionMs, 45000);
      expect(loaded.playbackMode, AppPlaybackMode.queueLoop);
    });

    test('migrates legacy SharedPreferences data to JSON file and cleans prefs', () async {
      final manager = PlaybackSessionManager();

      // Write legacy session to prefs
      final legacyState = {
        'version': 1,
        'queue': [
          {
            'path': '/legacy/song.mp3',
            'name': 'Legacy Song',
            'title': 'Legacy Title',
            'artist': 'Legacy Artist',
          }
        ],
        'currentIndex': 0,
        'positionMs': 12000,
        'playbackMode': 'loop',
        'randomPlayback': {
          'enabled': false,
          'history': [],
          'historyCursor': null,
          'deck': [],
          'deckCursor': null,
          'deckSignature': null,
          'stashedNextTrackId': null,
          'stashedForTrackId': null,
        },
      };
      await prefs.setString('playback_session_v1', jsonEncode(legacyState));

      final sessionFile = File(p.join(testTempDir.path, 'playback_session.json'));
      expect(await sessionFile.exists(), isFalse);

      final loaded = await manager.loadFromPrefs(prefs);
      expect(loaded, isNotNull);
      expect(loaded!.queue.length, 1);
      expect(loaded.queue.first.path, '/legacy/song.mp3');
      expect(loaded.positionMs, 12000);

      // Verify file was written and prefs key removed
      expect(await sessionFile.exists(), isTrue);
      expect(prefs.containsKey('playback_session_v1'), isFalse);
    });

    test('clearFromPrefs deletes session file and clears legacy prefs key', () async {
      final manager = PlaybackSessionManager();
      await manager.saveToPrefs(prefs, sampleSession);
      await prefs.setString('playback_session_v1', 'legacy');

      final sessionFile = File(p.join(testTempDir.path, 'playback_session.json'));
      expect(await sessionFile.exists(), isTrue);

      await manager.clearFromPrefs(prefs);
      expect(await sessionFile.exists(), isFalse);
      expect(prefs.containsKey('playback_session_v1'), isFalse);
    });
  });

  group('PlaylistService file storage and migration', () {
    test('migrates legacy playlists from SharedPreferences to playlists.json', () async {
      final legacyPlaylists = [
        {
          'id': 'p1',
          'name': 'My Playlist',
          'songs': [
            {
              'path': '/test/music/song1.mp3',
              'name': 'Song 1',
            }
          ],
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        }
      ];
      await prefs.setString('playlists', jsonEncode(legacyPlaylists));

      final playlistService = PlaylistService();
      // Wait for _init to complete
      await Future<void>.delayed(const Duration(milliseconds: 100));

      final playlistsFile = File(p.join(testTempDir.path, 'playlists.json'));
      expect(await playlistsFile.exists(), isTrue);
      expect(prefs.containsKey('playlists'), isFalse);

      final hasCustom = playlistService.playlists.any((p) => p.id == 'p1');
      expect(hasCustom, isTrue);
    });
  });
}
