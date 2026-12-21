import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/library/artist_names.dart';

MusicFile _song({
  required String path,
  String? artist,
  String? albumArtist,
  String? album,
}) {
  return MusicFile(
    path: path,
    name: path.split('/').last,
    artist: artist,
    albumArtist: albumArtist,
    album: album,
  );
}

void main() {
  group('splitArtistNames', () {
    test('splits only on semicolons (half/full width) and trims segments', () {
      expect(splitArtistNames('A; B；C'), ['A', 'B', 'C']);
      expect(splitArtistNames('  aaa, bbb ;   ; ccc  '), ['aaa, bbb', 'ccc']);
    });

    test('splits on feat. regardless of case and spacing', () {
      expect(splitArtistNames('Ed Sheeran feat. Beyonce'), [
        'Ed Sheeran',
        'Beyonce',
      ]);
      expect(splitArtistNames('A FEAT.B'), ['A', 'B']);
      expect(splitArtistNames('A feat. B feat. C'), ['A', 'B', 'C']);
    });

    test('handles parenthesized feat. without leaving brackets behind', () {
      expect(splitArtistNames('A (feat. B)'), ['A', 'B']);
      expect(splitArtistNames('A [feat. B]'), ['A', 'B']);
      expect(splitArtistNames('A（feat. B）'), ['A', 'B']);
    });

    test('keeps other separators and band names intact', () {
      expect(
        splitArtistNames('Crosby, Stills, Nash & Young'),
        ['Crosby, Stills, Nash & Young'],
      );
      expect(splitArtistNames('Artist A / Artist B'), ['Artist A / Artist B']);
      expect(splitArtistNames('Artist A & Artist B'), ['Artist A & Artist B']);
      expect(splitArtistNames('Artist A, Artist B'), ['Artist A, Artist B']);
    });

    test('returns empty list for blank input', () {
      expect(splitArtistNames(null), isEmpty);
      expect(splitArtistNames('   '), isEmpty);
    });
  });

  group('resolveAlbumArtistName', () {
    test('prefers declared album artist as-is', () {
      final songs = [
        _song(path: '/a/1.mp3', artist: 'A', albumArtist: 'Michael Jackson'),
        _song(path: '/a/2.mp3', artist: 'B', albumArtist: 'Michael Jackson'),
      ];
      expect(resolveAlbumArtistName(songs), 'Michael Jackson');
    });

    test('joins multiple declared album artists when no more than three', () {
      final songs = [
        _song(path: '/a/1.mp3', artist: 'A', albumArtist: 'Artist A'),
        _song(path: '/a/2.mp3', artist: 'B', albumArtist: 'Artist B'),
      ];
      expect(resolveAlbumArtistName(songs), 'Artist A; Artist B');
    });

    test('uses Various Artists when more than three declared album artists', () {
      final songs = [
        _song(path: '/a/1.mp3', artist: 'A', albumArtist: 'AA'),
        _song(path: '/a/2.mp3', artist: 'B', albumArtist: 'BB'),
        _song(path: '/a/3.mp3', artist: 'C', albumArtist: 'CC'),
        _song(path: '/a/4.mp3', artist: 'D', albumArtist: 'DD'),
      ];
      expect(resolveAlbumArtistName(songs), variousArtistsAlbumLabel);
    });

    test('joins deduplicated track artists in first-appearance order when <= 3', () {
      final songs = [
        _song(path: '/a/1.mp3', artist: 'Artist A'),
        _song(path: '/a/2.mp3', artist: 'Artist A feat. Artist B'),
        _song(path: '/a/3.mp3', artist: 'Artist C; Artist A'),
      ];
      expect(resolveAlbumArtistName(songs), 'Artist A; Artist B; Artist C');
    });

    test('uses Various Artists when more than three distinct track artists', () {
      final songs = [
        _song(path: '/a/1.mp3', artist: 'A'),
        _song(path: '/a/2.mp3', artist: 'B'),
        _song(path: '/a/3.mp3', artist: 'C'),
        _song(path: '/a/4.mp3', artist: 'D'),
      ];
      expect(resolveAlbumArtistName(songs), variousArtistsAlbumLabel);
    });

    test('returns null when only unknown placeholders are present', () {
      final songs = [
        _song(path: '/a/1.mp3', artist: 'Unknown Artist'),
        _song(path: '/a/2.mp3'),
      ];
      expect(resolveAlbumArtistName(songs), isNull);
    });
  });
}
