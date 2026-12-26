import 'dart:convert';
import 'dart:io';
import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import '../../../models/music_file.dart';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_taglib/flutter_taglib.dart' show
    TagLibFile,
    TagLibAudioPropertiesStyle;
import 'package:path_provider/path_provider.dart';

import 'package:audio_core/audio_core.dart';
import '../remote_server_models.dart';
import '../remote_server_storage.dart';
import '../clients/subsonic_client.dart';
import '../clients/webdav_client.dart';
import '../clients/smb_client.dart';
import '../clients/jellyfin_client.dart';
import '../services/remote_payload_guard.dart';
import '../../lyrics/sources/media_server_lyrics_result.dart';
import 'local_stream_proxy.dart';
import '../../metadata/metadata_database.dart';

class RemoteUriInfo {
  final RemoteServerType type;
  final String serverId;
  final String trackIdOrPath;
  final Map<String, String> queryParameters;

  const RemoteUriInfo({
    required this.type,
    required this.serverId,
    required this.trackIdOrPath,
    this.queryParameters = const {},
  });
}

class RemoteMediaResolver {
  final RemoteServerStorage storage;
  final AudioStreamCacheManager cacheManager;

  RemoteMediaResolver({
    required this.storage,
    AudioStreamCacheManager? cacheManager,
  }) : cacheManager = cacheManager ?? AudioStreamCacheManager();

  /// Checks if a file path is a remote virtual URI.
  static bool isRemoteUri(String path) {
    return path.startsWith('subsonic://') ||
        path.startsWith('webdav://') ||
        path.startsWith('smb://') ||
        path.startsWith('jellyfin://') ||
        path.startsWith('emby://');
  }

  /// Parses a remote virtual URI.
  static RemoteUriInfo? parseUri(String uriString) {
    if (!isRemoteUri(uriString)) return null;
    try {
      final schemeEnd = uriString.indexOf('://');
      if (schemeEnd > 0) {
        final scheme = uriString.substring(0, schemeEnd).toLowerCase();
        final rest = uriString.substring(schemeEnd + 3);
        final slashIdx = rest.indexOf('/');
        final queryIdx = rest.indexOf('?');

        final serverId = slashIdx >= 0
            ? rest.substring(0, slashIdx)
            : (queryIdx >= 0 ? rest.substring(0, queryIdx) : rest);

        String rawPath = slashIdx >= 0
            ? (queryIdx >= 0
                ? rest.substring(slashIdx, queryIdx)
                : rest.substring(slashIdx))
            : '';

        Map<String, String> queryParams = const {};
        if (queryIdx >= 0) {
          final queryStr = rest.substring(queryIdx + 1);
          try {
            queryParams = Uri.splitQueryString(queryStr);
          } catch (_) {}
        }

        if (scheme == 'subsonic') {
          var trackId = rawPath.startsWith('/') ? rawPath.substring(1) : rawPath;
          try {
            trackId = Uri.decodeFull(trackId);
          } catch (_) {}
          return RemoteUriInfo(
            type: RemoteServerType.subsonic,
            serverId: serverId,
            trackIdOrPath: trackId,
            queryParameters: queryParams,
          );
        } else if (scheme == 'jellyfin' || scheme == 'emby') {
          var trackId = rawPath.startsWith('/') ? rawPath.substring(1) : rawPath;
          try {
            trackId = Uri.decodeFull(trackId);
          } catch (_) {}
          return RemoteUriInfo(
            type: scheme == 'emby'
                ? RemoteServerType.emby
                : RemoteServerType.jellyfin,
            serverId: serverId,
            trackIdOrPath: trackId,
            queryParameters: queryParams,
          );
        } else if (scheme == 'webdav') {
          var cleanPath = rawPath.isNotEmpty ? rawPath : '/';
          if (!cleanPath.startsWith('/')) cleanPath = '/$cleanPath';
          try {
            cleanPath = Uri.decodeFull(cleanPath);
          } catch (_) {}
          return RemoteUriInfo(
            type: RemoteServerType.webdav,
            serverId: serverId,
            trackIdOrPath: cleanPath,
            queryParameters: queryParams,
          );
        } else if (scheme == 'smb') {
          var cleanPath = rawPath.startsWith('/') ? rawPath.substring(1) : rawPath;
          try {
            cleanPath = Uri.decodeFull(cleanPath);
          } catch (_) {}
          return RemoteUriInfo(
            type: RemoteServerType.smb,
            serverId: serverId,
            trackIdOrPath: cleanPath,
            queryParameters: queryParams,
          );
        }
      }
    } catch (_) {}
    return null;
  }

  /// Builds a Subsonic virtual URI.
  static String buildSubsonicUri(String serverId, String trackId) {
    return 'subsonic://$serverId/$trackId';
  }

  /// Builds a Jellyfin virtual URI.
  static String buildJellyfinUri(String serverId, String trackId) {
    return 'jellyfin://$serverId/$trackId';
  }

