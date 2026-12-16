import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'dart:typed_data';
import 'package:audio_core/audio_core.dart';
import 'package:vynody/widgets/animated_play_pause_button.dart';
import 'package:vynody/widgets/floating_dock_bottom_bar.dart';
import 'package:vynody/widgets/mini_player_widgets.dart';
import 'package:vynody/pages/main_layout_riverpod.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/layout_constants.dart';

class _MockAudioService extends Fake implements AudioService {
  int nextCount = 0;
  int previousCount = 0;
  MusicFile? mockNextMusic;
  MusicFile? mockPreviousMusic;

  @override
  Stream<FftFrame>? get miniPlayerFftStream => null;

  @override
  Uint8List? getCachedArtwork(String? path) => null;

  @override
  MusicFile? get nextMusic => mockNextMusic;

  @override
  MusicFile? get previousMusic => mockPreviousMusic;

  @override
  Future<void> next({PlaybackReason reason = PlaybackReason.user}) async {
    nextCount++;
  }

  @override
  Future<void> previous({PlaybackReason reason = PlaybackReason.user}) async {
    previousCount++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FloatingDockScrollHelper.traceEnabled = false;
  });

  late SettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settings = SettingsService(prefs);
  });

  Widget buildTestWidget({
    required Size screenSize,
    required EdgeInsets padding,
    TargetPlatform platform = TargetPlatform.iOS,
    MusicFile? currentMusic,
    ValueChanged<int>? onDestinationSelected,
    AudioService? audioService,
  }) {
    return ProviderScope(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settings),
        audioServiceProvider.overrideWith(
          (ref) => audioService ?? _MockAudioService(),
        ),
        audioCurrentMusicProvider.overrideWith((ref) => currentMusic),
        audioIsPlayingProvider.overrideWith((ref) => false),
        audioIsBufferingProvider.overrideWith((ref) => false),
        audioProgressProvider.overrideWith((ref) => 0.0),
        audioPositionProvider.overrideWith((ref) => Duration.zero),
        audioDurationProvider.overrideWith((ref) => Duration.zero),
      ],
      child: MaterialApp(
        theme: ThemeData(platform: platform),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: MediaQuery(
          data: MediaQueryData(
            size: screenSize,
            padding: padding,
          ),
          child: Stack(
            children: [
              FloatingDockBottomBar(
                currentIndex: 0,
                onDestinationSelected: onDestinationSelected ?? (_) {},
                isPlayback: false,
                isHidden: false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('FloatingDockBottomBar on iPhone uses bottomPadding - 14 (20pt)',
      (tester) async {
    // iPhone 15: width 393, height 852, bottomPadding 34
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildTestWidget(
        screenSize: const Size(393, 852),
        padding: const EdgeInsets.only(bottom: 34.0),
        platform: TargetPlatform.iOS,
      ),
    );
    await tester.pumpAndSettle();

    final animatedPositionedFinder = find.byType(AnimatedPositioned);
    expect(animatedPositionedFinder, findsOneWidget);
    final animatedPositioned =
        tester.widget<AnimatedPositioned>(animatedPositionedFinder);
    expect(animatedPositioned.bottom, 20.0);
  });

  testWidgets('FloatingDockBottomBar on iPad uses bottomPadding + 8 (28pt)',
      (tester) async {
    // iPad portrait: width 810, height 1080, bottomPadding 20
    tester.view.physicalSize = const Size(810, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildTestWidget(
        screenSize: const Size(810, 1080),
        padding: const EdgeInsets.only(bottom: 20.0),
        platform: TargetPlatform.iOS,
      ),
    );
    await tester.pumpAndSettle();

    final animatedPositionedFinder = find.byType(AnimatedPositioned);
    expect(animatedPositionedFinder, findsOneWidget);
    final animatedPositioned =
        tester.widget<AnimatedPositioned>(animatedPositionedFinder);
    expect(animatedPositioned.bottom, 28.0);
  });

  testWidgets(
      'FloatingDockBottomBar on iPad with 0 padding falls back to 28pt',
      (tester) async {
    tester.view.physicalSize = const Size(810, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildTestWidget(
        screenSize: const Size(810, 1080),
        padding: EdgeInsets.zero,
        platform: TargetPlatform.iOS,
      ),
    );
    await tester.pumpAndSettle();

    final animatedPositionedFinder = find.byType(AnimatedPositioned);
    expect(animatedPositionedFinder, findsOneWidget);
    final animatedPositioned =
        tester.widget<AnimatedPositioned>(animatedPositionedFinder);
    expect(animatedPositioned.bottom, 28.0);
  });

  testWidgets(
      'FloatingDockBottomBar mini player buttons on iPad use size 26/32 with 8pt padding',
      (tester) async {
    tester.view.physicalSize = const Size(810, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const testSong = MusicFile(
      path: '/test.mp3',
      name: 'Test Song',
      title: 'Test Song',
      artist: 'Test Artist',
    );

    await tester.pumpWidget(
      buildTestWidget(
        screenSize: const Size(810, 1080),
        padding: const EdgeInsets.only(bottom: 20.0),
        platform: TargetPlatform.iOS,
        currentMusic: testSong,
      ),
    );
    await tester.pumpAndSettle();

    final prevNextButtons = tester.widgetList<MiniControlButton>(
      find.byType(MiniControlButton),
    ).toList();
    expect(prevNextButtons.length, 2);
    for (final btn in prevNextButtons) {
      expect(btn.iconSize, 26.0);
      expect(btn.padding, const EdgeInsets.all(8.0));
    }

    final playPauseButton = tester.widget<AnimatedPlayPauseButton>(
      find.byType(AnimatedPlayPauseButton),
    );
    expect(playPauseButton.size, 32.0);
    expect(playPauseButton.padding, const EdgeInsets.all(8.0));

    final miniArtwork = tester.widget<MiniArtwork>(
      find.byType(MiniArtwork),
    );
    expect(miniArtwork.size, 42.0);
  });

  testWidgets(
      'FloatingDockBottomBar mini player on iPhone hides previous button and uses 6pt padding',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const testSong = MusicFile(
      path: '/test.mp3',
      name: 'Test Song',
      title: 'Test Song',
      artist: 'Test Artist',
    );

    await tester.pumpWidget(
      buildTestWidget(
        screenSize: const Size(393, 852),
        padding: const EdgeInsets.only(bottom: 34.0),
        platform: TargetPlatform.iOS,
        currentMusic: testSong,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(AppIcons.pick(AppIcons.skipPrevious, Icons.skip_previous_rounded)), findsNothing);
    expect(find.byIcon(AppIcons.pick(AppIcons.skipNext, Icons.skip_next_rounded)), findsOneWidget);

    final prevNextButtons = tester.widgetList<MiniControlButton>(
      find.byType(MiniControlButton),
    ).toList();
    expect(prevNextButtons.length, 1);
    expect(prevNextButtons.first.iconSize, 20.0);
    expect(prevNextButtons.first.padding, const EdgeInsets.all(6.0));

    final playPauseButton = tester.widget<AnimatedPlayPauseButton>(
      find.byType(AnimatedPlayPauseButton),
    );
    expect(playPauseButton.size, 26.0);
    expect(playPauseButton.padding, const EdgeInsets.all(6.0));
  });

  testWidgets(
      'FloatingDockBottomBar smoothly collapses and shows active tab icon to expand',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const testSong = MusicFile(
      path: '/test.mp3',
      name: 'Test Song',
      title: 'Test Song',
      artist: 'Test Artist',
    );

    late WidgetRef capturedRef;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
          audioServiceProvider.overrideWith((ref) => _MockAudioService()),
          audioCurrentMusicProvider.overrideWith((ref) => testSong),
          audioIsPlayingProvider.overrideWith((ref) => false),
          audioIsBufferingProvider.overrideWith((ref) => false),
          audioProgressProvider.overrideWith((ref) => 0.0),
          audioPositionProvider.overrideWith((ref) => Duration.zero),
          audioDurationProvider.overrideWith((ref) => Duration.zero),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                return Stack(
                  children: [
                    FloatingDockBottomBar(
                      currentIndex: 0,
                      onDestinationSelected: (_) {},
                      isPlayback: false,
                      isHidden: false,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 默认展开态：显示歌曲标题
    expect(find.text('Test Song'), findsOneWidget);

    // 触发收起
    capturedRef.read(floatingDockCollapsedProvider.notifier).setCollapsed(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160)); // 中间过渡态
    await tester.pumpAndSettle(); // 完全收起

    // 收起态：最左侧包含当前 Tab 图标按钮（点击可展开）
    final expandIconFinder = find.byIcon(AppIcons.pick(AppIcons.folder, Icons.folder));
    expect(expandIconFinder, findsWidgets);

    // 验证收起态 Tab 按钮的点击区域尺寸（手机端至少 48x44）
    final inkWellFinder = find.ancestor(
      of: expandIconFinder.first,
      matching: find.byType(InkWell),
    );
    expect(inkWellFinder, findsOneWidget);
    final inkWellSize = tester.getSize(inkWellFinder);
    expect(inkWellSize.width, greaterThanOrEqualTo(48.0));
    expect(inkWellSize.height, greaterThanOrEqualTo(44.0));

    // 点击最左侧 Tab 图标展开
    await tester.tap(expandIconFinder.first);
    await tester.pumpAndSettle();

    // 展开后状态恢复
    expect(capturedRef.read(floatingDockCollapsedProvider), false);
  });

  testWidgets(
      'FloatingDockBottomBar collapses tabs by merging them into the capsule icon instead of sliding the row vertically',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const testSong = MusicFile(
      path: '/test.mp3',
      name: 'Test Song',
      title: 'Test Song',
      artist: 'Test Artist',
    );

    late WidgetRef capturedRef;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
          audioServiceProvider.overrideWith((ref) => _MockAudioService()),
          audioCurrentMusicProvider.overrideWith((ref) => testSong),
          audioIsPlayingProvider.overrideWith((ref) => false),
          audioIsBufferingProvider.overrideWith((ref) => false),
          audioProgressProvider.overrideWith((ref) => 0.0),
          audioPositionProvider.overrideWith((ref) => Duration.zero),
          audioDurationProvider.overrideWith((ref) => Duration.zero),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                return Stack(
                  children: [
                    FloatingDockBottomBar(
                      currentIndex: 0,
                      onDestinationSelected: (_) {},
                      isPlayback: false,
                      isHidden: false,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final settingsFinder = find.byIcon(AppIcons.pick(AppIcons.settings, Icons.settings_outlined));
    final shareFinder = find.byIcon(AppIcons.pick(AppIcons.share, Icons.share_outlined));
    expect(settingsFinder, findsWidgets);
    expect(shareFinder, findsWidgets);

    final expandedSettings = tester.getCenter(settingsFinder.first);
    final expandedShare = tester.getCenter(shareFinder.first);
    // 展开态：相邻图标各占一个槽位，横向相距一个槽宽
    expect(expandedSettings.dx - expandedShare.dx, greaterThan(40.0));

    capturedRef.read(floatingDockCollapsedProvider.notifier).setCollapsed(true);
    await tester.pump(); // 启动折叠形变

    // 逐帧采样，直到这一行图标淡尽：不依赖具体曲线，只看轨迹形状
    Offset? lastVisible;
    var minGap = double.infinity;
    for (var frame = 0; frame < 24; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (!tester.any(settingsFinder)) break;
      lastVisible = tester.getCenter(settingsFinder.first);
      if (tester.any(shareFinder)) {
        final gap = (lastVisible.dx - tester.getCenter(shareFinder.first).dx).abs();
        if (gap < minGap) minGap = gap;
      }
    }
    expect(lastVisible, isNotNull);

    // 合流：最右的图标贴到了前面图标的位置上（旧实现的间距始终是一个槽宽）
    expect(minGap, lessThan(8.0));
    // 方向是「左移 + 上移」，而不是整行图标一起上下位移
    expect(lastVisible!.dx, lessThan(expandedSettings.dx - 40.0));
    expect(lastVisible.dy, lessThan(expandedSettings.dy - 8.0));

    await tester.pumpAndSettle();
    // 完全收起后这一行不再残留图标，落点就是收起态胶囊里的那个单图标
    expect(settingsFinder, findsNothing);
    expect(shareFinder, findsNothing);
    final capsuleFinder = find.byIcon(AppIcons.pick(AppIcons.folder, Icons.folder));
    expect(capsuleFinder, findsOneWidget);
    expect(
      (tester.getCenter(capsuleFinder).dx - lastVisible.dx).abs(),
      lessThan(6.0),
    );

    // 再展开：图标铺回各自槽位
    capturedRef
        .read(floatingDockCollapsedProvider.notifier)
        .setCollapsed(false);
    await tester.pumpAndSettle();
    final restoredSettings = tester.getCenter(
      find.byIcon(AppIcons.pick(AppIcons.settings, Icons.settings_outlined)).first,
    );
    expect(restoredSettings.dx, closeTo(expandedSettings.dx, 1.0));
  });

  testWidgets(
      'FloatingDockBottomBar translates vertically and ignores pointer when scrolled past maxScrollOffset',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late WidgetRef capturedRef;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
          audioServiceProvider.overrideWith((ref) => _MockAudioService()),
          audioCurrentMusicProvider.overrideWith((ref) => null),
          audioIsPlayingProvider.overrideWith((ref) => false),
          audioIsBufferingProvider.overrideWith((ref) => false),
          audioProgressProvider.overrideWith((ref) => 0.0),
          audioPositionProvider.overrideWith((ref) => Duration.zero),
          audioDurationProvider.overrideWith((ref) => Duration.zero),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                return Stack(
                  children: [
                    FloatingDockBottomBar(
                      currentIndex: 0,
                      onDestinationSelected: (_) {},
                      isPlayback: false,
                      isHidden: false,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Transform getDockTransform() {
      return tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(AnimatedPositioned),
              matching: find.byType(Transform),
            )
            .first,
      );
    }

    // 默认原位：Transform 的 offset 应该为 0
    expect(getDockTransform().transform.getTranslation().y, 0.0);

    // 模拟向下滚动产生了 80px 位移
    capturedRef.read(floatingDockScrollOffsetProvider.notifier).setOffset(80.0);
    await tester.pump();

    expect(getDockTransform().transform.getTranslation().y, 80.0);

    // 当位移达到或超过最大上限 maxScrollOffset 时，IgnorePointer 忽略触控
    capturedRef
        .read(floatingDockScrollOffsetProvider.notifier)
        .setOffset(FloatingDockScrollHelper.maxScrollOffset);
    await tester.pump();

    final ignorePointerFinder = find.descendant(
      of: find.byType(FloatingDockBottomBar),
      matching: find.byType(IgnorePointer),
    );
    final ignorePointer = tester.widget<IgnorePointer>(
      ignorePointerFinder.first,
    );
    expect(ignorePointer.ignoring, true);
  });


  testWidgets(
      'FloatingDockBottomBar scales down slightly when collapsePrepProgress increases',
      (tester) async {
    late WidgetRef capturedRef;
    const testSong = MusicFile(
      path: '/test.mp3',
      name: 'Test Song',
      title: 'Test Song',
      artist: 'Test Artist',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsServiceProvider.overrideWith((ref) => settings),
          audioServiceProvider.overrideWith((ref) => _MockAudioService()),
          audioCurrentMusicProvider.overrideWith((ref) => testSong),
          audioIsPlayingProvider.overrideWith((ref) => false),
          audioIsBufferingProvider.overrideWith((ref) => false),
          audioProgressProvider.overrideWith((ref) => 0.0),
          audioPositionProvider.overrideWith((ref) => Duration.zero),
          audioDurationProvider.overrideWith((ref) => Duration.zero),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                return Stack(
                  children: [
                    FloatingDockBottomBar(
                      currentIndex: 0,
                      onDestinationSelected: (_) {},
                      isPlayback: false,
                      isHidden: false,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Find AnimatedScale widget
    final animatedScaleFinder = find.byType(AnimatedScale);
    expect(animatedScaleFinder, findsOneWidget);
    AnimatedScale scaleWidget = tester.widget(animatedScaleFinder);
    expect(scaleWidget.scale, 1.0);

    // Simulate progress 1.0
    capturedRef
        .read(floatingDockCollapseProgressProvider.notifier)
        .setProgress(1.0);
    await tester.pump();
    scaleWidget = tester.widget(animatedScaleFinder);
    expect(scaleWidget.scale, closeTo(0.95, 0.001));
  });

  testWidgets(
      'FloatingDockBottomBar contains 5 tabs without a redundant Play tab',
      (tester) async {
    await tester.pumpWidget(
      buildTestWidget(
        screenSize: const Size(393, 852),
        padding: const EdgeInsets.only(bottom: 34),
      ),
    );
    await tester.pumpAndSettle();

    // Verify 5 primary navigation tabs exist
    expect(find.byIcon(AppIcons.pick(AppIcons.folder, Icons.folder_outlined)), findsWidgets);
    expect(find.byIcon(AppIcons.pick(AppIcons.playlist, Icons.playlist_play_outlined)), findsWidgets);
    expect(find.byIcon(AppIcons.pick(AppIcons.queue, Icons.queue_music_outlined)), findsWidgets);
    expect(find.byIcon(AppIcons.pick(AppIcons.share, Icons.share_outlined)), findsWidgets);
    expect(find.byIcon(AppIcons.pick(AppIcons.settings, Icons.settings_outlined)), findsWidgets);

    // Verify play_circle_outline (the removed Play tab) is not in the dock tabs
    expect(find.byIcon(Icons.play_circle_outline), findsNothing);
    expect(find.byIcon(Icons.play_circle), findsNothing);
  });

  testWidgets(
      'Tapping mini player info triggers onDestinationSelected with kMainTabPlayback',
      (tester) async {
    int? selectedIndex;
    final testMusic = const MusicFile(
      path: '/test/song.mp3',
      name: 'song.mp3',
      title: 'Test Song',
      artist: 'Test Artist',
      durationMillis: 180000,
    );

    await tester.pumpWidget(
      buildTestWidget(
        screenSize: const Size(393, 852),
        padding: const EdgeInsets.only(bottom: 34),
        currentMusic: testMusic,
        onDestinationSelected: (index) {
          selectedIndex = index;
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Test Song'), findsOneWidget);
    await tester.tap(find.text('Test Song'));
    await tester.pumpAndSettle();

    expect(selectedIndex, equals(kMainTabPlayback));
  });

  testWidgets(
      'Playback FloatingDockBottomBar ignores scroll offset and keeps tabs tappable',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    int? selectedIndex;
    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settings),
        audioServiceProvider.overrideWith((ref) => _MockAudioService()),
        audioCurrentMusicProvider.overrideWith((ref) => null),
        audioIsPlayingProvider.overrideWith((ref) => false),
        audioIsBufferingProvider.overrideWith((ref) => false),
        audioProgressProvider.overrideWith((ref) => 0.0),
        audioPositionProvider.overrideWith((ref) => Duration.zero),
        audioDurationProvider.overrideWith((ref) => Duration.zero),
      ],
    );
    addTearDown(container.dispose);

    // 模拟底层列表页向下滚动导致 Dock 滑出屏幕
    container
        .read(floatingDockScrollOffsetProvider.notifier)
        .setOffset(FloatingDockScrollHelper.maxScrollOffset);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('zh'),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(393, 852),
              padding: EdgeInsets.only(bottom: 24.0),
            ),
            child: Stack(
              children: [
                FloatingDockBottomBar(
                  currentIndex: kMainTabFolders,
                  onDestinationSelected: (index) {
                    selectedIndex = index;
                  },
                  isPlayback: true,
                  isHidden: false,
                  hideMiniPlayer: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 确认按钮留在屏幕可视区域内，且没有被 IgnorePointer 屏蔽
    final settingsIcon = find.byIcon(AppIcons.pick(AppIcons.settings, Icons.settings_outlined)).first;
    expect(settingsIcon, findsOneWidget);
    final rect = tester.getRect(settingsIcon);
    expect(rect.bottom, lessThanOrEqualTo(852.0));

    await tester.tap(settingsIcon);
    await tester.pumpAndSettle();
    expect(selectedIndex, equals(kMainTabSettings));
  });

  testWidgets(
      'FloatingDockBottomBar song info area supports horizontal swipe to skip tracks',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final mockAudio = _MockAudioService()
      ..mockPreviousMusic = const MusicFile(
        path: '/prev.mp3',
        name: 'Prev Song',
        title: 'Previous Track',
        artist: 'Prev Artist',
      )
      ..mockNextMusic = const MusicFile(
        path: '/next.mp3',
        name: 'Next Song',
        title: 'Next Track',
        artist: 'Next Artist',
      );
    const testSong = MusicFile(
      path: '/test.mp3',
      name: 'Test Song',
      title: 'Swipeable Track',
      artist: 'Test Artist',
    );

    await tester.pumpWidget(
      buildTestWidget(
        screenSize: const Size(393, 852),
        padding: const EdgeInsets.only(bottom: 34.0),
        platform: TargetPlatform.iOS,
        currentMusic: testSong,
        audioService: mockAudio,
      ),
    );
    await tester.pumpAndSettle();

    final songTitleFinder = find.text('Swipeable Track');
    expect(songTitleFinder, findsOneWidget);

    // 轻微滑动未达阈值：不触发切歌
    await tester.drag(songTitleFinder, const Offset(-16.0, 0.0));
    await tester.pumpAndSettle();
    expect(mockAudio.nextCount, 0);
    expect(mockAudio.previousCount, 0);

    // 左滑超过阈值：切到下一首
    await tester.drag(songTitleFinder, const Offset(-80.0, 0.0));
    await tester.pumpAndSettle();
    expect(mockAudio.nextCount, 1);
    expect(mockAudio.previousCount, 0);

    // 右滑超过阈值：切到上一首
    await tester.drag(songTitleFinder, const Offset(80.0, 0.0));
    await tester.pumpAndSettle();
    expect(mockAudio.nextCount, 1);
    expect(mockAudio.previousCount, 1);
  });

  testWidgets(
      'FloatingDockBottomBar shows adjacent track info while dragging and applies damping when no previous track',
      (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final mockAudio = _MockAudioService()
      ..mockPreviousMusic = null
      ..mockNextMusic = const MusicFile(
        path: '/next.mp3',
        name: 'Next Song',
        title: 'Incoming Next Track',
        artist: 'Next Artist',
      );
    const testSong = MusicFile(
      path: '/test.mp3',
      name: 'Test Song',
      title: 'Current Track',
      artist: 'Current Artist',
    );

    await tester.pumpWidget(
      buildTestWidget(
        screenSize: const Size(393, 852),
        padding: const EdgeInsets.only(bottom: 34.0),
        platform: TargetPlatform.iOS,
        currentMusic: testSong,
        audioService: mockAudio,
      ),
    );
    await tester.pumpAndSettle();

    final currentTitleFinder = find.text('Current Track');
    final center = tester.getCenter(currentTitleFinder);
    final initialX = tester.getTopLeft(currentTitleFinder).dx;

    // 1. 左滑过程中未松手即可看到下一首信息
    final leftGesture = await tester.startGesture(center);
    await leftGesture.moveBy(const Offset(-24.0, 0.0));
    await leftGesture.moveBy(const Offset(-60.0, 0.0));
    await tester.pump();

    expect(find.text('Incoming Next Track'), findsOneWidget);
    expect(find.text('Next Artist'), findsOneWidget);

    await leftGesture.up();
    // 松手后动画进行中（即使 currentMusic 尚未异步更新），新曲目应继续滑入而非闪回旧曲目
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Incoming Next Track'), findsOneWidget);
    expect(find.text('Current Track'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(mockAudio.nextCount, 1);

    // 2. 没有上一首时向右滑动应有阻尼限制且松手不触发上一首
    final rightGesture = await tester.startGesture(center);
    await rightGesture.moveBy(const Offset(24.0, 0.0));
    await rightGesture.moveBy(const Offset(120.0, 0.0));
    await tester.pump();

    final dampedX = tester.getTopLeft(currentTitleFinder).dx;
    expect(dampedX - initialX, greaterThan(0.0));
    expect(dampedX - initialX, lessThan(40.0));

    await rightGesture.up();
    await tester.pumpAndSettle();
    expect(mockAudio.previousCount, 0);
  });
}

