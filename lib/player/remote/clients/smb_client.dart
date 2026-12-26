import 'dart:convert';
import 'dart:io';
import 'package:dart_smb2/dart_smb2.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import '../../library/music_file_utils.dart';
import '../remote_server_models.dart';
import 'webdav_client.dart';

/// Representation of a file or folder in an SMB share.
class SmbFile {
  final String share;
  final String path;
  final String name;
  final bool isDirectory;
  final int contentLength;
  final DateTime? lastModified;

  const SmbFile({
    required this.share,
    required this.path,
    required this.name,
    required this.isDirectory,
    required this.contentLength,
    this.lastModified,
  });

  bool get isAudio => !isDirectory && MusicFileUtils.isMusicFilePath(name);

  bool get isImage {
    if (isDirectory) return false;
    final ext = p.extension(name).toLowerCase();
    return const {'.jpg', '.jpeg', '.png', '.webp'}.contains(ext);
  }
}

/// Client helper for interacting with SMB servers using `dart_smb2`.
class SmbClient implements RemoteDirectoryClient {
  final RemoteServer server;
  final String password;

  // Cached pool per share to reuse TCP connections.
  static final Map<String, Smb2Pool> _poolCache = {};
  static final Map<String, Future<Smb2Pool>> _inFlightPools = {};

  SmbClient({
    required this.server,
    required this.password,
  });

  Uri? get _parsedUri {
    var raw = server.url.trim();
    if (raw.isEmpty) return null;
    if (!raw.contains('://')) {
      raw = 'smb://$raw';
    }
    return Uri.tryParse(raw);
  }

  /// Extracts host from the server url, preserving IPv6 addresses.
  String get host {
    final uri = _parsedUri;
    if (uri != null && uri.host.isNotEmpty) {
      // Strip brackets if Uri preserves them on some platforms.
      var h = uri.host;
      if (h.startsWith('[') && h.endsWith(']')) {
        h = h.substring(1, h.length - 1);
      }
      return h;
    }
    var raw = server.url.trim();
    if (raw.startsWith('smb://')) {
      raw = raw.substring(6);
    }
    final slashIdx = raw.indexOf('/');
    if (slashIdx >= 0) {
      raw = raw.substring(0, slashIdx);
    }
    if (raw.startsWith('[')) {
      final closeBracket = raw.indexOf(']');
      if (closeBracket > 1) {
        return raw.substring(1, closeBracket);
      }
    }
    // Only treat single colon as host:port; multiple colons indicate bare IPv6.
    final firstColon = raw.indexOf(':');
    if (firstColon >= 0 && raw.indexOf(':', firstColon + 1) < 0) {
      return raw.substring(0, firstColon);
    }
    return raw;
  }

  /// Extracts optional custom port from the server url (defaults to null / 445).
  int? get port {
    final uri = _parsedUri;
    if (uri != null && uri.hasPort && uri.port > 0) {
      return uri.port;
    }
    return null;
  }

  /// Default share name specified in customPath, if any.
  String? get defaultShare {
    final custom = server.customPath?.trim();
    if (custom == null || custom.isEmpty) return null;
    var clean = custom.startsWith('/') ? custom.substring(1) : custom;
    final slashIdx = clean.indexOf('/');
    if (slashIdx >= 0) {
      return clean.substring(0, slashIdx);
    }
    return clean.isNotEmpty ? clean : null;
  }

  /// Cache key for pooling workers by server identity, endpoint, credentials, and share.
  String _poolKey(String share) =>
      '${server.id}|$host|${port ?? 445}|${server.username}|${server.domain ?? ''}|${password.hashCode}|$share';

