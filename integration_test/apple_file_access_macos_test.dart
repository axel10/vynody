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

  // 第一批把转码与下载统一到 withWritableFile 后，「staging → commit → 失败清理」
  // 这条链路只有真实文件系统 + 真实租约通道才能验证，单测里的 mock 后端测不到。
  testWidgets('macOS withWritableFile 直写 / 原子写 / 失败不留半截', (tester) async {
    expect(Platform.isMacOS, isTrue);

    final docDir = await getApplicationDocumentsDirectory();
    final target = p.join(docDir.path, '_macos_writable_probe.txt');
    final targetFile = File(target);
    addTearDown(() async {
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
    });

    // 1. atomic: false —— 非 SAF 环境能直写，不应白跑一次 staging
    final directPath = await ScopedFileAccess.withWritableFile<String>(
      target,
      (writablePath) async {
        await File(writablePath).writeAsString('direct');
        return writablePath;
      },
    );
    expect(
      p.equals(directPath, target),
      isTrue,
      reason: '能直写时必须给出目标路径本身，否则调用方会在临时路径上做无谓的 metadata 操作',
    );
    expect(await targetFile.readAsString(), 'direct');

    // 2. atomic: true —— 无论平台都走 staging，commit 后目标是新内容
    final stagedPath = await ScopedFileAccess.withWritableFile<String>(
      target,
      (writablePath) async {
        expect(
          p.equals(writablePath, target),
          isFalse,
          reason: 'atomic 模式必须给出 staging 路径',
        );
        await File(writablePath).writeAsString('staged');
        return writablePath;
      },
      mode: WriteMode.atomic,
    );
    // 返回的是 action 自己的返回值（staging 路径），落盘结果要看目标文件
    expect(p.equals(stagedPath, target), isFalse);
    expect(await targetFile.readAsString(), 'staged');

    // 3. action 抛异常 —— 模板不被覆盖，临时文件不留
    await expectLater(
      ScopedFileAccess.withWritableFile<void>(
        target,
        (writablePath) async {
          await File(writablePath).writeAsString('half-written');
          throw StateError('convert failed');
        },
        mode: WriteMode.atomic,
      ),
      throwsA(isA<StateError>()),
    );
    expect(
      await targetFile.readAsString(),
      'staged',
      reason: 'staging 失败时目标必须保留旧内容，绝不能出现半截文件',
    );

    // 4. 失败路径的 staging 临时文件必须被清掉
    final tempDir = await getTemporaryDirectory();
    final leftovers = await tempDir
        .list()
        .where((e) => p.basename(e.path).startsWith('write_'))
        .toList();
    expect(
      leftovers,
      isEmpty,
      reason: 'staging 临时文件在成功与失败路径上都应被删除',
    );
  });

  testWidgets('macOS directoryExists / exists 走插件后与真实文件系统一致', (
    tester,
  ) async {
    expect(Platform.isMacOS, isTrue);

    final docDir = await getApplicationDocumentsDirectory();
    final probeDir = Directory(p.join(docDir.path, '_macos_exists_probe'));
    await probeDir.create(recursive: true);
    final probeFile = File(p.join(probeDir.path, 'inside.txt'));
    await probeFile.writeAsString('x', flush: true);
    addTearDown(() async {
      if (await probeDir.exists()) {
        await probeDir.delete(recursive: true);
      }
    });

    expect(await ScopedFileAccess.directoryExists(probeDir.path), isTrue);
    expect(await ScopedFileAccess.fileExists(probeFile.path), isTrue);
    expect(
      await ScopedFileAccess.directoryExists('${probeDir.path}_not_created'),
      isFalse,
    );
    expect(
      await ScopedFileAccess.fileExists(p.join(probeDir.path, 'missing.txt')),
      isFalse,
    );

    // exists 是「文件存在」语义，不是「路径存在」——Android 的 SAF content://
    // 分支也显式用 `!info.isDirectory` 排除了目录。目录判断必须走
    // directoryExists。两者混用会让「扫描根是否存在」这类判断全部假阴性，
    // 这正是 P0-3 把根判断切到 directoryExists 的原因，这条断言把它钉住。
    expect(
      await ScopedFileAccess.fileExists(probeDir.path),
      isFalse,
      reason: '目录不应被 exists 判为存在；需要目录语义时用 directoryExists',
    );

    // 同一路径在两种语义下互为反例，说明它们不是同一实现的别名
    expect(
      await ScopedFileAccess.directoryExists(probeFile.path),
      isFalse,
      reason: '文件不应被 directoryExists 判为目录',
    );
  });
}
