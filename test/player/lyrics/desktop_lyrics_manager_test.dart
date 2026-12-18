import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/models/music_lyric.dart';
import 'package:vynody/models/music_lyric_translation.dart';
import 'package:vynody/player/lyrics/desktop_lyrics_manager.dart';

void main() {
  const sampleMusic = MusicFile(
    path: '/music/test.flac',
    name: 'test.flac',
    title: 'Midnight Rain',
    artist: 'The Example',
  );

  const untitledMusic = MusicFile(
    path: '/music/fallback_name.mp3',
    name: 'fallback_name.mp3',
    title: '   ',
    artist: '',
  );

  group('DesktopLyricsManager.resolveDesktopLyricLine', () {
    test('returns null when no music and no lyrics', () {
      final result = DesktopLyricsManager.resolveDesktopLyricLine(
        currentMusic: null,
        lines: const [],
        currentMs: 0,
      );

      expect(result, isNull);
    });

    test('returns title and artist when lyrics are empty, falling back to file name', () {
      final withMeta = DesktopLyricsManager.resolveDesktopLyricLine(
        currentMusic: sampleMusic,
        lines: const [],
        currentMs: 0,
      );
      expect(withMeta, isNotNull);
      expect(withMeta!.isInterlude, isFalse);
      expect(withMeta.text, 'Midnight Rain');
      expect(withMeta.translation, 'The Example');

      final fallback = DesktopLyricsManager.resolveDesktopLyricLine(
        currentMusic: untitledMusic,
        lines: const [],
        currentMs: 0,
      );
      expect(fallback, isNotNull);
      expect(fallback!.text, 'fallback_name.mp3');
      expect(fallback.translation, isNull);
    });

    test('shows title and artist during intro regardless of intro length or leading blank lines', () {
      final shortIntroLines = [
        const LyricLine(timestamp: Duration(seconds: 3), text: 'First line'),
      ];
      final longIntroLines = [
        const LyricLine(timestamp: Duration(seconds: 8), text: 'First line'),
      ];
      final blankIntroLines = [
        const LyricLine(timestamp: Duration.zero, text: ''),
        const LyricLine(timestamp: Duration(seconds: 10), text: 'First line'),
      ];

      for (final lines in [shortIntroLines, longIntroLines, blankIntroLines]) {
        final result = DesktopLyricsManager.resolveDesktopLyricLine(
          currentMusic: sampleMusic,
          lines: lines,
          currentMs: 2000,
        );
        expect(result, isNotNull);
        expect(result!.isInterlude, isFalse);
        expect(result.text, 'Midnight Rain');
        expect(result.translation, 'The Example');
      }

      // Once playback reaches the first lyric line, show that lyric line.
      final atFirstLine = DesktopLyricsManager.resolveDesktopLyricLine(
        currentMusic: sampleMusic,
        lines: longIntroLines,
        currentMs: 8000,
      );
      expect(atFirstLine!.isInterlude, isFalse);
      expect(atFirstLine.text, 'First line');
    });

    test('shows interlude three-dots spec for mid-song blank line >= 5s', () {
      final lines = [
        const LyricLine(timestamp: Duration(seconds: 8), text: 'Verse 1'),
        const LyricLine(timestamp: Duration(seconds: 14), text: ''),
        const LyricLine(timestamp: Duration(seconds: 22), text: 'Verse 2'),
      ];

      final duringInterlude = DesktopLyricsManager.resolveDesktopLyricLine(
        currentMusic: sampleMusic,
        lines: lines,
        currentMs: 16000,
      );
      expect(duringInterlude, isNotNull);
      expect(duringInterlude!.isInterlude, isTrue);
      expect(duringInterlude.timestampMs, 14000);
      expect(duringInterlude.endTimestampMs, 22000);

      final atVerse2 = DesktopLyricsManager.resolveDesktopLyricLine(
        currentMusic: sampleMusic,
        lines: lines,
        currentMs: 22000,
      );
      expect(atVerse2!.isInterlude, isFalse);
      expect(atVerse2.text, 'Verse 2');
    });

    test('skips mid-song blank line shorter than 5s and keeps previous lyric', () {
      final lines = [
        const LyricLine(timestamp: Duration(seconds: 2), text: 'Line 1'),
        const LyricLine(timestamp: Duration(seconds: 6), text: ''),
        const LyricLine(timestamp: Duration(seconds: 9), text: 'Line 2'),
      ];

      final duringShortGap = DesktopLyricsManager.resolveDesktopLyricLine(
        currentMusic: sampleMusic,
        lines: lines,
        currentMs: 7500,
      );
      expect(duringShortGap, isNotNull);
      expect(duringShortGap!.isInterlude, isFalse);
      expect(duringShortGap.text, 'Line 1');
    });

    test('shows interlude three-dots spec for word-by-word gap >= 5s', () {
      final lines = [
        const LyricLine(
          timestamp: Duration(seconds: 1),
          text: 'Hello world',
          words: [
            LyricWord(timestamp: Duration(seconds: 1), durationMs: 500, text: 'Hello '),
            LyricWord(timestamp: Duration(milliseconds: 1500), durationMs: 1000, text: 'world'),
          ],
        ),
        const LyricLine(timestamp: Duration(seconds: 8), text: 'Next verse'),
      ];

      // During the first line itself
      final duringLine = DesktopLyricsManager.resolveDesktopLyricLine(
        currentMusic: sampleMusic,
        lines: lines,
        currentMs: 2000,
      );
      expect(duringLine!.isInterlude, isFalse);
      expect(duringLine.text, 'Hello world');
      expect(duringLine.words?.length, 2);

      // Last word ends at 2500ms; next line at 8000ms -> gap 5500ms >= 5000ms
      final duringGap = DesktopLyricsManager.resolveDesktopLyricLine(
        currentMusic: sampleMusic,
        lines: lines,
        currentMs: 4000,
      );
      expect(duringGap, isNotNull);
      expect(duringGap!.isInterlude, isTrue);
      expect(duringGap.timestampMs, 2500);
      expect(duringGap.endTimestampMs, 8000);
    });

    test('aligns translation using originalIndex even with intro and mid-song interludes', () {
      final lines = [
        const LyricLine(timestamp: Duration(seconds: 8), text: 'First line'),
        const LyricLine(timestamp: Duration(seconds: 12), text: ''),
        const LyricLine(timestamp: Duration(seconds: 20), text: 'Second line'),
      ];
      final baseLyrics = MusicLyric(
        syncedLines: lines,
        translations: const {
          'zh': MusicLyricTranslation(
            languageCode: 'zh',
            translatedLines: ['第一句', '', '第二句'],
          ),
        },
      );

      final secondLine = DesktopLyricsManager.resolveDesktopLyricLine(
        currentMusic: sampleMusic,
        lines: lines,
        currentMs: 21000,
        baseLyrics: baseLyrics,
        showTranslation: true,
        effectiveTranslationLang: 'zh',
      );
      expect(secondLine, isNotNull);
      expect(secondLine!.isInterlude, isFalse);
      expect(secondLine.text, 'Second line');
      expect(secondLine.translation, '第二句');
    });
  });

  group('DesktopLyricsManager.isPositionSeek', () {
    test('does not false-trigger seek during 2.0x playback', () {
      final isSeek = DesktopLyricsManager.isPositionSeek(
        actualPosition: const Duration(milliseconds: 12000),
        lastSentPosition: const Duration(milliseconds: 10000),
        elapsedSinceLastSync: const Duration(milliseconds: 1000),
        isPlaying: true,
        playbackSpeed: 2.0,
      );
      expect(isSeek, isFalse);
    });

    test('detects genuine seek jump during 2.0x playback', () {
      final isSeek = DesktopLyricsManager.isPositionSeek(
        actualPosition: const Duration(milliseconds: 15000),
        lastSentPosition: const Duration(milliseconds: 10000),
        elapsedSinceLastSync: const Duration(milliseconds: 1000),
        isPlaying: true,
        playbackSpeed: 2.0,
      );
      expect(isSeek, isTrue);
    });

    test('detects seek while paused', () {
      final isSeek = DesktopLyricsManager.isPositionSeek(
        actualPosition: const Duration(milliseconds: 11000),
        lastSentPosition: const Duration(milliseconds: 10000),
        elapsedSinceLastSync: const Duration(milliseconds: 1000),
        isPlaying: false,
        playbackSpeed: 1.0,
      );
      expect(isSeek, isTrue);
    });
  });
}
