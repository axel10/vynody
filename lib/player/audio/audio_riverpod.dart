import 'dart:async';
import 'package:path/path.dart' as p;
import 'package:audio_core/audio_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/metadata/acoustid_service.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/ai/ai_api_key_service.dart';
import 'package:vynody/player/ai/lyrics_model_catalog_service.dart';
import 'package:vynody/player/ai/openrouter_api_key_service.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/player/lastfm/lastfm_riverpod.dart';
import 'package:vynody/player/scanner/scanner_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/platform/standalone_queue_window_manager.dart';
import 'package:vynody/utils/device_info_utils.dart';
export 'package:vynody/player/rating/song_rating_service.dart';

final settingsServiceProvider = ChangeNotifierProvider<SettingsService>((ref) {
  throw UnimplementedError(
    'settingsServiceProvider must be overridden before use',
  );
});

final _asyncLowMidEndDeviceProvider = FutureProvider<bool>((ref) async {
  return DevicePerformanceHelper.isLowMidEndDevice();
});

final isLowMidEndDeviceProvider = Provider<bool>((ref) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return false;
  }
  return ref.watch(_asyncLowMidEndDeviceProvider).asData?.value ?? true;
});

final isBlurEffectEnabledProvider = Provider<bool>((ref) {
  return ref.watch(settingsServiceProvider.select((s) => s.isBlurEffectEnabled));
});

final playbackStatusBarModeProvider = Provider<PlaybackStatusBarMode>((ref) {
  try {
    return ref.watch(
      settingsServiceProvider.select((s) => s.playbackStatusBarMode),
    );
  } catch (_) {
    return PlaybackStatusBarMode.landscapeOnly;
  }
});

final isLyricsBlurEffectEnabledProvider = Provider<bool>((ref) {
  return ref.watch(
    settingsServiceProvider.select((s) => s.isLyricsBlurEffectEnabled),
  );
});

@visibleForTesting
final audioServiceStateProvider = NotifierProvider<AudioService, AudioSnapshot>(
  AudioService.new,
);

final audioServiceProvider = Provider<AudioService>((ref) {
  return ref.read(audioServiceStateProvider.notifier);
});

final isWindowMinimizedProvider = StateProvider<bool>((ref) => false);

final isWindowFullScreenProvider = StateProvider<bool>((ref) => false);

final isWindowMaximizedProvider = StateProvider<bool>((ref) => false);

final scannerServiceProvider = ChangeNotifierProvider<ScannerService>((ref) {
  return ScannerService();
});

final playlistServiceProvider = ChangeNotifierProvider<PlaylistService>((ref) {
  return PlaylistService();
});

final geminiApiKeyServiceProvider = Provider<AIApiKeyService>((ref) {
  return AIApiKeyService();
});

final openRouterApiKeyServiceProvider = Provider<OpenRouterApiKeyService>((
  ref,
) {
  return OpenRouterApiKeyService();
});

final lyricsModelCatalogServiceProvider = Provider<LyricsModelCatalogService>((
  ref,
) {
  return LyricsModelCatalogService();
});

final acoustidServiceProvider = Provider<AcoustIDService>((ref) {
  return AcoustIDService(
    apiKey: ref.read(settingsServiceProvider).acoustidApiKey,
  );
});

final audioServiceWiringProvider = Provider<void>((ref) {
  final audio = ref.read(audioServiceProvider);
  final scanner = ref.read(scannerServiceProvider);
  final playlist = ref.read(playlistServiceProvider);
  audio.setScannerService(scanner);
  audio.setPlaylistService(playlist);
  scanner.setPlayerController(audio.playbackController);
  scanner.setSongMissingStateHandler((path, isMissing) {
    audio.setSongMissingStateByPath(path, isMissing);
    playlist.setSongMissingStateByPath(path, isMissing);
  });
  scanner.setSongsPurgedHandler((paths, rootPaths) {
    unawaited(audio.purgeSongsFromQueue(paths: paths, rootPaths: rootPaths));
  });
  ref.read(standaloneQueueWindowManagerProvider);
  // 启动上报服务：把上次退出时残留的待上报记录补交，并挂上周期冲刷定时器。
  ref.read(lastFmScrobbleServiceProvider);
});

