import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/library/library_overview_providers.dart';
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

void main() {
  RemoteServer makeServer(RemoteServerType type) => RemoteServer(
        id: 'srv-${type.name}',
        name: 'Server ${type.name}',
        type: type,
        url: 'http://127.0.0.1:8096',
        username: 'user',
        createdAt: DateTime(2026, 1, 1),
      );

  group('RemoteMediaLibraryClient.supportsSongInsights', () {
    test('Subsonic 不支持单曲维度洞察，Jellyfin/Emby 支持', () {
      final subsonic = RemoteMediaLibraryClient.create(
        server: makeServer(RemoteServerType.subsonic),
        password: 'p',
      );
      final jellyfin = RemoteMediaLibraryClient.create(
        server: makeServer(RemoteServerType.jellyfin),
        password: 'p',
      );
      final emby = RemoteMediaLibraryClient.create(
        server: makeServer(RemoteServerType.emby),
        password: 'p',
      );

      expect(subsonic.supportsSongInsights, isFalse);
      expect(jellyfin.supportsSongInsights, isTrue);
      expect(emby.supportsSongInsights, isTrue);
    });
  });

  group('JellyfinClient.normalizeSongItem insight fields', () {
    test('提取 PlayCount / LastPlayedDate / DateCreated', () {
      final normalized = JellyfinClient.normalizeSongItem({
        'Id': 'track-1',
        'Name': 'Test Song',
        'Artists': ['Artist A'],
        'Album': 'Album A',
        'AlbumId': 'album-1',
        'RunTimeTicks': 1800000000,
        'DateCreated': '2026-11-20T10:00:00.000Z',
        'UserData': {
          'IsFavorite': true,
          'PlayCount': 12,
          'LastPlayedDate': '2026-11-30T21:15:00.000Z',
        },
      });

      expect(normalized['playCount'], 12);
      expect(normalized['lastPlayed'], '2026-11-30T21:15:00.000Z');
      expect(normalized['created'], '2026-11-20T10:00:00.000Z');
      expect(normalized['isFavorite'], isTrue);
    });

    test('缺少 UserData 时默认值安全', () {
      final normalized = JellyfinClient.normalizeSongItem({
        'Id': 'track-2',
        'Name': 'Fresh Song',
      });

      expect(normalized['playCount'], 0);
      expect(normalized['lastPlayed'], isNull);
      expect(normalized['created'], isNull);
      expect(normalized['isFavorite'], isFalse);
    });
  });

  group('JellyfinClient.getAlbumList recent/frequent (Emby compatibility)', () {
    test('does not pass invalid AlbumId in Fields and uses Recursive=true when resolving album Ids', () async {
      final queries = <Map<String, String>>[];
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        if (options.uri.path.endsWith('/Users/AuthenticateByName')) {
          return _jsonResponse({
            'AccessToken': 'tok-emby',
            'User': {'Id': 'u-emby'},
          });
        }
        if (options.uri.path == '/Users/u-emby/Items') {
          final q = options.uri.queryParameters;
          queries.add(q);
          // 模拟 Emby 行为：若 Fields 包含非法的 AlbumId 则返回 400
          final fields = (q['Fields'] ?? '').split(',');
          if (fields.contains('AlbumId')) {
            return _jsonResponse({'Error': 'Invalid ItemFields: AlbumId'}, statusCode: 400);
          }
          if (q['IncludeItemTypes'] == 'Audio') {
            return _jsonResponse({
              'Items': [
                {
                  'Id': 'song-1',
                  'Name': 'Track 1',
                  'AlbumId': 'alb-2',
                  'UserData': {
                    'PlayCount': 3,
                    'LastPlayedDate': '2026-12-01T10:00:00Z',
                  },
                },
                {
                  'Id': 'song-2',
                  'Name': 'Track 2',
                  'AlbumId': 'alb-1',
                  'UserData': {
                    'PlayCount': 5,
                    'LastPlayedDate': '2026-12-01T08:00:00Z',
                  },
                },
                {
                  'Id': 'song-3',
                  'Name': 'Track 3',
                  'AlbumId': 'alb-2',
                  'UserData': {
                    'PlayCount': 2,
                    'LastPlayedDate': '2026-11-30T08:00:00Z',
                  },
                },
              ],
            });
          }
          if (q['Ids'] != null) {
            // 模拟 Emby 要求 Recursive=true 才能按 Ids 命中专辑
            if (q['Recursive'] != 'true') {
              return _jsonResponse({'Items': []});
            }
            return _jsonResponse({
              'Items': [
                {'Id': 'alb-1', 'Name': 'Album One', 'AlbumArtist': 'Artist 1'},
                {'Id': 'alb-2', 'Name': 'Album Two', 'AlbumArtist': 'Artist 2'},
              ],
            });
          }
        }
        return _jsonResponse({}, statusCode: 404);
      });

      final client = JellyfinClient(
        server: makeServer(RemoteServerType.emby),
        password: 'p',
        customDio: dio,
      );

      final recent = await client.getAlbumList(type: 'recent', size: 10);
      expect(recent.map((a) => a['id']), ['alb-2', 'alb-1']);
      expect(recent.first['playCount'], 5);
      expect(recent.first['lastPlayed'], '2026-12-01T10:00:00Z');

      expect(queries, hasLength(2));
      expect(queries[0]['SortBy'], 'DatePlayed');
      expect(queries[0]['Fields'], 'UserData,UserDataPlayCount,UserDataLastPlayedDate');
      expect(queries[1]['Ids'], 'alb-2,alb-1');
      expect(queries[1]['Recursive'], 'true');
      expect(queries[1]['IncludeItemTypes'], 'MusicAlbum');

      queries.clear();
      final frequent = await client.getAlbumList(type: 'frequent', size: 10);
      expect(frequent.map((a) => a['id']), ['alb-2', 'alb-1']);
      expect(queries[0]['SortBy'], 'PlayCount');
    });
  });

  group('TimeMachineAlbumEntry.toAlbumSummary remote overrides', () {
    test('uses songCount, genres, and year when songs list is empty', () {
      const entry = TimeMachineAlbumEntry(
        album: 'Remote Album',
        artist: 'Remote Artist',
        songs: [],
        songCount: 12,
        genres: ['Rock', 'Indie'],
        year: 2024,
      );

      final summary = entry.toAlbumSummary();
      expect(summary.trackCount, 12);
      expect(summary.sortedGenres, ['Rock', 'Indie']);
      expect(summary.yearRangeText, '2024');
    });
  });
}
