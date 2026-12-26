import 'dart:convert';

/// Supported remote media server types.
enum RemoteServerType {
  subsonic,
  webdav,
  smb,
  jellyfin,
  emby;

  String get displayName => switch (this) {
        RemoteServerType.subsonic => 'Navidrome / Subsonic',
        RemoteServerType.webdav => 'WebDAV',
        RemoteServerType.smb => 'Samba / SMB',
        RemoteServerType.jellyfin => 'Jellyfin',
        RemoteServerType.emby => 'Emby',
      };

  /// 是否属于 Jellyfin / Emby 同源协议族（共享客户端实现，仅在部分端点与字段上按具体类型分流）。
  bool get isJellyfinFamily =>
      this == RemoteServerType.jellyfin || this == RemoteServerType.emby;

  /// 有艺术家 / 专辑元数据、能构成「媒体库」的服务端类型。
  ///
  /// 只有这些类型会占据一级栏目「远程媒体库」。WebDAV / SMB 是目录树浏览，
  /// 仍在「媒体源」tab 的页面栈里，按目录导航，不参与专辑 / 艺术家聚合。
  bool get isMediaLibrary =>
      this == RemoteServerType.subsonic || isJellyfinFamily;

  static RemoteServerType fromString(String? value) {
    if (value == null) return RemoteServerType.subsonic;
    return RemoteServerType.values.firstWhere(
      (e) => e.name == value.toLowerCase(),
      orElse: () => RemoteServerType.subsonic,
    );
  }
}

/// Normalizes a remote path (WebDAV/SMB) to ensure leading slash and no trailing slash.
String normalizeRemotePath(String? path) {
  if (path == null) return '/';
  var clean = path.trim().replaceAll(r'\', '/');
  if (clean.isEmpty || clean == '/') return '/';
  if (!clean.startsWith('/')) clean = '/$clean';
  while (clean.endsWith('/') && clean.length > 1) {
    clean = clean.substring(0, clean.length - 1);
  }
  return clean.isEmpty ? '/' : clean;
}

/// Metadata model for a connected remote media server.
class RemoteServer {
  final String id;
  final String name;
  final RemoteServerType type;
  final String url;
  final String username;
  final String? customPath;
  final String? domain;
  final int? maxBitRate; // e.g. 320 for 320kbps transcoding
  final bool ignoreSsl;
  final DateTime createdAt;
  final DateTime? lastConnectedAt;

  const RemoteServer({
    required this.id,
    required this.name,
    required this.type,
    required this.url,
    required this.username,
    this.customPath,
    this.domain,
    this.maxBitRate,
    this.ignoreSsl = false,
    required this.createdAt,
    this.lastConnectedAt,
  });

  RemoteServer copyWith({
    String? id,
    String? name,
    RemoteServerType? type,
    String? url,
    String? username,
    String? customPath,
    String? domain,
    int? maxBitRate,
    bool clearMaxBitRate = false,
    bool? ignoreSsl,
    DateTime? createdAt,
    DateTime? lastConnectedAt,
  }) {
    return RemoteServer(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      url: url ?? this.url,
      username: username ?? this.username,
      customPath: customPath ?? this.customPath,
      domain: domain ?? this.domain,
      maxBitRate: clearMaxBitRate ? null : (maxBitRate ?? this.maxBitRate),
      ignoreSsl: ignoreSsl ?? this.ignoreSsl,
      createdAt: createdAt ?? this.createdAt,
      lastConnectedAt: lastConnectedAt ?? this.lastConnectedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'url': url,
      'username': username,
      'customPath': customPath,
      'domain': domain,
      'maxBitRate': maxBitRate,
      'ignoreSsl': ignoreSsl,
      'createdAt': createdAt.toIso8601String(),
      'lastConnectedAt': lastConnectedAt?.toIso8601String(),
    };
  }

  factory RemoteServer.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Missing or invalid server id');
    }
    return RemoteServer(
      id: id,
      name: json['name'] as String? ?? 'Unnamed Server',
      type: RemoteServerType.fromString(json['type'] as String?),
      url: json['url'] as String? ?? '',
      username: json['username'] as String? ?? '',
      customPath: json['customPath'] as String?,
      domain: json['domain'] as String?,
      maxBitRate: (json['maxBitRate'] as num?)?.toInt(),
      ignoreSsl: json['ignoreSsl'] as bool? ?? false,
      createdAt: json['createdAt'] is String
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      lastConnectedAt: json['lastConnectedAt'] is String
          ? DateTime.tryParse(json['lastConnectedAt'] as String)
          : null,
    );
  }

  static List<RemoteServer> decodeList(String raw) {
    if (raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final result = <RemoteServer>[];
      for (final item in decoded) {
        if (item is! Map) {
          continue;
        }
        try {
          result.add(RemoteServer.fromJson(Map<String, dynamic>.from(item)));
        } catch (e) {
          // 跳过单条损坏配置，避免拖累其余正常服务器。
        }
      }
      return result;
    } catch (_) {
      return const [];
    }
  }

  static String encodeList(List<RemoteServer> list) {
    return jsonEncode(list.map((s) => s.toJson()).toList());
  }
}

/// Result of testing a server connection.
class ConnectionTestResult {
  final bool isSuccess;
  final String message;
  final String? serverVersion;
  final int? songCount;
  final int? albumCount;
  final String? detectedCustomPath;
  final List<String>? availableShares;
  final RemoteServerType? detectedServerType;

  const ConnectionTestResult({
    required this.isSuccess,
    required this.message,
    this.serverVersion,
    this.songCount,
    this.albumCount,
    this.detectedCustomPath,
    this.availableShares,
    this.detectedServerType,
  });

  const ConnectionTestResult.success({
    required this.message,
    this.serverVersion,
    this.songCount,
    this.albumCount,
    this.detectedCustomPath,
    this.availableShares,
    this.detectedServerType,
  }) : isSuccess = true;

  const ConnectionTestResult.failure(
    this.message, {
    this.detectedServerType,
  })  : isSuccess = false,
        serverVersion = null,
        songCount = null,
        albumCount = null,
        detectedCustomPath = null,
        availableShares = null;
}
