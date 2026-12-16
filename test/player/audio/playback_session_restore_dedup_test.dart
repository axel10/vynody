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
      expect(guard.contains('_playbackSessionReady'), isTrue);
      expect(guard.contains('!_restoringPlaybackSession'), isTrue);
    });

    test('_restorePlaybackSession pre-populates position and duration before loading queue', () {
      final start = source.indexOf('Future<void> _restorePlaybackSession() async {');
      expect(start, greaterThanOrEqualTo(0));
      final end = source.indexOf('Future<void> _restoreRandomPlaybackSession(', start);
      expect(end, greaterThan(start));

      final body = source.substring(start, end);
      final posIdx = body.indexOf('_position = initialRestorePosition;');
      final durIdx = body.indexOf('_duration = songDurationMs > 0');
      final guardIdx = body.indexOf('_holdRestorePosition(');
      final replaceIdx = body.indexOf('replaceActiveTracksAndSelect(');

      expect(posIdx, greaterThanOrEqualTo(0));
      expect(durIdx, greaterThanOrEqualTo(0));
      expect(guardIdx, greaterThanOrEqualTo(0));
      expect(replaceIdx, greaterThan(posIdx));
      expect(replaceIdx, greaterThan(durIdx));
      expect(replaceIdx, greaterThan(guardIdx));
    });

    test('_restorePlaybackSession keeps restore hold past finally for native catch-up', () {
      final start = source.indexOf('Future<void> _restorePlaybackSession() async {');
      expect(start, greaterThanOrEqualTo(0));
      final end = source.indexOf('Future<void> _restoreRandomPlaybackSession(', start);
      expect(end, greaterThan(start));

      final body = source.substring(start, end);
      final finallyIdx = body.lastIndexOf('} finally {');
      expect(finallyIdx, greaterThanOrEqualTo(0));
      final finallyBlock = body.substring(finallyIdx);
      expect(finallyBlock.contains('_restoreTargetPosition = null'), isFalse);
      expect(finallyBlock.contains('_restoreHoldUntil = null'), isFalse);
      expect(finallyBlock.contains('_pendingInitialMusic = null'), isTrue);
      expect(finallyBlock.contains('_restoringPlaybackSession = false'), isTrue);
    });

    test('restore hold expires, tolerates native position, and is released explicitly', () {
      final helperStart = source.indexOf('void _holdRestorePosition(');
      expect(helperStart, greaterThanOrEqualTo(0));
      final helperEnd = source.indexOf('MusicFile? _pendingInitialMusic;', helperStart);
      expect(helperEnd, greaterThan(helperStart));
      final helpers = source.substring(helperStart, helperEnd);
      expect(helpers.contains('DateTime.now().add(_restoreHoldTimeout)'), isTrue);
      expect(helpers.contains('_restoreHoldUntil = null'), isTrue);
      expect(helpers.contains('_restoreTargetTrackId = null'), isTrue);

      final resetStart = source.indexOf('void _resetPlaybackTrackingForSong(');
      final resetEnd = source.indexOf('void _updatePlaybackTrackingForCurrentSong', resetStart);
      final resetBody = source.substring(resetStart, resetEnd);
      expect(resetBody.contains('if (!_restoringPlaybackSession)'), isTrue);
      expect(resetBody.contains('_clearRestorePositionHold();'), isTrue);

      final seekStart = source.indexOf('Future<void> seek(Duration position) async {');
      final seekEnd = source.indexOf('bool get shouldShowVolumeHudForLastVolumeChange', seekStart);
      final seekBody = source.substring(seekStart, seekEnd);
      expect(seekBody.contains('_restoreTargetPosition != position'), isTrue);
      expect(seekBody.contains('_clearRestorePositionHold();'), isTrue);

      final playlistStart = source.indexOf('void _handlePlaylistChanges() {');
      final playlistEnd = source.indexOf('void _handlePlayerChanges() {', playlistStart);
      final playlistBody = source.substring(playlistStart, playlistEnd);
      expect(playlistBody.contains('currentTrack.id != _restoreTargetTrackId'), isTrue);
    });

    test('restore hold keeps historical progress until realPosition catches up', () {
      final start = source.indexOf('void _handlePlayerChanges() {');
      expect(start, greaterThanOrEqualTo(0));
      final end = source.indexOf('void _logSlowPlayerChanges(', start);
      expect(end, greaterThan(start));

      final body = source.substring(start, end);
      expect(body.contains('final bool restoreHoldActive = _restoreTargetPosition != null;'), isTrue);
      expect(body.contains('if (playerDuration > Duration.zero ||'), isTrue);
      expect(body.contains('(_playbackSessionReady && !restoreHoldActive)'), isTrue);
      expect(body.contains('if (_restoreTargetPosition != null) {'), isTrue);
      expect(body.contains('_restoreHoldTolerance'), isTrue);
      expect(body.contains('_restoreHoldUntil'), isTrue);
      expect(body.contains('_clearRestorePositionHold();'), isTrue);
      expect(body.contains('_position = target;'), isTrue);
    });

    test('AudioService.build applies initialHead theme colors and _restorePlaybackSession backfills head', () {
      final buildStart = source.indexOf('AudioSnapshot build() {');
      expect(buildStart, greaterThanOrEqualTo(0));
      final buildEnd = source.indexOf('Future<void> _restorePlaybackSession() async {', buildStart);
      expect(buildEnd, greaterThan(buildStart));
      final buildBody = source.substring(buildStart, buildEnd);
      expect(buildBody.contains('initialHead.song.themeColorsBlob'), isTrue);
      expect(buildBody.contains('_applyThemeColors(ThemeColorHelper.blobToColors('), isTrue);
      expect(buildBody.contains('_trackedPlaybackSongPath = initialHead.song.path;'), isTrue);

      final resetStart = source.indexOf('void _resetPlaybackTrackingForSong(');
      final resetEnd = source.indexOf('void _updatePlaybackTrackingForCurrentSong', resetStart);
      final resetBody = source.substring(resetStart, resetEnd);
      expect(resetBody.contains('song.path == _restoreTargetTrackId'), isTrue);

      final restoreEnd = source.indexOf('Future<void> _restoreRandomPlaybackSession(', buildEnd);
      expect(restoreEnd, greaterThan(buildEnd));
      final restoreBody = source.substring(buildEnd, restoreEnd);
      expect(restoreBody.contains('_sessionManager.saveHeadToPrefs('), isTrue);
      expect(restoreBody.contains('scannerServiceProvider).scopedAccessReady'), isTrue);
      expect(restoreBody.contains('scannerServiceProvider).ready'), isFalse);
      expect(restoreBody.contains('pendingMusic.waveformBlob'), isTrue);

      final waveformStart = source.indexOf('Future<void> _refreshCurrentWaveform(');
      expect(waveformStart, greaterThanOrEqualTo(0));
      final waveformEnd = source.indexOf('Future<void> clearWaveformCache()', waveformStart);
      expect(waveformEnd, greaterThan(waveformStart));
      final waveformBody = source.substring(waveformStart, waveformEnd);
      expect(waveformBody.contains('_sessionManager.saveHeadToPrefs('), isTrue);
    });
  });
}
