part of 'audio_service.dart';

/// A mounted record is silent until its first cue. A different queue or an
/// external track change releases it without pausing the new selection.
abstract class VinylTransport extends ChangeNotifier {
  int get selectionVersion;
  int? get index;
  bool get playing;
  double get progress;
  double get volume;
  VoidCallback? onEnd;
  Future<bool> cue(int index, double fraction, {bool automatic = false});
  Future<void> pause();
  Future<void> resume();
  Future<void> setVolume(double volume);
  void eject();
}

class VinylSession extends VinylTransport {
  VinylSession(this._audio, this._tracks, this._source);

  final AudioService _audio;
  final List<MusicFile> _tracks;
  final PlaybackSource _source;
  bool _disposed = false;
  bool _selecting = false;
  bool _previousHandoff = true;
  (int, int, bool, double)? _lastUpdate;
  int? _selected;

  @override
  int get selectionVersion => _audio.userTrackSwitchVersion;

  bool get _ownsQueue => identical(_audio._vinyl, this);
  bool get _matches =>
      _selected != null &&
      _audio.currentIndex == _selected &&
      _audio.currentMusic?.path == _tracks[_selected!].path;
  @override
  int? get index => _ownsQueue && _matches ? _selected : null;
  @override
  bool get playing => index != null && _audio.isPlaying;
  @override
  double get volume => _audio.volume;

  // 远程流刚开始播放时，内核可能已经报告位置但还没有给出时长。
  int get _durationMillis {
    final measured = _audio.duration.inMilliseconds;
    if (measured > 0) return measured;
    final i = _selected;
    return i == null ? 0 : _tracks[i].durationMillis ?? 0;
  }

  @override
  double get progress {
    final length = _durationMillis;
    return length > 0
        ? (_audio.position.inMilliseconds / length).clamp(0.0, 1.0)
        : 0;
  }

  void _sync() {
    if (_selecting || _disposed) return;
    if (!_matches) {
      _release();
    } else {
      // Audio notifications also carry visualizer and metadata changes.
      final value = (
        _audio.position.inMilliseconds ~/ 250,
        _durationMillis,
        playing,
        volume,
      );
      if (_lastUpdate == value) return;
      _lastUpdate = value;
      notifyListeners();
    }
  }

  void _ended(String? path) {
    if (_selecting || index == null) return;
    // Remote tracks may have a resolved URI different from MusicFile.path.
    final current = _audio.player.player.currentPath;
    if (path != null && current != null && path != current) return;
    onEnd?.call();
  }

  @override
  Future<bool> cue(int index, double fraction, {bool automatic = false}) async {
    if (_disposed || _selecting || _audio.isTransitioning) return false;
    final sameTrack = this.index == index;
    final queue = _audio.queue;
    final reuse =
        _ownsQueue &&
        _matches &&
        queue.length == _tracks.length &&
        queue[index].path == _tracks[index].path;
    if (!_ownsQueue) {
      _audio._vinyl?._release();
      _previousHandoff = _audio.player.manageQueueInternally;
    }
    _selecting = true;
    _selected = index;
    _audio._vinyl = this;
    // The album remains intact. Only the ENDED handoff changes, never the
    // persisted random policy or playback mode.
    _audio.player.manageQueueInternally = false;
    try {
      if (!reuse) {
        await _audio.playPlaylist(
          _tracks,
          initialIndex: index,
          source: _source,
          reason: automatic ? PlaybackReason.autoNext : PlaybackReason.user,
        );
      } else if (!sameTrack || automatic) {
        await _audio.playAtIndex(
          index,
          reason: automatic ? PlaybackReason.autoNext : PlaybackReason.user,
        );
      }
      if (!_ownsQueue || !_matches || _audio.player.player.error != null) {
        return false;
      }
      if (fraction > 0 || sameTrack) {
        final length = _durationMillis;
        if (length > 0 || fraction == 0) {
          await _audio.seek(
            Duration(milliseconds: (length * fraction).round()),
          );
        }
      }
      if (_ownsQueue && _matches && !_audio.isPlaying && sameTrack) {
        await resume();
      }
      return this.index == index && _audio.player.player.error == null;
    } finally {
      _selecting = false;
      if (_ownsQueue) {
        if (!_matches || _audio.player.player.error != null) {
          _release();
        } else {
          notifyListeners();
        }
      }
    }
  }

  @override
  Future<void> pause() async {
    if (playing) await _audio.player.player.pause(bypassGuard: true);
  }

  @override
  Future<void> resume() async {
    if (index != null && !playing) {
      await _audio.player.player.play();
    }
  }

  @override
  Future<void> setVolume(double volume) async {
    await _audio.setVolume(volume, showVolumeHud: false);
    if (!_disposed && !_ownsQueue) notifyListeners();
  }

  void _release() {
    if (!_ownsQueue) return;
    _audio._vinyl = null;
    _audio.player.manageQueueInternally = _previousHandoff;
    _selected = null;
    if (!_disposed) notifyListeners();
  }

  @override
  void eject() {
    unawaited(pause());
    _release();
  }

  @override
  void dispose() {
    _disposed = true;
    _release();
    super.dispose();
  }
}
