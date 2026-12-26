import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/remote/clients/remote_media_library_client.dart';
import 'package:vynody/player/remote/clients/webdav_client.dart';
import 'package:vynody/player/remote/proxy/local_stream_proxy.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/remote_server_riverpod.dart';
import 'package:vynody/player/remote/remote_server_storage.dart';
import 'package:vynody/player/remote/services/remote_directory_scanner.dart';
import 'package:vynody/player/remote/services/remote_playback_reporter.dart';
import 'package:vynody/utils/secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  RemoteServer makeServer({
    required String id,
    required RemoteServerType type,
    String? name,
    String url = 'http://192.168.1.10:4533',
  }) {
    return RemoteServer(
      id: id,
      name: name ?? id,
      type: type,
      url: url,
      username: 'user',
      createdAt: DateTime(2026, 1, 1),
    );
  }

  group('RemoteServerStorage password cache', () {
    test('caches passwords and reloads after invalidatePasswordCache', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final secure = _InMemorySecureStorage();
      final storage = RemoteServerStorage(prefs: prefs, secureStorage: secure);

      await storage.savePassword('s1', 'p1');
      expect(storage.getPasswordSync('s1'), 'p1');
      expect(await storage.getPassword('s1'), 'p1');
      expect(secure.readCount, 0);

      await secure.write(key: 'vynody_server_pwd_s1', value: 'p2');
      // Still hits cache before invalidation.
      expect(await storage.getPassword('s1'), 'p1');

      storage.invalidatePasswordCache('s1');
      expect(storage.getPasswordSync('s1'), isNull);
      expect(await storage.getPassword('s1'), 'p2');
      expect(secure.readCount, 1);

      await storage.savePassword('s2', 'p_s2');
      storage.invalidatePasswordCache();
      expect(storage.getPasswordSync('s1'), isNull);
      expect(storage.getPasswordSync('s2'), isNull);
    });

    test('saveServers/loadServers/deleteServer updates persisted list and cache', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final secure = _InMemorySecureStorage();
      final storage = RemoteServerStorage(prefs: prefs, secureStorage: secure);

      final s1 = makeServer(id: 's1', type: RemoteServerType.subsonic);
      final s2 = makeServer(id: 's2', type: RemoteServerType.webdav, url: 'http://h/dav');
      await storage.saveServers([s1, s2]);
      await storage.savePassword('s1', 'secret1');

      expect(storage.loadServers().map((s) => s.id).toList(), ['s1', 's2']);

      await storage.deleteServer('s1');
      expect(storage.loadServers().map((s) => s.id).toList(), ['s2']);
      expect(storage.getPasswordSync('s1'), isNull);
      expect(await storage.getPassword('s1'), isNull);
    });
  });

  group('RemoteServersNotifier lifecycle', () {
    late _InMemorySecureStorage secure;
    late RemoteServerStorage storage;
    late ProviderContainer container;
    late List<String> removedServerIds;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      secure = _InMemorySecureStorage();
      storage = RemoteServerStorage(prefs: prefs, secureStorage: secure);
      removedServerIds = [];
      LocalStreamProxy.instance.debugStorageOverride = storage;

      container = ProviderContainer(
        overrides: [
          remoteServerStorageProvider.overrideWith((ref) async => storage),
          remoteDirectoryScannerProvider.overrideWith(
            (ref) => _StubRemoteDirectoryScanner(
              ref,
              onRemoveServer: removedServerIds.add,
            ),
          ),
        ],
      );
      await container.read(remoteServersProvider.future);
    });

    tearDown(() {
      LocalStreamProxy.instance.resetDebugOverrides();
      container.dispose();
    });

    test('addServer, updateServer syncs active session and invalidates proxy cache', () async {
      final notifier = container.read(remoteServersProvider.notifier);
      final s1 = makeServer(id: 'smb1', type: RemoteServerType.smb, url: '192.168.1.5');
      await notifier.addServer(s1, 'old_pw');

      expect(container.read(remoteServersProvider).requireValue.single.id, 'smb1');

      container.read(activeRemoteSessionProvider.notifier).setSession(
            ActiveRemoteSession(server: s1, password: 'old_pw'),
          );

      // Populate proxy cache indirectly via the shared storage override.
      expect(await storage.getPassword('smb1'), 'old_pw');

      final updated = s1.copyWith(name: 'Renamed SMB');
      await notifier.updateServer(updated, newPassword: 'new_pw');

      final list = container.read(remoteServersProvider).requireValue;
      expect(list.single.name, 'Renamed SMB');
      expect(await storage.getPassword('smb1'), 'new_pw');

      final active = container.read(activeRemoteSessionProvider);
      expect(active?.server.name, 'Renamed SMB');
      expect(active?.password, 'new_pw');
    });

    test('deleteServers clears active session and reorders remaining servers', () async {
      final notifier = container.read(remoteServersProvider.notifier);
      final s1 = makeServer(id: 's1', type: RemoteServerType.subsonic);
      final s2 = makeServer(id: 's2', type: RemoteServerType.jellyfin);
      final s3 = makeServer(id: 's3', type: RemoteServerType.emby);
      await notifier.addServer(s1, 'p1');
      await notifier.addServer(s2, 'p2');
      await notifier.addServer(s3, 'p3');

      await notifier.reorderServers([s3, s1, s2]);
      expect(
        container.read(remoteServersProvider).requireValue.map((s) => s.id).toList(),
        ['s3', 's1', 's2'],
      );

      container.read(activeRemoteSessionProvider.notifier).setSession(
            ActiveRemoteSession(server: s1, password: 'p1'),
          );

      await notifier.deleteServers(['s1', 's3']);
      expect(removedServerIds, containsAll(['s1', 's3']));
      expect(container.read(activeRemoteSessionProvider), isNull);
      expect(
        container.read(remoteServersProvider).requireValue.map((s) => s.id).toList(),
        ['s2'],
      );
    });
  });

  group('ActiveRemoteSession path stack & cache', () {
    test('buildWebDavPathStack handles root, custom root, and trailing slashes', () {
      expect(ActiveRemoteSession.buildWebDavPathStack('/', '/'), isEmpty);
      expect(
        ActiveRemoteSession.buildWebDavPathStack('/', '/Music/Rock/'),
        ['/Music', '/Music/Rock'],
      );
      expect(
        ActiveRemoteSession.buildWebDavPathStack('/dav/Music/', '/dav/Music/'),
        isEmpty,
      );
      expect(
        ActiveRemoteSession.buildWebDavPathStack('/dav/Music/', '/dav/Music/Jazz/Miles'),
        ['/dav/Music/Jazz', '/dav/Music/Jazz/Miles'],
      );
    });

    test('ActiveRemoteSessionNotifier updates stack and caches without shifting initialPath', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final server = makeServer(id: 'wd1', type: RemoteServerType.webdav, url: 'http://h/dav');
      final notifier = container.read(activeRemoteSessionProvider.notifier);
      notifier.setSession(ActiveRemoteSession(
        server: server,
        password: 'pw',
        rootPath: '/dav',
        initialPath: '/dav/A',
      ));

      final fakeItem = const WebDavFile(
        path: '/dav/B/song.flac',
        name: 'song.flac',
        isDirectory: false,
        contentLength: 100,
      );
      notifier.cacheWebDavDirectory('/dav/B', [fakeItem]);
      var session = container.read(activeRemoteSessionProvider)!;
      expect(session.initialPath, '/dav/A');
      expect(session.webDavDirectoryCache['/dav/B'], [fakeItem]);

      notifier.pushWebDavPath('/dav/A/Sub1');
      notifier.pushWebDavPath('/dav/A/Sub1/Sub2');
      session = container.read(activeRemoteSessionProvider)!;
      expect(session.webDavPathStack, ['/dav/A/Sub1', '/dav/A/Sub1/Sub2']);

      notifier.popWebDavPath();
      session = container.read(activeRemoteSessionProvider)!;
      expect(session.webDavPathStack, ['/dav/A/Sub1']);

      notifier.setWebDavLocation(
        pathStack: ['/dav/X', '/dav/X/Y'],
        highlightedSongPath: 'webdav://wd1/dav/X/Y/01.flac',
      );
      session = container.read(activeRemoteSessionProvider)!;
      expect(session.webDavPathStack, ['/dav/X', '/dav/X/Y']);
      expect(session.webDavHighlightedSongPath, 'webdav://wd1/dav/X/Y/01.flac');
    });
  });

  group('RemotePlaybackReporter.reportFromRef', () {
    late _InMemorySecureStorage secure;
    late RemoteServerStorage storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      secure = _InMemorySecureStorage();
      storage = RemoteServerStorage(prefs: prefs, secureStorage: secure);
      await storage.saveServers([
        makeServer(id: 'sub1', type: RemoteServerType.subsonic),
        makeServer(id: 'jf1', type: RemoteServerType.jellyfin, url: 'http://h:8096'),
        makeServer(id: 'em1', type: RemoteServerType.emby, url: 'http://h:8097'),
        makeServer(id: 'wd1', type: RemoteServerType.webdav, url: 'http://h:5244/dav'),
        makeServer(id: 'smb1', type: RemoteServerType.smb, url: '192.168.1.2'),
      ]);
      await storage.savePassword('sub1', 'pw_sub');
      await storage.savePassword('jf1', 'pw_jf');
      await storage.savePassword('em1', 'pw_em');
    });

    Future<bool> runReport(
      MusicFile song, {
      required RemoteMediaLibraryClient Function(RemoteServer, String) factory,
      int positionMillis = 120000,
      int playedAtMillis = 1700000000000,
    }) async {
      final container = ProviderContainer(
        overrides: [
          remoteServerStorageProvider.overrideWith((ref) async => storage),
        ],
      );
      addTearDown(container.dispose);

      final provider = FutureProvider<bool>((ref) {
        return RemotePlaybackReporter.reportFromRef(
          ref,
          song: song,
          positionMillis: positionMillis,
          playedAtMillis: playedAtMillis,
          clientFactory: factory,
        );
      });
      return container.read(provider.future);
    }

    test('routes subsonic, jellyfin, and emby URIs with expected parameters', () async {
      final calls = <Map<String, dynamic>>[];

      for (final entry in [
        ('subsonic://sub1/tr_1', 'sub1', 'pw_sub', 'tr_1'),
        ('jellyfin://jf1/tr_2', 'jf1', 'pw_jf', 'tr_2'),
        ('emby://em1/tr_3', 'em1', 'pw_em', 'tr_3'),
      ]) {
        final ok = await runReport(
          MusicFile(path: entry.$1, name: 'song.flac'),
          factory: (server, password) {
            return _FakeReportingClient(
              server: server,
              password: password,
              onReport: ({
                required trackId,
                required submission,
                positionMillis,
                playedAtMillis,
              }) async {
                calls.add({
                  'serverId': server.id,
                  'password': password,
                  'trackId': trackId,
                  'submission': submission,
                  'positionMillis': positionMillis,
                  'playedAtMillis': playedAtMillis,
                });
                return true;
              },
            );
          },
        );
        expect(ok, isTrue);
      }

      expect(calls.length, 3);
      expect(calls[0]['serverId'], 'sub1');
      expect(calls[0]['password'], 'pw_sub');
      expect(calls[0]['trackId'], 'tr_1');
      expect(calls[0]['submission'], isTrue);
      expect(calls[0]['positionMillis'], 120000);
      expect(calls[0]['playedAtMillis'], 1700000000000);
      expect(calls[1]['serverId'], 'jf1');
      expect(calls[2]['serverId'], 'em1');
    });

    test('returns false without calling factory for non-library, empty, or unknown URIs', () async {
      var factoryCalls = 0;
      RemoteMediaLibraryClient failFactory(RemoteServer server, String password) {
        factoryCalls++;
        throw StateError('Should not be called');
      }

      for (final path in [
        '/local/music/a.flac',
        'webdav://wd1/music/a.flac',
        'smb://smb1/share/a.flac',
        'subsonic://sub1/   ',
        'jellyfin://missing/tr_9',
      ]) {
        final ok = await runReport(
          MusicFile(path: path, name: 'a.flac'),
          factory: failFactory,
        );
        expect(ok, isFalse, reason: 'Expected false for $path');
      }
      expect(factoryCalls, 0);
    });

    test('returns false safely when client throws', () async {
      final ok = await runReport(
        const MusicFile(path: 'jellyfin://jf1/tr_boom', name: 'boom.flac'),
        factory: (server, password) => _FakeReportingClient(
          server: server,
          password: password,
          onReport: ({
            required trackId,
            required submission,
            positionMillis,
            playedAtMillis,
          }) async {
            throw Exception('network down');
          },
        ),
      );
      expect(ok, isFalse);
    });
  });
}

