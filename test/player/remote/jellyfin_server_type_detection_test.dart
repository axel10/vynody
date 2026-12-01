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

RemoteServer _makeServer(RemoteServerType type) {
  return RemoteServer(
    id: 'test-srv-${type.name}',
    name: type.displayName,
    type: type,
    url: 'http://127.0.0.1:8096',
    username: 'alice',
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  group('JellyfinClient.detectServerTypeFromPublicInfo', () {
    test('detects Jellyfin from ProductName', () {
      expect(
        JellyfinClient.detectServerTypeFromPublicInfo({
          'ServerName': 'My Media',
          'Version': '10.9.11',
          'ProductName': 'Jellyfin Server',
          'StartupWizardCompleted': true,
          'Id': 'abc123',
        }),
        RemoteServerType.jellyfin,
      );
    });

    test('detects Emby from ProductName when present', () {
      expect(
        JellyfinClient.detectServerTypeFromPublicInfo({
          'ServerName': 'My Media',
          'Version': '4.8.10.0',
          'ProductName': 'Emby Server',
          'Id': 'abc123',
        }),
        RemoteServerType.emby,
      );
    });

    test('detects Emby from typical Emby public info without ProductName', () {
      expect(
        JellyfinClient.detectServerTypeFromPublicInfo({
          'LocalAddress': 'http://192.168.1.10:8096',
          'ServerName': 'Home Emby',
          'Version': '4.8.10.0',
          'Id': 'emby-server-id',
        }),
        RemoteServerType.emby,
      );
    });

    test('returns null for ambiguous or incomplete payloads', () {
      expect(JellyfinClient.detectServerTypeFromPublicInfo(const {}), isNull);
      expect(
        JellyfinClient.detectServerTypeFromPublicInfo({'Version': '1.0'}),
        isNull,
      );
      expect(
        JellyfinClient.detectServerTypeFromPublicInfo({
          'Version': '10.0.0',
          'Id': 'legacy',
          'StartupWizardCompleted': true,
        }),
        isNull,
      );
    });
  });

  group('JellyfinClient.testConnection server type mismatch detection', () {
    Dio buildMockDio({
      required Map<String, dynamic> publicInfo,
      int authStatusCode = 200,
    }) {
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        final path = options.uri.path;
        if (path.endsWith('/System/Info/Public')) {
          return _jsonResponse(publicInfo);
        }
        if (path.endsWith('/Users/AuthenticateByName')) {
          if (authStatusCode != 200) {
            return _jsonResponse({'error': 'Unauthorized'},
                statusCode: authStatusCode);
          }
          return _jsonResponse({
            'AccessToken': 'tok-123',
            'User': {'Id': 'usr-1'},
            'ServerId': 'srv-1',
          });
        }
        if (path.contains('/Items')) {
          return _jsonResponse({'Items': const [], 'TotalRecordCount': 42});
        }
        return _jsonResponse({}, statusCode: 404);
      });
      return dio;
    }

    test('reports Jellyfin when user selected Emby', () async {
      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.emby),
        password: 'secret',
        customDio: buildMockDio(
          publicInfo: {
            'ServerName': 'NAS',
            'Version': '10.10.0',
            'ProductName': 'Jellyfin Server',
            'StartupWizardCompleted': true,
            'Id': 'jf-1',
          },
        ),
      );

      final result = await client.testConnection();
      expect(result.isSuccess, isTrue);
      expect(result.detectedServerType, RemoteServerType.jellyfin);
      expect(result.songCount, 42);
    });

    test('reports Emby when user selected Jellyfin', () async {
      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.jellyfin),
        password: 'secret',
        customDio: buildMockDio(
          publicInfo: {
            'ServerName': 'NAS',
            'Version': '4.8.10.0',
            'Id': 'emby-1',
          },
        ),
      );

      final result = await client.testConnection();
      expect(result.isSuccess, isTrue);
      expect(result.detectedServerType, RemoteServerType.emby);
      expect(result.songCount, 42);
    });

    test('does not report mismatch when selected type matches server', () async {
      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.jellyfin),
        password: 'secret',
        customDio: buildMockDio(
          publicInfo: {
            'ServerName': 'NAS',
            'Version': '10.10.0',
            'ProductName': 'Jellyfin Server',
            'StartupWizardCompleted': true,
            'Id': 'jf-1',
          },
        ),
      );

      final result = await client.testConnection();
      expect(result.isSuccess, isTrue);
      expect(result.detectedServerType, isNull);
    });

    test('still reports mismatch when authentication fails', () async {
      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.emby),
        password: 'wrong',
        customDio: buildMockDio(
          publicInfo: {
            'ServerName': 'NAS',
            'Version': '10.10.0',
            'ProductName': 'Jellyfin Server',
            'StartupWizardCompleted': true,
            'Id': 'jf-1',
          },
          authStatusCode: 401,
        ),
      );

      final result = await client.testConnection();
      expect(result.isSuccess, isFalse);
      expect(result.detectedServerType, RemoteServerType.jellyfin);
    });
  });

  group('JellyfinClient.detectMismatchedServerType', () {
    test('returns detected type when server mismatches without calling auth', () async {
      var authCalled = false;
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        if (options.uri.path.endsWith('/System/Info/Public')) {
          return _jsonResponse({
            'ServerName': 'NAS',
            'Version': '10.10.0',
            'ProductName': 'Jellyfin Server',
            'StartupWizardCompleted': true,
            'Id': 'jf-1',
          });
        }
        if (options.uri.path.endsWith('/Users/AuthenticateByName')) {
          authCalled = true;
        }
        return _jsonResponse({}, statusCode: 404);
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.emby),
        password: '',
        customDio: dio,
      );

      expect(await client.detectMismatchedServerType(), RemoteServerType.jellyfin);
      expect(authCalled, isFalse);
    });

    test('returns null when server is unreachable or matches', () async {
      final offlineDio = Dio();
      offlineDio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        throw DioException.connectionTimeout(
          requestOptions: options,
          timeout: const Duration(seconds: 1),
        );
      });

      final offlineClient = JellyfinClient(
        server: _makeServer(RemoteServerType.emby),
        password: '',
        customDio: offlineDio,
      );
      expect(await offlineClient.detectMismatchedServerType(), isNull);
    });
  });
}
