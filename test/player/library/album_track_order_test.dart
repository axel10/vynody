import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/library/album_track_order.dart';

MusicFile _song({
  required String path,
  String? title,
  int? trackNumber,
  int? discNumber,
  int? discTotal,
}) {
  return MusicFile(
    path: path,
    name: path.split('/').last,
    title: title,
    trackNumber: trackNumber,
    discNumber: discNumber,
    discTotal: discTotal,
  );
}

void main() {
  group('effectiveDiscNumber', () {
    test('prefers explicit discNumber tag', () {
      final song = _song(
        path: '/music/CD1/01.flac',
        discNumber: 3,
      );
      expect(effectiveDiscNumber(song), 3);
    });

    test('falls back to path disc marker', () {
      expect(
        effectiveDiscNumber(_song(path: '/music/CD2/01.flac')),
        2,
      );
      expect(
        effectiveDiscNumber(_song(path: '/music/Disc 4 - Encore/03.mp3')),
        4,
      );
    });

    test('defaults to disc 1 when neither tag nor path provides one', () {
      expect(effectiveDiscNumber(_song(path: '/music/album/01.flac')), 1);
    });
  });

  group('compareAlbumTracks', () {
    test('orders by disc number, then track number, title and path', () {
      final shuffled = [
        _song(path: '/a/02.mp3', title: 'D2T2', discNumber: 2, trackNumber: 2),
        _song(path: '/a/02.mp3', title: 'D1T2', discNumber: 1, trackNumber: 2),
        _song(path: '/a/01.mp3', title: 'D2T1', discNumber: 2, trackNumber: 1),
        _song(path: '/a/01.mp3', title: 'D1T1', discNumber: 1, trackNumber: 1),
      ];

      final ordered = sortAlbumTracks(shuffled);

      expect(ordered.map((s) => s.title), ['D1T1', 'D1T2', 'D2T1', 'D2T2']);
    });

    test('places songs without trackNumber after numbered ones', () {
      final songs = [
        _song(path: '/a/no-track.mp3', title: 'No Track', discNumber: 1),
        _song(path: '/a/02.mp3', title: 'Track 2', discNumber: 1, trackNumber: 2),
        _song(path: '/a/01.mp3', title: 'Track 1', discNumber: 1, trackNumber: 1),
      ];

      expect(
        sortAlbumTracks(songs).map((s) => s.title),
        ['Track 1', 'Track 2', 'No Track'],
      );
    });

    test('breaks equal track numbers by title then path', () {
      final songs = [
        _song(path: '/a/b.mp3', title: 'Beta', trackNumber: 1),
        _song(path: '/a/a.mp3', title: 'Alpha', trackNumber: 1),
        _song(path: '/a/c.mp3', title: 'Beta', trackNumber: 1),
      ];

      expect(
        sortAlbumTracks(songs).map((s) => s.path),
        ['/a/a.mp3', '/a/b.mp3', '/a/c.mp3'],
      );
    });
  });

  group('buildAlbumDiscSections', () {
    test('groups by effective disc ascending even if input is out of order', () {
      final songs = [
        _song(
          path: '/a/01.mp3',
          discNumber: 2,
          trackNumber: 1,
          discTotal: 2,
        ),
        _song(
          path: '/a/01.mp3',
          discNumber: 1,
          trackNumber: 1,
          discTotal: 2,
        ),
        _song(
          path: '/a/02.mp3',
          discNumber: 2,
          trackNumber: 2,
          discTotal: 2,
        ),
        _song(
          path: '/a/02.mp3',
          discNumber: 1,
          trackNumber: 2,
          discTotal: 2,
        ),
      ];

      final sections = buildAlbumDiscSections(songs);

      expect(sections.map((s) => s.discNumber), [1, 2]);
      expect(sections[0].indices, [1, 3]);
      expect(sections[1].indices, [0, 2]);
      expect(sections[0].discTotal, 2);
      expect(sections[1].discTotal, 2);
    });

    test('returns single section for single-disc albums', () {
      final songs = sortAlbumTracks([
        _song(path: '/a/02.mp3', trackNumber: 2),
        _song(path: '/a/01.mp3', trackNumber: 1),
      ]);

      final sections = buildAlbumDiscSections(songs);

      expect(sections, hasLength(1));
      expect(sections.single.discNumber, 1);
      expect(sections.single.indices, [0, 1]);
      expect(sections.single.discTotal, isNull);
    });

    test('computes disc-local 1-based track positions', () {
      final sections = buildAlbumDiscSections([
        _song(path: '/a/d1t1.mp3', discNumber: 1, trackNumber: 1),
        _song(path: '/a/d1t2.mp3', discNumber: 1, trackNumber: 2),
        _song(path: '/a/d2t1.mp3', discNumber: 2, trackNumber: 1),
      ]);

      final positions = buildDiscLocalTrackNumbers(sections);

      expect(positions, {0: 1, 1: 2, 2: 1});
    });
  });
}
