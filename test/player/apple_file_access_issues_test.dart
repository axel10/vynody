import 'dart:io';

import 'package:audio_core/audio_core.dart' show AppleOpenedFiles;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/platform/apple_file_access.dart';

class _RecordingScopedAppleHostApi extends AppleFileAccessHostApi {
  final List<String> calls = <String>[];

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
  Future<bool> beginScopedAccess(String path, String holder) async {
    calls.add('begin:$holder:$path');
    return true;
  }

  @override
  Future<void> endScopedAccess(String path, String holder) async {
    calls.add('end:$holder:$path');
  }

  @override
  Future<String?> getDirectoryDisplayName(String path) async => null;

  @override
  Future<List<String>> drainPendingOpenedFiles() async => const <String>[];
}

class _RecordingGateway implements AppleFileAccessGateway {
  final List<String> calls = <String>[];
  bool Function(String path, String holder)? onBegin;
  bool Function(String path)? onRegister;

  @override
  Future<bool> beginScopedAccess({
    required String path,
    required String holder,
  }) async {
    calls.add('begin:$holder:$path');
    return onBegin?.call(path, holder) ?? true;
  }

  @override
  Future<void> endScopedAccess({
    required String path,
    required String holder,
  }) async {
    calls.add('end:$holder:$path');
  }

  @override
  Future<bool> registerPersistentAccess(String path) async {
    calls.add('register:$path');
    return onRegister?.call(path) ?? false;
  }

  @override
  Future<void> forgetPersistentAccess(String path) async {
    calls.add('forget:$path');
  }

  @override
  Future<bool> hasPersistentAccess(String path) async => false;

  @override
  Future<List<String>> listPersistentAccessPaths() async => const <String>[];

  @override
  Future<String?> resolveBookmarkPath(String path) async => null;

  @override
  Future<String?> pickAndAuthorizeDirectory() async => null;

  @override
  Future<List<String>?> pickAndAuthorizeFiles({
    List<String>? extensions,
    bool allowMultiple = false,
  }) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    AppleFileAccess.setGatewayForTest(null);
    ScopedFileAccess.setBackendForTest(null);
  });

  group('iOS 文件权限真实业务问题复现（Dart 侧）', () {
    test('场景1：外部目录首次授权失败后，重新授权同一目录应能成功 hold（而非被失败缓存卡死）', () async {
      final gateway = _RecordingGateway();
      var folderAuthorized = false;
      gateway.onBegin = (path, holder) => folderAuthorized;
      gateway.onRegister = (path) => folderAuthorized;

      final manager = AppleFileAccessManager(
        gateway: gateway,
        isSupportedOverride: true,
        isIOSOverride: true,
      );

      const externalFolder = '/private/var/mobile/Containers/Shared/AppGroup/TEST/File Provider Storage/Music';

      // 1. 启动时目录权限已失效/未授权，扫描器尝试 hold 失败
      final failedLease = await manager.hold(
        path: externalFolder,
        holder: AppleFileAccessHolder.scanner,
      );
      expect(failedLease.granted, isFalse);

      // 即使调用方尝试 release 失败的租约，也不应留下脏状态
      await failedLease.release();

      // 2. 用户随后重新在系统选择器中授权了该目录
      folderAuthorized = true;
      gateway.calls.clear();

      // 3. 扫描器再次 hold 该目录，应重新向原生申请并拿到 granted=true
      final recoveredLease = await manager.hold(
        path: externalFolder,
        holder: AppleFileAccessHolder.scanner,
      );
      expect(
        recoveredLease.granted,
        isTrue,
        reason: '首次 hold 失败不应污染 _held 缓存，用户重新授权后再次 hold 必须生效',
      );
      expect(
        gateway.calls,
        contains(
          'begin:${AppleFileAccessHolder.scanner}:${AppleFileAccessManager.normalizePath(externalFolder)}',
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

    test('场景3：AppleOpenedFiles 与 audio_core.apple_file_access 通道解耦，互不覆盖回调', () async {
      const fileAccessChannel = MethodChannel('audio_core.apple_file_access');
      const openedFilesChannel = MethodChannel('audio_core.apple_opened_files');
      final received = <List<String>>[];
      final sub = AppleOpenedFiles.events.listen(received.add);
      addTearDown(sub.cancel);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(openedFilesChannel, (call) async {
            if (call.method == 'getPendingOpenedFiles') return const <String>[];
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(openedFilesChannel, null);
      });

      await AppleOpenedFiles.attach(isIOSOverride: true);

      // 在 audio_core.apple_file_access 上注册其他反向回调，不应覆盖 AppleOpenedFiles
      fileAccessChannel.setMethodCallHandler((call) async => null);
      addTearDown(() => fileAccessChannel.setMethodCallHandler(null));

      // 原生随后通过独立事件通道推送外部打开文件事件
      final codec = const StandardMethodCodec();
      final message = codec.encodeMethodCall(
        const MethodCall('onOpenFiles', <String>['/ext/opened_from_files.mp3']),
      );
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            'audio_core.apple_opened_files',
            message,
            (_) {},
          );

      expect(
        received,
        equals(<List<String>>[
          <String>['/ext/opened_from_files.mp3'],
        ]),
        reason: 'AppleOpenedFiles 应使用独立通道，不因 apple_file_access 注册回调而被覆盖',
      );
    });

    test('场景4：holdExclusive 切歌时先申请新曲目并释放旧曲目，避免 playback 租约累积', () async {
      final gateway = _RecordingGateway();
      final manager = AppleFileAccessManager(
        gateway: gateway,
        isSupportedOverride: true,
        isIOSOverride: true,
      );

      await manager.holdExclusive(
        path: '/ext/album/1.flac',
        holder: AppleFileAccessHolder.playback,
      );
      await manager.holdExclusive(
        path: '/ext/album/2.flac',
        holder: AppleFileAccessHolder.playback,
      );
      await manager.holdExclusive(
        path: '/ext/album/3.flac',
        holder: AppleFileAccessHolder.playback,
      );

      expect(
        manager.heldPaths(holder: AppleFileAccessHolder.playback),
        equals(<String>{'/ext/album/3.flac'}),
      );
      expect(gateway.calls, <String>[
        'begin:playback:/ext/album/1.flac',
        'begin:playback:/ext/album/2.flac',
        'end:playback:/ext/album/1.flac',
        'begin:playback:/ext/album/3.flac',
        'end:playback:/ext/album/2.flac',
      ]);
    });
  });
}
