import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scoped_file_access/scoped_file_access.dart';

/// Android 侧集成测试。
///
/// 只覆盖「不需要人工点系统弹窗」的部分：真实通道、真实文件系统、真实语义边界。
/// 需要交互的场景（权限弹窗、SAF 目录选择器）不在自动化范围内，见
/// `doc/scoped_file_access_remaining_work.md` 第八节。
///
/// 运行：
///   `flutter test integration_test/android_scoped_file_access_test.dart -d <android-device>`
/// 或
///   `./scripts/integration_test.sh android`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android 通道 smoke：授权根列表与待处理文件列表可读', (tester) async {
    expect(Platform.isAndroid, isTrue);

    final roots = await ScopedFileAccess.listGrantedRoots();
    expect(roots, isA<List<String>>());

    final pending = await ScopedFileAccess.drainPendingOpenedFiles();
    expect(pending, isA<List<String>>());

    // 权限查询必须返回 bool 而不是抛异常（Android 10 以下无 MANAGE_EXTERNAL_STORAGE）
    expect(await ScopedFileAccess.hasMediaReadPermission(), isA<bool>());
  });

  testWidgets('exists 是文件语义、directoryExists 是目录语义', (tester) async {
    expect(Platform.isAndroid, isTrue);

    final docDir = await getApplicationDocumentsDirectory();
    final probeDir = Directory(p.join(docDir.path, '_android_probe_dir'));
    await probeDir.create(recursive: true);
    final probeFile = File(p.join(probeDir.path, 'inside.txt'));
    await probeFile.writeAsString('x', flush: true);
    addTearDown(() async {
      if (await probeDir.exists()) {
        await probeDir.delete(recursive: true);
      }
    });

    expect(await ScopedFileAccess.directoryExists(probeDir.path), isTrue);
    expect(await ScopedFileAccess.exists(probeFile.path), isTrue);
    expect(
      await ScopedFileAccess.directoryExists('${probeDir.path}_missing'),
      isFalse,
    );
    expect(
      await ScopedFileAccess.exists(p.join(probeDir.path, 'missing.txt')),
      isFalse,
    );

    // 这两个断言是本次封装改造的语义边界：Android 的 SAF content:// 分支显式
    // 用 `!isDirectory` 排除目录，POSIX 分支等价于 File.exists()。混用会让
    // 「扫描根可用性」一律假阴性。
    expect(
      await ScopedFileAccess.exists(probeDir.path),
      isFalse,
      reason: '目录不应被 exists 判为存在；目录语义用 directoryExists',
    );
    expect(
      await ScopedFileAccess.directoryExists(probeFile.path),
      isFalse,
      reason: '文件不应被 directoryExists 判为目录',
    );
  });

  testWidgets('isAppPrivatePath 区分应用私有目录与外部存储', (tester) async {
    expect(Platform.isAndroid, isTrue);

    final docDir = await getApplicationDocumentsDirectory();
    // /data/user/0/<pkg>/... 或 /data/data/<pkg>/...
    final pkgMatch = RegExp(
      r'^/data/(?:user/\d+|data)/([^/]+)/',
    ).firstMatch(docDir.path.replaceFirst('/private', ''));
    expect(
      pkgMatch,
      isNotNull,
      reason: '无法从 Documents 路径推断包名：${docDir.path}',
    );
    final packageName = pkgMatch!.group(1)!;

    expect(
      ScopedFileAccess.isAppPrivatePath(docDir.path),
      isTrue,
      reason: '应用自身 Documents 必须被判为私有',
    );
    expect(
      ScopedFileAccess.isAppPrivatePath(
        '/storage/emulated/0/Android/data/$packageName/files',
      ),
      isTrue,
      reason: '外部存储上的应用专属目录同样属于私有，访问不需要额外授权',
    );
    expect(
      ScopedFileAccess.isAppPrivatePath('/storage/emulated/0/Music'),
      isFalse,
      reason: '公共音乐目录是外部存储，必须走 SAF 授权才能可靠访问',
    );
    expect(
      ScopedFileAccess.isAppPrivatePath('/sdcard/Download'),
      isFalse,
      reason: '/sdcard 是 /storage/emulated/0 的软链，同属外部存储',
    );
  });

  testWidgets('withWritableFile 在私有目录下的直写 / 原子写 / 失败清理', (tester) async {
    expect(Platform.isAndroid, isTrue);

    final docDir = await getApplicationDocumentsDirectory();
    final target = p.join(docDir.path, '_android_writable_probe.txt');
    final targetFile = File(target);
    addTearDown(() async {
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
    });

    // 1. atomic: false —— 私有目录能直写，必须给出目标路径本身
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
      reason: '应用私有目录内应直写目标，不要在临时路径上做无谓中转',
    );
    expect(await targetFile.readAsString(), 'direct');

    // 2. atomic: true —— 无条件 staging，commit 后目标是新内容
    final stagedPath = await ScopedFileAccess.withWritableFile<String>(
      target,
      (writablePath) async {
        expect(
          p.equals(writablePath, target),
          isFalse,
          reason: 'atomic 模式必须给出 staging 路径',
        );
        await File(writablePath).writeAsBytes(
          Uint8List.fromList(<int>[1, 2, 3, 4]),
        );
        return writablePath;
      },
      atomic: true,
    );
    expect(p.equals(stagedPath, target), isFalse);
    expect(await targetFile.readAsBytes(), <int>[1, 2, 3, 4]);

    // 3. action 抛异常 —— 目标保留旧内容，不能被截断成半截
    await expectLater(
      ScopedFileAccess.withWritableFile<void>(
        target,
        (writablePath) async {
          await File(writablePath).writeAsString('half-written');
          throw StateError('convert failed');
        },
        atomic: true,
      ),
      throwsA(isA<StateError>()),
    );
    expect(
      await targetFile.readAsBytes(),
      <int>[1, 2, 3, 4],
      reason: 'staging 失败时目标必须是旧内容，不能出现半截文件',
    );

    // 4. staging 临时文件不留残留
    final tempDir = await getTemporaryDirectory();
    final leftovers = await tempDir
        .list()
        .where((e) => p.basename(e.path).startsWith('write_'))
        .toList();
    expect(
      leftovers,
      isEmpty,
      reason: '成功与失败路径上 staging 临时文件都应被删除',
    );
  });

  testWidgets('已授权 SAF 根（若存在）可被插件列出与探测', (tester) async {
    expect(Platform.isAndroid, isTrue);

    final roots = await ScopedFileAccess.listGrantedRoots();
    if (roots.isEmpty) {
      // 前置条件缺失时不算失败：SAF 授权必须由人在系统选择器里完成，
      // 自动化无法代劳。首次手动授权后再跑这个用例即会真正执行断言。
      // ignore: avoid_print
      print(
        '[integration] 跳过 SAF 断言：当前没有已授权的目录。'
        '在应用里手动添加一个外部目录后再跑，即可覆盖 SAF 读路径。',
      );
      return;
    }

    for (final root in roots) {
      expect(
        await ScopedFileAccess.directoryExists(root),
        isTrue,
        reason: '已授权的 SAF 根必须能被 directoryExists 判为可用：$root',
      );
      final entries = await ScopedFileAccess.streamEntries(
        root,
        recursive: false,
      ).toList();
      expect(entries, isA<List<ScopedFileEntry>>());
    }
  });
}
