import 'package:flutter_test/flutter_test.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:scoped_file_access/testing.dart';

/// Apple 沙盒路径解析（陈旧容器 UUID 修复）的行为测试。
///
/// 这些用例原本测的是 vynody 侧的 `IosPathManager`，该类已删除——它的实现
/// 与插件里的 `AppleSandboxPathResolver` 是同一份逻辑。现在改为直接测
/// 插件的公开入口 `ScopedFileAccess.resolvePathSync`，避免两处实现再次分叉。
void main() {
  group('Apple sandbox path resolution', () {
    const currentDoc =
        '/private/var/mobile/Containers/Data/Application/'
        '11111111-2222-3333-4444-555555555555/Documents';
    const currentLib =
        '/private/var/mobile/Containers/Data/Application/'
        '11111111-2222-3333-4444-555555555555/Library';
    const externalRoot =
        '/private/var/mobile/Containers/Shared/AppGroup/GROUP-UUID/'
        'File Provider Storage/Music';

    // resolvePathSync 收尾会做 Apple 路径归一（去掉 /private 前缀），
    // 所以期望值统一用 /var/... 形式。
    const currentDocResolved =
        '/var/mobile/Containers/Data/Application/'
        '11111111-2222-3333-4444-555555555555/Documents';
    const currentLibResolved =
        '/var/mobile/Containers/Data/Application/'
        '11111111-2222-3333-4444-555555555555/Library';

    setUp(() {
      ScopedFileAccess.setBackendForTest(AppleScopedFileAccessBackend());
      ScopedFileAccess.configureSandbox(
        docDir: currentDoc,
        libDir: currentLib,
        externalRoots: <String>[externalRoot],
        historicalSandboxUuids: <String>['OLD-UUID-9999'],
      );
    });

    tearDown(() => ScopedFileAccess.setBackendForTest(null));

    test('File Provider Storage 永远不会被改写进当前沙盒', () {
      const fileProviderSong =
          '/private/var/mobile/Containers/Shared/AppGroup/AAAA-BBBB/'
          'File Provider Storage/Documents/song.mp3';

      expect(
        ScopedFileAccess.resolvePathSync(fileProviderSong),
        equals(
          '/var/mobile/Containers/Shared/AppGroup/AAAA-BBBB/'
          'File Provider Storage/Documents/song.mp3',
        ),
      );
    });

    test('内部 Documents 的陈旧 UUID 被修复到当前容器', () {
      const staleInternalSong =
          '/private/var/mobile/Containers/Data/Application/OLD-UUID-9999/'
          'Documents/Artist/Album/song.flac';

      expect(
        ScopedFileAccess.resolvePathSync(staleInternalSong),
        equals('$currentDocResolved/Artist/Album/song.flac'),
      );
    });

    test('缩略图路径解析到当前 Library', () {
      const staleThumb =
          '/private/var/mobile/Containers/Data/Application/OLD-UUID-9999/'
          'Library/thumbnails/hash123.jpg';

      expect(
        ScopedFileAccess.resolvePathSync(staleThumb),
        equals('$currentLibResolved/thumbnails/hash123.jpg'),
      );
    });

    test('已注册的外部根不被改写', () {
      const externalSong = '$externalRoot/song.mp3';

      expect(
        ScopedFileAccess.resolvePathSync(externalSong),
        equals(
          '/var/mobile/Containers/Shared/AppGroup/GROUP-UUID/'
          'File Provider Storage/Music/song.mp3',
        ),
      );
    });

    test('非 file URI 原样返回', () {
      const webdavUri = 'http://192.168.1.100:8080/music.mp3';
      expect(
        ScopedFileAccess.resolvePathSync(webdavUri),
        equals(webdavUri),
      );
    });

    test('未知容器的 UUID 不被改写', () {
      const unknownSong =
          '/private/var/mobile/Containers/Data/Application/UNKNOWN-APP-UUID/'
          'Documents/track.mp3';

      expect(
        ScopedFileAccess.resolvePathSync(unknownSong),
        equals(
          '/var/mobile/Containers/Data/Application/UNKNOWN-APP-UUID/'
          'Documents/track.mp3',
        ),
      );
    });

    test('动态注册的历史 UUID 之后可被识别并修复', () {
      const newlyDiscoveredSong =
          '/var/mobile/Containers/Data/Application/DISCOVERED-UUID-5555/'
          'Documents/song.m4a';

      // 注册前：未知容器，视为外部，不改写
      expect(
        ScopedFileAccess.resolvePathSync(newlyDiscoveredSong),
        equals(newlyDiscoveredSong),
      );

      ScopedFileAccess.addHistoricalSandboxUuids(<String>[
        'DISCOVERED-UUID-5555',
      ]);

      expect(
        ScopedFileAccess.resolvePathSync(newlyDiscoveredSong),
        equals('$currentDocResolved/song.m4a'),
      );
    });

    test('模拟器容器路径同样支持历史 UUID 修复', () {
      const simSong =
          '/Users/test/Library/Developer/CoreSimulator/Devices/DEV-1/data/'
          'Containers/Data/Application/OLD-UUID-9999/Documents/album/track.mp3';

      expect(
        ScopedFileAccess.resolvePathSync(simSong),
        equals('$currentDocResolved/album/track.mp3'),
      );
    });
  });
}