final audioSnapshotProvider = Provider<AudioSnapshot>((ref) {
  return ref.watch(audioServiceStateProvider);
});

final audioCurrentMusicProvider = Provider<MusicFile?>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.currentMusic),
  );
});

final audioUserTrackSwitchVersionProvider = Provider<int>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.userTrackSwitchVersion),
  );
});

class AudioPlaybackQueueNotifier extends Notifier<List<MusicFile>> {
  @override
  List<MusicFile> build() {
    ref.listen<AudioSnapshot>(audioSnapshotProvider, (previous, next) {
      if (previous == null ||
          !listEquals(previous.playbackQueue, next.playbackQueue)) {
        state = next.playbackQueue;
      }
    });
    return ref.read(audioSnapshotProvider).playbackQueue;
  }
}

final audioPlaybackQueueProvider =
    NotifierProvider<AudioPlaybackQueueNotifier, List<MusicFile>>(
  AudioPlaybackQueueNotifier.new,
);

class AudioRandomHistoryNotifier extends Notifier<List<MusicFile>> {
  @override
  List<MusicFile> build() {
    ref.listen<AudioSnapshot>(audioSnapshotProvider, (previous, next) {
      if (previous == null ||
          !listEquals(previous.randomHistory, next.randomHistory)) {
        state = next.randomHistory;
      }
    });
    return ref.read(audioSnapshotProvider).randomHistory;
  }
}

final audioRandomHistoryProvider =
    NotifierProvider<AudioRandomHistoryNotifier, List<MusicFile>>(
  AudioRandomHistoryNotifier.new,
);

class AudioRandomQueueNotifier extends Notifier<List<MusicFile>> {
  @override
  List<MusicFile> build() {
    ref.listen<AudioSnapshot>(audioSnapshotProvider, (previous, next) {
      if (previous == null ||
          !listEquals(previous.randomQueue, next.randomQueue)) {
        state = next.randomQueue;
      }
    });
    return ref.read(audioSnapshotProvider).randomQueue;
  }
}

final audioRandomQueueProvider =
    NotifierProvider<AudioRandomQueueNotifier, List<MusicFile>>(
  AudioRandomQueueNotifier.new,
);

final audioCurrentIndexProvider = Provider<int>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.currentIndex),
  );
});

final audioHistoryCursorProvider = Provider<int?>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.historyCursor),
  );
});

final audioDeckCursorProvider = Provider<int?>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.deckCursor),
  );
});

final audioIsPlayingProvider = Provider<bool>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.isPlaying),
  );
});

final audioVolumeProvider = Provider<double>((ref) {
  return ref.watch(audioSnapshotProvider.select((snapshot) => snapshot.volume));
});

final audioIsMutedProvider = Provider<bool>((ref) {
  return ref.watch(audioSnapshotProvider.select((snapshot) => snapshot.isMuted));
});

final audioPositionProvider = Provider<Duration>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.position),
  );
});

final audioDurationProvider = Provider<Duration>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.duration),
  );
});

final audioIsRandomModeProvider = Provider<bool>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.isRandomMode),
  );
});

final audioIsShuffleRandomModeProvider = Provider<bool>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.isShuffleRandomMode),
  );
});

final audioPlaybackModeProvider = Provider<AppPlaybackMode>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.playbackMode),
  );
});

class AudioCurrentThemeColorsMapNotifier
    extends Notifier<Map<String, Color>> {
  @override
  Map<String, Color> build() {
    ref.listen<AudioSnapshot>(audioSnapshotProvider, (previous, next) {
      if (previous == null ||
          !mapEquals(
            previous.currentThemeColorsMap,
            next.currentThemeColorsMap,
          )) {
        state = next.currentThemeColorsMap;
      }
    });
    return ref.read(audioSnapshotProvider).currentThemeColorsMap;
  }
}