  /// Obtains a pooled worker for a given share.
  Future<Smb2Pool> getPool(String share) async {
    final key = _poolKey(share);
    final existing = _poolCache[key];
    if (existing != null) {
      try {
        await existing.echo();
        return existing;
      } catch (_) {
        if (identical(_poolCache[key], existing)) {
          _poolCache.remove(key);
        }
        try {
          await existing.disconnect();
        } catch (_) {}
      }
    }

    final inFlight = _inFlightPools[key];
    if (inFlight != null) {
      return inFlight;
    }

    final connectFuture = () async {
      final pool = await Smb2Pool.connect(
        host: host,
        share: share,
        user: server.username.isNotEmpty ? server.username : null,
        password: password.isNotEmpty ? password : null,
        domain: server.domain,
        workers: 4,
        timeout: const Duration(seconds: 15),
      );
      final prev = _poolCache[key];
      _poolCache[key] = pool;
      if (prev != null && !identical(prev, pool)) {
        try {
          await prev.disconnect();
        } catch (_) {}
      }
      return pool;
    }();
    _inFlightPools[key] = connectFuture;
    try {
      return await connectFuture;
    } finally {
      if (identical(_inFlightPools[key], connectFuture)) {
        _inFlightPools.remove(key);
      }
    }
  }

  /// Evicts and closes any open pool for this server.
  static Future<void> closeServerPools(String serverId) async {
    final prefix = '$serverId|';
    final keysToRemove = _poolCache.keys
        .where((k) => k.startsWith(prefix))
        .toList();
    _inFlightPools.removeWhere((k, _) => k.startsWith(prefix));
    for (final k in keysToRemove) {
      final pool = _poolCache.remove(k);
      try {
        await pool?.disconnect();
      } catch (_) {}
    }
  }

  /// Tests connection to server and lists available shares.
  Future<ConnectionTestResult> testConnection() async {
    try {
      final shares = await listShares();
      if (shares.isEmpty) {
        return const ConnectionTestResult.success(
          message: 'Connected successfully, but no shared folders were found.',
          availableShares: [],
        );
      }

      final shareNames = shares
          .where((s) => !s.name.endsWith(r'$')) // Filter out admin shares like IPC$, C$, ADMIN$
          .map((s) => s.name)
          .toList();

      return ConnectionTestResult.success(
        message: 'Successfully connected! Found ${shareNames.length} shared folder(s).',
        availableShares: shareNames,
      );
    } catch (e) {
      debugPrint('[SmbClient] testConnection error: $e');
      return ConnectionTestResult.failure('Failed to connect to SMB server: $e');
    }
  }

  /// Lists all accessible shares on the server.
  Future<List<Smb2ShareInfo>> listShares() async {
    return await Smb2Pool.listSharesOn(
      host: host,
      user: server.username.isNotEmpty ? server.username : null,
      password: password.isNotEmpty ? password : null,
      domain: server.domain,
      timeout: const Duration(seconds: 10),
    );
  }

