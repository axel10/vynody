import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oktoast/oktoast.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/pages/main_layout_riverpod.dart';
import 'package:vynody/pages/playlist_detail_page.dart';
import 'package:vynody/pages/playlist_tab.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/playback_source.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/widgets/library_category_header.dart';
import 'package:zoomable_sliver_grid/zoomable_sliver_grid.dart';

import '../widgets/helpers/mobile_screenshot_harness.dart' hide Playlist;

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

class _TestPlaylistService extends PlaylistService {
  final List<Playlist> _customPlaylists = [];

  _TestPlaylistService([List<Playlist>? initial]) {
    if (initial != null) {
      _customPlaylists.addAll(initial);
    }
  }

  @override
  List<Playlist> get playlists => List.unmodifiable(_customPlaylists);

  @override
  Future<Playlist> createPlaylist(String name) async {
    final pl = Playlist(
      id: 'test_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
    );
    _customPlaylists.add(pl);
    notifyListeners();
    return pl;
  }

  @override
  Future<void> addSongsToPlaylist(String playlistId, List<MusicFile> songs) async {
    final index = _customPlaylists.indexWhere((p) => p.id == playlistId);
    if (index != -1) {
      final updated = _customPlaylists[index].copyWith(
        songs: [..._customPlaylists[index].songs, ...songs],
      );
      _customPlaylists[index] = updated;
      notifyListeners();
    }
  }

  @override
  Future<void> updateSongsInPlaylist(
    String playlistId,
    List<MusicFile> newSongs,
  ) async {
    final index = _customPlaylists.indexWhere((p) => p.id == playlistId);
    if (index != -1) {
      _customPlaylists[index] = _customPlaylists[index].copyWith(
        songs: newSongs,
      );
      notifyListeners();
    }
  }

