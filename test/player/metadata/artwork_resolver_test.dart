import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:vynody/player/metadata/artwork_resolver.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';

class _TestPathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _TestPathProviderPlatform({required this.supportPath});

  final String supportPath;

  @override
  Future<String?> getApplicationSupportPath() async => supportPath;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late Directory supportDir;
  late PathProviderPlatform previousPathProvider;

  setUpAll(() async {
    supportDir = await Directory.systemTemp.createTemp(
      'artwork_resolver_support_',
    );
    previousPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _TestPathProviderPlatform(
      supportPath: supportDir.path,
    );
    await MetadataDatabase().ensureOpen();
  });

  tearDownAll(() async {
    PathProviderPlatform.instance = previousPathProvider;
    try {
      await supportDir.delete(recursive: true);
    } catch (_) {}
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('artwork_resolver_test_');
  });

  tearDown(() async {
    MetadataHelper.debugDecodeEmbeddedArtworkOverride = null;
    ArtworkResolver.debugResolveForThumbnailOverride = null;
    ArtworkResolver.debugResolveForCarouselOverride = null;
    try {
      await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  test(
    'transient embedded artwork decode error does not poison negative cache and allows retry',
    () async {
      final songFile = File(p.join(tempDir.path, '03 snooze.m4a'))
        ..writeAsBytesSync(const <int>[0, 1, 2, 3]);
      final thumbFile = File(p.join(supportDir.path, 'snooze_thumb.jpg'))
        ..writeAsBytesSync(const <int>[0xFF, 0xD8, 0xFF, 0xD9]);
      addTearDown(() => ArtworkResolver.invalidateCacheForPath(songFile.path));

      var attempt = 0;
      MetadataHelper.debugDecodeEmbeddedArtworkOverride = (_) async {
        attempt++;
        return (bytes: null, hadError: true);
      };

      final firstResult = await ArtworkResolver.resolveForThumbnail(
        path: songFile.path,
      );
      expect(firstResult, isNull);
      expect(attempt, equals(1));
      expect(ArtworkResolver.isNegativeCached(songFile.path), isFalse);

      // Simulate DB thumbnail getting populated after transient failure;
      // because negative cache was not poisoned, the next call retries and succeeds.
      await MetadataDatabase().insertOrUpdateSong(
        SongMetadata(
          path: songFile.path,
          title: 'Bitter Majesty',
          artist: 'Artist',
          album: 'Album',
          thumbnailPath: thumbFile.path,
        ),
      );

      final secondResult = await ArtworkResolver.resolveForThumbnail(
        path: songFile.path,
      );
      expect(secondResult, equals(thumbFile.path));
    },
  );

  test(
    'genuine missing artwork is negative cached and cleared by recordCachedThumbnail',
    () async {
      final songFile = File(p.join(tempDir.path, 'no_cover.mp3'))
        ..writeAsBytesSync(const <int>[0, 1, 2, 3]);
      final thumbFile = File(p.join(supportDir.path, 'later_thumb.jpg'))
        ..writeAsBytesSync(const <int>[0xFF, 0xD8, 0xFF, 0xD9]);
      addTearDown(() => ArtworkResolver.invalidateCacheForPath(songFile.path));

      var decodeCalls = 0;
      MetadataHelper.debugDecodeEmbeddedArtworkOverride = (_) async {
        decodeCalls++;
        return (bytes: null, hadError: false);
      };

      final firstResult = await ArtworkResolver.resolveForThumbnail(
        path: songFile.path,
      );
      expect(firstResult, isNull);
      expect(decodeCalls, equals(1));
      expect(ArtworkResolver.isNegativeCached(songFile.path), isTrue);

      // Second call hits negative cache without invoking decoder again.
      final cachedNull = await ArtworkResolver.resolveForThumbnail(
        path: songFile.path,
      );
      expect(cachedNull, isNull);
      expect(decodeCalls, equals(1));

      ArtworkResolver.recordCachedThumbnail(songFile.path, thumbFile.path);
      expect(ArtworkResolver.isNegativeCached(songFile.path), isFalse);

      final recovered = await ArtworkResolver.resolveForThumbnail(
        path: songFile.path,
      );
      expect(recovered, equals(thumbFile.path));
    },
  );

  test(
    'concurrent decodeEmbeddedArtwork calls for the same path share one in-flight task',
    () async {
      final songFile = File(p.join(tempDir.path, 'concurrent.m4a'))
        ..writeAsBytesSync(const <int>[0, 1, 2, 3]);

      var callCount = 0;
      final gate = Completer<({Uint8List? bytes, bool hadError})>();
      MetadataHelper.debugDecodeEmbeddedArtworkOverride = (_) {
        callCount++;
        return gate.future;
      };

      final f1 = MetadataHelper.decodeEmbeddedArtwork(songFile.path);
      final f2 = MetadataHelper.decodeEmbeddedArtwork(songFile.path);
      final f3 = MetadataHelper.decodeEmbeddedArtwork(songFile.path);

      expect(callCount, equals(1));

      final expected = Uint8List.fromList(<int>[10, 20, 30, 40]);
      gate.complete((bytes: expected, hadError: false));

      final results = await Future.wait([f1, f2, f3]);
      expect(results, everyElement(equals(expected)));
      expect(callCount, equals(1));
    },
  );

  test(
    'clearing artwork aborts and keeps local files intact when writeToFile is false',
    () async {
      final songFile = File(p.join(tempDir.path, 'clear_abort.mp3'))
        ..writeAsBytesSync(const <int>[0, 1, 2, 3]);
      final artFile = File(p.join(supportDir.path, 'clear_abort_art.jpg'))
        ..writeAsBytesSync(const <int>[0xFF, 0xD8, 0xFF, 0xD9]);
      final thumbFile = File(p.join(supportDir.path, 'clear_abort_thumb.jpg'))
        ..writeAsBytesSync(const <int>[0xFF, 0xD8, 0xFF, 0xD9]);
      addTearDown(() => ArtworkResolver.invalidateCacheForPath(songFile.path));

      final existing = SongMetadata(
        path: songFile.path,
        title: 'Old Title',
        artist: 'Old Artist',
        album: 'Old Album',
        artworkPath: artFile.path,
        thumbnailPath: thumbFile.path,
      );
      await MetadataDatabase().insertOrUpdateSong(existing);
      ArtworkResolver.recordCachedThumbnail(songFile.path, thumbFile.path);

      final result = await MetadataHelper.saveSelectedSongMetadata(
        filePath: songFile.path,
        title: 'New Title',
        artist: 'Old Artist',
        album: 'Old Album',
        artworkBytes: Uint8List(0),
        writeToFile: false,
        fallbackToAppOnWriteFailure: true,
      );

      expect(result, isNull);
      expect(artFile.existsSync(), isTrue);
      expect(thumbFile.existsSync(), isTrue);
      expect(
        ArtworkResolver.peekCachedThumbnail(
          path: songFile.path,
          thumbnailPath: thumbFile.path,
        ),
        equals(thumbFile.path),
      );
      final after = await MetadataDatabase().getSongMetadata(songFile.path);
      expect(after?.title, equals('Old Title'));
      expect(after?.artworkPath, equals(artFile.path));
      expect(after?.thumbnailPath, equals(thumbFile.path));
    },
  );
}
