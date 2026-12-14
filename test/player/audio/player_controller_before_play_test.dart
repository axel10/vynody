import 'package:audio_core/audio_core.dart';
import 'package:audio_core/src/audio_engine/audio_engine_interface.dart';
import 'package:audio_core/src/player_models.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingAudioEngine implements AudioEngine {
  final List<String> events;

  _RecordingAudioEngine(this.events);

  @override
  Future<void> play({Duration? fadeDuration}) async {
    events.add('engine.play');
  }

  @override
  Future<void> pause({Duration? fadeDuration}) async {
    events.add('engine.pause');
  }

  @override
  Future<void> load(
    String path, {
    bool autoPlay = true,
    Duration? initialPosition,
    double? volume,
    double? replayGainDb,
    double? replayGainPeak,
  }) async {}

  @override
  Future<Duration> getDuration() async => const Duration(minutes: 3);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: invalid_use_of_internal_member
class _TestAudioParent implements AudioVisualizerParent {
  final List<String> events = <String>[];
  late final AudioEngine _engine = _RecordingAudioEngine(events);

  @override
  AudioEngine get engine => _engine;

  @override
  Future<void> clearPlayback() async {}

  @override
  Future<void> loadTrack({
    required bool autoPlay,
    Duration? position,
    PlaybackReason reason = PlaybackReason.playlistChanged,
    FadeSettings? fadeSetting,
  }) async {}

  @override
  Future<bool> handlePlayRequested() async => false;

  @override
  Future<bool> canPlayTrack(AudioTrack track) async => true;

  @override
  Future<String> resolvePlayableUri(String rawUri) async => rawUri;

  @override
  void notifyListeners() {}
}

void main() {
  test('play() awaits onBeforePlay before calling engine.play', () async {
    final parent = _TestAudioParent();
    final controller = PlayerController(parent: parent);

    await controller.load('/music/test.mp3', autoPlay: false);
    parent.events.clear();

    controller.onBeforePlay = () async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      parent.events.add('onBeforePlay');
    };

    await controller.play();

    expect(parent.events, <String>['onBeforePlay', 'engine.play']);
    expect(controller.isPlaying, isTrue);
  });

  test('play() still calls engine.play even if onBeforePlay throws', () async {
    final parent = _TestAudioParent();
    final controller = PlayerController(parent: parent);

    await controller.load('/music/test.mp3', autoPlay: false);
    parent.events.clear();

    controller.onBeforePlay = () async {
      parent.events.add('onBeforePlay:throw');
      throw StateError('session activation failed');
    };

    await controller.play();

    expect(parent.events, <String>['onBeforePlay:throw', 'engine.play']);
    expect(controller.isPlaying, isTrue);
  });

  test('play() still runs onBeforePlay and engine.play when already playing', () async {
    final parent = _TestAudioParent();
    final controller = PlayerController(parent: parent);

    await controller.load('/music/test.mp3', autoPlay: false);
    await controller.play();
    parent.events.clear();

    controller.onBeforePlay = () async {
      parent.events.add('onBeforePlay');
    };

    await controller.play(bypassGuard: true);

    expect(parent.events, <String>['onBeforePlay', 'engine.play']);
  });
}
