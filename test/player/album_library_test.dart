import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/library/album_library.dart';
import 'package:vynody/player/metadata/metadata_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('buildAlbumSummaries', () {
    test('groups tracks with explicit albumArtist into a single album', () {
      final songs = [
        const SongMetadata(
          path: '/music/album1/01.mp3',
          title: 'Wanna Be Startin Somethin',
          album: 'Thriller',
          artist: 'Michael Jackson',
          albumArtist: 'Michael Jackson',
          trackNumber: 1,
          duration: 360000,
        ),
        const SongMetadata(
          path: '/music/album1/02.mp3',
          title: 'The Girl Is Mine',
          album: 'Thriller',
          artist: 'Michael Jackson & Paul McCartney',
          albumArtist: 'Michael Jackson',
          trackNumber: 2,
          duration: 220000,
        ),
      ];

      final albums = buildAlbumSummaries(songs);

      expect(albums.length, 1);
      final album = albums.first;
      expect(album.title, 'Thriller');
      expect(album.artist, 'Michael Jackson');
      expect(album.songs.length, 2);
      expect(album.songs[0].artist, 'Michael Jackson');
      expect(album.songs[1].artist, 'Michael Jackson & Paul McCartney');
      expect(album.songs[0].albumArtist, 'Michael Jackson');
      expect(album.songs[1].albumArtist, 'Michael Jackson');
      expect(album.totalDurationMillis, 580000);
    });

    test('composes album artist from deduplicated track artists when albumArtist is missing', () {
      final songs = [
        const SongMetadata(
          path: '/music/divide/01.mp3',
          title: 'Eraser',
          album: 'Divide',
          artist: 'Ed Sheeran',
          trackNumber: 1,
          duration: 200000,
        ),
        const SongMetadata(
          path: '/music/divide/02.mp3',
          title: 'Perfect Duet',
          album: 'Divide',
          artist: 'Ed Sheeran feat. Beyonce',
          trackNumber: 2,
          duration: 260000,
        ),
        const SongMetadata(
          path: '/music/divide/03.mp3',
          title: 'Shape of You',
          album: 'Divide',
          artist: 'Ed Sheeran',
          trackNumber: 3,
          duration: 230000,
        ),
      ];

      final albums = buildAlbumSummaries(songs);

      expect(albums.length, 1);
      final album = albums.first;
      expect(album.title, 'Divide');
      expect(album.songs.length, 3);
      expect(album.songs[1].artist, 'Ed Sheeran feat. Beyonce');
      // 无 ALBUMARTIST：按 `;` / `feat.` 拆分去重后 <=3 位全部展示。
      expect(album.artist, 'Ed Sheeran; Beyonce');
    });

    test('does not merge same-named albums from different artists in different folders', () {
      final songs = [
        const SongMetadata(
          path: '/music/queen/gh/01.mp3',
          title: 'Bohemian Rhapsody',
          album: 'Greatest Hits',
          artist: 'Queen',
          albumArtist: 'Queen',
          trackNumber: 1,
        ),
        const SongMetadata(
          path: '/music/abba/gh/01.mp3',
          title: 'Dancing Queen',
          album: 'Greatest Hits',
          artist: 'Abba',
          albumArtist: 'Abba',
          trackNumber: 1,
        ),
      ];

      final albums = buildAlbumSummaries(songs);

      expect(albums.length, 2);
      expect(albums.map((a) => a.artist), containsAll(['Queen', 'Abba']));
    });

    test('computes sortedGenres by count descending and yearRangeText for multiple years', () {
      final songs = [
        const SongMetadata(
          path: '/music/rock/01.mp3',
          title: 'Track 1',
          album: 'Anthology',
          artist: 'The Band',
          albumArtist: 'The Band',
          year: 1998,
          genres: ['Rock', 'Pop'],
        ),
        const SongMetadata(
          path: '/music/rock/02.mp3',
          title: 'Track 2',
          album: 'Anthology',
          artist: 'The Band',
          albumArtist: 'The Band',
          year: 2004,
          genres: ['Rock', 'Classic Rock'],
        ),
        const SongMetadata(
          path: '/music/rock/03.mp3',
          title: 'Track 3',
          album: 'Anthology',
          artist: 'The Band',
          albumArtist: 'The Band',
          year: 2001,
          genres: ['Rock'],
        ),
      ];

      final albums = buildAlbumSummaries(songs);
      expect(albums.length, 1);
      final album = albums.first;

      // Rock: 3 tracks, Pop: 1 track, Classic Rock: 1 track
      expect(album.sortedGenres.first, 'Rock');
      expect(album.sortedGenres, containsAllInOrder(['Rock']));
      expect(album.sortedGenres.length, 3);
      expect(album.yearRangeText, '1998 - 2004');
      expect(album.genresText, contains('Rock'));
    });

    test('computes single year when all tracks share same year', () {
      final songs = [
        const SongMetadata(
          path: '/music/pop/01.mp3',
          title: 'Pop 1',
          album: 'Pop Album',
          artist: 'Pop Star',
          year: 2023,
          genres: ['Pop'],
        ),
        const SongMetadata(
          path: '/music/pop/02.mp3',
          title: 'Pop 2',
          album: 'Pop Album',
          artist: 'Pop Star',
          year: 2023,
          genres: ['Pop', 'Dance'],
        ),
      ];

      final albums = buildAlbumSummaries(songs);
      expect(albums.length, 1);
      final album = albums.first;

      expect(album.yearRangeText, '2023');
      expect(album.sortedGenres, ['Pop', 'Dance']);
      expect(album.genresText, 'Pop / Dance');
    });

    test('keeps explicit albumArtist even when more than three track artists exist', () {
      final songs = [
        const SongMetadata(
          path: '/music/comp/01.mp3',
          title: 'Track 1',
          album: 'Compilation',
          artist: 'Singer A',
          albumArtist: 'Host',
          trackNumber: 1,
        ),
        const SongMetadata(
          path: '/music/comp/02.mp3',
          title: 'Track 2',
          album: 'Compilation',
          artist: 'Singer B',
          albumArtist: 'Host',
          trackNumber: 2,
        ),
        const SongMetadata(
          path: '/music/comp/03.mp3',
          title: 'Track 3',
          album: 'Compilation',
          artist: 'Singer C',
          albumArtist: 'Host',
          trackNumber: 3,
        ),
        const SongMetadata(
          path: '/music/comp/04.mp3',
          title: 'Track 4',
          album: 'Compilation',
          artist: 'Singer D',
          albumArtist: 'Host',
          trackNumber: 4,
        ),
      ];

      final albums = buildAlbumSummaries(songs);

      expect(albums, hasLength(1));
      expect(albums.single.artist, 'Host');
    });

    test('uses Various Artists when more than three track artists exist without albumArtist', () {
      final songs = [
        for (var i = 1; i <= 4; i++)
          SongMetadata(
            path: '/music/comp/$i.mp3',
            title: 'Track $i',
            album: 'Compilation',
            artist: 'Singer $i',
            trackNumber: i,
          ),
      ];

      final albums = buildAlbumSummaries(songs);

      expect(albums, hasLength(1));
      expect(albums.single.artist, 'Various Artists');
    });

    test('merges multi-disc subdirectories and resolves album artist across the whole album', () {
      final songs = [
        const SongMetadata(
          path: '/music/Album/CD2/02.flac',
          title: 'Disc 2 Track 2',
          album: 'Album',
          artist: 'Singer A',
          trackNumber: 2,
        ),
        const SongMetadata(
          path: '/music/Album/CD2/01.flac',
          title: 'Disc 2 Track 1',
          album: 'Album',
          artist: 'Singer C',
          trackNumber: 1,
        ),
        const SongMetadata(
          path: '/music/Album/CD1/02.flac',
          title: 'Disc 1 Track 2',
          album: 'Album',
          artist: 'Singer B',
          trackNumber: 2,
        ),
        const SongMetadata(
          path: '/music/Album/CD1/01.flac',
          title: 'Disc 1 Track 1',
          album: 'Album',
          artist: 'Singer A',
          trackNumber: 1,
        ),
      ];

      final albums = buildAlbumSummaries(songs);

      expect(albums, hasLength(1));
      final album = albums.single;
      expect(album.artist, 'Singer A; Singer B; Singer C');
      expect(album.songs.map((s) => s.title).toList(), [
        'Disc 1 Track 1',
        'Disc 1 Track 2',
        'Disc 2 Track 1',
        'Disc 2 Track 2',
      ]);
    });

    test('merges multi-disc subdirectories with differing albumArtist casing into one album', () {
      final songs = [
        const SongMetadata(
          path: '/music/Album/CD2/01.flac',
          title: 'Disc 2',
          album: 'Album',
          artist: 'Singer A',
          albumArtist: 'artist a',
          trackNumber: 1,
        ),
        const SongMetadata(
          path: '/music/Album/CD1/01.flac',
          title: 'Disc 1',
          album: 'Album',
          artist: 'Singer A',
          albumArtist: 'Artist A',
          trackNumber: 1,
        ),
      ];

      final albums = buildAlbumSummaries(songs);

      expect(albums, hasLength(1));
      expect(albums.single.songs, hasLength(2));
      expect(albums.single.artist.toLowerCase(), 'artist a');
    });

    test('album grouping and signature are independent of input order', () {
      const rawSongs = [
        SongMetadata(
          path: '/music/duo/02.mp3',
          title: 'Track 2',
          album: 'Duo Album',
          artist: 'Singer B',
          albumArtist: 'Artist B',
          trackNumber: 2,
        ),
        SongMetadata(
          path: '/music/duo/01.mp3',
          title: 'Track 1',
          album: 'Duo Album',
          artist: 'Singer A',
          albumArtist: 'Artist A',
          trackNumber: 1,
        ),
        SongMetadata(
          path: '/music/duo/03.mp3',
          title: 'Track 3',
          album: 'Duo Album',
          artist: 'Singer C',
          trackNumber: 3,
        ),
      ];

      final forward = buildAlbumSummaries(rawSongs);
      final reversed = buildAlbumSummaries(rawSongs.reversed.toList());

      expect(forward, hasLength(1));
      expect(reversed, hasLength(1));
      expect(forward.single.id, reversed.single.id);
      expect(forward.single.artist, 'Artist A; Artist B');
      expect(reversed.single.artist, 'Artist A; Artist B');
      expect(
        reversed.single.songs.map((s) => s.title).toList(),
        forward.single.songs.map((s) => s.title).toList(),
      );
    });
  });
}