final audioCurrentThemeColorsMapProvider =
    NotifierProvider<AudioCurrentThemeColorsMapNotifier, Map<String, Color>>(
  AudioCurrentThemeColorsMapNotifier.new,
);

final audioDynamicStartColorProvider = Provider<Color?>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.dynamicStartColor),
  );
});

final audioDynamicEndColorProvider = Provider<Color?>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.dynamicEndColor),
  );
});

final audioIsLyricsActiveProvider = Provider<bool>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.isLyricsActive),
  );
});

final audioHasSleepTimerProvider = Provider<bool>((ref) {
  return ref.watch(
    audioSnapshotProvider.select(
      (snapshot) => snapshot.sleepTimerRemaining != null,
    ),
  );
});

final audioSleepTimerRemainingProvider = Provider<Duration?>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.sleepTimerRemaining),
  );
});

final audioSleepTimerDurationProvider = Provider<Duration?>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.sleepTimerDuration),
  );
});

final audioProgressProvider = Provider<double>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.progress),
  );
});

final audioIsTransitioningProvider = Provider<bool>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.isTransitioning),
  );
});

final audioIsBufferingProvider = Provider<bool>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.isBuffering),
  );
});

final audioLastActionNextProvider = Provider<bool?>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.isLastActionNext),
  );
});

final audioIsVisualizerEnabledProvider = Provider<bool>((ref) {
  return ref.watch(
    audioSnapshotProvider.select((snapshot) => snapshot.isVisualizerEnabled),
  );
});

final audioCurrentVisualizerOptionsProvider =
    Provider<VisualizerOptimizationOptions>((ref) {
      return ref.watch(
        audioSnapshotProvider.select(
          (snapshot) => snapshot.currentVisualizerOptions,
        ),
      );
    });

final songMetadataProvider = StreamProvider.family<SongMetadata?, String>((ref, path) {
  return MetadataDatabase().watchSongMetadata(path);
});

class CurrentAudioDetailsNotifier extends Notifier<AudioDetails?> {
  /// 精解析（TagLib）防抖延迟：等轮播动画结束，并防抖用户快速划歌
  static const Duration _refineDelay = Duration(milliseconds: 350);

  Timer? _debounceTimer;
  String? _currentPath;
  int? _currentLastModifiedTime;

  /// 本曲目精解析的截止时刻。锚点是「切到这首歌」，而不是「最后一次 build」，
  /// 这样频发的 rebuild 不会把精解析无限往后推。
  DateTime? _refineDeadline;

  /// 已经为哪条路径发起过精解析（成功/失败都算），避免 rebuild 时重复走 FFI。切歌时重置。
  String? _refineTriedPath;

  static AudioDetails buildFastAudioDetails(MusicFile music) {
    var ext = p.extension(music.path).replaceAll('.', '').toLowerCase();
    if (ext.contains('?')) ext = ext.split('?').first;
    if (ext.isEmpty || ext == 'cache' || ext == 'tmp') {
      ext = p.extension(music.name).replaceAll('.', '').toLowerCase();
      if (ext.contains('?')) ext = ext.split('?').first;
    }
    if (ext == 'cache' || ext == 'tmp') ext = '';
    final formatName = (ext == 'mpeg') ? 'mp3' : (ext == 'mp4' ? 'm4a' : (ext.isNotEmpty ? ext : ''));
    String codecName = formatName;
    if (formatName == 'mp3' || formatName == 'mpeg') {
      codecName = 'mp3';
    } else if (formatName == 'm4a' || formatName == 'mp4') {
      codecName = 'aac';
    }
    final duration = music.durationMillis != null && music.durationMillis! > 0
        ? Duration(milliseconds: music.durationMillis!)
        : Duration.zero;

    return AudioDetails(
      formatName: formatName,
      codecName: codecName,
      duration: duration,
      bitrate: 0,
      sampleRate: 0,
      channels: 0,
      bitrateMode: '',
      fileSize: 0,
    );
  }