  @override
  Future<void> reorderPlaylists(List<Playlist> newPlaylists) async {
    _customPlaylists
      ..clear()
      ..addAll(newPlaylists);
    notifyListeners();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testTempDir;
  late TestSettingsService settingsService;
  late MockAudioService audioService;
  late MockScannerService scannerService;
  late _TestPlaylistService playlistService;
  late AudioSnapshot snapshot;

  setUpAll(() async {
    testTempDir = Directory.systemTemp.createTempSync('playlist_tab_test_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(testTempDir);
    await loadMobileTestFonts();
  });

  tearDownAll(() {
    try {
      if (testTempDir.existsSync()) {
        testTempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settingsService = TestSettingsService(prefs);

    snapshot = AudioSnapshot(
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

    scannerService = MockScannerService(
      rootFolders: const [],
    );

    playlistService = _TestPlaylistService();
  });

  Widget buildTestWidget({WidgetRef? outRef, ProviderContainer? container}) {
    final app = MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(
        body: PlaylistTab(),
      ),
    );

    if (container != null) {
      return UncontrolledProviderScope(
        container: container,
        child: OKToast(child: app),
      );
    }

    return ProviderScope(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        audioServiceProvider.overrideWith((ref) => audioService),
        audioSnapshotProvider.overrideWith((ref) => snapshot),
        audioCurrentMusicProvider.overrideWith((ref) => null),
        scannerServiceProvider.overrideWith((ref) => scannerService),
        playlistServiceProvider.overrideWith((ref) => playlistService),
      ],
      child: OKToast(child: app),
    );
  }

  testWidgets('PlaylistTab navigates to detail and pops when selectedPlaylistId is set to null',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final testPlaylist = await playlistService.createPlaylist('我的专属歌单');
    await playlistService.addSongsToPlaylist(testPlaylist.id, [
      const MusicFile(
        path: '/test/music/song1.mp3',
        name: 'song1.mp3',
        title: '测试曲目一',
        artist: '测试歌手',
        durationMillis: 180000,
      ),
    ]);

    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        audioServiceProvider.overrideWith((ref) => audioService),
        audioSnapshotProvider.overrideWith((ref) => snapshot),
        audioCurrentMusicProvider.overrideWith((ref) => null),
        scannerServiceProvider.overrideWith((ref) => scannerService),
        playlistServiceProvider.overrideWith((ref) => playlistService),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(buildTestWidget(container: container));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('我的专属歌单'), findsOneWidget);

    // Tap on playlist item to open detail
    await tester.tap(find.text('我的专属歌单'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(PlaylistDetailPage), findsOneWidget);
    expect(container.read(selectedPlaylistIdProvider), testPlaylist.id);

    // Now simulate clicking "All Playlists" in Rail: selectedPlaylistIdProvider -> null
    container.read(selectedPlaylistIdProvider.notifier).set(null);
    await tester.pumpAndSettle();

    // Detail page should be popped back to PlaylistTab list!
    expect(find.byType(PlaylistDetailPage), findsNothing);
    expect(find.text('我的专属歌单'), findsOneWidget);
  });

  testWidgets('PlaylistTab switches directly from playlist A to playlist B',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final playlistA = await playlistService.createPlaylist('歌单A');
    final playlistB = await playlistService.createPlaylist('歌单B');
    await playlistService.addSongsToPlaylist(playlistA.id, [
      const MusicFile(
        path: '/test/music/songA.mp3',
        name: 'songA.mp3',
        title: '曲目A',
        artist: '歌手A',
        durationMillis: 180000,
      ),
    ]);
    await playlistService.addSongsToPlaylist(playlistB.id, [
      const MusicFile(
        path: '/test/music/songB.mp3',
        name: 'songB.mp3',
        title: '曲目B',
        artist: '歌手B',
        durationMillis: 200000,
      ),
    ]);

    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        audioServiceProvider.overrideWith((ref) => audioService),
        audioSnapshotProvider.overrideWith((ref) => snapshot),
        audioCurrentMusicProvider.overrideWith((ref) => null),
        scannerServiceProvider.overrideWith((ref) => scannerService),
        playlistServiceProvider.overrideWith((ref) => playlistService),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(buildTestWidget(container: container));
    await tester.pumpAndSettle();

    // Open playlist A
    await tester.tap(find.text('歌单A'));
    await tester.pumpAndSettle();

    expect(find.byType(PlaylistDetailPage), findsOneWidget);
    expect(find.text('曲目A'), findsOneWidget);
    expect(container.read(selectedPlaylistIdProvider), playlistA.id);

    // Switch to playlist B via provider (like clicking playlist B on rail)
    container.read(selectedPlaylistIdProvider.notifier).set(playlistB.id);
    await tester.pumpAndSettle();

    expect(find.byType(PlaylistDetailPage), findsOneWidget);
    expect(find.text('曲目B'), findsOneWidget);
    expect(find.text('曲目A'), findsNothing);
    expect(container.read(selectedPlaylistIdProvider), playlistB.id);
  });

  testWidgets(
      'PlaylistTab shows reorder drag handles in multi-selection mode and locks favorites',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // Create favorite playlist at index 0 and two custom playlists
    final fav = Playlist(id: PlaylistService.favoritePlaylistId, name: '收藏');
    final p1 = await playlistService.createPlaylist('歌单1');
    final p2 = await playlistService.createPlaylist('歌单2');
    await playlistService.reorderPlaylists([fav, p1, p2]);

    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        audioServiceProvider.overrideWith((ref) => audioService),
        audioSnapshotProvider.overrideWith((ref) => snapshot),
        audioCurrentMusicProvider.overrideWith((ref) => null),
        scannerServiceProvider.overrideWith((ref) => scannerService),
        playlistServiceProvider.overrideWith((ref) => playlistService),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(buildTestWidget(container: container));
    await tester.pumpAndSettle();

    // In normal mode, no drag_handle_rounded icons should be present
    expect(find.byIcon(AppIcons.pick(AppIcons.dragHandle, Icons.drag_handle_rounded)), findsNothing);

    // Long press '歌单1' to enter multi-selection mode
    await tester.longPress(find.text('歌单1'));
    await tester.pumpAndSettle();

    // Reorder drag handles should now appear for custom playlists
    expect(find.byIcon(AppIcons.pick(AppIcons.dragHandle, Icons.drag_handle_rounded)), findsWidgets);

    // There should be exactly 2 handles (for p1 and p2), since favorites at index 0 is locked
    expect(find.byIcon(AppIcons.pick(AppIcons.dragHandle, Icons.drag_handle_rounded)), findsNWidgets(2));
  });

