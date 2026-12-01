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
    id: 'test-genres-$idSuffix',
    name: type.displayName,
    type: type,
    url: 'http://127.0.0.1:8097',
    username: 'alice',
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  group('JellyfinClient.getGenres', () {
    test('Emby server fetches /MusicGenres and populates missing songCount',
        () async {
      final requestedPaths = <String>[];
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        final path = options.uri.path;
        requestedPaths.add(path);
        if (path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-emby',
            'User': {'Id': 'user-emby'},
          });
        }
        if (path.endsWith('/MusicGenres')) {
          return _jsonResponse({
            'Items': [
              {
                'Id': '358',
                'Name': 'Pop',
                'Type': 'MusicGenre',
                'ImageTags': {},
              },
              {
                'Id': '380',
                'Name': 'Rock',
                'Type': 'MusicGenre',
                'ImageTags': {'Primary': 'tag-1'},
              },
            ],
          });
        }
        if (path.endsWith('/Users/user-emby/Items')) {
          final genreId = options.queryParameters['GenreIds'];
          expect(options.queryParameters['Limit'], 0);
          expect(options.queryParameters['IncludeItemTypes'], 'Audio');
          if (genreId == '358') {
            return _jsonResponse({'Items': [], 'TotalRecordCount': 99});
          }
          if (genreId == '380') {
            return _jsonResponse({'Items': [], 'TotalRecordCount': 42});
          }
        }
        return _jsonResponse({'Items': []});
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.emby, 'emby-1'),
        password: '123',
        customDio: dio,
      );

      final genres = await client.getGenres();

      expect(requestedPaths, isNot(contains('/Genres')));
      expect(requestedPaths, contains('/MusicGenres'));
      expect(genres, [
        {
          'id': '358',
          'name': 'Pop',
          'songCount': 99,
          'albumCount': 0,
          'coverArt': null,
        },
        {
          'id': '380',
          'name': 'Rock',
          'songCount': 42,
          'albumCount': 0,
          'coverArt': '380',
        },
      ]);
    });

    test('Jellyfin server uses /MusicGenres counts without extra item queries',
        () async {
      final requestedPaths = <String>[];
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        final path = options.uri.path;
        requestedPaths.add(path);
        if (path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-jf',
            'User': {'Id': 'user-jf'},
          });
        }
        if (path.endsWith('/MusicGenres')) {
          return _jsonResponse({
            'Items': [
              {
                'Id': 'g-1',
                'Name': 'Jazz',
                'SongCount': 18,
                'AlbumCount': 3,
                'ImageTags': {},
              },
            ],
          });
        }
        return _jsonResponse({'Items': []});
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.jellyfin, 'jf-1'),
        password: '123',
        customDio: dio,
      );

      final genres = await client.getGenres();

      expect(requestedPaths, contains('/MusicGenres'));
      expect(requestedPaths, isNot(contains('/Genres')));
      expect(requestedPaths, isNot(contains('/Users/user-jf/Items')));
      expect(genres, [
        {
          'id': 'g-1',
          'name': 'Jazz',
          'songCount': 18,
          'albumCount': 3,
          'coverArt': null,
        },
      ]);
    });

    test('Jellyfin falls back to /Genres when /MusicGenres returns empty',
        () async {
      final requestedPaths = <String>[];
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        final path = options.uri.path;
        requestedPaths.add(path);
        if (path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-fb',
            'User': {'Id': 'user-fb'},
          });
        }
        if (path.endsWith('/MusicGenres')) {
          return _jsonResponse({'Items': []});
        }
        if (path.endsWith('/Genres')) {
          return _jsonResponse({
            'Items': [
              {
                'Id': '10',
                'Name': 'Soul',
                'SongCount': 7,
                'AlbumCount': 2,
                'ImageTags': {},
              },
            ],
          });
        }
        return _jsonResponse({'Items': []});
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.jellyfin, 'fb-1'),
        password: '123',
        customDio: dio,
      );

      final genres = await client.getGenres();

      expect(requestedPaths, containsAll(['/MusicGenres', '/Genres']));
      expect(genres, [
        {
          'id': '10',
          'name': 'Soul',
          'songCount': 7,
          'albumCount': 2,
          'coverArt': null,
        },
      ]);
    });

    test('keeps songCount 0 when individual count query fails', () async {
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        final path = options.uri.path;
        if (path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-err',
            'User': {'Id': 'user-err'},
          });
        }
        if (path.endsWith('/MusicGenres')) {
          return _jsonResponse({
            'Items': [
              {'Id': '1', 'Name': 'Blues', 'ImageTags': {}},
            ],
          });
        }
        if (path.endsWith('/Users/user-err/Items')) {
          return _jsonResponse({'error': 'fail'}, statusCode: 500);
        }
        return _jsonResponse({'Items': []});
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.emby, 'err-1'),
        password: '123',
        customDio: dio,
      );

      final genres = await client.getGenres();
      expect(genres, [
        {
          'id': '1',
          'name': 'Blues',
          'songCount': 0,
          'albumCount': 0,
          'coverArt': null,
        },
      ]);
    });

    test('requests Audio-only genres and filters out confirmed 0-song genres',
        () async {
      final includeItemTypesByPath = <String, Object?>{};
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        final path = options.uri.path;
        if (path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-zero',
            'User': {'Id': 'user-zero'},
          });
        }
        if (path.endsWith('/MusicGenres')) {
          includeItemTypesByPath['/MusicGenres'] =
              options.queryParameters['includeItemTypes'];
          return _jsonResponse({
            'Items': [
              {
                'Id': 'g-ok',
                'Name': 'Pop',
                'SongCount': 12,
                'AlbumCount': 2,
                'ImageTags': {},
              },
              {
                'Id': 'g-zero',
                'Name': 'electronic',
                'SongCount': 0,
                'AlbumCount': 7,
                'ImageTags': {},
              },
              {
                'Id': 'g-missing-zero',
                'Name': 'trip hop',
                'ImageTags': {},
              },
            ],
          });
        }
        if (path.endsWith('/Users/user-zero/Items')) {
          return _jsonResponse({'Items': [], 'TotalRecordCount': 0});
        }
        return _jsonResponse({'Items': []});
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.jellyfin, 'zero-1'),
        password: '123',
        customDio: dio,
      );

      final genres = await client.getGenres();

      expect(includeItemTypesByPath['/MusicGenres'], 'Audio');
      expect(genres, [
        {
          'id': 'g-ok',
          'name': 'Pop',
          'songCount': 12,
          'albumCount': 2,
          'coverArt': null,
        },
      ]);
    });
  });

  group('JellyfinClient authentication concurrency and 401 retry', () {
    test('deduplicates concurrent authenticate() calls', () async {
      var authCalls = 0;
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        if (options.uri.path.endsWith('/Users/AuthenticateByName')) {
          authCalls++;
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return _jsonResponse({
            'AccessToken': 'tok-shared',
            'User': {'Id': 'user-concurrent'},
          });
        }
        return _jsonResponse({'Items': []});
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.jellyfin, 'concurrent-1'),
        password: '123',
        customDio: dio,
      );

      final sessions = await Future.wait([
        client.authenticate(),
        client.authenticate(),
        client.authenticate(),
      ]);

      expect(authCalls, 1);
      expect(sessions.map((s) => s.token).toSet(), {'tok-shared'});
    });

    test('401 retry strips stale token on re-auth and converts persistent 401 to JellyfinException',
        () async {
      var authCalls = 0;
      final authHeaderTokens = <String?>[];
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        final path = options.uri.path;
        if (path.endsWith('/Users/AuthenticateByName')) {
          authCalls++;
          authHeaderTokens.add(options.headers['X-Emby-Token'] as String?);
          return _jsonResponse({
            'AccessToken': 'tok-fresh-$authCalls',
            'User': {'Id': 'user-401'},
          });
        }
        if (path.endsWith('/MusicGenres')) {
          return _jsonResponse({'error': 'Unauthorized'}, statusCode: 401);
        }
        return _jsonResponse({'Items': []});
      });

      final client = JellyfinClient(
        server: _makeServer(RemoteServerType.jellyfin, 'retry-401'),
        password: '123',
        customDio: dio,
      );

      await expectLater(
        client.getGenres(),
        throwsA(isA<JellyfinException>().having((e) => e.code, 'code', 401)),
      );
      expect(authCalls, 2);
      // Both initial auth and forced re-auth must not carry stale X-Emby-Token
      expect(authHeaderTokens, [null, null]);
    });
  });
}
