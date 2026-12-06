import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/artist_summary.dart';
import 'package:vynody/pages/album_detail_page.dart';
import 'package:vynody/pages/artist_detail_page.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/library/album_library.dart';
import 'package:vynody/widgets/album_cover.dart';
import 'package:vynody/widgets/album_zoom_item.dart';
import 'package:vynody/widgets/artist_avatar.dart';
import 'package:vynody/widgets/cover_flip_route.dart';
import 'package:vynody/widgets/folder_layout_utils.dart';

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

double _sourceOpacity(WidgetTester tester, Finder descendant) {
  final finder = find.ancestor(
    of: descendant,
    matching: find.byType(Opacity, skipOffstage: false),
  );
  expect(finder, findsWidgets, reason: 'CoverFlipSource 外层必须常驻 Opacity');
  return tester.widget<Opacity>(finder.first).opacity;
}

Rect _transformedGlobalRect(WidgetTester tester, Finder finder) {
  final renderBox = tester.renderObject<RenderBox>(finder);
  final matrix = renderBox.getTransformTo(null);
  return MatrixUtils.transformRect(matrix, Offset.zero & renderBox.size);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testTempDir;
  late TestSettingsService settingsService;
  late AlbumSummary sampleAlbum;
  late ArtistSummary sampleArtist;
  late AudioSnapshot baseSnapshot;
  late dynamic demoData;
  late MockAudioService audioService;
  late MockScannerService scannerService;

  setUpAll(() async {
    testTempDir = await Directory.systemTemp.createTemp('flip_back_test_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(testTempDir);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settingsService = TestSettingsService(prefs);

    demoData = createDemoLibraryData(
      basePath: '/test/music',
      demoItems: defaultDemoListEn,
    );
    sampleAlbum = demoData.albums.first as AlbumSummary;
    sampleArtist = ArtistSummary(
      queryKey: sampleAlbum.artist.toLowerCase(),
      name: sampleAlbum.artist,
      songs: sampleAlbum.songs,
      representativeSong: sampleAlbum.songs.first,
      songCount: sampleAlbum.songs.length,
    );

    baseSnapshot = AudioSnapshot(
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
  });

  setUp(() {
    audioService = MockAudioService(
      snapshot: baseSnapshot,
      visualizerStream: const Stream.empty(),
    );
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

  Widget buildApp(
    Widget home, {
    TargetPlatform platform = TargetPlatform.iOS,
  }) {
    return ProviderScope(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        isBlurEffectEnabledProvider.overrideWith((ref) => true),
        audioServiceStateProvider.overrideWith(() => audioService),
        audioServiceProvider.overrideWith((ref) => audioService),
        audioCurrentMusicProvider.overrideWith((ref) => null),
        scannerServiceProvider.overrideWith((ref) => scannerService),
        albumLibraryProvider.overrideWith(
          (ref) => Stream.value(demoData.albums as List<AlbumSummary>),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        theme: ThemeData.dark().copyWith(platform: platform),
        home: home,
      ),
    );
  }

  void setPortraitPhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets(
      'iOS ArtistDetailPage -> AlbumDetailPage supports left-edge swipe back',
      (tester) async {
    setPortraitPhoneViewport(tester);

    await tester.pumpWidget(
      buildApp(ArtistDetailPage(artist: sampleArtist)),
    );
    await tester.pumpAndSettle();

    final albumItemFinder = find.byType(AlbumZoomItem).first;
    expect(albumItemFinder, findsOneWidget);

    await tester.tap(albumItemFinder);
    await tester.pumpAndSettle();
    expect(find.byType(AlbumDetailPage), findsOneWidget);

    final gesture = await tester.startGesture(const Offset(8, 400));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(210, 0));
    await tester.pump();

    // 侧滑期间详情页应跟手向右平移，且底层源封面保持可见。
    final detailRect = _transformedGlobalRect(
      tester,
      find.byType(AlbumDetailPage),
    );
    expect(detailRect.left, greaterThan(0.0));

    final sourceZoomCover = find.descendant(
      of: find.descendant(
        of: find.byType(ArtistDetailPage, skipOffstage: false),
        matching: find.byType(AlbumZoomItem, skipOffstage: false),
      ),
      matching: find.byType(ZoomItemCover, skipOffstage: false),
    );
    expect(_sourceOpacity(tester, sourceZoomCover.first), 1.0);

    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(AlbumDetailPage), findsNothing);
    expect(find.byType(ArtistDetailPage), findsOneWidget);
  });

  testWidgets(
      'iOS swipe-back cancellation snaps back and preserves FLIP on subsequent pop',
      (tester) async {
    setPortraitPhoneViewport(tester);

    await tester.pumpWidget(
      buildApp(ArtistDetailPage(artist: sampleArtist)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AlbumZoomItem).first);
    await tester.pumpAndSettle();
    expect(find.byType(AlbumDetailPage), findsOneWidget);

    // 缓慢拖出小段距离（未过半屏）后松手，应当回弹停留在专辑详情页。
    final gesture = await tester.startGesture(const Offset(8, 400));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(AlbumDetailPage), findsOneWidget);
    final settledRect = _transformedGlobalRect(
      tester,
      find.byType(AlbumDetailPage),
    );
    expect(settledRect.left, closeTo(0.0, 0.5));

    // 随后走普通返回，FLIP 反向飞行动画仍应正常激活并恢复源封面。
    Navigator.of(tester.element(find.byType(AlbumDetailPage))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    final flyingCoverFinder = find.descendant(
      of: find.byType(AlbumDetailPage, skipOffstage: false),
      matching: find.byType(AlbumCover, skipOffstage: false),
    );
    expect(flyingCoverFinder, findsOneWidget);
    final midRect = _transformedGlobalRect(tester, flyingCoverFinder);
    expect(midRect.width, greaterThan(0.0));

    await tester.pumpAndSettle();
    expect(find.byType(AlbumDetailPage), findsNothing);

    final sourceZoomCover = find.descendant(
      of: find.descendant(
        of: find.byType(ArtistDetailPage),
        matching: find.byType(AlbumZoomItem),
      ),
      matching: find.byType(ZoomItemCover),
    );
    expect(_sourceOpacity(tester, sourceZoomCover.first), 1.0);
  });

  testWidgets(
      'iOS CoverFlipDetailHost (ArtistDetailPage) supports left-edge swipe back',
      (tester) async {
    setPortraitPhoneViewport(tester);

    await tester.pumpWidget(
      buildApp(
        Scaffold(
          body: Builder(
            builder: (context) => Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 24, bottom: 80),
                child: GestureDetector(
                  key: const ValueKey('artist_source_tap'),
                  onTap: () => pushArtistDetailPage<void>(
                    context,
                    artist: sampleArtist,
                  ),
                  child: CoverFlipSource(
                    tag: artistAvatarFlipTag(sampleArtist.queryKey),
                    borderRadius: 48.0,
                    child: const ArtistAvatar(
                      key: ValueKey('artist_source_avatar'),
                      diameter: 96,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('artist_source_tap')));
    await tester.pumpAndSettle();
    expect(find.byType(ArtistDetailPage), findsOneWidget);

    final gesture = await tester.startGesture(const Offset(8, 400));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(210, 0));
    await tester.pump();

    final detailRect = _transformedGlobalRect(
      tester,
      find.byType(ArtistDetailPage),
    );
    expect(detailRect.left, greaterThan(0.0));
    expect(
      _sourceOpacity(tester, find.byKey(const ValueKey('artist_source_avatar'))),
      1.0,
    );

    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(ArtistDetailPage), findsNothing);
    expect(
      _sourceOpacity(tester, find.byKey(const ValueKey('artist_source_avatar'))),
      1.0,
    );
  });

  testWidgets('PopScope(canPop: false) blocks CoverFlipPageRoute swipe back',
      (tester) async {
    setPortraitPhoneViewport(tester);

    await tester.pumpWidget(
      buildApp(
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    CoverFlipPageRoute<void>(
                      origin: const CoverFlipOrigin(
                        tag: 'blocked_test',
                        rect: Rect.fromLTWH(20, 20, 80, 80),
                        borderRadius: 12.0,
                        windowSize: Size(390, 844),
                      ),
                      builder: (_) => const PopScope(
                        canPop: false,
                        child: Scaffold(
                          key: ValueKey('blocked_detail'),
                          body: SizedBox.expand(),
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('blocked_detail')), findsOneWidget);

    final gesture = await tester.startGesture(const Offset(8, 400));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(210, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('blocked_detail')), findsOneWidget);
  });

  testWidgets('Windows platform does not pop CoverFlipPageRoute via edge swipe',
      (tester) async {
    setPortraitPhoneViewport(tester);

    await tester.pumpWidget(
      buildApp(
        ArtistDetailPage(artist: sampleArtist),
        platform: TargetPlatform.windows,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AlbumZoomItem).first);
    await tester.pumpAndSettle();
    expect(find.byType(AlbumDetailPage), findsOneWidget);

    final gesture = await tester.startGesture(const Offset(8, 400));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(210, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(AlbumDetailPage), findsOneWidget);
  });

  testWidgets(
      'iOS CoverFlipPageRoute -> CoverFlipPageRoute swipe back applies underlying parallax',
      (tester) async {
    setPortraitPhoneViewport(tester);

    await tester.pumpWidget(
      buildApp(
        Scaffold(
          body: Builder(
            builder: (context) => Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 24, bottom: 80),
                child: GestureDetector(
                  key: const ValueKey('parallax_artist_tap'),
                  onTap: () => pushArtistDetailPage<void>(
                    context,
                    artist: sampleArtist,
                  ),
                  child: CoverFlipSource(
                    tag: artistAvatarFlipTag(sampleArtist.queryKey),
                    borderRadius: 48.0,
                    child: const ArtistAvatar(
                      key: ValueKey('parallax_artist_avatar'),
                      diameter: 96,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('parallax_artist_tap')));
    await tester.pumpAndSettle();
    expect(find.byType(ArtistDetailPage), findsOneWidget);

    await tester.tap(find.byType(AlbumZoomItem).first);
    await tester.pumpAndSettle();
    expect(find.byType(AlbumDetailPage), findsOneWidget);

    final gesture = await tester.startGesture(const Offset(8, 400));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(195, 0));
    await tester.pump();

    final albumRect = _transformedGlobalRect(
      tester,
      find.byType(AlbumDetailPage),
    );
    final artistRect = _transformedGlobalRect(
      tester,
      find.byType(ArtistDetailPage, skipOffstage: false),
    );
    expect(albumRect.left, greaterThan(0.0));
    expect(artistRect.left, lessThan(0.0));

    final double progress = 1.0 - (albumRect.left / 390.0);
    expect(artistRect.left, closeTo(-390.0 * (progress / 3.0), 1.0));

    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(AlbumDetailPage), findsNothing);
    expect(find.byType(ArtistDetailPage), findsOneWidget);
    final settledArtistRect = _transformedGlobalRect(
      tester,
      find.byType(ArtistDetailPage),
    );
    expect(settledArtistRect.left, closeTo(0.0, 0.5));
  });

  testWidgets(
      'iOS CoverFlipPageRoute small swipe-back snaps back in under 150ms',
      (tester) async {
    setPortraitPhoneViewport(tester);

    await tester.pumpWidget(
      buildApp(ArtistDetailPage(artist: sampleArtist)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AlbumZoomItem).first);
    await tester.pumpAndSettle();
    expect(find.byType(AlbumDetailPage), findsOneWidget);

    // 拖出约 10% 屏宽后松手，动态时长应明显短于固定 350ms（150ms 内完成回弹）。
    final gesture = await tester.startGesture(const Offset(8, 400));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(27, 0));
    await tester.pump();

    final draggedRect = _transformedGlobalRect(
      tester,
      find.byType(AlbumDetailPage),
    );
    expect(draggedRect.left, greaterThan(0.0));
    expect(draggedRect.left, lessThan(60.0));

    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    final settledRect = _transformedGlobalRect(
      tester,
      find.byType(AlbumDetailPage),
    );
    expect(settledRect.left, closeTo(0.0, 0.5));
    expect(
      CoverFlipPageRoute.isSwipeBackInProgressOf(
        ModalRoute.of(tester.element(find.byType(AlbumDetailPage))),
      ),
      isFalse,
    );

    await tester.pumpAndSettle();
  });

  testWidgets(
      'iOS CoverFlipPageRoute reverse drag at left edge does not trigger swipe back',
      (tester) async {
    setPortraitPhoneViewport(tester);

    await tester.pumpWidget(
      buildApp(ArtistDetailPage(artist: sampleArtist)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AlbumZoomItem).first);
    await tester.pumpAndSettle();
    expect(find.byType(AlbumDetailPage), findsOneWidget);

    final gesture = await tester.startGesture(const Offset(16, 400));
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-60, 0));
    await tester.pump();

    final rect = _transformedGlobalRect(
      tester,
      find.byType(AlbumDetailPage),
    );
    expect(rect.left, closeTo(0.0, 0.1));
    expect(
      CoverFlipPageRoute.isSwipeBackInProgressOf(
        ModalRoute.of(tester.element(find.byType(AlbumDetailPage))),
      ),
      isFalse,
    );

    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.byType(AlbumDetailPage), findsOneWidget);
  });
}
