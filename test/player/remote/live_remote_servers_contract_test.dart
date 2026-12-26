import 'dart:collection';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/remote/clients/jellyfin_client.dart';
import 'package:vynody/player/remote/clients/smb_client.dart';
import 'package:vynody/player/remote/clients/subsonic_client.dart';
import 'package:vynody/player/remote/clients/webdav_client.dart';
import 'package:vynody/player/remote/proxy/local_stream_proxy.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/remote_server_storage.dart';
import 'package:vynody/player/remote/services/remote_payload_guard.dart';

/// Opt-in contract test suite against the 5 real test servers documented in
/// `AGENTS.md`.
///
/// Default `flutter test` skips this entire suite so offline CI and local runs
/// stay fast and deterministic. Run explicitly with:
/// ```bash
/// flutter test --dart-define=RUN_LIVE_REMOTE_TESTS=true test/player/remote/live_remote_servers_contract_test.dart
/// ```
///
/// All operations are strictly read-only / non-destructive.
const bool _runLiveRemoteTests = bool.fromEnvironment(
  'RUN_LIVE_REMOTE_TESTS',
  defaultValue: false,
);

const String _navidromeUrl = String.fromEnvironment(
  'LIVE_NAVIDROME_URL',
  defaultValue: 'https://demo.navidrome.org',
);
const String _navidromeUser = String.fromEnvironment(
  'LIVE_NAVIDROME_USER',
  defaultValue: 'demo',
);
const String _navidromePass = String.fromEnvironment(
  'LIVE_NAVIDROME_PASS',
  defaultValue: 'demo',
);

const String _jellyfinUrl = String.fromEnvironment(
  'LIVE_JELLYFIN_URL',
  defaultValue: 'http://192.168.50.243:8096',
);
const String _jellyfinUser = String.fromEnvironment(
  'LIVE_JELLYFIN_USER',
  defaultValue: 'admin',
);
const String _jellyfinPass = String.fromEnvironment(
  'LIVE_JELLYFIN_PASS',
  defaultValue: '123',
);

const String _embyUrl = String.fromEnvironment(
  'LIVE_EMBY_URL',
  defaultValue: 'http://192.168.50.243:8097',
);
const String _embyUser = String.fromEnvironment(
  'LIVE_EMBY_USER',
  defaultValue: 'Administrator',
);
const String _embyPass = String.fromEnvironment(
  'LIVE_EMBY_PASS',
  defaultValue: '123',
);

const String _webdavUrl = String.fromEnvironment(
  'LIVE_WEBDAV_URL',
  defaultValue: 'http://192.168.50.243:5244',
);
const String _webdavUser = String.fromEnvironment(
  'LIVE_WEBDAV_USER',
  defaultValue: 'admin',
);
const String _webdavPass = String.fromEnvironment(
  'LIVE_WEBDAV_PASS',
  defaultValue: '123',
);

