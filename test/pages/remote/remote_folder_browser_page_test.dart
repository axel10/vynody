import 'dart:typed_data';

import 'package:audio_core/audio_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktoast/oktoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/pages/remote/remote_folder_browser_page.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/player/remote/clients/webdav_client.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/remote_server_riverpod.dart';
import 'package:vynody/player/scanner/scanner_service.dart';
import 'package:vynody/player/settings/settings_service.dart';

AudioSnapshot _createTestSnapshot() => AudioSnapshot(
      isPlaying: false,
      isTransitioning: false,
      isLastActionNext: null,
      currentMusic: null,
      position: Duration.zero,
      duration: Duration.zero,
      volume: 1.0,
      isMuted: false,
      currentIndex: 0,
      isRandomMode: false,
      isShuffleRandomMode: false,
      playbackMode: AppPlaybackMode.queue,
      equalizerConfig: EqualizerConfig(
        enabled: false,
        bandCount: 10,
        preampDb: 0.0,
        bassBoostDb: 0.0,
        bassBoostFrequencyHz: 80.0,
        bassBoostQ: 1.0,
        bandGainsDb: Float32List(10),
      ),
      currentVisualizerOptions: const VisualizerOptimizationOptions(
        frequencyGroups: 100,
      ),
      historyCursor: null,
      deckCursor: null,
      isVisualizerEnabled: false,
      dynamicStartColor: null,
      dynamicEndColor: null,
      isLyricsActive: false,
      sleepTimerRemaining: null,
      sleepTimerDuration: null,
      playbackSpeed: 1.0,
    );

class _FakeAudioService extends AudioService {
  @override
  AudioSnapshot build() => _createTestSnapshot();

  @override
  Uint8List? getCachedArtwork(String? path) => null;
}

class _StubScannerService extends ScannerService {
  _StubScannerService() : super(autoInitialize: false);

  @override
  int get structureRevision => 1;
}

class _FakeRemoteDirectoryClient implements RemoteDirectoryClient {
  _FakeRemoteDirectoryClient(this.handler);

  final Future<List<WebDavFile>> Function(String path) handler;
  final List<String> requestedPaths = [];

