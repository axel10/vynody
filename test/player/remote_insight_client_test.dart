import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/remote/clients/jellyfin_client.dart';
import 'package:vynody/player/remote/clients/remote_media_library_client.dart';
import 'package:vynody/player/remote/remote_server_models.dart';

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
}
