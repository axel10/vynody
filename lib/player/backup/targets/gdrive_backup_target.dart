import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:vynody/player/backup/backup_coordinator.dart';
import 'package:vynody/player/backup/backup_target.dart';
import 'package:vynody/player/backup/oauth/cloud_backup_credentials.dart';
import 'package:vynody/player/backup/oauth/google_drive_oauth.dart';

/// Google Drive 备份目标（桌面端，OAuth 桌面客户端 + 本机回环回调）。
///
/// 仅申请 `drive.file` 范围：应用只能看到并管理自己创建的文件，
/// 备份统一放在用户云盘的 [defaultFolderName] 目录（或其下的子目录）。
class GoogleDriveBackupTarget implements BackupTarget {
  static const String apiBase = 'https://www.googleapis.com/drive/v3';
  static const String uploadBase = 'https://www.googleapis.com/upload/drive/v3';
  static const String defaultFolderName = 'VynodyBackups';
  static const String _folderMime = 'application/vnd.google-apps.folder';

  @override
  final BackupTargetConfig config;
  final BackupStore store;

  GoogleDriveBackupTarget({required this.config, required this.store});

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 90),
      sendTimeout: const Duration(seconds: 90),
    ),
  );

  GoogleDriveToken? _token;
  final Map<String, String> _folderCache = {};

  // ---------------------------------------------------------------------------
  // 令牌管理
  // ---------------------------------------------------------------------------

  Future<GoogleDriveToken> _ensureToken() async {
    if (!CloudBackupCredentials.isDesktop) {
      throw const BackupTargetException('Google Drive 备份目前仅支持桌面端');
    }
    final existing =
        _token ??
        GoogleDriveToken.fromJsonString(await store.readToken(config.id));
    if (existing == null) {
      return _authorizeAndSave();
    }
    if (existing.isExpired) {
      return _refreshOrAuthorize(existing);
    }
    _token = existing;
    return existing;
  }

  Future<GoogleDriveToken> _authorizeAndSave() async {
    final fresh = await GoogleDriveOAuth.authorize();
    _token = fresh;
    await store.saveToken(config.id, fresh.toJsonString());
    return fresh;
  }

  Future<GoogleDriveToken> _refreshOrAuthorize(GoogleDriveToken current) async {
    if (current.refreshToken.isEmpty) {
      return _authorizeAndSave();
    }
    try {
      final refreshed = await GoogleDriveOAuth.refresh(current);
      _token = refreshed;
      await store.saveToken(config.id, refreshed.toJsonString());
      return refreshed;
    } on BackupTargetException catch (e) {
      // 刷新令牌被撤销/失效时需要重新走浏览器授权；网络类错误直接抛出。
      if (e.message.contains('invalid_grant') ||
          e.message.contains('重新授权')) {
        return _authorizeAndSave();
      }
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // 请求封装
  // ---------------------------------------------------------------------------

  Options _jsonOptions(String token, {ResponseType? responseType}) {
    return Options(
      responseType: responseType,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
  }

  Future<Response<dynamic>> _send(
    Future<Response<dynamic>> Function(String token) request,
  ) async {
    var token = await _ensureToken();
    try {
      return await request(token.accessToken);
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) rethrow;
      final refreshed = await _refreshOrAuthorize(token);
      return request(refreshed.accessToken);
    }
  }

  static String _escapeQueryValue(String value) {
    return value.replaceAll(r'\', r'\\').replaceAll("'", r"\'");
  }

  static Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return const {};
  }

  static String _describeDioError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final error = data['error'];
      if (error is Map) {
        final message = error['message'];
        if (message is String && message.isNotEmpty) return message;
      }
      if (error is String && error.isNotEmpty) return error;
      final description = data['error_description'];
      if (description is String && description.isNotEmpty) return description;
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return '网络超时';
    }
    return e.message ?? e.type.name;
  }

  BackupTargetException _error(DioException e, String action) {
    final status = e.response?.statusCode;
    if (status == 401) {
      return BackupTargetException(
        'Google Drive $action失败：授权已失效或过期，请重新测试连接完成授权',
      );
    }
    if (status != null) {
      return BackupTargetException(
        'Google Drive $action失败（HTTP $status）：${_describeDioError(e)}',
      );
    }
    return BackupTargetException('Google Drive $action失败：${_describeDioError(e)}');
  }

  // ---------------------------------------------------------------------------
  // 目录与文件
  // ---------------------------------------------------------------------------

  static List<String> _segments(String directory) {
    final parts = directory
        .trim()
        .replaceAll(r'\', '/')
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    return parts.isEmpty ? const [defaultFolderName] : parts;
  }

  Future<String?> _findChild({
    required String parentId,
    required String name,
    String? mimeType,
  }) async {
    final query = StringBuffer(
      "name = '${_escapeQueryValue(name)}' and trashed = false and "
      "'$parentId' in parents",
    );
    if (mimeType != null) {
      query.write(" and mimeType = '$mimeType'");
    }
    late Response<dynamic> response;
    try {
      response = await _send(
        (token) => _dio.get<dynamic>(
          '$apiBase/files',
          queryParameters: {
            'q': query.toString(),
            'fields': 'files(id,name,size,modifiedTime)',
            'pageSize': 100,
            'spaces': 'drive',
          },
          options: _jsonOptions(token),
        ),
      );
    } on DioException catch (e) {
      throw _error(e, '查询目录');
    }
    final files = _asMap(response.data)['files'];
    if (files is! List || files.isEmpty) return null;
    final first = files.first;
    if (first is! Map) return null;
    final id = first['id'];
    return id is String && id.isNotEmpty ? id : null;
  }

  Future<String> _createFolder(String parentId, String name) async {
    late Response<dynamic> response;
    try {
      response = await _send(
        (token) => _dio.post<dynamic>(
          '$apiBase/files',
          data: {
            'name': name,
            'mimeType': _folderMime,
            'parents': [parentId],
          },
          options: _jsonOptions(token),
        ),
      );
    } on DioException catch (e) {
      throw _error(e, '创建目录');
    }
    final id = _asMap(response.data)['id'];
    if (id is! String || id.isEmpty) {
      throw const BackupTargetException('Google Drive 创建目录失败：响应缺少目录 ID');
    }
    return id;
  }

  /// 逐级定位/创建目录；[create] 为 false 时目录不存在返回 null。
  Future<String?> _resolveFolder(
    String directory, {
    required bool create,
  }) async {
    final segments = _segments(directory);
    var parentId = 'root';
    var cachedPath = '';
    for (final segment in segments) {
      cachedPath = cachedPath.isEmpty ? segment : '$cachedPath/$segment';
      final cached = _folderCache[cachedPath];
      if (cached != null) {
        parentId = cached;
        continue;
      }
      var id = await _findChild(
        parentId: parentId,
        name: segment,
        mimeType: _folderMime,
      );
      if (id == null) {
        if (!create) return null;
        id = await _createFolder(parentId, segment);
      }
      _folderCache[cachedPath] = id;
      parentId = id;
    }
    return parentId;
  }

  // ---------------------------------------------------------------------------
  // BackupTarget
  // ---------------------------------------------------------------------------

  @override
  Future<void> testConnection() async {
    await _ensureToken();
    await _resolveFolder(
      BackupCoordinator.directoryFor(config),
      create: true,
    );
  }

  @override
  Future<void> uploadBackup({
    required String directory,
    required String fileName,
    required String content,
  }) async {
    final folderId = await _resolveFolder(directory, create: true);
    if (folderId == null) {
      throw const BackupTargetException('Google Drive 上传失败：无法创建备份目录');
    }
    final bytes = Uint8List.fromList(utf8.encode(content));
    String? fileId;
    try {
      final created = await _send(
        (token) => _dio.post<dynamic>(
          '$apiBase/files',
          data: {
            'name': fileName,
            'parents': [folderId],
            'mimeType': 'application/json',
          },
          options: _jsonOptions(token),
        ),
      );
      final id = _asMap(created.data)['id'];
      if (id is! String || id.isEmpty) {
        throw const BackupTargetException('Google Drive 上传失败：响应缺少文件 ID');
      }
      fileId = id;
      await _send(
        (token) => _dio.patch<dynamic>(
          '$uploadBase/files/$id',
          data: bytes,
          queryParameters: {'uploadType': 'media'},
          options: Options(
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json; charset=utf-8',
            },
          ),
        ),
      );
    } on DioException catch (e) {
      // 元数据已创建但内容上传失败时，尽力清理残留的空文件。
      if (fileId != null) {
        await _deleteFileQuietly(fileId);
      }
      throw _error(e, '上传');
    }
  }

  Future<void> _deleteFileQuietly(String fileId) async {
    try {
      await _send(
        (token) => _dio.delete<dynamic>(
          '$apiBase/files/$fileId',
          options: _jsonOptions(token),
        ),
      );
    } catch (_) {}
  }

  @override
  Future<String?> downloadBackup({
    required String directory,
    required String fileName,
  }) async {
    final folderId = await _resolveFolder(directory, create: false);
    if (folderId == null) return null;
    final fileId = await _findChild(parentId: folderId, name: fileName);
    if (fileId == null) return null;
    try {
      final response = await _send(
        (token) => _dio.get<dynamic>(
          '$apiBase/files/$fileId',
          queryParameters: {'alt': 'media'},
          options: _jsonOptions(token, responseType: ResponseType.plain),
        ),
      );
      final data = response.data;
      if (data is String) return data;
      if (data == null) return null;
      return jsonEncode(data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw _error(e, '下载');
    }
  }

  @override
  Future<List<RemoteBackupFile>> listBackups({
    required String directory,
    required String prefix,
  }) async {
    final folderId = await _resolveFolder(directory, create: false);
    if (folderId == null) return const [];
    final results = <RemoteBackupFile>[];
    String? pageToken;
    try {
      do {
        final currentPageToken = pageToken;
        final response = await _send(
          (token) => _dio.get<dynamic>(
            '$apiBase/files',
            queryParameters: {
              'q':
                  "trashed = false and '$folderId' in parents and "
                  "name contains '${_escapeQueryValue(prefix)}'",
              'fields': 'nextPageToken,files(id,name,size,modifiedTime)',
              'pageSize': 1000,
              if (currentPageToken != null && currentPageToken.isNotEmpty)
                'pageToken': currentPageToken,
            },
            options: _jsonOptions(token),
          ),
        );
        final map = _asMap(response.data);
        final files = map['files'];
        if (files is List) {
          for (final item in files) {
            if (item is! Map) continue;
            final name = item['name'] as String? ?? '';
            if (!name.startsWith(prefix)) continue;
            final sizeRaw = item['size'];
            final size = sizeRaw is num
                ? sizeRaw.toInt()
                : int.tryParse('$sizeRaw') ?? 0;
            final modifiedRaw = item['modifiedTime'] as String?;
            results.add(
              RemoteBackupFile(
                fileName: name,
                size: size,
                modifiedAt: modifiedRaw == null
                    ? null
                    : DateTime.tryParse(modifiedRaw)?.toLocal(),
              ),
            );
          }
        }
        final next = map['nextPageToken'];
        pageToken = next is String && next.isNotEmpty ? next : null;
      } while (pageToken != null);
    } on DioException catch (e) {
      throw _error(e, '列出备份');
    }
    return results;
  }

  @override
  Future<void> deleteBackup({
    required String directory,
    required String fileName,
  }) async {
    final folderId = await _resolveFolder(directory, create: false);
    if (folderId == null) return;
    final fileId = await _findChild(parentId: folderId, name: fileName);
    if (fileId == null) return;
    try {
      await _send(
        (token) => _dio.delete<dynamic>(
          '$apiBase/files/$fileId',
          options: _jsonOptions(token),
        ),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return;
      throw _error(e, '删除');
    }
  }
}
