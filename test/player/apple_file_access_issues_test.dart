import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:scoped_file_access/testing.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';

class _RecordingScopedAppleHostApi extends AppleFileAccessHostApi {
  final List<String> calls = <String>[];
  final Map<String, Set<String>> activeByHolder = <String, Set<String>>{};
  bool Function(String path, String holder)? onBegin;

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
    calls.add('begin:$holder:$path');
    final ok = onBegin?.call(path, holder) ?? true;
    if (ok) {
      activeByHolder.putIfAbsent(holder, () => <String>{}).add(path);
    }
    return ok;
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
    final failed = <String>[];
    for (final p in desired.difference(current)) {
      calls.add('begin:$holder:$p');
      if (onBegin?.call(p, holder) ?? true) {
        current.add(p);
      } else {
        failed.add(p);
      }
    }
    for (final stale in current.difference(desired).toList()) {
      calls.add('end:$holder:$stale');
      current.remove(stale);
    }
    return failed;
  }

  @override
  Future<List<String>> refreshActiveScopes() async => const <String>[];

  @override
  Future<bool> forceRefreshScope(String path) async => true;

  @override
  Future<String?> getDirectoryDisplayName(String path) async => null;

  @override
  Future<List<String>> drainPendingOpenedFiles() async => calls
      .where((c) => c.startsWith('opened:'))
      .map((c) => c.substring('opened:'.length))
      .toList(growable: false);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    ScopedFileAccess.setBackendForTest(null);
  });

  group('iOS 文件权限真实业务问题复现（Dart 侧）', () {
    test('场景1：外部目录首次授权失败后，重新授权同一目录应能成功 hold（而非被失败缓存卡死）', () async {
      final hostApi = _RecordingScopedAppleHostApi();
      var folderAuthorized = false;
      hostApi.onBegin = (path, holder) => folderAuthorized;

      final backend = AppleScopedFileAccessBackend(
        hostApi: hostApi,
        isIOSOverride: true,
      );

      const externalFolder =
          '/private/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/Music';

      // 1. 启动时目录权限已失效/未授权，扫描器尝试 hold 失败
      final failedLease = await backend.hold(
        externalFolder,
        holder: ScopedAccessHolder.scanner,
      );
      expect(failedLease.granted, isFalse);

      // 即使调用方尝试 release 失败的租约，也不应留下脏状态
      await failedLease.release();

      // 2. 用户随后重新在系统选择器中授权了该目录
      folderAuthorized = true;
      hostApi.calls.clear();

      // 3. 扫描器再次 hold 该目录，应重新向原生申请并拿到 granted=true
      final recoveredLease = await backend.hold(
        externalFolder,
        holder: ScopedAccessHolder.scanner,
      );
      expect(
        recoveredLease.granted,
        isTrue,
        reason: '首次 hold 失败不应污染 _held 缓存，用户重新授权后再次 hold 必须生效',
      );
      expect(
        hostApi.calls,
        contains(
          'begin:${ScopedAccessHolder.scanner}:${AppleScopedFileAccessBackend.normalizeApplePath(externalFolder)}',
        ),
        reason: '重新授权后必须重新下发 beginScopedAccess，而不是命中失败去重视图',
      );
    });

    test('场景2：保存外部 .lrc 歌词文件时应通过 ScopedFileAccess 申请并释放 writer 租约', () async {
      final hostApi = _RecordingScopedAppleHostApi();
      ScopedFileAccess.setBackendForTest(
        AppleScopedFileAccessBackend(hostApi: hostApi, isIOSOverride: true),
      );

      final tempDir = await Directory.systemTemp.createTemp('vynody_lrc_write_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final songPath = p.join(tempDir.path, 'external_track.flac');
      await File(songPath).writeAsBytes(const <int>[0, 1, 2, 3]);
      final expectedLrcPath = p.join(tempDir.path, 'external_track.lrc');

      final saved = await MetadataHelper.saveLyricsToExternalLrc(
        songPath,
        '[00:01.00]Test Lyric',
      );
      expect(saved, isTrue);
      expect(await File(expectedLrcPath).exists(), isTrue);

      final hasWriterBegin = hostApi.calls.any(
        (call) => call.startsWith('begin:${ScopedAccessHolder.writer}:'),
      );
      final hasWriterEnd = hostApi.calls.any(
        (call) => call.startsWith('end:${ScopedAccessHolder.writer}:'),
      );
      expect(
        hasWriterBegin && hasWriterEnd,
        isTrue,
        reason: '外部 .lrc 写入必须经由 ScopedFileAccess 成对申请与释放 writer 作用域',
      );
    });

    test('场景3：AppleOpenedFilesFlutterApi 与 scoped_file_access handler 独立工作', () async {
      final hostApi = _RecordingScopedAppleHostApi();
      final backend = AppleScopedFileAccessBackend(
        hostApi: hostApi,
        isIOSOverride: true,
      );
      ScopedFileAccess.setBackendForTest(backend);

      final received = <List<String>>[];
      ScopedFileAccess.attachOpenedFilesHandler(received.add);
      addTearDown(() => AppleOpenedFilesFlutterApi.setUp(null));

      final pending = await ScopedFileAccess.drainPendingOpenedFiles();
      expect(pending, isEmpty);

      final encoded = AppleOpenedFilesFlutterApi.pigeonChannelCodec.encodeMessage(
        <Object?>[
          <String>['/ext/opened_from_files.mp3'],
        ],
      );
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            'dev.flutter.pigeon.scoped_file_access.AppleOpenedFilesFlutterApi.onOpenedFiles',
            encoded,
            (_) {},
          );

      expect(
        received,
        equals(<List<String>>[
          <String>['/ext/opened_from_files.mp3'],
        ]),
      );
    });

    test('场景4：holdExclusive 切歌时先申请新曲目并释放旧曲目，避免 playback 租约累积', () async {
      final hostApi = _RecordingScopedAppleHostApi();
      final backend = AppleScopedFileAccessBackend(
        hostApi: hostApi,
        isIOSOverride: true,
      );

      await backend.holdExclusive(
        '/ext/album/1.flac',
        holder: ScopedAccessHolder.playback,
      );
      await backend.holdExclusive(
        '/ext/album/2.flac',
        holder: ScopedAccessHolder.playback,
      );
      await backend.holdExclusive(
        '/ext/album/3.flac',
        holder: ScopedAccessHolder.playback,
      );

      expect(
        backend.heldPaths(holder: ScopedAccessHolder.playback),
        equals(<String>{'/ext/album/3.flac'}),
      );
      expect(hostApi.calls, <String>[
        'begin:playback:/ext/album/1.flac',
        'begin:playback:/ext/album/2.flac',
        'end:playback:/ext/album/1.flac',
        'begin:playback:/ext/album/3.flac',
        'end:playback:/ext/album/2.flac',
      ]);
    });
  });
}
