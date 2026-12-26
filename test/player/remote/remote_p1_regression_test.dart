import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/lyrics/sources/media_server_capability_cache.dart';
import 'package:vynody/player/lyrics/sources/media_server_lyrics_result.dart';
import 'package:vynody/player/remote/clients/jellyfin_client.dart';
import 'package:vynody/player/remote/clients/smb_client.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/remote_server_riverpod.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final jfServer = RemoteServer(
    id: 'srv_jf_p1',
    name: 'Jellyfin P1',
    type: RemoteServerType.jellyfin,
    url: 'https://jf.example.com',
    username: 'alice',
    createdAt: DateTime.utc(2026, 1, 1),
  );

  setUp(() {
    JellyfinClient.invalidateSession(jfServer.id);
    MediaServerCapabilityCache.instance.clear(jfServer.id);
  });

  test('JellyfinClient.updatePlaylist removes items via DELETE entryIds',
      () async {
    final requests = <RequestOptions>[];
    final dio = Dio();
    dio.httpClientAdapter = _StubAdapter((options) async {
      requests.add(options);
      if (options.path.endsWith('/Users/AuthenticateByName')) {
        return ResponseBody.fromString(
          '{"AccessToken":"tok1","User":{"Id":"u1"},"ServerId":"s1"}',
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json']
          },
        );
      }
      if (options.method == 'GET' &&
          options.path.endsWith('/Playlists/pl1/Items')) {
        return ResponseBody.fromString(
          '{"Items":[{"Id":"song0","PlaylistItemId":"entry0"},{"Id":"song1","PlaylistItemId":"entry1"}]}',
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json']
          },
        );
      }
      if (options.method == 'DELETE' &&
          options.path.endsWith('/Playlists/pl1/Items')) {
        return ResponseBody.fromString('', 204);
      }
      return ResponseBody.fromString('{}', 404);
    });

    final client = JellyfinClient(
      server: jfServer,
      password: 'secret',
      customDio: dio,
    );
    final ok = await client.updatePlaylist(
      playlistId: 'pl1',
      songIndexesToRemove: [1],
    );

    expect(ok, isTrue);
    final deleteReq = requests.singleWhere((r) => r.method == 'DELETE');
    expect(deleteReq.path, endsWith('/Playlists/pl1/Items'));
    expect(deleteReq.queryParameters['entryIds'], 'entry1');
  });

  test('JellyfinClient.fetchLyricsResult 404 does not poison server capability',
      () async {
    var lyricsCalls = 0;
    final dio = Dio();
    dio.httpClientAdapter = _StubAdapter((options) async {
      if (options.path.endsWith('/Users/AuthenticateByName')) {
        return ResponseBody.fromString(
          '{"AccessToken":"tok1","User":{"Id":"u1"},"ServerId":"s1"}',
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json']
          },
        );
      }
      if (options.path.endsWith('/Audio/t1/Lyrics')) {
        lyricsCalls++;
        return ResponseBody.fromString('Not found', 404);
      }
      if (options.path.endsWith('/Audio/t2/Lyrics')) {
        lyricsCalls++;
        return ResponseBody.fromString(
          '{"Lyrics":"[00:00.00]Hello"}',
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json']
          },
        );
      }
      return ResponseBody.fromString('{}', 404);
    });

    final client = JellyfinClient(
      server: jfServer,
      password: 'secret',
      customDio: dio,
    );

    final first = await client.fetchLyricsResult('t1');
    expect(first.status, MediaServerLyricsStatus.absent);
    expect(
      MediaServerCapabilityCache.instance.isUnsupported(
        jfServer.id,
        MediaServerCapabilityCache.jellyfinLyricsEndpoint,
      ),
      isFalse,
    );

    final second = await client.fetchLyricsResult('t2');
    expect(second.status, MediaServerLyricsStatus.hit);
    expect(lyricsCalls, 2);
  });

  test('SmbClient parses IPv4, IPv6, and custom ports properly', () {
    SmbClient makeClient(String url) => SmbClient(
          server: RemoteServer(
            id: 'srv_smb',
            name: 'SMB',
            type: RemoteServerType.smb,
            url: url,
            username: 'alice',
            createdAt: DateTime.utc(2026, 1, 1),
          ),
          password: 'pw',
        );

    final v4 = makeClient('smb://192.168.1.10:4450/music');
    expect(v4.host, '192.168.1.10');
    expect(v4.port, 4450);

    final v6Port = makeClient('smb://[::1]:4455/share');
    expect(v6Port.host, '::1');
    expect(v6Port.port, 4455);

    final bareV6 = makeClient('fe80::1');
    expect(bareV6.host, 'fe80::1');
    expect(bareV6.port, isNull);
  });

  test('ActiveRemoteSession.copyWith can clear webDavHighlightedSongPath', () {
    final session = ActiveRemoteSession(
      server: jfServer,
      password: 'pw',
      webDavHighlightedSongPath: '/Music/a.flac',
    );
    final cleared = session.copyWith(clearWebDavHighlightedSongPath: true);
    expect(cleared.webDavHighlightedSongPath, isNull);
  });
}
