import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/library/album_library.dart';
import 'package:vynody/player/metadata/metadata_database.dart';

void main() {
  group('buildAlbumSummaries multi-disc sorting', () {
    test('sorts by explicit discNumber before trackNumber', () {
      const songs = [
        SongMetadata(
          path: '/music/album/01_b.flac',
          title: 'Track 2-1',
          album: 'Double Album',
          artist: 'Artist A',
          albumArtist: 'Artist A',
          trackNumber: 1,
          discNumber: 2,
          discTotal: 2,
        ),
        SongMetadata(
          path: '/music/album/01_a.flac',
          title: 'Track 1-1',
          album: 'Double Album',
          artist: 'Artist A',
          albumArtist: 'Artist A',
          trackNumber: 1,
          discNumber: 1,
          discTotal: 2,
        ),
        SongMetadata(
          path: '/music/album/02_a.flac',
          title: 'Track 1-2',
          album: 'Double Album',
          artist: 'Artist A',
          albumArtist: 'Artist A',
          trackNumber: 2,
          discNumber: 1,
          discTotal: 2,
        ),
        SongMetadata(
          path: '/music/album/02_b.flac',
          title: 'Track 2-2',
          album: 'Double Album',
          artist: 'Artist A',
          albumArtist: 'Artist A',
          trackNumber: 2,
          discNumber: 2,
          discTotal: 2,
        ),
      ];

      final albums = buildAlbumSummaries(songs);
      expect(albums, hasLength(1));
      expect(
        albums.single.songs.map((s) => s.title).toList(),
        ['Track 1-1', 'Track 1-2', 'Track 2-1', 'Track 2-2'],
      );
    });

    test('falls back to disc number parsed from path when tag is missing', () {
      const songs = [
        SongMetadata(
          path: 'webdav://srv/music/CD2-01.flac',
          title: 'CD2-01',
          album: '鸣谢你而不想说后悔',
          artist: '陈慧琳',
          albumArtist: '陈慧琳',
          trackNumber: 1,
        ),
        SongMetadata(
          path: 'webdav://srv/music/CD1-01.flac',
          title: 'CD1-01',
          album: '鸣谢你而不想说后悔',
          artist: '陈慧琳',
          albumArtist: '陈慧琳',
          trackNumber: 1,
        ),
        SongMetadata(
          path: 'webdav://srv/music/CD2-02.flac',
          title: 'CD2-02',
          album: '鸣谢你而不想说后悔',
          artist: '陈慧琳',
          albumArtist: '陈慧琳',
          trackNumber: 2,
        ),
        SongMetadata(
          path: 'webdav://srv/music/CD1-02.flac',
          title: 'CD1-02',
          album: '鸣谢你而不想说后悔',
          artist: '陈慧琳',
          albumArtist: '陈慧琳',
          trackNumber: 2,
        ),
      ];

      final albums = buildAlbumSummaries(songs);
      expect(albums, hasLength(1));
      expect(
        albums.single.songs.map((s) => s.title).toList(),
        ['CD1-01', 'CD1-02', 'CD2-01', 'CD2-02'],
      );
    });
  });
}