  /// Builds an Emby virtual URI.
  static String buildEmbyUri(String serverId, String trackId) {
    return 'emby://$serverId/$trackId';
  }

  /// Extracts remote track ID from a [MusicFile] or URI path for any remote server.
  static String? extractTrackId(MusicFile song) {
    final info = parseUri(song.path);
    if (info != null && info.trackIdOrPath.isNotEmpty) {
      return info.trackIdOrPath;
    }
    return extractSubsonicTrackId(song);
  }

  /// Extracts the raw cover art ID from a remote [MusicFile]'s `artworkPath`
  /// (stripping `<type>-cover://<serverId>/` prefixes for Subsonic, Jellyfin,
  /// and Emby), falling back to [extractTrackId] when unavailable.
  static String? extractCoverArtId(MusicFile song) {
    final artworkPath = song.artworkPath;
    if (artworkPath != null && artworkPath.isNotEmpty) {
      final match = RegExp(
        r'^(?:subsonic|jellyfin|emby)-cover://(?:[^/]+/)?(.+)$',
      ).firstMatch(artworkPath);
      if (match != null) {
        final id = match.group(1);
        if (id != null && id.isNotEmpty) return id;
      } else if (!artworkPath.contains('://') &&
          !artworkPath.startsWith('/') &&
          !RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(artworkPath)) {
        return artworkPath;
      }
    }
    final trackId = extractTrackId(song);
    return (trackId != null && trackId.isNotEmpty) ? trackId : null;
  }

  /// Extracts Subsonic track ID from a [MusicFile] or URI path.
  static String? extractSubsonicTrackId(MusicFile song) {
    final info = parseUri(song.path);
    if (info != null &&
        info.type == RemoteServerType.subsonic &&
        info.trackIdOrPath.isNotEmpty) {
      return info.trackIdOrPath;
    }
    if (song.path.startsWith('subsonic://')) {
      final uri = Uri.tryParse(song.path) ?? Uri.tryParse(Uri.encodeFull(song.path));
      if (uri != null && uri.pathSegments.isNotEmpty) {
        return uri.pathSegments.join('/');
      }
    }
    if (song.path.contains('/track_')) {
      return song.path.split('/track_').last;
    }
    if (song.id != null && song.id! > 0) {
      return song.id.toString();
    }
    return null;
  }

  /// Builds a WebDAV virtual URI.
  static String buildWebDavUri(String serverId, String relativePath) {
    var clean = relativePath.trim();
    if (!clean.startsWith('/')) clean = '/$clean';
    return 'webdav://$serverId$clean';
  }

  /// Builds a virtual URI for either WebDAV or SMB remote servers.
  static String buildRemoteUri(RemoteServer server, String relativePath) {
    var clean = relativePath.trim();
    if (!clean.startsWith('/')) clean = '/$clean';
    if (server.type == RemoteServerType.smb) {
      return 'smb://${server.id}$clean';
    }
    return 'webdav://${server.id}$clean';
  }

  /// Builds an SMB virtual URI.
  static String buildSmbUri(String serverId, String share, String relativePath) {
    var cleanShare = share.trim().replaceAll(RegExp(r'^/+|/+$'), '');
    var cleanPath = relativePath.trim();
    if (cleanPath.startsWith('/')) cleanPath = cleanPath.substring(1);
    return 'smb://$serverId/$cleanShare/$cleanPath';
  }

  /// Parses SMB path segments (share, relativePath) from trackIdOrPath.
  static (String share, String relativePath) parseSmbParts(String trackIdOrPath) {
    var clean = trackIdOrPath.startsWith('/') ? trackIdOrPath.substring(1) : trackIdOrPath;
    final slashIdx = clean.indexOf('/');
    if (slashIdx >= 0) {
      final share = clean.substring(0, slashIdx);
      final path = clean.substring(slashIdx + 1);
      return (share, path);
    }
    return (clean, '');
  }

  /// Converts a cacheKey (e.g. `serverId:path`) back to its virtual URI (`webdav://...` or `subsonic://...` or `smb://...` or `jellyfin://...`).
  static String? uriFromCacheKey(String cacheKey, [RemoteServerStorage? storage]) {
    final idx = cacheKey.indexOf(':');
    if (idx <= 0) return null;
    final serverId = cacheKey.substring(0, idx);
    var trackIdOrPath = cacheKey.substring(idx + 1);
    trackIdOrPath = trackIdOrPath.replaceFirst(RegExp(r':br\d+$'), '');
    try {
      trackIdOrPath = Uri.decodeFull(trackIdOrPath);
    } catch (_) {}

    if (storage != null) {
      final servers = storage.loadServers();
      final server = servers.cast<RemoteServer?>().firstWhere(
            (s) => s?.id == serverId,
            orElse: () => null,
          );
      if (server != null) {
        if (server.type == RemoteServerType.smb) {
          final clean = trackIdOrPath.startsWith('/') ? trackIdOrPath.substring(1) : trackIdOrPath;
          return 'smb://$serverId/$clean';
        } else if (server.type == RemoteServerType.webdav) {
          return buildWebDavUri(serverId, trackIdOrPath);
        } else if (server.type == RemoteServerType.jellyfin) {
          return buildJellyfinUri(serverId, trackIdOrPath);
        } else if (server.type == RemoteServerType.emby) {
          return buildEmbyUri(serverId, trackIdOrPath);
        } else {
          return buildSubsonicUri(serverId, trackIdOrPath);
        }
      }
    }

    if (trackIdOrPath.startsWith('/')) {
      return buildWebDavUri(serverId, trackIdOrPath);
    } else if (trackIdOrPath.contains('/')) {
      return 'smb://$serverId/$trackIdOrPath';
    } else {
      return buildSubsonicUri(serverId, trackIdOrPath);
    }
  }

