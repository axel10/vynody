import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/remote/clients/webdav_client.dart';
import 'package:vynody/player/remote/proxy/local_stream_proxy.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/services/remote_directory_scanner.dart';
import 'package:vynody/player/remote/services/remote_scan_root.dart';
import 'package:vynody/player/scanner/scanner_service.dart';

class _TestPathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _TestPathProviderPlatform(this.supportPath);

  final String supportPath;

  @override
  Future<String?> getApplicationSupportPath() async => supportPath;
}

class _ThrowingRemoteDirectoryClient implements RemoteDirectoryClient {
  _ThrowingRemoteDirectoryClient(this.tree, this.failingDirs);

  final Map<String, List<WebDavFile>> tree;
  final Set<String> failingDirs;

  @override
  Future<List<WebDavFile>> listFiles(String path) async {
    if (failingDirs.contains(path)) {
      throw const SocketException('Temporary network error');
    }
    return tree[path] ?? const [];
  }
}

class _FakeAudioService extends Fake implements AudioService {
  final List<List<String>> purgedRootPathBatches = [];

  @override
  Future<void> purgeSongsFromQueue({
    Iterable<String>? paths,
    Iterable<String>? rootPaths,
  }) async {
    purgedRootPathBatches.add((rootPaths ?? const <String>[]).toList());
  }
}

