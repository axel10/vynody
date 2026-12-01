import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/remote/clients/jellyfin_client.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/widgets/drag/drag_payload.dart';

void main() {
  group('RemoteServerType.emby model & URI support', () {
    test('emby properties and serialization', () {
      expect(RemoteServerType.emby.displayName, 'Emby');
      expect(RemoteServerType.emby.isJellyfinFamily, isTrue);
      expect(RemoteServerType.emby.isMediaLibrary, isTrue);
      expect(RemoteServerType.fromString('emby'), RemoteServerType.emby);
    });

    test('RemoteMediaResolver parses and builds emby:// URIs', () {
      final uri = RemoteMediaResolver.buildEmbyUri('srv_emby', '1090');
      expect(uri, 'emby://srv_emby/1090');
      expect(RemoteMediaResolver.isRemoteUri(uri), isTrue);

      final parsed = RemoteMediaResolver.parseUri(uri);
      expect(parsed, isNotNull);
      expect(parsed!.type, RemoteServerType.emby);
      expect(parsed.serverId, 'srv_emby');
      expect(parsed.trackIdOrPath, '1090');
    });

    test('RemoteCollectionRef supports emby collection schemes', () {
      const ref = RemoteCollectionRef(
        serverType: RemoteServerType.emby,
        serverId: 'srv_emby',
        kind: RemoteCollectionKind.album,
        id: '2354',
      );
      final encoded = ref.toVirtualPath();
      expect(encoded, 'emby-album://srv_emby/2354');

      final parsed = RemoteCollectionRef.tryParse(encoded);
      expect(parsed, isNotNull);
      expect(parsed!.serverType, RemoteServerType.emby);
      expect(parsed.serverId, 'srv_emby');
      expect(parsed.kind, RemoteCollectionKind.album);
      expect(parsed.id, '2354');
    });
  });

  group('Emby cover art normalization', () {
    test('normalizeAlbumItem prefers PrimaryImageItemId when present', () {
      final album = JellyfinClient.normalizeAlbumItem({
        'Id': '2354',
        'Name': 'Test Album',
        'ImageTags': <String, dynamic>{},
        'PrimaryImageItemId': '1090',
      });
      expect(album['coverArt'], '1090');
    });

    test('normalizeAlbumItem falls back to album Id when PrimaryImageItemId absent', () {
      final album = JellyfinClient.normalizeAlbumItem({
        'Id': '2354',
        'Name': 'Test Album',
        'ImageTags': {'Primary': 'tag123'},
      });
      expect(album['coverArt'], '2354');
    });

    test('normalizeSongItem uses song Id when AlbumPrimaryImageTag is null and song has own Primary image', () {
      final song = JellyfinClient.normalizeSongItem({
        'Id': '776',
        'Name': 'Track 1',
        'AlbumId': '2031',
        'AlbumPrimaryImageTag': null,
        'ImageTags': {'Primary': 'img_tag_776'},
      });
      expect(song['coverArt'], '776');
    });

    test('normalizeSongItem uses AlbumId when AlbumPrimaryImageTag is present', () {
      final song = JellyfinClient.normalizeSongItem({
        'Id': '776',
        'Name': 'Track 1',
        'AlbumId': '2031',
        'AlbumPrimaryImageTag': 'album_tag_2031',
        'ImageTags': {'Primary': 'img_tag_776'},
      });
      expect(song['coverArt'], '2031');
    });
  });

  group('Emby playlist endpoints', () {
    late HttpServer mockServer;
    late String? lastCreateMethod;
    late Map<String, String> lastCreateQuery;
    late String lastCreateBody;
    late String lastRenameBody;

    setUp(() async {
      lastCreateMethod = null;
      lastCreateQuery = const {};
      lastCreateBody = '';
      lastRenameBody = '';
      mockServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      mockServer.listen((HttpRequest req) async {
        final path = req.uri.path;
        final body = await utf8.decoder.bind(req).join();
        if (path == '/Users/AuthenticateByName') {
          req.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({
              'AccessToken': 'tok_emby',
              'User': {'Id': 'u1'},
              'ServerId': 's1',
            }));
        } else if (path == '/Playlists' && req.method == 'POST') {
          lastCreateMethod = req.method;
          lastCreateQuery = req.uri.queryParameters;
          lastCreateBody = body;
          if (body.isNotEmpty && !req.uri.queryParameters.containsKey('Name')) {
            req.response
              ..statusCode = HttpStatus.internalServerError
              ..write('Unrecognized Guid format.');
          } else {
            req.response
              ..statusCode = HttpStatus.ok
              ..headers.contentType = ContentType.json
              ..write(jsonEncode({'Id': 'pl_2650', 'Name': 'My Playlist'}));
          }
        } else if (path == '/Users/u1/Items/pl_2650' && req.method == 'GET') {
          req.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({
              'Id': 'pl_2650',
              'Name': 'Old Name',
              'Type': 'Playlist',
              'LockedFields': <String>[],
            }));
        } else if (path == '/Items/pl_2650' && req.method == 'POST') {
          lastRenameBody = body;
          req.response.statusCode = HttpStatus.noContent;
        } else {
          req.response.statusCode = HttpStatus.notFound;
        }
        await req.response.close();
      });
    });

    tearDown(() async {
      await mockServer.close(force: true);
    });

    test('createPlaylist uses query parameters for Emby and full item update for rename', () async {
      final server = RemoteServer(
        id: 'emby_test_srv_${mockServer.port}',
        name: 'Emby',
        type: RemoteServerType.emby,
        url: 'http://127.0.0.1:${mockServer.port}',
        username: 'Administrator',
        createdAt: DateTime.now(),
      );
      final client = JellyfinClient(server: server, password: '123');

      final created = await client.createPlaylist(
        name: 'My Playlist',
        songIds: const ['101', '102'],
      );
      expect(created, isNotNull);
      expect(created!['id'], 'pl_2650');
      expect(lastCreateMethod, 'POST');
      expect(lastCreateQuery['Name'], 'My Playlist');
      expect(lastCreateQuery['UserId'], 'u1');
      expect(lastCreateQuery['MediaType'], 'Audio');
      expect(lastCreateQuery['Ids'], '101,102');
      expect(lastCreateBody, isEmpty);

      final renamed = await client.updatePlaylist(
        playlistId: 'pl_2650',
        name: 'Renamed Playlist',
      );
      expect(renamed, isTrue);
      final decodedRename = jsonDecode(lastRenameBody) as Map<String, dynamic>;
      expect(decodedRename['Id'], 'pl_2650');
      expect(decodedRename['Name'], 'Renamed Playlist');
      expect(decodedRename['Type'], 'Playlist');
    });

    test('createPlaylist falls back to query parameters when Jellyfin server rejects JSON body with 500', () async {
      final server = RemoteServer(
        id: 'jf_on_emby_${mockServer.port}',
        name: 'Jellyfin',
        type: RemoteServerType.jellyfin,
        url: 'http://127.0.0.1:${mockServer.port}',
        username: 'Administrator',
        createdAt: DateTime.now(),
      );
      final client = JellyfinClient(server: server, password: '123');

      final created = await client.createPlaylist(
        name: 'Fallback Playlist',
        songIds: const ['101'],
      );
      expect(created, isNotNull);
      expect(created!['id'], 'pl_2650');
      expect(lastCreateQuery['Name'], 'Fallback Playlist');
      expect(lastCreateQuery['Ids'], '101');
    });
  });
}
