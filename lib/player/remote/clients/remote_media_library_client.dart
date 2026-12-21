import '../../../models/music_file.dart';
import '../proxy/remote_media_resolver.dart';
import '../remote_server_models.dart';
import 'jellyfin_client.dart';
import 'subsonic_client.dart';

/// 远程媒体库洞察类型（与本地媒体库三类洞察页对应）。
enum RemoteInsightType {
  recentlyPlayed,
  mostPlayed,
  recentlyAdded,
}

/// Unified abstraction for structured remote media servers (Navidrome/Subsonic, Jellyfin).
abstract class RemoteMediaLibraryClient {
  RemoteServer get server;
  String get password;

  /// 是否支持单曲维度的洞察查询（最近播放 / 最多播放 / 最近添加）。
  ///
  /// Jellyfin / Emby 原生支持；Subsonic 标准 API 仅支持专辑维度。
  bool get supportsSongInsights;

  Future<ConnectionTestResult> testConnection();
  Future<({int? songCount, int? albumCount})> getLibraryCounts();
  Future<List<Map<String, dynamic>>> getArtists();
  Future<Map<String, dynamic>?> getArtist(String artistId, {String? artistName});
  Future<Map<String, dynamic>?> getArtistInfo(String artistId);
  Future<List<Map<String, dynamic>>> getAlbumList({
    String type = 'alphabeticalByName',
    int size = 500,
    int offset = 0,
    int? fromYear,
    int? toYear,
  });
  Future<Map<String, dynamic>?> getAlbum(String albumId);
  Future<Map<String, dynamic>?> getSong(String songId);
  Future<List<Map<String, dynamic>>> getSongs({
    String query = '',
    int count = 500,
    int offset = 0,
  });

  /// 获取服务器端随机抽样的歌曲列表（真全库随机）。
  Future<List<Map<String, dynamic>>> getRandomSongs({int size = 500});

  /// 流派列表，元素形如
  /// `{id, name, songCount, albumCount, coverArt}`。
  Future<List<Map<String, dynamic>>> getGenres();

  /// 取某个流派下的歌曲。`genreId` 为该流派在 [getGenres] 中的 `id`
  /// （Subsonic 侧没有独立 ID，传流派名即可）。
  ///
  /// 流派页的专辑列表由这里拿到的歌曲在本地聚合，不再单独查「流派下的专辑」：
  /// 服务器对专辑级流派和曲目级流派是两套口径，混用会出现
  /// 「列出 12 张专辑、其中 7 张点进去没有该流派的歌」的矛盾。
  Future<List<Map<String, dynamic>>> getSongsByGenre(
    String genreId, {
    int count = 500,
    int offset = 0,
  });

  Future<List<Map<String, dynamic>>> getPlaylists();
  Future<Map<String, dynamic>?> getPlaylist(String playlistId);
  Future<Map<String, dynamic>?> createPlaylist({
    required String name,
    List<String>? songIds,
  });
  Future<bool> updatePlaylist({
    required String playlistId,
    String? name,
    List<String>? songIdsToAdd,
    List<int>? songIndexesToRemove,
  });
  Future<bool> deletePlaylist(String playlistId);
  Future<bool> reorderPlaylist({
    required String playlistId,
    required List<String> orderedSongIds,
    String? playlistName,
    String? movedSongId,
    int? newIndex,
  });
  Future<Map<String, dynamic>> search(
    String query, {
    int artistCount = 20,
    int albumCount = 20,
    int songCount = 50,
  });
  Future<List<Map<String, dynamic>>> getStarredSongs();
  Future<List<Map<String, dynamic>>> getStarredArtists();
  Future<List<Map<String, dynamic>>> getStarredAlbums();
  Future<bool> star({String? id, String? albumId, String? artistId});
  Future<bool> unstar({String? id, String? albumId, String? artistId});
  Future<List<Map<String, dynamic>>> getInsightSongs({
    required RemoteInsightType type,
    int size = 100,
    int offset = 0,
  });
  Future<bool> reportPlayback({
    required String trackId,
    bool submission = true,
    int? positionMillis,
    int? playedAtMillis,
  });
  String buildStreamUrl(String trackId, {int? maxBitRate});
  String buildCoverArtUrl(String itemId, {int size = 300});
  MusicFile buildMusicFile(Map<String, dynamic> trackJson);

