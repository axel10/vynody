import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/remote/clients/jellyfin_client.dart';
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
    test('submission: true calls POST /Users/{userId}/PlayedItems/{trackId}',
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

      final ok = await client.reportPlayback(
        trackId: 'track-123',
        submission: true,
        positionMillis: 5000,
      );

      expect(ok, isTrue);
      expect(
        requests.any(
          (r) =>
              r.method == 'POST' &&
              r.path == '/Users/user-1/PlayedItems/track-123',
        ),
        isTrue,
      );
      expect(
        requests.any((r) => r.path.contains('/Sessions/Playing')),
        isFalse,
      );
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
  });
}
