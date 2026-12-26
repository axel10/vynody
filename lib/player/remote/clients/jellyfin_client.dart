import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import '../remote_server_models.dart';
import '../../lyrics/sources/media_server_capability_cache.dart';
import '../../lyrics/sources/media_server_lyrics_result.dart';

class JellyfinException implements Exception {
  final String message;
  final int? code;
  const JellyfinException(this.message, {this.code});

  @override
  String toString() => message;
}

class JellyfinSession {
  final String token;
  final String userId;
  final String? serverId;
  final String? serverVersion;

  const JellyfinSession({
    required this.token,
    required this.userId,
    this.serverId,
    this.serverVersion,
  });
}

class JellyfinClient {
  static const String clientName = 'Vynody';
  static const String appVersion = '1.0.0';
  static const String _albumFields = 'ChildCount,ItemCounts,Genres';

  /// In-memory cache for session tokens keyed by server identity + endpoint + username.
  static final Map<String, JellyfinSession> _sessionCache = {};

  /// Deduplicates concurrent login requests per cache key so parallel calls
  /// do not issue redundant AuthenticateByName requests and overwrite tokens.
  static final Map<String, Future<JellyfinSession>> _inFlightAuth = {};

  /// Evicts cached sessions for a given [serverId].
  static void invalidateSession(String serverId) {
    final prefix = '$serverId|';
    _sessionCache.removeWhere((k, _) => k.startsWith(prefix));
    _inFlightAuth.removeWhere((k, _) => k.startsWith(prefix));
  }

  final RemoteServer server;
  final String password;
  late final Dio _dio;