  /// Lists files and folders for a given virtual path (e.g. '/' or '/Music' or '/Music/Rock').
  ///
  /// - '/' lists accessible shares as top-level directories.
  /// - '/ShareName' lists files and folders in the root of that share.
  /// - '/ShareName/Subfolder' lists files in the specified subfolder of that share.
  @override
  Future<List<WebDavFile>> listFiles(String path) async {
    var clean = path.trim();
    if (clean.startsWith('/')) clean = clean.substring(1);
    if (clean.endsWith('/')) clean = clean.substring(0, clean.length - 1);

    if (clean.isEmpty) {
      final shares = await listShares();
      final validShares = shares
          .where((s) => !s.name.endsWith(r'$'))
          .toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

      return validShares
          .map((s) => WebDavFile(
                path: '/${s.name}',
                name: s.name,
                isDirectory: true,
                contentLength: 0,
                lastModified: null,
              ))
          .toList();
    }

    final slashIdx = clean.indexOf('/');
    final share = slashIdx >= 0 ? clean.substring(0, slashIdx) : clean;
    final relativePath = slashIdx >= 0 ? clean.substring(slashIdx + 1) : '';

    final pool = await getPool(share);
    final entries = await pool.listDirectory(relativePath);
    final results = <WebDavFile>[];

    for (final entry in entries) {
      if (entry.name == '.' || entry.name == '..') continue;

      final entryPath =
          '/$share/${relativePath.isEmpty ? entry.name : '$relativePath/${entry.name}'}';
      results.add(WebDavFile(
        path: entryPath,
        name: entry.name,
        isDirectory: entry.isDirectory,
        contentLength: entry.stat.size,
        lastModified: entry.stat.modified,
      ));
    }

    results.sort((a, b) {
      if (a.isDirectory && !b.isDirectory) return -1;
      if (!a.isDirectory && b.isDirectory) return 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return results;
  }

  /// Lists files and folders in a given share and directory path.
  Future<List<SmbFile>> listSmbFiles(String share, String relativePath) async {
    final pool = await getPool(share);
    var cleanPath = relativePath.trim();
    if (cleanPath.startsWith('/')) cleanPath = cleanPath.substring(1);
    if (cleanPath.endsWith('/')) cleanPath = cleanPath.substring(0, cleanPath.length - 1);

    final entries = await pool.listDirectory(cleanPath);
    final results = <SmbFile>[];

    for (final entry in entries) {
      if (entry.name == '.' || entry.name == '..') continue;

      final entryPath = cleanPath.isEmpty ? entry.name : '$cleanPath/${entry.name}';
      results.add(SmbFile(
        share: share,
        path: entryPath,
        name: entry.name,
        isDirectory: entry.isDirectory,
        contentLength: entry.stat.size,
        lastModified: entry.stat.modified,
      ));
    }

    // Sort: directories first, then alphabetical
    results.sort((a, b) {
      if (a.isDirectory && !b.isDirectory) return -1;
      if (!a.isDirectory && b.isDirectory) return 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return results;
  }

  /// Reads a byte range from an SMB file.
  Future<Uint8List> readFileRange(
    String share,
    String relativePath, {
    int offset = 0,
    required int length,
  }) async {
    final pool = await getPool(share);
    var cleanPath = relativePath.trim();
    if (cleanPath.startsWith('/')) cleanPath = cleanPath.substring(1);
    return await pool.readFileRange(cleanPath, offset: offset, length: length);
  }

  /// Reads a whole small text file (e.g. a sidecar `.lrc`).
  ///
  /// Returns null when the file is missing, empty or unreadable —— 调用方据此
  /// 判断「没有旁挂歌词」，不需要区分具体失败原因。
  Future<String?> readTextFile(String share, String relativePath) async {
    try {
      final pool = await getPool(share);
      var cleanPath = relativePath.trim();
      if (cleanPath.startsWith('/')) cleanPath = cleanPath.substring(1);
      final bytes = await pool.readFile(cleanPath);
      if (bytes.isEmpty) return null;
      // 与本地 lrc 的 `File.readAsString()` 保持一致：按 UTF-8 解析，
      // 非法字节用替换字符兜底，不让一首坏编码的歌词把整条链路打断。
      return utf8.decode(bytes, allowMalformed: true);
    } catch (e) {
      debugPrint('[SMB] Failed to read text file "$relativePath": $e');
      return null;
    }
  }

  /// Streams chunks of a file.
  Stream<Uint8List> streamFile(
    String share,
    String relativePath, {
    int chunkSize = 256 * 1024,
    void Function(int received, int total)? onProgress,
    bool Function()? isCanceled,
  }) async* {
    final pool = await getPool(share);
    var cleanPath = relativePath.trim();
    if (cleanPath.startsWith('/')) cleanPath = cleanPath.substring(1);

    yield* pool.streamFile(
      cleanPath,
      chunkSize: chunkSize,
      onProgress: onProgress,
      isCanceled: isCanceled,
    );
  }

  /// Downloads a remote file to a local destination.
  Future<int> downloadToFile(
    String share,
    String relativePath,
    File destFile, {
    void Function(int received, int total)? onProgress,
    bool Function()? isCanceled,
  }) async {
    final pool = await getPool(share);
    var cleanPath = relativePath.trim();
    if (cleanPath.startsWith('/')) cleanPath = cleanPath.substring(1);

    return await pool.downloadToFile(
      cleanPath,
      destFile.path,
      onProgress: onProgress,
      isCanceled: isCanceled,
    );
  }

  /// Gets the size of a remote file.
  Future<int> getFileSize(String share, String relativePath) async {
    final pool = await getPool(share);
    var cleanPath = relativePath.trim();
    if (cleanPath.startsWith('/')) cleanPath = cleanPath.substring(1);
    return await pool.fileSize(cleanPath);
  }
}
