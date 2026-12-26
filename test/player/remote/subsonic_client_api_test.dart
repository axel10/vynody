import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/remote/clients/remote_media_library_client.dart';
import 'package:vynody/player/remote/clients/subsonic_client.dart';
import 'package:vynody/player/remote/remote_server_models.dart';

class _StubHttpClientAdapter implements HttpClientAdapter {
  _StubHttpClientAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      _handler(options);
}

ResponseBody _subsonicOk(Map<String, dynamic> payload) {
  return ResponseBody.fromString(
    jsonEncode({
      'subsonic-response': {
        'status': 'ok',
        'version': '1.16.1',
        'type': 'navidrome',
        'serverVersion': '0.65.0',
        ...payload,
      },
    }),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

ResponseBody _subsonicError(int code, String message) {
  return ResponseBody.fromString(
    jsonEncode({
      'subsonic-response': {
        'status': 'failed',
        'version': '1.16.1',
        'error': {'code': code, 'message': message},
      },
    }),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  final server = RemoteServer(
    id: 'navi-test-1',
    name: 'Navidrome Test',
    type: RemoteServerType.subsonic,
    url: 'https://navidrome.example.com',
    username: 'demo',
    maxBitRate: 320,
    createdAt: DateTime(2026, 1, 1),
  );

  group('SubsonicClient API coverage', () {
    test('testConnection parses serverVersion and scanStatus songCount',
        () async {
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          final path = options.uri.path;
          if (path.endsWith('/ping.view')) {
            return _subsonicOk({});
          }
          if (path.endsWith('/getScanStatus.view')) {
            return _subsonicOk({
              'scanStatus': {'scanning': false, 'count': 412},
            });
          }
          return _subsonicError(70, 'Unknown endpoint');
        });

      final client =
          SubsonicClient(server: server, password: 'demo', customDio: dio);
      final res = await client.testConnection();

      expect(res.isSuccess, isTrue);
      expect(res.serverVersion, '0.65.0 (API v1.16.1)');
      expect(res.songCount, 412);
      expect(res.albumCount, isNull);
    });

    test('testConnection returns failure when ping fails', () async {
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          return _subsonicError(40, 'Wrong username or password');
        });

      final client =
          SubsonicClient(server: server, password: 'bad', customDio: dio);
      final res = await client.testConnection();

      expect(res.isSuccess, isFalse);
      expect(res.message, 'Wrong username or password');
    });

    test('getArtists flattens index groups', () async {
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          return _subsonicOk({
            'artists': {
              'index': [
                {
                  'name': '2',
                  'artist': [
                    {'id': 'ar-1', 'name': '2 Mello', 'albumCount': 2},
                  ],
                },
                {
                  'name': 'F',
                  'artist': [
                    {'id': 'ar-2', 'name': 'Forget the Whale', 'albumCount': 1},
                  ],
                },
              ],
            },
          });
        });

      final client =
          SubsonicClient(server: server, password: 'demo', customDio: dio);
      final artists = await client.getArtists();

      expect(artists, hasLength(2));
      expect(artists[0]['name'], '2 Mello');
      expect(artists[1]['albumCount'], 1);
    });

    test('getArtist and getArtistInfo (with fallback to getArtistInfo.view)',
        () async {
      final called = <String>[];
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          final path = options.uri.path;
          called.add(path);
          if (path.endsWith('/getArtist.view')) {
            expect(options.uri.queryParameters['id'], 'ar-1');
            return _subsonicOk({
              'artist': {
                'id': 'ar-1',
                'name': '2 Mello',
                'albumCount': 1,
                'album': [
                  {'id': 'al-1', 'name': 'Sounds of Tokyo', 'songCount': 10},
                ],
              },
            });
          }
          if (path.endsWith('/getArtistInfo2.view')) {
            return _subsonicError(70, 'Not supported');
          }
          if (path.endsWith('/getArtistInfo.view')) {
            return _subsonicOk({
              'artistInfo': {'biography': 'Chiptune & Hip-Hop producer'},
            });
          }
          return _subsonicOk({});
        });

      final client =
          SubsonicClient(server: server, password: 'demo', customDio: dio);
      final artist = await client.getArtist('ar-1');
      final info = await client.getArtistInfo('ar-1');

      expect(artist?['name'], '2 Mello');
      expect((artist?['album'] as List).length, 1);
      expect(info?['biography'], 'Chiptune & Hip-Hop producer');
      expect(
        called,
        containsAllInOrder([
          '/rest/getArtist.view',
          '/rest/getArtistInfo2.view',
          '/rest/getArtistInfo.view',
        ]),
      );
    });

    test('getArtist resolves empty id via search3 preferring exact match',
        () async {
      final called = <String>[];
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          final path = options.uri.path;
          called.add(path);
          if (path.endsWith('/search3.view')) {
            final q = options.uri.queryParameters['query'];
            if (q == 'Missing Artist') {
              return _subsonicOk({'searchResult3': {}});
            }
            return _subsonicOk({
              'searchResult3': {
                'artist': [
                  {'id': 'ar-partial', 'name': 'Usher Tribute'},
                  {'id': 'ar-exact', 'name': 'usher'},
                ],
              },
            });
          }
          if (path.endsWith('/getArtist.view')) {
            expect(options.uri.queryParameters['id'], 'ar-exact');
            return _subsonicOk({
              'artist': {
                'id': 'ar-exact',
                'name': 'Usher',
                'album': [],
              },
            });
          }
          return _subsonicOk({});
        });

      final client =
          SubsonicClient(server: server, password: 'demo', customDio: dio);
      final adapter = SubsonicMediaLibraryClient(
        client: client,
        server: server,
        password: 'demo',
      );

      final artist = await adapter.getArtist('', artistName: 'Usher');
      expect(artist?['id'], 'ar-exact');
      expect(called, ['/rest/search3.view', '/rest/getArtist.view']);

      called.clear();
      final missing = await adapter.getArtist('', artistName: 'Missing Artist');
      expect(missing, isNull);
      expect(called, ['/rest/search3.view']);
    });

    test('getAlbumList handles list, single-map, and byYear params', () async {
      final queries = <Map<String, String>>[];
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          queries.add(options.uri.queryParameters);
          if (options.uri.queryParameters['type'] == 'byYear') {
            return _subsonicOk({
              'albumList2': {
                'album': {
                  'id': 'al-single',
                  'name': 'Single Album',
                  'songCount': 8,
                },
              },
            });
          }
          return _subsonicOk({
            'albumList2': {
              'album': [
                {'id': 'al-1', 'name': 'Alpha', 'songCount': 12},
                {'id': 'al-2', 'name': 'Beta', 'songCount': 5},
              ],
            },
          });
        });

      final client =
          SubsonicClient(server: server, password: 'demo', customDio: dio);

      final newest = await client.getAlbumList(type: 'newest', size: 20, offset: 5);
      expect(newest, hasLength(2));
      expect(queries.last['type'], 'newest');
      expect(queries.last['size'], '20');
      expect(queries.last['offset'], '5');

      final byYear = await client.getAlbumList(type: 'byYear');
      expect(byYear, hasLength(1));
      expect(byYear.first['id'], 'al-single');
      expect(queries.last['fromYear'], '3000');
      expect(queries.last['toYear'], '0');
    });

    test('getAlbum and getSong return normalized maps or null on error',
        () async {
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          final path = options.uri.path;
          if (path.endsWith('/getAlbum.view')) {
            return _subsonicOk({
              'album': {
                'id': 'al-1',
                'name': 'Man Outta Town',
                'songCount': 2,
                'song': [
                  {'id': 's-1', 'title': 'Track 1'},
                ],
              },
            });
          }
          if (path.endsWith('/getSong.view')) {
            if (options.uri.queryParameters['id'] == 'missing') {
              return _subsonicError(70, 'Song not found');
            }
            return _subsonicOk({
              'song': {'id': 's-1', 'title': 'Track 1', 'duration': 180},
            });
          }
          return _subsonicOk({});
        });

      final client =
          SubsonicClient(server: server, password: 'demo', customDio: dio);

      final album = await client.getAlbum('al-1');
      expect(album?['name'], 'Man Outta Town');
      expect((album?['song'] as List).first['id'], 's-1');

      final song = await client.getSong('s-1');
      expect(song?['title'], 'Track 1');

      final missing = await client.getSong('missing');
      expect(missing, isNull);
    });

    test('getGenres normalizes value/name and counts, getSongsByGenre parses songs',
        () async {
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          final path = options.uri.path;
          if (path.endsWith('/getGenres.view')) {
            return _subsonicOk({
              'genres': {
                'genre': [
                  {'value': 'Electronic', 'songCount': 73, 'albumCount': 10},
                  {'value': '  ', 'songCount': 1, 'albumCount': 1},
                  {'name': 'Jazz', 'songCount': 15, 'albumCount': 3},
                ],
              },
            });
          }
          if (path.endsWith('/getSongsByGenre.view')) {
            expect(options.uri.queryParameters['genre'], 'Electronic');
            expect(options.uri.queryParameters['count'], '50');
            expect(options.uri.queryParameters['offset'], '10');
            return _subsonicOk({
              'songsByGenre': {
                'song': [
                  {'id': 's-10', 'title': 'Synth Wave', 'genre': 'Electronic'},
                ],
              },
            });
          }
          return _subsonicOk({});
        });

      final client =
          SubsonicClient(server: server, password: 'demo', customDio: dio);

      final genres = await client.getGenres();
      expect(genres, [
        {
          'id': 'Electronic',
          'name': 'Electronic',
          'songCount': 73,
          'albumCount': 10,
          'coverArt': null,
        },
        {
          'id': 'Jazz',
          'name': 'Jazz',
          'songCount': 15,
          'albumCount': 3,
          'coverArt': null,
        },
      ]);

      final songs =
          await client.getSongsByGenre('Electronic', count: 50, offset: 10);
      expect(songs, hasLength(1));
      expect(songs.first['id'], 's-10');
    });

    test('getSongs uses search3 and falls back to getRandomSongs on failure',
        () async {
      var failSearch = false;
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          final path = options.uri.path;
          if (path.endsWith('/search3.view')) {
            if (failSearch) {
              return _subsonicError(0, 'search3 unavailable');
            }
            return _subsonicOk({
              'searchResult3': {
                'song': [
                  {'id': 's-1', 'title': 'Alpha Song'},
                ],
              },
            });
          }
          if (path.endsWith('/getRandomSongs.view')) {
            return _subsonicOk({
              'randomSongs': {
                'song': [
                  {'id': 's-rand', 'title': 'Random Song'},
                ],
              },
            });
          }
          return _subsonicOk({});
        });

      final client =
          SubsonicClient(server: server, password: 'demo', customDio: dio);

      final songs = await client.getSongs(query: '', count: 100, offset: 0);
      expect(songs.single['id'], 's-1');

      failSearch = true;
      final fallback = await client.getSongs(query: '', count: 25, offset: 0);
      expect(fallback.single['id'], 's-rand');
    });

    test('search returns searchResult3 with artists, albums, and songs',
        () async {
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          expect(options.uri.queryParameters['query'], 'whale');
          expect(options.uri.queryParameters['artistCount'], '10');
          expect(options.uri.queryParameters['albumCount'], '15');
          expect(options.uri.queryParameters['songCount'], '30');
          return _subsonicOk({
            'searchResult3': {
              'artist': [
                {'id': 'ar-1', 'name': 'Forget the Whale'},
              ],
              'album': [
                {'id': 'al-1', 'name': 'Man Outta Town'},
              ],
              'song': [
                {'id': 's-1', 'title': 'Man Outta Town'},
              ],
            },
          });
        });

      final client =
          SubsonicClient(server: server, password: 'demo', customDio: dio);
      final result = await client.search(
        'whale',
        artistCount: 10,
        albumCount: 15,
        songCount: 30,
      );

      expect((result['artist'] as List).length, 1);
      expect((result['album'] as List).length, 1);
      expect((result['song'] as List).length, 1);
    });

    test('playlist CRUD & reorderPlaylist via SubsonicMediaLibraryClient',
        () async {
      final calls = <({String path, Map<String, List<String>> queryAll})>[];
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          calls.add((
            path: options.uri.path,
            queryAll: options.uri.queryParametersAll,
          ));
          final path = options.uri.path;
          if (path.endsWith('/getPlaylists.view')) {
            return _subsonicOk({
              'playlists': {
                'playlist': [
                  {'id': 'pl-1', 'name': '2026-11-25', 'songCount': 6},
                ],
              },
            });
          }
          if (path.endsWith('/getPlaylist.view')) {
            return _subsonicOk({
              'playlist': {
                'id': 'pl-1',
                'name': '2026-11-25',
                'songCount': 1,
                'entry': [
                  {'id': 's-1', 'title': 'Track 1'},
                ],
              },
            });
          }
          if (path.endsWith('/createPlaylist.view')) {
            return _subsonicOk({
              'playlist': {
                'id': 'pl-new',
                'name': options.uri.queryParameters['name'] ?? 'Playlist',
              },
            });
          }
          if (path.endsWith('/updatePlaylist.view') ||
              path.endsWith('/deletePlaylist.view')) {
            return _subsonicOk({});
          }
          return _subsonicOk({});
        });

      final client =
          SubsonicClient(server: server, password: 'demo', customDio: dio);
      final adapter = SubsonicMediaLibraryClient(
        client: client,
        server: server,
        password: 'demo',
      );

      final playlists = await adapter.getPlaylists();
      expect(playlists.single['songCount'], 6);

      final detail = await adapter.getPlaylist('pl-1');
      expect((detail?['entry'] as List).single['id'], 's-1');

      final created = await adapter.createPlaylist(
        name: 'Roadtrip',
        songIds: const ['s-1', 's-2'],
      );
      expect(created?['id'], 'pl-new');
      expect(calls.last.queryAll['songId'], ['s-1', 's-2']);

      final updated = await adapter.updatePlaylist(
        playlistId: 'pl-new',
        name: 'Roadtrip v2',
        songIdsToAdd: const ['s-3'],
        songIndexesToRemove: const [0],
      );
      expect(updated, isTrue);
      expect(calls.last.queryAll['songIdToAdd'], ['s-3']);
      expect(calls.last.queryAll['songIndexToRemove'], ['0']);

      final reordered = await adapter.reorderPlaylist(
        playlistId: 'pl-new',
        orderedSongIds: const ['s-2', 's-1'],
        playlistName: 'Roadtrip v2',
      );
      expect(reordered, isTrue);
      expect(calls.last.path, '/rest/createPlaylist.view');
      expect(calls.last.queryAll['playlistId'], ['pl-new']);
      expect(calls.last.queryAll['songId'], ['s-2', 's-1']);

      final deleted = await adapter.deletePlaylist('pl-new');
      expect(deleted, isTrue);
      expect(calls.last.queryAll['id'], ['pl-new']);
    });

    test('getStarredSongs/Albums/Artists, star, unstar, and scrobble',
        () async {
      final calls = <({String path, Map<String, String> query})>[];
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          calls.add((path: options.uri.path, query: options.uri.queryParameters));
          final path = options.uri.path;
          if (path.endsWith('/getStarred2.view')) {
            return _subsonicOk({
              'starred2': {
                'song': [
                  {'id': 's-1', 'title': 'Starred Song'},
                ],
                'album': {'id': 'al-1', 'name': 'Starred Album'},
                'artist': [
                  {'id': 'ar-1', 'name': 'Starred Artist'},
                ],
              },
            });
          }
          if (path.endsWith('/star.view') ||
              path.endsWith('/unstar.view') ||
              path.endsWith('/scrobble.view')) {
            return _subsonicOk({});
          }
          return _subsonicOk({});
        });

      final client =
          SubsonicClient(server: server, password: 'demo', customDio: dio);
      final adapter = SubsonicMediaLibraryClient(
        client: client,
        server: server,
        password: 'demo',
      );

      expect((await adapter.getStarredSongs()).single['id'], 's-1');
      expect((await adapter.getStarredAlbums()).single['id'], 'al-1');
      expect((await adapter.getStarredArtists()).single['id'], 'ar-1');

      expect(await adapter.star(id: 's-1'), isTrue);
      expect(calls.last.path, '/rest/star.view');
      expect(calls.last.query['id'], 's-1');

      expect(await adapter.unstar(albumId: 'al-1'), isTrue);
      expect(calls.last.path, '/rest/unstar.view');
      expect(calls.last.query['albumId'], 'al-1');

      expect(await adapter.star(), isFalse);
      expect(await adapter.unstar(), isFalse);

      expect(
        await adapter.reportPlayback(
          trackId: 's-1',
          submission: true,
          playedAtMillis: 1733100000000,
        ),
        isTrue,
      );
      expect(calls.last.path, '/rest/scrobble.view');
      expect(calls.last.query['submission'], 'true');
      expect(calls.last.query['time'], '1733100000000');

      expect(await adapter.reportPlayback(trackId: '  '), isFalse);
    });

    test('buildStreamUrl transcodes to mp3 when maxBitRate > 0 and uses raw otherwise',
        () {
      final client = SubsonicClient(server: server, password: 'demo');
      final transcoded = Uri.parse(client.buildStreamUrl('s-1'));
      expect(transcoded.path, '/rest/stream');
      expect(transcoded.queryParameters['id'], 's-1');
      expect(transcoded.queryParameters['maxBitRate'], '320');
      expect(transcoded.queryParameters['format'], 'mp3');

      final rawOverride = Uri.parse(client.buildStreamUrl('s-1', maxBitRate: 0));
      expect(rawOverride.queryParameters['format'], 'raw');
      expect(rawOverride.queryParameters.containsKey('maxBitRate'), isFalse);

      final rawServer = server.copyWith(clearMaxBitRate: true);
      final rawClient = SubsonicClient(server: rawServer, password: 'demo');
      final raw = Uri.parse(rawClient.buildStreamUrl('s-1'));
      expect(raw.queryParameters['format'], 'raw');
      expect(raw.queryParameters.containsKey('maxBitRate'), isFalse);
    });
  });
}
