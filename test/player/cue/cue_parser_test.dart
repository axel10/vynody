import 'dart:typed_data';

import 'package:audio_core/audio_core.dart';
import 'package:charset/charset.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:vynody/player/cue/cue_audio_matcher.dart';
import 'package:vynody/player/cue/cue_models.dart';
import 'package:vynody/player/cue/cue_parser.dart';
import 'package:vynody/player/cue/cue_split_service.dart';
import 'package:vynody/transcode/transcode_models.dart';

void main() {
  group('CueParser timestamp & filename helpers', () {
    test('parses MM:SS:FF with 75 CD frames per second', () {
      expect(CueParser.parseTimestampMillis('00:00:00'), 0);
      expect(CueParser.parseTimestampMillis('01:00:00'), 60000);
      expect(CueParser.parseTimestampMillis('00:01:74'), 1987);
      expect(CueParser.parseTimestampMillis('03:45:30'), 225400);
      expect(CueParser.parseTimestampMillis('00:60:00'), isNull);
      expect(CueParser.parseTimestampMillis('00:00:75'), isNull);
      expect(CueParser.parseTimestampMillis('invalid'), isNull);
    });

    test('formats timestamp and sanitizes illegal filename chars', () {
      expect(CueParser.formatTimestamp(0), '00:00');
      expect(CueParser.formatTimestamp(225400), '03:45');
      expect(
        CueParser.sanitizeFileName('Track: 1 / "Live" <2024>?*.. '),
        'Track_ 1 _ _Live_ _2024___',
      );
      expect(CueParser.sanitizeFileName('...   ', fallback: 'untitled'), 'untitled');
    });
  });

  group('CueParser parsing', () {
    test('parses standard single-file CUE with pregap INDEX 00', () {
      const cueText = '''
REM GENRE Classical
REM DATE 1998
REM DISCNUMBER 1
PERFORMER "Test Orchestra"
TITLE "Symphony No. 1"
FILE "Symphony.flac" WAVE
  TRACK 01 AUDIO
    TITLE "Movement I"
    INDEX 01 00:00:00
  TRACK 02 AUDIO
    TITLE "Movement II"
    PERFORMER "Soloist"
    INDEX 00 04:10:00
    INDEX 01 04:12:00
  TRACK 03 AUDIO
    TITLE "Movement III"
    INDEX 01 09:30:37
''';

      final sheet = CueParser.parse(cueText, cuePath: '/music/Symphony.cue');
      expect(sheet.title, 'Symphony No. 1');
      expect(sheet.performer, 'Test Orchestra');
      expect(sheet.genre, 'Classical');
      expect(sheet.date, '1998');
      expect(sheet.year, 1998);
      expect(sheet.discNumber, 1);
      expect(sheet.files, hasLength(1));
      expect(sheet.tracks, hasLength(3));

      final t1 = sheet.tracks[0];
      expect(t1.trackNumber, 1);
      expect(t1.title, 'Movement I');
      expect(t1.performer, 'Test Orchestra');
      expect(t1.index01Millis, 0);
      // Stopped before track 2's INDEX 00 pregap (4:10:00 = 250000 ms).
      expect(t1.endMillis, 250000);
      expect(t1.durationMillis, 250000);

      final t2 = sheet.tracks[1];
      expect(t2.performer, 'Soloist');
      expect(t2.index00Millis, 250000);
      expect(t2.index01Millis, 252000);
      // Stopped at track 3's INDEX 01 (9:30:37 = 570493 ms).
      expect(t2.endMillis, 570493);

      final t3 = sheet.tracks[2];
      expect(t3.index01Millis, 570493);
      expect(t3.endMillis, isNull);
    });

    test('parses multi-FILE CUE and skips non-audio tracks', () {
      const cueText = '''
TITLE "Multi Disc"
FILE "CD1.flac" WAVE
  TRACK 01 AUDIO
    TITLE "Intro"
    INDEX 01 00:00:00
  TRACK 02 MODE1/2352
    TITLE "Data Track"
    INDEX 01 02:00:00
FILE "CD2.wav" WAVE
  TRACK 03 AUDIO
    TITLE "Bonus"
    INDEX 01 00:00:00
''';

      final sheet = CueParser.parse(cueText);
      expect(sheet.files, hasLength(2));
      expect(sheet.tracks, hasLength(2));
      expect(sheet.tracks[0].fileName, 'CD1.flac');
      expect(sheet.tracks[0].endMillis, isNull);
      expect(sheet.tracks[1].fileName, 'CD2.wav');
      expect(sheet.tracks[1].trackNumber, 3);
    });
  });

  group('CueParser encoding detection & explicit switching', () {
    test('auto-detects GBK bytes and supports explicit encoding override', () {
      const cueText = '''
PERFORMER "测试歌手"
TITLE "测试专辑"
FILE "Album.flac" WAVE
  TRACK 01 AUDIO
    TITLE "第一首歌曲"
    INDEX 01 00:00:00
''';
      final gbkBytes = Uint8List.fromList(gbk.encode(cueText));
      final autoSheet = CueParser.parseBytes(gbkBytes);
      expect(autoSheet.detectedEncoding, CueEncodingOption.gbk);
      expect(autoSheet.title, '测试专辑');
      expect(autoSheet.performer, '测试歌手');
      expect(autoSheet.tracks.single.title, '第一首歌曲');

      final explicitSheet = CueParser.parseBytes(
        gbkBytes,
        encoding: CueEncodingOption.gbk,
      );
      expect(explicitSheet.detectedEncoding, CueEncodingOption.gbk);
      expect(explicitSheet.title, '测试专辑');
    });

    test('auto-detects UTF-16 LE BOM and Shift-JIS', () {
      const jpCue = '''
TITLE "テストアルバム"
FILE "Disc.flac" WAVE
  TRACK 01 AUDIO
    TITLE "トラック1"
    INDEX 01 00:00:00
''';
      final sjisBytes = Uint8List.fromList(shiftJis.encode(jpCue));
      final sjisSheet = CueParser.parseBytes(sjisBytes);
      expect(sjisSheet.detectedEncoding, CueEncodingOption.shiftJis);
      expect(sjisSheet.title, 'テストアルバム');
      expect(sjisSheet.tracks.single.title, 'トラック1');

      final utf16LeBytes = const Utf16Encoder().encodeUtf16Le(jpCue, true);
      final utf16Sheet = CueParser.parseBytes(utf16LeBytes);
      expect(utf16Sheet.detectedEncoding, CueEncodingOption.utf16Le);
      expect(utf16Sheet.title, 'テストアルバム');
    });
  });

  group('CueAudioMatcher', () {
    test('matches exact file and falls back to same-stem lossless extension', () async {
      const cueText = '''
TITLE "Fallback Test"
FILE "Album.wav" WAVE
  TRACK 01 AUDIO
    TITLE "Track 1"
    INDEX 01 00:00:00
  TRACK 02 AUDIO
    TITLE "Track 2"
    INDEX 01 03:00:00
''';
      final parsed = CueParser.parse(cueText, cuePath: '/music/Album.cue');
      final matched = await CueAudioMatcher.match(
        cuePath: '/music/Album.cue',
        sheet: parsed,
        siblingPathsOverride: const [
          '/music/Album.mp3',
          '/music/Album.flac',
          '/music/Other.flac',
        ],
        probeAudioOverride: (path) async => const CueProbedAudioInfo(
          durationMillis: 420000,
          format: 'FLAC',
          sampleRate: 44100,
          bitDepth: 16,
          channels: 2,
        ),
      );

      final match = matched.matchesByFileName['Album.wav']!;
      expect(match.isMatched, isTrue);
      expect(match.resolvedAudioPath, '/music/Album.flac');
      expect(match.isFallbackExtensionMatch, isTrue);
      expect(match.durationMillis, 420000);

      // Last track endMillis populated from matched audio duration.
      expect(matched.sheet.tracks[1].endMillis, 420000);
      expect(matched.sheet.tracks[1].durationMillis, 240000);
    });
  });

  group('CueSplitService helpers', () {
    test('resolves effective output directory with and without album subfolder', () {
      const draft = TranscodeDraft(
        outputFormat: AudioFormat.flac,
        qualityTier: TranscodeQualityTier.high,
        bitRate: 256000,
        bitRateMode: BitRateMode.cbr,
        valueOrigin: TranscodeValueOrigin.presetDerived,
      );

      final withSubfolder = CueSplitService.resolveEffectiveOutputDirectory(
        const CueSplitOptions(
          draft: draft,
          outputDirectory: '/music/album',
          createAlbumSubfolder: true,
          albumTitle: 'Best: Hits / Vol.1',
        ),
      );
      expect(withSubfolder, p.join('/music/album', 'Best_ Hits _ Vol.1'));

      final withoutSubfolder = CueSplitService.resolveEffectiveOutputDirectory(
        const CueSplitOptions(
          draft: draft,
          outputDirectory: '/music/album',
          createAlbumSubfolder: false,
          albumTitle: 'Ignored',
        ),
      );
      expect(withoutSubfolder, '/music/album');
    });

    test('builds padded sanitized track filenames and computes progress', () {
      const item = CueSplitTrackItem(
        trackNumber: 3,
        title: 'Part III: Finale?',
        artist: 'Artist',
        album: 'Album',
        sourceAudioPath: '/music/Album.flac',
        startMs: 120000,
        endMs: 240000,
      );
      expect(
        CueSplitService.buildTrackBaseFileName(item),
        '03 - Part III_ Finale_',
      );

      const progress = CueSplitProgress(
        completedTracks: 1,
        totalTracks: 4,
        currentTrackTitle: 'Track 2',
        currentTrackProgress: 0.5,
      );
      expect(progress.overallProgress, closeTo(0.375, 1e-6));

      final token = CueSplitCancellationToken();
      expect(token.isCancelled, isFalse);
      token.cancel();
      expect(token.isCancelled, isTrue);
    });
  });
}
