import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/remote/clients/smb_client.dart';
import 'package:vynody/player/remote/clients/webdav_client.dart';
import 'package:vynody/player/remote/proxy/local_stream_proxy.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/remote_server_storage.dart';
import 'package:vynody/player/remote/services/remote_download_service.dart';
import 'package:vynody/player/scanner/scanner_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/sharing/sharing_riverpod.dart';
import 'package:vynody/player/sharing/sharing_service.dart';
import 'package:vynody/utils/secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final audioBytes = Uint8List.fromList([
    0xFF,
    0xFB,
    0x90,
    0x00,
    ...List<int>.filled(2048, 0x22),
  ]);

  late Directory tempDir;
  late Directory downloadDir;

  setUp(() async {
    HttpOverrides.global = null;
    await LocalStreamProxy.instance.stop();
    LocalStreamProxy.instance.resetDebugOverrides();
    tempDir = await Directory.systemTemp.createTemp('vynody_dl_queue_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir);
    downloadDir = Directory(p.join(tempDir.path, 'downloads'));
    await downloadDir.create(recursive: true);
  });

  tearDown(() async {
    await LocalStreamProxy.instance.stop();
    LocalStreamProxy.instance.resetDebugOverrides();
    try {
      await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  Future<
      ({
        ProviderContainer container,
        RemoteServerStorage storage,
      })> bootstrap() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final secure = _InMemorySecureStorage();
    final storage = RemoteServerStorage(prefs: prefs, secureStorage: secure);
    final settings = SettingsService(prefs)
      ..lanSharingFolderPath = downloadDir.path;

    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settings),
        sharingServiceProvider.overrideWith((ref) {
          return _StubSharingService(ref)..forcedPath = downloadDir.path;
        }),
        scannerServiceProvider.overrideWith((ref) => _StubScannerService()),
      ],
    );
    return (container: container, storage: storage);
  }

  test('enqueueWebDavFile/Files sends Basic auth, skips non-audio, and deduplicates completed', () async {
    final (:container, storage: _) = await bootstrap();
    final fake = await _ControllableHttpServer.start(audioBytes);
    addTearDown(() async {
      await fake.stop();
      container.dispose();
    });

    final server = RemoteServer(
      id: 'wd_srv',
      name: 'WebDAV',
      type: RemoteServerType.webdav,
      url: 'http://127.0.0.1:${fake.port}',
      username: 'alice',
      createdAt: DateTime(2026, 1, 1),
    );
    final notifier = container.read(remoteDownloadTasksProvider.notifier);

    final files = [
      const WebDavFile(path: '/Music/Folder', name: 'Folder', isDirectory: true, contentLength: 0),
      const WebDavFile(path: '/Music/cover.jpg', name: 'cover.jpg', isDirectory: false, contentLength: 100),
      WebDavFile(path: '/Music/01.mp3', name: '01.mp3', isDirectory: false, contentLength: audioBytes.length),
    ];

    final tasks = await notifier.enqueueWebDavFiles(
      server: server,
      password: 'secret',
      files: files,
    );
    expect(tasks.length, 1);

    final done = await _waitForTerminal(container, tasks.single.id);
    expect(done.status, RemoteDownloadStatus.completed);
    expect(File(done.targetPath).readAsBytesSync(), equals(audioBytes));

    final expectedAuth = 'Basic ${base64Encode(utf8.encode('alice:secret'))}';
    expect(fake.lastAuthHeader, expectedAuth);
    expect(fake.totalHits, 1);

    // Enqueueing the same file again skips duplicate network download.
    final dup = await notifier.enqueueWebDavFile(
      server: server,
      password: 'secret',
      file: files.last,
    );
    expect(dup?.status, RemoteDownloadStatus.completed);
    expect(fake.totalHits, 1);
  });

  test('enqueueSmbFile and enqueueWebDavFile(smb) download exact bytes via LocalStreamProxy', () async {
    final (:container, :storage) = await bootstrap();
    addTearDown(container.dispose);

    final smbServer = RemoteServer(
      id: 'smb_srv',
      name: 'NAS SMB',
      type: RemoteServerType.smb,
      url: '192.168.1.20',
      username: 'bob',
      createdAt: DateTime(2026, 1, 1),
    );
    await storage.saveServers([smbServer]);
    await storage.savePassword(smbServer.id, 'smb_pw');
    LocalStreamProxy.instance.debugStorageOverride = storage;
    LocalStreamProxy.instance.debugByteSourceOverride =
        (server, password, share, relativePath) async {
      return (
        totalSize: audioBytes.length,
        readRange: (int offset, int length) async {
          final end = (offset + length).clamp(0, audioBytes.length);
          return Uint8List.sublistView(audioBytes, offset, end);
        },
      );
    };

    final notifier = container.read(remoteDownloadTasksProvider.notifier);

    final t1 = await notifier.enqueueSmbFile(
      server: smbServer,
      file: SmbFile(
        share: 'music',
        path: 'Rock/track1.mp3',
        name: 'track1.mp3',
        isDirectory: false,
        contentLength: audioBytes.length,
      ),
    );
    expect(t1, isNotNull);
    final d1 = await _waitForTerminal(container, t1!.id);
    expect(d1.status, RemoteDownloadStatus.completed);
    expect(File(d1.targetPath).readAsBytesSync(), equals(audioBytes));

    // enqueueWebDavFile delegates SMB servers to enqueueSmbFile.
    final t2 = await notifier.enqueueWebDavFile(
      server: smbServer,
      password: '',
      file: WebDavFile(
        path: 'music/Rock/track2.mp3',
        name: 'track2.mp3',
        isDirectory: false,
        contentLength: audioBytes.length,
      ),
    );
    expect(t2, isNotNull);
    final d2 = await _waitForTerminal(container, t2!.id);
    expect(d2.status, RemoteDownloadStatus.completed);
    expect(File(d2.targetPath).readAsBytesSync(), equals(audioBytes));
  });

  test('concurrency stays <= 3 across queued batch', () async {
    final (:container, storage: _) = await bootstrap();
    final fake = await _ControllableHttpServer.start(
      audioBytes,
      responseDelay: const Duration(milliseconds: 80),
    );
    addTearDown(() async {
      await fake.stop();
      container.dispose();
    });

    final server = RemoteServer(
      id: 'wd_conc',
      name: 'WebDAV',
      type: RemoteServerType.webdav,
      url: 'http://127.0.0.1:${fake.port}',
      username: 'alice',
      createdAt: DateTime(2026, 1, 1),
    );
    final notifier = container.read(remoteDownloadTasksProvider.notifier);

    final files = List.generate(
      6,
      (i) => WebDavFile(
        path: '/Music/track_$i.mp3',
        name: 'track_$i.mp3',
        isDirectory: false,
        contentLength: audioBytes.length,
      ),
    );

    final tasks = await notifier.enqueueWebDavFiles(
      server: server,
      password: 'pw',
      files: files,
    );
    expect(tasks.length, 6);

    for (final t in tasks) {
      final done = await _waitForTerminal(container, t.id);
      expect(done.status, RemoteDownloadStatus.completed);
    }
    expect(fake.maxInFlight, lessThanOrEqualTo(3));
  });

  test('cancelTask removes in-flight task and lets queued tasks finish', () async {
    final (:container, storage: _) = await bootstrap();
    final gate = Completer<void>();
    final fake = await _ControllableHttpServer.start(audioBytes, gate: gate);
    addTearDown(() async {
      if (!gate.isCompleted) gate.complete();
      await fake.stop();
      container.dispose();
    });

    final server = RemoteServer(
      id: 'wd_cancel',
      name: 'WebDAV',
      type: RemoteServerType.webdav,
      url: 'http://127.0.0.1:${fake.port}',
      username: 'alice',
      createdAt: DateTime(2026, 1, 1),
    );
    final notifier = container.read(remoteDownloadTasksProvider.notifier);

    final t1 = await notifier.enqueueWebDavFile(
      server: server,
      password: 'pw',
      file: WebDavFile(
        path: '/Music/cancel_me.mp3',
        name: 'cancel_me.mp3',
        isDirectory: false,
        contentLength: audioBytes.length,
      ),
    );
    final t2 = await notifier.enqueueWebDavFile(
      server: server,
      password: 'pw',
      file: WebDavFile(
        path: '/Music/keep_me.mp3',
        name: 'keep_me.mp3',
        isDirectory: false,
        contentLength: audioBytes.length,
      ),
    );

    notifier.cancelTask(t1!.id);
    expect(
      container.read(remoteDownloadTasksProvider).any((t) => t.id == t1.id),
      isFalse,
    );

    gate.complete();
    final done = await _waitForTerminal(container, t2!.id);
    expect(done.status, RemoteDownloadStatus.completed);
  });

  test('retryTask succeeds after transient 500 recovers', () async {
    final (:container, storage: _) = await bootstrap();
    final fake = await _ControllableHttpServer.start(audioBytes);
    fake.statusByPath['/Music/flaky.mp3'] = HttpStatus.internalServerError;
    addTearDown(() async {
      await fake.stop();
      container.dispose();
    });

    final server = RemoteServer(
      id: 'wd_retry',
      name: 'WebDAV',
      type: RemoteServerType.webdav,
      url: 'http://127.0.0.1:${fake.port}',
      username: 'alice',
      createdAt: DateTime(2026, 1, 1),
    );
    final notifier = container.read(remoteDownloadTasksProvider.notifier);

    final task = await notifier.enqueueWebDavFile(
      server: server,
      password: 'pw',
      file: WebDavFile(
        path: '/Music/flaky.mp3',
        name: 'flaky.mp3',
        isDirectory: false,
        contentLength: audioBytes.length,
      ),
    );
    final failed = await _waitForTerminal(container, task!.id);
    expect(failed.status, RemoteDownloadStatus.failed);

    fake.statusByPath.remove('/Music/flaky.mp3');
    notifier.retryTask(task.id);
    final done = await _waitForTerminal(container, task.id);
    expect(done.status, RemoteDownloadStatus.completed);
    expect(File(done.targetPath).readAsBytesSync(), equals(audioBytes));
  });

  test('pauseAll/resumeAll, cancelAll, and clearCompleted manage task lifecycle', () async {
    final (:container, storage: _) = await bootstrap();
    final gate = Completer<void>();
    final fake = await _ControllableHttpServer.start(audioBytes, gate: gate);
    addTearDown(() async {
      if (!gate.isCompleted) gate.complete();
      await fake.stop();
      container.dispose();
    });

    final server = RemoteServer(
      id: 'wd_ctrl',
      name: 'WebDAV',
      type: RemoteServerType.webdav,
      url: 'http://127.0.0.1:${fake.port}',
      username: 'alice',
      createdAt: DateTime(2026, 1, 1),
    );
    final notifier = container.read(remoteDownloadTasksProvider.notifier);

    final t1 = await notifier.enqueueWebDavFile(
      server: server,
      password: 'pw',
      file: WebDavFile(
        path: '/Music/p1.mp3',
        name: 'p1.mp3',
        isDirectory: false,
        contentLength: audioBytes.length,
      ),
    );
    final t2 = await notifier.enqueueWebDavFile(
      server: server,
      password: 'pw',
      file: WebDavFile(
        path: '/Music/p2.mp3',
        name: 'p2.mp3',
        isDirectory: false,
        contentLength: audioBytes.length,
      ),
    );

    notifier.pauseAll();
    expect(
      container.read(remoteDownloadTasksProvider).every((t) => t.status == RemoteDownloadStatus.paused),
      isTrue,
    );

    gate.complete();
    notifier.resumeAll();
    expect((await _waitForTerminal(container, t1!.id)).status, RemoteDownloadStatus.completed);
    expect((await _waitForTerminal(container, t2!.id)).status, RemoteDownloadStatus.completed);

    // Enqueue a gated task, cancelAll should remove it while keeping completed ones.
    final gate2 = Completer<void>();
    fake.gate = gate2;
    final t3 = await notifier.enqueueWebDavFile(
      server: server,
      password: 'pw',
      file: WebDavFile(
        path: '/Music/p3.mp3',
        name: 'p3.mp3',
        isDirectory: false,
        contentLength: audioBytes.length,
      ),
    );
    notifier.cancelAll();
    if (!gate2.isCompleted) gate2.complete();

    final afterCancelAll = container.read(remoteDownloadTasksProvider);
    expect(afterCancelAll.any((t) => t.id == t3!.id), isFalse);
    expect(afterCancelAll.length, 2);

    notifier.clearCompleted();
    expect(container.read(remoteDownloadTasksProvider), isEmpty);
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

class _ControllableHttpServer {
  final HttpServer server;
  final Uint8List audioBytes;
  final Duration responseDelay;
  Completer<void>? gate;
  final Map<String, int> statusByPath = {};

  int totalHits = 0;
  int _inFlight = 0;
  int maxInFlight = 0;
  String? lastAuthHeader;

  _ControllableHttpServer._(
    this.server,
    this.audioBytes, {
    required this.responseDelay,
    this.gate,
  });

  int get port => server.port;

  static Future<_ControllableHttpServer> start(
    Uint8List audioBytes, {
    Duration responseDelay = Duration.zero,
    Completer<void>? gate,
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final wrapper = _ControllableHttpServer._(
      server,
      audioBytes,
      responseDelay: responseDelay,
      gate: gate,
    );
    server.listen(wrapper._handle);
    return wrapper;
  }

  Future<void> _handle(HttpRequest req) async {
    totalHits++;
    _inFlight++;
    maxInFlight = max(maxInFlight, _inFlight);
    lastAuthHeader = req.headers.value(HttpHeaders.authorizationHeader);
    try {
      final activeGate = gate;
      if (activeGate != null && !activeGate.isCompleted) {
        await activeGate.future;
      }
      if (responseDelay > Duration.zero) {
        await Future<void>.delayed(responseDelay);
      }

      final overrideStatus = statusByPath[req.uri.path];
      if (overrideStatus != null) {
        req.response.statusCode = overrideStatus;
        req.response.write('forced error');
        await req.response.close();
        return;
      }

      req.response.statusCode = HttpStatus.ok;
      req.response.headers.set(HttpHeaders.contentTypeHeader, 'audio/mpeg');
      req.response.headers.set(HttpHeaders.contentLengthHeader, '${audioBytes.length}');
      req.response.add(audioBytes);
      await req.response.close();
    } catch (_) {
      try {
        await req.response.close();
      } catch (_) {}
    } finally {
      _inFlight--;
    }
  }

  Future<void> stop() => server.close(force: true);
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

class _InMemorySecureStorage extends AppSecureStorage {
  final Map<String, String> _values = {};

  _InMemorySecureStorage() : super(null);

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }

  @override
  Future<String?> read({required String key}) async => _values[key];

  @override
  Future<void> delete({required String key}) async {
    _values.remove(key);
  }
}
