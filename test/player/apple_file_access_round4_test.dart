import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:scoped_file_access/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_cache_repository.dart';
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/lyrics/sources/sidecar_lrc_provider.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/sharing/sharing_riverpod.dart';
import 'package:vynody/utils/artwork_export_helper.dart';

class _RecordingHostApi extends AppleFileAccessHostApi {
  final List<String> events = <String>[];
  final Set<String> activeScopes = <String>{};

  @override
  Future<AppleDirectoryPickResult> pickAndAuthorizeDirectory() async =>
      AppleDirectoryPickResult();

  @override
  Future<List<String>?> pickAndAuthorizeFiles({
    List<String>? extensions,
    required bool allowMultiple,
  }) async => null;

  @override
  Future<bool> registerPersistentAccess(String path) async => true;

  @override
  Future<void> forgetPersistentAccess(String path) async {}

  @override
  Future<bool> hasPersistentAccess(String path) async => true;

  @override
  Future<List<String>> listPersistentAccessPaths() async => const <String>[];

  @override
  Future<String?> resolveBookmarkPath(String path) async => null;

  @override
  Future<bool> beginScopedAccess(String path, AppleAccessHolder holderEnum) async {
    final holder = ScopedAccessHolder.fromWire(holderEnum).id;
    events.add('begin:$holder:$path');
    activeScopes.add('$holder:$path');
    return true;
  }

  @override
  Future<void> endScopedAccess(String path, AppleAccessHolder holderEnum) async {
    final holder = ScopedAccessHolder.fromWire(holderEnum).id;
    events.add('end:$holder:$path');
    activeScopes.remove('$holder:$path');
  }

