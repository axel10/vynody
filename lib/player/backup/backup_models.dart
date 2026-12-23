import 'dart:convert';

import 'package:vynody/player/lyrics/lyrics_cache_models.dart';

/// 备份包含的数据段。
enum BackupScope { settings, lyrics, playlists }

extension BackupScopeX on BackupScope {
  String get storageKey => name;

  static BackupScope? fromStorageKey(Object? value) {
    if (value is! String) return null;
    for (final scope in BackupScope.values) {
      if (scope.name == value) return scope;
    }
    return null;
  }
}

class BackupManifest {
  final int createdAtMillis;
  final String appVersion;
  final String platform;
  final String deviceId;
  final String deviceName;
  final List<BackupScope> scopes;
  final int settingsCount;
  final int lyricsCount;
  final int translationCount;
  final int playlistCount;

  const BackupManifest({
    required this.createdAtMillis,
    required this.appVersion,
    required this.platform,
    required this.deviceId,
    required this.deviceName,
    required this.scopes,
    required this.settingsCount,
    required this.lyricsCount,
    required this.translationCount,
    required this.playlistCount,
  });

  DateTime get createdAt =>
      DateTime.fromMillisecondsSinceEpoch(createdAtMillis);

  Map<String, dynamic> toJson() => {
    'createdAtMillis': createdAtMillis,
    'appVersion': appVersion,
    'platform': platform,
    'deviceId': deviceId,
    'deviceName': deviceName,
    'scopes': scopes.map((s) => s.storageKey).toList(growable: false),
    'counts': {
      'settings': settingsCount,
      'lyrics': lyricsCount,
      'translations': translationCount,
      'playlists': playlistCount,
    },
  };

  factory BackupManifest.fromJson(Map<String, dynamic> json) {
    final rawScopes = json['scopes'];
    final scopes = <BackupScope>[];
    if (rawScopes is List) {
      for (final item in rawScopes) {
        final scope = BackupScopeX.fromStorageKey(item);
        if (scope != null && !scopes.contains(scope)) scopes.add(scope);
      }
    }
    final counts = json['counts'];
    int readCount(String key) =>
        counts is Map ? (counts[key] as num?)?.toInt() ?? 0 : 0;
    return BackupManifest(
      createdAtMillis: (json['createdAtMillis'] as num?)?.toInt() ?? 0,
      appVersion: json['appVersion'] as String? ?? '',
      platform: json['platform'] as String? ?? '',
      deviceId: json['deviceId'] as String? ?? '',
      deviceName: json['deviceName'] as String? ?? '',
      scopes: scopes,
      settingsCount: readCount('settings'),
      lyricsCount: readCount('lyrics'),
      translationCount: readCount('translations'),
      playlistCount: readCount('playlists'),
    );
  }
}

class BackupSettingsSection {
  final Map<String, Object?> values;

  const BackupSettingsSection({this.values = const <String, Object?>{}});

  bool get isEmpty => values.isEmpty;

  Map<String, dynamic> toJson() => {'values': values};

  factory BackupSettingsSection.fromJson(Map<String, dynamic> json) {
    final raw = json['values'];
    if (raw is! Map) return const BackupSettingsSection();
    return BackupSettingsSection(
      values: raw.map((key, value) => MapEntry(key.toString(), value)),
    );
  }
}

class BackupLyricsSection {
  final List<LyricsCacheRecord> caches;
  final List<LyricsTranslationCacheRecord> translations;

  const BackupLyricsSection({
    this.caches = const <LyricsCacheRecord>[],
    this.translations = const <LyricsTranslationCacheRecord>[],
  });

  bool get isEmpty => caches.isEmpty && translations.isEmpty;

  int get recordCount => caches.length + translations.length;

  Map<String, dynamic> toJson() => {
    'lyricsCaches': caches.map((c) => c.toMap()).toList(growable: false),
    'lyricsTranslationCaches': translations
        .map((t) => t.toMap())
        .toList(growable: false),
  };

