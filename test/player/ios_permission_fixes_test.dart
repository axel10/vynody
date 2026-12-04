import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:scoped_file_access/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/player/remote/services/remote_download_service.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/sharing/sharing_riverpod.dart';

class _RecordingHostApi extends AppleFileAccessHostApi {
  final List<String> calls = <String>[];
  final Map<String, String> bookmarkResolutions = <String, String>{};
  final Map<String, Set<String>> activeByHolder = <String, Set<String>>{};

  @override
  Future<AppleDirectoryPickResult> pickAndAuthorizeDirectory() async =>
      AppleDirectoryPickResult();

  @override
  Future<List<String>?> pickAndAuthorizeFiles({
    List<String>? extensions,
    required bool allowMultiple,
  }) async => null;

  @override
  Future<bool> registerPersistentAccess(String path) async {
    calls.add('register:$path');
    return true;
  }

  @override
  Future<void> forgetPersistentAccess(String path) async {
    calls.add('forget:$path');
  }

  @override
  Future<bool> hasPersistentAccess(String path) async => true;

  @override
  Future<List<String>> listPersistentAccessPaths() async => const <String>[];

  @override
  Future<String?> resolveBookmarkPath(String path) async {
    calls.add('resolveBookmark:$path');
    return bookmarkResolutions[path];
  }

  @override
  Future<bool> beginScopedAccess(String path, AppleAccessHolder holderEnum) async {
    final holder = ScopedAccessHolder.fromWire(holderEnum).id;
    calls.add('begin:$holder:$path');
    activeByHolder.putIfAbsent(holder, () => <String>{}).add(path);
    return true;
  }

  @override
  Future<void> endScopedAccess(String path, AppleAccessHolder holderEnum) async {
    final holder = ScopedAccessHolder.fromWire(holderEnum).id;
    calls.add('end:$holder:$path');
    activeByHolder[holder]?.remove(path);
  }

  @override
  Future<List<String>> syncHolderPaths(
    AppleAccessHolder holderEnum,
    List<String> paths,
    int generation,
  ) async {
    final holder = ScopedAccessHolder.fromWire(holderEnum).id;
    final current = activeByHolder.putIfAbsent(holder, () => <String>{});
    final desired = paths.toSet();
    for (final p in desired.difference(current)) {
      calls.add('begin:$holder:$p');
      current.add(p);
    }
    for (final stale in current.difference(desired).toList()) {
      calls.add('end:$holder:$stale');
      current.remove(stale);
    }
    return const <String>[];
  }

  @override
  Future<List<String>> refreshActiveScopes() async => const <String>[];

  @override
  Future<bool> forceRefreshScope(String path) async => true;

  @override
  Future<String?> getDirectoryDisplayName(String path) async => null;

  @override
  Future<List<String>> drainPendingOpenedFiles() async => const <String>[];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingHostApi gateway;
  late Directory tempRoot;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('vynody_ios_perm_fixes_');
    SharedPreferences.setMockInitialValues({});
    gateway = _RecordingHostApi();
    ScopedFileAccess.setBackendForTest(
      AppleScopedFileAccessBackend(hostApi: gateway, isIOSOverride: true),
    );

