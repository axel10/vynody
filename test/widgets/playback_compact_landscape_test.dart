import 'dart:typed_data';
import 'package:audio_core/audio_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/widgets/lyrics_panel.dart';
import 'package:vynody/widgets/playback_hero_card.dart';

AudioSnapshot _createTestSnapshot({bool isLyricsActive = false}) {
  return AudioSnapshot(
    isPlaying: true,
    isTransitioning: false,
    isLastActionNext: null,
    currentMusic: const MusicFile(
      id: 1,
      name: 'test.mp3',
      path: '/test/music.mp3',
      title: 'Test Title',
      artist: 'Test Artist',
    ),
    position: const Duration(seconds: 10),
    duration: const Duration(seconds: 200),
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
    isLyricsActive: isLyricsActive,
    sleepTimerRemaining: null,
    sleepTimerDuration: null,
    playbackSpeed: 1.0,
  );
}

class _TestAudioService extends AudioService {
  @override
  AudioSnapshot build() => _createTestSnapshot();

  @override
  MusicFile? get currentMusic => const MusicFile(
        id: 1,
        name: 'test.mp3',
        path: '/test/music.mp3',
        title: 'Test Title',
        artist: 'Test Artist',
      );

  @override
  List<MusicFile> get queue => const [];

  @override
  List<MusicFile> get playbackQueue => const [];

  @override
  int get currentIndex => 0;

  @override
  bool get isBuffering => false;

  @override
  Duration get duration => const Duration(seconds: 200);

  @override
  Duration get position => const Duration(seconds: 10);
}

double _nearestOpacityFor(WidgetTester tester, Finder finder) {
  final opacityFinder = find.ancestor(
    of: finder,
    matching: find.byType(Opacity),
  );
  return tester.widget<Opacity>(opacityFinder.first).opacity;
}

