import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:audio_core/audio_core.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/models/music_file.dart';

void main() {
  group('formatAudioSpec', () {
    test('returns empty string when details is null', () {
      expect(formatAudioSpec(null), equals(''));
    });

    test('formats FLAC Hi-Res details correctly', () {
      const details = AudioDetails(
        formatName: 'flac',
        codecName: 'flac',
        duration: Duration(minutes: 3),
        bitrate: 2840000,
        sampleRate: 96000,
        channels: 2,
        bitDepth: 24,
        bitrateMode: 'vbr',
        fileSize: 45000000,
      );

      expect(formatAudioSpec(details), equals('FLAC · 24BIT · 96 kHz · 2840 kbps'));
    });

    test('formats MP3 CBR details correctly without bit depth', () {
      const details = AudioDetails(
        formatName: 'mp3',
        codecName: 'mp3',
        duration: Duration(minutes: 4),
        bitrate: 320000,
        sampleRate: 44100,
        channels: 2,
        bitDepth: null,
        bitrateMode: 'cbr',
        fileSize: 9600000,
      );

      expect(formatAudioSpec(details), equals('MP3 · 44.1 kHz · 320 kbps'));
    });

    test('formats WAV CD-quality details correctly', () {
      const details = AudioDetails(
        formatName: 'wav',
        codecName: 'pcm',
        duration: Duration(minutes: 5),
        bitrate: 1411200,
        sampleRate: 44100,
        channels: 2,
        bitDepth: 16,
        bitrateMode: 'cbr',
        fileSize: 50000000,
      );

      expect(formatAudioSpec(details), equals('WAV · 16BIT · 44.1 kHz · 1411 kbps'));
    });

    test('handles fractional sample rates such as 88.2 kHz and 48 kHz integer', () {
      const details48k = AudioDetails(
        formatName: 'aac',
        codecName: 'aac',
        duration: Duration(minutes: 2),
        bitrate: 256000,
        sampleRate: 48000,
        channels: 2,
        bitDepth: null,
        bitrateMode: 'vbr',
        fileSize: 4000000,
      );
      expect(formatAudioSpec(details48k), equals('AAC · 48 kHz · 256 kbps'));

      const details88k = AudioDetails(
        formatName: 'alac',
        codecName: 'alac',
        duration: Duration(minutes: 2),
        bitrate: 1800000,
        sampleRate: 88200,
        channels: 2,
        bitDepth: 24,
        bitrateMode: 'vbr',
        fileSize: 20000000,
      );
      expect(formatAudioSpec(details88k), equals('ALAC · 24BIT · 88.2 kHz · 1800 kbps'));
    });
  });

  group('CurrentAudioDetailsNotifier fast path', () {
    test('buildFastAudioDetails extracts extension format and duration instantly', () {
      const music = MusicFile(
        path: '/storage/music/song.flac',
        name: 'song.flac',
        durationMillis: 185000,
      );

      final fast = CurrentAudioDetailsNotifier.buildFastAudioDetails(music);
      expect(fast.formatName, equals('flac'));
      expect(fast.codecName, equals('flac'));
      expect(fast.duration.inMilliseconds, equals(185000));
      expect(fast.sampleRate, equals(0));
      expect(formatAudioSpec(fast), equals('FLAC'));
    });

    test('buildFastAudioDetails maps m4a to aac', () {
      const music = MusicFile(
        path: '/storage/music/track.m4a',
        name: 'track.m4a',
      );

      final fast = CurrentAudioDetailsNotifier.buildFastAudioDetails(music);
      expect(fast.formatName, equals('m4a'));
      expect(fast.codecName, equals('aac'));
      expect(formatAudioSpec(fast), equals('M4A'));
    });
  });

  group('AudioService.resolveRemoteAudioDetails', () {
    late Directory tempDir;
    late AudioStreamCacheManager cacheManager;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('audio_details_spec_test_');
      cacheManager = AudioStreamCacheManager(customCacheDirectory: tempDir);
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('throws StateError without invoking engine when remote track is not cached', () async {
      var engineCalled = false;

      await expectLater(
        AudioService.resolveRemoteAudioDetails(
          path: 'webdav://srv_1/dav/Music/test.wav',
          streamCacheManager: cacheManager,
          engineGetAudioDetails: ({required String path, String? fallbackMediaUri}) async {
            engineCalled = true;
            throw AssertionError('Should not invoke engine for uncached remote URI');
          },
        ),
        throwsStateError,
      );

      expect(engineCalled, isFalse);
    });

    test('reads details from local cache file when remote track is cached', () async {
      const remoteUri = 'webdav://srv_1/dav/Music/test.wav';
      const cacheKey = 'srv_1:/dav/Music/test.wav';
      final cacheFile = await cacheManager.getCacheFile(cacheKey);
      await cacheFile.writeAsBytes(const <int>[1, 2, 3, 4]);

      String? capturedPath;
      String? capturedFallback;
      const expectedDetails = AudioDetails(
        formatName: 'wav',
        codecName: 'pcm',
        duration: Duration(seconds: 12),
        bitrate: 1411200,
        sampleRate: 44100,
        channels: 2,
        bitDepth: 16,
        bitrateMode: 'cbr',
        fileSize: 4,
      );

      final result = await AudioService.resolveRemoteAudioDetails(
        path: remoteUri,
        streamCacheManager: cacheManager,
        engineGetAudioDetails: ({required String path, String? fallbackMediaUri}) async {
          capturedPath = path;
          capturedFallback = fallbackMediaUri;
          return expectedDetails;
        },
      );

      expect(capturedPath, equals(cacheFile.path));
      expect(capturedFallback, equals(remoteUri));
      expect(result, equals(expectedDetails));
    });
  });
}

