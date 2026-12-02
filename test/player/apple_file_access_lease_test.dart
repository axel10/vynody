import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/platform/apple_file_access.dart';

class _FakeGateway implements AppleFileAccessGateway {
  final List<String> calls = <String>[];
  final Set<String> persistentPaths = <String>{};
  bool Function(String path, String holder)? onBegin;
  String? Function()? onPick;
  List<String>? Function(List<String>? extensions, bool allowMultiple)?
  onPickFiles;
  String? resolvedBookmark;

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
    persistentPaths.add(path);
    return true;
  }

  @override
  Future<void> forgetPersistentAccess(String path) async {
    calls.add('forget:$path');
    persistentPaths.remove(path);
  }

  @override
  Future<bool> hasPersistentAccess(String path) async =>
      persistentPaths.contains(path);

  @override
  Future<List<String>> listPersistentAccessPaths() async =>
      persistentPaths.toList()..sort();

  @override
  Future<String?> resolveBookmarkPath(String path) async => resolvedBookmark;

  @override
  Future<String?> pickAndAuthorizeDirectory() async => onPick?.call();

  @override
  Future<List<String>?> pickAndAuthorizeFiles({
    List<String>? extensions,
    bool allowMultiple = false,
  }) async => onPickFiles?.call(extensions, allowMultiple);
}

/// 记录原生侧收到的调用，用来验证「同一 (路径, holder) 只真正 begin 一次」
/// 以及「释放只减自己那一份」。
class _ChannelLog {
  final List<String> calls = <String>[];

