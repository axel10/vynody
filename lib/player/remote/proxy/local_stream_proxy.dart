import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import '../clients/smb_client.dart';
import '../remote_server_models.dart';
import '../remote_server_storage.dart';

/// Byte source override used by unit tests to exercise [LocalStreamProxy]'s
/// HTTP response paths (HEAD, 200, 206, 416, chunked streaming, 500) without
/// connecting to a real SMB server.
@visibleForTesting
typedef SmbProxyByteSource = Future<
    ({
      int totalSize,
      Future<Uint8List> Function(int offset, int length) readRange,
    })> Function(
  RemoteServer server,
  String password,
  String share,
  String relativePath,
);

/// Lightweight local HTTP streaming proxy bridging `smb://` to `http://127.0.0.1:<port>/smb/stream`.
///
/// Enables media playback kernels (ExoPlayer, AVFoundation, Rust AudioCore) and TagLib
/// to stream SMB audio and read metadata using standard HTTP Range requests (206 Partial Content).
class LocalStreamProxy {
  static final LocalStreamProxy instance = LocalStreamProxy._();
  LocalStreamProxy._();

  HttpServer? _server;
  int? _port;
  String? _sessionToken;
  Future<int>? _startFuture;
  RemoteServerStorage? _storage;

  @visibleForTesting
  RemoteServerStorage? debugStorageOverride;

  @visibleForTesting
  SmbProxyByteSource? debugByteSourceOverride;

  @visibleForTesting
  void resetDebugOverrides() {
    debugStorageOverride = null;
    debugByteSourceOverride = null;
  }

  /// Invalidates cached server credentials held by this proxy singleton.
  ///
  /// When [serverId] is provided, only that server's cached password is cleared;
  /// otherwise the cached [RemoteServerStorage] instance is dropped completely.
  void invalidateStorageCache([String? serverId]) {
    if (serverId != null) {
      _storage?.invalidatePasswordCache(serverId);
      debugStorageOverride?.invalidatePasswordCache(serverId);
    } else {
      _storage?.invalidatePasswordCache();
      _storage = null;
    }
  }

  static String _generateSessionToken() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  static bool _isSafeRelativePath(String path) {
    if (path.contains('\\') || path.contains('\x00')) return false;
    for (final segment in path.split('/')) {
      if (segment == '..') return false;
    }
    return true;
  }

  Future<RemoteServerStorage> _getStorage() async {
    final override = debugStorageOverride;
    if (override != null) return override;
    if (_storage != null) return _storage!;
    final prefs = await SharedPreferences.getInstance();
    _storage = RemoteServerStorage(prefs: prefs);
    return _storage!;
  }

  /// Starts the local HTTP proxy if not already running.
  Future<int> ensureStarted() async {
    if (_server != null && _port != null) return _port!;
    final inFlight = _startFuture;
    if (inFlight != null) return inFlight;

    final startFuture = () async {
      try {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        _server = server;
        _port = server.port;
        _sessionToken = _generateSessionToken();
        server.listen(
          _handleRequest,
          onError: (err) => debugPrint('[LocalStreamProxy] Server error: $err'),
        );
        debugPrint('[LocalStreamProxy] Started on port $_port');
        return _port!;
      } catch (e) {
        debugPrint('[LocalStreamProxy] Failed to bind: $e');
        rethrow;
      } finally {
        _startFuture = null;
      }
    }();
    _startFuture = startFuture;
    return startFuture;
  }

  /// Stops the local HTTP proxy server.
  Future<void> stop() async {
    final inFlight = _startFuture;
    _startFuture = null;
    if (inFlight != null) {
      try {
        await inFlight;
      } catch (_) {}
    }
    await _server?.close(force: true);
    _server = null;
    _port = null;
    _sessionToken = null;
  }

