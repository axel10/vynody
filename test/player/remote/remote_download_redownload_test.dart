import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/services/remote_download_service.dart';
import 'package:vynody/player/scanner/scanner_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/sharing/sharing_riverpod.dart';
import 'package:vynody/player/sharing/sharing_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final audioBytes = <int>[
    0xFF,
    0xFB,
    0x90,
    0x00,
    ...List<int>.filled(2048, 0x11),
  ];

  late Directory tempDir;
  late Directory downloadDir;

  setUp(() async {
    HttpOverrides.global = null;
    tempDir = await Directory.systemTemp.createTemp('vynody_redownload_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir);
    downloadDir = Directory(p.join(tempDir.path, 'downloads'));
    await downloadDir.create(recursive: true);
  });

  tearDown(() async {
    try {
      await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  Future<
      ({
        ProviderContainer container,
        _FakeAudioServer fake,
        RemoteServer server,
      })> bootstrap() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs)
      ..lanSharingFolderPath = downloadDir.path;

    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settings),
        sharingServiceProvider.overrideWith((ref) {
          final sharing = _StubSharingService(ref)..forcedPath = downloadDir.path;
          return sharing;
        }),
        scannerServiceProvider.overrideWith((ref) => _StubScannerService()),
      ],
    );

    final fake = await _FakeAudioServer.start(audioBytes);
    final server = RemoteServer(
      id: 'srv_redl',
      name: 'Navidrome',
      type: RemoteServerType.subsonic,
      url: 'http://127.0.0.1:${fake.server.port}',
      username: 'alice',
      createdAt: DateTime.now(),
    );
    return (container: container, fake: fake, server: server);
  }

  MusicFile song(String id) => MusicFile(
        path: 'subsonic://srv_redl/$id',
        name: 'Song.mp3',
        title: 'Song',
        artist: 'Artist',
        album: 'Album',
        trackNumber: 1,
      );

  test('已完成任务：本地文件仍在时跳过重复下载', () async {
    final (:container, :fake, :server) = await bootstrap();
    addTearDown(() async {
      await fake.stop();
      container.dispose();
    });

    final notifier = container.read(remoteDownloadTasksProvider.notifier);
    final first = await notifier.enqueue(
      RemoteDownloadRequest(
        server: server,
        password: 'pw',
        songs: [song('tr_keep')],
      ),
    );
    final firstDone = await _waitForTerminal(container, first.single.id);
    expect(firstDone.status, RemoteDownloadStatus.completed);
    expect(File(firstDone.targetPath).existsSync(), isTrue);
    expect(fake.downloadHits, 1);

    final second = await notifier.enqueue(
      RemoteDownloadRequest(
        server: server,
        password: 'pw',
        songs: [song('tr_keep')],
      ),
    );
    expect(second.single.status, RemoteDownloadStatus.completed);
    expect(fake.downloadHits, 1);
  });

  test('已完成任务：本地文件被外部删除后，再次入队会重新下载', () async {
    final (:container, :fake, :server) = await bootstrap();
    addTearDown(() async {
      await fake.stop();
      container.dispose();
    });

    final notifier = container.read(remoteDownloadTasksProvider.notifier);
    final first = await notifier.enqueue(
      RemoteDownloadRequest(
        server: server,
        password: 'pw',
        songs: [song('tr_deleted')],
      ),
    );
    final firstDone = await _waitForTerminal(container, first.single.id);
    expect(firstDone.status, RemoteDownloadStatus.completed);
    expect(fake.downloadHits, 1);

    // 模拟用户在系统文件 app 里删除了已下载专辑目录。
    final targetFile = File(firstDone.targetPath);
    await targetFile.parent.delete(recursive: true);
    expect(targetFile.existsSync(), isFalse);

    final second = await notifier.enqueue(
      RemoteDownloadRequest(
        server: server,
        password: 'pw',
        songs: [song('tr_deleted')],
      ),
    );
    final secondDone = await _waitForTerminal(container, second.single.id);
    expect(secondDone.status, RemoteDownloadStatus.completed);
    expect(fake.downloadHits, 2);
    expect(targetFile.existsSync(), isTrue);
    expect(targetFile.readAsBytesSync(), audioBytes);
  });

  test('已完成任务：目标路径变更且新路径无文件时，按新路径重新下载', () async {
    final (:container, :fake, :server) = await bootstrap();
    addTearDown(() async {
      await fake.stop();
      container.dispose();
    });

    final notifier = container.read(remoteDownloadTasksProvider.notifier);
    final first = await notifier.enqueue(
      RemoteDownloadRequest(
        server: server,
        password: 'pw',
        songs: [song('tr_moved')],
        layout: RemoteDownloadLayout.album,
      ),
    );
    final firstDone = await _waitForTerminal(container, first.single.id);
    expect(firstDone.status, RemoteDownloadStatus.completed);
    expect(fake.downloadHits, 1);

    final second = await notifier.enqueue(
      RemoteDownloadRequest(
        server: server,
        password: 'pw',
        songs: [song('tr_moved')],
        layout: RemoteDownloadLayout.playlist,
        collectionFolder: 'My Mix',
      ),
    );
    expect(second.single.targetPath, isNot(firstDone.targetPath));
    final secondDone = await _waitForTerminal(container, second.single.id);
    expect(secondDone.status, RemoteDownloadStatus.completed);
    expect(fake.downloadHits, 2);
    expect(File(secondDone.targetPath).existsSync(), isTrue);
  });
}