  /// Resolves a remote virtual URI into a [ResolvedAudioUri] with URL, headers, and cacheKey for [AudioCoreController].
  Future<ResolvedAudioUri> resolvePlayableSource(String remoteUri, {int? maxBitRate}) async {
    final info = parseUri(remoteUri);
    if (info == null) {
      return ResolvedAudioUri(uri: remoteUri);
    }

    final servers = storage.loadServers();
    final server = servers.cast<RemoteServer?>().firstWhere(
      (s) => s?.id == info.serverId,
      orElse: () => null,
    );

    final effectiveBitRate = info.type.isMediaLibrary
        ? (maxBitRate ?? server?.maxBitRate)
        : null;
    final cacheKey = (effectiveBitRate != null && effectiveBitRate > 0)
        ? '${info.serverId}:${info.trackIdOrPath}:br$effectiveBitRate'
        : '${info.serverId}:${info.trackIdOrPath}';

    if (await cacheManager.isTrackCached(cacheKey)) {
      final cachedFile = await cacheManager.getCacheFile(cacheKey);
      if (await cachedFile.exists() && await cachedFile.length() > 0) {
        await cacheManager.touchCacheFile(cachedFile);
        return ResolvedAudioUri(
          uri: cachedFile.path,
          cacheKey: cacheKey,
        );
      }
    }

    if (server == null) {
      throw StateError('Server with ID ${info.serverId} not found');
    }

    final password = await storage.getPassword(server.id) ?? '';

    if (info.type == RemoteServerType.subsonic) {
      final client = SubsonicClient(server: server, password: password);
      final streamUrl = client.buildStreamUrl(
        info.trackIdOrPath,
        maxBitRate: effectiveBitRate,
      );

      return ResolvedAudioUri(
        uri: streamUrl,
        cacheKey: cacheKey,
      );
    } else if (info.type.isJellyfinFamily) {
      final client = JellyfinClient(server: server, password: password);
      await client.authenticate();
      final streamUrl = client.buildStreamUrl(
        info.trackIdOrPath,
        maxBitRate: effectiveBitRate,
      );

      return ResolvedAudioUri(
        uri: streamUrl,
        cacheKey: cacheKey,
      );
    } else if (info.type == RemoteServerType.smb) {
      final parts = parseSmbParts(info.trackIdOrPath);
      final streamUrl = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: server.id,
        share: parts.$1,
        relativePath: parts.$2,
      );

      return ResolvedAudioUri(
        uri: streamUrl,
        cacheKey: cacheKey,
      );
    } else {
      final client = WebDavClient(server: server, password: password);
      final streamUrl = client.buildStreamUrl(info.trackIdOrPath);

      return ResolvedAudioUri(
        uri: streamUrl,
        headers: client.authHeaders,
        cacheKey: cacheKey,
      );
    }
  }

  /// Resolves a remote virtual URI into a local cached audio file path (downloading if necessary).
  Future<String> resolvePlayableLocalPath(String remoteUri, {int? maxBitRate}) async {
    final info = parseUri(remoteUri);
    if (info == null) {
      return remoteUri;
    }

    final resolved = await resolvePlayableSource(remoteUri, maxBitRate: maxBitRate);
    final cacheKey = resolved.cacheKey ?? remoteUri;

    final cached = await cacheManager.ensureTrackCached(
      cacheKey: cacheKey,
      remoteUrl: resolved.uri,
      headers: resolved.headers,
    );
    return cached.path;
  }

  /// Synchronously returns the deterministic local cache file path for a remote URI.
  String resolvePlayableLocalPathSync(String remoteUri) {
    final info = parseUri(remoteUri);
    if (info == null) return remoteUri;

    final dir = cacheManager.cacheDirectorySync;
    final hash = md5.convert(utf8.encode('${info.serverId}:${info.trackIdOrPath}')).toString();
    var ext = p.extension(info.trackIdOrPath);
    if (ext.contains('?')) {
      ext = ext.split('?').first;
    }
    if (ext.isEmpty || ext.length > 6 || !ext.startsWith('.')) {
      ext = '.cache';
    }
    final primaryPath = p.join(dir.path, '$hash$ext');
    if (ext != '.cache' && !File(primaryPath).existsSync()) {
      final legacyPath = p.join(dir.path, '$hash.cache');
      if (File(legacyPath).existsSync()) {
        return legacyPath;
      }
    }
    return primaryPath;
  }

  /// Constructs a [MusicFile] model from a Subsonic track JSON object.
  static MusicFile buildMusicFileFromSubsonic(
    Map<String, dynamic> trackJson,
    RemoteServer server,
  ) {
    final trackId = trackJson['id'] as String? ?? '';
    final title = trackJson['title'] as String? ?? '';
    final artist = extractDisplayArtist(trackJson);
    final albumArtist = extractAlbumArtist(trackJson);
    final album = trackJson['album'] as String?;
    final trackNumber = trackJson['track'] as int?;
    final discNumber = _readPositiveInt(trackJson['discNumber']);
    final discTotal = _readPositiveInt(
      trackJson['discTotal'] ?? trackJson['totalDiscs'],
    );
    final durationSeconds = trackJson['duration'] as int? ?? 0;
    final coverArt = trackJson['coverArt'] as String?;
    final suffix = trackJson['suffix'] as String? ?? 'mp3';

    final effectiveCoverArt = (coverArt != null && coverArt.isNotEmpty)
        ? coverArt
        : (trackId.isNotEmpty ? trackId : null);

    final uri = buildSubsonicUri(server.id, trackId);
    final year = trackJson['year'] as int?;
    final genre = trackJson['genre'] as String?;
    final genres = (genre != null && genre.trim().isNotEmpty)
        ? genre
            .split(RegExp(r'[;,/、\\|]'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet()
            .toList()
        : null;

    return MusicFile(
      path: uri,
      name: '$title.$suffix',
      title: title,
      artist: artist,
      albumArtist: albumArtist,
      album: album,
      trackNumber: trackNumber,
      discNumber: discNumber,
      discTotal: discTotal,
      durationMillis: durationSeconds * 1000,
      artworkPath: effectiveCoverArt != null
          ? 'subsonic-cover://${server.id}/$effectiveCoverArt'
          : null,
      isMissing: false,
      year: year != null && year > 0 ? year : null,
      genres: genres,
    );
  }

  /// Resolves the display artist of a Subsonic / OpenSubsonic track JSON.
  ///
  /// 优先级：`displayArtist`（OpenSubsonic）→ `artist`（旧字段）。
  static String? extractDisplayArtist(Map<String, dynamic> trackJson) {
    final display = trackJson['displayArtist'];
    if (display is String && display.trim().isNotEmpty) {
      return display.trim();
    }

    final legacy = trackJson['artist'];
    if (legacy is String && legacy.trim().isNotEmpty) {
      return legacy.trim();
    }

    return null;
  }

  /// Resolves the display artist of a remote album JSON.
  ///
  /// 优先级：`displayArtist`（OpenSubsonic）→ `displayAlbumArtist`（OpenSubsonic）→
  /// `albumArtists`（去重后 `; ` 拼接）→ `artist`（旧字段）。
  static String? extractAlbumDisplayArtist(Map<String, dynamic>? albumJson) {
    if (albumJson == null) return null;

    final display = albumJson['displayArtist'];
    if (display is String && display.trim().isNotEmpty) {
      return display.trim();
    }

    final displayAlbumArtist = albumJson['displayAlbumArtist'];
    if (displayAlbumArtist is String && displayAlbumArtist.trim().isNotEmpty) {
      return displayAlbumArtist.trim();
    }

    final albumArtists = albumJson['albumArtists'];
    if (albumArtists is List && albumArtists.isNotEmpty) {
      final names = <String>[];
      final seen = <String>{};
      for (final item in albumArtists) {
        if (item is Map) {
          final name = item['name'];
          if (name is String) {
            final trimmed = name.trim();
            if (trimmed.isNotEmpty && seen.add(trimmed.toLowerCase())) {
              names.add(trimmed);
            }
          }
        }
      }
      if (names.isNotEmpty) return names.join('; ');
    }

    final legacy = albumJson['artist'];
    if (legacy is String && legacy.trim().isNotEmpty) {
      return legacy.trim();
    }

    return null;
  }

  /// Resolves the album-level artist of a Subsonic / OpenSubsonic song json.
  ///
  /// 合辑（Various Artists）里每首歌的 `artist` 都不同，只有专辑艺术家是统一的，
  /// 下载时按它分层才不会把一张专辑拆成一堆目录。
  /// 优先级：`displayAlbumArtist`（OpenSubsonic）→ `albumArtists[0].name` → `albumArtist`（旧字段）。
  static String? extractAlbumArtist(Map<String, dynamic> trackJson) {
    final display = trackJson['displayAlbumArtist'];
    if (display is String && display.trim().isNotEmpty) {
      return display.trim();
    }

    final albumArtists = trackJson['albumArtists'];
    if (albumArtists is List && albumArtists.isNotEmpty) {
      final first = albumArtists.first;
      if (first is Map) {
        final name = first['name'];
        if (name is String && name.trim().isNotEmpty) return name.trim();
      }
    }

    final legacy = trackJson['albumArtist'] ?? trackJson['AlbumArtist'];
    if (legacy is String && legacy.trim().isNotEmpty) return legacy.trim();

    return null;
  }

  /// Constructs a [MusicFile] model from a Jellyfin track JSON object.
  static MusicFile buildMusicFileFromJellyfin(
    Map<String, dynamic> trackJson,
    RemoteServer server,
  ) {
    final trackId = trackJson['id'] as String? ?? '';
    final title = trackJson['title'] as String? ?? trackJson['name'] as String? ?? '';
    final artist = extractDisplayArtist(trackJson);
    final albumArtist = extractAlbumArtist(trackJson);
    final album = trackJson['album'] as String?;
    final trackNumber = trackJson['track'] as int?;
    final discNumber = _readPositiveInt(trackJson['discNumber']);
    final discTotal = _readPositiveInt(
      trackJson['discTotal'] ?? trackJson['totalDiscs'],
    );
    final durationSeconds = trackJson['duration'] as int? ?? 0;
    final coverArt = trackJson['coverArt'] as String?;
    final suffix = trackJson['suffix'] as String? ?? 'mp3';

    final effectiveCoverArt = (coverArt != null && coverArt.isNotEmpty)
        ? coverArt
        : (trackId.isNotEmpty ? trackId : null);

    final uri = server.type == RemoteServerType.emby
        ? buildEmbyUri(server.id, trackId)
        : buildJellyfinUri(server.id, trackId);
    final year = trackJson['ProductionYear'] as int? ?? trackJson['year'] as int?;
    List<String>? genres;
    if (trackJson['Genres'] is List) {
      genres = (trackJson['Genres'] as List)
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();
    } else if (trackJson['genre'] is String && (trackJson['genre'] as String).trim().isNotEmpty) {
      genres = (trackJson['genre'] as String)
          .split(RegExp(r'[;,/、\\|]'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();
    }

    return MusicFile(
      path: uri,
      name: '$title.$suffix',
      title: title,
      artist: artist,
      albumArtist: albumArtist,
      album: album,
      trackNumber: trackNumber,
      discNumber: discNumber,
      discTotal: discTotal,
      durationMillis: durationSeconds * 1000,
      artworkPath: effectiveCoverArt != null
          ? '${server.type.name}-cover://${server.id}/$effectiveCoverArt'
          : null,
      isMissing: false,
      year: year != null && year > 0 ? year : null,
      genres: genres,
    );
  }

  /// Constructs a [MusicFile] model from a [WebDavFile] for any remote server (WebDAV / SMB).
  static MusicFile buildMusicFile(
    WebDavFile file,
    RemoteServer server, {
    SongMetadata? metadata,
  }) {
    final uri = buildRemoteUri(server, file.path);
    return _buildMusicFileFromMetadata(
      uri: uri,
      fileName: file.name,
      metadata: metadata,
    );
  }

  /// Constructs a [MusicFile] model from a [WebDavFile].
  static MusicFile buildMusicFileFromWebDav(
    WebDavFile file,
    RemoteServer server, {
    SongMetadata? metadata,
  }) => buildMusicFile(file, server, metadata: metadata);

  /// Constructs a [MusicFile] model from an [SmbFile].
  static MusicFile buildMusicFileFromSmb(
    SmbFile file,
    RemoteServer server, {
    SongMetadata? metadata,
  }) {
    final uri = buildSmbUri(server.id, file.share, file.path);
    return _buildMusicFileFromMetadata(
      uri: uri,
      fileName: file.name,
      metadata: metadata,
    );
  }

  /// Shared metadata -> [MusicFile] mapping for WebDAV / SMB file entries so
  /// both paths always expose the same fields (album artist, disc numbers, etc.).
  static MusicFile _buildMusicFileFromMetadata({
    required String uri,
    required String fileName,
    required SongMetadata? metadata,
  }) {
    final fallbackTitle = p.basenameWithoutExtension(fileName);
    final title = metadata != null && metadata.title.isNotEmpty
        ? metadata.title
        : fallbackTitle;
    final artist = metadata != null &&
            metadata.artist.isNotEmpty &&
            metadata.artist != 'Unknown'
        ? metadata.artist
        : null;
    final album = metadata != null &&
            metadata.album.isNotEmpty &&
            metadata.album != 'Unknown'
        ? metadata.album
        : null;
    final albumArtist = _nonEmptyText(metadata?.albumArtist);

    return MusicFile(
      path: uri,
      name: fileName,
      title: title,
      artist: artist,
      albumArtist: albumArtist,
      album: album,
      trackNumber: metadata?.trackNumber,
      discNumber: metadata?.discNumber,
      discTotal: metadata?.discTotal,
      durationMillis: metadata?.duration,
      thumbnailPath: metadata?.thumbnailPath,
      artworkPath: metadata?.artworkPath,
      isMissing: false,
      year: metadata?.year,
      genres: metadata?.genres,
    );
  }

  static String? _nonEmptyText(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static int? _readPositiveInt(dynamic value) {
    final parsed = value is int
        ? value
        : (value is num ? value.toInt() : int.tryParse(value?.toString().trim() ?? ''));
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  /// Returns the artwork image URL if available for the given remote song.
  Future<String?> getArtworkUrl(MusicFile song, {int size = 400}) async {
    return getArtworkUrlFromUri(song.path, coverArtId: song.artworkPath, size: size);
  }

  /// Returns the artwork image URL if available for the given remote URI or cover art ID.
  Future<String?> getArtworkUrlFromUri(String remotePath, {String? coverArtId, int size = 400}) async {
    final info = parseUri(remotePath);
    if (info == null) return null;

    final servers = storage.loadServers();
    final server = servers.firstWhereOrNull((s) => s.id == info.serverId);
    if (server == null) return null;
    final password = await storage.getPassword(server.id) ?? '';

    if (info.type == RemoteServerType.subsonic) {
      var coverId = (coverArtId != null && coverArtId.isNotEmpty)
          ? coverArtId.replaceFirst('subsonic-cover://', '')
          : info.trackIdOrPath;
      if (coverId.startsWith('${server.id}/')) {
        coverId = coverId.substring('${server.id}/'.length);
      }
      final client = SubsonicClient(server: server, password: password);
      return client.buildCoverArtUrl(coverId, size: size);
    } else if (info.type.isJellyfinFamily) {
      var coverId = (coverArtId != null && coverArtId.isNotEmpty)
          ? coverArtId.replaceFirst(RegExp(r'^(jellyfin|emby)-cover://'), '')
          : info.trackIdOrPath;
      if (coverId.startsWith('${server.id}/')) {
        coverId = coverId.substring('${server.id}/'.length);
      }
      final client = JellyfinClient(server: server, password: password);
      return client.buildCoverArtUrl(coverId, size: size);
    }
    return null;
  }

  /// Fetches raw artwork bytes for the given remote URI or cover art ID.
  Future<Uint8List?> getArtworkBytes(String remotePath, {String? coverArtId, int size = 500}) async {
    final info = parseUri(remotePath);
    if (info == null) return null;

    final servers = storage.loadServers();
    final server = servers.firstWhereOrNull((s) => s.id == info.serverId);
    if (server == null) return null;
    final password = await storage.getPassword(server.id) ?? '';

    if (info.type == RemoteServerType.subsonic) {
      var resolvedCoverId = (coverArtId != null && coverArtId.isNotEmpty)
          ? coverArtId.replaceFirst('subsonic-cover://', '')
          : info.trackIdOrPath;
      if (resolvedCoverId.startsWith('${server.id}/')) {
        resolvedCoverId = resolvedCoverId.substring('${server.id}/'.length);
      }
      final client = SubsonicClient(server: server, password: password);
      return client.getCoverArtBytes(resolvedCoverId, size: size);
    } else if (info.type.isJellyfinFamily) {
      var resolvedCoverId = (coverArtId != null && coverArtId.isNotEmpty)
          ? coverArtId.replaceFirst(RegExp(r'^(jellyfin|emby)-cover://'), '')
          : info.trackIdOrPath;
      if (resolvedCoverId.startsWith('${server.id}/')) {
        resolvedCoverId = resolvedCoverId.substring('${server.id}/'.length);
      }
      final client = JellyfinClient(server: server, password: password);
      return client.getCoverArtBytes(resolvedCoverId, size: size);
    }
    return null;
  }

  /// 读取与音频同目录、同名的 `.lrc` 旁挂文件（WebDAV / SMB）。
  ///
  /// 语义与本地文件系统的「同目录同名 lrc」完全一致，只是数据源换成了远端。
  /// 媒体库自带的歌词接口仍走 [fetchLyrics]，两者不再混在同一个方法里。
  Future<String?> fetchSidecarLrc(String songPath) async {
    final info = parseUri(songPath);
    if (info == null) return null;

    final servers = storage.loadServers();
    final server = servers.cast<RemoteServer?>().firstWhere(
      (s) => s?.id == info.serverId,
      orElse: () => null,
    );
    if (server == null) return null;
    final password = await storage.getPassword(server.id) ?? '';

    final lrcPath = '${p.withoutExtension(info.trackIdOrPath)}.lrc';

    if (info.type == RemoteServerType.webdav) {
      final client = WebDavClient(server: server, password: password);
      return client.getFileContent(lrcPath);
    }
    if (info.type == RemoteServerType.smb) {
      final parts = parseSmbParts(info.trackIdOrPath);
      final client = SmbClient(server: server, password: password);
      return client.readTextFile(
        parts.$1,
        '${p.withoutExtension(parts.$2)}.lrc',
      );
    }
    // 媒体库（subsonic / jellyfin）的曲目 id 不是路径，取不到旁挂文件。
    return null;
  }

  /// 通过 HTTP Range 读取远程音频文件的内嵌歌词。
  ///
  /// 复用与远程元数据扫描相同的通道：WebDAV 直接拼完整 URL 并带认证头，
  /// SMB 经 [LocalStreamProxy] 转成本地 206 代理，媒体库（subsonic / jellyfin）
  /// 走各自「不转码」的原始字节地址。TagLib 按需分片读取，不会下载整首音频。
  ///
  /// 返回 null 表示「没有内嵌歌词」或「本次没读到」——调用方不应把后者
  /// 当成确认无词而写入空缓存。
  Future<String?> fetchEmbeddedLyrics(String songPath) async {
    final info = parseUri(songPath);
    if (info == null) return null;

    final servers = storage.loadServers();
    final server = servers.cast<RemoteServer?>().firstWhere(
      (s) => s?.id == info.serverId,
      orElse: () => null,
    );
    if (server == null) return null;
    final password = await storage.getPassword(server.id) ?? '';

    final String url;
    Map<String, String>? headers;

    if (info.type == RemoteServerType.webdav) {
      final client = WebDavClient(server: server, password: password);
      url = client.buildFullUrl(info.trackIdOrPath);
      headers = client.authHeaders;
    } else if (info.type == RemoteServerType.smb) {
      final parts = parseSmbParts(info.trackIdOrPath);
      url = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: server.id,
        share: parts.$1,
        relativePath: parts.$2,
      );
    } else if (info.type == RemoteServerType.subsonic) {
      // 媒体库曲目也有内嵌标签：服务端歌词接口没命中时，这里按原始字节
      // 分片读一次文件标签。format=raw 才保证服务端不转码、可 Range。
      final client = SubsonicClient(server: server, password: password);
      url = client.buildRawStreamUrl(info.trackIdOrPath);
    } else if (info.type.isJellyfinFamily) {
      final client = JellyfinClient(server: server, password: password);
      try {
        // 同一 server 的会话是静态缓存的，已认证过时这一步不发请求。
        await client.authenticate();
      } catch (e) {
        debugPrint('[Lyrics] jellyfin auth failed before tag read: $e');
        return null;
      }
      url = client.buildRawStreamUrl(info.trackIdOrPath);
      headers = client.authHeaders;
    } else {
      return null;
    }

    final tagData = await TagLibFile.readMetadataAsync(
      url,
      headers: headers,
      audioPropertiesStyle: TagLibAudioPropertiesStyle.fast,
      readCover: false,
      timeout: const Duration(seconds: 10),
    );

    if (tagData == null) return null;

    final lyrics = tagData.lyrics.trim();
    if (lyrics.isEmpty) {
      if (tagData.readError) {
        // 短读导致的空不能当作「文件没有歌词」，交给上层继续下一层，
        // 也不写任何缓存。
        debugPrint(
          '[Lyrics] remote embedded lyrics not fully read -> "$songPath"',
        );
      }
      return null;
    }
    return lyrics;
  }

  /// 拉取媒体库自带的歌词（Subsonic / Navidrome、Jellyfin），返回四态结论。
  ///
  /// 与 [fetchSidecarLrc] 的分工：这里只问服务端要歌词，不碰文件系统；
  /// WebDAV 没有服务端歌词接口，SMB 同理，两者都返回 absent。
  Future<MediaServerLyricsResult> fetchLyrics(
    MusicFile song, {
    CancelToken? cancelToken,
  }) async {
    final info = parseUri(song.path);
    if (info == null) {
      return const MediaServerLyricsResult.miss(
        MediaServerLyricsStatus.absent,
        diagnostic: 'not a remote uri',
      );
    }

    final servers = storage.loadServers();
    final server = servers.where((s) => s.id == info.serverId).firstOrNull;
    if (server == null) {
      return const MediaServerLyricsResult.miss(
        MediaServerLyricsStatus.failed,
        diagnostic: 'server not found',
      );
    }
    final password = await storage.getPassword(server.id) ?? '';

    if (info.type == RemoteServerType.subsonic) {
      final client = SubsonicClient(server: server, password: password);
      return client.fetchLyricsResult(
        id: info.trackIdOrPath,
        artist: song.artist,
        title: song.title ?? song.name,
        cancelToken: cancelToken,
      );
    }
    if (info.type.isJellyfinFamily) {
      final client = JellyfinClient(server: server, password: password);
      return client.fetchLyricsResult(
        info.trackIdOrPath,
        cancelToken: cancelToken,
      );
    }
    // WebDAV 的同目录 `.lrc` 由 fetchSidecarLrc 统一处理（与本地文件同一层）。
    return const MediaServerLyricsResult.miss(
      MediaServerLyricsStatus.absent,
      diagnostic: 'no server lyrics api',
    );
  }

  /// Downloads or copies a cached remote track to a temporary file for local operations (e.g. transcoding).
  /// Returns the temporary [File].
  Future<File> downloadRemoteTrackToTempFile(
    MusicFile song, {
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final info = parseUri(song.path);
    if (info == null) {
      throw ArgumentError('Not a remote track: ${song.path}');
    }

    final servers = storage.loadServers();
    final server = servers.firstWhere(
      (s) => s.id == info.serverId,
      orElse: () => throw StateError('Server with ID ${info.serverId} not found'),
    );

    final cacheKey = '${server.id}:${info.trackIdOrPath}';

    final tempDir = await getTemporaryDirectory();
    final uniqueId = '${DateTime.now().microsecondsSinceEpoch}_${song.hashCode.abs()}';
    final taskTempDir = Directory(p.join(tempDir.path, 'transcode_temp', uniqueId));
    if (!await taskTempDir.exists()) {
      await taskTempDir.create(recursive: true);
    }

    // Determine extension
    String ext = p.extension(song.name);
    if (ext.isEmpty && info.trackIdOrPath.contains('.')) {
      ext = p.extension(info.trackIdOrPath);
    }
    if (ext.isEmpty) {
      ext = '.tmp';
    }

    final baseName = p.basenameWithoutExtension(song.name.isNotEmpty ? song.name : song.displayName);
    final sanitizedBaseName = baseName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final tempFilePath = p.join(taskTempDir.path, '$sanitizedBaseName$ext');
    final tempFile = File(tempFilePath);

    // 1. Check if audio is already cached in AudioStreamCacheManager
    if (await cacheManager.isTrackCached(cacheKey)) {
      final cachedFile = await cacheManager.getCacheFile(cacheKey);
      if (await cachedFile.exists() && await cachedFile.length() > 0) {
        await cachedFile.copy(tempFile.path);
        onProgress?.call(await tempFile.length(), await tempFile.length());
        return tempFile;
      }
    }

    // 2. Download from remote server
    final password = await storage.getPassword(server.id) ?? '';
    String downloadUrl;
    Map<String, String>? headers;

    // 每种协议必须用各自的客户端：Jellyfin 的曲目 id 不是路径，SMB 也不是
    // HTTP 资源，落到 WebDavClient 只会拼出一个必然 404 的 URL。
    if (info.type == RemoteServerType.subsonic) {
      final client = SubsonicClient(server: server, password: password);
      downloadUrl = client.buildDownloadUrl(info.trackIdOrPath);
    } else if (info.type.isJellyfinFamily) {
      final client = JellyfinClient(server: server, password: password);
      await client.authenticate();
      // maxBitRate: 0 → static=true，取原文件。转码 / AI 分析要的是源音频，
      // 拿服务端转码后的副本既降质又要多转一次。
      downloadUrl = client.buildStreamUrl(info.trackIdOrPath, maxBitRate: 0);
    } else if (info.type == RemoteServerType.smb) {
      final parts = parseSmbParts(info.trackIdOrPath);
      downloadUrl = await LocalStreamProxy.instance.buildSmbStreamUrl(
        serverId: server.id,
        share: parts.$1,
        relativePath: parts.$2,
      );
    } else {
      final client = WebDavClient(server: server, password: password);
      downloadUrl = client.buildStreamUrl(info.trackIdOrPath);
      headers = client.authHeaders;
    }

    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(minutes: 10),
        headers: headers,
      ),
    );

    if (server.ignoreSsl) {
      final adapter = dio.httpClientAdapter;
      if (adapter is IOHttpClientAdapter) {
        adapter.createHttpClient = () {
          final client = HttpClient();
          client.badCertificateCallback = (cert, host, port) => true;
          return client;
        };
      }
    }

    try {
      final response = await dio.download(
        downloadUrl,
        tempFile.path,
        onReceiveProgress: onProgress,
        cancelToken: cancelToken,
      );

      // 服务端失败同样是 200，只是响应体换成失败 JSON；反向代理出错时更可能是
      // 一张 HTML 错误页。不识别的话，转码/AI 分析拿到的是一个网页，报错会指向
      // ffmpeg / 音频解析器，掩盖真实原因。
      final payloadError = RemotePayloadGuard.inspect(
        tempFile,
        contentType: response.headers.value(HttpHeaders.contentTypeHeader),
        parseSubsonicError: info.type == RemoteServerType.subsonic,
      );
      if (payloadError != null) {
        throw payloadError;
      }

      return tempFile;
    } catch (_) {
      try {
        await taskTempDir.delete(recursive: true);
      } catch (_) {}
      rethrow;
    } finally {
      dio.close(force: true);
    }
  }
}