  /// Parses a single HTTP `Range` header value according to RFC 9110.
  ///
  /// Returns `null` when the header is missing, uses a non-bytes unit, or
  /// contains multiple ranges (caller should respond with 200 full content).
  /// Returns an invalid/unsatisfiable marker (`start == -1`) when malformed
  /// or out of bounds so the caller can reply with 416.
  @visibleForTesting
  static ({int start, int end})? parseByteRange(
    String? rangeHeader,
    int totalSize,
  ) {
    if (rangeHeader == null || rangeHeader.trim().isEmpty) return null;
    final trimmed = rangeHeader.trim();
    if (!trimmed.toLowerCase().startsWith('bytes=')) return null;

    final rangeSpec = trimmed.substring(6).trim();
    // Multiple byte ranges are not served as multipart; fall back to 200.
    if (rangeSpec.contains(',')) return null;

    final dashIndex = rangeSpec.indexOf('-');
    if (dashIndex < 0 || rangeSpec.indexOf('-', dashIndex + 1) >= 0) {
      return (start: -1, end: -1);
    }

    if (totalSize <= 0) {
      return (start: -1, end: -1);
    }

    final startPart = rangeSpec.substring(0, dashIndex).trim();
    final endPart = rangeSpec.substring(dashIndex + 1).trim();

    if (startPart.isEmpty && endPart.isEmpty) {
      return (start: -1, end: -1);
    }

    if (startPart.isEmpty) {
      // Suffix byte range: bytes=-N (last N bytes)
      final suffix = int.tryParse(endPart);
      if (suffix == null || suffix <= 0) {
        return (start: -1, end: -1);
      }
      final start = suffix >= totalSize ? 0 : totalSize - suffix;
      return (start: start, end: totalSize - 1);
    }

    final start = int.tryParse(startPart);
    if (start == null || start < 0 || start >= totalSize) {
      return (start: -1, end: -1);
    }

    if (endPart.isEmpty) {
      return (start: start, end: totalSize - 1);
    }

    final end = int.tryParse(endPart);
    if (end == null || end < start) {
      return (start: -1, end: -1);
    }

    return (start: start, end: end >= totalSize ? totalSize - 1 : end);
  }

  /// Builds a playable local HTTP streaming URL for a given SMB resource.
  Future<String> buildSmbStreamUrl({
    required String serverId,
    required String share,
    required String relativePath,
  }) async {
    final port = await ensureStarted();
    final token = _sessionToken ?? '';
    final uri = Uri(
      scheme: 'http',
      host: '127.0.0.1',
      port: port,
      path: '/smb/stream',
      queryParameters: {
        'serverId': serverId,
        'share': share,
        'path': relativePath,
        'token': token,
      },
    );
    return uri.toString();
  }

