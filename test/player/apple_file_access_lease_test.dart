import 'package:flutter_test/flutter_test.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:scoped_file_access/testing.dart';

class _FakeHostApi extends AppleFileAccessHostApi {
  final List<String> calls = <String>[];
  final Set<String> persistentPaths = <String>{};
  final Map<String, Set<String>> activeByHolder = <String, Set<String>>{};
  bool Function(String path, String holder)? onBegin;
  AppleDirectoryPickResult Function()? onPick;
  List<String>? Function(List<String>? extensions, bool allowMultiple)?
  onPickFiles;
  String? resolvedBookmark;

  int get begins => calls.where((c) => c.startsWith('begin:')).length;
  int get ends => calls.where((c) => c.startsWith('end:')).length;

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
  Future<AppleDirectoryPickResult> pickAndAuthorizeDirectory() async =>
      onPick?.call() ?? AppleDirectoryPickResult();

  @override
  Future<List<String>?> pickAndAuthorizeFiles({
    List<String>? extensions,
    required bool allowMultiple,
  }) async => onPickFiles?.call(extensions, allowMultiple);

  @override
  Future<String?> getDirectoryDisplayName(String path) async => null;

  @override
  Future<List<String>> drainPendingOpenedFiles() async => const <String>[];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeHostApi hostApi;

  setUp(() {
    hostApi = _FakeHostApi();
    ScopedFileAccess.setBackendForTest(
      AppleScopedFileAccessBackend(hostApi: hostApi, isIOSOverride: true),
    );
  });

  tearDown(() {
    ScopedFileAccess.setBackendForTest(null);
  });

  test('重复申请同一目录只真正 begin 一次', () async {
    final first = await ScopedFileAccess.hold('/music/a', holder: ScopedAccessHolder.sharing);
    final second = await ScopedFileAccess.hold('/music/a', holder: ScopedAccessHolder.sharing);

    expect(first.granted, isTrue);
    expect(hostApi.begins, 1);
    expect(second.granted, isTrue);
    expect(hostApi.begins, 1, reason: '去重命中不应再下发 begin');
  });

  test('借用视图释放是 no-op，不误减持有方的额度', () async {
    final owner = await ScopedFileAccess.hold('/music/a', holder: ScopedAccessHolder.sharing);
    final borrower = await ScopedFileAccess.hold('/music/a', holder: ScopedAccessHolder.sharing);

    await borrower.release();
    expect(hostApi.ends, 0, reason: '借用者没有 begin 过，不能下发 end');

    await owner.release();
    expect(hostApi.ends, 1);
    expect(ScopedFileAccess.isHeld('/music/a', holder: ScopedAccessHolder.sharing), isFalse);
  });

  test('重复释放同一份租约只下发一次 end', () async {
    final lease = await ScopedFileAccess.hold('/music/b', holder: ScopedAccessHolder.sharing);
    await lease.release();
    await lease.release();
    expect(hostApi.ends, 1);
  });

  test('不同 holder 各自记账，互不影响', () async {
    await ScopedFileAccess.hold('/music/a', holder: ScopedAccessHolder.scanner);
    await ScopedFileAccess.hold('/music/a', holder: ScopedAccessHolder.sharing);
    expect(hostApi.begins, 2);

    await ScopedFileAccess.releaseHolder(ScopedAccessHolder.sharing);
    expect(hostApi.ends, 1);
    expect(ScopedFileAccess.isHeld('/music/a', holder: ScopedAccessHolder.scanner), isTrue);
  });

  test('并发申请同一目录也只 begin 一次', () async {
    await Future.wait([
      ScopedFileAccess.hold('/music/a', holder: ScopedAccessHolder.sharing),
      ScopedFileAccess.hold('/music/a', holder: ScopedAccessHolder.sharing),
      ScopedFileAccess.hold('/music/a', holder: ScopedAccessHolder.sharing),
    ]);
    expect(hostApi.begins, 1);
  });

  test('路径写法不同视为同一目录', () async {
    await ScopedFileAccess.hold('/music/a', holder: ScopedAccessHolder.sharing);
    await ScopedFileAccess.hold('/music/./a/', holder: ScopedAccessHolder.sharing);
    expect(hostApi.begins, 1);
  });

  test('withWriteAccess 成对下发 begin/end', () async {
    final result = await ScopedFileAccess.withWriteAccess(<String>[
      '/music/a.mp3',
    ], () async => 42);

    expect(result, 42);
    expect(hostApi.begins, 1);
    expect(hostApi.ends, 1);
  });

  test('withWriteAccess 内部抛错也会释放', () async {
    await expectLater(
      ScopedFileAccess.withWriteAccess(<String>['/music/a.mp3'], () async {
        throw StateError('boom');
      }),
      throwsStateError,
    );
    expect(hostApi.begins, 1);
    expect(hostApi.ends, 1);
  });

