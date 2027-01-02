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
import 'package:vynody/player/metadata/video_cover_service.dart';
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
    VideoCoverService.debugStorageDirOverride = null;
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

  test('video cover applies to all duplicated album copies without marking ambiguous', () async {
    VideoCoverService.debugStorageDirOverride = () async => supportDir;
    const videoHash = '55555555555555555555555555555555';
    const frameHash = '66666666666666666666666666666666';
    final videoBytes = Uint8List.fromList([0, 0, 0, 1, 2, 3, 4]);
    final frameBytes = Uint8List.fromList([0x52, 0x49, 0x46, 0x46, 9, 8, 7]);
    final frameMd5 = artworkBytesMd5(frameBytes);

    const copyAPath = '/music/album_a/track1.flac';
    const copyBPath = '/music/album_b/track1.flac';
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: copyAPath,
        title: 'Track One',
        album: 'Shared Album',
        artist: 'Same Artist',
        duration: 210000,
        artworkSource: ArtworkSource.auto,
      ),
    );
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: copyBPath,
        title: 'Track One',
        album: 'Shared Album',
        artist: 'Same Artist',
        duration: 210000,
        artworkSource: ArtworkSource.auto,
      ),
    );

    final session = await store.createSession(
      senderId: 'sender-dup-video',
      senderName: 'PC',
      scopes: {LanMetadataScope.videoCover},
    );
    final importer = MetadataSyncImporter(
      db,
      videoCoversDirProvider: () async => videoCoversDir,
    );

    final preflight = await importer.runPreflight(session, {
      'video_covers': [
        {
          'key': '/sender/track1.flac',
          'sender_path': '/sender/track1.flac',
          'title': 'Track One',
          'artist': 'Same Artist',
          'album': 'Shared Album',
          'duration_ms': 210000,
          'video_cover_hash': videoHash,
          'video_size_bytes': videoBytes.length,
          'video_ext': 'mp4',
          'updated_at_millis': 5000,
          'first_frame_artwork_hash': frameHash,
          'first_frame_blob_md5': frameMd5,
          'first_frame_size_bytes': frameBytes.length,
          'first_frame_is_raw': false,
          'first_frame_ext': 'webp',
        },
      ],
    });

    expect(preflight.hasConflicts, isFalse);
    final counts = preflight.nonConflictCounts[LanMetadataScope.videoCover]!;
    expect(counts.matched, 2);
    expect(counts.added, 2);
    expect(counts.ambiguous, 0);

    final resolved = await importer.applyResolution(
      session,
      const MetadataConflictResolution(),
    );
    expect(resolved.neededVideos.length, 1);
    expect(resolved.neededVideos.single.videoCoverHash, videoHash);
    expect(resolved.neededArtworks.length, 1);
    expect(resolved.neededArtworks.single.artworkHash, frameHash);
    expect(session.pendingVideoBindings.length, 2);

    // 模拟流式接收完成并提交。
    final destVideo = File(p.join(videoCoversDir.path, '$videoHash.mp4'));
    await destVideo.writeAsBytes(videoBytes);
    final stagedFrame = File(p.join(session.tempDir.path, '$frameHash.webp'));
    await stagedFrame.writeAsBytes(frameBytes);
    session.receivedVideoPaths[videoHash] = destVideo.path;
    session.receivedArtworkPaths[frameHash] = stagedFrame.path;

    final result = await importer.commitMedia(session);
    expect(result.updatedSongs.length, 2);
    expect(result.outcome.added, 2);
    expect(result.outcome.ambiguous, 0);
    expect(result.outcome.failed, 0);

    final savedA = await db.getSongMetadata(copyAPath);
    final savedB = await db.getSongMetadata(copyBPath);
    expect(savedA?.videoCoverPath, destVideo.path);
    expect(savedB?.videoCoverPath, destVideo.path);
    expect(savedA?.artworkSource, ArtworkSource.videoFirstFrame);
    expect(savedB?.artworkSource, ArtworkSource.videoFirstFrame);
  });

  test('video cover duplicated copies with mixed state evaluate conflicts per copy (skip and overwrite)', () async {
    VideoCoverService.debugStorageDirOverride = () async => supportDir;
    const oldVideoHash = '77777777777777777777777777777777';
    const newVideoHash = '88888888888888888888888888888888';
    const frameHash = '99999999999999999999999999999999';
    final oldVideoFile = File(p.join(videoCoversDir.path, '$oldVideoHash.mp4'));
    await oldVideoFile.writeAsBytes([1, 2, 3]);
    final newVideoFile = File(p.join(videoCoversDir.path, '$newVideoHash.mp4'));
    await newVideoFile.writeAsBytes([4, 5, 6, 7]);
    final frameBytes = Uint8List.fromList([0x52, 0x49, 0x46, 0x46, 4, 3, 2]);
    final frameMd5 = artworkBytesMd5(frameBytes);

    const copyAPath = '/music/album_a/dup.flac';
    const copyBPath = '/music/album_b/dup.flac';

    Future<void> seedSongs() async {
      await MetadataDriftDatabase.instance.customStatement('DELETE FROM songs');
      await db.insertOrUpdateSong(
        const SongMetadata(
          path: copyAPath,
          title: 'Dup Track',
          album: 'Shared Album',
          artist: 'Same Artist',
          duration: 180000,
          artworkSource: ArtworkSource.auto,
        ),
      );
      await db.insertOrUpdateSong(
        SongMetadata(
          path: copyBPath,
          title: 'Dup Track',
          album: 'Shared Album',
          artist: 'Same Artist',
          duration: 180000,
          videoCoverPath: oldVideoFile.path,
          artworkSource: ArtworkSource.videoFirstFrame,
          artworkUpdatedAt: 9000,
        ),
      );
    }

    final payload = {
      'video_covers': [
        {
          'key': '/sender/dup.flac',
          'sender_path': '/sender/dup.flac',
          'title': 'Dup Track',
          'artist': 'Same Artist',
          'album': 'Shared Album',
          'duration_ms': 180000,
          'video_cover_hash': newVideoHash,
          'video_size_bytes': 4,
          'video_ext': 'mp4',
          'updated_at_millis': 5000, // 旧于副本 B 的 9000 -> default skip
          'first_frame_artwork_hash': frameHash,
          'first_frame_blob_md5': frameMd5,
          'first_frame_size_bytes': frameBytes.length,
          'first_frame_is_raw': false,
          'first_frame_ext': 'webp',
        },
      ],
    };

    final importer = MetadataSyncImporter(
      db,
      videoCoversDirProvider: () async => videoCoversDir,
    );

    // 1. 跳过副本 B：副本 A 仍自动应用，副本 B 保留旧视频。
    await seedSongs();
    final skipSession = await store.createSession(
      senderId: 'sender-mixed-skip',
      senderName: 'PC',
      scopes: {LanMetadataScope.videoCover},
    );
    final pf1 = await importer.runPreflight(skipSession, payload);
    expect(pf1.nonConflictCounts[LanMetadataScope.videoCover]!.ambiguous, 0);
    expect(pf1.nonConflictCounts[LanMetadataScope.videoCover]!.added, 1);
    final conflicts1 = pf1.conflictsByScope[LanMetadataScope.videoCover]!;
    expect(conflicts1.length, 1);
    final conflictKey = conflicts1.single.key;
    expect(conflictKey, contains(copyBPath));
    expect(conflicts1.single.subtitle, 'Same Artist · album_b');
    expect(conflicts1.single.defaultAction, MetadataConflictAction.skip);

    await importer.applyResolution(
      skipSession,
      MetadataConflictResolution(
        skipKeysByScope: {
          LanMetadataScope.videoCover: {conflictKey},
        },
      ),
    );
    final stagedFrame1 = File(p.join(skipSession.tempDir.path, '$frameHash.webp'));
    await stagedFrame1.writeAsBytes(frameBytes);
    skipSession.receivedVideoPaths[newVideoHash] = newVideoFile.path;
    skipSession.receivedArtworkPaths[frameHash] = stagedFrame1.path;
    await importer.commitMedia(skipSession);

    expect((await db.getSongMetadata(copyAPath))?.videoCoverPath, newVideoFile.path);
    expect((await db.getSongMetadata(copyBPath))?.videoCoverPath, oldVideoFile.path);

    // 2. 覆盖副本 B：两份都更新，且副本 B 时间戳抬升大于 9000。
    await seedSongs();
    final overwriteSession = await store.createSession(
      senderId: 'sender-mixed-overwrite',
      senderName: 'PC',
      scopes: {LanMetadataScope.videoCover},
    );
    final pf2 = await importer.runPreflight(overwriteSession, payload);
    final overwriteKey = pf2.conflictsByScope[LanMetadataScope.videoCover]!.single.key;
    await importer.applyResolution(
      overwriteSession,
      MetadataConflictResolution(
        overwriteKeysByScope: {
          LanMetadataScope.videoCover: {overwriteKey},
        },
      ),
    );
    final stagedFrame2 = File(
      p.join(overwriteSession.tempDir.path, '$frameHash.webp'),
    );
    await stagedFrame2.writeAsBytes(frameBytes);
    overwriteSession.receivedVideoPaths[newVideoHash] = newVideoFile.path;
    overwriteSession.receivedArtworkPaths[frameHash] = stagedFrame2.path;
    await importer.commitMedia(overwriteSession);

    final updatedA = await db.getSongMetadata(copyAPath);
    final updatedB = await db.getSongMetadata(copyBPath);
    expect(updatedA?.videoCoverPath, newVideoFile.path);
    expect(updatedB?.videoCoverPath, newVideoFile.path);
    expect(updatedB!.artworkUpdatedAt!, greaterThan(9000));
  });

  test('custom artwork applies to all duplicated copies with single deduplicated blob', () async {
    const artHash = 'abababababababababababababababab';
    final artBytes = Uint8List.fromList([0x52, 0x49, 0x46, 0x46, 1, 2, 3, 4]);
    final artMd5 = artworkBytesMd5(artBytes);

    const copyAPath = '/music/copy_a/art.flac';
    const copyBPath = '/music/copy_b/art.flac';
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: copyAPath,
        title: 'Art Song',
        album: 'Dup Album',
        artist: 'Artist',
        duration: 190000,
        artworkSource: ArtworkSource.auto,
      ),
    );
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: copyBPath,
        title: 'Art Song',
        album: 'Dup Album',
        artist: 'Artist',
        duration: 190000,
        artworkSource: ArtworkSource.auto,
      ),
    );

    final session = await store.createSession(
      senderId: 'sender-dup-art',
      senderName: 'PC',
      scopes: {LanMetadataScope.customArtwork},
    );
    final importer = MetadataSyncImporter(
      db,
      videoCoversDirProvider: () async => videoCoversDir,
    );

    final preflight = await importer.runPreflight(session, {
      'artworks': [
        {
          'key': '/sender/art.flac',
          'sender_path': '/sender/art.flac',
          'title': 'Art Song',
          'artist': 'Artist',
          'album': 'Dup Album',
          'duration_ms': 190000,
          'artwork_hash': artHash,
          'artwork_source': ArtworkSource.userCustom,
          'updated_at_millis': 6000,
          'blob_md5': artMd5,
          'size_bytes': artBytes.length,
          'is_raw_original': false,
          'ext': 'webp',
        },
      ],
    });
    expect(preflight.hasConflicts, isFalse);
    final counts = preflight.nonConflictCounts[LanMetadataScope.customArtwork]!;
    expect(counts.matched, 2);
    expect(counts.added, 2);
    expect(counts.ambiguous, 0);

    final resolved = await importer.applyResolution(
      session,
      const MetadataConflictResolution(),
    );
    expect(resolved.neededArtworks.length, 1);
    expect(resolved.neededArtworks.single.artworkHash, artHash);
    expect(session.pendingArtworkBindings.length, 2);

    final stagedArt = File(p.join(session.tempDir.path, '$artHash.webp'));
    await stagedArt.writeAsBytes(artBytes);
    session.receivedArtworkPaths[artHash] = stagedArt.path;

    final result = await importer.commitMedia(session);
    expect(result.outcome.added, 2);
    expect(result.outcome.ambiguous, 0);
    expect(result.outcome.failed, 0);
    expect(
      (await db.getSongMetadata(copyAPath))?.artworkSource,
      ArtworkSource.userCustom,
    );
    expect(
      (await db.getSongMetadata(copyBPath))?.artworkSource,
      ArtworkSource.userCustom,
    );
  });

  test('lyrics duplicated copies evaluate conflicts per copy and populate skip/force cache keys', () async {
    const copyAPath = '/music/lyrics_a/song.flac';
    const copyBPath = '/music/lyrics_b/song.flac';
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: copyAPath,
        title: 'Lyr Dup',
        album: 'Dup Album',
        artist: 'Artist',
        duration: 160000,
      ),
    );
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: copyBPath,
        title: 'Lyr Dup',
        album: 'Dup Album',
        artist: 'Artist',
        duration: 160000,
      ),
    );

    final cacheKeyB = LyricsQuery(
      filePath: copyBPath,
      fileName: 'song.flac',
      title: 'Lyr Dup',
      artist: 'Artist',
      album: 'Dup Album',
      duration: const Duration(milliseconds: 160000),
    ).cacheKey;
    await db.insertOrUpdateLyricsCache(
      LyricsCacheRecord(
        cacheKey: cacheKeyB,
        source: LyricsCacheSource.lrclib,
        isSynced: true,
        syncedLyrics: '[00:01.00]local-b',
        syncedLines: const [
          LyricLine(timestamp: Duration(milliseconds: 1000), text: 'local-b'),
        ],
        timelineOffsetMillis: 0,
        updatedAtMillis: 90000,
      ),
    );

    final session = await store.createSession(
      senderId: 'sender-dup-lyrics',
      senderName: 'PC',
      scopes: {LanMetadataScope.lyrics},
    );
    final importer = MetadataSyncImporter(
      db,
      videoCoversDirProvider: () async => videoCoversDir,
    );

    final preflight = await importer.runPreflight(session, {
      'lyrics': [
        {
          'key': 'remote-lyr-key',
          'sender_path': '/sender/song.flac',
          'title': 'Lyr Dup',
          'artist': 'Artist',
          'album': 'Dup Album',
          'duration_ms': 160000,
          'content_hash': 'different-hash',
          'source': 'lrclib',
          'updated_at_millis': 10000,
          'translation_count': 0,
        },
      ],
    });

    final counts = preflight.nonConflictCounts[LanMetadataScope.lyrics]!;
    expect(counts.matched, 2);
    expect(counts.added, 1);
    expect(counts.ambiguous, 0);

    final conflicts = preflight.conflictsByScope[LanMetadataScope.lyrics]!;
    expect(conflicts.length, 1);
    expect(conflicts.single.key, contains(copyBPath));
    expect(conflicts.single.subtitle, 'Artist · lyrics_b');

    final resolved = await importer.applyResolution(
      session,
      MetadataConflictResolution(
        skipKeysByScope: {
          LanMetadataScope.lyrics: {conflicts.single.key},
        },
      ),
    );
    expect(resolved.neededLyricsKeys, {'remote-lyr-key'});
    expect(session.skipLyricsCacheKeys, {cacheKeyB});
    expect(session.forceOverwriteLyricsCacheKeys, isEmpty);
  });
}
