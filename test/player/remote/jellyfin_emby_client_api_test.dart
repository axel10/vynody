import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/remote/clients/jellyfin_client.dart';
import 'package:vynody/player/remote/clients/remote_media_library_client.dart';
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

ResponseBody _jsonResponse(Object data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

ResponseBody _bytesResponse(List<int> bytes, {int statusCode = 200}) {
  return ResponseBody.fromBytes(bytes, statusCode);
}

void main() {
  RemoteServer makeServer(RemoteServerType type, String id) => RemoteServer(
        id: id,
        name: type.displayName,
        type: type,
        url: type == RemoteServerType.emby
            ? 'http://127.0.0.1:8097'
            : 'http://127.0.0.1:8096',
        username: type == RemoteServerType.emby ? 'Administrator' : 'admin',
        maxBitRate: 320,
        createdAt: DateTime(2026, 1, 1),
      );

  group('Jellyfin & Emby URL builders & cover bytes', () {
    test('buildStreamUrl and buildCoverArtUrl respect Jellyfin vs Emby baseUrl',
        () {
      final jfClient = JellyfinClient(
        server: makeServer(RemoteServerType.jellyfin, 'jf-url-1'),
        password: '123',
      );
      final embyWithPathServer = RemoteServer(
        id: 'emby-url-1',
        name: 'Emby',
        type: RemoteServerType.emby,
        url: 'http://127.0.0.1:8097/emby',
        username: 'Administrator',
        maxBitRate: 320,
        createdAt: DateTime(2026, 1, 1),
      );
      final embyClient = JellyfinClient(
        server: embyWithPathServer,
        password: '123',
      );

      final jfStream = Uri.parse(jfClient.buildStreamUrl('song-1'));
      expect(jfStream.path, '/Audio/song-1/stream');
      expect(jfStream.queryParameters['static'], 'false');
      expect(jfStream.queryParameters['maxStreamingBitrate'], '320000');
      expect(jfStream.queryParameters['audioCodec'], 'mp3');
      expect(jfStream.queryParameters['container'], 'mp3');

      final jfOverrideRaw =
          Uri.parse(jfClient.buildStreamUrl('song-1', maxBitRate: 0));
      expect(jfOverrideRaw.queryParameters['static'], 'true');
      expect(jfOverrideRaw.queryParameters.containsKey('audioCodec'), isFalse);

      final jfRawStream = Uri.parse(jfClient.buildRawStreamUrl('song-1'));
      expect(jfRawStream.path, '/Audio/song-1/stream');
      expect(jfRawStream.queryParameters['static'], 'true');

      final embyStream = Uri.parse(embyClient.buildStreamUrl('song-1'));
      expect(embyStream.path, '/emby/Audio/song-1/stream');
      expect(embyStream.queryParameters['audioCodec'], 'mp3');
      expect(embyStream.queryParameters['container'], 'mp3');

      final jfCover = Uri.parse(jfClient.buildCoverArtUrl('alb-1', size: 400));
      expect(jfCover.path, '/Items/alb-1/Images/Primary');
      expect(jfCover.queryParameters['maxWidth'], '400');

      final embyCover =
          Uri.parse(embyClient.buildCoverArtUrl('alb-1', size: 250));
      expect(embyCover.path, '/emby/Items/alb-1/Images/Primary');
      expect(embyCover.queryParameters['maxWidth'], '250');
    });

    test('getCoverArtBytes returns bytes on 200 and null on error', () async {
      var fail = false;
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          if (fail) {
            return _jsonResponse({'Error': 'Not found'}, statusCode: 404);
          }
          expect(options.uri.path, '/Items/alb-1/Images/Primary');
          expect(options.uri.queryParameters['maxWidth'], '300');
          return _bytesResponse([0x89, 0x50, 0x4E, 0x47]);
        });

      final client = JellyfinClient(
        server: makeServer(RemoteServerType.jellyfin, 'jf-cover-1'),
        password: '123',
        customDio: dio,
      );

      final bytes = await client.getCoverArtBytes('alb-1');
      expect(bytes, [0x89, 0x50, 0x4E, 0x47]);

      fail = true;
      expect(await client.getCoverArtBytes('alb-1'), isNull);
    });
  });

  group('Jellyfin & Emby library read APIs', () {
    test('getArtists, getArtistInfo, getAlbum, getSong, getSongs, getRandomSongs',
        () async {
      final queries = <({String path, Map<String, String> query})>[];
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          final path = options.uri.path;
          queries.add((path: path, query: options.uri.queryParameters));

          if (path.endsWith('/Users/AuthenticateByName')) {
            return _jsonResponse({
              'AccessToken': 'tok-1',
              'User': {'Id': 'u-1'},
            });
          }
          if (path == '/Artists') {
            return _jsonResponse({
              'Items': [
                {
                  'Id': 'ar-1',
                  'Name': '*Luna',
                  'AlbumCount': 3,
                  'SongCount': 24,
                  'ImageTags': {'Primary': 'img-1'},
                },
              ],
            });
          }
          if (path == '/Users/u-1/Items/ar-1') {
            return _jsonResponse({
              'Id': 'ar-1',
              'Name': '*Luna',
              'Overview': 'Vocaloid producer',
              'ProviderIds': {'MusicBrainzArtist': 'mbid-123'},
            });
          }
          if (path == '/Users/u-1/Items/al-1') {
            return _jsonResponse({
              'Id': 'al-1',
              'Name': '8701',
              'AlbumArtist': 'Usher',
              'ProductionYear': 2001,
              'Genres': ['R&B'],
              'ImageTags': {'Primary': 'alb-tag'},
            });
          }
          if (path == '/Users/u-1/Items/s-1') {
            return _jsonResponse({
              'Id': 's-1',
              'Name': 'Alone Again',
              'Artists': ['The Weeknd'],
              'Album': 'After Hours',
              'AlbumId': 'al-ah',
              'RunTimeTicks': 2500000000,
              'IndexNumber': 1,
            });
          }
          if (path == '/Users/u-1/Items') {
            final q = options.uri.queryParameters;
            if (q['ParentId'] == 'al-1') {
              return _jsonResponse({
                'Items': [
                  {
                    'Id': 's-1',
                    'Name': 'Intro',
                    'AlbumId': 'al-1',
                    'RunTimeTicks': 900000000,
                  },
                  {
                    'Id': 's-2',
                    'Name': 'Track 2',
                    'AlbumId': 'al-1',
                    'RunTimeTicks': 1800000000,
                  },
                ],
              });
            }
            if (q['GenreIds'] == 'g-rnb') {
              return _jsonResponse({
                'Items': [
                  {'Id': 's-rnb', 'Name': 'R&B Track'},
                ],
              });
            }
            if (q['IncludeItemTypes'] == 'Audio') {
              return _jsonResponse({
                'Items': [
                  {'Id': 's-10', 'Name': 'Queried Song'},
                ],
              });
            }
          }
          return _jsonResponse({'Items': []});
        });

      final client = JellyfinClient(
        server: makeServer(RemoteServerType.jellyfin, 'jf-read-1'),
        password: '123',
        customDio: dio,
      );

      final artists = await client.getArtists();
      expect(artists.single['id'], 'ar-1');
      expect(artists.single['albumCount'], 3);
      expect(artists.single['songCount'], 24);

      final info = await client.getArtistInfo('ar-1');
      expect(info?['biography'], 'Vocaloid producer');
      expect(info?['musicBrainzId'], 'mbid-123');

      final album = await client.getAlbum('al-1');
      expect(album?['name'], '8701');
      expect(album?['songCount'], 2);
      expect((album?['song'] as List).length, 2);

      final song = await client.getSong('s-1');
      expect(song?['title'], 'Alone Again');
      expect(song?['duration'], 250);

      final songs = await client.getSongs(query: 'Alone', count: 50, offset: 10);
      expect(songs.single['id'], 's-10');
      expect(queries.last.query['SearchTerm'], 'Alone');
      expect(queries.last.query['StartIndex'], '10');
      expect(queries.last.query['Limit'], '50');

      final randomSongs = await client.getRandomSongs(size: 30);
      expect(randomSongs.single['id'], 's-10');
      expect(queries.last.query['SortBy'], 'Random');
      expect(queries.last.query['Limit'], '30');

      final genreSongs =
          await client.getSongsByGenre('g-rnb', count: 25, offset: 5);
      expect(genreSongs.single['id'], 's-rnb');
      expect(queries.last.query['GenreIds'], 'g-rnb');
    });

    test('getArtist prefers exact match and returns null when unresolved',
        () async {
      final calls = <Map<String, String>>[];
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          final path = options.uri.path;
          if (path.endsWith('/Users/AuthenticateByName')) {
            return _jsonResponse({
              'AccessToken': 'tok-1',
              'User': {'Id': 'u-1'},
            });
          }
          if (path == '/Users/u-1/Items') {
            final q = options.uri.queryParameters;
            calls.add(q);
            if (q['IncludeItemTypes'] == 'MusicArtist') {
              if (q['SearchTerm'] == 'USHER, Lil Jon, Ludacris') {
                return _jsonResponse({'Items': []});
              }
              return _jsonResponse({
                'Items': [
                  {'Id': 'ar-partial', 'Name': 'Usher Tribute'},
                  {'Id': 'ar-exact', 'Name': 'USHER'},
                ],
              });
            }
            if (q['IncludeItemTypes'] == 'MusicAlbum') {
              expect(q['ArtistIds'], 'ar-exact');
              return _jsonResponse({'Items': []});
            }
            if (q['IncludeItemTypes'] == 'Audio') {
              expect(q['ArtistIds'], 'ar-exact');
              return _jsonResponse({'Items': []});
            }
          }
          if (path == '/Users/u-1/Items/ar-exact') {
            return _jsonResponse({'Id': 'ar-exact', 'Name': 'USHER'});
          }
          return _jsonResponse({'Items': []});
        });

      final client = JellyfinClient(
        server: makeServer(RemoteServerType.jellyfin, 'jf-artist-resolve'),
        password: '123',
        customDio: dio,
      );

      final resolved = await client.getArtist('', artistName: 'Usher');
      expect(resolved?['id'], 'ar-exact');
      expect(resolved?['name'], 'USHER');

      calls.clear();
      final missing =
          await client.getArtist('', artistName: 'USHER, Lil Jon, Ludacris');
      expect(missing, isNull);
      // Must not issue unfiltered MusicAlbum / Audio requests.
      expect(
        calls.where((q) =>
            q['IncludeItemTypes'] == 'MusicAlbum' ||
            q['IncludeItemTypes'] == 'Audio'),
        isEmpty,
      );
    });

    test('getAlbumList supports alphabeticalByName, newest, byYear, and random',
        () async {
      final queries = <Map<String, String>>[];
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          if (options.uri.path.endsWith('/Users/AuthenticateByName')) {
            return _jsonResponse({
              'AccessToken': 'tok-emby',
              'User': {'Id': 'u-emby'},
            });
          }
          queries.add(options.uri.queryParameters);
          return _jsonResponse({
            'Items': [
              {'Id': 'al-2354', 'Name': 'Magical Mirai 2015', 'ProductionYear': 2015},
            ],
          });
        });

      final client = JellyfinClient(
        server: makeServer(RemoteServerType.emby, 'emby-albums-1'),
        password: '123',
        customDio: dio,
      );

      await client.getAlbumList(type: 'alphabeticalByName', size: 100, offset: 0);
      expect(queries.last['SortBy'], 'SortName');
      expect(queries.last['SortOrder'], 'Ascending');

      await client.getAlbumList(type: 'newest', size: 20);
      expect(queries.last['SortBy'], 'DateCreated');
      expect(queries.last['SortOrder'], 'Descending');

      await client.getAlbumList(type: 'byYear', fromYear: 2015, toYear: 2020);
      expect(queries.last['SortBy'], 'PremiereDate,ProductionYear');
      expect(queries.last['SortOrder'], 'Descending');

      await client.getAlbumList(type: 'random', size: 15);
      expect(queries.last['SortBy'], 'Random');
    });

    test('getPlaylists, getPlaylist, movePlaylistItem, deletePlaylist, and reorderPlaylist',
        () async {
      final calls = <({String method, String path})>[];
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          calls.add((method: options.method, path: options.uri.path));
          final path = options.uri.path;
          if (path.endsWith('/Users/AuthenticateByName')) {
            return _jsonResponse({
              'AccessToken': 'tok-1',
              'User': {'Id': 'u-1'},
            });
          }
          if (path == '/Users/u-1/Items' &&
              options.uri.queryParameters['IncludeItemTypes'] == 'Playlist') {
            return _jsonResponse({
              'Items': [
                {
                  'Id': 'pl-1',
                  'Name': 'Favorites Mix',
                  'ChildCount': 5,
                  'RunTimeTicks': 15000000000,
                },
              ],
            });
          }
          if (path == '/Playlists/pl-1/Items') {
            return _jsonResponse({
              'Items': [
                {'Id': 's-1', 'Name': 'Track 1', 'RunTimeTicks': 1200000000},
              ],
            });
          }
          if (path == '/Playlists/pl-1/Items/s-1/Move/2' &&
              options.method == 'POST') {
            return _jsonResponse({}, statusCode: 204);
          }
          if (path == '/Items/pl-1' && options.method == 'DELETE') {
            return _jsonResponse({}, statusCode: 204);
          }
          return _jsonResponse({}, statusCode: 404);
        });

      final server = makeServer(RemoteServerType.jellyfin, 'jf-pl-1');
      final client =
          JellyfinClient(server: server, password: '123', customDio: dio);
      final adapter = JellyfinMediaLibraryClient(
        client: client,
        server: server,
        password: '123',
      );

      final playlists = await adapter.getPlaylists();
      expect(playlists.single['id'], 'pl-1');
      expect(playlists.single['songCount'], 5);
      expect(playlists.single['duration'], 1500);

      final detail = await adapter.getPlaylist('pl-1');
      expect((detail?['entry'] as List).single['id'], 's-1');

      final moved = await adapter.reorderPlaylist(
        playlistId: 'pl-1',
        orderedSongIds: const ['s-2', 's-1'],
        movedSongId: 's-1',
        newIndex: 2,
      );
      expect(moved, isTrue);
      expect(calls.last.path, '/Playlists/pl-1/Items/s-1/Move/2');

      // Missing movedSongId/newIndex returns false cleanly
      expect(
        await adapter.reorderPlaylist(
          playlistId: 'pl-1',
          orderedSongIds: const ['s-1'],
        ),
        isFalse,
      );

      final deleted = await adapter.deletePlaylist('pl-1');
      expect(deleted, isTrue);
      expect(calls.last.method, 'DELETE');
      expect(calls.last.path, '/Items/pl-1');
    });

    test('search handles blank queries and aggregates artists/albums/songs',
        () async {
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          final path = options.uri.path;
          if (path.endsWith('/Users/AuthenticateByName')) {
            return _jsonResponse({
              'AccessToken': 'tok-1',
              'User': {'Id': 'u-1'},
            });
          }
          if (path == '/Artists') {
            return _jsonResponse({
              'Items': [
                {'Id': 'ar-1', 'Name': 'Usher', 'AlbumCount': 2},
              ],
            });
          }
          if (path == '/Users/u-1/Items') {
            final type = options.uri.queryParameters['IncludeItemTypes'];
            if (type == 'MusicAlbum') {
              return _jsonResponse({
                'Items': [
                  {'Id': 'al-1', 'Name': '8701'},
                ],
              });
            }
            if (type == 'Audio') {
              return _jsonResponse({
                'Items': [
                  {'Id': 's-1', 'Name': 'U Remind Me'},
                ],
              });
            }
          }
          return _jsonResponse({'Items': []});
        });

      final client = JellyfinClient(
        server: makeServer(RemoteServerType.jellyfin, 'jf-search-1'),
        password: '123',
        customDio: dio,
      );

      final empty = await client.search('   ');
      expect(empty['song'], isEmpty);
      expect(empty['album'], isEmpty);
      expect(empty['artist'], isEmpty);

      final res = await client.search('Usher');
      expect((res['artist'] as List).single['name'], 'Usher');
      expect((res['album'] as List).single['name'], '8701');
      expect((res['song'] as List).single['title'], 'U Remind Me');
    });

    test('star, unstar, and getStarredSongs/Albums/Artists (with deduplication)',
        () async {
      final calls = <({String method, String path})>[];
      final dio = Dio()
        ..httpClientAdapter = _StubHttpClientAdapter((options) async {
          calls.add((method: options.method, path: options.uri.path));
          final path = options.uri.path;
          if (path.endsWith('/Users/AuthenticateByName')) {
            return _jsonResponse({
              'AccessToken': 'tok-1',
              'User': {'Id': 'u-1'},
            });
          }
          if (path.startsWith('/Users/u-1/FavoriteItems/')) {
            return _jsonResponse({});
          }
          if (path == '/Users/u-1/Items' &&
              options.uri.queryParameters['Filters'] == 'IsFavorite') {
            final type = options.uri.queryParameters['IncludeItemTypes'];
            if (type == 'Audio') {
              return _jsonResponse({
                'Items': [
                  {'Id': 's-fav', 'Name': 'Fav Song'},
                ],
              });
            }
            if (type == 'MusicAlbum') {
              return _jsonResponse({
                'Items': [
                  {'Id': 'al-fav', 'Name': 'Fav Album'},
                ],
              });
            }
            if (type == 'MusicArtist') {
              return _jsonResponse({
                'Items': [
                  {'Id': 'ar-fav-1', 'Name': 'Fav Artist 1'},
                ],
              });
            }
          }
          if (path == '/Artists' &&
              options.uri.queryParameters['Filters'] == 'IsFavorite') {
            return _jsonResponse({
              'Items': [
                {'Id': 'ar-fav-1', 'Name': 'Fav Artist 1'},
                {'Id': 'ar-fav-2', 'Name': 'Fav Artist 2'},
              ],
            });
          }
          return _jsonResponse({'Items': []});
        });

      final client = JellyfinClient(
        server: makeServer(RemoteServerType.jellyfin, 'jf-fav-1'),
        password: '123',
        customDio: dio,
      );

      expect(await client.star(id: 's-fav'), isTrue);
      expect(calls.last.method, 'POST');
      expect(calls.last.path, '/Users/u-1/FavoriteItems/s-fav');

      expect(await client.unstar(albumId: 'al-fav'), isTrue);
      expect(calls.last.method, 'DELETE');
      expect(calls.last.path, '/Users/u-1/FavoriteItems/al-fav');

      expect(await client.star(), isFalse);
      expect(await client.unstar(), isFalse);

      expect((await client.getStarredSongs()).single['id'], 's-fav');
      expect((await client.getStarredAlbums()).single['id'], 'al-fav');

      final favArtists = await client.getStarredArtists();
      expect(favArtists.map((a) => a['id']), ['ar-fav-1', 'ar-fav-2']);
    });
  });
}
