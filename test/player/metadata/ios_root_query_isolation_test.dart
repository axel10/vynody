import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';

/// 自身 Documents 根目录的查询不得捞进其他 app 容器里同名的 Documents 目录。
/// 旧实现用 '%/Containers/Data/Application/%/Documents%' 做兜底，UUID 位置是
/// 通配符，会把别的容器当成自己的根目录后代。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const currentUuid = '5D7F457D-7E29-4215-8F05-4DE61EA288DF';
  const otherUuid = 'E8692E25-9823-4AC2-ADD3-D09B3108324B';
  final ownRoot =
      '/var/mobile/Containers/Data/Application/$currentUuid/Documents';
  final foreignRoot =
      '/var/mobile/Containers/Data/Application/$otherUuid/Documents';
  final ownSong = '$ownRoot/own.flac';
  final foreignSong = '$foreignRoot/foreign.flac';

  late Directory supportDirectory;
  final db = MetadataDatabase();

  setUpAll(() async {
    supportDirectory = await Directory.systemTemp.createTemp(
      'ios_root_query_isolation_',
    );
    PathProviderPlatform.instance = _TestPathProviderPlatform(
      supportPath: supportDirectory.path,
    );
    // 让路径解析器把 ownRoot 识别为「当前沙盒的 Documents」，这是旧兜底生效的前提。
    ScannerPathUtils.setIosSandboxDirs(
      docDir: ownRoot,
      libDir: '/var/mobile/Containers/Data/Application/$currentUuid/'
          'Library/Application Support',
    );
    await db.ensureOpen();
    await db.insertOrUpdateSongsMerged([
      SongMetadata(
        path: ownSong,
        title: 'Own',
        artist: 'Artist',
        album: 'Album',
        duration: 1000,
      ),
      SongMetadata(
        path: foreignSong,
        title: 'Foreign',
        artist: 'Artist',
        album: 'Album',
        duration: 2000,
      ),
    ]);
    // 第二阶段起，归属以 song_roots 为准；不绑定的歌不会进入任何根目录树。
    await db.bindSongsToRootBatch([ownSong], ownRoot);
    await db.bindSongsToRootBatch([foreignSong], foreignRoot);
  });

  tearDownAll(() async {
    try {
      if (await supportDirectory.exists()) {
        await supportDirectory.delete(recursive: true);
      }
    } catch (_) {}
  });

  test('root queries never borrow songs from another app container', () async {
    // 先证明测试场景本身会命中旧的宽泛 LIKE，否则下面的断言是空保护。
    final borrowedRows = await MetadataDriftDatabase.instance
        .customSelect(
          'SELECT path FROM songs WHERE path LIKE ?',
          variables: [
            Variable<String>('%/Containers/Data/Application/%/Documents%'),
          ],
        )
        .get();
    expect(
      borrowedRows.map((row) => row.read<String>('path')),
      contains(foreignSong),
    );

    expect(
      (await db.getSongsUnderPath(ownRoot)).map((song) => song.path),
      equals([ownSong]),
    );
    expect(
      (await db.getSongsUnderPath(foreignRoot)).map((song) => song.path),
      equals([foreignSong]),
    );
    expect(await db.getSongCountUnderPath(ownRoot), 1);
    expect(await db.getSongDurationUnderPath(ownRoot), 1000);

    // 旧实现下，查一个不存在的自身路径会被兜底匹配到别的容器歌曲。
    expect(await db.getSongMetadata('$ownRoot/missing.flac'), isNull);
    expect(await db.getSongMetadata(ownSong), isNotNull);
    expect(await db.getSongMetadata(foreignSong), isNotNull);
  });
}

class _TestPathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _TestPathProviderPlatform({required this.supportPath});

  final String supportPath;

  @override
  Future<String?> getApplicationSupportPath() async => supportPath;
}