  /// Factory constructor to create the appropriate client implementation.
  static RemoteMediaLibraryClient create({
    required RemoteServer server,
    required String password,
  }) {
    if (server.type.isJellyfinFamily) {
      return JellyfinMediaLibraryClient(
        client: JellyfinClient(server: server, password: password),
        server: server,
        password: password,
      );
    }
    return SubsonicMediaLibraryClient(
      client: SubsonicClient(server: server, password: password),
      server: server,
      password: password,
    );
  }
}

class SubsonicMediaLibraryClient implements RemoteMediaLibraryClient {
  final SubsonicClient client;
  @override
  final RemoteServer server;
  @override
  final String password;

  SubsonicMediaLibraryClient({
    required this.client,
    required this.server,
    required this.password,
  });

  @override
  Future<ConnectionTestResult> testConnection() => client.testConnection();

  @override
  Future<({int? songCount, int? albumCount})> getLibraryCounts() async =>
      (songCount: null, albumCount: null);

  @override
  Future<List<Map<String, dynamic>>> getArtists() => client.getArtists();

  @override
  Future<Map<String, dynamic>?> getArtist(String artistId, {String? artistName}) =>
      client.getArtist(artistId, artistName: artistName);

  @override
  Future<Map<String, dynamic>?> getArtistInfo(String artistId) =>
      client.getArtistInfo(artistId);

  @override
  Future<List<Map<String, dynamic>>> getAlbumList({
    String type = 'alphabeticalByName',
    int size = 500,
    int offset = 0,
    int? fromYear,
    int? toYear,
  }) =>
      client.getAlbumList(
        type: type,
        size: size,
        offset: offset,
        fromYear: fromYear,
        toYear: toYear,
      );

  @override
  Future<Map<String, dynamic>?> getAlbum(String albumId) =>
      client.getAlbum(albumId);

  @override
  Future<Map<String, dynamic>?> getSong(String songId) =>
      client.getSong(songId);

  @override
  Future<List<Map<String, dynamic>>> getSongs({
    String query = '',
    int count = 500,
    int offset = 0,
  }) =>
      client.getSongs(query: query, count: count, offset: offset);

  @override
  Future<List<Map<String, dynamic>>> getRandomSongs({int size = 500}) =>
      client.getRandomSongs(size: size);

  @override
  Future<List<Map<String, dynamic>>> getGenres() => client.getGenres();

  @override
  Future<List<Map<String, dynamic>>> getSongsByGenre(
    String genreId, {
    int count = 500,
    int offset = 0,
  }) =>
      client.getSongsByGenre(genreId, count: count, offset: offset);

  @override
  Future<List<Map<String, dynamic>>> getPlaylists() => client.getPlaylists();

  @override
  Future<Map<String, dynamic>?> getPlaylist(String playlistId) =>
      client.getPlaylist(playlistId);

  @override
  Future<Map<String, dynamic>?> createPlaylist({
    required String name,
    List<String>? songIds,
  }) =>
      client.createPlaylist(name: name, songIds: songIds);

  @override
  Future<bool> updatePlaylist({
    required String playlistId,
    String? name,
    List<String>? songIdsToAdd,
    List<int>? songIndexesToRemove,
  }) =>
      client.updatePlaylist(
        playlistId: playlistId,
        name: name,
        songIdsToAdd: songIdsToAdd,
        songIndexesToRemove: songIndexesToRemove,
      );

  @override
  Future<bool> deletePlaylist(String playlistId) =>
      client.deletePlaylist(playlistId);