const String _smbUrl = String.fromEnvironment(
  'LIVE_SMB_URL',
  defaultValue: '192.168.50.243',
);
const String _smbUser = String.fromEnvironment(
  'LIVE_SMB_USER',
  defaultValue: 'test',
);
const String _smbPass = String.fromEnvironment(
  'LIVE_SMB_PASS',
  defaultValue: '123',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group(
    'Live remote servers contract tests',
    skip: _runLiveRemoteTests
        ? false
        : 'Pass --dart-define=RUN_LIVE_REMOTE_TESTS=true to run live remote server contract tests',
    () {
      late Directory tempDir;
      late RemoteServerStorage storage;
      late RemoteMediaResolver resolver;

      final navidromeServer = RemoteServer(
        id: 'live_navidrome',
        name: 'Live Navidrome',
        type: RemoteServerType.subsonic,
        url: _navidromeUrl,
        username: _navidromeUser,
        createdAt: DateTime(2026, 1, 1),
      );
      final jellyfinServer = RemoteServer(
        id: 'live_jellyfin',
        name: 'Live Jellyfin',
        type: RemoteServerType.jellyfin,
        url: _jellyfinUrl,
        username: _jellyfinUser,
        createdAt: DateTime(2026, 1, 1),
      );
      final embyServer = RemoteServer(
        id: 'live_emby',
        name: 'Live Emby',
        type: RemoteServerType.emby,
        url: _embyUrl,
        username: _embyUser,
        createdAt: DateTime(2026, 1, 1),
      );
      final webdavServer = RemoteServer(
        id: 'live_webdav',
        name: 'Live WebDAV',
        type: RemoteServerType.webdav,
        url: _webdavUrl,
        username: _webdavUser,
        createdAt: DateTime(2026, 1, 1),
      );
      final smbServer = RemoteServer(
        id: 'live_smb',
        name: 'Live SMB',
        type: RemoteServerType.smb,
        url: _smbUrl,
        username: _smbUser,
        createdAt: DateTime(2026, 1, 1),
      );

      setUpAll(() async {
        // Flutter test binding blocks real HTTP requests with status 400 unless cleared.
        HttpOverrides.global = null;
        tempDir = await Directory.systemTemp.createTemp('vynody_live_remote_');
        PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir);
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        storage = RemoteServerStorage(prefs: prefs);
        await storage.saveServers([
          navidromeServer,
          jellyfinServer,
          embyServer,
          webdavServer,
          smbServer,
        ]);
        await storage.savePassword(navidromeServer.id, _navidromePass);
        await storage.savePassword(jellyfinServer.id, _jellyfinPass);
        await storage.savePassword(embyServer.id, _embyPass);
        await storage.savePassword(webdavServer.id, _webdavPass);
        await storage.savePassword(smbServer.id, _smbPass);
        resolver = RemoteMediaResolver(storage: storage);
        LocalStreamProxy.instance.debugStorageOverride = storage;
      });

      tearDownAll(() async {
        await SmbClient.closeServerPools(smbServer.id);
        JellyfinClient.invalidateSession(jellyfinServer.id);
        JellyfinClient.invalidateSession(embyServer.id);
        await LocalStreamProxy.instance.stop();
        LocalStreamProxy.instance.resetDebugOverrides();
        try {
          await tempDir.delete(recursive: true);
        } catch (_) {}
      });

      test('Navidrome (Subsonic) read-only contract', () async {
        final client = SubsonicClient(
          server: navidromeServer,
          password: _navidromePass,
        );
        final conn = await client.testConnection();
        expect(conn.isSuccess, isTrue, reason: conn.message);
        expect(conn.serverVersion, isNotNull);

        final artists = await client.getArtists();
        final albums = await client.getAlbumList(type: 'alphabeticalByName', size: 5);
        final genres = await client.getGenres();
        final songs = await client.getSongs(count: 5);
        final playlists = await client.getPlaylists();
        final searchResult = await client.search('a', artistCount: 3, albumCount: 3, songCount: 3);

        expect(artists, isA<List<Map<String, dynamic>>>());
        expect(albums, isA<List<Map<String, dynamic>>>());
        expect(genres, isA<List<Map<String, dynamic>>>());
        expect(songs, isA<List<Map<String, dynamic>>>());
        expect(playlists, isA<List<Map<String, dynamic>>>());
        expect(searchResult, isA<Map<String, dynamic>>());

        if (albums.isNotEmpty) {
          final albumId = albums.first['id']?.toString() ?? '';
          if (albumId.isNotEmpty) {
            final albumDetail = await client.getAlbum(albumId);
            expect(albumDetail, isNotNull);
          }
        }

        if (songs.isNotEmpty) {
          final song = songs.first;
          final songId = song['id']?.toString() ?? '';
          expect(songId, isNotEmpty);

          final coverId = song['coverArt']?.toString() ?? '';
          if (coverId.isNotEmpty) {
            final coverBytes = await client.getCoverArtBytes(coverId, size: 128);
            expect(coverBytes, isNotNull);
            expect(coverBytes!, isNotEmpty);
          }

          final virtualUri = RemoteMediaResolver.buildSubsonicUri(navidromeServer.id, songId);
          final resolved = await resolver.resolvePlayableSource(virtualUri);
          final probe = await _httpRangeGet(
            resolved.uri,
            headers: resolved.headers,
            range: 'bytes=0-1023',
          );
          expect(probe.statusCode, anyOf(HttpStatus.ok, HttpStatus.partialContent));
          expect(probe.bytes, isNotEmpty);

          final probeFile = File(p.join(tempDir.path, 'navidrome_probe.bin'))
            ..writeAsBytesSync(probe.bytes);
          final payloadIssue = RemotePayloadGuard.inspect(
            probeFile,
            contentType: probe.contentType,
            parseSubsonicError: true,
          );
          expect(payloadIssue, isNull, reason: 'Unexpected non-media payload: $payloadIssue');

          // Ensure lyrics probe completes cleanly regardless of server capability.
          final lyrics = await client.fetchLyricsResult(
            id: songId,
            artist: song['artist']?.toString(),
            title: song['title']?.toString(),
          );
          expect(lyrics, isNotNull);
        }
      }, timeout: const Timeout(Duration(seconds: 60)));

      test('Jellyfin read-only contract', () async {
        final client = JellyfinClient(
          server: jellyfinServer,
          password: _jellyfinPass,
        );
        final conn = await client.testConnection();
        expect(conn.isSuccess, isTrue, reason: conn.message);
        expect(await client.detectMismatchedServerType(), isNull);

        final wrongTypeServer = jellyfinServer.copyWith(type: RemoteServerType.emby);
        final wrongClient = JellyfinClient(server: wrongTypeServer, password: _jellyfinPass);
        expect(await wrongClient.detectMismatchedServerType(), RemoteServerType.jellyfin);

        final counts = await client.getLibraryCounts();
        final artists = await client.getArtists();
        final albums = await client.getAlbumList(type: 'alphabeticalByName', size: 5);
        final genres = await client.getGenres();
        final songs = await client.getSongs(count: 5);
        final playlists = await client.getPlaylists();
        final searchResult = await client.search('a', artistCount: 3, albumCount: 3, songCount: 3);
        final insights = await client.getInsightSongs(
          sortBy: 'DateCreated',
          size: 5,
        );

        expect(counts.songCount, anyOf(isNull, isA<int>()));
        expect(artists, isA<List<Map<String, dynamic>>>());
        expect(albums, isA<List<Map<String, dynamic>>>());
        expect(genres, isA<List<Map<String, dynamic>>>());
        expect(songs, isA<List<Map<String, dynamic>>>());
        expect(playlists, isA<List<Map<String, dynamic>>>());
        expect(searchResult, isA<Map<String, dynamic>>());
        expect(insights, isA<List<Map<String, dynamic>>>());

        if (songs.isNotEmpty) {
          final song = songs.first;
          final songId = song['id']?.toString() ?? '';
          expect(songId, isNotEmpty);

          final coverId = song['coverArt']?.toString() ?? songId;
          if (coverId.isNotEmpty) {
            final coverBytes = await client.getCoverArtBytes(coverId, size: 128);
            // Allow null if the specific demo track has no embedded cover, but verify type.
            if (coverBytes != null) {
              expect(coverBytes, isNotEmpty);
            }
          }

          final virtualUri = RemoteMediaResolver.buildJellyfinUri(jellyfinServer.id, songId);
          final resolved = await resolver.resolvePlayableSource(virtualUri);
          final probe = await _httpRangeGet(
            resolved.uri,
            headers: resolved.headers,
            range: 'bytes=0-1023',
          );
          expect(probe.statusCode, anyOf(HttpStatus.ok, HttpStatus.partialContent));
          expect(probe.bytes, isNotEmpty);

          final probeFile = File(p.join(tempDir.path, 'jellyfin_probe.bin'))
            ..writeAsBytesSync(probe.bytes);
          final payloadIssue = RemotePayloadGuard.inspect(
            probeFile,
            contentType: probe.contentType,
            parseSubsonicError: false,
          );
          expect(payloadIssue, isNull, reason: 'Unexpected non-media payload: $payloadIssue');

          final lyrics = await client.fetchLyricsResult(songId);
          expect(lyrics, isNotNull);
        }
      }, timeout: const Timeout(Duration(seconds: 60)));

      test('Emby read-only contract', () async {
        final client = JellyfinClient(
          server: embyServer,
          password: _embyPass,
        );
        final conn = await client.testConnection();
        expect(conn.isSuccess, isTrue, reason: conn.message);
        expect(await client.detectMismatchedServerType(), isNull);

        final wrongTypeServer = embyServer.copyWith(type: RemoteServerType.jellyfin);
        final wrongClient = JellyfinClient(server: wrongTypeServer, password: _embyPass);
        expect(await wrongClient.detectMismatchedServerType(), RemoteServerType.emby);

        final counts = await client.getLibraryCounts();
        final artists = await client.getArtists();
        final alphaAlbums = await client.getAlbumList(type: 'alphabeticalByName', size: 5);
        final recentAlbums = await client.getAlbumList(type: 'recent', size: 5);
        final genres = await client.getGenres();
        final songs = await client.getSongs(count: 5);
        final playlists = await client.getPlaylists();
        final searchResult = await client.search('a', artistCount: 3, albumCount: 3, songCount: 3);
        final insights = await client.getInsightSongs(
          sortBy: 'DateCreated',
          size: 5,
        );

        expect(counts.songCount, anyOf(isNull, isA<int>()));
        expect(artists, isA<List<Map<String, dynamic>>>());
        expect(alphaAlbums, isA<List<Map<String, dynamic>>>());
        expect(recentAlbums, isA<List<Map<String, dynamic>>>());
        expect(genres, isA<List<Map<String, dynamic>>>());
        expect(songs, isA<List<Map<String, dynamic>>>());
        expect(playlists, isA<List<Map<String, dynamic>>>());
        expect(searchResult, isA<Map<String, dynamic>>());
        expect(insights, isA<List<Map<String, dynamic>>>());

        if (songs.isNotEmpty) {
          final song = songs.first;
          final songId = song['id']?.toString() ?? '';
          expect(songId, isNotEmpty);

          final coverId = song['coverArt']?.toString() ?? songId;
          if (coverId.isNotEmpty) {
            final coverBytes = await client.getCoverArtBytes(coverId, size: 128);
            if (coverBytes != null) {
              expect(coverBytes, isNotEmpty);
            }
          }

          final virtualUri = RemoteMediaResolver.buildEmbyUri(embyServer.id, songId);
          final resolved = await resolver.resolvePlayableSource(virtualUri);
          final probe = await _httpRangeGet(
            resolved.uri,
            headers: resolved.headers,
            range: 'bytes=0-1023',
          );
          expect(probe.statusCode, anyOf(HttpStatus.ok, HttpStatus.partialContent));
          expect(probe.bytes, isNotEmpty);

          final probeFile = File(p.join(tempDir.path, 'emby_probe.bin'))
            ..writeAsBytesSync(probe.bytes);
          final payloadIssue = RemotePayloadGuard.inspect(
            probeFile,
            contentType: probe.contentType,
            parseSubsonicError: false,
          );
          expect(payloadIssue, isNull, reason: 'Unexpected non-media payload: $payloadIssue');

          final lyrics = await client.fetchLyricsResult(songId);
          expect(lyrics, isNotNull);
        }
      }, timeout: const Timeout(Duration(seconds: 60)));

      test('WebDAV read-only contract', () async {
        final client = WebDavClient(
          server: webdavServer,
          password: _webdavPass,
        );
        final conn = await client.testConnection();
        expect(conn.isSuccess, isTrue, reason: conn.message);

        final effectiveStartPath = conn.detectedCustomPath ?? '/';
        final rootItems = await client.listFiles('/');
        expect(rootItems, isA<List<WebDavFile>>());

        final audioFile = await _findFirstAudioFile(
          client,
          startPath: rootItems.isNotEmpty ? '/' : effectiveStartPath,
        );
        expect(audioFile, isNotNull, reason: 'Expected at least one audio file on WebDAV server');

        final fullUrl = client.buildFullUrl(audioFile!.path);
        final probe = await _httpRangeGet(
          fullUrl,
          headers: client.authHeaders,
          range: 'bytes=0-1023',
        );
        expect(probe.statusCode, anyOf(HttpStatus.ok, HttpStatus.partialContent));
        expect(probe.bytes, isNotEmpty);

        final virtualUri = RemoteMediaResolver.buildWebDavUri(webdavServer.id, audioFile.path);
        final resolved = await resolver.resolvePlayableSource(virtualUri);
        expect(resolved.uri, equals(client.buildStreamUrl(audioFile.path)));
        expect(resolved.headers?['Authorization'], isNotEmpty);
      }, timeout: const Timeout(Duration(seconds: 60)));

      test('SMB read-only contract & LocalStreamProxy end-to-end', () async {
        final client = SmbClient(
          server: smbServer,
          password: _smbPass,
        );
        final conn = await client.testConnection();
        expect(conn.isSuccess, isTrue, reason: conn.message);
        expect(conn.availableShares, isNotEmpty);
        for (final share in conn.availableShares!) {
          expect(share.endsWith(r'$'), isFalse, reason: 'Admin share should be filtered: $share');
        }

        final shareEntries = await client.listFiles('/');
        expect(shareEntries, isNotEmpty);

        final audioFile = await _findFirstAudioFile(client, startPath: '/');
        expect(audioFile, isNotNull, reason: 'Expected at least one audio file on SMB server');

        final (share, relPath) = RemoteMediaResolver.parseSmbParts(audioFile!.path);
        final size = await client.getFileSize(share, relPath);
        expect(size, greaterThan(0));

        final expectedLen = size < 512 ? size : 512;
        final directBytes = await client.readFileRange(
          share,
          relPath,
          offset: 0,
          length: expectedLen,
        );
        expect(directBytes.length, equals(expectedLen));

        final proxyUrl = await LocalStreamProxy.instance.buildSmbStreamUrl(
          serverId: smbServer.id,
          share: share,
          relativePath: relPath,
        );

        final head = await _httpHead(proxyUrl);
        expect(head.statusCode, HttpStatus.ok);
        expect(head.contentLength, equals(size));

        final rangeResp = await _httpRangeGet(
          proxyUrl,
          range: 'bytes=0-${expectedLen - 1}',
        );
        expect(rangeResp.statusCode, HttpStatus.partialContent);
        expect(rangeResp.bytes, equals(directBytes));
      }, timeout: const Timeout(Duration(seconds: 60)));
    },
  );
}

