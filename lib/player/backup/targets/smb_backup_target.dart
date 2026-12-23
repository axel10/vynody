import 'dart:convert';
import 'dart:typed_data';

import 'package:dart_smb2/dart_smb2.dart';

import 'package:vynody/player/backup/backup_target.dart';
import 'package:vynody/player/remote/clients/smb_client.dart';
import 'package:vynody/player/remote/remote_server_models.dart';

/// SMB 备份目标：复用 `SmbClient` 的连接池。
class SmbBackupTarget implements BackupTarget {
  @override
  final BackupTargetConfig config;
  final String password;
  late final SmbClient _client = SmbClient(
    server: RemoteServer(
      id: config.id,
      name: config.name,
      type: RemoteServerType.smb,
      url: config.url,
      username: config.username,
      domain: config.domain.isEmpty ? null : config.domain,
      createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    ),
    password: password,
  );

  SmbBackupTarget({required this.config, required this.password});

  /// SMB share 内路径：去掉开头斜杠，保留中间斜杠，去掉结尾斜杠。
  static String normalizeRelative(String dir) {
    var clean = dir.trim().replaceAll(r'\', '/');
    while (clean.startsWith('/')) {
      clean = clean.substring(1);
    }
    while (clean.endsWith('/') && clean.isNotEmpty) {
      clean = clean.substring(0, clean.length - 1);
    }
    return clean;
  }

  static String joinRelative(String dir, String name) {
    final base = normalizeRelative(dir);
    return base.isEmpty ? name : '$base/$name';
  }

  Future<Smb2Pool> _pool() async {
    final share = config.share.trim();
    if (share.isEmpty) {
      throw const BackupTargetException('未选择 SMB 共享目录');
    }
    return _client.getPool(share);
  }

  Future<void> _ensureDirectory(Smb2Pool pool, String dir) async {
    final normalized = normalizeRelative(dir);
    if (normalized.isEmpty) return;
    var current = '';
    for (final segment in normalized.split('/').where((s) => s.isNotEmpty)) {
      current = current.isEmpty ? segment : '$current/$segment';
      try {
        await pool.mkdir(current);
      } catch (_) {}
    }
  }

  @override
  Future<void> testConnection() async {
    if (config.url.trim().isEmpty) {
      throw const BackupTargetException('SMB 地址为空');
    }
    try {
      final result = await _client.testConnection();
      if (!result.isSuccess) {
        throw BackupTargetException(result.message);
      }
      if (config.share.trim().isNotEmpty) {
        final pool = await _pool();
        await pool.listDirectory('');
      }
    } on BackupTargetException {
      rethrow;
    } catch (e) {
      throw BackupTargetException('SMB 连接失败: $e');
    }
  }

  @override
  Future<void> uploadBackup({
    required String directory,
    required String fileName,
    required String content,
  }) async {
    try {
      final pool = await _pool();
      await _ensureDirectory(pool, directory);
      await pool.writeFile(
        joinRelative(directory, fileName),
        Uint8List.fromList(utf8.encode(content)),
      );
    } catch (e) {
      throw BackupTargetException('SMB 上传失败: $e');
    }
  }

  @override
  Future<String?> downloadBackup({
    required String directory,
    required String fileName,
  }) async {
    try {
      final pool = await _pool();
      final bytes = await pool.readFile(joinRelative(directory, fileName));
      return utf8.decode(bytes, allowMalformed: true);
    } on Smb2Exception catch (e) {
      if (e.isNotFound) return null;
      throw BackupTargetException('SMB 下载失败: $e');
    } catch (e) {
      throw BackupTargetException('SMB 下载失败: $e');
    }
  }

  @override
  Future<List<RemoteBackupFile>> listBackups({
    required String directory,
    required String prefix,
  }) async {
    try {
      final pool = await _pool();
      final dir = normalizeRelative(directory);
      if (dir.isNotEmpty && !await pool.exists(dir)) {
        return const [];
      }
      final entries = await pool.listDirectory(dir);
      return entries
          .where(
            (entry) =>
                entry.isFile &&
                entry.name.startsWith(prefix) &&
                entry.name != '.' &&
                entry.name != '..',
          )
          .map(
            (entry) => RemoteBackupFile(
              fileName: entry.name,
              size: entry.stat.size,
              modifiedAt: entry.stat.modified,
            ),
          )
          .toList(growable: false);
    } catch (e) {
      throw BackupTargetException('SMB 列目录失败: $e');
    }
  }

  @override
  Future<void> deleteBackup({
    required String directory,
    required String fileName,
  }) async {
    try {
      final pool = await _pool();
      await pool.deleteFile(joinRelative(directory, fileName));
    } on Smb2Exception catch (e) {
      if (e.isNotFound) return;
      throw BackupTargetException('SMB 删除失败: $e');
    } catch (e) {
      throw BackupTargetException('SMB 删除失败: $e');
    }
  }
}
