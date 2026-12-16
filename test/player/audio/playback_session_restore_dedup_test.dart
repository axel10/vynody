import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 回归：启动恢复会话时，不能与 `_handlePlayerChanges` 并发双触发
/// `_refreshCurrentWaveform()` 和 `_updateCurrentMetadata()`。
void main() {
  group('AudioService._restorePlaybackSession dedup contract', () {
    late String source;

    setUpAll(() {
      source = File('lib/player/audio/audio_service.dart').readAsStringSync();
    });

    test('_restorePlaybackSession marks tracked song before loading queue and applies loudness', () {
      final start = source.indexOf('Future<void> _restorePlaybackSession() async {');
      expect(start, greaterThanOrEqualTo(0));
      final end = source.indexOf('Future<void> _restoreRandomPlaybackSession(', start);
      expect(end, greaterThan(start));

      final body = source.substring(start, end);
      final resetIdx = body.indexOf('_resetPlaybackTrackingForSong(currentSong);');
      final replaceIdx = body.indexOf('replaceActiveTracksAndSelect(');
      expect(resetIdx, greaterThanOrEqualTo(0));
      expect(replaceIdx, greaterThan(resetIdx));
      expect(body.contains('_applyLoudnessNormalizationForPath(currentSong.path)'), isTrue);
    });

    test('_handlePlayerChanges skips _syncCurrentPlaybackSong while restoring session', () {
      final start = source.indexOf('// Sync current playback song if path changed');
      expect(start, greaterThanOrEqualTo(0));
      final end = source.indexOf('_syncCurrentPlaybackSong(currentSong)', start);
      expect(end, greaterThan(start));

      final guard = source.substring(start, end);
      expect(guard.contains('!_restoringPlaybackSession'), isTrue);
    });
  });
}
