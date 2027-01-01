import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/utils/artwork_signature.dart';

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

  late Directory supportDir;

  setUp(() async {
    PathProviderPlatform.instance = _TestPathProviderPlatform(
      supportPath: supportDir.path,
    );
    MetadataHelper.debugSupportDirOverride = () async => supportDir;
    MetadataHelper.debugBuildArtworkFilesOverride = null;
  });

  setUpAll(() async {
    supportDir = await Directory.systemTemp.createTemp('artwork_sync_db_test_');
    PathProviderPlatform.instance = _TestPathProviderPlatform(
      supportPath: supportDir.path,
    );
  });

  tearDown(() async {
    MetadataHelper.debugSupportDirOverride = null;
    MetadataHelper.debugBuildArtworkFilesOverride = null;
  });

  tearDownAll(() async {
    try {
      await MetadataDatabase().close();
    } catch (_) {}
    try {
      if (await supportDir.exists()) {
        await supportDir.delete(recursive: true);
      }
    } catch (_) {}
  });

  test('schema 55 -> 56 migration backfills artworkSource and artworkUpdatedAt', () async {
    final dbFile = File(p.join(supportDir.path, 'metadata.db'));
    final rawDb = sqlite.sqlite3.open(dbFile.path);
    rawDb.execute('''
      CREATE TABLE songs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mediaId INTEGER,
        path TEXT NOT NULL UNIQUE,
        title TEXT,
        album TEXT,
        artist TEXT,
        albumArtist TEXT,
        duration INTEGER,
        artworkPath TEXT,
        thumbnailPath TEXT,
        videoCoverPath TEXT,
        artworkWidth INTEGER,
        artworkHeight INTEGER,
        trackNumber INTEGER,
        discNumber INTEGER,
        discTotal INTEGER,
        sourceFlags INTEGER,
        themeColorsBlob BLOB,
        waveformBlob BLOB,
        lastModifiedTime INTEGER,
        metadataTextScanned INTEGER,
        metadataImgScanned INTEGER,
        createdAt INTEGER,
        deletedAt INTEGER,
        genres TEXT,
        isAppModified INTEGER NOT NULL DEFAULT 0,
        hasArtwork INTEGER,
        bitrate INTEGER,
        sampleRate INTEGER,
        channels INTEGER,
        bitDepth INTEGER,
        format TEXT,
        codec TEXT,
        fileRating INTEGER,
        year INTEGER,
        trackLufs REAL,
        trackPeak REAL,
        albumLufs REAL,
        albumPeak REAL,
        loudnessSource INTEGER,
        loudnessAnalyzedAt INTEGER,
        lastSeenRootScanSessionId INTEGER
      );
    ''');
    rawDb.execute('''
      INSERT INTO songs (path, title, album, artist, artworkPath, videoCoverPath, metadataImgScanned)
      VALUES
        ('/m/auto.flac', 'Auto', 'A', 'Ar', NULL, NULL, 100),
        ('/m/custom.flac', 'Custom', 'A', 'Ar', '/art/custom.webp', NULL, 200),
        ('/m/video.flac', 'Video', 'A', 'Ar', '/art/frame.webp', '/vid/cover.mp4', 300);
    ''');
    rawDb.execute('PRAGMA user_version = 55;');
    rawDb.dispose();

    final db = MetadataDatabase();
    final all = await db.getAllSongMetadata();
    final auto = all.singleWhere((s) => s.title == 'Auto');
    final custom = all.singleWhere((s) => s.title == 'Custom');
    final video = all.singleWhere((s) => s.title == 'Video');

    expect(auto.artworkSource, ArtworkSource.auto);
    expect(auto.artworkUpdatedAt, isNull);
    expect(custom.artworkSource, ArtworkSource.userCustom);
    expect(custom.artworkUpdatedAt, 200);
    expect(video.artworkSource, ArtworkSource.videoFirstFrame);
    expect(video.artworkUpdatedAt, 300);
  });

  test('updateSongArtworkFields preserves title, isAppModified, and lastModifiedTime', () async {
    final db = MetadataDatabase();
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: '/m/song.flac',
        title: 'Keep Me',
        album: 'Album',
        artist: 'Artist',
        isAppModified: true,
        lastModifiedTime: 123456,
        artworkSource: ArtworkSource.auto,
      ),
    );

    final updated = await db.updateSongArtworkFields(
      path: '/m/song.flac',
      artworkPath: '/art/0123456789abcdef0123456789abcdef.webp',
      thumbnailPath: '/thumb/0123456789abcdef0123456789abcdef_thumb.jpg',
      artworkWidth: 1000,
      artworkHeight: 1000,
      themeColorsBlob: Uint8List.fromList([1, 2, 3]),
      hasArtwork: true,
      artworkSource: ArtworkSource.userCustom,
      artworkUpdatedAt: 999999,
    );

    expect(updated, isNotNull);
    expect(updated!.title, 'Keep Me');
    expect(updated.isAppModified, isTrue);
    expect(updated.lastModifiedTime, 123456);
    expect(updated.artworkSource, ArtworkSource.userCustom);
    expect(updated.artworkUpdatedAt, 999999);
    expect(updated.artworkWidth, 1000);
  });

  test('deleteArtworkFileIfUnreferenced protects shared MD5 files', () async {
    final sharedFile = File(p.join(supportDir.path, 'shared.webp'));
    await sharedFile.writeAsBytes([1, 2, 3, 4]);

    final db = MetadataDatabase();
    await db.insertOrUpdateSong(
      SongMetadata(
        path: '/m/a.flac',
        title: 'A',
        album: 'Alb',
        artist: 'Art',
        artworkPath: sharedFile.path,
      ),
    );
    await db.insertOrUpdateSong(
      SongMetadata(
        path: '/m/b.flac',
        title: 'B',
        album: 'Alb',
        artist: 'Art',
        artworkPath: sharedFile.path,
      ),
    );

    // 另一首歌仍在引用时不得删除。
    await MetadataHelper.deleteArtworkFileIfUnreferenced(
      sharedFile.path,
      excludingSongPath: '/m/a.flac',
    );
    expect(sharedFile.existsSync(), isTrue);

    // 改为不再被其他曲目引用后可以安全删除。
    await db.updateSongArtworkFields(
      path: '/m/b.flac',
      artworkPath: null,
      artworkSource: ArtworkSource.auto,
    );
    await MetadataHelper.deleteArtworkFileIfUnreferenced(
      sharedFile.path,
      excludingSongPath: '/m/a.flac',
    );
    expect(sharedFile.existsSync(), isFalse);
  });

  test('upsertArtworkPaletteWithTimestamp preserves explicit timestamp', () async {
    final db = MetadataDatabase();
    const hash = '11111111111111111111111111111111';
    final blob = Uint8List.fromList('{"meshActive":"ai"}'.codeUnits);

    await db.upsertArtworkPaletteWithTimestamp(hash, blob, 42000);
    final records = await db.getAllArtworkPaletteRecords();
    expect(records.length, 1);
    expect(records.single.artworkHash, hash);
    expect(records.single.updatedAtMillis, 42000);
    expect(records.single.profileBlob, blob);
  });

  test('saveArtworkWithExpectedHash stores pre-encoded webp under expected hash with clean cache row', () async {
    const expectedHash = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
    final preEncodedWebp = Uint8List.fromList([0x52, 0x49, 0x46, 0x46, 9, 9, 9]);
    final blobMd5 = artworkBytesMd5(preEncodedWebp);
    expect(blobMd5, isNot(expectedHash));

    MetadataHelper.debugBuildArtworkFilesOverride = ({
      required String songPath,
      required Uint8List data,
      required String supportDirPath,
      required bool saveLarge,
      required int thumbnailSize,
    }) async {
      // 确保未触发二次大图编码。
      expect(saveLarge, isFalse);
      final thumbDir = Directory(p.join(supportDirPath, 'thumbnails'));
      await thumbDir.create(recursive: true);
      final tempThumb = File(p.join(thumbDir.path, '${blobMd5}_thumb.jpg'));
      await tempThumb.writeAsBytes([0xFF, 0xD8, 0xFF, 1]);
      return {
        'artworkPath': null,
        'thumbnailPath': tempThumb.path,
        'width': 800,
        'height': 800,
        'themeColorsBlob': Uint8List.fromList([7, 8, 9]),
      };
    };

    final info = await MetadataHelper.saveArtworkWithExpectedHash(
      '/m/song.flac',
      preEncodedWebp,
      expectedHash,
      isPreEncodedWebp: true,
    );

    expect(info, isNotNull);
    final savedArtPath = info!['artworkPath'] as String;
    final savedThumbPath = info['thumbnailPath'] as String;
    expect(extractArtworkHashFromPath(savedArtPath), expectedHash);
    expect(extractArtworkHashFromPath(savedThumbPath), expectedHash);
    expect(await File(savedArtPath).readAsBytes(), preEncodedWebp);
    expect(File(savedThumbPath).existsSync(), isTrue);

    final db = MetadataDatabase();
    final expectedCache = await db.getArtworkCache(expectedHash);
    final dirtyCache = await db.getArtworkCache(blobMd5);
    expect(expectedCache, isNotNull);
    expect(expectedCache!.artworkPath, savedArtPath);
    expect(expectedCache.thumbnailPath, savedThumbPath);
    expect(dirtyCache, isNull);
  });
}
