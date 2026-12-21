import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/metadata/disc_number_utils.dart';

void main() {
  group('parseDiscTag', () {
    test('parses disc number and total from slash notation', () {
      expect(parseDiscTag('1/2'), (1, 2));
      expect(parseDiscTag(' 2 / 3 '), (2, 3));
    });

    test('parses separate disc number and total tags', () {
      expect(parseDiscTag('2', rawDiscTotal: '4'), (2, 4));
      expect(parseDiscTag('1'), (1, null));
    });

    test('ignores invalid or non-positive values', () {
      expect(parseDiscTag('0/2'), (null, 2));
      expect(parseDiscTag('abc', rawDiscTotal: '-1'), (null, null));
      expect(parseDiscTag(null), (null, null));
    });
  });

  group('parseDiscNumberFromPath', () {
    test('parses disc number from file name', () {
      expect(parseDiscNumberFromPath('/music/CD1-01 Track.flac'), 1);
      expect(parseDiscNumberFromPath('/music/CD2-01 Track.flac'), 2);
      expect(parseDiscNumberFromPath('/music/01_disc 2_song.mp3'), 2);
      expect(parseDiscNumberFromPath('/music/song (Disk 3).flac'), 3);
    });

    test('parses disc number from parent folder name', () {
      expect(parseDiscNumberFromPath('/music/Album/CD1/01.flac'), 1);
      expect(parseDiscNumberFromPath('/music/Album/Disc 2/01.flac'), 2);
      expect(parseDiscNumberFromPath('/music/Album (CD 2)/03.mp3'), 2);
    });

    test('returns null when no disc indicator exists', () {
      expect(parseDiscNumberFromPath('/music/Album/01 Track.flac'), isNull);
      expect(parseDiscNumberFromPath('/music/ABCD12/01 Track.flac'), isNull);
      expect(parseDiscNumberFromPath(''), isNull);
    });
  });
}