  @override
  AudioDetails? build() {
    ref.onDispose(() {
      // 注意：riverpod 在 provider **重建**（watch 依赖变化）时也会先触发 onDispose
      // （`ProviderElement._performRebuild()` → `runOnDispose()`）。
      // 所以这里取消掉的防抖定时器，必须由下面的「同曲目早退」分支补挂回来，
      // 否则同一首歌只要在 350ms 窗口内被 rebuild 一次，精解析就永远不会执行，
      // 表现为「只显示格式名、没有采样率/位深/码率」。
      _debounceTimer?.cancel();
      _debounceTimer = null;
    });

    final currentMusic = ref.watch(audioCurrentMusicProvider);
    if (currentMusic == null) {
      _currentPath = null;
      _currentLastModifiedTime = null;
      _refineDeadline = null;
      _refineTriedPath = null;
      _debounceTimer?.cancel();
      _debounceTimer = null;
      return null;
    }

    // 若同一首歌曲（路径及修改时间未改变），且当前已经持有有效解析结果（无论是 fast 还是 refined），
    // 则直接保留现有状态，避免因后台队列更新（波形/封面/主题色等变更）触发无意义的重置与闪烁
    if (_currentPath == currentMusic.path &&
        _currentLastModifiedTime == currentMusic.lastModifiedTime &&
        state != null) {
      // 上面的 onDispose 已经把待执行的精解析定时器取消了，这里补挂
      _armRefine(currentMusic);
      return state;
    }

    if (_currentPath != currentMusic.path) {
      _refineDeadline = null;
      _refineTriedPath = null;
    }

    _currentPath = currentMusic.path;
    _currentLastModifiedTime = currentMusic.lastModifiedTime;
    _debounceTimer?.cancel();
    _debounceTimer = null;

    final audioService = ref.read(audioServiceProvider);
    final cached = audioService.getCachedAudioDetails(
      currentMusic.path,
      lastModifiedTime: currentMusic.lastModifiedTime,
    );

    // 1. 如果内存缓存已有且包含采样率等精细信息，并且文件修改时间匹配，直接秒开
    if (cached != null && cached.sampleRate > 0) {
      return cached;
    }

    // 2. 优先从数据库缓存（MusicFile 或 ScannerMetadataStore）中读取音频信息
    AudioDetails? dbDetails;
    if (currentMusic.sampleRate != null && currentMusic.sampleRate! > 0) {
      dbDetails = currentMusic.toAudioDetails();
    } else {
      final scanner = ref.read(scannerServiceProvider);
      final meta = scanner.metadataMap[currentMusic.path];
      if (meta != null && meta.sampleRate != null && meta.sampleRate! > 0) {
        dbDetails = AudioDetails(
          formatName: meta.format ?? '',
          codecName: meta.codec ?? meta.format ?? '',
          duration: meta.duration != null && meta.duration! > 0
              ? Duration(milliseconds: meta.duration!)
              : (currentMusic.durationMillis != null
                  ? Duration(milliseconds: currentMusic.durationMillis!)
                  : Duration.zero),
          bitrate: meta.bitrate ?? 0,
          sampleRate: meta.sampleRate ?? 0,
          channels: meta.channels ?? 0,
          bitDepth: meta.bitDepth,
          bitrateMode: '',
          fileSize: 0,
        );
      }
    }

    if (dbDetails != null && dbDetails.sampleRate > 0) {
      final refined = _refineFormatNames(dbDetails, currentMusic);
      audioService.setCachedAudioDetails(
        currentMusic.path,
        refined,
        lastModifiedTime: currentMusic.lastModifiedTime,
      );
      if (refined.bitDepth == null && _formatMayHaveBitDepth(refined.formatName)) {
        _armRefine(currentMusic);
      }
      return refined;
    }

    // 3. 内存和数据库均无精细音频信息（未扫描或老版本旧数据），先秒开展示 Fast AudioDetails，完全不走任何 TagLib FFI
    final fastDetails = cached ?? buildFastAudioDetails(currentMusic);

    // 延迟 350ms（等待轮播动画结束并防抖用户快速划歌），随后后台异步读取 TagLib 详细信息并写回数据库
    _armRefine(currentMusic);

    return fastDetails;
  }