  group('AppleScopedFileAccessBackend with FakeHostApi', () {
    test('首次 begin 失败时会先 registerPersistent 再重试 begin', () async {
      var attempts = 0;
      hostApi.onBegin = (path, holder) {
        attempts++;
        return attempts > 1;
      };
      final backend = AppleScopedFileAccessBackend(
        hostApi: hostApi,
        isIOSOverride: true,
      );

      final lease = await backend.hold('/ext/music', holder: ScopedAccessHolder.scanner);
      expect(lease.granted, isTrue);
      expect(hostApi.calls, [
        'begin:scanner:/ext/music',
        'register:/ext/music',
        'begin:scanner:/ext/music',
      ]);

      await backend.release('/ext/music', holder: ScopedAccessHolder.scanner);
      expect(hostApi.calls.last, 'end:scanner:/ext/music');
      expect(backend.isHeld('/ext/music', holder: ScopedAccessHolder.scanner), isFalse);
    });

    test('pickDirectory 区分取消与 denied', () async {
      final backend = AppleScopedFileAccessBackend(
        hostApi: hostApi,
        isIOSOverride: true,
      );

      hostApi.onPick = () => AppleDirectoryPickResult();
      final cancelled = await backend.pickDirectory();
      expect(cancelled.path, isNull);
      expect(cancelled.accessDenied, isFalse);

      hostApi.onPick = () => AppleDirectoryPickResult(denied: true);
      final denied = await backend.pickDirectory();
      expect(denied.path, isNull);
      expect(denied.accessDenied, isTrue);

      hostApi.onPick = () => AppleDirectoryPickResult(path: '/ext/Music');
      final picked = await backend.pickDirectory();
      expect(picked.path, '/ext/Music');
      expect(picked.accessDenied, isFalse);
    });

    test('withReadAccessMany 只释放真正 begin 成功的路径', () async {
      hostApi.onBegin = (path, _) => path != '/sandbox/local.mp3';
      final backend = AppleScopedFileAccessBackend(
        hostApi: hostApi,
        isIOSOverride: true,
      );

      await backend.withReadAccessMany(
        ['/sandbox/local.mp3', '/ext/remote.flac'],
        (_) async {},
      );
      expect(hostApi.calls, [
        'begin:reader:/sandbox/local.mp3',
        'begin:reader:/ext/remote.flac',
        'end:reader:/ext/remote.flac',
      ]);
    });

    test('revokeGrant 会清理持久授权并移除活跃租约登记', () async {
      final backend = AppleScopedFileAccessBackend(
        hostApi: hostApi,
        isIOSOverride: true,
      );

      await backend.registerPersistentGrant('/ext/folder');
      expect(await backend.hasPersistentGrant('/ext/folder'), isTrue);

      await backend.hold('/ext/folder', holder: ScopedAccessHolder.scanner);
      expect(backend.isHeld('/ext/folder', holder: ScopedAccessHolder.scanner), isTrue);

      await backend.revokeGrant('/ext/folder');
      expect(await backend.hasPersistentGrant('/ext/folder'), isFalse);
      expect(backend.isHeld('/ext/folder', holder: ScopedAccessHolder.scanner), isFalse);
    });

    test('/private/var 与 /var 路径规范化后命中同一租约并可互换释放', () async {
      final backend = AppleScopedFileAccessBackend(
        hostApi: hostApi,
        isIOSOverride: true,
      );

      await backend.hold(
        '/private/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
        holder: ScopedAccessHolder.playback,
      );
      await backend.hold(
        '/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
        holder: ScopedAccessHolder.playback,
      );

      expect(
        hostApi.begins,
        1,
        reason: '/private/var 与 /var 应规范化为同一键，去重命中不重复 begin',
      );
      expect(
        backend.isHeld(
          '/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
          holder: ScopedAccessHolder.playback,
        ),
        isTrue,
      );

      await backend.release(
        '/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
        holder: ScopedAccessHolder.playback,
      );
      expect(
        backend.isHeld(
          '/private/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
          holder: ScopedAccessHolder.playback,
        ),
        isFalse,
      );
      expect(
        hostApi.calls.last,
        'end:playback:/var/mobile/Containers/Shared/AppGroup/TEST/Music/a.flac',
      );
    });

    test('revokeGrant 会级联释放目录下全部子文件租约', () async {
      final backend = AppleScopedFileAccessBackend(
        hostApi: hostApi,
        isIOSOverride: true,
      );

      await backend.hold(
        '/var/mobile/Music',
        holder: ScopedAccessHolder.scanner,
      );
      await backend.hold(
        '/private/var/mobile/Music/sub/a.flac',
        holder: ScopedAccessHolder.playback,
      );

      await backend.revokeGrant('/var/mobile/Music');

      expect(
        backend.isHeld(
          '/var/mobile/Music',
          holder: ScopedAccessHolder.scanner,
        ),
        isFalse,
      );
      expect(
        backend.isHeld(
          '/var/mobile/Music/sub/a.flac',
          holder: ScopedAccessHolder.playback,
        ),
        isFalse,
      );
      expect(
        hostApi.calls,
        containsAll(<String>[
          'end:scanner:/var/mobile/Music',
          'end:playback:/var/mobile/Music/sub/a.flac',
          'forget:/var/mobile/Music',
        ]),
      );
    });

    test('pickFiles 转发扩展名与多选参数', () async {
      List<String>? capturedExt;
      bool? capturedMulti;
      hostApi.onPickFiles = (ext, multi) {
        capturedExt = ext;
        capturedMulti = multi;
        return <String>['/ext/a.flac', '/ext/b.mp3'];
      };

      final iosBackend = AppleScopedFileAccessBackend(
        hostApi: hostApi,
        isIOSOverride: true,
      );
      final picked = await iosBackend.pickFiles(
        extensions: const ['flac', 'mp3'],
        allowMultiple: true,
      );
      expect(picked, <String>['/ext/a.flac', '/ext/b.mp3']);
      expect(capturedExt, const <String>['flac', 'mp3']);
      expect(capturedMulti, isTrue);
    });
  });
}
