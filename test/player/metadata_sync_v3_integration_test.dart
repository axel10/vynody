import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/sharing/lan_device.dart';
import 'package:vynody/player/sharing/lan_sync_protocol.dart';
import 'package:vynody/player/sharing/remote_control/remote_control_service.dart';
import 'package:vynody/player/sharing/sharing_riverpod.dart';
import 'package:vynody/player/sharing/sharing_service.dart';
import 'package:vynody/utils/artwork_signature.dart';

class _FakeRemoteControlService extends Fake
    implements RemoteControlService {}

class _TestPathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _TestPathProviderPlatform({required this.supportPath});
  final String supportPath;

  @override
  Future<String?> getApplicationSupportPath() async => supportPath;
}

Future<({int status, Map<String, dynamic> body, HttpHeaders headers})> _postJson(
  HttpClient client,
  String url,
  Map<String, dynamic> payload,
) async {
  final req = await client.postUrl(Uri.parse(url));
  req.headers.contentType = ContentType.json;
  final bytes = utf8.encode(jsonEncode(payload));
  req.contentLength = bytes.length;
  req.add(bytes);
  final res = await req.close();
  final text = await utf8.decoder.bind(res).join();
  final decoded = text.isEmpty ? <String, dynamic>{} : jsonDecode(text);
  return (
    status: res.statusCode,
    body: decoded is Map<String, dynamic> ? decoded : <String, dynamic>{},
    headers: res.headers,
  );
}