Future<WebDavFile?> _findFirstAudioFile(
  RemoteDirectoryClient client, {
  String startPath = '/',
  int maxDirs = 30,
  int maxDepth = 4,
}) async {
  final queue = Queue<({String path, int depth})>()
    ..add((path: startPath, depth: 0));
  final visited = <String>{};
  var listedCount = 0;

  while (queue.isNotEmpty && listedCount < maxDirs) {
    final current = queue.removeFirst();
    if (!visited.add(current.path)) continue;
    listedCount++;

    List<WebDavFile> items;
    try {
      items = await client.listFiles(current.path);
    } catch (e) {
      // On real SMB/WebDAV servers, individual shares or subfolders may deny access.
      if (current.depth > 0) {
        continue;
      }
      rethrow;
    }
    for (final item in items) {
      if (!item.isDirectory && item.isAudio) {
        return item;
      }
    }
    if (current.depth < maxDepth) {
      for (final item in items) {
        if (item.isDirectory && !visited.contains(item.path)) {
          queue.add((path: item.path, depth: current.depth + 1));
        }
      }
    }
  }
  return null;
}

Future<({int statusCode, String? contentType, Uint8List bytes})> _httpRangeGet(
  String url, {
  Map<String, String>? headers,
  required String range,
}) async {
  final httpClient = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  try {
    final request = await httpClient.getUrl(Uri.parse(url));
    headers?.forEach(request.headers.set);
    request.headers.set(HttpHeaders.rangeHeader, range);
    final response = await request.close();
    final bytes = await consolidateHttpClientResponseBytes(response);
    return (
      statusCode: response.statusCode,
      contentType: response.headers.value(HttpHeaders.contentTypeHeader),
      bytes: bytes,
    );
  } finally {
    httpClient.close(force: true);
  }
}

Future<({int statusCode, int contentLength})> _httpHead(String url) async {
  final httpClient = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  try {
    final request = await httpClient.headUrl(Uri.parse(url));
    final response = await request.close();
    await response.drain<void>();
    return (
      statusCode: response.statusCode,
      contentLength: response.contentLength,
    );
  } finally {
    httpClient.close(force: true);
  }
}

class _FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _FakePathProviderPlatform(this.tempDir);

  final Directory tempDir;

  @override
  Future<String?> getTemporaryPath() async => tempDir.path;

  @override
  Future<String?> getApplicationSupportPath() async => tempDir.path;

  @override
  Future<String?> getApplicationDocumentsPath() async => tempDir.path;
}