RemoteDownloadTask _findTask(ProviderContainer container, String id) =>
    container.read(remoteDownloadTasksProvider).firstWhere((t) => t.id == id);

Future<RemoteDownloadTask> _waitForTerminal(
  ProviderContainer container,
  String id,
) async {
  for (var i = 0; i < 600; i++) {
    final task = _findTask(container, id);
    if (task.status == RemoteDownloadStatus.completed ||
        task.status == RemoteDownloadStatus.failed ||
        task.status == RemoteDownloadStatus.cancelled) {
      return task;
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  final stuck = _findTask(container, id);
  fail('Task $id stuck in ${stuck.status} (error: ${stuck.error})');
}

class _FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _FakePathProviderPlatform(this.tempDir);

  final Directory tempDir;

  @override
  Future<String?> getTemporaryPath() async => tempDir.path;

  @override
  Future<String?> getApplicationSupportPath() async => tempDir.path;

  @override
  Future<String?> getApplicationDocumentsPath() async => tempDir.path;
}

class _StubScannerService extends ScannerService {
  _StubScannerService() : super(autoInitialize: false);

  @override
  Future<RootPathAddResult> addRootPath(
    String path, {
    String? persistentDocumentId,
  }) async {
    return const RootPathAddResult(RootPathAddStatus.added);
  }
}

class _StubSharingService extends SharingService {
  _StubSharingService(super.ref);

  String forcedPath = '';

  @override
  Future<String> getDefaultSharingFolderPath() async => forcedPath;

  @override
  Future<bool> checkSharingFolderWritable([String? pathToCheck]) async => true;
}

class _FakeAudioServer {
  _FakeAudioServer._(this.server, this.audioBytes);

  final HttpServer server;
  final List<int> audioBytes;
  int downloadHits = 0;

  static Future<_FakeAudioServer> start(List<int> audioBytes) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final fake = _FakeAudioServer._(server, audioBytes);
    server.listen(fake._handle);
    return fake;
  }

  Future<void> _handle(HttpRequest request) async {
    if (!request.uri.path.endsWith('/download.view')) {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      return;
    }
    downloadHits++;
    request.response.headers.contentType = ContentType.binary;
    request.response.add(audioBytes);
    await request.response.close();
  }

  Future<void> stop() => server.close(force: true);
}