class _FakeScannerService extends Fake
    with ChangeNotifier
    implements ScannerService {
  @override
  void setRemoteRoots(Iterable<RemoteScanRoot> roots) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RemoteServer.decodeList', () {
    test('skips corrupted items instead of dropping the whole list', () {
      final raw = jsonEncode([
        {
          'id': 'srv_ok_1',
          'name': 'Navidrome',
          'type': 'navidrome',
          'url': 'https://a.example.com',
          'username': 'alice',
          'maxBitRate': 320.0,
          'createdAt': '2026-01-01T00:00:00.000Z',
        },
        {'name': 'Missing ID'},
        'not-a-map',
        {
          'id': '',
          'name': 'Empty ID',
        },
        {
          'id': 'srv_ok_2',
          'name': 'Emby',
          'type': 'emby',
          'url': 'https://b.example.com',
          'username': 'bob',
          'createdAt': '2026-01-02T00:00:00.000Z',
        },
      ]);

      final servers = RemoteServer.decodeList(raw);
      expect(servers.map((s) => s.id).toList(), ['srv_ok_1', 'srv_ok_2']);
      expect(servers.first.maxBitRate, 320);
      expect(servers.last.type, RemoteServerType.emby);
    });
  });

  group('LocalStreamProxy', () {
    tearDown(() async {
      await LocalStreamProxy.instance.stop();
    });

    test('ensureStarted deduplicates concurrent startups', () async {
      final ports = await Future.wait([
        LocalStreamProxy.instance.ensureStarted(),
        LocalStreamProxy.instance.ensureStarted(),
        LocalStreamProxy.instance.ensureStarted(),
      ]);
      expect(ports.toSet().length, 1);
      expect(ports.first, greaterThan(0));
    });

    test('parseByteRange handles standard, suffix, case, and invalid ranges', () {
      // Standard closed range
      expect(
        LocalStreamProxy.parseByteRange('bytes=0-9', 100),
        (start: 0, end: 9),
      );
      // Case-insensitive unit
      expect(
        LocalStreamProxy.parseByteRange('BYTES=10-19', 100),
        (start: 10, end: 19),
      );
      // Open-ended range
      expect(
        LocalStreamProxy.parseByteRange('bytes=90-', 100),
        (start: 90, end: 99),
      );
      // Clamped end
      expect(
        LocalStreamProxy.parseByteRange('bytes=95-200', 100),
        (start: 95, end: 99),
      );
      // Suffix range (last 10 bytes)
      expect(
        LocalStreamProxy.parseByteRange('bytes=-10', 100),
        (start: 90, end: 99),
      );
      // Suffix larger than file size
      expect(
        LocalStreamProxy.parseByteRange('bytes=-500', 100),
        (start: 0, end: 99),
      );
      // Multiple ranges fall back to full content (null)
      expect(
        LocalStreamProxy.parseByteRange('bytes=0-1, 2-3', 100),
        isNull,
      );
      // Invalid / out-of-bounds ranges return (-1, -1)
      expect(
        LocalStreamProxy.parseByteRange('bytes=abc-10', 100),
        (start: -1, end: -1),
      );
      expect(
        LocalStreamProxy.parseByteRange('bytes=100-110', 100),
        (start: -1, end: -1),
      );
      expect(
        LocalStreamProxy.parseByteRange('bytes=20-10', 100),
        (start: -1, end: -1),
      );
      expect(
        LocalStreamProxy.parseByteRange('bytes=-0', 100),
        (start: -1, end: -1),
      );
      expect(
        LocalStreamProxy.parseByteRange('bytes=0-1', 0),
        (start: -1, end: -1),
      );
    });
  });

  group('RemoteDirectoryScanner P0 regressions', () {
    late Directory supportDir;
    late MetadataDatabase db;
    late _FakeAudioService fakeAudio;
    late _FakeScannerService fakeScanner;

    final server = RemoteServer(
      id: 'srv_p0_1',
      name: 'NAS P0',
      type: RemoteServerType.webdav,
      url: 'https://nas.example.com/dav',
      username: 'alice',
      createdAt: DateTime.utc(2026, 1, 1),
    );

    RemoteScanRoot makeRoot() => RemoteScanRoot(
          id: RemoteScanRoot.generateId(server.id, '/Music'),
          serverId: server.id,
          serverType: server.type,
          serverName: server.name,
          remotePath: '/Music',
          virtualUri: RemoteScanRoot.generateVirtualUri(server, '/Music'),
          addedAt: 1700000000000,
        );

    setUpAll(() async {
      supportDir = await Directory.systemTemp.createTemp('remote_p0_test_');
      PathProviderPlatform.instance = _TestPathProviderPlatform(supportDir.path);
      db = MetadataDatabase();
      await db.ensureOpen();
    });

    tearDownAll(() async {
      try {
        if (await supportDir.exists()) {
          await supportDir.delete(recursive: true);
        }
      } catch (_) {}
    });

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      fakeAudio = _FakeAudioService();
      fakeScanner = _FakeScannerService();
    });

    test('removeServerFromDatabase purges emby:// root URI as well', () async {
      final container = ProviderContainer(
        overrides: [
          audioServiceProvider.overrideWithValue(fakeAudio),
          scannerServiceProvider.overrideWith((_) => fakeScanner),
        ],
      );
      addTearDown(container.dispose);

      final scanner = RemoteDirectoryScanner(
        container.read(Provider((ref) => ref)),
        database: db,
      );
      await scanner.removeServerFromDatabase('srv_emby_1');

      final purgedRoots = fakeAudio.purgedRootPathBatches.expand((e) => e).toSet();
      expect(purgedRoots, contains('emby://srv_emby_1'));
      expect(purgedRoots, contains('jellyfin://srv_emby_1'));
      expect(purgedRoots, contains('subsonic://srv_emby_1'));
      expect(purgedRoots, contains('webdav://srv_emby_1'));
      expect(purgedRoots, contains('smb://srv_emby_1'));
    });

    test('skips orphan deletion when a subdirectory listing fails', () async {
      final root = makeRoot();
      final existingUri = '${root.virtualUri}/sub/keep.flac';
      await db.insertOrUpdateSong(
        SongMetadata(
          path: existingUri,
          title: 'Keep Me',
          artist: 'Artist',
          album: 'Album',
          lastModifiedTime: 1000,
          metadataTextScanned: 1,
          metadataImgScanned: 1,
          sourceFlags: SongSourceFlags.remote,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );

      final container = ProviderContainer(
        overrides: [
          audioServiceProvider.overrideWithValue(fakeAudio),
          scannerServiceProvider.overrideWith((_) => fakeScanner),
        ],
      );
      addTearDown(container.dispose);

      await container.read(remoteScanRootsProvider.notifier).addRoot(root);

      final scanner = RemoteDirectoryScanner(
        container.read(Provider((ref) => ref)),
        database: db,
        clientFactory: (_, __) => _ThrowingRemoteDirectoryClient(
          {
            '/Music': [
              WebDavFile(
                name: 'sub',
                path: '/Music/sub',
                isDirectory: true,
                contentLength: 0,
              ),
            ],
          },
          {'/Music/sub'},
        ),
        batchMetadataProcessor: ({
          required files,
          required server,
          required password,
          concurrency = 3,
          isCancelled,
          onFileStart,
          onMetadataLoaded,
        }) async {},
      );

      await scanner.scanRoot(server: server, password: '', root: root);

      final remaining = await db.getSongsUnderPath(root.virtualUri);
      expect(remaining.map((s) => s.path), contains(existingUri));
    });
  });
}