  JellyfinClient({
    required this.server,
    required this.password,
    Dio? customDio,
  }) {
    _dio = customDio ??
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 10),
            headers: {
              'User-Agent': 'Vynody/$appVersion',
              'Accept': 'application/json',
            },
          ),
        );

    if (server.ignoreSsl && customDio == null) {
      final adapter = _dio.httpClientAdapter;
      if (adapter is IOHttpClientAdapter) {
        adapter.createHttpClient = () {
          final client = HttpClient();
          client.badCertificateCallback = (cert, host, port) => true;
          return client;
        };
      }
    }
  }

  /// Normalizes base URL (ensures http/https, strips trailing slashes).
  String get baseUrl {
    var raw = server.url.trim();
    if (!raw.startsWith('http://') && !raw.startsWith('https://')) {
      raw = 'http://$raw';
    }
    return raw.replaceAll(RegExp(r'/+$'), '');
  }

  String get _authHeaderValue {
    final devId = 'vynody-${server.id.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';
    return 'MediaBrowser Client="$clientName", Device="Desktop", DeviceId="$devId", Version="$appVersion"';
  }

  String get _sessionCacheKey =>
      '${server.id}|$baseUrl|${server.username.trim()}';

  Map<String, String> _authHeaders([String? token]) {
    final effectiveToken = token ?? _sessionCache[_sessionCacheKey]?.token;
    final authValue = effectiveToken != null && effectiveToken.isNotEmpty
        ? '$_authHeaderValue, Token="$effectiveToken"'
        : _authHeaderValue;
    return {
      'Authorization': authValue,
      'X-Emby-Authorization': authValue,
      if (effectiveToken != null && effectiveToken.isNotEmpty) ...{
        'X-Emby-Token': effectiveToken,
        'X-MediaBrowser-Token': effectiveToken,
      },
    };
  }

  JellyfinSession? get currentSession => _sessionCache[_sessionCacheKey];

  /// 当前会话的认证头。供不经 [_dio]、由 TagLib 直连的场景使用。
  Map<String, String> get authHeaders => _authHeaders();

  /// Authenticates with the Jellyfin server and returns session info.
  Future<JellyfinSession> authenticate({bool forceRefresh = false}) async {
    final cacheKey = _sessionCacheKey;
    if (forceRefresh) {
      _sessionCache.remove(cacheKey);
    } else if (_sessionCache.containsKey(cacheKey)) {
      return _sessionCache[cacheKey]!;
    }

    if (!forceRefresh) {
      final existing = _inFlightAuth[cacheKey];
      if (existing != null) {
        return existing;
      }
    }

    final future = _performAuthenticate(cacheKey);
    _inFlightAuth[cacheKey] = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlightAuth[cacheKey], future)) {
        _inFlightAuth.remove(cacheKey);
      }
    }
  }

  Future<JellyfinSession> _performAuthenticate(String cacheKey) async {
    try {
      final authUrl = '$baseUrl/Users/AuthenticateByName';
      final response = await _dio.post<dynamic>(
        authUrl,
        data: {
          'Username': server.username.trim(),
          'Pw': password,
        },
        options: Options(
          headers: {
            // 登录请求显式传空 token，避免把失效的缓存 token 带到 AuthenticateByName
            ..._authHeaders(''),
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final token = data['AccessToken'] as String? ?? '';
        final user = data['User'] as Map<String, dynamic>?;
        final userId = user?['Id'] as String? ?? '';
        final serverId = data['ServerId'] as String?;

        if (token.isEmpty || userId.isEmpty) {
          throw const JellyfinException('Invalid authentication response from Jellyfin server');
        }

        final session = JellyfinSession(
          token: token,
          userId: userId,
          serverId: serverId,
        );
        _sessionCache[cacheKey] = session;
        return session;
      } else {
        throw const JellyfinException('Unexpected response from Jellyfin server');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final code = e.response!.statusCode;
        if (code == 401) {
          throw const JellyfinException('Invalid username or password', code: 401);
        }
        throw JellyfinException('HTTP $code: ${e.response!.statusMessage}', code: code);
      }
      throw JellyfinException(e.message ?? 'Failed to connect to Jellyfin server');
    }
  }

  Map<String, dynamic> _normalizeResponseData(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    } else if (data is List) {
      return {'Items': data, 'TotalRecordCount': data.length};
    }
    return const {};
  }

  /// Runs an authenticated request and retries once with a refreshed token on HTTP 401.
  Future<T> _withAuthRetry<T>(
    Future<T> Function(JellyfinSession session) action,
  ) async {
    var session = await authenticate();
    try {
      return await action(session);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        session = await authenticate(forceRefresh: true);
        return await action(session);
      }
      rethrow;
    }
  }

  /// Performs an authenticated GET request.
  Future<Map<String, dynamic>> _get(String path, [Map<String, dynamic>? query]) async {
    try {
      final response = await _withAuthRetry(
        (session) => _dio.get<dynamic>(
          '$baseUrl$path',
          queryParameters: query,
          options: Options(
            headers: _authHeaders(session.token),
          ),
        ),
      );
      return _normalizeResponseData(response.data);
    } on DioException catch (e) {
      throw JellyfinException(e.message ?? e.toString(), code: e.response?.statusCode);
    }
  }

  /// Infers whether the remote endpoint is Jellyfin or Emby from `/System/Info/Public`.
  @visibleForTesting
  static RemoteServerType? detectServerTypeFromPublicInfo(
    Map<String, dynamic> info,
  ) {
    final productName =
        (info['ProductName'] as String?)?.trim().toLowerCase() ?? '';
    if (productName.contains('jellyfin')) {
      return RemoteServerType.jellyfin;
    }
    if (productName.contains('emby')) {
      return RemoteServerType.emby;
    }
    // Emby's /System/Info/Public omits ProductName and StartupWizardCompleted,
    // whereas Jellyfin includes ProductName ("Jellyfin Server").
    if (info.containsKey('Version') &&
        info.containsKey('Id') &&
        !info.containsKey('ProductName') &&
        !info.containsKey('StartupWizardCompleted')) {
      return RemoteServerType.emby;
    }
    return null;
  }

  Future<Map<String, dynamic>?> _fetchPublicInfo() async {
    try {
      final infoRes = await _dio.get<dynamic>(
        '$baseUrl/System/Info/Public',
        options: Options(
          headers: _authHeaders(),
          sendTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 4),
        ),
      );
      if (infoRes.data is Map<String, dynamic>) {
        return infoRes.data as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  /// Probes `/System/Info/Public` and returns the detected server type when it
  /// differs from [server.type], or `null` if consistent or unreachable.
  Future<RemoteServerType?> detectMismatchedServerType() async {
    final data = await _fetchPublicInfo();
    if (data == null) return null;
    final detected = detectServerTypeFromPublicInfo(data);
    if (detected != null && detected != server.type) {
      return detected;
    }
    return null;
  }

  /// Tests the connection to the Jellyfin server.
  Future<ConnectionTestResult> testConnection() async {
    RemoteServerType? detectedType;
    try {
      // 1. Check server public info
      String serverVer = server.type.displayName;
      final data = await _fetchPublicInfo();
      if (data != null) {
        detectedType = detectServerTypeFromPublicInfo(data);
        final v = data['Version'] as String?;
        final name = data['ServerName'] as String?;
        if (v != null) {
          serverVer = name != null ? '$name ($v)' : 'v$v';
        }
      }

      final mismatchedType =
          detectedType != null && detectedType != server.type
              ? detectedType
              : null;

      // 2. Authenticate
      final session = await authenticate(forceRefresh: true);

      // 3. Count songs and albums
      int? songCount;
      int? albumCount;
      try {
        final songsRes = await _get(
          '/Users/${session.userId}/Items',
          {
            'IncludeItemTypes': 'Audio',
            'Recursive': true,
            'Limit': 0,
          },
        );
        songCount = songsRes['TotalRecordCount'] as int?;

        final albumsRes = await _get(
          '/Users/${session.userId}/Items',
          {
            'IncludeItemTypes': 'MusicAlbum',
            'Recursive': true,
            'Limit': 0,
          },
        );
        albumCount = albumsRes['TotalRecordCount'] as int?;
      } catch (_) {}

      // 连接已经通了：之前因网络抖动而误判的能力项不再成立，清掉重试一次。
      MediaServerCapabilityCache.instance.clear(server.id);
      return ConnectionTestResult.success(
        message: 'Connected successfully',
        serverVersion: serverVer,
        songCount: songCount,
        albumCount: albumCount,
        detectedServerType: mismatchedType,
      );
    } on JellyfinException catch (e) {
      final mismatchedType =
          detectedType != null && detectedType != server.type
              ? detectedType
              : null;
      return ConnectionTestResult.failure(
        e.message,
        detectedServerType: mismatchedType,
      );
    } catch (e) {
      final mismatchedType =
          detectedType != null && detectedType != server.type
              ? detectedType
              : null;
      return ConnectionTestResult.failure(
        'Error: $e',
        detectedServerType: mismatchedType,
      );
    }
  }

  /// Builds stream URL for a given track id.
  String buildStreamUrl(String trackId, {int? maxBitRate}) {
    final token = currentSession?.token ?? '';
    final encodedId = Uri.encodeComponent(trackId);
    final tokenParam = token.isNotEmpty ? '&api_key=$token' : '';
    final bitRate = maxBitRate ?? server.maxBitRate;
    if (bitRate != null && bitRate > 0) {
      final bps = bitRate * 1000;
      return '$baseUrl/Audio/$encodedId/stream?static=false&maxStreamingBitrate=$bps&audioCodec=mp3&container=mp3$tokenParam';
    }
    return '$baseUrl/Audio/$encodedId/stream?static=true$tokenParam';
  }

  /// 读取内嵌标签专用的「原始字节」地址（`static=true`，不转码）。
  ///
  /// `static=false` 的转码流不支持 Range，TagLib 无法分片读取。
  /// 调用前需确保已 [authenticate]，否则 `api_key` 为空会退回匿名请求。
  String buildRawStreamUrl(String trackId) {
    final token = currentSession?.token ?? '';
    final encodedId = Uri.encodeComponent(trackId);
    final tokenParam = token.isNotEmpty ? '&api_key=$token' : '';
    return '$baseUrl/Audio/$encodedId/stream?static=true$tokenParam';
  }

  /// Builds cover art URL for a given item id.
  String buildCoverArtUrl(String itemId, {int size = 300}) {
    final token = currentSession?.token ?? '';
    final encodedId = Uri.encodeComponent(itemId);
    final tokenParam = token.isNotEmpty ? '&api_key=$token' : '';
    return '$baseUrl/Items/$encodedId/Images/Primary?maxWidth=$size&maxHeight=$size&quality=90$tokenParam';
  }

  static bool _looksLikeImage(List<int> bytes) {
    if (bytes.length < 4) return false;
    // JPEG: FF D8 FF
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return true;
    // PNG: 89 50 4E 47
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return true;
    }
    // GIF: 47 49 46 38
    if (bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38) {
      return true;
    }
    // WebP: RIFF....WEBP
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return true;
    }
    return false;
  }

  /// Fetches raw cover art bytes for a given item id.
  Future<Uint8List?> getCoverArtBytes(String itemId, {int size = 300}) async {
    try {
      final url = buildCoverArtUrl(itemId, size: size);
      final res = await _dio.get<List<int>>(
        url,
        options: Options(
          headers: _authHeaders(),
          responseType: ResponseType.bytes,
        ),
      );
      final data = res.data;
      if (data == null || data.isEmpty) return null;
      final contentType =
          (res.headers.value(HttpHeaders.contentTypeHeader) ?? '').toLowerCase();
      if (contentType.isNotEmpty && !contentType.startsWith('image/')) {
        if (!_looksLikeImage(data)) return null;
      } else if (!_looksLikeImage(data)) {
        return null;
      }
      return Uint8List.fromList(data);
    } catch (_) {
      return null;
    }
  }

  /// Normalizes Jellyfin item to Subsonic-compatible song JSON.
  static Map<String, dynamic> normalizeSongItem(Map<String, dynamic> item) {
    final id = item['Id'] as String? ?? '';
    final name = item['Name'] as String? ?? '';
    final artistsList = item['Artists'] as List?;
    final artistName = artistsList != null && artistsList.isNotEmpty
        ? artistsList.join(', ')
        : (item['AlbumArtist'] as String? ?? '');
    String? artistId;
    final artistItems = item['ArtistItems'] as List?;
    if (artistItems != null && artistItems.isNotEmpty) {
      final firstArtist = artistItems.first;
      if (firstArtist is Map) {
        artistId = firstArtist['Id'] as String?;
      }
    }
    final albumName = item['Album'] as String? ?? '';
    final albumId = item['AlbumId'] as String? ?? '';
    final trackNum = item['IndexNumber'] as int?;
    final discNum = item['ParentIndexNumber'] as int?;
    final year = item['ProductionYear'] as int?;
    final ticks = item['RunTimeTicks'] as num? ?? 0;
    final durationSec = (ticks / 10000000).round();
    final container = item['Container'] as String? ?? 'mp3';
    final userData = item['UserData'] as Map<String, dynamic>?;
    final isStarred = userData?['IsFavorite'] == true;
    final playCount = (userData?['PlayCount'] as num?)?.toInt() ?? 0;
    final lastPlayed = userData?['LastPlayedDate'] as String?;
    final created = item['DateCreated'] as String?;

    // 专辑艺术家：合辑里每首歌的 Artists 都不同，下载分目录要用专辑级的这个。
    final rawAlbumArtist = item['AlbumArtist'] as String?;
    String? albumArtistName =
        (rawAlbumArtist != null && rawAlbumArtist.trim().isNotEmpty)
            ? rawAlbumArtist.trim()
            : null;
    if (albumArtistName == null) {
      final albumArtists = item['AlbumArtists'] as List?;
      if (albumArtists != null && albumArtists.isNotEmpty) {
        final first = albumArtists.first;
        if (first is Map) {
          final name = first['Name'];
          if (name is String && name.trim().isNotEmpty) {
            albumArtistName = name.trim();
          }
        }
      }
    }

    final imageTags = item['ImageTags'];
    final hasOwnPrimaryImage = imageTags is Map &&
        imageTags['Primary'] != null &&
        imageTags['Primary'].toString().isNotEmpty;
    final albumPrimaryImageTag =
        (item['AlbumPrimaryImageTag'] as String?)?.trim() ?? '';
    final coverArt = albumId.isNotEmpty &&
            (albumPrimaryImageTag.isNotEmpty || !hasOwnPrimaryImage)
        ? albumId
        : id;

    return {
      'id': id,
      'title': name,
      'name': name,
      'artist': artistName,
      'artistId': artistId,
      'albumArtist': albumArtistName,
      'album': albumName,
      'albumId': albumId,
      'track': trackNum,
      'discNumber': discNum,
      'year': year,
      'duration': durationSec,
      'coverArt': coverArt,
      'suffix': container,
      'starred': isStarred ? DateTime.now().toIso8601String() : null,
      'isFavorite': isStarred,
      'playCount': playCount,
      'lastPlayed': lastPlayed,
      'created': created,
    };
  }

  /// Normalizes Jellyfin item to Subsonic-compatible album JSON.
  static Map<String, dynamic> normalizeAlbumItem(Map<String, dynamic> item) {
    final id = item['Id'] as String? ?? '';
    final name = item['Name'] as String? ?? '';
    final artistName = item['AlbumArtist'] as String? ??
        ((item['Artists'] as List?)?.join(', ') ?? '');
    String? artistId;
    final albumArtists = item['AlbumArtists'] as List?;
    if (albumArtists != null && albumArtists.isNotEmpty) {
      final firstArtist = albumArtists.first;
      if (firstArtist is Map) {
        artistId = firstArtist['Id'] as String?;
      }
    }
    if (artistId == null || artistId.isEmpty) {
      final artistItems = item['ArtistItems'] as List?;
      if (artistItems != null && artistItems.isNotEmpty) {
        final firstArtist = artistItems.first;
        if (firstArtist is Map) {
          artistId = firstArtist['Id'] as String?;
        }
      }
    }
    final year = item['ProductionYear'] as int?;
    final songCount = item['ChildCount'] as int? ?? item['SongCount'] as int? ?? 0;
    final ticks = item['RunTimeTicks'] as num? ?? 0;
    final durationSec = (ticks / 10000000).round();
    final isStarred = item['UserData']?['IsFavorite'] == true;
    final created = item['DateCreated'] as String?;
    final primaryImageItemId =
        (item['PrimaryImageItemId'] as String?)?.trim() ?? '';
    final coverArt = primaryImageItemId.isNotEmpty ? primaryImageItemId : id;
    final genres = _extractItemGenres(item);

    return {
      'id': id,
      'name': name,
      'title': name,
      'artist': artistName,
      'artistId': artistId,
      'year': year,
      'songCount': songCount,
      'duration': durationSec,
      'coverArt': coverArt,
      'created': created,
      'starred': isStarred ? DateTime.now().toIso8601String() : null,
      'isFavorite': isStarred,
      if (genres.isNotEmpty) 'genre': genres.first,
      if (genres.isNotEmpty) 'genres': genres,
    };
  }

  static List<String> _extractItemGenres(Map<String, dynamic> item) {
    final result = <String>[];
    final seen = <String>{};

    void addGenre(Object? raw) {
      if (raw is! String) return;
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return;
      if (seen.add(trimmed.toLowerCase())) {
        result.add(trimmed);
      }
    }

    final rawGenres = item['Genres'];
    if (rawGenres is List) {
      for (final g in rawGenres) {
        addGenre(g);
      }
    }
    if (result.isEmpty) {
      final rawGenreItems = item['GenreItems'];
      if (rawGenreItems is List) {
        for (final g in rawGenreItems) {
          if (g is Map) {
            addGenre(g['Name']);
          }
        }
      }
    }
    return result;
  }

  /// Normalizes Jellyfin artist to Subsonic-compatible artist JSON.
  static Map<String, dynamic> normalizeArtistItem(Map<String, dynamic> item) {
    final id = item['Id'] as String? ?? '';
    final name = item['Name'] as String? ?? '';
    final albumCount = item['AlbumCount'] as int? ?? item['ChildCount'] as int? ?? 0;
    final songCount = item['SongCount'] as int? ?? 0;
    final isStarred = item['UserData']?['IsFavorite'] == true;

    return {
      'id': id,
      'name': name,
      'albumCount': albumCount,
      'songCount': songCount,
      'coverArt': id,
      'starred': isStarred ? DateTime.now().toIso8601String() : null,
      'isFavorite': isStarred,
    };
  }

  /// Fetches artists list.
  Future<List<Map<String, dynamic>>> getArtists() async {
    final session = await authenticate();
    final res = await _get(
      '/Artists',
      {
        'userId': session.userId,
        'SortBy': 'SortName',
        'SortOrder': 'Ascending',
        'Recursive': true,
        'Fields': 'ItemCounts',
      },
    );

    final items = res['Items'] as List? ?? [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(normalizeArtistItem)
        .toList();
  }

  /// Fetches albums list with pagination and sorting.
  Future<List<Map<String, dynamic>>> getAlbumList({
    String type = 'alphabeticalByName',
    int size = 500,
    int offset = 0,
    int? fromYear,
    int? toYear,
  }) async {
    final session = await authenticate();
    String sortBy = 'SortName';
    String sortOrder = 'Ascending';
    Map<String, dynamic> extra = {};

    switch (type) {
      case 'newest':
        sortBy = 'DateCreated';
        sortOrder = 'Descending';
        break;
      case 'byYear':
      case 'releaseDate':
        sortBy = 'PremiereDate,ProductionYear';
        sortOrder = 'Descending';
        break;
      case 'recent':
        // 尝试通过最近播放的单曲归纳出专辑列表，保持播放时间倒序
        return _getInsightAlbumsBySongs(
          userId: session.userId,
          sortBy: 'DatePlayed',
          size: size,
          offset: offset,
        );
      case 'frequent':
        // 尝试通过最多播放的单曲归纳出专辑列表，保持播放频次倒序
        return _getInsightAlbumsBySongs(
          userId: session.userId,
          sortBy: 'PlayCount',
          size: size,
          offset: offset,
        );
      case 'starred':
        extra['Filters'] = 'IsFavorite';
        sortBy = 'SortName';
        break;
      case 'random':
        sortBy = 'Random';
        break;
      case 'alphabeticalByName':
      default:
        sortBy = 'SortName';
        sortOrder = 'Ascending';
        break;
    }

    final query = {
      'IncludeItemTypes': 'MusicAlbum',
      'Recursive': true,
      'StartIndex': offset,
      'Limit': size,
      'SortBy': sortBy,
      'SortOrder': sortOrder,
      'Fields': _albumFields,
      ...extra,
    };

    final res = await _get('/Users/${session.userId}/Items', query);
    final items = res['Items'] as List? ?? [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(normalizeAlbumItem)
        .toList();
  }

  /// Derives recently/most played albums from played audio tracks in order.
  Future<List<Map<String, dynamic>>> _getInsightAlbumsBySongs({
    required String userId,
    required String sortBy,
    required int size,
    required int offset,
  }) async {
    if (size <= 0) return const [];
    final targetCount = (offset < 0 ? 0 : offset) + size;
    final batchSize = (size * 3).clamp(50, 500);
    const maxPages = 10;

    final seenAlbumIds = <String>{};
    final albumIds = <String>[];
    final playCountByAlbumId = <String, int>{};
    final lastPlayedByAlbumId = <String, String>{};
    var songStartIndex = 0;

    for (var page = 0; page < maxPages && albumIds.length < targetCount; page++) {
      final songsRes = await _get('/Users/$userId/Items', {
        'IncludeItemTypes': 'Audio',
        'Recursive': true,
        'SortBy': sortBy,
        'SortOrder': 'Descending',
        'Filters': 'IsPlayed',
        'StartIndex': songStartIndex,
        'Limit': batchSize,
        // Emby rejects unknown ItemFields such as 'AlbumId' (HTTP 400); AlbumId is
        // returned by default on Audio items. Request UserData fields instead so we
        // can also populate album playCount and lastPlayed.
        'Fields': 'UserData,UserDataPlayCount,UserDataLastPlayedDate',
      });

      final songItems = songsRes['Items'] as List? ?? [];
      if (songItems.isEmpty) break;

      for (final s in songItems) {
        if (s is! Map) continue;
        final aid = (s['AlbumId'] as String?)?.trim() ?? '';
        if (aid.isEmpty) continue;

        final userData = s['UserData'];
        if (userData is Map) {
          final playCount = (userData['PlayCount'] as num?)?.toInt() ?? 0;
          if (playCount > 0) {
            playCountByAlbumId[aid] = (playCountByAlbumId[aid] ?? 0) + playCount;
          }
          final lastPlayed = userData['LastPlayedDate'] as String?;
          if (lastPlayed != null && lastPlayed.isNotEmpty) {
            final prev = lastPlayedByAlbumId[aid];
            if (prev == null || lastPlayed.compareTo(prev) > 0) {
              lastPlayedByAlbumId[aid] = lastPlayed;
            }
          }
        }

        if (seenAlbumIds.add(aid)) {
          albumIds.add(aid);
          if (albumIds.length >= targetCount) break;
        }
      }

      songStartIndex += songItems.length;
      if (songItems.length < batchSize) break;
    }

    final safeOffset = offset < 0 ? 0 : offset;
    if (safeOffset >= albumIds.length) return const [];
    final pageAlbumIds = albumIds.skip(safeOffset).take(size).toList();
    if (pageAlbumIds.isEmpty) return const [];

    final albumsRes = await _get('/Users/$userId/Items', {
      'Ids': pageAlbumIds.join(','),
      'Recursive': true,
      'IncludeItemTypes': 'MusicAlbum',
      'Fields': _albumFields,
    });
    final rawAlbums = (albumsRes['Items'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(normalizeAlbumItem)
        .toList();
    final albumMap = <String, Map<String, dynamic>>{};
    for (final a in rawAlbums) {
      final id = a['id'] as String? ?? '';
      if (id.isEmpty) continue;
      final aggregatedPlayCount = playCountByAlbumId[id];
      final aggregatedLastPlayed = lastPlayedByAlbumId[id];
      albumMap[id] = {
        ...a,
        if (aggregatedPlayCount != null && aggregatedPlayCount > 0)
          'playCount': aggregatedPlayCount,
        'lastPlayed': ?aggregatedLastPlayed,
      };
    }
    return [
      for (final id in albumIds)
        if (albumMap.containsKey(id)) albumMap[id]!,
    ];
  }

  /// Fetches details for an album including its songs.
  Future<Map<String, dynamic>?> getAlbum(String albumId) async {
    final session = await authenticate();

    // 1. Fetch album item info
    Map<String, dynamic>? albumInfo;
    try {
      albumInfo = await _get(
        '/Users/${session.userId}/Items/$albumId',
        {'Fields': _albumFields},
      );
    } catch (_) {}

    // 2. Fetch tracks belonging to this album
    final tracksRes = await _get(
      '/Users/${session.userId}/Items',
      {
        'ParentId': albumId,
        'IncludeItemTypes': 'Audio',
        'SortBy': 'ParentIndexNumber,IndexNumber,SortName',
        'SortOrder': 'Ascending',
      },
    );

    final rawTracks = tracksRes['Items'] as List? ?? [];
    final normalizedTracks = rawTracks
        .whereType<Map<String, dynamic>>()
        .map(normalizeSongItem)
        .toList();

    final result = albumInfo != null ? normalizeAlbumItem(albumInfo) : <String, dynamic>{'id': albumId};
    result['song'] = normalizedTracks;
    if (normalizedTracks.isNotEmpty) {
      result['songCount'] = normalizedTracks.length;
    }
    return result;
  }

  /// Fetches artist details including their albums and songs.
  Future<Map<String, dynamic>?> getArtist(String artistId, {String? artistName}) async {
    final session = await authenticate();
    String resolvedId = artistId.trim();

    // 0. If artistId is empty, try to resolve by artistName
    if (resolvedId.isEmpty && artistName != null && artistName.trim().isNotEmpty) {
      final targetName = artistName.trim();
      final lowerTarget = targetName.toLowerCase();
      try {
        final searchRes = await _get(
          '/Users/${session.userId}/Items',
          {
            'IncludeItemTypes': 'MusicArtist',
            'SearchTerm': targetName,
            'Recursive': true,
            'Limit': 10,
          },
        );
        final items = (searchRes['Items'] as List? ?? [])
            .whereType<Map<String, dynamic>>()
            .toList();
        if (items.isNotEmpty) {
          final exactMatch = items.cast<Map<String, dynamic>?>().firstWhere(
                (item) =>
                    ((item?['Name'] as String?) ?? '').trim().toLowerCase() ==
                    lowerTarget,
                orElse: () => null,
              );
          resolvedId =
              ((exactMatch ?? items.first)['Id'] as String? ?? '').trim();
        }
      } catch (_) {}
    }

    if (resolvedId.isEmpty) {
      return null;
    }

    // Fetch artist item detail for UserData / IsFavorite
    Map<String, dynamic>? artistItem;
    try {
      artistItem = await _get('/Users/${session.userId}/Items/$resolvedId');
    } catch (_) {}
    final isStarred = artistItem?['UserData']?['IsFavorite'] == true;
    final resolvedName = artistItem?['Name'] as String? ?? artistName ?? '';

    // 1. Fetch artist albums
    final albumsRes = await _get(
      '/Users/${session.userId}/Items',
      {
        'ArtistIds': resolvedId,
        'IncludeItemTypes': 'MusicAlbum',
        'Recursive': true,
        'SortBy': 'ProductionYear,SortName',
        'SortOrder': 'Descending',
        'Fields': _albumFields,
      },
    );
    final rawAlbums = albumsRes['Items'] as List? ?? [];
    final normalizedAlbums = rawAlbums
        .whereType<Map<String, dynamic>>()
        .map(normalizeAlbumItem)
        .toList();

    // 2. Fetch artist songs with pagination to avoid truncating artists with >200 tracks
    const pageSize = 200;
    const maxPages = 50;
    final normalizedSongs = <Map<String, dynamic>>[];
    final seenSongIds = <String>{};
    var offset = 0;

    for (var page = 0; page < maxPages; page++) {
      final songsRes = await _get(
        '/Users/${session.userId}/Items',
        {
          'ArtistIds': resolvedId,
          'IncludeItemTypes': 'Audio',
          'Recursive': true,
          'SortBy': 'SortName',
          'SortOrder': 'Ascending',
          'StartIndex': offset,
          'Limit': pageSize,
        },
      );
      final rawSongs = songsRes['Items'] as List? ?? [];
      if (rawSongs.isEmpty) break;

      var added = 0;
      for (final item in rawSongs.whereType<Map<String, dynamic>>()) {
        final normalized = normalizeSongItem(item);
        final id = normalized['id'] as String? ?? '';
        if (id.isNotEmpty && !seenSongIds.add(id)) continue;
        normalizedSongs.add(normalized);
        added++;
      }

      offset += rawSongs.length;
      if (added == 0 || rawSongs.length < pageSize) break;
    }

    return {
      'id': resolvedId,
      'name': resolvedName,
      'album': normalizedAlbums,
      'song': normalizedSongs,
      'starred': isStarred ? DateTime.now().toIso8601String() : null,
      'isFavorite': isStarred,
    };
  }

  /// Fetches artist info / biography.
  Future<Map<String, dynamic>?> getArtistInfo(String artistId) async {
    try {
      final session = await authenticate();
      final item = await _get('/Users/${session.userId}/Items/$artistId');
      final overview = item['Overview'] as String? ?? '';
      return {
        'biography': overview,
        'musicBrainzId': (item['ProviderIds'] as Map?)?['MusicBrainzArtist'] as String?,
      };
    } catch (_) {
      return null;
    }
  }

  /// Fetches a single song by ID.
  Future<Map<String, dynamic>?> getSong(String songId) async {
    try {
      final session = await authenticate();
      final item = await _get('/Users/${session.userId}/Items/$songId');
      return normalizeSongItem(item);
    } catch (_) {
      return null;
    }
  }

  /// Fetches total song and album counts from Jellyfin using `Limit=0`.
  Future<({int? songCount, int? albumCount})> getLibraryCounts() async {
    final session = await authenticate();
    int? songCount;
    int? albumCount;
    try {
      final results = await Future.wait([
        _get(
          '/Users/${session.userId}/Items',
          {
            'IncludeItemTypes': 'Audio',
            'Recursive': true,
            'Limit': 0,
          },
        ),
        _get(
          '/Users/${session.userId}/Items',
          {
            'IncludeItemTypes': 'MusicAlbum',
            'Recursive': true,
            'Limit': 0,
          },
        ),
      ]);
      songCount = (results[0]['TotalRecordCount'] as num?)?.toInt();
      albumCount = (results[1]['TotalRecordCount'] as num?)?.toInt();
    } catch (_) {}
    return (songCount: songCount, albumCount: albumCount);
  }

  /// Fetches songs list with search, pagination, and sorting.
  Future<List<Map<String, dynamic>>> getSongs({
    String query = '',
    int count = 500,
    int offset = 0,
    String? sortBy,
    bool sortAsc = true,
  }) async {
    final session = await authenticate();
    final params = <String, dynamic>{
      'IncludeItemTypes': 'Audio',
      'Recursive': true,
      'StartIndex': offset,
      'Limit': count,
      'SortBy': sortBy ?? 'SortName',
      'SortOrder': sortAsc ? 'Ascending' : 'Descending',
    };
    if (query.trim().isNotEmpty) {
      params['SearchTerm'] = query.trim();
    }

    final res = await _get('/Users/${session.userId}/Items', params);
    final items = res['Items'] as List? ?? [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(normalizeSongItem)
        .toList();
  }

  /// Fetches random songs from the Jellyfin server using server-side random sorting.
  Future<List<Map<String, dynamic>>> getRandomSongs({int size = 500}) async {
    return getSongs(
      count: size,
      offset: 0,
      sortBy: 'Random',
      sortAsc: true,
    );
  }

  /// Fetches music genres with song / album counts.
  ///
  /// 统一优先请求 `/MusicGenres`：
  /// - **Emby** 将音乐流派独立在 `/MusicGenres` 下（`/Genres` 仅含视频流派）。
  /// - **Jellyfin** 若不传音乐库 `parentId` 直接请求 `/Genres`，服务端只查询
  ///   `BaseItemKind.Genre` 实体，会漏掉仅作为 `BaseItemKind.MusicGenre` 存在的音乐流派；
  ///   而 `/MusicGenres` 直接调用 `GetMusicGenres` 返回全部音乐流派，且其 `Id` 在
  ///   `/Users/{userId}/Items?GenreIds=` 过滤中完全通用。
  /// - 若 `/MusicGenres` 返回空（例如部分兼容服务端），对非 Emby 服务端回退 `/Genres`；
  ///   若服务端未返回 `SongCount`/`ChildCount`，再通过 `Limit=0` 补齐真实歌曲数。
  Future<List<Map<String, dynamic>>> getGenres() async {
    final session = await authenticate();

    var items = await _fetchMusicGenreItems(session.userId);
    if (items.isEmpty && server.type != RemoteServerType.emby) {
      final res = await _get('/Genres', {
        'userId': session.userId,
        'includeItemTypes': 'Audio',
        'fields': 'ItemCounts',
        'sortBy': 'SortName',
        'sortOrder': 'Ascending',
      });
      items = res['Items'] as List? ?? [];
    }

    final genres = <Map<String, dynamic>>[];
    final missingCountIndices = <int>[];
    for (final item in items.whereType<Map<String, dynamic>>()) {
      final id = item['Id'] as String? ?? '';
      final name = item['Name'] as String? ?? '';
      if (id.isEmpty || name.isEmpty) continue;
      final rawSongCount = item['SongCount'] as num?;
      final rawChildCount = item['ChildCount'] as num?;
      final hasSongCount = rawSongCount != null || rawChildCount != null;
      final songCount = (rawSongCount ?? rawChildCount)?.toInt() ?? 0;
      if (hasSongCount && songCount <= 0) continue;
      final imageTags = item['ImageTags'];
      if (!hasSongCount) {
        missingCountIndices.add(genres.length);
      }
      genres.add({
        'id': id,
        'name': name,
        // Jellyfin /Genres 在 includeItemTypes 非空时会自动带上 ItemCounts；
        // Emby /MusicGenres 不返回计数，后续补齐 TotalRecordCount。
        'songCount': songCount,
        'albumCount': (item['AlbumCount'] as num?)?.toInt() ?? 0,
        'coverArt':
            imageTags is Map && imageTags.containsKey('Primary') ? id : null,
      });
    }

    if (missingCountIndices.isNotEmpty) {
      final confirmedZeroIndices = await _populateGenreSongCounts(
        session.userId,
        genres,
        missingCountIndices,
      );
      if (confirmedZeroIndices.isNotEmpty) {
        final sorted = confirmedZeroIndices.toList()
          ..sort((a, b) => b.compareTo(a));
        for (final idx in sorted) {
          genres.removeAt(idx);
        }
      }
    }
    return genres;
  }

  Future<List<dynamic>> _fetchMusicGenreItems(String userId) async {
    final res = await _get('/MusicGenres', {
      'userId': userId,
      'includeItemTypes': 'Audio',
      'fields': 'ItemCounts',
      'sortBy': 'SortName',
      'sortOrder': 'Ascending',
    });
    return res['Items'] as List? ?? [];
  }

  /// 并发补齐服务端未返回 `SongCount`/`ChildCount` 时的流派歌曲数，
  /// 返回确认歌曲数为 0 的索引集合以便剔除空流派。
  Future<Set<int>> _populateGenreSongCounts(
    String userId,
    List<Map<String, dynamic>> genres,
    List<int> indices,
  ) async {
    final confirmedZeroIndices = <int>{};
    const batchSize = 6;
    for (var start = 0; start < indices.length; start += batchSize) {
      final end = (start + batchSize).clamp(0, indices.length);
      final batch = indices.sublist(start, end);
      await Future.wait(
        batch.map((idx) async {
          final genreId = genres[idx]['id'] as String;
          try {
            final res = await _get('/Users/$userId/Items', {
              'IncludeItemTypes': 'Audio',
              'Recursive': true,
              'GenreIds': genreId,
              'Limit': 0,
            });
            final total = (res['TotalRecordCount'] as num?)?.toInt();
            if (total != null) {
              genres[idx]['songCount'] = total;
              if (total <= 0) {
                confirmedZeroIndices.add(idx);
              }
            }
          } catch (_) {
            // 单个流派计数失败时保留 0，不阻断流派列表展示。
          }
        }),
      );
    }
    return confirmedZeroIndices;
  }

  /// Fetches songs belonging to a genre, matched by Jellyfin genre id.
  Future<List<Map<String, dynamic>>> getSongsByGenre(
    String genreId, {
    int count = 500,
    int offset = 0,
  }) async {
    final session = await authenticate();
    final res = await _get('/Users/${session.userId}/Items', {
      'IncludeItemTypes': 'Audio',
      'Recursive': true,
      'GenreIds': genreId,
      'StartIndex': offset,
      'Limit': count,
      'SortBy': 'SortName',
      'SortOrder': 'Ascending',
      'Fields': 'Genres',
    });

    final items = res['Items'] as List? ?? [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(normalizeSongItem)
        .toList();
  }

  /// Fetches all playlists.
  Future<List<Map<String, dynamic>>> getPlaylists() async {
    final session = await authenticate();
    final res = await _get(
      '/Users/${session.userId}/Items',
      {
        'IncludeItemTypes': 'Playlist',
        'Recursive': true,
        'SortBy': 'SortName',
        'SortOrder': 'Ascending',
        'Fields': 'ItemCounts,ChildCount,CumulativeRunTimeTicks,PrimaryImageAspectRatio',
      },
    );

    final items = res['Items'] as List? ?? [];
    return items.whereType<Map<String, dynamic>>().map((item) {
      final id = item['Id'] as String? ?? '';
      final name = item['Name'] as String? ?? '';
      final songCount = item['ChildCount'] as int? ?? item['SongCount'] as int? ?? 0;
      final ticks = item['RunTimeTicks'] as num? ?? 0;
      return {
        'id': id,
        'name': name,
        'songCount': songCount,
        'duration': (ticks / 10000000).round(),
        'coverArt': id,
      };
    }).toList();
  }

  /// Fetches playlist details including songs.
  Future<Map<String, dynamic>?> getPlaylist(String playlistId) async {
    final session = await authenticate();
    final res = await _get(
      '/Playlists/$playlistId/Items',
      {
        'userId': session.userId,
      },
    );

    final items = res['Items'] as List? ?? [];
    final tracks = items
        .whereType<Map<String, dynamic>>()
        .map(normalizeSongItem)
        .toList();

    return {
      'id': playlistId,
      'entry': tracks,
      'song': tracks,
    };
  }

  /// Star / favorite or unstar an item.
  Future<bool> setFavorite(String itemId, bool isFavorite) async {
    final session = await authenticate();
    try {
      if (isFavorite) {
        await _dio.post<dynamic>(
          '$baseUrl/Users/${session.userId}/FavoriteItems/$itemId',
          options: Options(
            headers: _authHeaders(session.token),
          ),
        );
      } else {
        await _dio.delete<dynamic>(
          '$baseUrl/Users/${session.userId}/FavoriteItems/$itemId',
          options: Options(
            headers: _authHeaders(session.token),
          ),
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Stars (favorites) a song, album, or artist.
  Future<bool> star({
    String? id,
    String? albumId,
    String? artistId,
  }) async {
    final targetId = id ?? albumId ?? artistId;
    if (targetId == null) return false;
    return setFavorite(targetId, true);
  }

  /// Unstars (removes from favorites) a song, album, or artist.
  Future<bool> unstar({
    String? id,
    String? albumId,
    String? artistId,
  }) async {
    final targetId = id ?? albumId ?? artistId;
    if (targetId == null) return false;
    return setFavorite(targetId, false);
  }

  /// Fetches starred / favorite songs.
  Future<List<Map<String, dynamic>>> getStarredSongs() async {
    final session = await authenticate();
    final res = await _get(
      '/Users/${session.userId}/Items',
      {
        'IncludeItemTypes': 'Audio',
        'Filters': 'IsFavorite',
        'Recursive': true,
        'SortBy': 'SortName',
        'SortOrder': 'Ascending',
      },
    );

    final items = res['Items'] as List? ?? [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(normalizeSongItem)
        .toList();
  }

  /// Fetches starred / favorite albums.
  Future<List<Map<String, dynamic>>> getStarredAlbums() async {
    final session = await authenticate();
    final res = await _get(
      '/Users/${session.userId}/Items',
      {
        'IncludeItemTypes': 'MusicAlbum',
        'Filters': 'IsFavorite',
        'Recursive': true,
        'SortBy': 'SortName',
        'SortOrder': 'Ascending',
        'Fields': _albumFields,
      },
    );

    final items = res['Items'] as List? ?? [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(normalizeAlbumItem)
        .toList();
  }

  /// Fetches starred / favorite artists.
  Future<List<Map<String, dynamic>>> getStarredArtists() async {
    final session = await authenticate();
    final result = <Map<String, dynamic>>[];
    final seenIds = <String>{};

    // 1. Primary canonical Jellyfin user favorites query
    try {
      final res = await _get(
        '/Users/${session.userId}/Items',
        {
          'IncludeItemTypes': 'MusicArtist',
          'Filters': 'IsFavorite',
          'Recursive': true,
          'SortBy': 'SortName',
          'SortOrder': 'Ascending',
          'Fields': 'ItemCounts',
        },
      );
      final items = res['Items'] as List? ?? [];
      for (final item in items.whereType<Map<String, dynamic>>()) {
        final normalized = normalizeArtistItem(item);
        final id = normalized['id'] as String? ?? '';
        if (id.isNotEmpty && seenIds.add(id)) {
          result.add(normalized);
        }
      }
    } catch (_) {}

    // 2. Also check /Artists with Filters=IsFavorite for compatibility
    try {
      final res = await _get(
        '/Artists',
        {
          'userId': session.userId,
          'Filters': 'IsFavorite',
          'SortBy': 'SortName',
          'SortOrder': 'Ascending',
          'Recursive': true,
          'Fields': 'ItemCounts',
        },
      );
      final items = res['Items'] as List? ?? [];
      for (final item in items.whereType<Map<String, dynamic>>()) {
        final normalized = normalizeArtistItem(item);
        final id = normalized['id'] as String? ?? '';
        if (id.isNotEmpty && seenIds.add(id)) {
          result.add(normalized);
        }
      }
    } catch (_) {}

    return result;
  }

  /// Creates a playlist on the Jellyfin / Emby server.
  Future<Map<String, dynamic>?> createPlaylist({
    required String name,
    List<String>? songIds,
  }) async {
    final session = await authenticate();

    Future<Response<dynamic>> postWithQuery() {
      return _dio.post<dynamic>(
        '$baseUrl/Playlists',
        queryParameters: {
          'Name': name,
          'UserId': session.userId,
          'MediaType': 'Audio',
          if (songIds != null && songIds.isNotEmpty) 'Ids': songIds.join(','),
        },
        options: Options(
          headers: _authHeaders(session.token),
        ),
      );
    }

    try {
      Response<dynamic> res;
      if (server.type == RemoteServerType.emby) {
        res = await postWithQuery();
      } else {
        try {
          res = await _dio.post<dynamic>(
            '$baseUrl/Playlists',
            data: {
              'Name': name,
              'Ids': songIds ?? [],
              'UserId': session.userId,
              'MediaType': 'Audio',
            },
            options: Options(
              headers: {
                ..._authHeaders(session.token),
                'Content-Type': 'application/json',
              },
            ),
          );
        } on DioException catch (e) {
          final status = e.response?.statusCode;
          // 兼容用户以 Jellyfin 类型连接 Emby 的情况：JSON body 返回 400/500 时回退 Query Parameters。
          if (status == 400 || status == 500) {
            res = await postWithQuery();
          } else {
            rethrow;
          }
        }
      }
      final data = res.data;
      if (data is Map<String, dynamic>) {
        final createdId = (data['Id'] ?? data['id'])?.toString() ?? '';
        if (createdId.isEmpty) {
          return null;
        }
        return {
          'id': createdId,
          'name': name,
        };
      }
    } catch (e) {
      debugPrint('Error creating ${server.type.displayName} playlist: $e');
    }
    return null;
  }

  /// Updates a playlist on the Jellyfin / Emby server (renaming, adding, removing items).
  Future<bool> updatePlaylist({
    required String playlistId,
    String? name,
    List<String>? songIdsToAdd,
    List<int>? songIndexesToRemove,
  }) async {
    try {
      if (name != null && name.isNotEmpty) {
        await _withAuthRetry((session) async {
          if (server.type == RemoteServerType.emby) {
            // Emby requires the full item payload when posting to /Items/{id}.
            final existing =
                await _get('/Users/${session.userId}/Items/$playlistId');
            final payload = Map<String, dynamic>.from(existing);
            payload['Name'] = name;
            await _dio.post<dynamic>(
              '$baseUrl/Items/$playlistId',
              data: payload,
              options: Options(
                headers: {
                  ..._authHeaders(session.token),
                  'Content-Type': 'application/json',
                },
              ),
            );
          } else {
            await _dio.post<dynamic>(
              '$baseUrl/Items/$playlistId',
              data: {'Name': name, 'Id': playlistId},
              options: Options(
                headers: _authHeaders(session.token),
              ),
            );
          }
        });
      }
      if (songIdsToAdd != null && songIdsToAdd.isNotEmpty) {
        await _withAuthRetry(
          (session) => _dio.post<dynamic>(
            '$baseUrl/Playlists/$playlistId/Items',
            data: {},
            queryParameters: {
              'ids': songIdsToAdd.join(','),
              'userId': session.userId,
            },
            options: Options(
              headers: _authHeaders(session.token),
            ),
          ),
        );
      }
      if (songIndexesToRemove != null && songIndexesToRemove.isNotEmpty) {
        final removed = await _withAuthRetry((session) async {
          final itemsRes = await _dio.get<dynamic>(
            '$baseUrl/Playlists/$playlistId/Items',
            queryParameters: {'UserId': session.userId},
            options: Options(headers: _authHeaders(session.token)),
          );
          final data = _normalizeResponseData(itemsRes.data);
          final items = (data['Items'] as List? ?? const [])
              .whereType<Map>()
              .toList();
          final entryIds = <String>[];
          for (final idx in songIndexesToRemove) {
            if (idx < 0 || idx >= items.length) continue;
            final entryId =
                (items[idx]['PlaylistItemId'] ?? items[idx]['Id'])?.toString() ??
                    '';
            if (entryId.isNotEmpty) {
              entryIds.add(entryId);
            }
          }
          if (entryIds.isEmpty) {
            return false;
          }
          await _dio.delete<dynamic>(
            '$baseUrl/Playlists/$playlistId/Items',
            queryParameters: {'entryIds': entryIds.join(',')},
            options: Options(headers: _authHeaders(session.token)),
          );
          return true;
        });
        if (!removed) return false;
      }
      return true;
    } catch (e) {
      debugPrint('Error updating Jellyfin playlist: $e');
      return false;
    }
  }

  /// Moves an item in a playlist to a new index on the Jellyfin server.
  Future<bool> movePlaylistItem({
    required String playlistId,
    required String itemId,
    required int newIndex,
  }) async {
    try {
      await _withAuthRetry(
        (session) => _dio.post<dynamic>(
          '$baseUrl/Playlists/$playlistId/Items/$itemId/Move/$newIndex',
          options: Options(
            headers: _authHeaders(session.token),
          ),
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Error moving Jellyfin playlist item: $e');
      return false;
    }
  }

  /// Deletes a playlist on the Jellyfin server.
  Future<bool> deletePlaylist(String playlistId) async {
    try {
      await _withAuthRetry(
        (session) => _dio.delete<dynamic>(
          '$baseUrl/Items/$playlistId',
          options: Options(
            headers: _authHeaders(session.token),
          ),
        ),
      );
      return true;
    } catch (e) {
      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        debugPrint(
            '[Jellyfin] Error deleting playlist $playlistId: status $statusCode, body: ${e.response?.data}');
        if (statusCode == 403) {
          debugPrint(
              '[Jellyfin] Permission denied: Current user may lack "Allow media deletion" permission in Jellyfin dashboard.');
        }
      } else {
        debugPrint('[Jellyfin] Error deleting playlist $playlistId: $e');
      }
      return false;
    }
  }

  /// Searches songs, albums, and artists.
  Future<Map<String, dynamic>> search(
    String query, {
    int artistCount = 20,
    int albumCount = 20,
    int songCount = 50,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return {
        'song': <Map<String, dynamic>>[],
        'album': <Map<String, dynamic>>[],
        'artist': <Map<String, dynamic>>[],
      };
    }

    final session = await authenticate();

    Object? firstError;
    int failureCount = 0;

    Future<Map<String, dynamic>> runRequest(
      Future<Map<String, dynamic>> future,
    ) async {
      try {
        return await future;
      } catch (e) {
        failureCount++;
        firstError ??= e;
        return const <String, dynamic>{};
      }
    }

    final results = await Future.wait([
      runRequest(
        _get(
          '/Artists',
          {
            'userId': session.userId,
            'SearchTerm': trimmed,
            'Limit': artistCount,
            'Fields': 'ItemCounts',
          },
        ),
      ),
      runRequest(
        _get(
          '/Users/${session.userId}/Items',
          {
            'SearchTerm': trimmed,
            'IncludeItemTypes': 'MusicAlbum',
            'Recursive': true,
            'Limit': albumCount,
            'Fields': _albumFields,
          },
        ),
      ),
      runRequest(
        _get(
          '/Users/${session.userId}/Items',
          {
            'SearchTerm': trimmed,
            'IncludeItemTypes': 'Audio',
            'Recursive': true,
            'Limit': songCount,
          },
        ),
      ),
    ]);

    if (failureCount == results.length && firstError != null) {
      throw firstError!;
    }

    final artistItems = results[0]['Items'] as List? ?? [];
    final albumItems = results[1]['Items'] as List? ?? [];
    final songItems = results[2]['Items'] as List? ?? [];

    final artists = artistItems
        .whereType<Map<String, dynamic>>()
        .map(normalizeArtistItem)
        .toList();
    final albums = albumItems
        .whereType<Map<String, dynamic>>()
        .map(normalizeAlbumItem)
        .toList();
    final songs = songItems
        .whereType<Map<String, dynamic>>()
        .map(normalizeSongItem)
        .toList();

    return {
      'song': songs,
      'album': albums,
      'artist': artists,
    };
  }

  /// 拉取歌词，返回四态结论（hit / absent / unsupported / failed）。
  ///
  /// 支持 Jellyfin 10.9+ 的 `/Audio/{id}/Lyrics`；由于单首曲目无歌词时同样
  /// 返回 HTTP 404，404 仅视为当前曲目 `absent`，不写入服务端能力缓存。
  Future<MediaServerLyricsResult> fetchLyricsResult(
    String trackId, {
    CancelToken? cancelToken,
  }) async {
    final capabilities = MediaServerCapabilityCache.instance;
    const capability = MediaServerCapabilityCache.jellyfinLyricsEndpoint;

    if (capabilities.isUnsupported(server.id, capability)) {
      return const MediaServerLyricsResult.miss(
        MediaServerLyricsStatus.unsupported,
        diagnostic: 'cached',
      );
    }

    try {
      final res = await _withAuthRetry(
        (session) => _dio.get<dynamic>(
          '$baseUrl/Audio/$trackId/Lyrics',
          options: Options(headers: _authHeaders(session.token)),
          cancelToken: cancelToken,
        ),
      );
      final data = res.data;
      if (data is String && data.trim().isNotEmpty) {
        return MediaServerLyricsResult.hit(
          data,
          variant: 'jellyfin-text',
        );
      } else if (data is Map<String, dynamic>) {
        // Jellyfin lyrics structure (Lyrics / Lyrics.Lyrics / Lyrics.Lines)
        final lyricsObj = data['Lyrics'];
        if (lyricsObj is String && lyricsObj.trim().isNotEmpty) {
          return MediaServerLyricsResult.hit(
            lyricsObj,
            variant: 'jellyfin-text',
          );
        }
        final lines =
            (data['Lyrics'] is Map ? data['Lyrics']['Lines'] : data['Lines'])
                as List?;
        final parsed = _parseLyricsLines(lines);
        if (parsed != null) {
          return MediaServerLyricsResult.hit(
            parsed.text,
            variant: 'jellyfin-lines',
            synced: parsed.synced,
          );
        }
      }
      return const MediaServerLyricsResult.miss(
        MediaServerLyricsStatus.absent,
        diagnostic: 'empty',
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        return const MediaServerLyricsResult.miss(
          MediaServerLyricsStatus.failed,
          diagnostic: 'cancelled',
        );
      }
      final statusCode = e.response?.statusCode;
      if (statusCode == 404) {
        // Jellyfin 10.9+ 在单首曲目无歌词时同样返回 HTTP 404，不能据此将整个
        // 服务端标记为不支持歌词，否则会话内其余有歌词的曲目也会被跳过。
        return const MediaServerLyricsResult.miss(
          MediaServerLyricsStatus.absent,
          diagnostic: 'HTTP 404',
        );
      }
      if (statusCode == 401 || statusCode == 403) {
        return MediaServerLyricsResult.miss(
          MediaServerLyricsStatus.failed,
          diagnostic: 'HTTP $statusCode',
        );
      }
      return MediaServerLyricsResult.miss(
        MediaServerLyricsStatus.failed,
        diagnostic: e.message ?? e.toString(),
      );
    } catch (e) {
      return MediaServerLyricsResult.miss(
        MediaServerLyricsStatus.failed,
        diagnostic: e.toString(),
      );
    }
  }

  /// Jellyfin 的 `Lines` 数组转 LRC 或纯文本。
  ///
  /// `Start` 全为 0（服务端没有时间轴）时必须输出纯文本，否则会拼出一堆
  /// `[00:00.00]` 的假逐行歌词 —— 与 Subsonic 侧同一处理方式。
  ({String text, bool synced})? _parseLyricsLines(List? lines) {
    if (lines == null || lines.isEmpty) return null;

    final entries = lines.whereType<Map<String, dynamic>>().toList();
    if (entries.isEmpty) return null;

    final hasAnyStart = entries.any((line) {
      final start = line['Start'] as num?;
      return start != null && start > 0;
    });

    final buffer = StringBuffer();
    for (final line in entries) {
      final text = line['Text'] as String? ?? '';
      if (!hasAnyStart) {
        buffer.writeln(text);
        continue;
      }
      final startTicks = line['Start'] as num? ?? 0;
      final totalMillis = (startTicks / 10000).round();
      final minutes = (totalMillis ~/ 60000).toString().padLeft(2, '0');
      final seconds = ((totalMillis % 60000) ~/ 1000).toString().padLeft(2, '0');
      final millis = ((totalMillis % 1000) ~/ 10).toString().padLeft(2, '0');
      buffer.writeln('[$minutes:$seconds.$millis]$text');
    }
    final content = buffer.toString().trim();
    if (content.isEmpty) return null;
    return (text: content, synced: hasAnyStart);
  }

  /// Fetches songs sorted for library insights (DateCreated / DatePlayed / PlayCount).
  Future<List<Map<String, dynamic>>> getInsightSongs({
    required String sortBy,
    bool isPlayedOnly = false,
    int size = 100,
    int offset = 0,
  }) async {
    final session = await authenticate();
    final query = <String, dynamic>{
      'IncludeItemTypes': 'Audio',
      'Recursive': true,
      'StartIndex': offset,
      'Limit': size,
      'SortBy': sortBy,
      'SortOrder': 'Descending',
      'Fields': 'DateCreated,UserData,UserDataPlayCount,UserDataLastPlayedDate',
      if (isPlayedOnly) 'Filters': 'IsPlayed',
    };
    final res = await _get('/Users/${session.userId}/Items', query);
    final items = res['Items'] as List? ?? [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(normalizeSongItem)
        .toList();
  }

  static String _formatEmbyDatePlayed(DateTime utcTime) {
    final u = utcTime.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${u.year.toString().padLeft(4, '0')}'
        '${two(u.month)}'
        '${two(u.day)}'
        '${two(u.hour)}'
        '${two(u.minute)}'
        '${two(u.second)}';
  }

  /// Reports playback state to Jellyfin/Emby.
  ///
  /// When [submission] is `true`, marks the item as played via
  /// `POST /Users/{userId}/PlayedItems/{itemId}` with `datePlayed` so the
  /// server increments `PlayCount` and updates `LastPlayedDate` (`DatePlayed`)
  /// even for items that were already marked as played.
  /// Emby requires `DatePlayed` in `yyyyMMddHHmmss` UTC format (ISO-8601 fails
  /// with HTTP 500), whereas Jellyfin expects ISO-8601.
  /// When [submission] is `false`, reports active playback via
  /// `POST /Sessions/Playing`.
  Future<bool> reportPlayback({
    required String trackId,
    bool submission = true,
    int? positionMillis,
    int? playedAtMillis,
  }) async {
    if (trackId.trim().isEmpty) return false;
    try {
      final path = await _withAuthRetry((session) async {
        final targetPath = submission
            ? '/Users/${session.userId}/PlayedItems/$trackId'
            : '/Sessions/Playing';
        if (submission) {
          final playedAt = (playedAtMillis != null && playedAtMillis > 0)
              ? DateTime.fromMillisecondsSinceEpoch(playedAtMillis, isUtc: true)
              : DateTime.now().toUtc();
          Future<void> postPlayed(String datePlayedValue) => _dio.post<dynamic>(
                '$baseUrl$targetPath',
                queryParameters: {
                  'datePlayed': datePlayedValue,
                },
                options: Options(
                  headers: _authHeaders(session.token),
                ),
              );

          if (server.type == RemoteServerType.emby) {
            await postPlayed(_formatEmbyDatePlayed(playedAt));
          } else {
            try {
              await postPlayed(playedAt.toIso8601String());
            } on DioException catch (e) {
              final status = e.response?.statusCode;
              // 兼容用户以 Jellyfin 类型连接 Emby 的情况：ISO-8601 返回 400/500 时回退 yyyyMMddHHmmss。
              if (status == 400 || status == 500) {
                await postPlayed(_formatEmbyDatePlayed(playedAt));
              } else {
                rethrow;
              }
            }
          }
        } else {
          final positionTicks = positionMillis != null && positionMillis > 0
              ? positionMillis * 10000
              : 0;
          await _dio.post<dynamic>(
            '$baseUrl$targetPath',
            data: {
              'ItemId': trackId,
              'PositionTicks': positionTicks,
              'PlayMethod': 'DirectStream',
            },
            options: Options(
              headers: {
                ..._authHeaders(session.token),
                'Content-Type': 'application/json',
              },
            ),
          );
        }
        return targetPath;
      });
      return path.isNotEmpty;
    } catch (e) {
      debugPrint('JellyfinClient.reportPlayback failed ($trackId): $e');
      return false;
    }
  }
}
