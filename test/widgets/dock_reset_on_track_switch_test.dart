import 'dart:typed_data';

import 'package:audio_core/audio_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/pages/main_layout_riverpod.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/widgets/floating_dock_bottom_bar.dart';

class _FakeAudioService extends Fake implements AudioService {
  @override
  Stream<FftFrame>? get miniPlayerFftStream => null;

  @override
  Uint8List? getCachedArtwork(String? path) => null;

  @override
  MusicFile? get nextMusic => null;

  @override
  MusicFile? get previousMusic => null;
}

class _TestSnapshotNotifier extends Notifier<AudioSnapshot> {
  _TestSnapshotNotifier(this._initial);

  final AudioSnapshot _initial;

  @override
  AudioSnapshot build() => _initial;

  void emit(AudioSnapshot next) {
    state = next;
  }
}

final _testSnapshotProvider =
    NotifierProvider<_TestSnapshotNotifier, AudioSnapshot>(
      () => _TestSnapshotNotifier(_makeSnapshot()),
    );

AudioSnapshot _makeSnapshot({
  MusicFile? currentMusic,
  int userTrackSwitchVersion = 0,
}) {
  return AudioSnapshot(
    isPlaying: currentMusic != null,
    isTransitioning: false,
    isLastActionNext: true,
    currentMusic: currentMusic,
    position: Duration.zero,
    duration: const Duration(minutes: 3),
    volume: 100.0,
    isMuted: false,
    currentIndex: currentMusic != null ? 0 : -1,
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
    currentVisualizerOptions: const VisualizerOptimizationOptions(),
    historyCursor: null,
    deckCursor: null,
    isVisualizerEnabled: false,
    dynamicStartColor: null,
    dynamicEndColor: null,
    isLyricsActive: false,
    sleepTimerRemaining: null,
    sleepTimerDuration: null,
    userTrackSwitchVersion: userTrackSwitchVersion,
  );
}

class _PortraitTrackSwitchHost extends ConsumerWidget {
  const _PortraitTrackSwitchHost({required this.useSidebar});

  final bool useSidebar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<int>(audioUserTrackSwitchVersionProvider, (previous, next) {
      if (previous == null || previous == next) return;
      if (!useSidebar) {
        resetFloatingDockWithRef(ref, animated: true);
      }
    });

    return Stack(
      children: [
        if (!useSidebar)
          FloatingDockBottomBar(
            currentIndex: 0,
            onDestinationSelected: (_) {},
            isPlayback: false,
            isHidden: false,
          ),
      ],
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsService settings;

  setUp(() async {
    FloatingDockScrollHelper.traceEnabled = false;
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settings = SettingsService(prefs);
    settings.enableFloatingDockScrollCollapse = true;
  });

  Widget buildHost({
    required _TestSnapshotNotifier notifier,
    bool useSidebar = false,
  }) {
    return ProviderScope(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settings),
        audioServiceProvider.overrideWith((ref) => _FakeAudioService()),
        _testSnapshotProvider.overrideWith(() => notifier),
        audioSnapshotProvider.overrideWith(
          (ref) => ref.watch(_testSnapshotProvider),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: Scaffold(
            body: _PortraitTrackSwitchHost(useSidebar: useSidebar),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'resets portrait floating dock when user switches to a new song, but not on natural auto-next',
    (tester) async {
      const song1 = MusicFile(
        path: '/music/song1.mp3',
        name: 'song1.mp3',
        title: 'Song 1',
      );
      const song2 = MusicFile(
        path: '/music/song2.mp3',
        name: 'song2.mp3',
        title: 'Song 2',
      );
      const song3 = MusicFile(
        path: '/music/song3.mp3',
        name: 'song3.mp3',
        title: 'Song 3',
      );

      final notifier = _TestSnapshotNotifier(
        _makeSnapshot(currentMusic: song1, userTrackSwitchVersion: 0),
      );

      await tester.pumpWidget(buildHost(notifier: notifier));
      await tester.pump();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(_PortraitTrackSwitchHost)),
      );

      // 模拟列表向下滚动，使 Dock 收起并下移
      container.read(floatingDockScrollOffsetProvider.notifier).setOffset(140.0);
      container
          .read(floatingDockCollapsedProvider.notifier)
          .setCollapsed(true, reason: 'test');
      await tester.pump();

      expect(container.read(floatingDockScrollOffsetProvider), 140.0);
      expect(container.read(floatingDockCollapsedProvider), isTrue);
      expect(container.read(floatingDockAnimateResetVersionProvider), 0);

      // 1. 模拟自然播放完毕切到下一首：currentMusic 改变，但 userTrackSwitchVersion 不变 -> 不重置
      notifier.emit(
        _makeSnapshot(currentMusic: song2, userTrackSwitchVersion: 0),
      );
      await tester.pump();

      expect(container.read(floatingDockScrollOffsetProvider), 140.0);
      expect(container.read(floatingDockCollapsedProvider), isTrue);
      expect(container.read(floatingDockAnimateResetVersionProvider), 0);

      // 2. 模拟用户主动播放新歌曲：userTrackSwitchVersion 递增 -> 平滑重置到最顶部
      notifier.emit(
        _makeSnapshot(currentMusic: song3, userTrackSwitchVersion: 1),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      expect(container.read(floatingDockScrollOffsetProvider), 0.0);
      expect(container.read(floatingDockCollapseProgressProvider), 0.0);
      expect(container.read(floatingDockCollapsedProvider), isFalse);
      expect(container.read(floatingDockAnimateResetVersionProvider), 1);
    },
  );

  testWidgets(
    'does not reset floating dock state in landscape sidebar mode',
    (tester) async {
      const song1 = MusicFile(
        path: '/music/song1.mp3',
        name: 'song1.mp3',
        title: 'Song 1',
      );
      const song2 = MusicFile(
        path: '/music/song2.mp3',
        name: 'song2.mp3',
        title: 'Song 2',
      );

      final notifier = _TestSnapshotNotifier(
        _makeSnapshot(currentMusic: song1, userTrackSwitchVersion: 0),
      );

      await tester.pumpWidget(
        buildHost(notifier: notifier, useSidebar: true),
      );
      await tester.pump();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(_PortraitTrackSwitchHost)),
      );

      container.read(floatingDockScrollOffsetProvider.notifier).setOffset(100.0);
      notifier.emit(
        _makeSnapshot(currentMusic: song2, userTrackSwitchVersion: 1),
      );
      await tester.pump();

      expect(container.read(floatingDockScrollOffsetProvider), 100.0);
      expect(container.read(floatingDockAnimateResetVersionProvider), 0);
    },
  );
}
