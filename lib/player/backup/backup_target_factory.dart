import 'package:vynody/player/backup/backup_target.dart';
import 'package:vynody/player/backup/targets/baidu_backup_target.dart';
import 'package:vynody/player/backup/targets/gdrive_backup_target.dart';
import 'package:vynody/player/backup/targets/smb_backup_target.dart';
import 'package:vynody/player/backup/targets/webdav_backup_target.dart';

/// 用显式口令构造目标（测试连接时使用，不必先落盘）。
///
/// 仅 WebDAV / SMB 使用口令；Google Drive 与百度网盘走 OAuth 授权，
/// 请使用 [createBackupTarget]。
BackupTarget buildPasswordBackupTarget(
  BackupTargetConfig config, {
  required String password,
}) {
  switch (config.type) {
    case BackupTargetType.webdav:
      return WebDavBackupTarget(config: config, password: password);
    case BackupTargetType.smb:
      return SmbBackupTarget(config: config, password: password);
    case BackupTargetType.gdrive:
    case BackupTargetType.baidu:
      throw const BackupTargetException('该目标类型使用 OAuth 授权，不需要口令');
  }
}

/// 从本地配置与安全存储还原目标实例。
Future<BackupTarget> createBackupTarget(
  BackupStore store,
  BackupTargetConfig config,
) async {
  switch (config.type) {
    case BackupTargetType.webdav:
    case BackupTargetType.smb:
      final password = await store.readSecret(config.id);
      return buildPasswordBackupTarget(config, password: password);
    case BackupTargetType.gdrive:
      return GoogleDriveBackupTarget(config: config, store: store);
    case BackupTargetType.baidu:
      return BaiduPanBackupTarget(config: config, store: store);
  }
}
