import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Playlist Sorting & Reordering Tests', () {
    test('PlaylistService reorderPlaylist changes custom order', () async {
      final service = PlaylistService();
      final plA = Playlist(id: 'pl-a', name: 'Alpha');
      final plB = Playlist(id: 'pl-b', name: 'Beta');
      final plC = Playlist(id: 'pl-c', name: 'Gamma');

      await service.addPlaylist(plA);
      await service.addPlaylist(plB);
      await service.addPlaylist(plC);

      final initialCustom =
          service.playlists.where((p) => p.id.startsWith('pl-')).map((p) => p.id).toList();
      expect(initialCustom, equals(['pl-a', 'pl-b', 'pl-c']));

      // Find indices of pl-a and pl-c
      final indexA = service.playlists.indexWhere((p) => p.id == 'pl-a');
      final indexC = service.playlists.indexWhere((p) => p.id == 'pl-c');

      // Move pl-a to after pl-c
      await service.reorderPlaylist(indexA, indexC + 1);

      final reordered =
          service.playlists.where((p) => p.id.startsWith('pl-')).map((p) => p.id).toList();
      expect(reordered, equals(['pl-b', 'pl-c', 'pl-a']));
    });

    test('PlaylistService reorderPlaylists batch changes order with favorites locked at top', () async {
      final service = PlaylistService();
      final plA = Playlist(id: 'pl-a', name: 'Alpha');
      final plB = Playlist(id: 'pl-b', name: 'Beta');
      final plC = Playlist(id: 'pl-c', name: 'Gamma');

      await service.addPlaylist(plA);
      await service.addPlaylist(plB);
      await service.addPlaylist(plC);

      // Attempt to reorder placing plC, plB, plA, and favorites
      final customList = [plC, plA, plB, ...service.playlists.where((p) => p.id == PlaylistService.favoritePlaylistId)];
      await service.reorderPlaylists(customList);

      // Favorite must always be forced to index 0
      expect(service.playlists.first.id, equals(PlaylistService.favoritePlaylistId));

      final remaining = service.playlists
          .where((p) => p.id.startsWith('pl-'))
          .map((p) => p.id)
          .toList();
      expect(remaining, equals(['pl-c', 'pl-a', 'pl-b']));
    });

    test('PlaylistService updateSongsInPlaylist updates song order in playlist', () async {
      final service = PlaylistService();
      final pl = Playlist(
        id: 'pl-songs',
        name: 'Songs Playlist',
        songs: const [
          MusicFile(path: '/music/1.mp3', name: '1.mp3'),
          MusicFile(path: '/music/2.mp3', name: '2.mp3'),
          MusicFile(path: '/music/3.mp3', name: '3.mp3'),
        ],
      );

      await service.addPlaylist(pl);

      final reorderedSongs = [
        pl.songs[2],
        pl.songs[0],
        pl.songs[1],
      ];

      await service.updateSongsInPlaylist('pl-songs', reorderedSongs);

      final updated = service.playlists.firstWhere((p) => p.id == 'pl-songs');
      expect(
        updated.songs.map((s) => s.path).toList(),
        equals(['/music/3.mp3', '/music/1.mp3', '/music/2.mp3']),
      );
    });

    test('PlaylistService sortPlaylists sorts by name ascending and descending', () async {
      final service = PlaylistService();
      final pl1 = Playlist(id: 'pl-1', name: 'Zebra');
      final pl2 = Playlist(id: 'pl-2', name: 'Apple');
      final pl3 = Playlist(id: 'pl-3', name: 'Mango');

      await service.addPlaylist(pl1);
      await service.addPlaylist(pl2);
      await service.addPlaylist(pl3);

      // Sort by Name Ascending
      await service.sortPlaylists(
        field: PlaylistSortField.name,
        ascending: true,
      );

      final sortedAsc = service.playlists
          .where((p) => p.id.startsWith('pl-'))
          .map((p) => p.name)
          .toList();
      expect(sortedAsc, equals(['Apple', 'Mango', 'Zebra']));

      // Built-in favorites should still be at top
      expect(service.playlists.first.id, equals(PlaylistService.favoritePlaylistId));

      // Sort by Name Descending
      await service.sortPlaylists(
        field: PlaylistSortField.name,
        ascending: false,
      );

      final sortedDesc = service.playlists
          .where((p) => p.id.startsWith('pl-'))
          .map((p) => p.name)
          .toList();
      expect(sortedDesc, equals(['Zebra', 'Mango', 'Apple']));
    });

    test('PlaylistService sortPlaylists sorts by trackCount', () async {
      final service = PlaylistService();
      final song1 = const MusicFile(path: '/music/1.mp3', name: '1.mp3');
      final song2 = const MusicFile(path: '/music/2.mp3', name: '2.mp3');
      final song3 = const MusicFile(path: '/music/3.mp3', name: '3.mp3');

      final plFew = Playlist(id: 'pl-few', name: 'Few', songs: [song1]);
      final plMany = Playlist(id: 'pl-many', name: 'Many', songs: [song1, song2, song3]);
      final plMedium = Playlist(id: 'pl-med', name: 'Medium', songs: [song1, song2]);

      await service.addPlaylist(plFew);
      await service.addPlaylist(plMany);
      await service.addPlaylist(plMedium);

      // Sort by trackCount Descending (most songs first)
      await service.sortPlaylists(
        field: PlaylistSortField.trackCount,
        ascending: false,
      );

      final sortedCounts = service.playlists
          .where((p) => p.id.startsWith('pl-'))
          .map((p) => p.songs.length)
          .toList();
      expect(sortedCounts, equals([3, 2, 1]));
    });

    test('PlaylistService sortPlaylists sorts by updatedAt and createdAt', () async {
      final service = PlaylistService();
      final now = DateTime.now();

      final plOld = Playlist(
        id: 'pl-old',
        name: 'Old',
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now.subtract(const Duration(days: 5)),
      );
      final plRecent = Playlist(
        id: 'pl-recent',
        name: 'Recent',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now,
      );

      await service.addPlaylist(plOld);
      await service.addPlaylist(plRecent);

      // Sort by updatedAt descending (most recently updated first)
      await service.sortPlaylists(
        field: PlaylistSortField.updatedAt,
        ascending: false,
      );

      final sortedUpdated = service.playlists
          .where((p) => p.id.startsWith('pl-'))
          .map((p) => p.id)
          .toList();
      expect(sortedUpdated, equals(['pl-recent', 'pl-old']));
    });

    test('PlaylistService heals corrupted sandbox paths for songs in external roots', () async {
      final tempRoot = await Directory.systemTemp.createTemp('vynody_heal_test_');
      addTearDown(() async {
        if (await tempRoot.exists()) {
          await tempRoot.delete(recursive: true);
        }
      });

      final docDir = p.join(tempRoot.path, 'app', 'Documents');
      final libDir = p.join(tempRoot.path, 'app', 'Library', 'Application Support');
      final extRoot = p.join(tempRoot.path, 'external', 'Documents');
      await Directory(docDir).create(recursive: true);
      await Directory(libDir).create(recursive: true);
      final targetFile = File(p.join(extRoot, 'human', 'song.flac'));
      await targetFile.create(recursive: true);

      ScannerPathUtils.setIosSandboxDirs(
        docDir: docDir,
        libDir: libDir,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('root_paths', [extRoot]);

      final service = PlaylistService();
      // Add playlist with corrupted song path pointing to current sandbox docDir
      final corruptedSong = MusicFile(
        path: p.join(docDir, 'human', 'song.flac'),
        name: 'song.flac',
        isMissing: true,
      );
      final pl = Playlist(id: 'pl-corrupted', name: 'Test', songs: [corruptedSong]);
      await service.addPlaylist(pl);

      await service.refreshRootPaths();

      final healedPlaylist = service.playlists.firstWhere((p) => p.id == 'pl-corrupted');
      expect(
        healedPlaylist.songs.first.path,
        ScannerPathUtils.normalizePath(targetFile.path),
      );
      expect(healedPlaylist.songs.first.isMissing, isFalse);
    });
  });
}
