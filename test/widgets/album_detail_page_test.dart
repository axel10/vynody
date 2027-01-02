import 'dart:io';
import 'dart:typed_data';
import 'package:audio_core/audio_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/album_summary.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/pages/album_detail_page.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/scanner/scanner_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/widgets/album_detail_widgets.dart';
import 'package:vynody/widgets/vinyl/vinyl_inspector.dart';
import 'package:vynody/widgets/app_top_nav_bar.dart';

import 'helpers/mobile_screenshot_harness.dart';

class _FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final Directory tempDir;
  _FakePathProviderPlatform(this.tempDir);

  @override
  Future<String?> getApplicationSupportPath() async => tempDir.path;

  @override
  Future<String?> getApplicationDocumentsPath() async => tempDir.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testTempDir;
  late TestSettingsService settingsService;
  late AlbumSummary sampleAlbum;
  late MockAudioService audioService;
  late MockScannerService scannerService;
  late dynamic demoData;

  setUpAll(() async {
    testTempDir = await Directory.systemTemp.createTemp('album_detail_test_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(testTempDir);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settingsService = TestSettingsService(prefs);

    demoData = createDemoLibraryData(
      basePath: '/test/music',
      demoItems: defaultDemoListEn,
    );

    sampleAlbum = demoData.albums.first;

    final snapshot = AudioSnapshot(
      isPlaying: false,
      isTransitioning: false,
      isLastActionNext: null,
      currentMusic: null,
      position: Duration.zero,
      duration: Duration.zero,
      volume: 1.0,
      isMuted: false,
      playbackQueue: const [],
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
      randomHistory: const [],
      randomQueue: const [],
      historyCursor: 0,
      deckCursor: 0,
      isVisualizerEnabled: false,
      dynamicStartColor: null,
      dynamicEndColor: null,
      isLyricsActive: false,
      sleepTimerRemaining: null,
      sleepTimerDuration: null,
    );

    audioService = MockAudioService(
      snapshot: snapshot,
      visualizerStream: const Stream.empty(),
    );
  });

  setUp(() {
    scannerService = MockScannerService(
      rootFolders: [],
      metadataMap: demoData.metadataMap,
    );
  });

  tearDownAll(() async {
    try {
      if (testTempDir.existsSync()) {
        testTempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  Widget buildTestApp({required Widget child}) {
    return ProviderScope(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        audioServiceStateProvider.overrideWith(() => audioService),
        audioServiceProvider.overrideWith((ref) => audioService),
        audioCurrentMusicProvider.overrideWith((ref) => null),
        scannerServiceProvider.overrideWith((ref) => scannerService),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        theme: ThemeData.dark(),
        home: child,
      ),
    );
  }

  testWidgets('AlbumDetailPage - portrait banner renders with cover background and controls', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      buildTestApp(
        child: AlbumDetailPage(album: sampleAlbum),
      ),
    );
    await tester.pumpAndSettle();

    // Verify album title in header banner
    expect(find.text(sampleAlbum.title), findsWidgets);
    expect(find.text(sampleAlbum.artist), findsWidgets);

    // Verify play buttons
    expect(find.byIcon(AppIcons.pick(AppIcons.play, Icons.play_arrow)), findsOneWidget);
    expect(find.byIcon(AppIcons.pick(AppIcons.shuffle, Icons.shuffle)), findsOneWidget);

    // Verify floating capsule back button is always present in portrait (no full-width top bar or title)
    expect(find.byType(AppTopNavBar), findsOneWidget);
    expect(find.byKey(const ValueKey('app_top_nav_bar_capsule')), findsOneWidget);
    expect(find.byIcon(kAppBackIcon), findsOneWidget);
    expect(find.byKey(const ValueKey('album_title')), findsNothing);
  });

  testWidgets('点击详情页封面可检视唱片，退出后仍在当前专辑', (tester) async {
    await tester.pumpWidget(buildTestApp(
      child: AlbumDetailPage(album: sampleAlbum),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(VinylCover));
    await tester.pumpAndSettle();
    expect(find.text('拆开封膜'), findsOneWidget);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    expect(find.text('拆开封膜'), findsNothing);
    expect(find.byType(AlbumDetailPage), findsOneWidget);
    expect(find.text(sampleAlbum.title), findsWidgets);
  });

  testWidgets('AlbumDetailPage - landscape mode renders banner aligned with track list', (tester) async {
    // Landscape dimensions
    tester.view.physicalSize = const Size(1280 * 2, 800 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      buildTestApp(
        child: AlbumDetailPage(album: sampleAlbum),
      ),
    );
    await tester.pumpAndSettle();

    // Verify AlbumLandscapeHeaderBanner is rendered
    expect(find.byType(AlbumLandscapeHeaderBanner), findsOneWidget);

    // Verify album title and artist
    expect(find.text(sampleAlbum.title), findsWidgets);
    expect(find.text(sampleAlbum.artist), findsWidgets);

    // Verify play buttons
    expect(find.byIcon(AppIcons.pick(AppIcons.play, Icons.play_arrow)), findsOneWidget);
    expect(find.byIcon(AppIcons.pick(AppIcons.shuffle, Icons.shuffle)), findsOneWidget);

    // Verify AppTopNavBar is rendered at leftPadding (216.0)
    expect(find.byType(AppTopNavBar), findsOneWidget);
    final navBarPos = tester.getTopLeft(find.byType(AppTopNavBar));
    expect(navBarPos.dx, 216.0);

    // Verify Divider in landscape banner
    expect(find.byType(Divider), findsWidgets);
  });

  testWidgets('AlbumDetailPage - orders multi-disc songs and renders localized disc headers', (tester) async {
    tester.view.physicalSize = const Size(1280 * 2, 1000 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    MusicFile song({
      required String path,
      required String title,
      required int discNumber,
      required int trackNumber,
      required int discTotal,
    }) {
      return MusicFile(
        path: path,
        name: path.split('/').last,
        title: title,
        album: 'Multi Disc Album',
        artist: 'Artist A',
        albumArtist: 'Artist A',
        trackNumber: trackNumber,
        discNumber: discNumber,
        discTotal: discTotal,
        durationMillis: 1000,
      );
    }

    // Deliberately shuffled input: display and playback order must both follow
    // disc number before track number.
    final shuffled = [
      song(
        path: '/music/CD2/01.flac',
        title: 'Disc 2 Opener',
        discNumber: 2,
        trackNumber: 1,
        discTotal: 2,
      ),
      song(
        path: '/music/CD1/02.flac',
        title: 'Disc 1 Closer',
        discNumber: 1,
        trackNumber: 2,
        discTotal: 2,
      ),
      song(
        path: '/music/CD2/02.flac',
        title: 'Disc 2 Closer',
        discNumber: 2,
        trackNumber: 2,
        discTotal: 2,
      ),
      song(
        path: '/music/CD1/01.flac',
        title: 'Disc 1 Opener',
        discNumber: 1,
        trackNumber: 1,
        discTotal: 2,
      ),
    ];
    final multiDiscAlbum = AlbumSummary(
      id: 'multi-disc-album::artist a',
      title: 'Multi Disc Album',
      artist: 'Artist A',
      songs: shuffled,
      representativeSong: shuffled.first,
      totalDurationMillis: 4000,
    );

    await tester.pumpWidget(
      buildTestApp(child: AlbumDetailPage(album: multiDiscAlbum)),
    );
    await tester.pumpAndSettle();

    expect(find.text('第 1 碟 / 共 2 碟'), findsOneWidget);
    expect(find.text('第 2 碟 / 共 2 碟'), findsOneWidget);
    expect(find.text('01'), findsNWidgets(2));
    expect(find.text('02'), findsNWidgets(2));

    final y1 = tester.getTopLeft(find.text('Disc 1 Opener')).dy;
    final y2 = tester.getTopLeft(find.text('Disc 1 Closer')).dy;
    final y3 = tester.getTopLeft(find.text('Disc 2 Opener')).dy;
    final y4 = tester.getTopLeft(find.text('Disc 2 Closer')).dy;
    expect(y1, lessThan(y2));
    expect(y2, lessThan(y3));
    expect(y3, lessThan(y4));
  });

  testWidgets('AlbumDetailPage - falls back to albumArtist when track artist is missing', (tester) async {
    tester.view.physicalSize = const Size(1280 * 2, 1000 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final song = MusicFile(
      path: '/music/album_only/01.flac',
      name: '01.flac',
      title: 'Album Only Track',
      album: 'Album Only',
      albumArtist: 'Album Artist',
      trackNumber: 1,
      durationMillis: 1000,
    );
    final album = AlbumSummary(
      id: 'album only::various artists',
      title: 'Album Only',
      artist: 'Various Artists',
      songs: [song],
      representativeSong: song,
      totalDurationMillis: 1000,
    );

    await tester.pumpWidget(
      buildTestApp(child: AlbumDetailPage(album: album)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Album Only Track'), findsOneWidget);
    // 曲目行在缺少曲目艺术家时应显示专辑艺术家，而不是“未知艺术家”。
    expect(find.text('Album Artist'), findsOneWidget);
  });
}