  @override
  Future<List<String>> syncHolderPaths(
    AppleAccessHolder holderEnum,
    List<String> paths,
    int generation,
  ) async {
    final holder = ScopedAccessHolder.fromWire(holderEnum).id;
    final desired = paths.toSet();
    final prefix = '$holder:';
    final current = activeScopes
        .where((e) => e.startsWith(prefix))
        .map((e) => e.substring(prefix.length))
        .toSet();
    for (final p in desired.difference(current)) {
      events.add('begin:$holder:$p');
      activeScopes.add('$holder:$p');
    }
    for (final stale in current.difference(desired)) {
      events.add('end:$holder:$stale');
      activeScopes.remove('$holder:$stale');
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

  setUp(() {
    gateway = _RecordingHostApi();
    ScopedFileAccess.setBackendForTest(
      AppleScopedFileAccessBackend(hostApi: gateway, isIOSOverride: true),
    );
  });

  tearDown(() {
    ScopedFileAccess.setBackendForTest(null);
  });

  group('第四轮 Apple 权限修复回归测试', () {
    test('SidecarLrcProvider 读取本地 .lrc 时成对申请并释放 reader 租约', () async {
      final tempDir = await Directory.systemTemp.createTemp('vynody_sidecar_r4_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final songPath = p.join(tempDir.path, 'track.flac');
      final lrcPath = p.join(tempDir.path, 'track.lrc');
      await File(songPath).writeAsBytes(const <int>[0, 1, 2]);
      await File(lrcPath).writeAsString('[00:01.00]Hello Apple Scope');

      final provider = SidecarLrcProvider(
        cacheRepository: LyricsCacheRepository(),
      );
      final query = LyricsQuery(
        filePath: songPath,
        fileName: 'track.flac',
        title: 'Track',
        artist: 'Artist',
        album: 'Album',
        duration: const Duration(seconds: 120),
      );

      final result = await provider.load(query, saveToDb: false);
      expect(result, isNotNull);
      expect(result!.lyricsText, contains('Hello Apple Scope'));

      final normalizedLrc = AppleScopedFileAccessBackend.normalizeApplePath(lrcPath);
      expect(
        gateway.events,
        containsAllInOrder(<String>[
          'begin:${ScopedAccessHolder.reader}:$normalizedLrc',
          'end:${ScopedAccessHolder.reader}:$normalizedLrc',
        ]),
      );
      expect(gateway.activeScopes, isEmpty);
    });

    test('ArtworkExportHelper.resolveCoverBytes 读取本地封面图时成对申请并释放 reader 租约', () async {
      final tempDir = await Directory.systemTemp.createTemp('vynody_cover_r4_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final coverPath = p.join(tempDir.path, 'cover.jpg');
      await File(coverPath).writeAsBytes(const <int>[0xFF, 0xD8, 0xFF, 0xE0]);

      final bytes = await ArtworkExportHelper.resolveCoverBytes(
        filePath: coverPath,
      );
      expect(bytes, isNotNull);
      expect(bytes!.length, 4);

      final normalizedCover = AppleScopedFileAccessBackend.normalizeApplePath(
        coverPath,
      );
      expect(
        gateway.events,
        containsAllInOrder(<String>[
          'begin:${ScopedAccessHolder.reader}:$normalizedCover',
          'end:${ScopedAccessHolder.reader}:$normalizedCover',
        ]),
      );
      expect(gateway.activeScopes, isEmpty);
    });

    test('外部目录里的 thumbnails 文件夹不会被误判为内部缓存，且 /private/var 与 /var 等价匹配外部根', () {
      const currentDoc =
          '/var/mobile/Containers/Data/Application/CURRENT-UUID/Documents';
      const currentLib =
          '/var/mobile/Containers/Data/Application/CURRENT-UUID/Library/Application Support';
      const extRoot =
          '/var/mobile/Containers/Shared/AppGroup/EXT-GROUP/File Provider Storage/Music';

      ScopedFileAccess.configureSandbox(
        docDir: currentDoc,
        libDir: currentLib,
        externalRoots: const <String>[extRoot],
        historicalSandboxUuids: const <String>['OLD-VYNODY-UUID'],
      );

      // 1. 外部卷 / 普通目录里恰好有 thumbnails 目录，不应被重写到 internalLibrary
      const externalDiskThumb = '/Volumes/Music/thumbnails/cover.jpg';
      expect(
        ScopedFileAccess.resolvePathSync(externalDiskThumb),
        equals(externalDiskThumb),
      );

      // 2. 其他 App 容器 Documents 下的 thumbnails 目录，不应被误判为自身 internalLibrary
      const otherAppThumb =
          '/var/mobile/Containers/Data/Application/OTHER-APP-UUID/Documents/thumbnails/song.flac';
      expect(
        ScopedFileAccess.resolvePathSync(otherAppThumb),
        equals(otherAppThumb),
      );

      // 3. 真正的 Library/thumbnails 仍应正常迁移到当前容器
      const validLibThumb =
          '/private/var/mobile/Containers/Data/Application/OLD-VYNODY-UUID/Library/Application Support/thumbnails/abc.jpg';
      expect(
        ScopedFileAccess.resolvePathSync(validLibThumb),
        equals('$currentLib/thumbnails/abc.jpg'),
      );

      // 4. /private/var 与 /var 在外部根包含判断下应等价命中
      //    （这是扫描器实际使用的判断入口，不是插件内部实现细节）
      ScannerPathUtils.setExternalRoots(const <String>[extRoot]);
      expect(
        ScannerPathUtils.isWithinExternalRoot(
          '/private/var/mobile/Containers/Shared/AppGroup/EXT-GROUP/File Provider Storage/Music/Album/01.flac',
        ),
        isTrue,
      );
    });

    test('SharingService.resetSharingFolderPathToDefault 释放旧 sharing 租约，临时目录探测不泄漏常驻租约', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      final tempRoot = await Directory.systemTemp.createTemp('vynody_share_r4_');
      addTearDown(() async {
        if (await tempRoot.exists()) {
          await tempRoot.delete(recursive: true);
        }
      });

      final customShareDir = Directory(p.join(tempRoot.path, 'custom_share'));
      final probeOtherDir = Directory(p.join(tempRoot.path, 'probe_candidate'));
      await customShareDir.create(recursive: true);
      await probeOtherDir.create(recursive: true);

      final container = ProviderContainer(
        overrides: [settingsServiceProvider.overrideWith((ref) => settings)],
      );
      addTearDown(container.dispose);

      final sharing = container.read(sharingServiceProvider);
      await sharing.updateSharingFolderPath(customShareDir.path);
      final normalizedCustom = AppleScopedFileAccessBackend.normalizeApplePath(
        customShareDir.path,
      );
      expect(
        ScopedFileAccess.heldPaths(holder: ScopedAccessHolder.sharing),
        equals(<String>{normalizedCustom}),
      );

      // 探测非当前共享目录时，必须走瞬态 writer 租约并在结束后释放，不能留在 sharing 常驻列表中
      gateway.events.clear();
      final writable = await sharing.checkSharingFolderWritable(
        probeOtherDir.path,
      );
      expect(writable, isTrue);
      expect(
        ScopedFileAccess.heldPaths(holder: ScopedAccessHolder.sharing),
        equals(<String>{normalizedCustom}),
        reason: '探测候选目录不应污染常驻 sharing 租约表',
      );
      final normalizedProbe = AppleScopedFileAccessBackend.normalizeApplePath(
        probeOtherDir.path,
      );
      expect(
        gateway.events,
        containsAllInOrder(<String>[
          'begin:${ScopedAccessHolder.writer}:$normalizedProbe',
          'end:${ScopedAccessHolder.writer}:$normalizedProbe',
        ]),
      );

      // 重置回默认路径时，必须先释放旧自定义目录的 sharing 租约
      gateway.events.clear();
      await sharing.resetSharingFolderPathToDefault();
      expect(
        ScopedFileAccess.isHeld(
          customShareDir.path,
          holder: ScopedAccessHolder.sharing,
        ),
        isFalse,
        reason: 'resetSharingFolderPathToDefault 必须释放旧共享目录的 sharing 租约',
      );
      expect(
        gateway.events,
        contains('end:${ScopedAccessHolder.sharing}:$normalizedCustom'),
      );
    });
  });
}
