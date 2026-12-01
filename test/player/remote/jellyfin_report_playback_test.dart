import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/remote/clients/jellyfin_client.dart';
import 'package:vynody/player/remote/clients/remote_media_library_client.dart';
import 'package:vynody/player/remote/remote_server_models.dart';

class _StubHttpClientAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  _StubHttpClientAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Object data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

RemoteServer _makeServer(RemoteServerType type, String idSuffix) {
  return RemoteServer(
    id: 'test-report-playback-$idSuffix',
    name: type.displayName,
    type: type,
    url: 'http://127.0.0.1:8096',
    username: 'alice',
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  group('JellyfinClient.reportPlayback', () {
    test('submission: true calls POST /Users/{userId}/PlayedItems/{trackId} with datePlayed',
        () async {
      final requests =
          <({String method, String path, Map<String, String> query, Object? data})>[];
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        requests.add((
          method: options.method,
          path: options.uri.path,
          query: options.uri.queryParameters,
          data: options.data,
        ));
        if (options.uri.path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-1',
            'User': {'Id': 'user-1'},
          });
        }
        if (options.uri.path == '/Users/user-1/PlayedItems/track-123') {
          return _jsonResponse({});
        }
        return _jsonResponse({}, statusCode: 404);
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.jellyfin, 'sub-true'),
        password: 'secret',
        customDio: dio,
      );

      final playedAtMillis = DateTime.utc(2026, 12, 1, 11, 28, 28).millisecondsSinceEpoch;
      final ok = await client.reportPlayback(
        trackId: 'track-123',
        submission: true,
        positionMillis: 5000,
        playedAtMillis: playedAtMillis,
      );

      expect(ok, isTrue);
      final playedCall = requests.singleWhere(
        (r) =>
            r.method == 'POST' &&
            r.path == '/Users/user-1/PlayedItems/track-123',
      );
      expect(playedCall.query['datePlayed'], '2026-12-01T11:28:28.000Z');
      expect(
        requests.any((r) => r.path.contains('/Sessions/Playing')),
        isFalse,
      );
    });

    test('JellyfinMediaLibraryClient forwards playedAtMillis as datePlayed',
        () async {
      final queries = <Map<String, String>>[];
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        if (options.uri.path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-adapter',
            'User': {'Id': 'user-adapter'},
          });
        }
        if (options.uri.path == '/Users/user-adapter/PlayedItems/track-999') {
          queries.add(options.uri.queryParameters);
          return _jsonResponse({});
        }
        return _jsonResponse({}, statusCode: 404);
      });

      final server = _makeServer(RemoteServerType.jellyfin, 'adapter');
      final client = JellyfinClient(
        server: server,
        password: 'secret',
        customDio: dio,
      );
      final adapter = JellyfinMediaLibraryClient(
        client: client,
        server: server,
        password: 'secret',
      );

      final playedAtMillis = DateTime.utc(2026, 12, 1, 12, 0, 0).millisecondsSinceEpoch;
      final ok = await adapter.reportPlayback(
        trackId: 'track-999',
        submission: true,
        playedAtMillis: playedAtMillis,
      );

      expect(ok, isTrue);
      expect(queries.single['datePlayed'], '2026-12-01T12:00:00.000Z');
    });

    test('submission: false calls POST /Sessions/Playing with PositionTicks',
        () async {
      final requests = <({String method, String path, Object? data})>[];
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        requests.add((
          method: options.method,
          path: options.uri.path,
          data: options.data,
        ));
        if (options.uri.path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-2',
            'User': {'Id': 'user-2'},
          });
        }
        if (options.uri.path == '/Sessions/Playing') {
          return _jsonResponse({});
        }
        return _jsonResponse({}, statusCode: 404);
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.emby, 'sub-false'),
        password: 'secret',
        customDio: dio,
      );

      final ok = await client.reportPlayback(
        trackId: 'track-456',
        submission: false,
        positionMillis: 5000,
      );

      expect(ok, isTrue);
      final playingCall = requests.singleWhere(
        (r) => r.method == 'POST' && r.path == '/Sessions/Playing',
      );
      expect(playingCall.data, {
        'ItemId': 'track-456',
        'PositionTicks': 50000000,
        'PlayMethod': 'DirectStream',
      });
    });

    test('empty trackId returns false without issuing requests', () async {
      var requestCount = 0;
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        requestCount++;
        return _jsonResponse({});
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.jellyfin, 'empty-id'),
        password: 'secret',
        customDio: dio,
      );

      final ok = await client.reportPlayback(trackId: '   ');

      expect(ok, isFalse);
      expect(requestCount, 0);
    });

    test('returns false when server responds with error status', () async {
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        if (options.uri.path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-err',
            'User': {'Id': 'user-err'},
          });
        }
        return _jsonResponse({'Message': 'Server Error'}, statusCode: 500);
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.jellyfin, 'err'),
        password: 'secret',
        customDio: dio,
      );

      final ok = await client.reportPlayback(
        trackId: 'track-err',
        submission: true,
      );

      expect(ok, isFalse);
    });

    test('emby sends datePlayed in yyyyMMddHHmmss UTC format', () async {
      final queries = <Map<String, String>>[];
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        if (options.uri.path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-emby',
            'User': {'Id': 'user-emby'},
          });
        }
        if (options.uri.path == '/Users/user-emby/PlayedItems/track-emby') {
          queries.add(options.uri.queryParameters);
          return _jsonResponse({});
        }
        return _jsonResponse({}, statusCode: 404);
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.emby, 'emby-fmt'),
        password: 'secret',
        customDio: dio,
      );

      final playedAtMillis = DateTime.utc(2026, 12, 1, 11, 28, 28).millisecondsSinceEpoch;
      final ok = await client.reportPlayback(
        trackId: 'track-emby',
        submission: true,
        positionMillis: 5000,
        playedAtMillis: playedAtMillis,
      );

      expect(ok, isTrue);
      expect(queries.single['datePlayed'], '20261201112828');
    });

    test('jellyfin falls back to yyyyMMddHHmmss when ISO-8601 returns 500',
        () async {
      final datePlayedAttempts = <String?>[];
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        if (options.uri.path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-fallback',
            'User': {'Id': 'user-fallback'},
          });
        }
        if (options.uri.path == '/Users/user-fallback/PlayedItems/track-fb') {
          final dp = options.uri.queryParameters['datePlayed'];
          datePlayedAttempts.add(dp);
          if (dp != null && dp.contains('T')) {
            return _jsonResponse({'Message': 'Invalid DateTime'}, statusCode: 500);
          }
          return _jsonResponse({});
        }
        return _jsonResponse({}, statusCode: 404);
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.jellyfin, 'fb'),
        password: 'secret',
        customDio: dio,
      );

      final playedAtMillis = DateTime.utc(2026, 12, 1, 11, 28, 28).millisecondsSinceEpoch;
      final ok = await client.reportPlayback(
        trackId: 'track-fb',
        submission: true,
        playedAtMillis: playedAtMillis,
      );

      expect(ok, isTrue);
      expect(datePlayedAttempts, [
        '2026-12-01T11:28:28.000Z',
        '20261201112828',
      ]);
    });
  });

  group('JellyfinClient.getInsightSongs', () {
    test('requests UserDataPlayCount and UserDataLastPlayedDate fields for Emby',
        () async {
      final queries = <Map<String, String>>[];
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        if (options.uri.path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-insight',
            'User': {'Id': 'user-insight'},
          });
        }
        if (options.uri.path == '/Users/user-insight/Items') {
          queries.add(options.uri.queryParameters);
          return _jsonResponse({
            'Items': [
              {
                'Id': '84',
                'Name': 'Distance',
                'Type': 'Audio',
                'UserData': {
                  'PlayCount': 3,
                  'LastPlayedDate': '2026-12-01T06:42:00Z',
                  'Played': true,
                },
              },
            ],
          });
        }
        return _jsonResponse({}, statusCode: 404);
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.emby, 'insight'),
        password: 'secret',
        customDio: dio,
      );

      final songs = await client.getInsightSongs(
        sortBy: 'PlayCount',
        isPlayedOnly: true,
      );

      expect(queries.single['Fields'],
          'DateCreated,UserData,UserDataPlayCount,UserDataLastPlayedDate');
      expect(songs, hasLength(1));
      expect(songs.single['playCount'], 3);
      expect(songs.single['lastPlayed'], '2026-12-01T06:42:00Z');
    });
  });
}
