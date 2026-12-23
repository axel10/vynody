import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/backup/backup_coordinator.dart';
import 'package:vynody/player/backup/backup_target.dart';

void main() {
  test('备份文件名包含设备短标识且可解析时间', () {
    final time = DateTime(2026, 12, 23, 9, 5, 7);
    final fileName = BackupCoordinator.buildFileName('abcdef123456789', time);
    expect(fileName, 'vynody_backup_abcdef12_20261223_090507.json');
    expect(
      BackupCoordinator.filePrefixForDevice('abcdef123456789'),
      'vynody_backup_abcdef12_',
    );
    expect(BackupCoordinator.parseFileTimestamp(fileName), time);
    expect(BackupCoordinator.parseFileTimestamp('other.json'), isNull);
  });

  test('目标目录为空时回落默认目录', () {
    const config = BackupTargetConfig(
      id: 't1',
      name: 'WebDAV',
      type: BackupTargetType.webdav,
    );
    expect(BackupCoordinator.directoryFor(config), '/VynodyBackups');
    expect(
      BackupCoordinator.directoryFor(
        config.copyWith(remoteDir: '  /MyBackup/  '),
      ),
      '/MyBackup/',
    );
  });
}
