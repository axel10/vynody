import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:vynody/player/metadata/metadata_database.dart';

/// 根目录归属查询以 song_roots 为准：重叠根、删根、无归属歌曲、远程 URI。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory supportDirectory;
  final db = MetadataDatabase();

  setUpAll(() async {
    supportDirectory = await Directory.systemTemp.createTemp(
      'song_roots_query_',
    );
    PathProviderPlatform.instance = _TestPathProviderPlatform(
      supportPath: supportDirectory.path,
    );
    await db.ensureOpen();
  });

  tearDownAll(() async {
    try {
      if (await supportDirectory.exists()) {
        await supportDirectory.delete(recursive: true);
      }
    } catch (_) {}
  });

  test('overlapping roots: a song bound to both is listed under each, once', () async {
    final parentRoot = p.normalize('${supportDirectory.path}/parent');
    final childRoot = p.normalize('$parentRoot/child');
    final shared = p.normalize('$childRoot/shared.mp3');
    final parentOnly = p.normalize('$parentRoot/parent.mp3');

    await db.insertOrUpdateSongsMerged([
      SongMetadata(path: shared, title: 'Shared', artist: 'A', album: 'B', duration: 100),
      SongMetadata(path: parentOnly, title: 'Parent', artist: 'A', album: 'B', duration: 200),
    ]);
    await db.bindSongsToRootBatch([shared, parentOnly], parentRoot);
    await db.bindSongsToRootBatch([shared], childRoot);

    // 父根：两首都有归属；子根：只有 shared。EXISTS 不会产生重复行。
    expect(
      (await db.getSongsUnderPath(parentRoot)).map((s) => s.path).toList()
        ..sort(),
      equals([parentOnly, shared]..sort()),
    );
    expect(
      (await db.getSongsUnderPath(childRoot)).map((s) => s.path),
      equals([shared]),
    );
    expect(await db.getSongCountUnderPath(parentRoot), 2);
    expect(await db.getSongDurationUnderPath(parentRoot), 300);
    expect(await db.getSongCountUnderPath(childRoot), 1);
  });

  test('unbinding one root keeps the song visible under the other', () async {
    final parentRoot = p.normalize('${supportDirectory.path}/unbind_parent');
    final childRoot = p.normalize('$parentRoot/child');
    final shared = p.normalize('$childRoot/shared.mp3');

    await db.insertOrUpdateSongsMerged([
      SongMetadata(path: shared, title: 'Shared', artist: 'A', album: 'B', duration: 100),
    ]);
    await db.bindSongsToRootBatch([shared], parentRoot);
    await db.bindSongsToRootBatch([shared], childRoot);

    await db.unbindRootPaths([parentRoot]);

    // 子根仍有绑定，歌照常在；歌本身也不被删（sweepOrphanSongs 的语义）。
    expect((await db.getSongsUnderPath(childRoot)).map((s) => s.path), equals([shared]));
    expect(await db.getSongMetadata(shared), isNotNull);
  });

  test('unbound songs stay out of root trees but remain addressable by path', () async {
    final root = p.normalize('${supportDirectory.path}/orphan_root');
    final bound = p.normalize('$root/bound.mp3');
    final orphan = p.normalize('$root/orphan.mp3');

    await db.insertOrUpdateSongsMerged([
      SongMetadata(path: bound, title: 'Bound', artist: 'A', album: 'B', duration: 100),
      SongMetadata(path: orphan, title: 'Orphan', artist: 'A', album: 'B', duration: 200),
    ]);
    await db.bindSongsToRootBatch([bound], root);

    expect((await db.getSongsUnderPath(root)).map((s) => s.path), equals([bound]));
    expect(await db.getSongCountUnderPath(root), 1);
    expect(await db.getSongDurationUnderPath(root), 100);
    // 播放列表/队列按路径取，无归属歌仍可取到。
    expect(await db.getSongMetadata(orphan), isNotNull);
  });

  test('remote virtual URIs keep the LIKE path, independent of song_roots', () async {
    const rootUri = 'webdav://srv_roots_test/music';
    const remoteSong = 'webdav://srv_roots_test/music/track.mp3';

    await db.insertOrUpdateSong(
      SongMetadata(
        path: remoteSong,
        title: 'Remote',
        artist: 'A',
        album: 'B',
        sourceFlags: SongSourceFlags.remote,
      ),
    );

    expect(
      (await db.getSongsUnderPath(rootUri)).map((s) => s.path),
      contains(remoteSong),
    );
  });
}

class _TestPathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _TestPathProviderPlatform({required this.supportPath});

  final String supportPath;

  @override
  Future<String?> getApplicationSupportPath() async => supportPath;
}
