import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:vynody/player/library/artist_library.dart';
import 'package:vynody/player/library/artist_names.dart';
import 'package:vynody/player/metadata/metadata_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('splitArtistNames', () {
    test('splits on semicolon and preserves commas in artist names', () {
      expect(
        splitArtistNames('Crosby, Stills, Nash & Young'),
        ['Crosby, Stills, Nash & Young'],
      );
      expect(splitArtistNames('aaa ; bbb'), ['aaa', 'bbb']);
    });

    test('trims surrounding whitespace and ignores empty segments', () {
      expect(splitArtistNames('  aaa, bbb ;   ; ccc  '), [
        'aaa, bbb',
        'ccc',
      ]);
    });

    test('splits on feat. but keeps other separators', () {
      expect(splitArtistNames('Ed Sheeran feat. Beyonce'), [
        'Ed Sheeran',
        'Beyonce',
      ]);
      expect(splitArtistNames('Artist A / Artist B'), ['Artist A / Artist B']);
    });
  });

  group('ArtistLibraryRepository', () {
    late Directory supportDirectory;

    setUpAll(() async {
      supportDirectory = await Directory.systemTemp.createTemp(
        'artist_library_test_',
      );
      PathProviderPlatform.instance = _TestPathProviderPlatform(
        supportPath: supportDirectory.path,
      );
    });

    setUp(() async {
      await MetadataDatabase().clearAll();
    });

    tearDownAll(() async {
      try {
        if (await supportDirectory.exists()) {
          await supportDirectory.delete(recursive: true);
        }
      } catch (e) {
        // Catch and ignore file lock issues on Windows
        // ignore: avoid_print
        print('Failed to delete support directory: $e');
      }
    });

    test('groups a song under every parsed artist name', () async {
      final database = MetadataDatabase();
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/song1.mp3',
          title: 'Song 1',
          album: 'Album 1',
          artist: 'aaa ; bbb',
        ),
      );
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/song2.mp3',
          title: 'Song 2',
          album: 'Album 2',
          artist: 'aaa ; ccc',
        ),
      );
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/song3.mp3',
          title: 'Song 3',
          album: 'Album 3',
          artist: 'bbb ; ddd ; eee',
        ),
      );

      final summaries = await ArtistLibraryRepository()
          .watchArtistSummaries()
          .first;

      expect(
        summaries.map((artist) => artist.name).toList(),
        containsAll(['aaa', 'bbb', 'ccc', 'ddd', 'eee']),
      );

      final aaa = summaries.singleWhere((artist) => artist.queryKey == 'aaa');
      expect(aaa.songCount, 2);
      expect(
        aaa.songs.map((song) => song.path).toList(),
        containsAll([p.normalize('/music/song1.mp3'), p.normalize('/music/song2.mp3')]),
      );

      final bbb = summaries.singleWhere((artist) => artist.queryKey == 'bbb');
      expect(bbb.songCount, 2);
      expect(
        bbb.songs.map((song) => song.path).toList(),
        containsAll([p.normalize('/music/song1.mp3'), p.normalize('/music/song3.mp3')]),
      );

      final eee = summaries.singleWhere((artist) => artist.queryKey == 'eee');
      expect(eee.songCount, 1);
      expect(eee.songs.single.path, p.normalize('/music/song3.mp3'));
    });

    test('preserves local artist name as primary display name and populates canonical and alternate names from cache', () async {
      final database = MetadataDatabase();
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/we_are_not_lost.wav',
          title: 'We Are Not Lost',
          album: 'Single',
          artist: '周杰伦',
        ),
      );

      await database.insertOrUpdateArtistCache(
        ArtistCacheRecord(
          queryKey: '周杰伦',
          artistId: '116278',
          artistName: 'Jay Chou',
          rawSearchJson: '{"idArtist":"116278","strArtist":"Jay Chou","strArtistAlternate":"周杰倫, 周杰伦"}',
          noData: false,
          imageFetchCompleted: true,
          updatedAtMillis: DateTime.now().millisecondsSinceEpoch,
        ),
      );

      final summaries = await ArtistLibraryRepository()
          .watchArtistSummaries()
          .first;

      expect(summaries.length, 1);
      final jay = summaries.first;
      expect(jay.name, '周杰伦');
      expect(jay.queryKey, '周杰伦');
      expect(jay.canonicalName, 'Jay Chou');
      expect(jay.hasDistinctCanonicalName, isTrue);
      expect(jay.alternateNames, containsAll(['周杰倫', '周杰伦']));
    });

    test('computes distinct albumCount per artist including unknown album group', () async {
      final database = MetadataDatabase();
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/a1.mp3',
          title: 'A1',
          album: 'First Album',
          artist: 'Tester',
        ),
      );
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/a2.mp3',
          title: 'A2',
          album: 'first album',
          artist: 'Tester',
        ),
      );
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/b1.mp3',
          title: 'B1',
          album: 'Second Album',
          artist: 'Tester',
        ),
      );
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/u1.mp3',
          title: 'U1',
          album: '',
          artist: 'Tester',
        ),
      );
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/u2.mp3',
          title: 'U2',
          album: '   ',
          artist: 'Tester',
        ),
      );

      final summaries = await ArtistLibraryRepository()
          .watchArtistSummaries()
          .first;

      expect(summaries.length, 1);
      final tester = summaries.single;
      expect(tester.songCount, 5);
      expect(tester.albumCount, 3);
      expect(tester.resolvedAlbumCount, 3);
    });

    test('includes albumArtist in artist groups and falls back for missing track artist', () async {
      final database = MetadataDatabase();
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/collab.mp3',
          title: 'Collab Song',
          album: 'Collab Album',
          artist: 'Singer A',
          albumArtist: 'Singer A; Producer B',
        ),
      );
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/album_only.mp3',
          title: 'Album Only',
          album: 'Album Only',
          artist: '',
          albumArtist: 'Composer C',
        ),
      );

      final summaries = await ArtistLibraryRepository()
          .watchArtistSummaries()
          .first;
      final keys = summaries.map((artist) => artist.queryKey).toList();

      expect(keys, containsAll(['singer a', 'producer b', 'composer c']));

      final singerA = summaries.singleWhere((a) => a.queryKey == 'singer a');
      expect(singerA.songs.map((s) => s.path), contains(p.normalize('/music/collab.mp3')));
      expect(singerA.songCount, 1);

      final producerB = summaries.singleWhere((a) => a.queryKey == 'producer b');
      expect(producerB.songs.map((s) => s.path), contains(p.normalize('/music/collab.mp3')));

      final composerC = summaries.singleWhere((a) => a.queryKey == 'composer c');
      expect(
        composerC.songs.map((s) => s.path).toList(),
        [p.normalize('/music/album_only.mp3')],
      );
      expect(composerC.songCount, 1);
    });

    test('does not expose Various Artists as a standalone artist entry', () async {
      final database = MetadataDatabase();
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/va/01.mp3',
          title: 'Track 1',
          album: 'Compilation',
          artist: 'Singer A',
          albumArtist: 'Various Artists',
        ),
      );
      await database.insertOrUpdateSong(
        const SongMetadata(
          path: '/music/va/02.mp3',
          title: 'Track 2',
          album: 'Compilation',
          artist: 'Singer B',
          albumArtist: 'Various Artists',
        ),
      );

      final summaries = await ArtistLibraryRepository()
          .watchArtistSummaries()
          .first;
      final keys = summaries.map((artist) => artist.queryKey).toList();

      expect(keys, containsAll(['singer a', 'singer b']));
      expect(keys, isNot(contains('various artists')));
    });
  });
}

class _TestPathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _TestPathProviderPlatform({required this.supportPath});

  final String supportPath;

  @override
  Future<String?> getApplicationSupportPath() async => supportPath;
}