  /// Handles incoming HTTP streaming requests.
  Future<void> _handleRequest(HttpRequest request) async {
    if (request.uri.path != '/smb/stream') {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      return;
    }

    final expectedToken = _sessionToken;
    final providedToken = request.uri.queryParameters['token'];
    if (expectedToken == null ||
        providedToken == null ||
        providedToken != expectedToken) {
      request.response.statusCode = HttpStatus.forbidden;
      await request.response.close();
      return;
    }

    final serverId = request.uri.queryParameters['serverId'];
    final share = request.uri.queryParameters['share'];
    final relativePath = request.uri.queryParameters['path'];

    if (serverId == null || share == null || relativePath == null) {
      request.response.statusCode = HttpStatus.badRequest;
      await request.response.close();
      return;
    }

    if (!_isSafeRelativePath(relativePath) || !_isSafeRelativePath(share)) {
      request.response.statusCode = HttpStatus.badRequest;
      await request.response.close();
      return;
    }

    final storage = await _getStorage();
    final servers = storage.loadServers();
    final server = servers.cast<RemoteServer?>().firstWhere(
          (s) => s?.id == serverId,
          orElse: () => null,
        );

    if (server == null) {
      request.response.statusCode = HttpStatus.notFound;
      request.response.write('Server not found');
      await request.response.close();
      return;
    }

    final password = await storage.getPassword(serverId) ?? '';
    final byteSourceOverride = debugByteSourceOverride;
    final smbClient =
        byteSourceOverride == null ? SmbClient(server: server, password: password) : null;

    bool headersSent = false;
    try {
      final overrideSource = byteSourceOverride != null
          ? await byteSourceOverride(server, password, share, relativePath)
          : null;
      final totalSize = overrideSource != null
          ? overrideSource.totalSize
          : await smbClient!.getFileSize(share, relativePath);
      final contentType = _getContentType(relativePath);

      request.response.headers.add('Accept-Ranges', 'bytes');
      request.response.headers.set(HttpHeaders.contentTypeHeader, contentType);

      if (request.method == 'HEAD') {
        request.response.headers.set(HttpHeaders.contentLengthHeader, totalSize.toString());
        request.response.statusCode = HttpStatus.ok;
        headersSent = true;
        await request.response.close();
        return;
      }

      final rangeHeader = request.headers.value(HttpHeaders.rangeHeader);
      final parsedRange = parseByteRange(rangeHeader, totalSize);

      if (parsedRange != null) {
        if (parsedRange.start < 0) {
          request.response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
          request.response.headers.set(HttpHeaders.contentRangeHeader, 'bytes */$totalSize');
          headersSent = true;
          await request.response.close();
          return;
        }

        final start = parsedRange.start;
        final end = parsedRange.end;
        final length = end - start + 1;
        request.response.statusCode = HttpStatus.partialContent;
        request.response.headers.set(HttpHeaders.contentRangeHeader, 'bytes $start-$end/$totalSize');
        request.response.headers.set(HttpHeaders.contentLengthHeader, length.toString());

        // For smaller chunks (under 2MB, e.g. TagLib metadata preview), read in one go.
        if (length <= 2 * 1024 * 1024) {
          final data = overrideSource != null
              ? await overrideSource.readRange(start, length)
              : await smbClient!.readFileRange(
                  share,
                  relativePath,
                  offset: start,
                  length: length,
                );
          headersSent = true;
          request.response.add(data);
          await request.response.close();
        } else {
          // Stream in chunks using a single persistent handle for maximum throughput
          if (overrideSource != null) {
            const chunkSize = 1024 * 1024; // 1MB chunks
            int currentOffset = start;
            while (currentOffset <= end) {
              final remaining = end - currentOffset + 1;
              final toRead = remaining < chunkSize ? remaining : chunkSize;
              final chunk = await overrideSource.readRange(currentOffset, toRead);
              if (chunk.isEmpty) break;
              try {
                headersSent = true;
                request.response.add(chunk);
                await request.response.flush();
                currentOffset += chunk.length;
              } catch (_) {
                // Client aborted connection (e.g. seek / track skip)
                break;
              }
            }
          } else {
            final pool = await smbClient!.getPool(share);
            var cleanPath = relativePath.trim();
            if (cleanPath.startsWith('/')) cleanPath = cleanPath.substring(1);

            await pool.withFile(cleanPath, (file) async {
              const chunkSize = 1024 * 1024; // 1MB chunks
              int currentOffset = start;
              while (currentOffset <= end) {
                final remaining = end - currentOffset + 1;
                final toRead = remaining < chunkSize ? remaining : chunkSize;
                final chunk = await file.read(
                  offset: currentOffset,
                  length: toRead,
                );
                if (chunk.isEmpty) break;
                try {
                  headersSent = true;
                  request.response.add(chunk);
                  await request.response.flush();
                  currentOffset += chunk.length;
                } catch (_) {
                  // Client aborted connection (e.g. seek / track skip)
                  break;
                }
              }
            }, knownSize: totalSize);
          }
          try {
            await request.response.close();
          } catch (_) {}
        }
      } else {
        // Full file streaming using persistent handle
        request.response.statusCode = HttpStatus.ok;
        request.response.headers.set(HttpHeaders.contentLengthHeader, totalSize.toString());

        if (overrideSource != null) {
          const chunkSize = 1024 * 1024; // 1MB chunks
          int currentOffset = 0;
          while (currentOffset < totalSize) {
            final remaining = totalSize - currentOffset;
            final toRead = remaining < chunkSize ? remaining : chunkSize;
            final chunk = await overrideSource.readRange(currentOffset, toRead);
            if (chunk.isEmpty) break;
            try {
              headersSent = true;
              request.response.add(chunk);
              await request.response.flush();
              currentOffset += chunk.length;
            } catch (_) {
              break;
            }
          }
        } else {
          final pool = await smbClient!.getPool(share);
          var cleanPath = relativePath.trim();
          if (cleanPath.startsWith('/')) cleanPath = cleanPath.substring(1);

          await pool.withFile(cleanPath, (file) async {
            const chunkSize = 1024 * 1024; // 1MB chunks
            int currentOffset = 0;
            while (currentOffset < totalSize) {
              final remaining = totalSize - currentOffset;
              final toRead = remaining < chunkSize ? remaining : chunkSize;
              final chunk = await file.read(
                offset: currentOffset,
                length: toRead,
              );
              if (chunk.isEmpty) break;
              try {
                headersSent = true;
                request.response.add(chunk);
                await request.response.flush();
                currentOffset += chunk.length;
              } catch (_) {
                break;
              }
            }
          }, knownSize: totalSize);
        }
        try {
          await request.response.close();
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('[LocalStreamProxy] Error serving request: $e');
      try {
        if (!headersSent) {
          request.response.statusCode = HttpStatus.internalServerError;
        }
        await request.response.close();
      } catch (_) {}
    }
  }

  String _getContentType(String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    return switch (ext) {
      '.mp3' => 'audio/mpeg',
      '.flac' => 'audio/flac',
      '.wav' => 'audio/wav',
      '.m4a' || '.aac' => 'audio/mp4',
      '.ogg' || '.opus' => 'audio/ogg',
      '.ape' => 'audio/x-ape',
      '.dsf' => 'audio/x-dsf',
      '.dff' => 'audio/x-dff',
      '.wma' => 'audio/x-ms-wma',
      '.webm' => 'audio/webm',
      '.jpg' || '.jpeg' => 'image/jpeg',
      '.png' => 'image/png',
      '.webp' => 'image/webp',
      _ => 'application/octet-stream',
    };
  }
}