  @override
  Future<bool> reorderPlaylist({
    required String playlistId,
    required List<String> orderedSongIds,
    String? playlistName,
    String? movedSongId,
    int? newIndex,
  }) async {
    final res = await client.createPlaylist(
      playlistId: playlistId,
      name: playlistName,
      songIds: orderedSongIds,
    );
    return res != null;
  }

  @override
  Future<Map<String, dynamic>> search(
    String query, {
    int artistCount = 20,
    int albumCount = 20,
    int songCount = 50,
  }) =>
      client.search(
        query,
        artistCount: artistCount,
        albumCount: albumCount,
        songCount: songCount,
      );

  @override
  Future<List<Map<String, dynamic>>> getStarredSongs() =>
      client.getStarredSongs();

  @override
  Future<List<Map<String, dynamic>>> getStarredArtists() =>
      client.getStarredArtists();

  @override
  Future<List<Map<String, dynamic>>> getStarredAlbums() =>
      client.getStarredAlbums();

  @override
  Future<bool> star({String? id, String? albumId, String? artistId}) =>
      client.star(id: id, albumId: albumId, artistId: artistId);

  @override
  Future<bool> unstar({String? id, String? albumId, String? artistId}) =>
      client.unstar(id: id, albumId: albumId, artistId: artistId);

  @override
  String buildStreamUrl(String trackId, {int? maxBitRate}) =>
      client.buildStreamUrl(trackId, maxBitRate: maxBitRate);

  @override
  bool get supportsSongInsights => false;

  @override
  Future<List<Map<String, dynamic>>> getInsightSongs({
    required RemoteInsightType type,
    int size = 100,
    int offset = 0,
  }) async =>
      const [];

  @override
  Future<bool> reportPlayback({
    required String trackId,
    bool submission = true,
    int? positionMillis,
    int? playedAtMillis,
  }) =>
      client.scrobble(
        trackId: trackId,
        submission: submission,
        playedAtMillis: playedAtMillis,
      );

  @override
  String buildCoverArtUrl(String itemId, {int size = 300}) =>
      client.buildCoverArtUrl(itemId, size: size);

  @override
  MusicFile buildMusicFile(Map<String, dynamic> trackJson) =>
      RemoteMediaResolver.buildMusicFileFromSubsonic(trackJson, server);
}

class JellyfinMediaLibraryClient implements RemoteMediaLibraryClient {
  final JellyfinClient client;
  @override
  final RemoteServer server;
  @override
  final String password;

  JellyfinMediaLibraryClient({
    required this.client,
    required this.server,
    required this.password,
  });

  @override
  Future<ConnectionTestResult> testConnection() => client.testConnection();

  @override
  Future<({int? songCount, int? albumCount})> getLibraryCounts() =>
      client.getLibraryCounts();

  @override
  Future<List<Map<String, dynamic>>> getArtists() => client.getArtists();

  @override
  Future<Map<String, dynamic>?> getArtist(String artistId, {String? artistName}) =>
      client.getArtist(artistId, artistName: artistName);

  @override
  Future<Map<String, dynamic>?> getArtistInfo(String artistId) =>
      client.getArtistInfo(artistId);

  @override
  Future<List<Map<String, dynamic>>> getAlbumList({
    String type = 'alphabeticalByName',
    int size = 500,
    int offset = 0,
    int? fromYear,
    int? toYear,
  }) =>
      client.getAlbumList(
        type: type,
        size: size,
        offset: offset,
        fromYear: fromYear,
        toYear: toYear,
      );

  @override
  Future<Map<String, dynamic>?> getAlbum(String albumId) =>
      client.getAlbum(albumId);

  @override
  Future<Map<String, dynamic>?> getSong(String songId) =>
      client.getSong(songId);

  @override
  Future<List<Map<String, dynamic>>> getSongs({
    String query = '',
    int count = 500,
    int offset = 0,
  }) =>
      client.getSongs(query: query, count: count, offset: offset);

  @override
  Future<List<Map<String, dynamic>>> getRandomSongs({int size = 500}) =>
      client.getRandomSongs(size: size);

