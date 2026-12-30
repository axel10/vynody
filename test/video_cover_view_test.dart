import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:vynody/widgets/playback/video_cover_view.dart';

class _FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  int _nextId = 1;
  int playCalls = 0;
  int pauseCalls = 0;
  final Map<int, StreamController<VideoEvent>> _events = {};

  @override
  Future<void> init() async {}

  @override
  Future<int?> create(DataSource dataSource) async {
    return _createPlayer();
  }

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    return _createPlayer();
  }

  int _createPlayer() {
    final id = _nextId++;
    final controller = StreamController<VideoEvent>();
    controller.add(
      VideoEvent(
        eventType: VideoEventType.initialized,
        duration: const Duration(seconds: 5),
        size: const Size(320, 320),
      ),
    );
    _events[id] = controller;
    return id;
  }

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Future<void> dispose(int playerId) async {
    final controller = _events.remove(playerId);
    if (controller != null && !controller.isClosed) {
      unawaited(controller.close());
    }
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) {
    return _events[playerId]?.stream ?? const Stream.empty();
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> play(int playerId) async {
    playCalls++;
  }

  @override
  Future<void> pause(int playerId) async {
    pauseCalls++;
  }

  @override
  Widget buildView(int playerId) => const SizedBox.shrink();
}

void main() {
  late Directory tempDir;
  late File fakeVideoFile;
  late VideoPlayerPlatform previousPlatform;
  late _FakeVideoPlayerPlatform fakePlatform;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('video_cover_view_test_');
    fakeVideoFile = File('${tempDir.path}/cover.mp4')..writeAsBytesSync([0]);
    previousPlatform = VideoPlayerPlatform.instance;
    fakePlatform = _FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = fakePlatform;
  });

  tearDown(() {
    VideoPlayerPlatform.instance = previousPlatform;
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('starts playing when TickerMode flips from false to true and pauses when flipped back', (
    tester,
  ) async {
    final tickerEnabled = ValueNotifier<bool>(false);
    addTearDown(tickerEnabled.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder<bool>(
          valueListenable: tickerEnabled,
          builder: (context, enabled, _) {
            return TickerMode(
              enabled: enabled,
              child: VideoCoverView(
                videoPath: fakeVideoFile.path,
                fallback: const SizedBox.shrink(),
                shouldPlay: true,
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(fakePlatform.playCalls, 0);
    final initialPauseCalls = fakePlatform.pauseCalls;

    // Simulate opening the playback drawer (TickerMode false -> true).
    tickerEnabled.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(fakePlatform.playCalls, 1);

    // Simulate closing the playback drawer (TickerMode true -> false).
    tickerEnabled.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(fakePlatform.pauseCalls, initialPauseCalls + 1);
  });

  testWidgets('reports onReadyChanged true when ready and false when switching to missing file', (
    tester,
  ) async {
    final readyEvents = <bool>[];
    final pathNotifier = ValueNotifier<String>(fakeVideoFile.path);
    addTearDown(pathNotifier.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder<String>(
          valueListenable: pathNotifier,
          builder: (context, path, _) {
            return VideoCoverView(
              videoPath: path,
              fallback: const SizedBox.shrink(),
              shouldPlay: false,
              onReadyChanged: readyEvents.add,
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(readyEvents, [true]);

    pathNotifier.value = '${tempDir.path}/missing.mp4';
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();

    expect(readyEvents, [true, false]);
  });
}
