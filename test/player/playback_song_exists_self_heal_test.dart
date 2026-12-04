import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:scoped_file_access/testing.dart';
import 'package:vynody/player/audio/playback_session_manager.dart';

/// 只关心「探测失败后有没有重新申请作用域」这一条链路，
/// 其余 host api 方法用默认实现（真实 channel）即可，测试不会走到。
class _ScopeProbeHostApi extends AppleFileAccessHostApi {
  _ScopeProbeHostApi({this.refreshResult = true});

  final bool refreshResult;
  final List<String> calls = <String>[];
  int beginCount = 0;
  int refreshCount = 0;

  @override
  Future<bool> beginScopedAccess(String path, AppleAccessHolder holderEnum) async {
    final holder = ScopedAccessHolder.fromWire(holderEnum).id;
    beginCount++;
    calls.add('begin:$holder:$path');
    return true;
  }

  @override
  Future<void> endScopedAccess(String path, AppleAccessHolder holderEnum) async {
    final holder = ScopedAccessHolder.fromWire(holderEnum).id;
    calls.add('end:$holder:$path');
  }

  @override
  Future<bool> forceRefreshScope(String path) async {
    refreshCount++;
    calls.add('forceRefresh:$path');
    return refreshResult;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final applePlatform = Platform.isIOS || Platform.isMacOS;

  late _ScopeProbeHostApi gateway;

  void bindBackend(_ScopeProbeHostApi api) {
    gateway = api;
    ScopedFileAccess.setBackendForTest(
      AppleScopedFileAccessBackend(hostApi: gateway, isIOSOverride: true),
    );
  }

  tearDown(() => ScopedFileAccess.setBackendForTest(null));

  group('播放前存在性探测的失权自愈', () {
    test('探测失败时先刷新作用域，再判缺失', () async {
      bindBackend(_ScopeProbeHostApi());
      final missing = p.join(
        Directory.systemTemp.path,
        'vynody_scope_heal_missing_'
            '${DateTime.now().microsecondsSinceEpoch}.flac',
      );

      final exists = await PlaybackSessionManager.songExists(missing);

      expect(exists, isFalse);
      expect(
        gateway.refreshCount,
        1,
        reason: 'false 之后必须重新解析书签并 startAccessing 一次，'
            '否则失权会被当成文件丢失，上层会把歌标记缺失甚至从曲库移除',
      );
    }, skip: !applePlatform);

    test('刷新失败时不再做第二次探测，直接判缺失', () async {
      bindBackend(_ScopeProbeHostApi(refreshResult: false));
      final missing = p.join(
        Directory.systemTemp.path,
        'vynody_scope_heal_refresh_failed_'
            '${DateTime.now().microsecondsSinceEpoch}.flac',
      );

      final exists = await PlaybackSessionManager.songExists(missing);

      expect(exists, isFalse);
      expect(gateway.refreshCount, 1);
      expect(gateway.beginCount, 1, reason: '刷新失败后不应再重复申请读租约');
    }, skip: !applePlatform);

    test('文件真实存在时不做多余的作用域刷新', () async {
      bindBackend(_ScopeProbeHostApi());
      final dir = await Directory.systemTemp.createTemp('vynody_scope_heal_');
      addTearDown(() async {
        if (await dir.exists()) await dir.delete(recursive: true);
      });
      final file = File(p.join(dir.path, 'ok.flac'));
      await file.writeAsBytes(<int>[0]);

      final exists = await PlaybackSessionManager.songExists(file.path);

      expect(exists, isTrue);
      expect(gateway.refreshCount, 0);
    }, skip: !applePlatform);
  });
}