bool _isPointerIgnored(WidgetTester tester, Finder finder) {
  final ignoreFinders = find.ancestor(
    of: finder,
    matching: find.byType(IgnorePointer),
  );
  for (final widget in tester.widgetList<IgnorePointer>(ignoreFinders)) {
    if (widget.ignoring) return true;
  }
  return false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settings = SettingsService(prefs);
  });

  Widget buildCard({
    required ProviderContainer container,
    required bool isLyricsMode,
    VoidCallback? onCoverTap,
    GlobalKey? coverKey,
    GlobalKey? lyricsKey,
  }) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PlaybackHeroCard(
            coverKey: coverKey,
            lyricsKey: lyricsKey,
            isMini: false,
            isLandscape: true,
            isLyricsMode: isLyricsMode,
            animateLyricsTransition: false,
            onCoverTap: onCoverTap,
          ),
        ),
      ),
    );
  }

  testWidgets(
    'phone landscape (844x390) normal mode shows cover on left and controls on right without overflow',
    (tester) async {
      final testAudio = _TestAudioService();
      final container = ProviderContainer(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
          audioSnapshotProvider.overrideWith(
            (ref) => _createTestSnapshot(isLyricsActive: false),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.binding.setSurfaceSize(const Size(844, 390));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final coverKey = GlobalKey();
      await tester.pumpWidget(
        buildCard(
          container: container,
          isLyricsMode: false,
          coverKey: coverKey,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final coverRect = tester.getRect(find.byKey(coverKey));
      final controlsRect = tester.getRect(find.byType(PlaybackControls));
      final infoRect = tester.getRect(find.byType(PlaybackTrackInfo));

      expect(coverRect.right, lessThanOrEqualTo(controlsRect.left));
      expect(coverRect.right, lessThanOrEqualTo(infoRect.left));
      expect(_nearestOpacityFor(tester, find.byType(PlaybackControls)), 1.0);
      expect(_nearestOpacityFor(tester, find.byType(PlaybackTrackInfo)), 1.0);
      expect(_isPointerIgnored(tester, find.byType(PlaybackControls)), isFalse);
      expect(_isPointerIgnored(tester, find.byType(PlaybackTrackInfo)), isFalse);
    },
  );

  testWidgets(
    'phone landscape (844x390) lyrics mode keeps cover stationary, hides controls/info, shows lyrics on right, and tapping cover triggers onCoverTap',
    (tester) async {
      final testAudio = _TestAudioService();
      final container = ProviderContainer(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
          audioSnapshotProvider.overrideWith(
            (ref) => _createTestSnapshot(isLyricsActive: false),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.binding.setSurfaceSize(const Size(844, 390));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final coverKey = GlobalKey();
      final lyricsKey = GlobalKey();
      var tapCount = 0;

      await tester.pumpWidget(
        buildCard(
          container: container,
          isLyricsMode: false,
          coverKey: coverKey,
          lyricsKey: lyricsKey,
          onCoverTap: () => tapCount++,
        ),
      );
      await tester.pumpAndSettle();
      final normalCoverRect = tester.getRect(find.byKey(coverKey));

      await tester.pumpWidget(
        buildCard(
          container: container,
          isLyricsMode: true,
          coverKey: coverKey,
          lyricsKey: lyricsKey,
          onCoverTap: () => tapCount++,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final lyricsCoverRect = tester.getRect(find.byKey(coverKey));
      final lyricsRect = tester.getRect(find.byKey(lyricsKey));

      expect(lyricsCoverRect, equals(normalCoverRect));
      expect(lyricsRect.left, greaterThanOrEqualTo(lyricsCoverRect.right));
      expect(find.byType(LyricsPanel), findsOneWidget);
      expect(_nearestOpacityFor(tester, find.byType(PlaybackControls)), 0.0);
      expect(_nearestOpacityFor(tester, find.byType(PlaybackTrackInfo)), 0.0);
      expect(_isPointerIgnored(tester, find.byType(PlaybackControls)), isTrue);
      expect(_isPointerIgnored(tester, find.byType(PlaybackTrackInfo)), isTrue);

      await tester.tap(find.byType(PlaybackAlbumArt));
      await tester.pump();
      expect(tapCount, 1);
    },
  );

  testWidgets(
    'desktop/tablet landscape (1280x800) lyrics mode preserves stacked left-column layout with visible controls',
    (tester) async {
      final testAudio = _TestAudioService();
      final container = ProviderContainer(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
          audioSnapshotProvider.overrideWith(
            (ref) => _createTestSnapshot(isLyricsActive: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final coverKey = GlobalKey();
      final lyricsKey = GlobalKey();

      await tester.pumpWidget(
        buildCard(
          container: container,
          isLyricsMode: true,
          coverKey: coverKey,
          lyricsKey: lyricsKey,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final coverRect = tester.getRect(find.byKey(coverKey));
      final controlsRect = tester.getRect(find.byType(PlaybackControls));
      final lyricsRect = tester.getRect(find.byKey(lyricsKey));

      expect(controlsRect.top, greaterThanOrEqualTo(coverRect.bottom));
      expect(lyricsRect.left, greaterThanOrEqualTo(coverRect.right));
      expect(_nearestOpacityFor(tester, find.byType(PlaybackControls)), 1.0);
      expect(_nearestOpacityFor(tester, find.byType(PlaybackTrackInfo)), 1.0);
      expect(_isPointerIgnored(tester, find.byType(PlaybackControls)), isFalse);
    },
  );

  testWidgets(
    'phone landscape (844x390) normal mode vertically centers info and controls with cover without overlap',
    (tester) async {
      final testAudio = _TestAudioService();
      final container = ProviderContainer(
        overrides: [
          audioServiceProvider.overrideWith((ref) => testAudio),
          audioServiceStateProvider.overrideWith(() => testAudio),
          settingsServiceProvider.overrideWith((ref) => settings),
          audioSnapshotProvider.overrideWith(
            (ref) => _createTestSnapshot(isLyricsActive: false),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.binding.setSurfaceSize(const Size(844, 390));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final coverKey = GlobalKey();
      await tester.pumpWidget(
        buildCard(
          container: container,
          isLyricsMode: false,
          coverKey: coverKey,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final coverRect = tester.getRect(find.byKey(coverKey));
      final infoRect = tester.getRect(find.byType(PlaybackTrackInfo));
      final controlsRect = tester.getRect(find.byType(PlaybackControls));

      expect(infoRect.bottom, lessThanOrEqualTo(controlsRect.top));
      final rightBlockCenterY = (infoRect.top + controlsRect.bottom) / 2;
      expect(
        (rightBlockCenterY - coverRect.center.dy).abs(),
        lessThanOrEqualTo(6.0),
      );
    },
  );
}
