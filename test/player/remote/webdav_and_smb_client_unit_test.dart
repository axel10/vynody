import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/remote/clients/webdav_client.dart';
import 'package:vynody/player/remote/remote_server_models.dart';

const String _davPropfindXml = '''<?xml version="1.0" encoding="utf-8"?>
<d:multistatus xmlns:d="DAV:">
  <d:response>
    <d:href>/dav/</d:href>
    <d:propstat>
      <d:prop>
        <d:resourcetype><d:collection/></d:resourcetype>
      </d:prop>
      <d:status>HTTP/1.1 200 OK</d:status>
    </d:propstat>
  </d:response>
  <d:response>
    <d:href>/dav/Music/</d:href>
    <d:propstat>
      <d:prop>
        <d:resourcetype><d:collection/></d:resourcetype>
        <d:displayname>Music</d:displayname>
      </d:prop>
      <d:status>HTTP/1.1 200 OK</d:status>
    </d:propstat>
  </d:response>
  <d:response>
    <d:href>/dav/song.flac</d:href>
    <d:propstat>
      <d:prop>
        <d:resourcetype/>
        <d:getcontentlength>4096</d:getcontentlength>
      </d:prop>
      <d:status>HTTP/1.1 200 OK</d:status>
    </d:propstat>
  </d:response>
</d:multistatus>''';

void main() {
  final server = RemoteServer(
    id: 'wd_unit',
    name: 'Test WebDAV',
    type: RemoteServerType.webdav,
    url: 'http://127.0.0.1:5244',
    username: 'admin',
    createdAt: DateTime(2026, 1, 1),
  );

  WebDavClient createClient(
    Future<ResponseBody> Function(RequestOptions options) handler, {
    String? customPath,
  }) {
    final dio = Dio();
    dio.httpClientAdapter = _MockHttpClientAdapter(handler);
    return WebDavClient(
      server: customPath == null ? server : server.copyWith(customPath: customPath),
      password: '123',
      customDio: dio,
    );
  }

  group('WebDavClient fallback & contract', () {
    for (final code in [405, 404]) {
      test('listFiles("/") falls back to /dav when server returns $code', () async {
        final paths = <String>[];
        final client = createClient((options) async {
          paths.add(options.uri.path);
          if (options.uri.path == '/' || options.uri.path.isEmpty) {
            return ResponseBody.fromString('not allowed', code);
          }
          if (options.uri.path == '/dav' || options.uri.path == '/dav/') {
            return ResponseBody.fromString(
              _davPropfindXml,
              207,
              headers: {
                Headers.contentTypeHeader: ['application/xml; charset=utf-8'],
              },
            );
          }
          return ResponseBody.fromString('unexpected', 500);
        });

        final items = await client.listFiles('/');
        expect(paths.first, anyOf('/', ''));
        expect(paths.last, anyOf('/dav', '/dav/'));
        expect(items.map((e) => e.path).toList(), containsAll(['/dav/Music', '/dav/song.flac']));
      });
    }

    test('listFiles("/music") rethrows WebDavException on 404 without /dav fallback', () async {
      final paths = <String>[];
      final client = createClient((options) async {
        paths.add(options.uri.path);
        return ResponseBody.fromString('missing', 404);
      });

      await expectLater(
        () => client.listFiles('/music'),
        throwsA(isA<WebDavException>()),
      );
      expect(paths, everyElement(isNot('/dav')));
      expect(paths, everyElement(isNot('/dav/')));
    });

    test('testConnection maps success (with detectedCustomPath) and failure', () async {
      final okClient = createClient((options) async {
        if (options.uri.path == '/' || options.uri.path.isEmpty) {
          return ResponseBody.fromString('method not allowed', 405);
        }
        return ResponseBody.fromString(
          _davPropfindXml,
          207,
          headers: {
            Headers.contentTypeHeader: ['application/xml; charset=utf-8'],
          },
        );
      });
      final okResult = await okClient.testConnection();
      expect(okResult.isSuccess, isTrue);
      expect(okResult.detectedCustomPath, '/dav');

      final failClient = createClient((options) async {
        return ResponseBody.fromString('unauthorized', 401);
      });
      final failResult = await failClient.testConnection();
      expect(failResult.isSuccess, isFalse);
      expect(failResult.message, isNotEmpty);
    });

    test('getFileContent returns text on 200 and null on error', () async {
      final okClient = createClient((options) async {
        return ResponseBody.fromString(
          '[00:01.00]Hello',
          200,
          headers: {
            Headers.contentTypeHeader: ['text/plain; charset=utf-8'],
          },
        );
      });
      expect(await okClient.getFileContent('/dav/song.lrc'), '[00:01.00]Hello');

      final errClient = createClient((options) async {
        return ResponseBody.fromString('not found', 404);
      });
      expect(await errClient.getFileContent('/dav/missing.lrc'), isNull);
    });
  });
}

class _MockHttpClientAdapter implements HttpClientAdapter {
  _MockHttpClientAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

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