  @override
  Future<List<WebDavFile>> listFiles(String path) async {
    requestedPaths.add(path);
    return handler(path);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settings = SettingsService(prefs);
  });

  Future<ProviderContainer> pumpBrowser(
    WidgetTester tester, {
    required RemoteServer server,
    required _FakeRemoteDirectoryClient client,
    String? initialPath,
    String? rootPath,
    ActiveRemoteSession? initialSession,
  }) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settings),
        audioServiceStateProvider.overrideWith(_FakeAudioService.new),
        audioSnapshotProvider.overrideWith((ref) => _createTestSnapshot()),
        audioServiceProvider.overrideWith((ref) => _FakeAudioService()),
        scannerServiceProvider.overrideWith((ref) => _StubScannerService()),
      ],
    );
    addTearDown(container.dispose);

    if (initialSession != null) {
      container.read(activeRemoteSessionProvider.notifier).setSession(initialSession);
    } else {
      container.read(activeRemoteSessionProvider.notifier).setSession(
            ActiveRemoteSession(
              server: server,
              password: 'pw',
              rootPath: rootPath ?? '/',
              initialPath: initialPath ?? rootPath ?? '/',
            ),
          );
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: OKToast(
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RemoteFolderBrowserPage(
              server: server,
              password: 'pw',
              initialPath: initialPath,
              rootPath: rootPath,
              debugClient: client,
              disableBackgroundProbes: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  final webDavServer = RemoteServer(
    id: 'wd_browser',
    name: 'Home WebDAV',
    type: RemoteServerType.webdav,
    url: 'http://192.168.1.50:5244',
    username: 'admin',
    createdAt: DateTime(2026, 1, 1),
  );

  testWidgets('renders folders and audio while filtering out non-audio files', (tester) async {
    final client = _FakeRemoteDirectoryClient((path) async {
      return const [
        WebDavFile(path: '/Music', name: 'Music', isDirectory: true, contentLength: 0),
        WebDavFile(path: '/song.flac', name: 'song.flac', isDirectory: false, contentLength: 4096),
        WebDavFile(path: '/cover.jpg', name: 'cover.jpg', isDirectory: false, contentLength: 1024),
        WebDavFile(path: '/lyrics.lrc', name: 'lyrics.lrc', isDirectory: false, contentLength: 256),
        WebDavFile(path: '/info.nfo', name: 'info.nfo', isDirectory: false, contentLength: 128),
        WebDavFile(path: '/readme.txt', name: 'readme.txt', isDirectory: false, contentLength: 64),
      ];
    });

    await pumpBrowser(tester, server: webDavServer, client: client, rootPath: '/');

    expect(find.text('Music'), findsOneWidget);
    expect(find.text('song'), findsOneWidget);
    expect(find.text('cover.jpg'), findsNothing);
    expect(find.text('cover'), findsNothing);
    expect(find.text('lyrics.lrc'), findsNothing);
    expect(find.text('lyrics'), findsNothing);
    expect(find.text('info.nfo'), findsNothing);
    expect(find.text('readme.txt'), findsNothing);
  });

  testWidgets('tapping folder pushes path to webDavPathStack', (tester) async {
    final client = _FakeRemoteDirectoryClient((path) async {
      if (path == '/') {
        return const [
          WebDavFile(path: '/Albums', name: 'Albums', isDirectory: true, contentLength: 0),
          WebDavFile(path: '/root.mp3', name: 'root.mp3', isDirectory: false, contentLength: 1000),
        ];
      }
      return const [];
    });

    final container = await pumpBrowser(
      tester,
      server: webDavServer,
      client: client,
      rootPath: '/',
    );

    expect(find.text('Albums'), findsOneWidget);
    expect(find.text('root'), findsOneWidget);

    await tester.tap(find.text('Albums'));
    await tester.pumpAndSettle();

    expect(container.read(activeRemoteSessionProvider)?.webDavPathStack, ['/Albums']);
  });

  testWidgets('mounted subfolder renders items and tapping root breadcrumb clears stack',
      (tester) async {
    final client = _FakeRemoteDirectoryClient((path) async {
      if (path == '/Albums') {
        return const [
          WebDavFile(path: '/Albums/01.flac', name: '01.flac', isDirectory: false, contentLength: 2000),
        ];
      }
      return const [];
    });

    final container = await pumpBrowser(
      tester,
      server: webDavServer,
      client: client,
      rootPath: '/',
      initialPath: '/Albums',
      initialSession: ActiveRemoteSession(
        server: webDavServer,
        password: 'pw',
        rootPath: '/',
        initialPath: '/Albums',
        webDavPathStack: const ['/Albums'],
      ),
    );

    expect(client.requestedPaths, contains('/Albums'));
    expect(find.text('01'), findsOneWidget);

    await tester.tap(find.text(webDavServer.name).first);
    await tester.pumpAndSettle();

    expect(container.read(activeRemoteSessionProvider)?.webDavPathStack, isEmpty);
  });

  testWidgets('root "/" returning /dav items switches effective path to /dav', (tester) async {
    final client = _FakeRemoteDirectoryClient((path) async {
      return const [
        WebDavFile(path: '/dav/Music', name: 'Music', isDirectory: true, contentLength: 0),
      ];
    });

    final container = await pumpBrowser(
      tester,
      server: webDavServer,
      client: client,
      rootPath: '/',
    );

    expect(find.text('Music'), findsOneWidget);
    final session = container.read(activeRemoteSessionProvider);
    expect(session?.initialPath, '/dav');
    expect(session?.rootPath, '/dav');
  });

  testWidgets('shows error state on listFiles failure and recovers on retry', (tester) async {
    var attempts = 0;
    final client = _FakeRemoteDirectoryClient((path) async {
      attempts++;
      if (attempts == 1) {
        throw Exception('connection refused');
      }
      return const [
        WebDavFile(path: '/recovered.flac', name: 'recovered.flac', isDirectory: false, contentLength: 3000),
      ];
    });

    await pumpBrowser(tester, server: webDavServer, client: client, rootPath: '/');

    expect(find.textContaining('connection refused'), findsOneWidget);
    final retryFinder = find.widgetWithText(FilledButton, 'Retry');
    expect(retryFinder, findsOneWidget);

    await tester.tap(retryFinder);
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('recovered'), findsOneWidget);
  });

  testWidgets('SMB server renders share folders at root and drills into selected share', (tester) async {
    final smbServer = RemoteServer(
      id: 'smb_browser',
      name: 'Office NAS',
      type: RemoteServerType.smb,
      url: '192.168.50.243',
      username: 'test',
      createdAt: DateTime(2026, 1, 1),
    );
    final client = _FakeRemoteDirectoryClient((path) async {
      if (path == '/') {
        return const [
          WebDavFile(path: '/music', name: 'music', isDirectory: true, contentLength: 0),
        ];
      }
      if (path == '/music') {
        return const [
          WebDavFile(path: '/music/demo.flac', name: 'demo.flac', isDirectory: false, contentLength: 5000),
        ];
      }
      return const [];
    });

    final container = await pumpBrowser(tester, server: smbServer, client: client, rootPath: '/');

    expect(find.text('music'), findsOneWidget);
    await tester.tap(find.text('music'));
    await tester.pumpAndSettle();

    expect(client.requestedPaths, ['/']);
    expect(container.read(activeRemoteSessionProvider)?.webDavPathStack, ['/music']);
  });
}
