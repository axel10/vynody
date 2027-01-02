import 'package:audio_core/audio_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/playback_source.dart';

class _Player extends Fake implements PlayerController {
  @override
  String? error;
  bool paused = false;
  @override
  Future<void> pause({
    bool withFade = true,
    FadeSettings? fadeSetting,
    bool bypassGuard = false,
  }) async {
    paused = true;
  }

  @override
  Future<void> play({
    bool withFade = true,
    FadeSettings? fadeSetting,
    bool bypassGuard = false,
  }) async {
    paused = false;
  }
}

class _Core extends Fake implements AudioCoreController {
  @override
  bool manageQueueInternally = true;
  @override
  final _Player player = _Player();
}

class _Audio extends AudioService {
  @override
  final _Core player = _Core();
  @override
  bool get isTransitioning => false;
  @override
  bool get isPlaying => !player.player.paused;
  @override
  int currentIndex = -1;
  @override
  List<MusicFile> queue = [];
  @override
  MusicFile? get currentMusic => currentIndex < 0 ? null : queue[currentIndex];
  @override
  Duration duration = const Duration(seconds: 200);
  @override
  Duration position = Duration.zero;

  int replacements = 0;
  PlaybackReason? lastReason;
  PlaybackSource? album;
  @override
  Future<void> playPlaylist(
    List<MusicFile> songs, {
    int initialIndex = 0,
    PlaybackSource? source,
    PlaybackReason reason = PlaybackReason.user,
  }) async {
    replacements++;
    album = source;
    queue = songs;
    await playAtIndex(initialIndex, reason: reason);
  }

  @override
  Future<void> playAtIndex(
    int index, {
    PlaybackReason reason = PlaybackReason.user,
  }) async {
    lastReason = reason;
    currentIndex = index;
    position = Duration.zero;
    player.player.paused = false;
  }

  @override
  Future<void> seek(Duration position) async {
    this.position = position;
  }
}

void main() {
  final tracks = [
    for (var i = 0; i < 4; i++) MusicFile(path: '/$i', name: 'Song $i'),
  ];
  final source = PlaybackSource(type: PlaybackSourceType.album, id: 'album');
  test('内核尚未返回时长时，按曲目时长推进唱针', () async {
    final audio = _Audio()..duration = Duration.zero;
    final session = VinylSession(audio, [
      tracks.first.copyWith(durationMillis: 180000),
    ], source);
    addTearDown(session.dispose);
    await session.cue(0, 0);
    audio.position = const Duration(seconds: 90);
    expect(session.progress, .5);
    audio.duration = const Duration(seconds: 200);
    expect(session.progress, .45);
  });
  test('唱片只在首次落针时接管，保留全专辑队列，抬针后可以在原曲定位', () async {
    final audio = _Audio();
    final session = VinylSession(audio, tracks, source);
    expect(audio.player.manageQueueInternally, isTrue);
    expect(await session.cue(0, .25), isTrue);
    expect(audio.player.manageQueueInternally, isFalse);
    expect(audio.album, same(source));
    expect(audio.queue, tracks);
    expect(audio.position, const Duration(seconds: 50));
    await session.pause();
    expect(session.playing, isFalse);
    expect(await session.cue(0, .7), isTrue);
    expect(session.playing, isTrue);
    expect(session.progress, .7);
    expect(await session.cue(1, 0, automatic: true), isTrue);
    expect(audio.lastReason, PlaybackReason.autoNext);
    expect(audio.replacements, 1);
    session.dispose();
    expect(audio.player.manageQueueInternally, isTrue);
    expect(audio.isPlaying, isTrue);
  });
  test('外部切歌后取下唱片不暂停新的曲目', () async {
    final audio = _Audio();
    final session = VinylSession(audio, tracks, source);
    await session.cue(1, 0);
    await audio.playAtIndex(3);
    expect(session.index, isNull);
    session.eject();
    expect(audio.isPlaying, isTrue);
    expect(audio.player.manageQueueInternally, isTrue);
    session.dispose();
  });
  test('播放出错时交还队列，重试成功后取下唱片暂停', () async {
    final audio = _Audio();
    final session = VinylSession(audio, tracks, source);
    audio.player.player.error = 'unavailable';
    expect(await session.cue(2, 0), isFalse);
    expect(audio.player.manageQueueInternally, isTrue);
    audio.player.player.error = null;
    expect(await session.cue(2, 0), isTrue);
    session.eject();
    expect(audio.isPlaying, isFalse);
    expect(audio.player.manageQueueInternally, isTrue);
    session.dispose();
  });
}
