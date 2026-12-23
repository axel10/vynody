import 'package:flutter/foundation.dart';

import 'package:vynody/player/backup/backup_data_service.dart';
import 'package:vynody/player/backup/backup_models.dart';
import 'package:vynody/player/backup/backup_target.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/player/lyrics/lyrics_cache_repository.dart';

class BackupRunResult {
  final BackupPackage package;
  final BackupTargetConfig target;
  final String fileName;
  final int sizeBytes;
  final int prunedCount;

  const BackupRunResult({
    required this.package,
    required this.target,
    required this.fileName,
    required this.sizeBytes,
    required this.prunedCount,
  });
}

/// 把「收集数据 → 组包 → 上传 → 清理旧份数」与远端目录布局集中在一处。
class BackupCoordinator {
  const BackupCoordinator();

  static const String remotePrefix = 'vynody_backup_';
  static const String defaultRemoteDir = '/VynodyBackups';

  static String directoryFor(BackupTargetConfig config) {
    final trimmed = config.remoteDir.trim();
    if (trimmed.isEmpty) return defaultRemoteDir;
    return trimmed;
  }

  static String shortDeviceId(String deviceId) {
    final clean = deviceId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    if (clean.isEmpty) return 'device';
    return clean.length <= 8 ? clean : clean.substring(0, 8);
  }

  static String filePrefixForDevice(String deviceId) =>
      '$remotePrefix${shortDeviceId(deviceId)}_';

  static String buildFileName(String deviceId, DateTime time) {
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp =
        '${time.year}${two(time.month)}${two(time.day)}_'
        '${two(time.hour)}${two(time.minute)}${two(time.second)}';
    return '${filePrefixForDevice(deviceId)}$stamp.json';
  }

  static DateTime? parseFileTimestamp(String fileName) {
    final match = RegExp(r'_(\d{8}_\d{6})\.json$').firstMatch(fileName);
    if (match == null) return null;
    final raw = match.group(1)!;
    try {
      return DateTime(
        int.parse(raw.substring(0, 4)),
        int.parse(raw.substring(4, 6)),
        int.parse(raw.substring(6, 8)),
        int.parse(raw.substring(9, 11)),
        int.parse(raw.substring(11, 13)),
        int.parse(raw.substring(13, 15)),
      );
    } catch (_) {
      return null;
    }
  }

  Future<BackupRunResult> backup({
    required BackupStore store,
    required BackupTarget target,
    required PlaylistService playlistService,
    required LyricsCacheRepository lyricsRepository,
    required Set<BackupScope> scopes,
    required String appVersion,
    required String deviceName,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final deviceId = await store.ensureDeviceId();
    final package = await const BackupExportService().buildPackage(
      prefs: store.prefs,
      playlistService: playlistService,
      lyricsRepository: lyricsRepository,
      scopes: scopes,
      appVersion: appVersion,
      deviceId: deviceId,
      deviceName: deviceName,
      now: timestamp,
    );
    final content = package.encode();
    final fileName = buildFileName(deviceId, timestamp);
    final directory = directoryFor(target.config);
    final sizeBytes = content.length;

    await target.uploadBackup(
      directory: directory,
      fileName: fileName,
      content: content,
    );

    final pruned = await _pruneOldBackups(
      store: store,
      target: target,
      directory: directory,
      deviceId: deviceId,
    );

    await store.saveLastRecord({
      'savedAtMillis': timestamp.millisecondsSinceEpoch,
      'targetId': target.config.id,
      'targetName': target.config.name,
      'fileName': fileName,
      'sizeBytes': sizeBytes,
      'scopes': scopes.map((s) => s.storageKey).toList(growable: false),
      'settingsCount': package.settings.values.length,
      'lyricsCount': package.lyrics.caches.length,
      'translationCount': package.lyrics.translations.length,
      'playlistCount': package.playlists.playlists.length,
    });

    debugPrint(
      '[Backup] uploaded $fileName (${sizeBytes}B) to '
      '${target.config.type.name}:${target.config.name}; pruned=$pruned',
    );

    return BackupRunResult(
      package: package,
      target: target.config,
      fileName: fileName,
      sizeBytes: sizeBytes,
      prunedCount: pruned,
    );
  }

  Future<int> _pruneOldBackups({
    required BackupStore store,
    required BackupTarget target,
    required String directory,
    required String deviceId,
  }) async {
    final retention = store.retentionCount;
    try {
      final files = await target.listBackups(
        directory: directory,
        prefix: filePrefixForDevice(deviceId),
      );
      if (files.length <= retention) return 0;
      final sorted = files.toList()
        ..sort((a, b) {
          final at = a.modifiedAt ?? parseFileTimestamp(a.fileName);
          final bt = b.modifiedAt ?? parseFileTimestamp(b.fileName);
          if (at != null && bt != null) return bt.compareTo(at);
          return b.fileName.compareTo(a.fileName);
        });
      var deleted = 0;
      for (final file in sorted.skip(retention)) {
        try {
          await target.deleteBackup(
            directory: directory,
            fileName: file.fileName,
          );
          deleted++;
        } catch (e) {
          debugPrint('[Backup] prune failed for ${file.fileName}: $e');
        }
      }
      return deleted;
    } catch (e) {
      debugPrint('[Backup] prune skipped: $e');
      return 0;
    }
  }

  Future<List<RemoteBackupFile>> listBackups({
    required BackupTarget target,
  }) async {
    final directory = directoryFor(target.config);
    final files = await target.listBackups(
      directory: directory,
      prefix: remotePrefix,
    );
    final sorted = files.toList()
      ..sort((a, b) {
        final at = a.modifiedAt ?? parseFileTimestamp(a.fileName);
        final bt = b.modifiedAt ?? parseFileTimestamp(b.fileName);
        if (at != null && bt != null) return bt.compareTo(at);
        return b.fileName.compareTo(a.fileName);
      });
    return sorted;
  }

  Future<BackupPackage> download({
    required BackupTarget target,
    required String fileName,
  }) async {
    final content = await target.downloadBackup(
      directory: directoryFor(target.config),
      fileName: fileName,
    );
    if (content == null || content.isEmpty) {
      throw const BackupTargetException('远端备份文件不存在或内容为空');
    }
    return BackupPackage.decode(content);
  }

  Future<void> deleteBackup({
    required BackupTarget target,
    required String fileName,
  }) {
    return target.deleteBackup(
      directory: directoryFor(target.config),
      fileName: fileName,
    );
  }
}
