import 'dart:async';
import 'dart:io';
import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktoast/oktoast.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/artist_summary.dart';
import 'package:vynody/models/genre_summary.dart';
import 'package:vynody/models/year_summary.dart';
import 'package:vynody/pages/album_detail_page.dart';
import 'package:vynody/pages/albums_tab.dart';
import 'package:vynody/pages/artist_detail_page.dart';
import 'package:vynody/pages/artists_tab.dart';
import 'package:vynody/pages/folder_detail_view.dart';
import 'package:vynody/pages/folder_page.dart';
import 'package:vynody/pages/library_dashboard_view.dart';
import 'package:vynody/pages/library_page.dart';
import 'package:vynody/pages/main_layout_riverpod.dart';
import 'package:vynody/pages/most_played_tab.dart';
import 'package:vynody/pages/playlist_tab.dart';
import 'package:vynody/pages/queue_page.dart';
import 'package:vynody/pages/recently_added_tab.dart';
import 'package:vynody/pages/recently_played_tab.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/library/album_library.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/player/library/artist_library.dart';
import 'package:vynody/player/library/library_insights_service.dart';
import 'package:vynody/player/library/library_overview_providers.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/widgets/library_zoom_popover.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/widgets/draggable_album_item.dart';
import 'package:vynody/widgets/folder_layout_utils.dart';
import 'package:vynody/widgets/draggable_artist_item.dart';
import 'package:vynody/widgets/draggable_genre_item.dart';
import 'package:vynody/widgets/draggable_song_item.dart';
import 'package:vynody/widgets/draggable_year_item.dart';

import 'helpers/mobile_screenshot_harness.dart';

class FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final Directory tempDir;
  FakePathProviderPlatform(this.tempDir);

  @override
  Future<String?> getApplicationSupportPath() async => tempDir.path;

  @override
  Future<String?> getApplicationDocumentsPath() async => tempDir.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testTempDir;
  late TestSettingsService settingsService;
  late ({
    List<MusicFile> songs,
    List<AlbumSummary> albums,
    Map<String, SongMetadata> metadataMap
  }) demoData;
  late List<ArtistSummary> demoArtists;
  late List<LibraryInsightSongEntry> demoInsightEntries;
  late MusicFolder rootFolder;
  late MusicFolder subFolder;
  late AudioSnapshot audioSnapshot;
  late MockAudioService audioService;
  late MockScannerService scannerService;
  late PlaylistService playlistService;

  setUpAll(() async {
    testTempDir = Directory.systemTemp.createTempSync('views_layout_smoke_test_');
    PathProviderPlatform.instance = FakePathProviderPlatform(testTempDir);
    await loadMobileTestFonts();
  });

  setUp(() async {

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('window_manager'),
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'isFullScreen':
            return false;
          case 'isMaximized':
            return false;
          case 'getSize':
            return {'width': 1280.0, 'height': 800.0};
          default:
            return null;
        }
      },
    );

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settingsService = TestSettingsService(prefs);

    demoData = createDemoLibraryData(
      basePath: '/test/music',
      demoItems: defaultDemoListEn,
    );

    subFolder = MusicFolder(
      path: '/test/music/SubFolder',
      name: 'SubFolder',
      files: demoData.songs.take(4).toList(),
    );

    rootFolder = MusicFolder(
      path: '/test/music',
      name: 'Test Library',
      files: demoData.songs,
      subFolders: [subFolder],
    );

    demoArtists = [
      ArtistSummary(
        queryKey: 'soda pop',
        name: 'Soda Pop',
        songs: demoData.songs.where((s) => s.artist == 'Soda Pop').toList(),
        representativeSong: demoData.songs[3],
        songCount: 1,
      ),
      ArtistSummary(
        queryKey: 'lin zhou',
        name: 'Lin Zhou',
        songs: demoData.songs.where((s) => s.artist == 'Lin Zhou').toList(),
        representativeSong: demoData.songs[0],
        songCount: 1,
      ),
      ArtistSummary(
        queryKey: 'white noise forest',
        name: 'White Noise Forest',
        songs: demoData.songs.where((s) => s.artist == 'White Noise Forest').toList(),
        representativeSong: demoData.songs[2],
        songCount: 1,
      ),
    ];

    demoInsightEntries = demoData.songs.take(6).map((song) {
      return LibraryInsightSongEntry(
        song: song,
        playCount: 12,
        lastPlayedAt: DateTime.now().millisecondsSinceEpoch - 3600000,
        createdAt: DateTime.now().millisecondsSinceEpoch - 86400000,
      );
    }).toList();

    audioSnapshot = AudioSnapshot(
      isPlaying: true,
      isTransitioning: false,
      isLastActionNext: null,
      currentMusic: demoData.songs.first,
      position: const Duration(seconds: 45),
      duration: const Duration(seconds: 220),
      volume: 0.9,
      isMuted: false,
      playbackQueue: demoData.songs,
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
      randomHistory: [demoData.songs[1]],
      randomQueue: [demoData.songs[2], demoData.songs[3]],
      historyCursor: 0,
      deckCursor: 0,
      isVisualizerEnabled: true,
      dynamicStartColor: const Color(0xFF38BDF8),
      dynamicEndColor: const Color(0xFF0F172A),
      isLyricsActive: false,
      sleepTimerRemaining: null,
      sleepTimerDuration: null,
    );

    audioService = MockAudioService(
      snapshot: audioSnapshot,
      artworkBytes: demoData.songs.first.artworkBytes,
      visualizerStream: const Stream.empty(),
    );

    scannerService = MockScannerService(
      rootFolders: [rootFolder],
      metadataMap: demoData.metadataMap,
    );

    playlistService = PlaylistService();
    await playlistService.createPlaylist('Favorites');
    final p = playlistService.playlists.first;
    await playlistService.addSongsToPlaylist(p.id, demoData.songs.take(3).toList());
  });

  tearDownAll(() {
    try {
      if (testTempDir.existsSync()) {
        testTempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  Widget createTestWidget({
    required Widget child,
    Size logicalSize = const Size(430, 932),
    Locale locale = const Locale('zh'),
    Brightness brightness = Brightness.dark,
  }) {
    return ProviderScope(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        audioServiceProvider.overrideWith((ref) => audioService),
        audioSnapshotProvider.overrideWith((ref) => audioSnapshot),
        audioCurrentMusicProvider.overrideWith((ref) => audioSnapshot.currentMusic),
        scannerServiceProvider.overrideWith((ref) => scannerService),
        albumLibraryProvider.overrideWith((ref) => Stream.value(demoData.albums)),
        artistLibraryProvider.overrideWith((ref) => Stream.value(demoArtists)),
        playlistServiceProvider.overrideWith((ref) => playlistService),
        recentlyPlayedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
        mostPlayedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
        recentlyAddedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
        isProUnlockedProvider.overrideWith((ref) => true),
        isEffectiveWaveformEnabledProvider.overrideWith((ref) => true),
      ],
      child: OKToast(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(
            brightness: brightness,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF38BDF8),
              brightness: brightness,
            ),
          ),
          home: MediaQuery(
            data: MediaQueryData(
              size: logicalSize,
              padding: const EdgeInsets.only(top: 48, bottom: 34),
            ),
            child: SizedBox(
              width: logicalSize.width,
              height: logicalSize.height,
              child: Material(child: child),
            ),
          ),
        ),
      ),
    );
  }

  group('Layout Smoke Tests - Directory / Folders', () {
    testWidgets('FoldersPage - Root View renders without layout errors', (tester) async {
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createTestWidget(child: const FoldersPage()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.byType(FoldersPage), findsOneWidget);
    });

    testWidgets('FoldersPage - Responsive layouts (Phone, Tablet, Desktop)', (tester) async {
      const sizes = [
        Size(390, 844),   // iPhone
        Size(820, 1180),  // iPad
        Size(1280, 800),  // Desktop wide
      ];

      for (final size in sizes) {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          createTestWidget(child: const FoldersPage(), logicalSize: size),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('FolderDetailView - renders songs and subfolders without layout errors', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          child: FolderDetailView(
            folder: rootFolder,
            isSelectionMode: false,
            selectedSongPaths: const {},
            selectedFolderPaths: const {},
            onToggleSelectionMode: () {},
            onToggleFolderSelection: (_) {},
            onToggleSelection: (_) {},
            onSelectAllVisible: () {},
            onClearAllSelection: () {},
            onOpenPlayback: () async {},
            onNavigateTo: (_) {},
            onGoBack: () {},
            onShowFolderBottomSheet: (_, {required isRoot}) {},
            onShowFolderContextMenu: (_, offset, {required isRoot}) {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.byType(FolderDetailView), findsOneWidget);
      // 子目录与歌曲两个网格必须共用同一个缩放容器：各自建一个 builder 时，
      // 上游网格换档后的高度变化不会被算进下游的滚动补偿（瞬间被顶走一截）。
      expect(find.byType(FolderZoomSliverBuilder), findsOneWidget);
    });
  });

  group('Layout Smoke Tests - Media Library All Tabs & Switching', () {
    testWidgets('LibraryPage - switches through all tabs in landscape without errors', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late ProviderContainer container;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container = ProviderContainer(
            overrides: [
              settingsServiceProvider.overrideWith((ref) => settingsService),
              audioServiceProvider.overrideWith((ref) => audioService),
              audioSnapshotProvider.overrideWith((ref) => audioSnapshot),
              audioCurrentMusicProvider.overrideWith((ref) => audioSnapshot.currentMusic),
              scannerServiceProvider.overrideWith((ref) => scannerService),
              albumLibraryProvider.overrideWith((ref) => Stream.value(demoData.albums)),
              artistLibraryProvider.overrideWith((ref) => Stream.value(demoArtists)),
              playlistServiceProvider.overrideWith((ref) => playlistService),
              recentlyPlayedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
              mostPlayedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
              recentlyAddedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
              isProUnlockedProvider.overrideWith((ref) => true),
              isEffectiveWaveformEnabledProvider.overrideWith((ref) => true),
            ],
          ),
          child: OKToast(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: const Locale('zh'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const MediaQuery(
                data: MediaQueryData(
                  size: Size(1280, 800),
                  padding: EdgeInsets.only(top: 32, bottom: 0),
                ),
                child: SizedBox(
                  width: 1280,
                  height: 800,
                  child: Material(child: LibraryPage(useSidebar: true)),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);

      // Verify switching through all 7 library sub tabs in landscape
      for (int i = 0; i < 7; i++) {
        container.read(libraryActiveTabIndexProvider.notifier).set(i);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('LibraryDashboardView - every entry card is a drag source', (tester) async {
      // The dashboard is pushed as its own route (`library_dashboard`), so the
      // tab-switching smoke test above never renders it. Render it directly with
      // a viewport tall enough that every sliver section is actually built.
      tester.view.physicalSize = const Size(1440, 3400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final songs = demoData.songs;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: ProviderContainer(
            overrides: [
              settingsServiceProvider.overrideWith((ref) => settingsService),
              audioServiceProvider.overrideWith((ref) => audioService),
              audioSnapshotProvider.overrideWith((ref) => audioSnapshot),
              audioCurrentMusicProvider.overrideWith((ref) => audioSnapshot.currentMusic),
              scannerServiceProvider.overrideWith((ref) => scannerService),
              albumLibraryProvider.overrideWith((ref) => Stream.value(demoData.albums)),
              artistLibraryProvider.overrideWith((ref) => Stream.value(demoArtists)),
              playlistServiceProvider.overrideWith((ref) => playlistService),
              recentlyPlayedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
              mostPlayedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
              recentlyAddedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
              genreLibraryProvider.overrideWith(
                (ref) => Stream.value([
                  GenreSummary(name: 'Pop', songCount: songs.length, songs: songs),
                ]),
              ),
              yearLibraryProvider.overrideWith(
                (ref) => Stream.value([
                  YearSummary(year: 2024, songCount: songs.length, songs: songs),
                ]),
              ),
              isProUnlockedProvider.overrideWith((ref) => true),
              isEffectiveWaveformEnabledProvider.overrideWith((ref) => true),
            ],
          ),
          child: OKToast(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: const Locale('zh'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Material(
                child: SizedBox(
                  width: 1440,
                  height: 3400,
                  child: LibraryDashboardView(
                    contentTopPadding: 0,
                    contentLeftPadding: 0,
                    onNavigateToSubIndex: (_) {},
                    onOpenSearch: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);

      // Each of the five dashboard entry types must be wrapped by its drag
      // source, otherwise that row silently loses drag support.
      expect(find.byType(DraggableSongItem), findsWidgets, reason: 'songs row');
      expect(find.byType(DraggableAlbumItem), findsWidgets, reason: 'albums row');
      expect(find.byType(DraggableArtistItem), findsWidgets, reason: 'artists row');
      expect(find.byType(DraggableGenreItem), findsWidgets, reason: 'genres row');
      expect(find.byType(DraggableYearItem), findsWidgets, reason: 'years row');
    });

    testWidgets('LibraryDashboardView - 五类条目均支持右键菜单', (tester) async {
      // 该视图以独立路由（`library_dashboard`）呈现，因此需要直接渲染；
      // 视口给足高度，保证每个 sliver 区块都真正 build 出来。
      tester.view.physicalSize = const Size(1440, 3400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final songs = demoData.songs;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: ProviderContainer(
            overrides: [
              settingsServiceProvider.overrideWith((ref) => settingsService),
              audioServiceProvider.overrideWith((ref) => audioService),
              audioSnapshotProvider.overrideWith((ref) => audioSnapshot),
              audioCurrentMusicProvider.overrideWith((ref) => audioSnapshot.currentMusic),
              scannerServiceProvider.overrideWith((ref) => scannerService),
              albumLibraryProvider.overrideWith((ref) => Stream.value(demoData.albums)),
              artistLibraryProvider.overrideWith((ref) => Stream.value(demoArtists)),
              playlistServiceProvider.overrideWith((ref) => playlistService),
              recentlyPlayedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
              mostPlayedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
              recentlyAddedSongsProvider.overrideWith((ref, range) => Stream.value(demoInsightEntries)),
              genreLibraryProvider.overrideWith(
                (ref) => Stream.value([
                  GenreSummary(name: 'Pop', songCount: songs.length, songs: songs),
                ]),
              ),
              yearLibraryProvider.overrideWith(
                (ref) => Stream.value([
                  YearSummary(year: 2024, songCount: songs.length, songs: songs),
                ]),
              ),
              isProUnlockedProvider.overrideWith((ref) => true),
              isEffectiveWaveformEnabledProvider.overrideWith((ref) => true),
            ],
          ),
          child: OKToast(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: const Locale('zh'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Material(
                child: SizedBox(
                  width: 1440,
                  height: 3400,
                  child: LibraryDashboardView(
                    contentTopPadding: 0,
                    contentLeftPadding: 0,
                    onNavigateToSubIndex: (_) {},
                    onOpenSearch: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);

      Future<void> expectContextMenuOn(
        Finder finder, {
        required String reason,
      }) async {
        await tester.tap(finder.first, buttons: kSecondaryMouseButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(
          find.byType(PopupMenuItem<String>),
          findsWidgets,
          reason: '$reason 右键后应弹出操作菜单',
        );

        // 点击菜单外的遮罩关闭，避免影响下一类条目
        await tester.tapAt(const Offset(2, 2));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }

      await expectContextMenuOn(find.byType(DraggableSongItem), reason: 'songs row');
      await expectContextMenuOn(find.byType(DraggableAlbumItem), reason: 'albums row');
      await expectContextMenuOn(find.byType(DraggableArtistItem), reason: 'artists row');
      await expectContextMenuOn(find.byType(DraggableGenreItem), reason: 'genres row');
      await expectContextMenuOn(find.byType(DraggableYearItem), reason: 'years row');
    });

    testWidgets('LibraryPage - renders hierarchical menu in portrait and navigates to subpage', (tester) async {
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createTestWidget(child: const LibraryPage()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);

      // In portrait mode, TabBar should not be present; menu items should be displayed
      expect(find.byType(Tab), findsNothing);
      expect(find.byType(AlbumsTab), findsNothing);

      // Find one of the menu items (e.g. Playlist or Albums) and tap
      final albumFinder = find.text('Albums');
      if (albumFinder.evaluate().isNotEmpty) {
        await tester.tap(albumFinder.first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byType(AlbumsTab), findsOneWidget);

        // Test handleBackPressed returns true and pops back to portrait index view
        final libraryState = tester.state<LibraryPageState>(find.byType(LibraryPage));
        final handled = libraryState.handleBackPressed();
        expect(handled, isTrue);

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byType(AlbumsTab), findsNothing);

        // Subsequent back press at index view should return false
        expect(libraryState.handleBackPressed(), isFalse);
      }
    });

    testWidgets('PlaylistTab - renders playlists and controls', (tester) async {
      await tester.pumpWidget(
        createTestWidget(child: const SafeArea(child: PlaylistTab())),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.byType(PlaylistTab), findsOneWidget);
    });

    testWidgets('RecentlyPlayedTab - renders time range and song entries', (tester) async {
      await tester.pumpWidget(
        createTestWidget(child: const SafeArea(child: RecentlyPlayedTab())),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.byType(RecentlyPlayedTab), findsOneWidget);
    });

    testWidgets('MostPlayedTab - renders ranked items and play counts', (tester) async {
      await tester.pumpWidget(
        createTestWidget(child: const SafeArea(child: MostPlayedTab())),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.byType(MostPlayedTab), findsOneWidget);
    });

    testWidgets('RecentlyAddedTab - renders timeline items', (tester) async {
      await tester.pumpWidget(
        createTestWidget(child: const SafeArea(child: RecentlyAddedTab())),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.byType(RecentlyAddedTab), findsOneWidget);
    });

    testWidgets('AlbumsTab - 2D Grid and 3D Cover Flow modes', (tester) async {
      // 2D Grid mode
      await tester.pumpWidget(
        createTestWidget(child: const SafeArea(child: AlbumsTab(initial3DView: false))),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      expect(find.byType(AlbumsTab), findsOneWidget);

      // 3D Cover Flow mode
      await tester.pumpWidget(
        createTestWidget(child: const SafeArea(child: AlbumsTab(initial3DView: true, initial3DIndex: 1))),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    });

    testWidgets('ArtistsTab - renders artist grid, avatars and search', (tester) async {
      await tester.pumpWidget(
        createTestWidget(child: const SafeArea(child: ArtistsTab())),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.byType(ArtistsTab), findsOneWidget);
    });

    testWidgets('AlbumDetailPage - renders album header and song list', (tester) async {
      final sampleAlbum = demoData.albums.first;
      await tester.pumpWidget(
        createTestWidget(
          child: AlbumDetailPage(album: sampleAlbum),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.byType(AlbumDetailPage), findsOneWidget);
    });

    testWidgets('ArtistDetailPage - renders artist header and grouped sections', (tester) async {
      final sampleArtist = demoArtists.first;
      await tester.pumpWidget(
        createTestWidget(
          child: ArtistDetailPage(artist: sampleArtist),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.byType(ArtistDetailPage), findsOneWidget);
    });
  });

  group('Layout Smoke Tests - Playback Queue Page', () {
    testWidgets('QueuePage - renders normal queue, history, and random queue', (tester) async {
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createTestWidget(child: const QueuePage()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byType(QueuePage), findsOneWidget);

      // Switch SegmentedButton / Tabs if available
      final segmentFinder = find.byType(SegmentedButton<int>);
      if (segmentFinder.evaluate().isNotEmpty) {
        await tester.tap(segmentFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('QueuePage - Responsive dimensions (Phone, Tablet, Desktop)', (tester) async {
      const testSizes = [
        Size(390, 844),   // Mobile portrait
        Size(820, 1180),  // Tablet portrait
        Size(1280, 800),  // Desktop
      ];

      for (final size in testSizes) {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          createTestWidget(child: const QueuePage(), logicalSize: size),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('QueuePage - Portrait hides zoom button and shows floating more menu on scroll', (tester) async {
      tester.view.physicalSize = const Size(390 * 2.0, 844 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createTestWidget(child: const QueuePage(), logicalSize: const Size(390, 844)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // 竖屏下，视图切换按钮在顶部区域和整页中均隐藏
      expect(find.byType(LibraryZoomButton), findsNothing);

      // 未向下滚动时，浮动按钮处于隐藏状态 (scale 为 0)
      final moreButtonFinder = find.byIcon(AppIcons.pick(AppIcons.moreVertical, Icons.more_vert_rounded));
      expect(moreButtonFinder, findsOneWidget);
      final animatedScaleFinder = find.ancestor(
        of: moreButtonFinder,
        matching: find.byType(AnimatedScale),
      );
      final initialScale = tester.widget<AnimatedScale>(animatedScaleFinder).scale;
      expect(initialScale, 0.0);

      // 向下拖动列表以触发滚动阈值
      await tester.drag(find.byType(ReorderableListView), const Offset(0, -200));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // 滚动后浮动按钮显示 (scale 变为 1.0)
      final scrolledScale = tester.widget<AnimatedScale>(animatedScaleFinder).scale;
      expect(scrolledScale, 1.0);

      // 点击浮动按钮弹出菜单
      await tester.tap(moreButtonFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // 弹出的菜单中包含排序、定位当前播放、清空队列
      final l10n = AppLocalizations.of(tester.element(find.byType(QueuePage)))!;
      expect(find.text(l10n.sort), findsOneWidget);
      expect(find.text(l10n.locateCurrentSong), findsOneWidget);
      expect(find.text(l10n.clearQueue), findsOneWidget);
      // 浮动菜单中不显示列表视图/网格视图缩放项
      expect(find.text(l10n.listView), findsNothing);
      expect(find.text(l10n.gridView), findsNothing);
    });

    testWidgets('QueuePage - Landscape displays zoom button in header and hides portrait floating menu', (tester) async {
      tester.view.physicalSize = const Size(1280 * 2.0, 800 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createTestWidget(child: const QueuePage(), logicalSize: const Size(1280, 800)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // 横屏下顶部固定区域显示视图切换按钮
      expect(find.byType(LibraryZoomButton), findsOneWidget);

      // 横屏下不渲染竖屏专用的浮动按钮
      expect(find.byIcon(AppIcons.pick(AppIcons.moreVertical, Icons.more_vert_rounded)), findsNothing);
    });
  });
}

