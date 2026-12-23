import 'dart:convert';
import 'dart:typed_data';

import 'package:dart_webdav/dart_webdav.dart' as dw;

import 'package:vynody/player/remote/clients/webdav_client.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/backup/backup_target.dart';

/// WebDAV 备份目标：复用远程媒体源的 [WebDavClient]。
class WebDavBackupTarget implements BackupTarget {
  @override
  final BackupTargetConfig config;
  final String password;
  late final WebDavClient _client = WebDavClient(
    server: RemoteServer(
      id: config.id,
      name: config.name,
      type: RemoteServerType.webdav,
      url: config.url,
      username: config.username,
      ignoreSsl: config.ignoreSsl,
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    ),
    password: password,
  );

  WebDavBackupTarget({required this.config, required this.password});

  static String normalizeDir(String dir) {
    var clean = dir.trim().replaceAll(r'\', '/');
    if (clean.isEmpty) return '/';
    if (!clean.startsWith('/')) clean = '/$clean';
    while (clean.length > 1 && clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    return clean;
  }

  static String joinPath(String dir, String name) {
    final normalized = normalizeDir(dir);
    return normalized == '/' ? '/$name' : '$normalized/$name';
  }

  Future<void> _ensureDirectory(String dir) async {
    final normalized = normalizeDir(dir);
    if (normalized == '/') return;
    var current = '';
    for (final segment in normalized.split('/').where((s) => s.isNotEmpty)) {
      current = '$current/$segment';
      try {
        await _client.inner.createDirectory(current);
      } on dw.WebDavException catch (e) {
        // 目录已存在时部分服务端返回 405/409；留待后续上传暴露真实错误。
        if (e.statusCode != 405 && e.statusCode != 409 && e.statusCode != 301) {
          // 某些实现已存在返回 405 之外的状态，但仍允许继续尝试上传。
        }
      } catch (_) {}
    }
  }

  @override
  Future<void> testConnection() async {
    if (config.url.trim().isEmpty) {
      throw const BackupTargetException('WebDAV 地址为空');
    }
    final result = await _client.testConnection();
    if (!result.isSuccess) {
      throw BackupTargetException(result.message);
    }
  }

  @override
  Future<void> uploadBackup({
    required String directory,
    required String fileName,
    required String content,
  }) async {
    final dir = normalizeDir(directory);
    await _ensureDirectory(dir);
    final path = joinPath(dir, fileName);
    try {
      await _client.inner.uploadBytes(
        path,
        Uint8List.fromList(utf8.encode(content)),
        contentType: 'application/json; charset=utf-8',
      );
    } on dw.WebDavException catch (e) {
      throw BackupTargetException('WebDAV 上传失败: ${e.message}');
    } catch (e) {
      throw BackupTargetException('WebDAV 上传失败: $e');
    }
  }

  @override
  Future<String?> downloadBackup({
    required String directory,
    required String fileName,
  }) async {
    final path = joinPath(directory, fileName);
    try {
      return await _client.inner.getText(path);
    } on dw.WebDavException catch (e) {
      if (e.statusCode == 404) return null;
      throw BackupTargetException('WebDAV 下载失败: ${e.message}');
    } catch (e) {
      throw BackupTargetException('WebDAV 下载失败: $e');
    }
  }

  @override
  Future<List<RemoteBackupFile>> listBackups({
    required String directory,
    required String prefix,
  }) async {
    final dir = normalizeDir(directory);
    try {
      final files = await _client.listFiles(dir);
      return files
          .where((f) => !f.isDirectory && f.name.startsWith(prefix))
          .map(
            (f) => RemoteBackupFile(
              fileName: f.name,
              size: f.contentLength,
              modifiedAt: f.lastModified,
            ),
          )
          .toList(growable: false);
    } on dw.WebDavException catch (e) {
      if (e.statusCode == 404 || e.statusCode == 409) return const [];
      throw BackupTargetException('WebDAV 列目录失败: ${e.message}');
    } catch (e) {
      throw BackupTargetException('WebDAV 列目录失败: $e');
    }
  }

  @override
  Future<void> deleteBackup({
    required String directory,
    required String fileName,
  }) async {
    final path = joinPath(directory, fileName);
    try {
      await _client.inner.delete(path);
    } on dw.WebDavException catch (e) {
      if (e.statusCode == 404) return;
      throw BackupTargetException('WebDAV 删除失败: ${e.message}');
    } catch (e) {
      throw BackupTargetException('WebDAV 删除失败: $e');
    }
  }
}