  /// 安排一次精解析。幂等：已在跑、或本曲目已发起过，就直接返回。
  ///
  /// 之所以要能在 [build] 的早退分支里反复调用，是因为 rebuild 会先跑
  /// `ref.onDispose` 把定时器取消掉（见 build 里的注释）。
  void _armRefine(MusicFile music) {
    if (_refineTriedPath == music.path) return;
    if (_debounceTimer?.isActive ?? false) return;

    _refineDeadline ??= DateTime.now().add(_refineDelay);
    final remaining = _refineDeadline!.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      // 防抖窗口已被反复 rebuild 耗尽，直接解析，避免精解析被无限推迟
      _loadRefinedDetails(music);
      return;
    }

    _debounceTimer = Timer(remaining, () {
      _debounceTimer = null;
      _loadRefinedDetails(music);
    });
  }

  static bool _formatMayHaveBitDepth(String format) {
    final f = format.toLowerCase().trim();
    return f == 'flac' ||
        f == 'wav' ||
        f == 'wave' ||
        f == 'aiff' ||
        f == 'aif' ||
        f == 'ape' ||
        f == 'wv' ||
        f == 'wavpack' ||
        f == 'alac' ||
        f == 'm4a' ||
        f == 'mp4' ||
        f == 'dsf' ||
        f == 'dff' ||
        f == 'tta' ||
        f == 'wma';
  }

  AudioDetails _refineFormatNames(AudioDetails details, MusicFile music) {
    var formatName = details.formatName.trim();
    var codecName = details.codecName.trim();
    if (formatName.toLowerCase() == 'cache' || formatName.toLowerCase() == 'tmp') {
      formatName = '';
    }
    if (codecName.toLowerCase() == 'cache' || codecName.toLowerCase() == 'tmp') {
      codecName = '';
    }

    if (formatName.isEmpty || codecName.isEmpty) {
      var ext = p.extension(music.name).replaceAll('.', '').toLowerCase();
      if (ext.contains('?')) ext = ext.split('?').first;
      if (ext == 'cache' || ext == 'tmp') ext = '';
      if (ext.isNotEmpty) {
        if (formatName.isEmpty) {
          formatName = (ext == 'mpeg') ? 'mp3' : (ext == 'mp4' ? 'm4a' : ext);
        }
        if (codecName.isEmpty) {
          if (ext == 'mp3' || ext == 'mpeg') {
            codecName = 'mp3';
          } else if (ext == 'm4a' || ext == 'mp4') {
            codecName = 'aac';
          } else {
            codecName = ext;
          }
        }
      }
    }

    return details.copyWith(
      formatName: formatName,
      codecName: codecName,
    );
  }

  /// 供外部在轮播动画完成（onCarouselAnimationComplete）时立即唤起深度解析，无需等待剩余防抖时间
  void loadRefinedImmediately() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    final currentMusic = ref.read(audioCurrentMusicProvider);
    if (currentMusic != null) {
      if (state == null ||
          state?.sampleRate == 0 ||
          (state?.bitDepth == null && _formatMayHaveBitDepth(state?.formatName ?? ''))) {
        _loadRefinedDetails(currentMusic);
      }
    }
  }

  Future<void> _loadRefinedDetails(MusicFile music) async {
    // 标记本曲目已发起过精解析，避免 rebuild 补挂时重复走 TagLib FFI
    _refineTriedPath = music.path;
    final audioService = ref.read(audioServiceProvider);

    final cached = audioService.getCachedAudioDetails(
      music.path,
      lastModifiedTime: music.lastModifiedTime,
    );
    if (cached != null &&
        cached.sampleRate > 0 &&
        (cached.bitDepth != null || !_formatMayHaveBitDepth(cached.formatName))) {
      if (ref.read(audioCurrentMusicProvider)?.path == music.path) {
        state = cached;
      }
      return;
    }

    try {
      final details = await audioService.getAudioDetails(
        path: music.path,
        fallbackMediaUri: music.name,
        forceRefresh: true,
        lastModifiedTime: music.lastModifiedTime,
      );

      final refined = _refineFormatNames(details, music);

      audioService.setCachedAudioDetails(
        music.path,
        refined,
        lastModifiedTime: music.lastModifiedTime,
      );

      // 写回数据库和 ScannerStore，使后续播放无需再次解析，直接优先从数据库缓存读
      final scanner = ref.read(scannerServiceProvider);
      final existing = scanner.metadataMap[music.path];
      if (existing != null) {
        final needsDurationUpdate = refined.duration.inMilliseconds > 0 &&
            (existing.duration == null ||
                (existing.duration! - refined.duration.inMilliseconds).abs() > 1000);
        final needsAudioInfoUpdate = existing.sampleRate == null ||
            existing.sampleRate == 0 ||
            existing.bitrate == null ||
            existing.format == null ||
            (existing.bitDepth == null && refined.bitDepth != null);

        if (needsDurationUpdate || needsAudioInfoUpdate) {
          final updated = existing.copyWith(
            duration: refined.duration.inMilliseconds > 0
                ? refined.duration.inMilliseconds
                : existing.duration,
            sampleRate: refined.sampleRate > 0 ? refined.sampleRate : existing.sampleRate,
            bitrate: refined.bitrate > 0 ? refined.bitrate : existing.bitrate,
            channels: refined.channels > 0 ? refined.channels : existing.channels,
            bitDepth: refined.bitDepth ?? existing.bitDepth,
            format: refined.formatName.isNotEmpty ? refined.formatName : existing.format,
            codec: refined.codecName.isNotEmpty ? refined.codecName : existing.codec,
          );
          unawaited(MetadataDatabase().insertOrUpdateSong(updated));
          scanner.updateMetadataForPath(updated);
        }
      }

      if (ref.read(audioCurrentMusicProvider)?.path == music.path) {
        state = refined;
      }
    } catch (_) {
      // 出错时保持原有 fastDetails，不影响播放
    }
  }
}