  int get begins => calls.where((c) => c.startsWith('begin:')).length;
  int get ends => calls.where((c) => c.startsWith('end:')).length;
  int get registers => calls.where((c) => c.startsWith('register:')).length;

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('audio_core.apple_file_access'),
          (call) async {
            final args = (call.arguments as Map?) ?? const <String, Object?>{};
            final path = args['path'] as String? ?? '';
            final holder = args['holder'] as String? ?? '';
            switch (call.method) {
              case 'beginScopedAccess':
                calls.add('begin:$holder:$path');
                return true;
              case 'endScopedAccess':
                calls.add('end:$holder:$path');
                return null;
              case 'registerPersistentAccess':
                calls.add('register:$holder:$path');
                return true;
            }
            return null;
          },
        );
  }

  void uninstall() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('audio_core.apple_file_access'),
          null,
        );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _ChannelLog log;

  setUp(() {
    AppleFileAccess.resetForTest();
    log = _ChannelLog()..install();
  });

  tearDown(() {
    log.uninstall();
    AppleFileAccess.resetForTest();
  });

  test('重复申请同一目录只真正 begin 一次', () async {
    final first = await AppleFileAccess.hold(path: '/music/a', holder: 'sharing');
    final second = await AppleFileAccess.hold(
      path: '/music/a',
      holder: 'sharing',
    );

    expect(first.granted, isTrue);
    expect(log.begins, 1);
    expect(second.granted, isTrue);
    expect(log.begins, 1, reason: '去重命中不应再下发 begin');
  });

  test('借用视图释放是 no-op，不误减持有方的额度', () async {
    final owner = await AppleFileAccess.hold(
      path: '/music/a',
      holder: 'sharing',
    );
    final borrower = await AppleFileAccess.hold(
      path: '/music/a',
      holder: 'sharing',
    );

    await borrower.release();
    expect(log.ends, 0, reason: '借用者没有 begin 过，不能下发 end');

    await owner.release();
    expect(log.ends, 1);
    expect(AppleFileAccess.isHeld(path: '/music/a', holder: 'sharing'), isFalse);
  });

  test('重复释放同一份租约只下发一次 end', () async {
    final lease = await AppleFileAccess.hold(path: '/music/b', holder: 'sharing');
    await lease.release();
    await lease.release();
    expect(log.ends, 1);
  });

  test('不同 holder 各自记账，互不影响', () async {
    await AppleFileAccess.hold(path: '/music/a', holder: 'scanner');
    await AppleFileAccess.hold(path: '/music/a', holder: 'sharing');
    expect(log.begins, 2);

    await AppleFileAccess.releaseAll(holder: 'sharing');
    expect(log.ends, 1);
    expect(AppleFileAccess.isHeld(path: '/music/a', holder: 'scanner'), isTrue);
  });

  test('并发申请同一目录也只 begin 一次', () async {
    await Future.wait([
      AppleFileAccess.hold(path: '/music/a', holder: 'sharing'),
      AppleFileAccess.hold(path: '/music/a', holder: 'sharing'),
      AppleFileAccess.hold(path: '/music/a', holder: 'sharing'),
    ]);
    expect(log.begins, 1);
  });

  test('路径写法不同视为同一目录', () async {
    await AppleFileAccess.hold(path: '/music/a', holder: 'sharing');
    await AppleFileAccess.hold(path: '/music/./a/', holder: 'sharing');
    expect(log.begins, 1);
  });

  test('withWrite 成对下发 begin/end', () async {
    final result = await AppleFileAccess.withWrite(<String>[
      '/music/a.mp3',
    ], () async => 42);

    expect(result, 42);
    expect(log.begins, 1);
    expect(log.ends, 1);
  });

  test('withWrite 内部抛错也会释放', () async {
    await expectLater(
      AppleFileAccess.withWrite(<String>['/music/a.mp3'], () async {
        throw StateError('boom');
      }),
      throwsStateError,
    );
    expect(log.begins, 1);
    expect(log.ends, 1);
  });

  group('AppleFileAccessManager with FakeGateway', () {
    test('首次 begin 失败时会先 registerPersistent 再重试 begin', () async {
      final gateway = _FakeGateway();
      var attempts = 0;
      gateway.onBegin = (path, holder) {
        attempts++;
        return attempts > 1;
      };
      final manager = AppleFileAccessManager(
        gateway: gateway,
        isSupportedOverride: true,
        isIOSOverride: true,
      );

      final lease = await manager.hold(path: '/ext/music', holder: 'scanner');
      expect(lease.granted, isTrue);
      expect(gateway.calls, [
        'begin:scanner:/ext/music',
        'register:/ext/music',
        'begin:scanner:/ext/music',
      ]);

      await manager.release(path: '/ext/music', holder: 'scanner');
      expect(gateway.calls.last, 'end:scanner:/ext/music');
      expect(manager.isHeld(path: '/ext/music', holder: 'scanner'), isFalse);
    });

    test('pickAndAuthorizeDirectory 区分取消与 DIRECTORY_ACCESS_DENIED', () async {
      final gateway = _FakeGateway();
      final manager = AppleFileAccessManager(
        gateway: gateway,
        isSupportedOverride: true,
        isIOSOverride: true,
      );

      gateway.onPick = () => null;
      final cancelled = await manager.pickAndAuthorizeDirectory();
      expect(cancelled.path, isNull);
      expect(cancelled.denied, isFalse);

      gateway.onPick = () => throw PlatformException(
        code: 'DIRECTORY_ACCESS_DENIED',
        message: '/private/var/unreadable',
      );
      final denied = await manager.pickAndAuthorizeDirectory();
      expect(denied.path, isNull);
      expect(denied.denied, isTrue);

      gateway.onPick = () => '/ext/Music';
      final picked = await manager.pickAndAuthorizeDirectory();
      expect(picked.path, '/ext/Music');
      expect(picked.denied, isFalse);
    });

    test('withReadMany 只释放真正 begin 成功的路径', () async {
      final gateway = _FakeGateway();
      gateway.onBegin = (path, _) => path != '/sandbox/local.mp3';
      final manager = AppleFileAccessManager(
        gateway: gateway,
        isSupportedOverride: true,
        isIOSOverride: true,
      );

      await manager.withReadMany(
        ['/sandbox/local.mp3', '/ext/remote.flac'],
        () async {},
      );
      expect(gateway.calls, [
        'begin:reader:/sandbox/local.mp3',
        'begin:reader:/ext/remote.flac',
        'end:reader:/ext/remote.flac',
      ]);
    });

    test('forgetPersistent 会清理持久授权并移除活跃租约登记', () async {
      final gateway = _FakeGateway();
      final manager = AppleFileAccessManager(
        gateway: gateway,
        isSupportedOverride: true,
        isIOSOverride: true,
      );

      await manager.registerPersistent('/ext/folder');
      expect(await manager.hasPersistent('/ext/folder'), isTrue);

      await manager.hold(path: '/ext/folder', holder: 'scanner');
      expect(manager.isHeld(path: '/ext/folder', holder: 'scanner'), isTrue);

      await manager.forgetPersistent('/ext/folder');
      expect(await manager.hasPersistent('/ext/folder'), isFalse);
      expect(manager.isHeld(path: '/ext/folder', holder: 'scanner'), isFalse);
    });

    test('/private/var 与 /var 路径规范化后命中同一租约并可互换释放', () async {
      final gateway = _FakeGateway();
      final manager = AppleFileAccessManager(
        gateway: gateway,
        isSupportedOverride: true,
        isIOSOverride: true,
      );

      await manager.hold(
        path: '/private/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
        holder: AppleFileAccessHolder.playback,
      );
      await manager.hold(
        path: '/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
        holder: AppleFileAccessHolder.playback,
      );

      expect(
        gateway.calls.where((c) => c.startsWith('begin:')).length,
        1,
        reason: '/private/var 与 /var 应规范化为同一键，去重命中不重复 begin',
      );
      expect(
        manager.isHeld(
          path: '/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
          holder: AppleFileAccessHolder.playback,
        ),
        isTrue,
      );

      await manager.release(
        path: '/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
        holder: AppleFileAccessHolder.playback,
      );
      expect(
        manager.isHeld(
          path: '/private/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
          holder: AppleFileAccessHolder.playback,
        ),
        isFalse,
      );
      expect(
        gateway.calls.last,
        'end:playback:/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
      );
    });

    test('forgetPersistent 会级联释放目录下全部子文件租约', () async {
      final gateway = _FakeGateway();
      final manager = AppleFileAccessManager(
        gateway: gateway,
        isSupportedOverride: true,
        isIOSOverride: true,
      );

      await manager.hold(
        path: '/var/mobile/Music',
        holder: AppleFileAccessHolder.scanner,
      );
      await manager.hold(
        path: '/private/var/mobile/Music/sub/a.flac',
        holder: AppleFileAccessHolder.playback,
      );

      await manager.forgetPersistent('/var/mobile/Music');

      expect(
        manager.isHeld(
          path: '/var/mobile/Music',
          holder: AppleFileAccessHolder.scanner,
        ),
        isFalse,
      );
      expect(
        manager.isHeld(
          path: '/var/mobile/Music/sub/a.flac',
          holder: AppleFileAccessHolder.playback,
        ),
        isFalse,
      );
      expect(
        gateway.calls,
        containsAll(<String>[
          'end:scanner:/var/mobile/Music',
          'end:playback:/var/mobile/Music/sub/a.flac',
          'forget:/var/mobile/Music',
        ]),
      );
    });

    test('pickAndAuthorizeFiles 仅在 iOS 转发并传递扩展名与多选参数', () async {
      final gateway = _FakeGateway();
      List<String>? capturedExt;
      bool? capturedMulti;
      gateway.onPickFiles = (ext, multi) {
        capturedExt = ext;
        capturedMulti = multi;
        return <String>['/ext/a.flac', '/ext/b.mp3'];
      };

      final iosManager = AppleFileAccessManager(
        gateway: gateway,
        isSupportedOverride: true,
        isIOSOverride: true,
      );
      final picked = await iosManager.pickAndAuthorizeFiles(
        extensions: const ['flac', 'mp3'],
        allowMultiple: true,
      );
      expect(picked, <String>['/ext/a.flac', '/ext/b.mp3']);
      expect(capturedExt, const <String>['flac', 'mp3']);
      expect(capturedMulti, isTrue);

      final macManager = AppleFileAccessManager(
        gateway: gateway,
        isSupportedOverride: true,
        isIOSOverride: false,
      );
      expect(
        await macManager.pickAndAuthorizeFiles(allowMultiple: true),
        isNull,
      );
    });
  });
}
