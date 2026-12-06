import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:vynody/player/audio/playback_session_manager.dart';
import 'package:vynody/player/metadata/metadata_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory supportDirectory;
  final db = MetadataDatabase();

  setUpAll(() async {
    supportDirectory = await Directory.systemTemp.createTemp(
      'ipod_uri_norm_',
    );
    PathProviderPlatform.instance = _TestPathProviderPlatform(
      supportPath: supportDirectory.path,
    );
    await db.ensureOpen();
  });

  tearDownAll(() async {
    try {
      if (await supportDirectory.exists()) {
        await supportDirectory.delete(recursive: true);
      }
    } catch (_) {}
  });

  test('insertOrUpdateSong preserves ipod-library:// double slash URI', () async {
    const uri = 'ipod-library://item/item.m4a?id=1001';
    await db.insertOrUpdateSong(
      SongMetadata(
        path: uri,
        title: 'iOS Track',
        album: 'Test Album',
        artist: 'Test Artist',
        sourceFlags: SongSourceFlags.systemMedia,
      ),
    );

    final loaded = await db.getSongMetadata(uri);
    expect(loaded, isNotNull);
    expect(loaded!.path, uri);
    expect(await PlaybackSessionManager.songExists(loaded.path), isTrue);
  });

  test('v52 repair fixes collapsed ipod-library:/ rows and handles conflicts', () async {
    final driftDb = MetadataDriftDatabase.instance;
    const brokenUri = 'ipod-library:/item/item.m4a?id=2002';
    const fixedUri = 'ipod-library://item/item.m4a?id=2002';

    const conflictBrokenUri = 'ipod-library:/item/item.m4a?id=3003';
    const conflictFixedUri = 'ipod-library://item/item.m4a?id=3003';

    await driftDb.customStatement(
      '''
      INSERT INTO songs (path, title, artist, album, sourceFlags)
      VALUES (?, 'Broken Track', 'Artist', 'Album', ?)
      ''',
      [brokenUri, SongSourceFlags.systemMedia],
    );
    await driftDb.customStatement(
      '''
      INSERT INTO song_ratings (songPath, rating, updatedAtMillis)
      VALUES (?, 5, 1000)
      ''',
      [brokenUri],
    );
    await driftDb.customStatement(
      '''
      INSERT INTO song_play_history (songPath, playedAt)
      VALUES (?, 1000)
      ''',
      [brokenUri],
    );

    // Also test unique-key conflict when fixedUri already exists.
    await driftDb.customStatement(
      '''
      INSERT INTO songs (path, title, artist, album, sourceFlags)
      VALUES (?, 'Existing Fixed', 'Artist', 'Album', ?)
      ''',
      [conflictFixedUri, SongSourceFlags.systemMedia],
    );
    await driftDb.customStatement(
      '''
      INSERT INTO songs (path, title, artist, album, sourceFlags)
      VALUES (?, 'Duplicate Broken', 'Artist', 'Album', ?)
      ''',
      [conflictBrokenUri, SongSourceFlags.systemMedia],
    );

    await driftDb.repairCollapsedIpodLibraryUrisForTest();

    final repairedSong = await db.getSongMetadata(fixedUri);
    expect(repairedSong, isNotNull);
    expect(repairedSong!.path, fixedUri);
    expect(repairedSong.title, 'Broken Track');

    final remainingBroken = await driftDb.customSelect(
      "SELECT path FROM songs WHERE path LIKE 'ipod-library:/%' AND path NOT LIKE 'ipod-library://%'",
    ).get();
    expect(remainingBroken, isEmpty);

    final repairedRating = await driftDb.customSelect(
      'SELECT songPath, rating FROM song_ratings WHERE songPath = ?',
      variables: [Variable.withString(fixedUri)],
    ).get();
    expect(repairedRating, hasLength(1));
    expect(repairedRating.first.data['rating'], 5);

    final repairedHistory = await driftDb.customSelect(
      'SELECT songPath FROM song_play_history WHERE songPath = ?',
      variables: [Variable.withString(fixedUri)],
    ).get();
    expect(repairedHistory, hasLength(1));

    final conflictKept = await db.getSongMetadata(conflictFixedUri);
    expect(conflictKept, isNotNull);
    expect(conflictKept!.title, 'Existing Fixed');
  });
}

class _TestPathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _TestPathProviderPlatform({required this.supportPath});

  final String supportPath;

  @override
  Future<String?> getApplicationSupportPath() async => supportPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => supportPath;

  @override
  Future<String?> getTemporaryPath() async => supportPath;
}
