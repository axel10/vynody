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
  test('computeWordKaraokeMetrics computes progress, lift, scale and glow across lifecycle', () {
    const fontSize = 24.0;
    const expectedMaxLift =
        24.0 * PlaybackPageUiTuning.appleLyricsWordLiftFactor;

    final beforeStart = computeWordKaraokeMetrics(
      currentMs: 900,
      startMs: 1000,
      durationMs: 600,
      fontSize: fontSize,
    );
    expect(beforeStart.colorProgress, 0.0);
    expect(beforeStart.liftOffset, 0.0);
    expect(beforeStart.scale, 1.0);
    expect(beforeStart.glowIntensity, 0.0);

    // Short syllable: snappy rise within min lift duration, holds lift while line is active,
    // while scale & glow fade out smoothly after finishing.
    final shortEarly = computeWordKaraokeMetrics(
      currentMs: 1080,
      startMs: 1000,
      durationMs: 180,
      fontSize: fontSize,
    );
    final shortPeak = computeWordKaraokeMetrics(
      currentMs: 1000 + PlaybackPageUiTuning.appleLyricsWordLiftMinDurationMs,
      startMs: 1000,
      durationMs: 180,
      fontSize: fontSize,
    );
    expect(shortEarly.colorProgress, greaterThan(0.0));
    expect(shortEarly.liftOffset, greaterThan(0.0));
    expect(shortEarly.glowIntensity, greaterThan(0.0));
    expect(shortPeak.liftOffset, closeTo(expectedMaxLift, 0.001));
    expect(
      shortPeak.scale,
      closeTo(1.0 + PlaybackPageUiTuning.appleLyricsWordBaseScaleExtra, 0.001),
    );

    final shortPostSettled = computeWordKaraokeMetrics(
      currentMs:
          1000 +
          PlaybackPageUiTuning.appleLyricsWordLiftMinDurationMs +
          PlaybackPageUiTuning.appleLyricsWordPostSettleDurationMs +
          50,
      startMs: 1000,
      durationMs: 180,
      fontSize: fontSize,
    );
    expect(shortPostSettled.colorProgress, 1.0);
    expect(shortPostSettled.liftOffset, closeTo(expectedMaxLift, 0.001));
    expect(shortPostSettled.scale, closeTo(1.0, 0.001));
    expect(shortPostSettled.glowIntensity, closeTo(0.0, 0.001));

    // Long sustained syllable: stronger scale and bloom glow than short words.
    final longMid = computeWordKaraokeMetrics(
      currentMs: 1700,
      startMs: 1000,
      durationMs: 1200,
      fontSize: fontSize,
    );
    expect(longMid.colorProgress, closeTo(700 / 1200, 0.001));
    expect(longMid.liftOffset, greaterThan(0.0));
    expect(longMid.scale, greaterThan(shortPeak.scale));
    expect(longMid.glowIntensity, greaterThan(shortPeak.glowIntensity));

    // Line deactivation settleFactor = 0 resets lift, scale, and glow completely.
    final settled = computeWordKaraokeMetrics(
      currentMs: 1700,
      startMs: 1000,
      durationMs: 1200,
      fontSize: fontSize,
      settleFactor: 0.0,
    );
    expect(settled.colorProgress, closeTo(700 / 1200, 0.001));
    expect(settled.liftOffset, 0.0);
    expect(settled.scale, 1.0);
    expect(settled.glowIntensity, 0.0);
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

