import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:audio_core/audio_core.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/remote_server_storage.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/player/remote/clients/smb_client.dart';
import 'package:vynody/player/remote/clients/webdav_client.dart';
import 'package:vynody/player/remote/clients/jellyfin_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late RemoteServerStorage storage;
  late RemoteMediaResolver resolver;

  final subsonicServer = RemoteServer(
    id: 'subsonic_test',
    name: 'My Navidrome',
    type: RemoteServerType.subsonic,
    url: 'http://example.com:4533',
    username: 'alice',
    createdAt: DateTime.now(),
  );

  final webdavServer = RemoteServer(
    id: 'webdav_test',
    name: 'My WebDAV',
    type: RemoteServerType.webdav,
    url: 'http://example.com/dav',
    username: 'bob',
    createdAt: DateTime.now(),
  );

  setUp(() async {
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    storage = RemoteServerStorage(prefs: prefs);
    await storage.saveServers([subsonicServer, webdavServer]);
    await storage.savePassword(subsonicServer.id, 'alice_pwd');
    await storage.savePassword(webdavServer.id, 'bob_pwd');

    resolver = RemoteMediaResolver(storage: storage);
  });

  test('RemoteMediaResolver parses virtual URIs correctly', () {
    expect(RemoteMediaResolver.isRemoteUri('subsonic://subsonic_test/track_123'), isTrue);
    expect(RemoteMediaResolver.isRemoteUri('webdav://webdav_test/Music/Song.flac'), isTrue);
    expect(RemoteMediaResolver.isRemoteUri('/local/path/song.mp3'), isFalse);

    final subInfo = RemoteMediaResolver.parseUri('subsonic://subsonic_test/track_123');
    expect(subInfo?.type, RemoteServerType.subsonic);
    expect(subInfo?.serverId, 'subsonic_test');
    expect(subInfo?.trackIdOrPath, 'track_123');

    final davInfo = RemoteMediaResolver.parseUri('webdav://webdav_test/Music/Song.flac');
    expect(davInfo?.type, RemoteServerType.webdav);
    expect(davInfo?.serverId, 'webdav_test');
    expect(davInfo?.trackIdOrPath, '/Music/Song.flac');

    final davInfoWithSpace = RemoteMediaResolver.parseUri('webdav://webdav_test/dav/test/Heartbeat Song (feat. Artist).flac');
    expect(davInfoWithSpace?.type, RemoteServerType.webdav);
    expect(davInfoWithSpace?.serverId, 'webdav_test');
    expect(davInfoWithSpace?.trackIdOrPath, '/dav/test/Heartbeat Song (feat. Artist).flac');

    final davInfoEncoded = RemoteMediaResolver.parseUri('webdav://webdav_test/dav/test/Heartbeat%20Song.flac');
    expect(davInfoEncoded?.type, RemoteServerType.webdav);
    expect(davInfoEncoded?.serverId, 'webdav_test');
    expect(davInfoEncoded?.trackIdOrPath, '/dav/test/Heartbeat Song.flac');
  });

  test('RemoteMediaResolver creates MusicFiles from Subsonic and WebDAV responses', () {
    final subSong = RemoteMediaResolver.buildMusicFileFromSubsonic({
      'id': 'tr_01',
      'title': 'Test Song',
      'artist': 'Test Artist',
      'album': 'Test Album',
      'duration': 180,
      'suffix': 'flac',
      'coverArt': 'cover_01',
    }, subsonicServer);

    expect(subSong.path, 'subsonic://subsonic_test/tr_01');
    expect(subSong.title, 'Test Song');
    expect(subSong.artist, 'Test Artist');
    expect(subSong.album, 'Test Album');
    expect(subSong.durationMillis, 180000);
    expect(subSong.artworkPath, 'subsonic-cover://subsonic_test/cover_01');

    final davFile = WebDavFile(
      path: '/Music/TestTrack.mp3',
      name: 'TestTrack.mp3',
      isDirectory: false,
      contentLength: 5000000,
    );
    final davSong = RemoteMediaResolver.buildMusicFileFromWebDav(davFile, webdavServer);
    expect(davSong.path, 'webdav://webdav_test/Music/TestTrack.mp3');
    expect(davSong.name, 'TestTrack.mp3');
    expect(davSong.title, 'TestTrack');
  });

  test('RemoteMediaResolver resolves playable sources with URL, headers and cacheKey', () async {
    final subSource = await resolver.resolvePlayableSource('subsonic://subsonic_test/track_123');
    expect(subSource.uri, contains('example.com:4533/rest/stream'));
    expect(subSource.uri, contains('u=alice'));
    expect(subSource.uri, contains('id=track_123'));
    expect(subSource.cacheKey, 'subsonic_test:track_123');

    final davSource = await resolver.resolvePlayableSource('webdav://webdav_test/Music/Song.flac');
    expect(davSource.uri, 'http://bob:bob_pwd@example.com/dav/Music/Song.flac');
    expect(davSource.headers?['Authorization'], isNotNull);
    expect(davSource.cacheKey, 'webdav_test:/Music/Song.flac');
  });

  test('RemoteMediaResolver parses and resolves Jellyfin virtual URIs', () {
    expect(RemoteMediaResolver.isRemoteUri('jellyfin://jellyfin_test/item_789'), isTrue);

    final jfInfo = RemoteMediaResolver.parseUri('jellyfin://jellyfin_test/item_789');
    expect(jfInfo?.type, RemoteServerType.jellyfin);
    expect(jfInfo?.serverId, 'jellyfin_test');
    expect(jfInfo?.trackIdOrPath, 'item_789');

    final jfSong = RemoteMediaResolver.buildMusicFileFromJellyfin({
      'id': 'item_789',
      'title': 'Jellyfin Track',
      'artist': 'Jellyfin Artist',
      'album': 'Jellyfin Album',
      'duration': 210,
      'suffix': 'mp3',
      'coverArt': 'item_789',
    }, RemoteServer(
      id: 'jellyfin_test',
      name: 'My Jellyfin',
      type: RemoteServerType.jellyfin,
      url: 'http://example.com:8096',
      username: 'charlie',
      createdAt: DateTime.now(),
    ));

    expect(jfSong.path, 'jellyfin://jellyfin_test/item_789');
    expect(jfSong.title, 'Jellyfin Track');
    expect(jfSong.artist, 'Jellyfin Artist');
    expect(jfSong.album, 'Jellyfin Album');
    expect(jfSong.durationMillis, 210000);
    expect(jfSong.artworkPath, 'jellyfin-cover://jellyfin_test/item_789');

    expect(RemoteMediaResolver.extractTrackId(jfSong), 'item_789');
  });

  test('JellyfinClient item normalization formats items to standardized schema', () {
    final rawItem = {
      'Id': 'item_abc',
      'Name': 'Midnight City',
      'Artists': ['M83'],
      'Album': 'Hurry Up, We\'re Dreaming',
      'AlbumId': 'alb_123',
      'RunTimeTicks': 2430000000, // 243 seconds
      'Container': 'flac',
      'IndexNumber': 5,
      'ParentIndexNumber': 1,
      'ProductionYear': 2011,
      'UserData': {'IsFavorite': true},
    };

    final normalized = JellyfinClient.normalizeSongItem(rawItem);
    expect(normalized['id'], 'item_abc');
    expect(normalized['title'], 'Midnight City');
    expect(normalized['artist'], 'M83');
    expect(normalized['album'], 'Hurry Up, We\'re Dreaming');
    expect(normalized['albumId'], 'alb_123');
    expect(normalized['duration'], 243);
    expect(normalized['track'], 5);
    expect(normalized['discNumber'], 1);
    expect(normalized['year'], 2011);
    expect(normalized['isFavorite'], isTrue);
    expect(normalized['starred'], isNotNull);
  });

  test('RemoteMediaResolver hits local stream cache first without network call', () async {
    final tempDir = await Directory.systemTemp.createTemp('resolver_cache_test_');
    try {
      final cacheManager = AudioStreamCacheManager(customCacheDirectory: tempDir);
      final testResolver = RemoteMediaResolver(storage: storage, cacheManager: cacheManager);

      // Pre-seed a cache file for a Jellyfin track
      final cacheKey = 'jellyfin_test:item_cached';
      final cacheFile = await cacheManager.getCacheFile(cacheKey);
      await cacheFile.writeAsString('fake audio stream content');

      // Resolve the cached URI - should return cached file path immediately without authenticating
      final resolved = await testResolver.resolvePlayableSource('jellyfin://jellyfin_test/item_cached');
      expect(resolved.uri, cacheFile.path);
      expect(resolved.cacheKey, cacheKey);
      expect(File(resolved.uri).existsSync(), isTrue);
    } finally {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    }
  });

  test('RemoteMediaResolver.extractCoverArtId strips subsonic/jellyfin/emby prefixes', () {
    final jellyfinServer = RemoteServer(
      id: 'jf_1',
      name: 'Jellyfin',
      type: RemoteServerType.jellyfin,
      url: 'http://example.com:8096',
      username: 'user',
      createdAt: DateTime.now(),
    );
    final embyServer = RemoteServer(
      id: 'emby_1',
      name: 'Emby',
      type: RemoteServerType.emby,
      url: 'http://example.com:8096',
      username: 'user',
      createdAt: DateTime.now(),
    );

    final subSong = RemoteMediaResolver.buildMusicFileFromSubsonic({
      'id': 'tr_1',
      'title': 'S1',
      'coverArt': 'al-100',
    }, subsonicServer);
    expect(RemoteMediaResolver.extractCoverArtId(subSong), 'al-100');

    final jfSong = RemoteMediaResolver.buildMusicFileFromJellyfin({
      'id': 'jf_tr_1',
      'title': 'J1',
      'coverArt': 'jf_al_200',
    }, jellyfinServer);
    expect(RemoteMediaResolver.extractCoverArtId(jfSong), 'jf_al_200');

    final embySong = RemoteMediaResolver.buildMusicFileFromJellyfin({
      'id': 'emby_tr_1',
      'title': 'E1',
      'coverArt': 'emby_al_300',
    }, embyServer);
    expect(RemoteMediaResolver.extractCoverArtId(embySong), 'emby_al_300');

    final fallbackSong = MusicFile(
      path: 'emby://emby_1/emby_tr_2',
      name: 'E2.mp3',
      title: 'E2',
      artworkPath: null,
      isMissing: false,
    );
    expect(RemoteMediaResolver.extractCoverArtId(fallbackSong), 'emby_tr_2');
  });

  test('remote builders map disc numbers and shared metadata fields', () {
    final jellyfinServer = RemoteServer(
      id: 'jellyfin_test',
      name: 'My Jellyfin',
      type: RemoteServerType.jellyfin,
      url: 'http://example.com:8096',
      username: 'charlie',
      createdAt: DateTime.now(),
    );
    final smbServer = RemoteServer(
      id: 'smb_test',
      name: 'My Samba',
      type: RemoteServerType.smb,
      url: 'smb://example.com',
      username: 'dave',
      createdAt: DateTime.now(),
    );

    final subSong = RemoteMediaResolver.buildMusicFileFromSubsonic({
      'id': 'tr_disc',
      'title': 'Disc Track',
      'artist': 'Artist A',
      'albumArtist': 'Album Artist',
      'album': 'Double Album',
      'track': 3,
      'discNumber': 2,
      'discTotal': 2,
    }, subsonicServer);
    expect(subSong.discNumber, 2);
    expect(subSong.discTotal, 2);

    final jfSong = RemoteMediaResolver.buildMusicFileFromJellyfin({
      'id': 'jf_disc',
      'title': 'Jellyfin Disc Track',
      'discNumber': 2,
    }, jellyfinServer);
    expect(jfSong.discNumber, 2);
    expect(jfSong.discTotal, isNull);

    const metadata = SongMetadata(
      path: 'ignored',
      title: 'Shared Track',
      album: 'Shared Album',
      artist: 'Shared Artist',
      albumArtist: 'Shared Album Artist',
      trackNumber: 4,
      discNumber: 2,
      discTotal: 3,
      year: 2020,
      genres: ['Rock'],
      duration: 123000,
    );

    final davFile = WebDavFile(
      path: '/Music/Shared.flac',
      name: 'Shared.flac',
      isDirectory: false,
      contentLength: 1,
    );
    final davSong = RemoteMediaResolver.buildMusicFileFromWebDav(
      davFile,
      webdavServer,
      metadata: metadata,
    );
    expect(davSong.title, 'Shared Track');
    expect(davSong.albumArtist, 'Shared Album Artist');
    expect(davSong.trackNumber, 4);
    expect(davSong.discNumber, 2);
    expect(davSong.discTotal, 3);
    expect(davSong.year, 2020);
    expect(davSong.genres, ['Rock']);

    const smbFile = SmbFile(
      share: 'music',
      path: '/Shared.flac',
      name: 'Shared.flac',
      isDirectory: false,
      contentLength: 1,
    );
    final smbSong = RemoteMediaResolver.buildMusicFileFromSmb(
      smbFile,
      smbServer,
      metadata: metadata,
    );
    expect(smbSong.title, 'Shared Track');
    expect(smbSong.albumArtist, 'Shared Album Artist');
    expect(smbSong.trackNumber, 4);
    expect(smbSong.discNumber, 2);
    expect(smbSong.discTotal, 3);
    expect(smbSong.year, 2020);
    expect(smbSong.genres, ['Rock']);
    expect(smbSong.durationMillis, 123000);
  });

  test('Subsonic track prefers displayArtist over legacy artist', () {
    final withDisplay = RemoteMediaResolver.buildMusicFileFromSubsonic({
      'id': 'tr_display',
      'title': 'Collab Song',
      'artist': 'Artist A',
      'displayArtist': 'Artist A feat. Artist B',
    }, subsonicServer);
    expect(withDisplay.artist, 'Artist A feat. Artist B');

    final blankDisplay = RemoteMediaResolver.buildMusicFileFromSubsonic({
      'id': 'tr_blank',
      'title': 'Solo Song',
      'artist': 'Artist A',
      'displayArtist': '   ',
    }, subsonicServer);
    expect(blankDisplay.artist, 'Artist A');

    final legacyOnly = RemoteMediaResolver.buildMusicFileFromSubsonic({
      'id': 'tr_legacy',
      'title': 'Legacy Song',
      'artist': 'Artist C',
    }, subsonicServer);
    expect(legacyOnly.artist, 'Artist C');
  });

  test('extractAlbumDisplayArtist prefers OpenSubsonic fields', () {
    expect(RemoteMediaResolver.extractAlbumDisplayArtist(null), isNull);

    expect(
      RemoteMediaResolver.extractAlbumDisplayArtist({
        'artist': 'Legacy Artist',
        'displayArtist': 'Artist A feat. Artist B',
        'albumArtists': [
          {'id': '1', 'name': 'Artist A'},
          {'id': '2', 'name': 'Artist B'},
        ],
      }),
      'Artist A feat. Artist B',
    );

    expect(
      RemoteMediaResolver.extractAlbumDisplayArtist({
        'artist': 'Legacy Artist',
        'displayArtist': '  ',
        'displayAlbumArtist': 'Album Display Artist',
        'albumArtists': [
          {'id': '1', 'name': 'Artist A'},
        ],
      }),
      'Album Display Artist',
    );

    expect(
      RemoteMediaResolver.extractAlbumDisplayArtist({
        'artist': 'Legacy Artist',
        'albumArtists': [
          {'id': '1', 'name': 'Artist A'},
          {'id': '2', 'name': 'Artist B'},
          {'id': '3', 'name': 'artist a'},
        ],
      }),
      'Artist A; Artist B',
    );

    expect(
      RemoteMediaResolver.extractAlbumDisplayArtist({
        'artist': 'Legacy Artist',
      }),
      'Legacy Artist',
    );
  });

  test('uriFromCacheKey preserves emby and jellyfin schemes when storage is provided', () async {
    final embyServer = RemoteServer(
      id: 'srv_emby',
      name: 'My Emby',
      type: RemoteServerType.emby,
      url: 'http://192.168.50.243:8097',
      username: 'Administrator',
      createdAt: DateTime.now(),
    );
    final jellyfinServer = RemoteServer(
      id: 'srv_jf',
      name: 'My Jellyfin',
      type: RemoteServerType.jellyfin,
      url: 'http://192.168.50.243:8096',
      username: 'user',
      createdAt: DateTime.now(),
    );
    await storage.saveServers([embyServer, jellyfinServer]);

    expect(
      RemoteMediaResolver.uriFromCacheKey('srv_emby:86', storage),
      'emby://srv_emby/86',
    );
    expect(
      RemoteMediaResolver.uriFromCacheKey('srv_jf:123', storage),
      'jellyfin://srv_jf/123',
    );
    // Without storage, unknown scheme falls back to subsonic:// (the bug that
    // previously broke Emby/Jellyfin waveform updates in _handleRemoteTrackCacheReady).
    expect(
      RemoteMediaResolver.uriFromCacheKey('srv_emby:86'),
      'subsonic://srv_emby/86',
    );
  });

  test('resolvePlayableSource isolates cacheKey by maxBitRate and strips it in uriFromCacheKey', () async {
    final transcodedSubsonic = subsonicServer.copyWith(maxBitRate: 128);
    await storage.saveServers([transcodedSubsonic, webdavServer]);

    final rawSource = await resolver.resolvePlayableSource(
      'subsonic://subsonic_test/track_123',
      maxBitRate: 0,
    );
    expect(rawSource.cacheKey, 'subsonic_test:track_123');
    expect(Uri.parse(rawSource.uri).queryParameters['format'], 'raw');
    expect(
      Uri.parse(rawSource.uri).queryParameters.containsKey('maxBitRate'),
      isFalse,
    );

    final transcodedSource = await resolver.resolvePlayableSource(
      'subsonic://subsonic_test/track_123',
    );
    expect(transcodedSource.cacheKey, 'subsonic_test:track_123:br128');
    expect(Uri.parse(transcodedSource.uri).queryParameters['maxBitRate'], '128');
    expect(Uri.parse(transcodedSource.uri).queryParameters['format'], 'mp3');

    expect(
      RemoteMediaResolver.uriFromCacheKey(
        'subsonic_test:track_123:br128',
        storage,
      ),
      'subsonic://subsonic_test/track_123',
    );

    final cleared = transcodedSubsonic.copyWith(clearMaxBitRate: true);
    expect(cleared.maxBitRate, isNull);
  });
}