  testWidgets(
      'PlaylistDetailPage shows reorder drag handles for songs in multi-selection mode',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final playlist = await playlistService.createPlaylist('测试歌单');
    await playlistService.addSongsToPlaylist(playlist.id, [
      const MusicFile(
        path: '/test/music/song1.mp3',
        name: 'song1.mp3',
        title: '曲目1',
        artist: '歌手1',
      ),
      const MusicFile(
        path: '/test/music/song2.mp3',
        name: 'song2.mp3',
        title: '曲目2',
        artist: '歌手2',
      ),
    ]);

    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        audioServiceProvider.overrideWith((ref) => audioService),
        audioSnapshotProvider.overrideWith((ref) => snapshot),
        audioCurrentMusicProvider.overrideWith((ref) => null),
        scannerServiceProvider.overrideWith((ref) => scannerService),
        playlistServiceProvider.overrideWith((ref) => playlistService),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(buildTestWidget(container: container));
    await tester.pumpAndSettle();

    // Open detail page
    await tester.tap(find.text('测试歌单'));
    await tester.pumpAndSettle();

    expect(find.byType(PlaylistDetailPage), findsOneWidget);
    expect(find.text('曲目1'), findsOneWidget);
    expect(find.text('曲目2'), findsOneWidget);

    // In normal mode, no reorder handles are present
    expect(find.byIcon(AppIcons.pick(AppIcons.dragHandle, Icons.drag_handle_rounded)), findsNothing);

    // Long press on 曲目1 to enter multi-selection mode
    await tester.longPress(find.text('曲目1'));
    await tester.pumpAndSettle();

    // Reorder drag handles should now appear for both songs
    expect(find.byIcon(AppIcons.pick(AppIcons.dragHandle, Icons.drag_handle_rounded)), findsNWidgets(2));
  });

  testWidgets(
      'PlaylistDetailPage uses ZoomReorderableSliverGrid with direct drag in normal and multi-selection modes',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final playlist = await playlistService.createPlaylist('拖拽测试歌单');
    await playlistService.addSongsToPlaylist(playlist.id, [
      const MusicFile(
        path: '/test/music/song1.mp3',
        name: 'song1.mp3',
        title: '曲目1',
        artist: '歌手1',
      ),
      const MusicFile(
        path: '/test/music/song2.mp3',
        name: 'song2.mp3',
        title: '曲目2',
        artist: '歌手2',
      ),
    ]);

    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        audioServiceProvider.overrideWith((ref) => audioService),
        audioSnapshotProvider.overrideWith((ref) => snapshot),
        audioCurrentMusicProvider.overrideWith((ref) => null),
        scannerServiceProvider.overrideWith((ref) => scannerService),
        playlistServiceProvider.overrideWith((ref) => playlistService),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(buildTestWidget(container: container));
    await tester.pumpAndSettle();

    // Open detail page
    await tester.tap(find.text('拖拽测试歌单'));
    await tester.pumpAndSettle();

    expect(find.byType(PlaylistDetailPage), findsOneWidget);

    // Normal mode: ZoomReorderableSliverGrid is active without visible handles
    final normalGrid = tester.widget<ZoomReorderableSliverGrid>(
      find.byType(ZoomReorderableSliverGrid),
    );
    expect(normalGrid.showHandles, isFalse);
    expect(normalGrid.enableDirectDrag, isTrue);
    expect(normalGrid.itemDragItemBuilder, isNotNull);
    expect(normalGrid.directDragPreviewBuilder, isNotNull);

    // Trigger itemDragItemBuilder for single item
    final singleItem = await normalGrid.itemDragItemBuilder!(
      0,
      {0},
      {},
    );
    expect(singleItem, isNotNull);
    expect(singleItem.localData, containsPair('paths', ['/test/music/song1.mp3']));

    // Long press to enter multi-selection
    await tester.longPress(find.text('曲目1'));
    await tester.pumpAndSettle();

    final multiSelectGrid = tester.widget<ZoomReorderableSliverGrid>(
      find.byType(ZoomReorderableSliverGrid),
    );
    expect(multiSelectGrid.showHandles, isTrue);
    expect(multiSelectGrid.enableDirectDrag, isTrue);

    // Trigger itemDragItemBuilder for batch selection
    final batchItem = await multiSelectGrid.itemDragItemBuilder!(
      0,
      {0},
      {},
    );
    expect(batchItem, isNotNull);
    expect(batchItem.localData, containsPair('paths', ['/test/music/song1.mp3']));
  });

  testWidgets(
      'PlaylistTab uses ZoomReorderableSliverGrid with direct drag in normal mode',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fav = Playlist(id: PlaylistService.favoritePlaylistId, name: '收藏');
    final p1 = await playlistService.createPlaylist('摇滚歌单');
    await playlistService.reorderPlaylists([fav, p1]);
    await playlistService.addSongsToPlaylist(p1.id, [
      const MusicFile(
        path: '/test/music/rock.mp3',
        name: 'rock.mp3',
        title: 'Rock Song',
      ),
    ]);

    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        audioServiceProvider.overrideWith((ref) => audioService),
        audioSnapshotProvider.overrideWith((ref) => snapshot),
        audioCurrentMusicProvider.overrideWith((ref) => null),
        scannerServiceProvider.overrideWith((ref) => scannerService),
        playlistServiceProvider.overrideWith((ref) => playlistService),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(buildTestWidget(container: container));
    await tester.pumpAndSettle();

    expect(find.byType(PlaylistTab), findsOneWidget);

    final grid = tester.widget<ZoomReorderableSliverGrid>(
      find.byType(ZoomReorderableSliverGrid),
    );
    expect(grid.showHandles, isFalse);
    expect(grid.enableDirectDrag, isTrue);
    expect(grid.lockedIndices, contains(0));
    expect(grid.minInsertIndex, 1);
    expect(grid.itemDragItemBuilder, isNotNull);
    expect(grid.directDragPreviewBuilder, isNotNull);

    // Test dragging playlist at index 1 extracts its songs
    final dragItem = await grid.itemDragItemBuilder!(
      1,
      {1},
      {},
    );
    expect(dragItem, isNotNull);
    expect(dragItem.localData, containsPair('paths', ['/test/music/rock.mp3']));
  });

  testWidgets('PlaylistTab header exposes Play All and Shuffle Play actions',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final recordingAudio = _RecordingAudioService(
      snapshot: snapshot,
      visualizerStream: const Stream.empty(),
    );

    final p1 = await playlistService.createPlaylist('歌单A');
    final p2 = await playlistService.createPlaylist('歌单B');
    const song1 = MusicFile(
      path: '/test/music/a.mp3',
      name: 'a.mp3',
      title: 'Song A',
    );
    const song2 = MusicFile(
      path: '/test/music/b.mp3',
      name: 'b.mp3',
      title: 'Song B',
    );
    const song3 = MusicFile(
      path: '/test/music/c.mp3',
      name: 'c.mp3',
      title: 'Song C',
    );
    await playlistService.addSongsToPlaylist(p1.id, [song1, song2]);
    await playlistService.addSongsToPlaylist(p2.id, [song2, song3]);

    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
        audioServiceProvider.overrideWith((ref) => recordingAudio),
        audioSnapshotProvider.overrideWith((ref) => snapshot),
        audioCurrentMusicProvider.overrideWith((ref) => null),
        scannerServiceProvider.overrideWith((ref) => scannerService),
        playlistServiceProvider.overrideWith((ref) => playlistService),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(buildTestWidget(container: container));
    await tester.pumpAndSettle();

    final headerFinder = find.byType(LibraryCategoryHeader);
    final playAllFinder = find.descendant(
      of: headerFinder,
      matching: find.byIcon(AppIcons.pick(AppIcons.play, Icons.play_arrow_rounded)),
    );
    final shuffleFinder = find.descendant(
      of: headerFinder,
      matching: find.byIcon(AppIcons.pick(AppIcons.shuffle, Icons.shuffle_rounded)),
    );
    expect(playAllFinder, findsOneWidget);
    expect(shuffleFinder, findsOneWidget);

    await tester.tap(playAllFinder);
    await tester.pump();

    expect(recordingAudio.lastQueue?.map((s) => s.path).toList(), [
      '/test/music/a.mp3',
      '/test/music/b.mp3',
      '/test/music/c.mp3',
    ]);
    expect(recordingAudio.lastSource?.type, PlaybackSourceType.playlist);
    expect(recordingAudio.lastSource?.id, 'all_playlists');

    await tester.tap(shuffleFinder);
    await tester.pump();

    expect(recordingAudio.lastQueue?.map((s) => s.path).toSet(), {
      '/test/music/a.mp3',
      '/test/music/b.mp3',
      '/test/music/c.mp3',
    });
    expect(recordingAudio.lastQueue?.length, 3);
    expect(recordingAudio.lastSource?.type, PlaybackSourceType.playlist);
    expect(recordingAudio.lastSource?.id, 'all_playlists_shuffled');
  });
}

class _RecordingAudioService extends MockAudioService {
  _RecordingAudioService({
    required super.snapshot,
    required super.visualizerStream,
  });

  List<MusicFile>? lastQueue;
  PlaybackSource? lastSource;

  @override
  Future<void> playPlaylist(
    List<MusicFile> playlist, {
    int initialIndex = 0,
    PlaybackSource? source,
    PlaybackReason reason = PlaybackReason.user,
    bool autoPlay = true,
    bool expandToParentPlaylist = true,
  }) async {
    lastQueue = playlist;
    lastSource = source;
  }
}