    const pathProviderChannel = MethodChannel(
      'plugins.flutter.io/path_provider',
    );
    final docsPath = p.join(tempRoot.path, 'sandbox', 'Documents');
    final supportPath = p.join(
      tempRoot.path,
      'sandbox',
      'Library',
      'Application Support',
    );
    await Directory(docsPath).create(recursive: true);
    await Directory(supportPath).create(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (call) async {
          switch (call.method) {
            case 'getApplicationDocumentsDirectory':
              return docsPath;
            case 'getApplicationSupportDirectory':
              return supportPath;
          }
          return tempRoot.path;
        });
  });

  tearDown(() async {
    ScopedFileAccess.setBackendForTest(null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  group('iOS 权限与路径治理修复验证', () {
    test('歌单路径自愈仅在目标外部根目录真实存在文件时才改写，不存在时不误改', () async {
      final docDir = p.join(tempRoot.path, 'app', 'Documents');
      final libDir = p.join(
        tempRoot.path,
        'app',
        'Library',
        'Application Support',
      );
      final extRoot1 = p.join(tempRoot.path, 'ext1', 'Documents');
      final extRoot2 = p.join(tempRoot.path, 'ext2', 'Documents');
      await Directory(docDir).create(recursive: true);
      await Directory(libDir).create(recursive: true);
      await Directory(extRoot1).create(recursive: true);
      await Directory(extRoot2).create(recursive: true);

      final realSongInExt2 = File(p.join(extRoot2, 'Album', 'found.flac'));
      await realSongInExt2.create(recursive: true);

      ScannerPathUtils.setIosSandboxDirs(docDir: docDir, libDir: libDir);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('root_paths', [extRoot1, extRoot2]);

      final service = PlaylistService();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final missingFromEverywhere = MusicFile(
        path: p.join(docDir, 'Deleted', 'gone.flac'),
        name: 'gone.flac',
        isMissing: true,
      );
      final movedToExt2 = MusicFile(
        path: p.join(docDir, 'Album', 'found.flac'),
        name: 'found.flac',
        isMissing: true,
      );

      await service.addPlaylist(
        Playlist(
          id: 'pl-test',
          name: 'Test',
          songs: [missingFromEverywhere, movedToExt2],
        ),
      );

      gateway.calls.clear();
      await service.refreshRootPaths();

      final healed = service.playlists.firstWhere((pl) => pl.id == 'pl-test');
      expect(
        healed.songs[0].path,
        missingFromEverywhere.path,
        reason: '所有外部目录都不存在该文件时，绝不能盲目篡改原路径',
      );
      expect(healed.songs[0].isMissing, isTrue);

      expect(
        healed.songs[1].path,
        ScannerPathUtils.normalizePath(realSongInExt2.path),
        reason: '只在 extRoot2 存在的文件应精准恢复到 extRoot2',
      );
      expect(healed.songs[1].isMissing, isFalse);
      expect(
        gateway.calls,
        contains(
          'begin:${ScopedAccessHolder.reader}:${AppleScopedFileAccessBackend.normalizeApplePath(extRoot2)}',
        ),
      );
      expect(
        gateway.calls,
        contains(
          'end:${ScopedAccessHolder.reader}:${AppleScopedFileAccessBackend.normalizeApplePath(extRoot2)}',
        ),
      );
    });

    test('SettingsService.playbackBackgroundCustomImagePath 自动迁移历史沙盒 UUID', () async {
      const currentLib =
          '/var/mobile/Containers/Data/Application/NEW-APP-UUID/Library/Application Support';
      const currentDoc =
          '/var/mobile/Containers/Data/Application/NEW-APP-UUID/Documents';
      ScopedFileAccess.configureSandbox(
        docDir: currentDoc,
        libDir: currentLib,
        historicalSandboxUuids: const ['OLD-APP-UUID'],
      );

      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);
      settings.playbackBackgroundCustomImagePath =
          '/var/mobile/Containers/Data/Application/OLD-APP-UUID/Library/Application Support/custom_backgrounds/bg.jpg';

      expect(
        settings.playbackBackgroundCustomImagePath,
        '$currentLib/custom_backgrounds/bg.jpg',
      );
    });

    test('SharingService._resolveSharingPath 同时支持内部沙盒与外部容器 UUID 自愈并回写配置', () async {
      const currentDoc =
          '/var/mobile/Containers/Data/Application/NEW-VYNODY-UUID/Documents';
      const currentLib =
          '/var/mobile/Containers/Data/Application/NEW-VYNODY-UUID/Library/Application Support';
      ScopedFileAccess.configureSandbox(
        docDir: currentDoc,
        libDir: currentLib,
        historicalSandboxUuids: const ['OLD-VYNODY-UUID'],
      );

      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      // 1. 内部沙盒旧 UUID
      settings.lanSharingFolderPath =
          '/var/mobile/Containers/Data/Application/OLD-VYNODY-UUID/Documents/Vynody Music';

      final container = ProviderContainer(
        overrides: [settingsServiceProvider.overrideWith((ref) => settings)],
      );
      addTearDown(container.dispose);

      final sharing = container.read(sharingServiceProvider);
      await sharing.resolveSharingPathForTest();

      expect(sharing.sharingFolderPath, '$currentDoc/Vynody Music');
      expect(settings.lanSharingFolderPath, '$currentDoc/Vynody Music');

      // 2. 外部 App 容器旧 UUID（通过原生 bookmark 解析迁移）
      const oldExtFolder =
          '/var/mobile/Containers/Data/Application/OLD-OTHER-APP/Documents/Music';
      const newExtFolder =
          '/var/mobile/Containers/Data/Application/NEW-OTHER-APP/Documents/Music';
      gateway.bookmarkResolutions[oldExtFolder] = newExtFolder;
      settings.lanSharingFolderPath = oldExtFolder;

      await sharing.resolveSharingPathForTest();

      expect(sharing.sharingFolderPath, newExtFolder);
      expect(settings.lanSharingFolderPath, newExtFolder);

      // 3. RemoteDownloadNotifier.getDownloadFolderPath 同步拿到迁移后路径
      gateway.bookmarkResolutions[oldExtFolder] = newExtFolder;
      settings.lanSharingFolderPath = oldExtFolder;
      final downloader = container.read(remoteDownloadTasksProvider.notifier);
      expect(await downloader.getDownloadFolderPath(), newExtFolder);
    });

    test('withWritableFile(atomic) 落盘时成对申请并释放 writer 租约', () async {
      final targetPath = p.join(tempRoot.path, 'ext_out', 'Artist', 'track.flac');

      gateway.calls.clear();
      await ScopedFileAccess.withWritableFile<void>(
        targetPath,
        (writablePath) async {
          await File(writablePath).writeAsString('audio-bytes');
        },
        mode: WriteMode.atomic,
      );

      expect(await File(targetPath).readAsString(), 'audio-bytes');
      final targetDir = p.dirname(targetPath);
      final normalizedDir = AppleScopedFileAccessBackend.normalizeApplePath(
        targetDir,
      );
      final normalizedTarget = AppleScopedFileAccessBackend.normalizeApplePath(
        targetPath,
      );
      // withWritableFile 同时为目标文件与父目录申请写租约（兼容单文件与目录书签），
      // stagedWrite 内部 commitTempFile 还会为目标文件申请一次瞬态写租约，全部成对释放。
      expect(
        gateway.calls,
        equals(<String>[
          'begin:${ScopedAccessHolder.writer}:$normalizedTarget',
          'begin:${ScopedAccessHolder.writer}:$normalizedDir',
          'begin:${ScopedAccessHolder.writer}:$normalizedTarget',
          'end:${ScopedAccessHolder.writer}:$normalizedTarget',
          'end:${ScopedAccessHolder.writer}:$normalizedTarget',
          'end:${ScopedAccessHolder.writer}:$normalizedDir',
        ]),
      );

      // 异常场景（目标路径已是一个非空目录）同样必须成对释放 writer 租约
      final blockingDir = Directory(p.join(tempRoot.path, 'blocked_target'));
      await Directory(p.join(blockingDir.path, 'nested')).create(recursive: true);

      gateway.calls.clear();
      await expectLater(
        ScopedFileAccess.withWritableFile<void>(
          blockingDir.path,
          (writablePath) async {
            await File(writablePath).writeAsString('audio-bytes');
          },
          mode: WriteMode.atomic,
        ),
        throwsA(isA<FileSystemException>()),
      );
      final normalizedBlockedParent =
          AppleScopedFileAccessBackend.normalizeApplePath(
            p.dirname(blockingDir.path),
          );
      final normalizedBlocked = AppleScopedFileAccessBackend.normalizeApplePath(
        blockingDir.path,
      );
      expect(
        gateway.calls,
        equals(<String>[
          'begin:${ScopedAccessHolder.writer}:$normalizedBlocked',
          'begin:${ScopedAccessHolder.writer}:$normalizedBlockedParent',
          'begin:${ScopedAccessHolder.writer}:$normalizedBlocked',
          'end:${ScopedAccessHolder.writer}:$normalizedBlocked',
          'end:${ScopedAccessHolder.writer}:$normalizedBlocked',
          'end:${ScopedAccessHolder.writer}:$normalizedBlockedParent',
        ]),
      );
    });
  });
}