  @override
  Future<List<Map<String, dynamic>>> getGenres() => client.getGenres();

  @override
  Future<List<Map<String, dynamic>>> getSongsByGenre(
    String genreId, {
    int count = 500,
    int offset = 0,
  }) =>
      client.getSongsByGenre(genreId, count: count, offset: offset);

  @override
  Future<List<Map<String, dynamic>>> getPlaylists() => client.getPlaylists();

  @override
  Future<Map<String, dynamic>?> getPlaylist(String playlistId) =>
      client.getPlaylist(playlistId);

  @override
  Future<Map<String, dynamic>?> createPlaylist({
    required String name,
    List<String>? songIds,
  }) =>
      client.createPlaylist(name: name, songIds: songIds);

  @override
  Future<bool> updatePlaylist({
    required String playlistId,
    String? name,
    List<String>? songIdsToAdd,
    List<int>? songIndexesToRemove,
  }) =>
      client.updatePlaylist(
        playlistId: playlistId,
        name: name,
        songIdsToAdd: songIdsToAdd,
        songIndexesToRemove: songIndexesToRemove,
      );

  @override
  Future<bool> deletePlaylist(String playlistId) =>
      client.deletePlaylist(playlistId);

  @override
  Future<bool> reorderPlaylist({
    required String playlistId,
    required List<String> orderedSongIds,
    String? playlistName,
    String? movedSongId,
    int? newIndex,
  }) async {
    if (movedSongId != null && newIndex != null) {
      return client.movePlaylistItem(
        playlistId: playlistId,
        itemId: movedSongId,
        newIndex: newIndex,
      );
    }
    return false;
  }

  @override
  Future<Map<String, dynamic>> search(
    String query, {
    int artistCount = 20,
    int albumCount = 20,
    int songCount = 50,
  }) =>
      client.search(
        query,
        artistCount: artistCount,
        albumCount: albumCount,
        songCount: songCount,
      );

  @override
  Future<List<Map<String, dynamic>>> getStarredSongs() =>
      client.getStarredSongs();

  @override
  Future<List<Map<String, dynamic>>> getStarredArtists() =>
      client.getStarredArtists();

  @override
  Future<List<Map<String, dynamic>>> getStarredAlbums() =>
      client.getStarredAlbums();

  @override
  Future<bool> star({String? id, String? albumId, String? artistId}) =>
      client.star(id: id, albumId: albumId, artistId: artistId);

  @override
  Future<bool> unstar({String? id, String? albumId, String? artistId}) =>
      client.unstar(id: id, albumId: albumId, artistId: artistId);

  @override
  String buildStreamUrl(String trackId, {int? maxBitRate}) =>
      client.buildStreamUrl(trackId, maxBitRate: maxBitRate);

  @override
  bool get supportsSongInsights => true;

  @override
  Future<List<Map<String, dynamic>>> getInsightSongs({
    required RemoteInsightType type,
    int size = 100,
    int offset = 0,
  }) =>
      client.getInsightSongs(
        sortBy: switch (type) {
          RemoteInsightType.recentlyAdded => 'DateCreated',
          RemoteInsightType.recentlyPlayed => 'DatePlayed',
          RemoteInsightType.mostPlayed => 'PlayCount',
        },
        isPlayedOnly: type != RemoteInsightType.recentlyAdded,
        size: size,
        offset: offset,
      );

  @override
  Future<bool> reportPlayback({
    required String trackId,
    bool submission = true,
    int? positionMillis,
    int? playedAtMillis,
  }) =>
      client.reportPlayback(
        trackId: trackId,
        submission: submission,
        positionMillis: positionMillis,
        playedAtMillis: playedAtMillis,
      );

  @override
  String buildCoverArtUrl(String itemId, {int size = 300}) =>
      client.buildCoverArtUrl(itemId, size: size);

  @override
  MusicFile buildMusicFile(Map<String, dynamic> trackJson) =>
      RemoteMediaResolver.buildMusicFileFromJellyfin(trackJson, server);
}
