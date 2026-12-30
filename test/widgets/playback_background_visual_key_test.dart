import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/pages/playback_page.dart';

void main() {
  group('resolvePlaybackBackgroundVisualKey', () {
    test('returns identical key for distinct Uint8List instances with identical bytes', () {
      final bytesA = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]);
      final bytesB = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]);

      final keyA = resolvePlaybackBackgroundVisualKey(cachedBytes: bytesA);
      final keyB = resolvePlaybackBackgroundVisualKey(cachedBytes: bytesB);

      expect(keyA, equals(keyB));
      expect(keyA, startsWith('b'));
    });

    test('returns different keys for different cover bytes', () {
      final bytesA = Uint8List.fromList([1, 2, 3, 4]);
      final bytesB = Uint8List.fromList([9, 8, 7, 6]);

      expect(
        resolvePlaybackBackgroundVisualKey(cachedBytes: bytesA),
        isNot(equals(resolvePlaybackBackgroundVisualKey(cachedBytes: bytesB))),
      );
    });

    test('uses static cover signature even when videoCoverPath differs', () {
      final bytesA = Uint8List.fromList([10, 20, 30, 40]);
      final bytesB = Uint8List.fromList([10, 20, 30, 40]);

      final keyWithVideo = resolvePlaybackBackgroundVisualKey(
        cachedBytes: bytesA,
        videoCoverPath: '/covers/a.mp4',
      );
      final keyWithoutVideo = resolvePlaybackBackgroundVisualKey(
        cachedBytes: bytesB,
        videoCoverPath: null,
      );

      expect(keyWithVideo, equals(keyWithoutVideo));
    });

    test('uses videoCoverPath when no static cover is available', () {
      final keyA = resolvePlaybackBackgroundVisualKey(
        videoCoverPath: '/covers/loop.mp4',
      );
      final keyB = resolvePlaybackBackgroundVisualKey(
        videoCoverPath: '/covers/loop.mp4',
      );
      final keyC = resolvePlaybackBackgroundVisualKey(
        videoCoverPath: '/covers/other.mp4',
      );

      expect(keyA, equals('v:/covers/loop.mp4'));
      expect(keyA, equals(keyB));
      expect(keyA, isNot(equals(keyC)));
    });

    test('returns no_cover when neither static nor video cover exists', () {
      expect(resolvePlaybackBackgroundVisualKey(), equals('no_cover'));
      expect(
        resolvePlaybackBackgroundVisualKey(
          cachedBytes: Uint8List(0),
          artworkPath: '',
          videoCoverPath: '',
        ),
        equals('no_cover'),
      );
    });

    test('uses file signature for existing local artwork files', () {
      final tempDir = Directory.systemTemp.createTempSync('vynody_visual_key_');
      try {
        final file = File('${tempDir.path}/cover.jpg')
          ..writeAsBytesSync([1, 2, 3, 4, 5]);
        final keyA = resolvePlaybackBackgroundVisualKey(artworkPath: file.path);
        final keyB = resolvePlaybackBackgroundVisualKey(artworkPath: file.path);

        expect(keyA, startsWith('f'));
        expect(keyA, equals(keyB));
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });
  });
}