final currentAudioDetailsProvider =
    NotifierProvider<CurrentAudioDetailsNotifier, AudioDetails?>(
  CurrentAudioDetailsNotifier.new,
);

String formatAudioSpec(AudioDetails? details) {
  if (details == null) return '';

  final parts = <String>[];

  // 1. Format
  final rawFormat = details.formatName.isNotEmpty
      ? details.formatName
      : details.codecName;
  if (rawFormat.isNotEmpty) {
    parts.add(rawFormat.toUpperCase());
  }

  // 2. Bit depth (e.g. 16BIT, 24BIT)
  if (details.bitDepth != null && details.bitDepth! > 0) {
    parts.add('${details.bitDepth}BIT');
  }

  // 3. Sample rate (e.g. 44.1 kHz, 48 kHz, 96 kHz)
  if (details.sampleRate > 0) {
    final inKhz = details.sampleRate / 1000.0;
    final formattedSr = details.sampleRate % 1000 == 0
        ? inKhz.toInt().toString()
        : inKhz.toStringAsFixed(1);
    parts.add('$formattedSr kHz');
  }

  // 4. Bitrate (e.g. 320 kbps, 1411 kbps)
  if (details.bitrate > 0) {
    final kbps = (details.bitrate / 1000).round();
    parts.add('$kbps kbps');
  }

  return parts.join(' · ');
}