Future<int> _postBytes(
  HttpClient client,
  String url,
  List<int> bytes,
) async {
  final req = await client.postUrl(Uri.parse(url));
  req.headers.contentType = ContentType.binary;
  req.contentLength = bytes.length;
  req.add(bytes);
  final res = await req.close();
  await res.drain<void>();
  return res.statusCode;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory supportDir;
  late Directory videoCoversDir;
  late ProviderContainer container;
  late SharingService service;
  late HttpServer server;
  late HttpClient client;
  late String baseUrl;

  HttpOverrides? prevHttpOverrides;

  setUpAll(() async {
    prevHttpOverrides = HttpOverrides.current;
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({});
    supportDir = await Directory.systemTemp.createTemp('meta_sync_v3_int_');
    videoCoversDir = Directory(p.join(supportDir.path, 'video_covers'));
    await videoCoversDir.create(recursive: true);
    PathProviderPlatform.instance = _TestPathProviderPlatform(
      supportPath: supportDir.path,
    );
    await MetadataDatabase().ensureOpen();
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
      await thumbFile.writeAsBytes([0xFF, 0xD8, 0xFF, 2]);
      return {
        'artworkPath': null,
        'thumbnailPath': thumbFile.path,
        'width': 512,
        'height': 512,
        'themeColorsBlob': Uint8List.fromList([3, 4, 5]),
      };
    };

    await MetadataDriftDatabase.instance.customStatement('DELETE FROM songs');
    await MetadataDriftDatabase.instance.customStatement('DELETE FROM artwork_palettes');
    await MetadataDriftDatabase.instance.customStatement('DELETE FROM lyrics_cache');
    await MetadataDriftDatabase.instance.customStatement('DELETE FROM artwork_cache');

    container = ProviderContainer(
      overrides: [
        remoteControlServiceProvider.overrideWithValue(
          _FakeRemoteControlService(),
        ),
      ],
    );
    service = container.read(sharingServiceProvider);
    service.debugVideoCoversDirProvider = () async => videoCoversDir;

    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen(service.debugHandleHttpRequest);
    baseUrl = 'http://127.0.0.1:${server.port}';
    client = HttpClient();
  });

  tearDown(() async {
    MetadataHelper.debugSupportDirOverride = null;
    MetadataHelper.debugBuildArtworkFilesOverride = null;
    client.close(force: true);
    await server.close(force: true);
    await service.debugMetadataSessionStore.clearAll();
    try {
      container.dispose();
    } catch (_) {}
  });

  tearDownAll(() async {
    HttpOverrides.global = prevHttpOverrides;
    try {
      await MetadataDatabase().close();
    } catch (_) {}
    if (await supportDir.exists()) {
      await supportDir.delete(recursive: true);
    }
  });

  test('LanDevice capability negotiation distinguishes v2 and v3', () {
    final v2 = LanDevice(
      id: 'd2',
      name: 'Old',
      deviceType: 'android',
      httpPort: 1,
      ip: '127.0.0.1',
      lastSeen: DateTime.now(),
      isOnline: true,
      syncProtocol: 2,
    );
    final v3 = v2.copyWith(id: 'd3', syncProtocol: 3);
    expect(v2.supportsChunkedSync, isTrue);
    expect(v2.supportsMetadataSync, isFalse);
    expect(v3.supportsMetadataSync, isTrue);
  });

  test('full v3 flow: request -> preflight (no DB write) -> resolve -> blob validation -> idempotent finish', () async {
    final db = MetadataDatabase();
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: '/m/track.flac',
        title: 'Track',
        album: 'Alb',
        artist: 'Art',
        duration: 150000,
        artworkSource: ArtworkSource.auto,
      ),
    );

    const artHash = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
    final artBytes = Uint8List.fromList([0x52, 0x49, 0x46, 0x46, 1, 2, 3, 4]);
    final artBlobMd5 = artworkBytesMd5(artBytes);

    // 自动接受确认弹窗。
    final sub = container.listen(incomingMetadataSyncRequestProvider, (
      prev,
      next,
    ) {
      next?.onDecision(true);
    });
    addTearDown(sub.close);

    // 1. 握手确认并验证响应头回告版本 3。
    final req = await _postJson(client, '$baseUrl/api/metadata/sync/request', {
      'version': kLanSyncProtocolVersion,
      'sender_id': 's1',
      'sender_name': 'Laptop',
      'scopes': ['customArtwork'],
      'summary': const {'scopes': ['customArtwork'], 'by_scope': {}},
    });
    expect(req.status, HttpStatus.ok, reason: '${req.body}');
    expect(req.headers.value(kLanSyncVersionHeader), '$kLanSyncProtocolVersion');
    final token = req.body['session_token'] as String;
    expect(token, isNotEmpty);

    // 2. preflight 不应修改数据库。
    final pf = await _postJson(client, '$baseUrl/api/metadata/sync/preflight', {
      'session_token': token,
      'artworks': [
        {
          'key': '/src/track.flac',
          'sender_path': '/src/track.flac',
          'title': 'Track',
          'artist': 'Art',
          'album': 'Alb',
          'duration_ms': 150000,
          'artwork_hash': artHash,
          'artwork_source': ArtworkSource.userCustom,
          'updated_at_millis': 5000,
          'blob_md5': artBlobMd5,
          'size_bytes': artBytes.length,
          'is_raw_original': false,
          'ext': 'webp',
        },
      ],
    });
    expect(pf.status, HttpStatus.ok);
    expect((await db.getSongMetadata('/m/track.flac'))?.artworkSource, 0);

    // 3. resolve 返回最小集合。
    final res = await _postJson(client, '$baseUrl/api/metadata/sync/resolve', {
      'session_token': token,
      'overwrite_keys': const {},
      'skip_keys': const {},
    });
    expect(res.status, HttpStatus.ok);
    final neededArt = res.body['needed_artworks'] as List<dynamic>;
    expect(neededArt.length, 1);

    // 4. 非白名单 hash 拒绝（403）；错误 hash 校验拒绝（422）。
    final badWhitelist = await _postBytes(
      client,
      '$baseUrl/api/metadata/sync/media/blob?session_token=$token&type=artwork&hash=bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
      artBytes,
    );
    expect(badWhitelist, HttpStatus.forbidden);

    final badDigest = await _postBytes(
      client,
      '$baseUrl/api/metadata/sync/media/blob?session_token=$token&type=artwork&hash=$artHash',
      List<int>.filled(artBytes.length, 0xFF),
    );
    expect(badDigest, HttpStatus.unprocessableEntity);

    // 5. 正确字节流式上传（200）。
    final goodBlob = await _postBytes(
      client,
      '$baseUrl/api/metadata/sync/media/blob?session_token=$token&type=artwork&hash=$artHash',
      artBytes,
    );
    expect(goodBlob, HttpStatus.ok);

    // 6. finish 落库并验证幂等重放。
    final finish1 = await _postJson(
      client,
      '$baseUrl/api/metadata/sync/finish',
      {'session_token': token},
    );
    expect(finish1.status, HttpStatus.ok);
    expect(finish1.body['added'], 1);

    final finish2 = await _postJson(
      client,
      '$baseUrl/api/metadata/sync/finish',
      {'session_token': token},
    );
    expect(finish2.status, HttpStatus.ok);
    expect(finish2.body, finish1.body);

    final savedSong = await db.getSongMetadata('/m/track.flac');
    expect(savedSong?.artworkSource, ArtworkSource.userCustom);
    expect(savedSong?.artworkUpdatedAt, 5000);
    expect(extractArtworkHashFromPath(savedSong?.artworkPath), artHash);
  });

  test('abort cleanly releases session with zero database changes', () async {
    final db = MetadataDatabase();
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: '/m/track2.flac',
        title: 'Track2',
        album: 'Alb',
        artist: 'Art',
        artworkSource: ArtworkSource.auto,
      ),
    );
    final sub = container.listen(incomingMetadataSyncRequestProvider, (
      prev,
      next,
    ) {
      next?.onDecision(true);
    });
    addTearDown(sub.close);

    final req = await _postJson(client, '$baseUrl/api/metadata/sync/request', {
      'version': kLanSyncProtocolVersion,
      'sender_id': 's2',
      'sender_name': 'Desktop',
      'scopes': ['palettes'],
      'summary': const {'scopes': ['palettes'], 'by_scope': {}},
    });
    final token = req.body['session_token'] as String;

    final abort = await _postJson(client, '$baseUrl/api/metadata/sync/abort', {
      'session_token': token,
    });
    expect(abort.status, HttpStatus.ok);
    expect(service.debugMetadataSessionStore.getSession(token), isNull);
    expect((await db.getSongMetadata('/m/track2.flac'))?.artworkSource, 0);
  });

  test('reject returns 403 and concurrent active sender returns 409 without second prompt', () async {
    var promptCount = 0;
    final sub = container.listen(incomingMetadataSyncRequestProvider, (
      prev,
      next,
    ) {
      if (next == null) return;
      promptCount++;
      next.onDecision(next.senderId == 'active-sender');
    });
    addTearDown(sub.close);

    // 拒绝返回 403。
    final rejected = await _postJson(
      client,
      '$baseUrl/api/metadata/sync/request',
      {
        'version': kLanSyncProtocolVersion,
        'sender_id': 'rejected-sender',
        'sender_name': 'Other',
        'scopes': ['palettes'],
        'summary': const {'scopes': ['palettes'], 'by_scope': {}},
      },
    );
    expect(rejected.status, HttpStatus.forbidden, reason: '${rejected.body}');

    // 接受创建会话后再发起同 senderId 请求 -> 409，且不再二次弹窗。
    final first = await _postJson(client, '$baseUrl/api/metadata/sync/request', {
      'version': kLanSyncProtocolVersion,
      'sender_id': 'active-sender',
      'sender_name': 'PC',
      'scopes': ['palettes'],
      'summary': const {'scopes': ['palettes'], 'by_scope': {}},
    });
    expect(first.status, HttpStatus.ok);
    final countBefore = promptCount;

    final second = await _postJson(
      client,
      '$baseUrl/api/metadata/sync/request',
      {
        'version': kLanSyncProtocolVersion,
        'sender_id': 'active-sender',
        'sender_name': 'PC',
        'scopes': ['palettes'],
        'summary': const {'scopes': ['palettes'], 'by_scope': {}},
      },
    );
    expect(second.status, HttpStatus.conflict);
    expect(promptCount, countBefore);
  });

  test('lyrics import with session_token skips confirmation and honors forceOverwrite alongside palettes', () async {
    final db = MetadataDatabase();
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: '/m/lyr.flac',
        title: 'LyrSong',
        album: 'Alb',
        artist: 'Art',
        duration: 180000,
      ),
    );
    final localKey = LyricsQuery(
      filePath: '/m/lyr.flac',
      fileName: 'lyr.flac',
      title: 'LyrSong',
      artist: 'Art',
      album: 'Alb',
      duration: const Duration(milliseconds: 180000),
    ).cacheKey;
    await db.insertOrUpdateLyricsCache(
      LyricsCacheRecord(
        cacheKey: localKey,
        source: LyricsCacheSource.lrclib,
        isSynced: true,
        syncedLyrics: '[00:01.00]old',
        syncedLines: const [
          LyricLine(timestamp: Duration(milliseconds: 1000), text: 'old'),
        ],
        timelineOffsetMillis: 0,
        updatedAtMillis: 90000,
      ),
    );

    const palHash = 'cccccccccccccccccccccccccccccccc';
    final palBytes = Uint8List.fromList(utf8.encode('{"meshActive":"ai"}'));

    final metaSub = container.listen(incomingMetadataSyncRequestProvider, (
      prev,
      next,
    ) {
      next?.onDecision(true);
    });
    var lyricsConfirmCount = 0;
    final lyricsSub = container.listen(incomingLyricsRequestProvider, (
      prev,
      next,
    ) {
      if (next != null) {
        lyricsConfirmCount++;
        next.onDecision(true);
      }
    });
    addTearDown(metaSub.close);
    addTearDown(lyricsSub.close);

    final req = await _postJson(client, '$baseUrl/api/metadata/sync/request', {
      'version': kLanSyncProtocolVersion,
      'sender_id': 's-lp',
      'sender_name': 'Laptop',
      'scopes': ['lyrics', 'palettes'],
      'summary': const {'scopes': ['lyrics', 'palettes'], 'by_scope': {}},
    });
    final token = req.body['session_token'] as String;

    final incomingLyrics = LyricsCacheRecord(
      cacheKey: 'sender-key',
      source: LyricsCacheSource.lrclib,
      isSynced: true,
      syncedLyrics: '[00:01.00]forced',
      syncedLines: const [
        LyricLine(timestamp: Duration(milliseconds: 1000), text: 'forced'),
      ],
      timelineOffsetMillis: 0,
      updatedAtMillis: 1000,
    );
    final incomingHash = lyricsContentHashOf(incomingLyrics);

    final pf = await _postJson(client, '$baseUrl/api/metadata/sync/preflight', {
      'session_token': token,
      'lyrics': [
        {
          'key': 'sender-key',
          'sender_path': '/src/lyr.flac',
          'title': 'LyrSong',
          'artist': 'Art',
          'album': 'Alb',
          'duration_ms': 180000,
          'content_hash': incomingHash,
          'source': 'lrclib',
          'updated_at_millis': 1000,
          'translation_count': 0,
        },
      ],
      'palettes': [
        {
          'artwork_hash': palHash,
          'profile_md5': artworkBytesMd5(palBytes),
          'size_bytes': palBytes.length,
          'updated_at_millis': 2000,
        },
      ],
    });
    expect(pf.status, HttpStatus.ok);
    expect((pf.body['conflicts'] as Map)['lyrics'], isNotEmpty);

    await _postJson(client, '$baseUrl/api/metadata/sync/resolve', {
      'session_token': token,
      'overwrite_keys': {
        'lyrics': ['sender-key'],
      },
      'skip_keys': const {},
    });

    final lyrRes = await _postJson(client, '$baseUrl/api/lyrics/import', {
      'version': kLanSyncProtocolVersion,
      'sender_id': 's-lp',
      'sender_name': 'Laptop',
      'session_token': token,
      'lyrics': [
        {
          'sender_path': '/src/lyr.flac',
          'title': 'LyrSong',
          'artist': 'Art',
          'album': 'Alb',
          'duration_ms': 180000,
          'lyrics_cache': incomingLyrics.toMap(),
          'content_hash': incomingHash,
        },
      ],
    });
    expect(lyrRes.status, HttpStatus.ok);
    expect(lyrRes.body['updated'], 1);
    expect(lyricsConfirmCount, 0);

    final palRes = await _postJson(
      client,
      '$baseUrl/api/metadata/sync/palettes',
      {
        'session_token': token,
        'palettes': [
          {
            'artwork_hash': palHash,
            'profile_base64': base64Encode(palBytes),
            'updated_at_millis': 2000,
          },
        ],
      },
    );
    expect(palRes.status, HttpStatus.ok);
    expect(palRes.body['added'], 1);

    final finish = await _postJson(
      client,
      '$baseUrl/api/metadata/sync/finish',
      {'session_token': token},
    );
    expect(finish.status, HttpStatus.ok);
    final scopes = finish.body['scopeResults'] as Map<String, dynamic>;
    expect((scopes['lyrics'] as Map)['updated'], 1);
    expect((scopes['palettes'] as Map)['added'], 1);
    expect((await db.getLyricsCache(localKey))?.syncedLyrics, '[00:01.00]forced');
  });

  test('partial blob failure commits ready artwork and reports failed for missing blob', () async {
    final db = MetadataDatabase();
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: '/m/ok.flac',
        title: 'OkSong',
        album: 'Alb',
        artist: 'Art',
        duration: 100000,
        artworkSource: ArtworkSource.auto,
      ),
    );
    await db.insertOrUpdateSong(
      const SongMetadata(
        path: '/m/fail.flac',
        title: 'FailSong',
        album: 'Alb',
        artist: 'Art',
        duration: 110000,
        artworkSource: ArtworkSource.auto,
      ),
    );

    const okHash = 'dddddddddddddddddddddddddddddddd';
    const failHash = 'eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee';
    final okBytes = Uint8List.fromList([1, 3, 5, 7]);
    final failBytes = Uint8List.fromList([2, 4, 6, 8]);

    final sub = container.listen(incomingMetadataSyncRequestProvider, (
      prev,
      next,
    ) {
      next?.onDecision(true);
    });
    addTearDown(sub.close);

    final req = await _postJson(client, '$baseUrl/api/metadata/sync/request', {
      'version': kLanSyncProtocolVersion,
      'sender_id': 's-partial',
      'sender_name': 'Laptop',
      'scopes': ['customArtwork'],
      'summary': const {'scopes': ['customArtwork'], 'by_scope': {}},
    });
    final token = req.body['session_token'] as String;

    await _postJson(client, '$baseUrl/api/metadata/sync/preflight', {
      'session_token': token,
      'artworks': [
        {
          'key': '/s/ok.flac',
          'sender_path': '/s/ok.flac',
          'title': 'OkSong',
          'artist': 'Art',
          'album': 'Alb',
          'duration_ms': 100000,
          'artwork_hash': okHash,
          'artwork_source': ArtworkSource.userCustom,
          'updated_at_millis': 1000,
          'blob_md5': artworkBytesMd5(okBytes),
          'size_bytes': okBytes.length,
          'is_raw_original': false,
          'ext': 'webp',
        },
        {
          'key': '/s/fail.flac',
          'sender_path': '/s/fail.flac',
          'title': 'FailSong',
          'artist': 'Art',
          'album': 'Alb',
          'duration_ms': 110000,
          'artwork_hash': failHash,
          'artwork_source': ArtworkSource.userCustom,
          'updated_at_millis': 1000,
          'blob_md5': artworkBytesMd5(failBytes),
          'size_bytes': failBytes.length,
          'is_raw_original': false,
          'ext': 'webp',
        },
      ],
    });
    await _postJson(client, '$baseUrl/api/metadata/sync/resolve', {
      'session_token': token,
      'overwrite_keys': const {},
      'skip_keys': const {},
    });

    // 只上传 okHash，故意漏掉 failHash 模拟部分失败。
    final up = await _postBytes(
      client,
      '$baseUrl/api/metadata/sync/media/blob?session_token=$token&type=artwork&hash=$okHash',
      okBytes,
    );
    expect(up, HttpStatus.ok);

    final finish = await _postJson(
      client,
      '$baseUrl/api/metadata/sync/finish',
      {'session_token': token},
    );
    expect(finish.status, HttpStatus.ok);
    expect(finish.body['added'], 1);
    expect(finish.body['failed'], 1);
    expect((await db.getSongMetadata('/m/ok.flac'))?.artworkSource, 1);
    expect((await db.getSongMetadata('/m/fail.flac'))?.artworkSource, 0);
  });
}
