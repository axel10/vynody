import 'dart:typed_data';
import 'package:audio_core/audio_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/widgets/lyrics_panel_views.dart';
import 'package:vynody/widgets/playback_ui_tuning.dart';

AudioSnapshot _createTestSnapshot({double speed = 1.0}) {
  return AudioSnapshot(
    isPlaying: true,
    isTransitioning: false,
    isLastActionNext: null,
    currentMusic: null,
    position: const Duration(milliseconds: 1500),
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
    isLyricsActive: true,
    sleepTimerRemaining: null,
    sleepTimerDuration: null,
    playbackSpeed: speed,
  );
}

Finder _karaokeCustomPaintFinder() {
  return find.descendant(
    of: find.byType(WordWordLyricsWidget),
    matching: find.byType(CustomPaint),
  );
}

void main() {
  test('computeWordKaraokeMetrics computes progress and lift across lifecycle', () {
    const fontSize = 24.0;
    const expectedMaxLift = 24.0 * PlaybackPageUiTuning.appleLyricsWordLiftFactor;

    final beforeStart = computeWordKaraokeMetrics(
      currentMs: 900,
      startMs: 1000,
      durationMs: 600,
      fontSize: fontSize,
    );
    expect(beforeStart.colorProgress, 0.0);
    expect(beforeStart.liftOffset, 0.0);

    final early = computeWordKaraokeMetrics(
      currentMs: 1080,
      startMs: 1000,
      durationMs: 600,
      fontSize: fontSize,
    );
    final mid = computeWordKaraokeMetrics(
      currentMs: 1200,
      startMs: 1000,
      durationMs: 600,
      fontSize: fontSize,
    );
    expect(early.colorProgress, greaterThan(0.0));
    expect(early.liftOffset, greaterThan(0.0));
    expect(mid.liftOffset, greaterThan(early.liftOffset));
    expect(mid.liftOffset, lessThanOrEqualTo(expectedMaxLift));

    final completed = computeWordKaraokeMetrics(
      currentMs: 2000,
      startMs: 1000,
      durationMs: 600,
      fontSize: fontSize,
    );
    expect(completed.colorProgress, 1.0);
    expect(completed.liftOffset, closeTo(expectedMaxLift, 0.001));

    final settled = computeWordKaraokeMetrics(
      currentMs: 2000,
      startMs: 1000,
      durationMs: 600,
      fontSize: fontSize,
      settleFactor: 0.0,
    );
    expect(settled.colorProgress, 1.0);
    expect(settled.liftOffset, 0.0);

    // Long syllable: lift tracks the full duration symmetrically (no 380ms cap).
    final longHalf = computeWordKaraokeMetrics(
      currentMs: 1500,
      startMs: 1000,
      durationMs: 1000,
      fontSize: fontSize,
    );
    expect(longHalf.colorProgress, closeTo(0.5, 0.001));
    expect(
      longHalf.liftOffset,
      closeTo(Curves.easeInOutSine.transform(0.5) * expectedMaxLift, 0.001),
    );

    final longEnd = computeWordKaraokeMetrics(
      currentMs: 2000,
      startMs: 1000,
      durationMs: 1000,
      fontSize: fontSize,
    );
    expect(longEnd.colorProgress, 1.0);
    expect(longEnd.liftOffset, closeTo(expectedMaxLift, 0.001));

    // Very short syllable: still respects minimum lift duration.
    final shortAtColorEnd = computeWordKaraokeMetrics(
      currentMs: 1060,
      startMs: 1000,
      durationMs: 60,
      fontSize: fontSize,
    );
    expect(shortAtColorEnd.colorProgress, 1.0);
    expect(shortAtColorEnd.liftOffset, lessThan(expectedMaxLift));

    final shortAtMinLiftEnd = computeWordKaraokeMetrics(
      currentMs: 1000 + PlaybackPageUiTuning.appleLyricsWordLiftMinDurationMs,
      startMs: 1000,
      durationMs: 60,
      fontSize: fontSize,
    );
    expect(shortAtMinLiftEnd.liftOffset, closeTo(expectedMaxLift, 0.001));
  });

  testWidgets('WordWordLyricsWidget renders inactive text when isActive is false', (tester) async {
    final words = [
      LyricWord(timestamp: const Duration(seconds: 1), durationMs: 500, text: '満'),
      LyricWord(timestamp: const Duration(milliseconds: 1500), durationMs: 500, text: 'た'),
    ];

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: WordWordLyricsWidget(
              words: words,
              lineStyle: const TextStyle(fontSize: 20),
              activeColor: Colors.white,
              inactiveColor: Colors.grey,
              isLeftAligned: true,
              isActive: false,
            ),
          ),
        ),
      ),
    );

    expect(find.text('満た'), findsOneWidget);
    expect(_karaokeCustomPaintFinder(), findsNothing);
  });

  testWidgets('WordWordLyricsWidget uses CustomPaint when transitioning', (tester) async {
    final words = [
      LyricWord(timestamp: const Duration(seconds: 1), durationMs: 1000, text: '満'),
      LyricWord(timestamp: const Duration(seconds: 2), durationMs: 1000, text: 'た'),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioPositionProvider.overrideWith((ref) => const Duration(milliseconds: 1500)),
          audioIsPlayingProvider.overrideWith((ref) => true),
          audioSnapshotProvider.overrideWith((ref) => _createTestSnapshot()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: WordWordLyricsWidget(
              words: words,
              lineStyle: const TextStyle(fontSize: 20),
              activeColor: Colors.white,
              inactiveColor: Colors.grey,
              isLeftAligned: true,
              isActive: true,
              layoutMaxWidth: 400,
            ),
          ),
        ),
      ),
    );

    expect(_karaokeCustomPaintFinder(), findsOneWidget);
    expect(find.text('満た'), findsNothing);
  });

  testWidgets('WordWordLyricsWidget keeps CustomPaint when all words completed to preserve lift', (tester) async {
    final words = [
      LyricWord(timestamp: const Duration(seconds: 1), durationMs: 500, text: '満'),
      LyricWord(timestamp: const Duration(milliseconds: 1500), durationMs: 500, text: 'た'),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioPositionProvider.overrideWith((ref) => const Duration(seconds: 3)),
          audioIsPlayingProvider.overrideWith((ref) => true),
          audioSnapshotProvider.overrideWith((ref) => _createTestSnapshot()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: WordWordLyricsWidget(
              words: words,
              lineStyle: const TextStyle(fontSize: 20),
              activeColor: Colors.white,
              inactiveColor: Colors.grey,
              isLeftAligned: true,
              isActive: true,
              layoutMaxWidth: 400,
            ),
          ),
        ),
      ),
    );

    expect(_karaokeCustomPaintFinder(), findsOneWidget);
    expect(find.text('満た'), findsNothing);
  });

  testWidgets('WordWordLyricsWidget renders only inactive text when not started', (tester) async {
    final words = [
      LyricWord(timestamp: const Duration(seconds: 5), durationMs: 500, text: '満'),
      LyricWord(timestamp: const Duration(milliseconds: 5500), durationMs: 500, text: 'た'),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioPositionProvider.overrideWith((ref) => const Duration(seconds: 1)),
          audioIsPlayingProvider.overrideWith((ref) => true),
          audioSnapshotProvider.overrideWith((ref) => _createTestSnapshot()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: WordWordLyricsWidget(
              words: words,
              lineStyle: const TextStyle(fontSize: 20),
              activeColor: Colors.white,
              inactiveColor: Colors.grey,
              isLeftAligned: true,
              isActive: true,
              layoutMaxWidth: 400,
            ),
          ),
        ),
      ),
    );

    expect(find.text('満た'), findsOneWidget);
    expect(_karaokeCustomPaintFinder(), findsNothing);
  });

  testWidgets('WordWordLyricsWidget smoothly settles back to inactive text on deactivation', (tester) async {
    final words = [
      LyricWord(timestamp: const Duration(seconds: 1), durationMs: 500, text: '満'),
      LyricWord(timestamp: const Duration(milliseconds: 1500), durationMs: 500, text: 'た'),
    ];

    Widget buildWidget({required bool isActive}) {
      return ProviderScope(
        overrides: [
          audioPositionProvider.overrideWith((ref) => const Duration(seconds: 2)),
          audioIsPlayingProvider.overrideWith((ref) => true),
          audioSnapshotProvider.overrideWith((ref) => _createTestSnapshot()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: WordWordLyricsWidget(
              words: words,
              lineStyle: const TextStyle(fontSize: 20),
              activeColor: Colors.white,
              inactiveColor: Colors.grey,
              isLeftAligned: true,
              isActive: isActive,
              layoutMaxWidth: 400,
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(buildWidget(isActive: true));
    expect(_karaokeCustomPaintFinder(), findsOneWidget);

    await tester.pumpWidget(buildWidget(isActive: false));
    // Immediately after deactivation, still settling via CustomPaint
    expect(_karaokeCustomPaintFinder(), findsOneWidget);

    await tester.pump(
      const Duration(
        milliseconds: PlaybackPageUiTuning.appleLyricsWordSettleDurationMs + 50,
      ),
    );
    await tester.pump();

    expect(_karaokeCustomPaintFinder(), findsNothing);
    expect(find.text('満た'), findsOneWidget);
  });

  testWidgets('WordWordLyricsWidget handles long word wrapping across narrow width', (tester) async {
    final words = [
      LyricWord(
        timestamp: const Duration(seconds: 1),
        durationMs: 1000,
        text: 'Supercalifragilisticexpialidocious',
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioPositionProvider.overrideWith((ref) => const Duration(milliseconds: 1500)),
          audioIsPlayingProvider.overrideWith((ref) => true),
          audioSnapshotProvider.overrideWith((ref) => _createTestSnapshot()),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 100,
              child: WordWordLyricsWidget(
                words: words,
                lineStyle: const TextStyle(fontSize: 20),
                activeColor: Colors.white,
                inactiveColor: Colors.grey,
                isLeftAligned: true,
                isActive: true,
                layoutMaxWidth: 100,
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(_karaokeCustomPaintFinder(), findsOneWidget);
  });
}

