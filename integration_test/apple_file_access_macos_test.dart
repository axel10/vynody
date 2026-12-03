import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scoped_file_access/scoped_file_access.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('macOS App Sandbox 自身容器识别与安全作用域通道闭环验证', (
    tester,
  ) async {
    expect(Platform.isMacOS, isTrue);

    // 1. App 自身沙盒容器目录应自动放行且可读可写
    final docDir = await getApplicationDocumentsDirectory();
    final probeFile = File(p.join(docDir.path, '_macos_sandbox_probe.txt'));
    await probeFile.writeAsString('macos-sandbox-ok');
    addTearDown(() async {
      if (await probeFile.exists()) {
        await probeFile.delete();
      }
    });

    expect(
      await ScopedFileAccess.hasPersistentGrant(docDir.path),
      isTrue,
      reason: 'macOS App Sandbox 自身 Documents 容器必须被原生识别为可访问',
    );
    expect(
      await ScopedFileAccess.registerPersistentGrant(docDir.path),
      isTrue,
    );

    final lease = await ScopedFileAccess.hold(
      docDir.path,
      holder: ScopedAccessHolder.scanner,
    );
    expect(lease.granted, isTrue);

    final content = await ScopedFileAccess.withReadAccess(
      probeFile.path,
      (readablePath) => File(readablePath).readAsString(),
    );
    expect(content, 'macos-sandbox-ok');
    await lease.release();

    // 2. macOS 沙盒下用户音乐目录（由 com.apple.security.assets.music.read-write 授权）
    //    若存在，应能成功登记持久化书签（不再被普通 URL 的 startAccessing == false 拦死）
    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      // 在沙盒下 ~/Library/Containers/<id>/Data/Music 是指向真实用户 Music 的符号链接
      final musicDir = Directory(p.join(home, 'Music'));
      if (await musicDir.exists()) {
        final realMusicPath = await musicDir.resolveSymbolicLinks();
        final registered = await ScopedFileAccess.registerPersistentGrant(
          realMusicPath,
        );
        expect(
          registered,
          isTrue,
          reason:
              'macOS 沙盒下拥有访问权的外部目录（如 entitlement 授权的 ~/Music）必须能成功落盘 security-scoped bookmark',
        );
        expect(await ScopedFileAccess.hasPersistentGrant(realMusicPath), isTrue);
        final musicLease = await ScopedFileAccess.hold(
          realMusicPath,
          holder: ScopedAccessHolder.scanner,
        );
        expect(musicLease.granted, isTrue);
        await musicLease.release();
        await ScopedFileAccess.revokeGrant(realMusicPath);
      }
    }

    // 3. 沙盒外未授权且不存在的路径不得被误登记为持久化书签
    const deniedPath = '/System/Library/CoreServices/_vynody_nonexistent_denied';
    expect(await ScopedFileAccess.registerPersistentGrant(deniedPath), isFalse);
    expect(await ScopedFileAccess.hasPersistentGrant(deniedPath), isFalse);
  });
}
