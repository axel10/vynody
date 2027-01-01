import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/sharing/lan_sync_protocol.dart';
import 'package:vynody/player/sharing/lyrics_import_conflict.dart';
import 'package:vynody/player/sharing/lyrics_package_importer.dart';
import 'package:vynody/player/sharing/metadata_sync_collector.dart';
import 'package:vynody/player/sharing/metadata_sync_importer.dart';
import 'package:vynody/player/sharing/metadata_sync_models.dart';
import 'package:vynody/player/sharing/metadata_sync_session_store.dart';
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
  late Directory videoCoversDir;
  late MetadataDatabase db;
  late MetadataSyncSessionStore store;

  setUpAll(() async {
    supportDir = await Directory.systemTemp.createTemp('meta_sync_ci_test_');
    videoCoversDir = Directory(p.join(supportDir.path, 'video_covers'));
    await videoCoversDir.create(recursive: true);
    PathProviderPlatform.instance = _TestPathProviderPlatform(
      supportPath: supportDir.path,
    );
    db = MetadataDatabase();
    await db.ensureOpen();
  });

  setUp(() async {
    PathProviderPlatform.instance = _TestPathProviderPlatform(
      supportPath: supportDir.path,
    );
    MetadataHelper.debugSupportDirOverride = () async => supportDir;
    MetadataHelper.debugBuildArtworkFilesOverride = ({
      required String songPath,
      required Uint8List data,
      required String supportDirPath,
      required bool saveLarge,
      required int thumbnailSize,
    }) async {
      final md5Hex = artworkBytesMd5(data);
      final thumbDir = Directory(p.join(supportDirPath, 'thumbnails'));
      await thumbDir.create(recursive: true);
      final thumbFile = File(p.join(thumbDir.path, '${md5Hex}_thumb.jpg'));
      await thumbFile.writeAsBytes([0xFF, 0xD8, 0xFF, 1]);
      return {
        'artworkPath': null,
        'thumbnailPath': thumbFile.path,
        'width': 600,
        'height': 600,
        'themeColorsBlob': Uint8List.fromList([1, 2, 3]),
      };
    };
    await MetadataDriftDatabase.instance.customStatement('DELETE FROM songs');
    await MetadataDriftDatabase.instance.customStatement('DELETE FROM artwork_palettes');
    await MetadataDriftDatabase.instance.customStatement('DELETE FROM lyrics_cache');
    await MetadataDriftDatabase.instance.customStatement('DELETE FROM artwork_cache');
    store = MetadataSyncSessionStore(
      tempRootProvider: () async =>
          Directory(p.join(supportDir.path, 'sync_tmp')),
    );
  });

  tearDown(() async {
    MetadataHelper.debugSupportDirOverride = null;
    MetadataHelper.debugBuildArtworkFilesOverride = null;
    await store.clearAll();
  });

  tearDownAll(() async {
    try {
      await db.close();
    } catch (_) {}
    if (await supportDir.exists()) {
      await supportDir.delete(recursive: true);
    }
  });

  test('collector includes only custom/completion covers and uses raw fallback when artworkPath is null', () async {
    const hashA = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
    final webpFile = File(p.join(supportDir.path, '$hashA.webp'));
    await webpFile.writeAsBytes([10, 20, 30, 40]);
    final thumbOnly = File(p.join(supportDir.path, '${hashA}_thumb.jpg'));
    await thumbOnly.writeAsBytes([1, 2]);
    final embeddedRaw = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 5, 6, 7]);

    await db.insertOrUpdateSong(
      SongMetadata(
        path: '/m/auto.flac',
        title: 'Auto',
        album: 'Al',
        artist: 'Ar',
        thumbnailPath: thumbOnly.path,
        artworkSource: ArtworkSource.auto,
      ),
    );
    await db.insertOrUpdateSong(
      SongMetadata(
        path: '/m/custom1.flac',
        title: 'Custom1',
        album: 'Al',
        artist: 'Ar',
        artworkPath: webpFile.path,
        thumbnailPath: thumbOnly.path,
        artworkSource: ArtworkSource.userCustom,
        artworkUpdatedAt: 1000,
      ),
    );
    await db.insertOrUpdateSong(
      SongMetadata(
        path: '/m/custom2_same.flac',
        title: 'Custom2Same',
        album: 'Al',
        artist: 'Ar',
        artworkPath: webpFile.path,
        thumbnailPath: thumbOnly.path,
        artworkSource: ArtworkSource.coverCompletion,
        artworkUpdatedAt: 2000,
      ),
    );
    await db.insertOrUpdateSong(
      SongMetadata(
        path: '/m/embedded_only.flac',
        title: 'EmbeddedOnly',
        album: 'Al',
        artist: 'Ar',
        artworkPath: null,
        thumbnailPath: thumbOnly.path,
        artworkSource: ArtworkSource.userCustom,
        artworkUpdatedAt: 3000,
      ),
    );

    final collector = MetadataSyncCollector(
      db,
      rawArtworkBytesReader: (path) async =>
          path.endsWith('embedded_only.flac') ? embeddedRaw : null,
    );

    final summary = await collector.collectSummary({
      LanMetadataScope.customArtwork,
    });
    final artSummary = summary.byScope[LanMetadataScope.customArtwork]!;
    expect(artSummary.itemCount, 3);
    expect(artSummary.blobCount, 1); // custom1 与 custom2 去重后 1 个已知大图
    expect(artSummary.estimatedBytes, 4);
    expect(artSummary.hasEmbeddedArtworkFallback, isTrue);

    final preflight = await collector.collectPreflight({
      LanMetadataScope.customArtwork,
    });
    expect(preflight.artworkItems.length, 3);
    final embeddedItem = preflight.artworkItems.singleWhere(
      (e) => e.senderPath?.endsWith('embedded_only.flac') ?? false,
    );
    expect(embeddedItem.isRawOriginal, isTrue);
    expect(embeddedItem.artworkHash, artworkBytesMd5(embeddedRaw));
    expect(embeddedItem.blobMd5, artworkBytesMd5(embeddedRaw));
    expect(embeddedItem.sizeBytes, embeddedRaw.length);
  });

  test('preflight detects conflicts accurately and resolve returns minimal upload set with forced timestamp bump', () async {
    const hashOld = '11111111111111111111111111111111';
    const hashNew = '22222222222222222222222222222222';
    const palHash = '33333333333333333333333333333333';

    // 本地曲目：
    // 1. /m/auto.flac -> artworkSource == auto（不算冲突，直接应用）
    // 2. /m/custom_conflict.flac -> artworkSource == userCustom（不同 Hash 算冲突，本地时间更新）
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: '/m/auto.flac',
        title: 'Auto Song',
        album: 'A',
        artist: 'Artist',
        duration: 180000,
        artworkSource: ArtworkSource.auto,
      ),
    );
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: '/m/custom_conflict.flac',
        title: 'Custom Song',
        album: 'A',
        artist: 'Artist',
        duration: 200000,
        artworkPath: '/local/$hashOld.webp',
        artworkSource: ArtworkSource.userCustom,
        artworkUpdatedAt: 9000,
      ),
    );
    await db.upsertArtworkPaletteWithTimestamp(
      palHash,
      Uint8List.fromList(utf8.encode('{"meshActive":"default"}')),
      8000,
    );

    final session = await store.createSession(
      senderId: 'sender-1',
      senderName: 'PC',
      scopes: {
        LanMetadataScope.palettes,
        LanMetadataScope.customArtwork,
      },
    );
    final importer = MetadataSyncImporter(
      db,
      videoCoversDirProvider: () async => videoCoversDir,
    );

    final preflight = await importer.runPreflight(session, {
      'palettes': [
        {
          'artwork_hash': palHash,
          'profile_md5': artworkBytesMd5(
            Uint8List.fromList(utf8.encode('{"meshActive":"ai"}')),
          ),
          'size_bytes': 20,
          'updated_at_millis': 5000, // 旧于本地 8000 -> default skip
        },
      ],
      'artworks': [
        {
          'key': '/s/auto.flac',
          'sender_path': '/s/auto.flac',
          'title': 'Auto Song',
          'artist': 'Artist',
          'album': 'A',
          'duration_ms': 180000,
          'artwork_hash': hashNew,
          'artwork_source': ArtworkSource.userCustom,
          'updated_at_millis': 4000,
          'blob_md5': '44444444444444444444444444444444',
          'size_bytes': 123,
          'is_raw_original': false,
          'ext': 'webp',
        },
        {
          'key': '/s/custom_conflict.flac',
          'sender_path': '/s/custom_conflict.flac',
          'title': 'Custom Song',
          'artist': 'Artist',
          'album': 'A',
          'duration_ms': 200000,
          'artwork_hash': hashNew,
          'artwork_source': ArtworkSource.userCustom,
          'updated_at_millis': 5000, // 旧于本地 9000 -> default skip
          'blob_md5': '44444444444444444444444444444444',
          'size_bytes': 123,
          'is_raw_original': false,
          'ext': 'webp',
        },
      ],
    });

    expect(preflight.hasConflicts, isTrue);
    expect(preflight.conflictsByScope[LanMetadataScope.palettes]?.length, 1);
    expect(
      preflight.conflictsByScope[LanMetadataScope.palettes]!.single.defaultAction,
      MetadataConflictAction.skip,
    );
    expect(preflight.conflictsByScope[LanMetadataScope.customArtwork]?.length, 1);
    expect(
      preflight
          .conflictsByScope[LanMetadataScope.customArtwork]!
          .single
          .key,
      '/s/custom_conflict.flac',
    );

    // 裁决：配色强制覆盖，封面跳过冲突项 -> 仅需 auto 封面（去重 1 个）+ 配色 1 个。
    final resolved = await importer.applyResolution(
      session,
      const MetadataConflictResolution(
        overwriteKeysByScope: {
          LanMetadataScope.palettes: {palHash},
        },
        skipKeysByScope: {
          LanMetadataScope.customArtwork: {'/s/custom_conflict.flac'},
        },
      ),
    );
    expect(resolved.neededPaletteHashes, {palHash});
    expect(resolved.neededArtworks.map((e) => e.artworkHash), [hashNew]);

    final palRes = await importer.importPalettes(session, [
      {
        'artwork_hash': palHash,
        'profile_base64': base64Encode(utf8.encode('{"meshActive":"ai"}')),
        'updated_at_millis': 5000,
      },
    ]);
    expect(palRes.updated, 1);
    final updatedRecord = (await db.getAllArtworkPaletteRecords()).single;
    expect(utf8.decode(updatedRecord.profileBlob), '{"meshActive":"ai"}');
    // 强制覆盖后时间戳必须大于本地原时间 8000，避免下次同步被反压。
    expect(updatedRecord.updatedAtMillis, greaterThan(8000));
  });

  test('LyricsPackageImporter forceOverwrite overrides older timestamp and bumps updatedAtMillis', () async {
    final key = LyricsQuery(
      filePath: '/m/s.flac',
      fileName: 's.flac',
      title: 'Song',
      artist: 'Artist',
      album: 'Album',
      duration: const Duration(milliseconds: 120000),
    ).cacheKey;

    final local = LyricsCacheRecord(
      cacheKey: key,
      source: LyricsCacheSource.lrclib,
      isSynced: true,
      syncedLyrics: '[00:01.00]local',
      syncedLines: const [
        LyricLine(timestamp: Duration(milliseconds: 1000), text: 'local'),
      ],
      timelineOffsetMillis: 0,
      updatedAtMillis: 90000,
    );
    await db.insertOrUpdateLyricsCache(local);

    final incoming = LyricsCacheRecord(
      cacheKey: 'remote',
      source: LyricsCacheSource.lrclib,
      isSynced: true,
      syncedLyrics: '[00:01.00]remote',
      syncedLines: const [
        LyricLine(timestamp: Duration(milliseconds: 1000), text: 'remote'),
      ],
      timelineOffsetMillis: 0,
      updatedAtMillis: 10000,
    );
    final pkg = {
      'lyrics_cache': incoming.toMap(),
      'translations': const <Map<String, dynamic>>[],
      'content_hash': lyricsContentHashOf(incoming),
    };

    final importer = LyricsPackageImporter(db);
    // 默认模式跳过较旧数据。
    final skipped = await importer.import(
      localCacheKey: key,
      incomingPackage: pkg,
    );
    expect(skipped, LyricsImportOutcome.skipped);

    // 显式强制覆盖生效并提升时间戳。
    final updated = await importer.import(
      localCacheKey: key,
      incomingPackage: pkg,
      forceOverwrite: true,
    );
    expect(updated, LyricsImportOutcome.updated);
    final saved = await db.getLyricsCache(key);
    expect(saved?.syncedLyrics, '[00:01.00]remote');
    expect(saved!.updatedAtMillis, greaterThan(90000));
  });
}
