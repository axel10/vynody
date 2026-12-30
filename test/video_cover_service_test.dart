import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:vynody/player/metadata/video_cover_service.dart';

void main() {
  group('VideoCoverService', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('vynody_video_cover_test_');
      VideoCoverService.debugStorageDirOverride = () async => tempDir;
    });

    tearDown(() async {
      VideoCoverService.debugStorageDirOverride = null;
      VideoCoverService.debugExtractFirstFrameOverride = null;
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('isVideoCoverPath matches supported mp4 extension case-insensitively', () {
      expect(VideoCoverService.isVideoCoverPath('cover.mp4'), isTrue);
      expect(VideoCoverService.isVideoCoverPath('/a/b/HUMAN.MP4'), isTrue);
      expect(VideoCoverService.isVideoCoverPath('cover.jpg'), isFalse);
      expect(VideoCoverService.isVideoCoverPath(''), isFalse);
      expect(VideoCoverService.isVideoCoverPath(null), isFalse);
    });

    test('stageVideoCover copies into video_covers and deduplicates by content', () async {
      final srcA = File(p.join(tempDir.path, 'a.mp4'));
      final srcB = File(p.join(tempDir.path, 'b.mp4'));
      final payload = List<int>.generate(64, (i) => i);
      await srcA.writeAsBytes(payload);
      await srcB.writeAsBytes(payload);

      final stagedA = await VideoCoverService.stageVideoCover(srcA.path);
      final stagedB = await VideoCoverService.stageVideoCover(srcB.path);

      expect(stagedA, equals(stagedB));
      expect(p.isWithin(p.join(tempDir.path, 'video_covers'), stagedA), isTrue);
      expect(await File(stagedA).exists(), isTrue);
      expect(await File(stagedA).readAsBytes(), equals(payload));

      // Re-staging an already managed path returns the same path without copying.
      final stagedAgain = await VideoCoverService.stageVideoCover(stagedA);
      expect(stagedAgain, equals(stagedA));

      // Only one file should exist in video_covers with no leftover temp files.
      final entries = await Directory(p.join(tempDir.path, 'video_covers')).list().toList();
      expect(entries.length, equals(1));
      expect(entries.single.path, equals(stagedA));
    });

    test('stageVideoCover throws for empty file and cleans up temp file', () async {
      final empty = File(p.join(tempDir.path, 'empty.mp4'));
      await empty.writeAsBytes(const []);

      await expectLater(
        () => VideoCoverService.stageVideoCover(empty.path),
        throwsA(isA<StateError>()),
      );

      final entries = await Directory(p.join(tempDir.path, 'video_covers')).list().toList();
      expect(entries, isEmpty);
    });

    test('stageVideoCover streams multi-chunk payload accurately', () async {
      final large = File(p.join(tempDir.path, 'large.mp4'));
      final payload = List<int>.generate(256 * 1024 + 137, (i) => i % 251);
      await large.writeAsBytes(payload);

      final staged = await VideoCoverService.stageVideoCover(large.path);
      expect(await File(staged).readAsBytes(), equals(payload));

      final entries = await Directory(p.join(tempDir.path, 'video_covers')).list().toList();
      expect(entries.length, equals(1));
    });
  });
}