class _InMemorySecureStorage extends AppSecureStorage {
  final Map<String, String> _values = {};
  int readCount = 0;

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
  Future<String?> read({required String key}) async {
    readCount++;
    return _values[key];
  }

  @override
  Future<void> delete({required String key}) async {
    _values.remove(key);
  }
}

class _StubRemoteDirectoryScanner extends Fake implements RemoteDirectoryScanner {
  _StubRemoteDirectoryScanner(this.ref, {required this.onRemoveServer});

  final Ref ref;
  final void Function(String serverId) onRemoveServer;

  @override
  Future<void> removeServerFromDatabase(String serverId) async {
    onRemoveServer(serverId);
  }
}

class _FakeReportingClient extends Fake implements RemoteMediaLibraryClient {
  _FakeReportingClient({
    required this.server,
    required this.password,
    required this.onReport,
  });

  @override
  final RemoteServer server;

  @override
  final String password;

  final Future<bool> Function({
    required String trackId,
    required bool submission,
    int? positionMillis,
    int? playedAtMillis,
  }) onReport;

  @override
  Future<bool> reportPlayback({
    required String trackId,
    bool submission = true,
    int? positionMillis,
    int? playedAtMillis,
  }) {
    return onReport(
      trackId: trackId,
      submission: submission,
      positionMillis: positionMillis,
      playedAtMillis: playedAtMillis,
    );
  }
}