  factory BackupLyricsSection.fromJson(Map<String, dynamic> json) {
    List<T> parseList<T>(
      Object? raw,
      T Function(Map<String, dynamic>) parse,
    ) {
      if (raw is! List) return <T>[];
      return raw
          .whereType<Map>()
          .map((item) => parse(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    }

    return BackupLyricsSection(
      caches: parseList(
        json['lyricsCaches'],
        LyricsCacheRecord.fromMap,
      ),
      translations: parseList(
        json['lyricsTranslationCaches'],
        LyricsTranslationCacheRecord.fromMap,
      ),
    );
  }
}

/// 歌单中保存的一首歌曲的跨设备身份信息。
///
/// 不保存缩略图、主题色等二进制字段；恢复时按元数据匹配本地曲库。
class BackupSong {
  final String path;
  final String? title;
  final String? artist;
  final String? album;
  final int? durationMillis;

  const BackupSong({
    required this.path,
    this.title,
    this.artist,
    this.album,
    this.durationMillis,
  });

  String get displayName {
    final t = title?.trim() ?? '';
    if (t.isNotEmpty) return t;
    if (path.isEmpty) return '?';
    final normalized = path.replaceAll('\\', '/');
    final idx = normalized.lastIndexOf('/');
    return idx >= 0 ? normalized.substring(idx + 1) : normalized;
  }

  Map<String, dynamic> toJson() => {
    'path': path,
    if (title != null) 'title': title,
    if (artist != null) 'artist': artist,
    if (album != null) 'album': album,
    if (durationMillis != null) 'durationMillis': durationMillis,
  };

  factory BackupSong.fromJson(Map<String, dynamic> json) {
    return BackupSong(
      path: json['path'] as String? ?? '',
      title: json['title'] as String?,
      artist: json['artist'] as String?,
      album: json['album'] as String?,
      durationMillis: (json['durationMillis'] as num?)?.toInt(),
    );
  }
}

class BackupPlaylist {
  final String id;
  final String name;
  final int createdAtMillis;
  final int updatedAtMillis;
  final List<BackupSong> songs;

  const BackupPlaylist({
    required this.id,
    required this.name,
    required this.createdAtMillis,
    required this.updatedAtMillis,
    this.songs = const <BackupSong>[],
  });

  bool get isBuiltInFavorite => id == 'favorites';
  bool get isBuiltInDefault => id == 'default';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'createdAtMillis': createdAtMillis,
    'updatedAtMillis': updatedAtMillis,
    'songs': songs.map((s) => s.toJson()).toList(growable: false),
  };

  factory BackupPlaylist.fromJson(Map<String, dynamic> json) {
    final rawSongs = json['songs'];
    final songs = rawSongs is List
        ? rawSongs
              .whereType<Map>()
              .map((s) => BackupSong.fromJson(Map<String, dynamic>.from(s)))
              .toList(growable: false)
        : <BackupSong>[];
    return BackupPlaylist(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      createdAtMillis: (json['createdAtMillis'] as num?)?.toInt() ?? 0,
      updatedAtMillis: (json['updatedAtMillis'] as num?)?.toInt() ?? 0,
      songs: songs,
    );
  }
}

class BackupPlaylistsSection {
  final List<BackupPlaylist> playlists;

  const BackupPlaylistsSection({this.playlists = const <BackupPlaylist>[]});

  bool get isEmpty => playlists.isEmpty;

  Map<String, dynamic> toJson() => {
    'playlists': playlists.map((p) => p.toJson()).toList(growable: false),
  };

  factory BackupPlaylistsSection.fromJson(Map<String, dynamic> json) {
    final raw = json['playlists'];
    return BackupPlaylistsSection(
      playlists: raw is List
          ? raw
                .whereType<Map>()
                .map(
                  (p) => BackupPlaylist.fromJson(Map<String, dynamic>.from(p)),
                )
                .toList(growable: false)
          : const <BackupPlaylist>[],
    );
  }
}

/// 统一备份包（schemaVersion = 1）。
class BackupPackage {
  static const int currentSchemaVersion = 1;

  final int schemaVersion;
  final BackupManifest manifest;
  final BackupSettingsSection settings;
  final BackupLyricsSection lyrics;
  final BackupPlaylistsSection playlists;

  const BackupPackage({
    required this.schemaVersion,
    required this.manifest,
    required this.settings,
    required this.lyrics,
    required this.playlists,
  });

  bool includes(BackupScope scope) => manifest.scopes.contains(scope);

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'manifest': manifest.toJson(),
    'settings': settings.toJson(),
    'lyrics': lyrics.toJson(),
    'playlists': playlists.toJson(),
  };

  String encode() => jsonEncode(toJson());

  static BackupPackage decode(String raw) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (e) {
      throw const FormatException('invalid_backup_json');
    }
    if (decoded is! Map) {
      throw const FormatException('invalid_backup_package');
    }
    return BackupPackage.fromJson(Map<String, dynamic>.from(decoded));
  }

  factory BackupPackage.fromJson(Map<String, dynamic> json) {
    final version = (json['schemaVersion'] as num?)?.toInt() ?? 0;
    if (version != currentSchemaVersion) {
      throw FormatException('unsupported_backup_version:$version');
    }
    final rawManifest = json['manifest'];
    final rawSettings = json['settings'];
    final rawLyrics = json['lyrics'];
    final rawPlaylists = json['playlists'];
    return BackupPackage(
      schemaVersion: version,
      manifest: BackupManifest.fromJson(
        rawManifest is Map
            ? Map<String, dynamic>.from(rawManifest)
            : const <String, dynamic>{},
      ),
      settings: BackupSettingsSection.fromJson(
        rawSettings is Map
            ? Map<String, dynamic>.from(rawSettings)
            : const <String, dynamic>{},
      ),
      lyrics: BackupLyricsSection.fromJson(
        rawLyrics is Map
            ? Map<String, dynamic>.from(rawLyrics)
            : const <String, dynamic>{},
      ),
      playlists: BackupPlaylistsSection.fromJson(
        rawPlaylists is Map
            ? Map<String, dynamic>.from(rawPlaylists)
            : const <String, dynamic>{},
      ),
    );
  }
}
