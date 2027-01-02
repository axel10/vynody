import 'dart:async';
import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_core/audio_core.dart' hide AppLog;
import 'package:path_provider/path_provider.dart';

import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_snapshot.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/loudness_normalization.dart';
import 'package:vynody/player/audio/playback_source.dart';
import 'package:vynody/player/audio/spatial_audio_mode.dart';
import 'package:vynody/player/library/album_library.dart';
import 'package:vynody/player/library/artist_library.dart';
import 'package:vynody/player/metadata/loudness_backfill_service.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/artwork_constants.dart';
import 'package:vynody/player/metadata/artwork_resolver.dart';

import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/settings/theme_color_helper.dart';
import 'package:vynody/player/settings/track_artwork_theme_service.dart';
import 'package:vynody/player/settings/visualizer_options_service.dart';
import 'package:vynody/player/audio/playback_queue_processor.dart';
import 'package:vynody/player/audio/ui_notify_throttle.dart';
import 'package:vynody/player/audio/waveform_service.dart';
import 'package:vynody/player/platform/windows_integration_service.dart';
import 'package:vynody/player/platform/android_integration_service.dart';
import 'package:vynody/player/platform/darwin_integration_service.dart';
import 'package:vynody/player/platform/linux_integration_service.dart';
import 'package:vynody/player/platform/desktop_tray_service.dart';
import 'package:vynody/player/scanner/scanner_service.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/utils/memory_trace.dart';
import 'package:vynody/utils/startup_gate.dart';
import 'package:vynody/player/lyrics/lyrics_controller.dart';
import 'package:vynody/player/lyrics/lyrics_controller_state.dart';
import 'package:vynody/player/lyrics/lyrics_controller_dependencies.dart';
import 'package:vynody/player/audio/android_usb_exclusive_controller.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/playback_session_manager.dart';
import 'package:vynody/player/audio/queue_background_processor.dart';
import 'package:vynody/player/library/library_insights_service.dart';
import 'package:vynody/utils/app_log.dart';
import 'package:vynody/utils/artwork_signature.dart';
import 'package:vynody/player/lyrics/lyrics_riverpod.dart';
import 'package:vynody/player/remote/remote_server_riverpod.dart';
import 'package:vynody/player/remote/services/remote_playback_reporter.dart';
import 'package:vynody/utils/localized_text.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/lastfm/lastfm_riverpod.dart';
import 'package:vynody/player/lastfm/lastfm_scrobble_service.dart';

part 'vinyl_session.dart';

class AudioService extends Notifier<AudioSnapshot> {
  VinylSession? _vinyl;
  static const String _volumeStorageKey = 'player_volume';
  static const String _previousVolumeStorageKey = 'player_previous_volume';
  static const String _isMutedStorageKey = 'player_is_muted';

  late final AudioCoreController _player;
  bool _playerInitialized = false;
  AppPlaybackMode _playbackMode = AppPlaybackMode.queue;
  PlaybackSource? _currentSource;
  bool _isHandlingQueueFinished = false;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _volume = 100.0;
  double _previousVolume = 100.0;
  bool _isMuted = false;
  final UsbExclusiveVolumeVault _usbExclusiveVolumeVault =
      UsbExclusiveVolumeVault();
  final MetadataDatabase _db = MetadataDatabase();
  final Map<String, Uint8List> _artworkCache = {};
  static const int _maxAudioDetailsCacheSize = 100;
  final Map<String, ({AudioDetails details, int? lastModifiedTime, int? fileSize})>
      _audioDetailsCache = {};

  /// 待回写进 playlist track 的队列元数据更新（按路径合并后批量提交）。
  final Map<String, MusicFile> _pendingQueueMetadataWrites = <String, MusicFile>{};
  Timer? _queueMetadataWriteBackTimer;

  AudioTrack _audioTrackForSong(MusicFile song) {
    var effectivePath = song.path;
    if (Platform.isIOS || Platform.isMacOS) {
      if (!RemoteMediaResolver.isRemoteUri(effectivePath)) {
        final resolved = ScannerPathUtils.resolveIosSandboxPath(effectivePath);
        if (resolved.isNotEmpty) {
          effectivePath = resolved;
        }
      }
    }

    return AudioTrack(
      id: effectivePath,
      uri: effectivePath,
      title: song.title ?? song.displayName,
      artist: song.artist,
      album: song.album,
      duration: song.durationMillis != null && song.durationMillis! > 0
          ? Duration(milliseconds: song.durationMillis!)
          : null,
      metadata: <String, Object?>{
        'filePath': effectivePath,
        if (song.mediaUri != null) 'mediaUri': song.mediaUri,
        'musicFile': song,
      },
    );
  }

  /// 队列项的唯一包装入口：队列是会话级生命周期，只允许**当前曲**带二进制列。
  ///
  /// 每首在会话里播过的歌都会在队列里留一份封面原图（100KB~3MB，且不走
  /// `ImageCache`），一晚上几十首就是几十上百 MB；`waveformBlob` 虽然每首
  /// 只有几百字节，但同样没有任何非当前曲的读者。非当前曲只需要
  /// `thumbnailPath` 就能出图（`SongThumbnail` 的 `bytes == null` 分支），
  /// 原图统一走 [_artworkCache]（有界 200 条），波形走 DB + `MusicFile.waveform`
  /// 的 8 条内存缓存。
  ///
  /// 请勿绕过这个函数直接 `replaceTrack(_audioTrackForSong(...))`。
  AudioTrack _queueTrackForSong(MusicFile song) {
    final keepPath = _player.playlist.currentTrack?.uri;
    if (!shouldStripQueueBinaryBlobs(songPath: song.path, keepPath: keepPath)) {
      return _audioTrackForSong(song);
    }
    if (song.artworkBytes == null && song.waveformBlob == null) {
      return _audioTrackForSong(song);
    }
    return _audioTrackForSong(
      song.copyWith(artworkBytes: null, waveformBlob: null),
    );
  }

  /// 队列项是否该剥掉二进制列（`artworkBytes` / `waveformBlob`）。
  /// 抽成静态纯函数便于回归测试。
  ///
  /// `AudioTrack.uri` 存的是 iOS/macOS 沙盒解析后的路径，`MusicFile.path`
  /// 可能还是旧的容器 UUID，直接字符串比较会把当前曲误判成非当前曲、
  /// 把它的封面和波形也剥掉。
  static bool shouldStripQueueBinaryBlobs({
    required String songPath,
    required String? keepPath,
  }) {
    if (keepPath == null || keepPath.isEmpty) return true;
    if (songPath == keepPath) return false;
    if (!Platform.isIOS && !Platform.isMacOS) return true;
    // 内部带 _resolutionCache，重复调用不会打 IO。
    return ScannerPathUtils.resolveIosSandboxPath(songPath) != keepPath;
  }

  MusicFile? _musicFileForTrack(AudioTrack? track) {
    if (track == null) return null;
    final cached = track.metadataValue<MusicFile>('musicFile');
    if (cached != null) return cached;
    return MusicFile(
      path: track.uri,
      name: track.title ?? p.basename(track.uri),
      title: track.title,
      artist: track.artist,
      album: track.album,
      durationMillis: track.duration?.inMilliseconds,
    );
  }

  List<MusicFile> get queue {
    return _player.playlist.items
        .map(_musicFileForTrack)
        .whereType<MusicFile>()
        .toList(growable: false);
  }

  List<MusicFile> get _queue => queue;

  int get currentIndex => _player.playlist.currentIndex ?? -1;
  int get _currentIndex => currentIndex;

  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  double get volume => _volume;
  bool get isMuted => _isMuted;
  List<MusicFile> get playbackQueue => queue;

  bool get isBuffering {
    final path = currentMusic?.path;
    if (path == null) return false;
    final isRemote =
        RemoteMediaResolver.isRemoteUri(path) ||
        path.startsWith('http://') ||
        path.startsWith('https://');
    if (!isRemote) return false;
    return _isTransitioning ||
        _player.isTransitioning ||
        _player.player.currentState == PlayerState.buffering;
  }

  MusicFile? get currentMusic =>
      _musicFileForTrack(_player.playlist.currentTrack) ?? _pendingInitialMusic;

  MusicFile? get nextMusic =>
      _playerInitialized ? _musicFileForTrack(_player.playlist.nextTrack) : null;

  MusicFile? get previousMusic => _playerInitialized
      ? _musicFileForTrack(_player.playlist.previousTrack)
      : null;

  AudioDetails? getCachedAudioDetails(
    String path, {
    int? lastModifiedTime,
    int? fileSize,
  }) {
    final entry = _audioDetailsCache.remove(path);
    if (entry == null) return null;

    if (lastModifiedTime != null &&
        entry.lastModifiedTime != null &&
        lastModifiedTime != entry.lastModifiedTime) {
      return null;
    }
    if (fileSize != null &&
        entry.fileSize != null &&
        fileSize != entry.fileSize) {
      return null;
    }

    _audioDetailsCache[path] = entry;
    return entry.details;
  }

  void setCachedAudioDetails(
    String path,
    AudioDetails details, {
    int? lastModifiedTime,
    int? fileSize,
  }) {
    _audioDetailsCache.remove(path);
    _audioDetailsCache[path] = (
      details: details,
      lastModifiedTime: lastModifiedTime,
      fileSize: fileSize,
    );
    if (_audioDetailsCache.length > _maxAudioDetailsCacheSize) {
      _audioDetailsCache.remove(_audioDetailsCache.keys.first);
    }
  }

  void clearAudioDetailsCache([String? path]) {
    if (path != null) {
      _audioDetailsCache.remove(path);
    } else {
      _audioDetailsCache.clear();
    }
  }
  bool? _lastActionNext;
  int _userTrackSwitchVersion = 0;
  bool _isTransitioning = false;

  int get userTrackSwitchVersion => _userTrackSwitchVersion;

  void _recordUserTrackSwitch() {
    _userTrackSwitchVersion++;
  }
  DateTime _lastPlayerNotifyAt = DateTime.fromMillisecondsSinceEpoch(0);
  Duration _lastNotifiedPosition = Duration.zero;
  Duration _lastNotifiedDuration = Duration.zero;
  bool? _lastNotifiedIsPlaying;
  bool? _lastNotifiedIsBuffering;
  int _lastNotifiedIndex = -1;
  String? _lastNotifiedFilePath;

  /// 位置通知（[PlayerController.updatePosition]）是 60Hz 的高频信号，
  /// 而 [_handlePlayerChanges] 里挂着一堆「每秒看几次就够」的活：自动保存
  /// 定时器重估、Last.fm 上报判定、平台侧时间轴同步、歌词补抓。全部按帧跑
  /// 会把 UI isolate 吃满 —— CPU profile 上这些活连同定时器唤醒调度占了
  /// 68%，vsync 只剩 6% 的窗口，画面直接停止出帧。
  ///
  /// 所以这里分两档：每帧只更新位置并通知 [_positionListeners]；其余重活
  /// 按 [_heavyPlayerSyncInterval] 的节奏执行。
  static const Duration _heavyPlayerSyncInterval = Duration(milliseconds: 200);

  /// 上一次执行重活的时间。null 表示还没跑过，首帧必须跑。
  DateTime? _lastHeavyPlayerSyncAt;

  /// 单次 [_handlePlayerChanges] 超过这个耗时才算「异常慢」。
  ///
  /// 它挂在 60Hz 的位置通知上，单帧预算只有 16.6ms；吃掉一半以上就会
  /// 开始丢帧。取 8ms 作为告警线，给后面的出帧留出余量。
  static const int _slowPlayerChangesThresholdMicros = 8000;

  /// 慢回调告警的节流时间戳 —— 卡住时每帧都会超阈值，不节流会刷爆日志。
  DateTime _lastSlowPlayerChangesLogAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// Last.fm 上报服务实例。
  ///
  /// 热路径上每帧 `ref.read` 一次 provider 会付出容器查找的代价，这里在首次
  /// 用到时取一次并缓存。
  LastFmScrobbleService? _lastFmScrobbleServiceCache;
  final Map<String, SongPaletteProfile> _artworkPaletteProfiles = {};
  Future<void>? _artworkPalettesLoadFuture;
  bool _artworkPalettesLoaded = false;
  int _artworkPalettesLoadGeneration = 0;
  Map<String, Color> _lastAppliedBaseThemeColors = const {};
  final Map<String, String> _nonMd5CoverHashCache = {};
  late final SettingsService settingsService;
  late final VisualizerOptionsService _visualizerOptions;
  late final PlaybackQueueProcessor _queueProcessor;
  late final WaveformService _waveformService;
  ScannerService? _scannerService;
  PlaylistService? _playlistService;
  void Function({required bool skipped})? _missingSongNoticeHandler;
  void Function({required bool skipped})? _corruptedSongNoticeHandler;
  void Function(String message)? _remotePlaybackErrorHandler;
  bool _isLyricsActive = false;
  bool _lastDesktopLyricsEnabled = false;
  Timer? _sleepTimer;
  DateTime? _sleepTimerEndAt;
  Duration? _sleepTimerDuration;
  bool _sleepTimerStopAfterCurrentSong = false;
  bool _sleepTimerWaitingForTrackEnd = false;
  String? _sleepTimerWaitingTrackPath;
  int _lastWaveformChunks = -1;
  bool _lastWaveformEnabled = false;
  int _lastSampleStride = -1;
  StreamSubscription<List<double>>? _currentWaveformSubscription;
  Timer? _waveformReadingLogTimer;
  int _waveformReadingSessionId = 0;

  /// [_refreshCurrentWaveform] 当前正在整首解码的曲目路径。
  ///
  /// 队列后台预热（`PlaybackQueueProcessor._processSongHeavyData`）据此跳过同一首，
  /// 避免起播瞬间两路并发把同一个文件各解一遍：在外接盘上两个整解码互相抢 IO，
  /// 会把「+1」的预热整整推后一首的时间。
  String? _waveformReadingPath;

  /// 队列后台处理器用：这条曲目的波形是否已由播放侧在读。
  bool isWaveformReadingFor(String path) => _waveformReadingPath == path;
  StreamSubscription<String?>? _trackEndedSubscription;
  static const Duration _foregroundHeadSaveInterval = Duration(seconds: 2);
  static const Duration _backgroundHeadSaveInterval = Duration(seconds: 5);
  bool _disposed = false;
  bool _restoringPlaybackSession = false;
  bool _playbackSessionReady = false;
  bool _sessionFileDirty = false;
  late final PlaybackSessionManager _sessionManager;
  late final QueueBackgroundProcessor _queueBackgroundProcessor;
  /// 用户的可视化开关，只决定「播放页要不要画频谱」，不再决定是否采集 FFT。
  bool _userVisualizerEnabled = true;
  /// Pro 授权缓存：FFT 采集准入条件要在 tick / listener 热路径上求值，
  /// 每次都走 ref 读 provider 既有被销毁后抛错的风险，也没必要。
  bool _isProUnlocked = false;
  bool _isWindowMinimized = false;
  bool _isAppBackgrounded = false;
  /// 与 audio_core 的 position tick 同开关的 UI 通知节流标记。
  /// Rust 引擎的 statusStream 每 500ms 无条件推一条，窗口不可见时它仍会
  /// 走 _handlePlayerChanges -> _notifyIfNeeded -> state = snapshot，
  /// 于是整棵 UI 每 500ms rebuild 一次并出一帧（GPU 常驻 1%+）。
  bool _uiNotificationsThrottled = false;
  AppLifecycleListener? _lifecycleListener;
  bool _initialVolumeApplied = false;
  bool _showVolumeHudForLastVolumeChange = true;
  late final VoidCallback _settingsListener;
  DateTime _lastPositionDebugLogAt = DateTime.fromMillisecondsSinceEpoch(0);
  String? _trackedPlaybackSongPath;
  bool _hasLoggedCurrentPlayback = false;
  Duration _lastPlaybackObservedPosition = Duration.zero;
  String? _lastReportedPlayerError;

  Duration? _seekTargetPosition;
  bool _isSeeking = false;
  DateTime? _lastSeekTime;
  /// 启动恢复会话时的目标位置保护：从首帧预置历史进度起，一直保持到原生引擎
  /// 真正追平恢复位置（或超时 / 出错 / 用户切歌、seek 等显式重置）。
  ///
  /// 只守到 `_playbackSessionReady` 不够：恢复里的 `seek` 返回后原生引擎仍在
  /// BUFFERING，还会吐 `posMs=0` / `duration=0` 的旧快照；保护一撤，
  /// `_handlePlayerChanges` 会把进度打回 0，等 READY 报回真实值又跳回来。
  Duration? _restoreTargetPosition;
  DateTime? _restoreHoldUntil;
  String? _restoreTargetTrackId;
  static const Duration _restoreHoldTimeout = Duration(seconds: 5);
  static const Duration _restoreHoldTolerance = Duration(seconds: 1);

  void _holdRestorePosition(
    Duration target, {
    String? trackId,
    bool withTimeout = true,
  }) {
    _restoreTargetPosition = target;
    if (trackId != null && trackId.isNotEmpty) {
      _restoreTargetTrackId = trackId;
    }
    _restoreHoldUntil = withTimeout
        ? DateTime.now().add(_restoreHoldTimeout)
        : null;
  }

  void _clearRestorePositionHold() {
    _restoreTargetPosition = null;
    _restoreHoldUntil = null;
    _restoreTargetTrackId = null;
  }

  /// 首帧同步回显用的轻量曲目摘要：在后台 `_restorePlaybackSession` 加载完整队列前，
  /// 让第一帧即可直接显示上次曲目与历史进度位置。
  MusicFile? _pendingInitialMusic;

  // 独立的 FFT 输出流（用于迷你播放器）
  VisualizerOutputStream? _miniPlayerFftStream;

  Color? _dynamicStartColor;
  Color? _dynamicEndColor;
  Map<String, Color> _currentThemeColorsMap = const {};
  Map<String, Color> _unmodifiableCurrentThemeColorsMap = const {};

  void _updateThemeColorsMap(Map<String, Color> colors) {
    _currentThemeColorsMap = colors;
    _unmodifiableCurrentThemeColorsMap = colors.isEmpty
        ? const {}
        : Map<String, Color>.unmodifiable(colors);
  }
  late final WindowsIntegrationService? _windowsIntegration;
  late final AndroidIntegrationService? _androidIntegration;
  late final DarwinIntegrationService? _darwinIntegration;
  late final LinuxIntegrationService? _linuxIntegration;
  late final DesktopTrayService? _desktopTrayIntegration;
  String? _themePaletteRecomputeInProgressPath;

  WindowsIntegrationService? get windowsIntegration => _windowsIntegration;
  Color? get dynamicStartColor => _dynamicStartColor;
  Color? get dynamicEndColor => _dynamicEndColor;
  Map<String, Color> get currentThemeColorsMap => _currentThemeColorsMap;
  bool get isLyricsActive => _isLyricsActive;
  bool get isLyricsNeeded {
    if (_isLyricsActive) return true;
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS) &&
        settingsService.enableDesktopLyrics) {
      return true;
    }
    return false;
  }
  bool get isLyricsLoading => _lyricsState.isLyricsLoading;
  bool get hasLyrics => _lyricsState.hasLyrics;
  bool get lyricsSearchAttempted => _lyricsState.lyricsSearchAttempted;
  Duration? get sleepTimerRemaining {
    final endAt = _sleepTimerEndAt;
    if (endAt == null) {
      return _sleepTimerWaitingForTrackEnd ? Duration.zero : null;
    }

    final remaining = endAt.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      return Duration.zero;
    }
    return remaining;
  }

  Duration? get sleepTimerDuration => _sleepTimerDuration;
  bool get hasSleepTimer =>
      _sleepTimerEndAt != null || _sleepTimerWaitingForTrackEnd;
  bool get sleepTimerStopAfterCurrentSong => _sleepTimerStopAfterCurrentSong;

  @override
  AudioSnapshot build() {
    settingsService = ref.read(settingsServiceProvider);
    _volume = settingsService.prefs.getDouble(_volumeStorageKey) ?? 100.0;
    _previousVolume =
        settingsService.prefs.getDouble(_previousVolumeStorageKey) ?? 100.0;
    _isMuted = settingsService.prefs.getBool(_isMutedStorageKey) ?? false;

    final initialFadeEnabled = settingsService.enableFadeEffect;
    final streamCacheManager = AudioStreamCacheManager(
      maxCacheSizeBytesGetter: () => settingsService.remoteCacheMaxSizeBytes,
      onTrackCached: (cacheKey, file) {
        _handleRemoteTrackCacheReady(cacheKey, file);
      },
    );

    _player = AudioCoreController(
      fadeSettings: FadeSettings(
        fadeOnSwitch: initialFadeEnabled,
        fadeOnPauseResume: initialFadeEnabled,
        mode: FadeMode.crossfade,
      ),
      streamCacheManager: streamCacheManager,
    );
    _playerInitialized = true;
    _player.manageQueueInternally = true;
    _player.playlist.setMode(_playbackMode.toCoreMode());

    final isProUnlocked = ref.read(isProUnlockedProvider);
    _isProUnlocked = isProUnlocked;
    _userVisualizerEnabled =
        isProUnlocked && settingsService.isVisualizerEnabled;

    _player.setUriResolver((rawUri) async {
      if (RemoteMediaResolver.isRemoteUri(rawUri)) {
        try {
          final storage = await ref.read(remoteServerStorageProvider.future);
          final resolver = RemoteMediaResolver(
            storage: storage,
            cacheManager: _player.streamCacheManager,
          );
          return await resolver.resolvePlayableSource(rawUri);
        } catch (e) {
          debugPrint('[AudioService] Custom URI resolver error: $e');
          throw StateError(
            'Failed to resolve remote audio source ($e): $rawUri',
          );
        }
      }
      return rawUri;
    });

    final isDesktop =
        Platform.isWindows || Platform.isLinux || Platform.isMacOS;
    _lifecycleListener = AppLifecycleListener(
      onStateChange: (state) {
        final nextBackgrounded =
            (state == AppLifecycleState.paused ||
            state == AppLifecycleState.hidden ||
            (!isDesktop && state == AppLifecycleState.inactive));
        debugPrint(
          '[AudioService] lifecycle=$state backgrounded=$_isAppBackgrounded->$nextBackgrounded '
          'isPlaying=$_isPlaying playerState=${_player.player.currentState} '
          'sessionTransitioning=${_player.player.isAudioSessionTransitioning}',
        );
        if (_isAppBackgrounded != nextBackgrounded) {
          _isAppBackgrounded = nextBackgrounded;
           _updateEffectiveVisualizerState();
           _updatePlaybackSessionAutoSaveTimer();
           _syncBackgroundThrottle();
           if (_isAppBackgrounded) {
            unawaited(_persistPlaybackHead());
            if (_sessionFileDirty) {
              unawaited(_persistPlaybackSession());
            }
          } else {
            if (_queue.isNotEmpty &&
                _currentIndex >= 0 &&
                _currentIndex < _queue.length) {
              _startQueueBackgroundProcessing(
                priorityPath: _queue[_currentIndex].path,
              );
            }
          }
        }
        if (state == AppLifecycleState.resumed && Platform.isIOS) {
          unawaited(_darwinIntegration?.onAppResumed());
        }
      },
    );
    ref.onDispose(() {
      _lifecycleListener?.dispose();
    });

    // 授权状态变化（新增曲库根、外部拖入登记）之后，当前曲目可能才第一次读得到
    // 同目录封面，主题色不会自己刷新，这里补一次重算。
    void handleArtworkAccessRevision() {
      final path = currentMusic?.path;
      if (path == null || RemoteMediaResolver.isRemoteUri(path)) return;
      unawaited(recomputeThemeColorsWithMaster(songPath: path));
    }

    MetadataHelper.accessRevision.addListener(handleArtworkAccessRevision);
    ref.onDispose(() {
      MetadataHelper.accessRevision.removeListener(handleArtworkAccessRevision);
    });

    ref.listen<bool>(isWindowMinimizedProvider, (_, next) {
      _isWindowMinimized = next;
      _updateEffectiveVisualizerState();
      _syncBackgroundThrottle();
    });

    ref.listen<bool>(isProUnlockedProvider, (previous, isUnlocked) {
      if (_disposed || previous == isUnlocked) return;
      _isProUnlocked = isUnlocked;
      final currentVisualizerEnabled =
          isUnlocked && settingsService.isVisualizerEnabled;
      if (_userVisualizerEnabled != currentVisualizerEnabled) {
        _userVisualizerEnabled = currentVisualizerEnabled;
        _updateEffectiveVisualizerState();
      }
      final currentEqualizerEnabled =
          isUnlocked && settingsService.equalizerEnabled;
      unawaited(_player.setEqualizerEnabled(currentEqualizerEnabled));
      unawaited(
        _player.setReverbConfig(
          settingsService.spatialAudioMode.toReverbConfig(
            isProUnlocked: isUnlocked,
          ),
        ),
      );
      if (Platform.isWindows) {
        final isExclusive = isUnlocked &&
            settingsService.windowsAudioOutputMode == 'wasapi_exclusive';
        final devId = settingsService.windowsAudioDeviceId.trim().isEmpty
            ? null
            : settingsService.windowsAudioDeviceId.trim();
        unawaited(
          _player.setAudioOutputMode(
            mode: isExclusive
                ? AudioOutputMode.wasapiExclusive
                : AudioOutputMode.shared,
            deviceId: devId,
            releaseOnPause: settingsService.wasapiReleaseOnPause,
            bitPerfect: settingsService.wasapiBitPerfect,
          ),
        );
      }
      notifyListeners();
    });
    _visualizerOptions = VisualizerOptionsService(
      controller: _player,
      settingsService: settingsService,
    );
    _waveformService = WaveformService(db: _db, player: _player);
    _queueProcessor = PlaybackQueueProcessor(
      db: _db,
      player: _player,
      settingsService: settingsService,
      waveformService: _waveformService,
      // 播放侧正在整首解码的曲目，后台预热不要再解一遍（同一文件两份解码抢 IO）。
      isWaveformReading: isWaveformReadingFor,
      remoteMediaResolverGetter: () async {
        final storage = await ref.read(remoteServerStorageProvider.future);
        return RemoteMediaResolver(storage: storage);
      },
    );
    _lastWaveformChunks = settingsService.waveformChunks;
    _lastWaveformEnabled = settingsService.isWaveformProgressBarEnabled;
    _lastSampleStride = settingsService.sampleStride;
    _lastDesktopLyricsEnabled = !kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS) &&
        settingsService.enableDesktopLyrics;

    _sessionManager = PlaybackSessionManager();
    final initialHead = _sessionManager.loadHeadSync(settingsService.prefs);
    if (initialHead != null) {
      final headDurationMs = initialHead.durationMs > 0
          ? initialHead.durationMs
          : (initialHead.song.durationMillis ?? 0);
      final safeMaxMs = headDurationMs > 0
          ? headDurationMs
          : (initialHead.positionMs < 0 ? 0 : initialHead.positionMs);
      final initialPosition = Duration(
        milliseconds: initialHead.positionMs.clamp(0, safeMaxMs).toInt(),
      );
      _pendingInitialMusic = initialHead.song;
      _trackedPlaybackSongPath = initialHead.song.path;
      _position = initialPosition;
      _duration = headDurationMs > 0
          ? Duration(milliseconds: headDurationMs)
          : Duration.zero;
      _playbackMode = initialHead.playbackMode;
      if (initialPosition > Duration.zero) {
        _holdRestorePosition(
          initialPosition,
          trackId: initialHead.song.path,
          withTimeout: false,
        );
      }
      final initialThemeBlob = initialHead.song.themeColorsBlob;
      if (initialThemeBlob != null && initialThemeBlob.isNotEmpty) {
        _applyThemeColors(ThemeColorHelper.blobToColors(initialThemeBlob));
      }
      AppLog.log(
        '[StartupHead] loaded sync head: '
        'song="${initialHead.song.title ?? initialHead.song.name}", '
        'posMs=${initialPosition.inMilliseconds}, '
        'durMs=$headDurationMs, '
        'hasWaveform=${initialHead.song.waveformBlob != null && initialHead.song.waveformBlob!.isNotEmpty}',
        mirrorToConsole: true,
      );
    } else {
      AppLog.log('[StartupHead] no sync head in prefs', mirrorToConsole: true);
    }
    _queueBackgroundProcessor = QueueBackgroundProcessor(
      db: _db,
      queueProcessor: _queueProcessor,
      remoteStorageGetter: () => ref.read(remoteServerStorageProvider.future),
    );

    _windowsIntegration = Platform.isWindows
        ? WindowsIntegrationService(this)
        : null;
    _androidIntegration = Platform.isAndroid
        ? AndroidIntegrationService(this)
        : null;
    _darwinIntegration = (Platform.isIOS || Platform.isMacOS)
        ? DarwinIntegrationService(this)
        : null;
    if (Platform.isIOS && _darwinIntegration != null) {
      _player.player.onBeforePlay = _darwinIntegration.ensureAudioSessionActive;
    }
    _linuxIntegration = Platform.isLinux ? LinuxIntegrationService(this) : null;
    _desktopTrayIntegration =
        !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)
        ? DesktopTrayService(
            audioService: this,
            settingsService: settingsService,
          )
        : null;
    _player.addListener(_handlePlayerChanges);
    _player.playlist.addListener(_handlePlaylistChanges);
    _player.equalizer.addListener(notifyListeners);
    unawaited(
      _ensureArtworkPalettesLoaded().then((_) {
        _refreshCurrentThemeColorsIfLoaded();
      }),
    );
    _trackEndedSubscription = _player.onTrackEnded.listen((endedPath) {
      _lastActionNext = true;
      if (_sleepTimerWaitingForTrackEnd &&
          (endedPath == _sleepTimerWaitingTrackPath ||
              currentMusic?.path == _sleepTimerWaitingTrackPath)) {
        _sleepTimerWaitingForTrackEnd = false;
        _sleepTimerWaitingTrackPath = null;
        _sleepTimerStopAfterCurrentSong = false;
        _sleepTimerDuration = null;
        unawaited(_stopPlaybackForSleepTimer());
        notifyListeners();
        return;
      }
      final vinyl = _vinyl;
      if (vinyl != null) {
        vinyl._ended(endedPath);
        return;
      }
      if (_playbackMode == AppPlaybackMode.autoQueueLoop && !_player.playlist.hasNext) {
        unawaited(_handleQueueFinished(reason: PlaybackReason.autoNext));
      }
    });
    _settingsListener = () {
      if (_disposed) return;
      final fadeEnabled = settingsService.enableFadeEffect;
      final currentFade = _player.player.fadeSettings;
      if (currentFade.fadeOnSwitch != fadeEnabled ||
          currentFade.fadeOnPauseResume != fadeEnabled) {
        _player.player.setFadeSettings(
          FadeSettings(
            fadeOnSwitch: fadeEnabled,
            fadeOnPauseResume: fadeEnabled,
            mode: FadeMode.crossfade,
          ),
        );
      }

      final currentBandCount = settingsService.equalizerBandCount;
      if (_player.equalizerConfig.bandCount != currentBandCount) {
        _player.setEqualizerBandCount(currentBandCount);
        notifyListeners();
      }

      final currentWaveformChunks = settingsService.waveformChunks;
      if (_lastWaveformChunks != currentWaveformChunks) {
        _lastWaveformChunks = currentWaveformChunks;
        unawaited(_handleWaveformChunkChange());
        return;
      }

      final desktopLyricsEnabled = !kIsWeb &&
          (Platform.isWindows || Platform.isLinux || Platform.isMacOS) &&
          settingsService.enableDesktopLyrics;
      if (_lastDesktopLyricsEnabled != desktopLyricsEnabled) {
         _lastDesktopLyricsEnabled = desktopLyricsEnabled;
         _syncBackgroundThrottle();
         if (desktopLyricsEnabled) {
          ensureLyricsLoadedForCurrentSong();
        }
      }

      final isProUnlocked = ref.read(isProUnlockedProvider);
      _isProUnlocked = isProUnlocked;
      final currentVisualizerEnabled =
          isProUnlocked && settingsService.isVisualizerEnabled;
      if (_userVisualizerEnabled != currentVisualizerEnabled) {
        _userVisualizerEnabled = currentVisualizerEnabled;
        _updateEffectiveVisualizerState();
      }

      final currentWaveformEnabled = settingsService.isWaveformProgressBarEnabled;
      final currentSampleStride = settingsService.sampleStride;
      if (_lastWaveformEnabled != currentWaveformEnabled ||
          _lastSampleStride != currentSampleStride) {
        _lastWaveformEnabled = currentWaveformEnabled;
        _lastSampleStride = currentSampleStride;
        unawaited(_refreshCurrentWaveform());
      }
      unawaited(_applyLoudnessNormalizationForPath(currentMusic?.path));
    };
    settingsService.addListener(_settingsListener);
    final loudnessBackfillNotifier = ref.read(loudnessBackfillProvider.notifier);
    loudnessBackfillNotifier.setOnSongUpdatedCallback((path) {
      if (_disposed) return;
      if (currentMusic?.path == path) {
        unawaited(_applyLoudnessNormalizationForPath(path));
      }
    });
    ref.onDispose(() {
      loudnessBackfillNotifier.setOnSongUpdatedCallback(null);
    });
    ref.onDispose(_dispose);
    void startPlayerInit() {
      if (_disposed) return;
      unawaited(
        _player.initialize().then((_) async {
        if (_disposed) return;
        final bandCount = settingsService.equalizerBandCount;
        final isProUnlocked = ref.read(isProUnlockedProvider);
        final savedEnabled = isProUnlocked && settingsService.equalizerEnabled;
        final savedGains = settingsService.equalizerGains;
        final savedPreamp = settingsService.equalizerPreamp;
        final savedBassBoost = settingsService.equalizerBassBoost;

        final gainsList = Float32List(EqualizerController.maxEqualizerBands);
        for (
          int i = 0;
          i < savedGains.length && i < EqualizerController.maxEqualizerBands;
          i++
        ) {
          gainsList[i] = savedGains[i];
        }

        await _player.setEqualizerConfig(
          EqualizerConfig(
            enabled: savedEnabled,
            bandCount: bandCount,
            preampDb: savedPreamp,
            bassBoostDb: savedBassBoost,
            bassBoostFrequencyHz: EqualizerController.bassBoostFrequencyHz,
            bassBoostQ: EqualizerController.bassBoostQ,
            bandGainsDb: gainsList,
          ),
        );
        await _player.setReverbConfig(
          settingsService.spatialAudioMode.toReverbConfig(
            isProUnlocked: isProUnlocked,
          ),
        );
        await _restorePlaybackSession();
        if (_disposed) return;

        final targetVolume = _isMuted ? 0.0 : _volume;
        await setVolume(targetVolume, showVolumeHud: false);
        _initialVolumeApplied = true;

        if (Platform.isWindows) {
          final isExclusive =
              settingsService.windowsAudioOutputMode == 'wasapi_exclusive';
          final devId = settingsService.windowsAudioDeviceId.trim().isEmpty
              ? null
              : settingsService.windowsAudioDeviceId.trim();
          await _player
              .setAudioOutputMode(
                mode: isExclusive
                    ? AudioOutputMode.wasapiExclusive
                    : AudioOutputMode.shared,
                deviceId: devId,
                releaseOnPause: settingsService.wasapiReleaseOnPause,
                bitPerfect: settingsService.wasapiBitPerfect,
              )
              .catchError((e) {
                debugPrint(
                  '[AudioService] Initial setAudioOutputMode failed: $e',
                );
              });
        }

        _updateEffectiveVisualizerState();
        _visualizerOptions.loadOptions().then((_) => notifyListeners());
        if (_disposed) return;
        _initializeMiniPlayerFftStream();
      }).catchError((Object error, StackTrace stackTrace) {
        // 初始化后续步骤（均衡器回填、会话恢复、音量）失败不能变成未处理的
        // 异步异常：音频内核没起来（真机加载失败 / 纯 widget 测试没有 RustLib）
        // 时它会一路冒到 framework 顶层，连带把宿主页面的测试判失败。
        AppLog.log(
          '[AudioService] 初始化后续步骤失败: $error',
          mirrorToConsole: true,
        );
      }),
      );
    }

    if (Platform.isWindows) {
      // RustLib.init() 会同步 LoadLibrary 加载 audio_core.dll 及 FFmpeg 依赖库，
      // 冷启动时可达 2~3 秒；等主窗口真正 show() 并完成一帧呈现后再执行。
      unawaited(
        StartupGate.whenWindowShown().then((_) {
          startPlayerInit();
        }),
      );
    } else {
      startPlayerInit();
    }
    return snapshot;
  }

  void notifyListeners() {
    if (_disposed) return;
    final phase = WidgetsBinding.instance.schedulerPhase;
    void update() {
      if (_disposed) return;
      state = snapshot;
      _vinyl?._sync();
      _desktopTrayIntegration?.updateMenu();
    }

    if (phase == SchedulerPhase.persistentCallbacks) {
      debugPrint('[AudioService] notifyListeners queued in persistentCallbacks phase!');
      WidgetsBinding.instance.addPostFrameCallback((_) => update());
    } else {
      update();
    }
  }

  final List<void Function(Duration position)> _positionListeners = [];

  void addPositionListener(void Function(Duration position) listener) {
    if (!_positionListeners.contains(listener)) {
      _positionListeners.add(listener);
    }
  }

  void removePositionListener(void Function(Duration position) listener) {
    _positionListeners.remove(listener);
  }

  Future<void> _restorePlaybackSession() async {
    if (_restoringPlaybackSession) return;
    _restoringPlaybackSession = true;
    final restoreSw = Stopwatch()..start();
    AppLog.log('[RestorePlaybackSession] START restorePlaybackSession', mirrorToConsole: true);
    try {
      if (Platform.isIOS || Platform.isMacOS) {
        final scannerSw = Stopwatch()..start();
        AppLog.log('[RestorePlaybackSession] waiting for scannerService.scopedAccessReady...', mirrorToConsole: true);
        try {
          await ref.read(scannerServiceProvider).scopedAccessReady.timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              AppLog.log(
                '[RestorePlaybackSession] scanner scopedAccessReady TIMED OUT after ${scannerSw.elapsedMilliseconds}ms',
                mirrorToConsole: true,
              );
            },
          );
          AppLog.log(
            '[RestorePlaybackSession] scanner scopedAccessReady finished in ${scannerSw.elapsedMilliseconds}ms',
            mirrorToConsole: true,
          );
        } catch (e) {
          AppLog.log(
            '[RestorePlaybackSession] scanner scopedAccessReady error after ${scannerSw.elapsedMilliseconds}ms: $e',
            mirrorToConsole: true,
          );
        }
      }
      if (_queue.isNotEmpty || _currentSource != null) {
        AppLog.log(
          '[RestorePlaybackSession] queue is already occupied, skipping restorePlaybackSession',
          mirrorToConsole: true,
        );
        _pendingInitialMusic = null;
        _clearRestorePositionHold();
        _playbackSessionReady = true;
        return;
      }
      final session = await _sessionManager.loadFromPrefs(
        settingsService.prefs,
      );
      if (session == null) {
        AppLog.log('[RestorePlaybackSession] no saved session found', mirrorToConsole: true);
        _pendingInitialMusic = null;
        _clearRestorePositionHold();
        _position = Duration.zero;
        _duration = Duration.zero;
        await _sessionManager.clearFromPrefs(settingsService.prefs);
        _playbackSessionReady = true;
        notifyListeners();
        return;
      }

      final restoredIndex =
          await PlaybackSessionManager.resolveRestoredQueueIndex(session);
      final currentSongInSession = (restoredIndex >= 0 && restoredIndex < session.queue.length)
          ? session.queue[restoredIndex]
          : null;
      AppLog.log(
        '[RestorePlaybackSession] session loaded at ${restoreSw.elapsedMilliseconds}ms: '
        'queueLen=${session.queue.length}, currentIndex=${session.currentIndex}, '
        'restoredIndex=$restoredIndex, targetSong="${currentSongInSession?.title}", '
        'hasWaveformBlobInSession=${currentSongInSession?.waveformBlob != null}',
        mirrorToConsole: true,
      );

      _stopPlaybackSessionAutoSaveTimer();
      await _player.playlist.resetPlaybackState();

      _playbackMode = session.playbackMode;
      _currentSource = session.source;
      _player.playlist.setMode(_playbackMode.toCoreMode());

      if (restoredIndex >= 0 && restoredIndex < session.queue.length) {
        final pendingMusic = _pendingInitialMusic;
        final sessionSong = session.queue[restoredIndex];
        final currentSong =
            (pendingMusic != null &&
                pendingMusic.path == sessionSong.path &&
                sessionSong.waveformBlob == null &&
                pendingMusic.waveformBlob != null)
            ? sessionSong.copyWith(waveformBlob: pendingMusic.waveformBlob)
            : sessionSong;
        final songDurationMs = (currentSong.durationMillis ?? 0) > 0
            ? currentSong.durationMillis!
            : session.durationMs;
        final safePreMaxMs = songDurationMs > 0
            ? songDurationMs
            : (session.positionMs < 0 ? 0 : session.positionMs);
        final initialRestorePosition = Duration(
          milliseconds: session.positionMs.clamp(0, safePreMaxMs).toInt(),
        );

        if (initialRestorePosition > Duration.zero) {
          _holdRestorePosition(
            initialRestorePosition,
            trackId: currentSong.path,
            withTimeout: false,
          );
        } else {
          _clearRestorePositionHold();
        }
        _position = initialRestorePosition;
        _duration = songDurationMs > 0
            ? Duration(milliseconds: songDurationMs)
            : Duration.zero;
        _isPlaying = false;
        _lastActionNext = null;
        _isTransitioning = false;
        _resetPlaybackTrackingForSong(currentSong);

        // 原子写入：队列替换与选中 restoredIndex 必须一步完成。
        // 不能拆成 addTracksToPlaylist + setActivePlaylist 两步——前者在
        // 当前曲目为空时会先把 _currentIndex 置 0 并 notifyListeners，
        // 播放页背景会先闪队列第一首的封面，再被第二步纠正回来。
        final tracks = List<AudioTrack>.generate(
          session.queue.length,
          (i) => _audioTrackForSong(
            i == restoredIndex ? currentSong : session.queue[i],
          ),
          growable: false,
        );
        try {
          await _player.playlist.replaceActiveTracksAndSelect(
            _player.playlist.queuePlaylistId,
            tracks,
            startIndex: restoredIndex,
            reason: PlaybackReason.playlistChanged,
          );
        } catch (e) {
          AppLog.log(
            '[RestorePlaybackSession] replaceActiveTracksAndSelect failed: $e',
            mirrorToConsole: true,
          );
          await _player.playlist.ensureQueuePlaylist();
          await _player.playlist.addTracksToPlaylist(
            _player.playlist.queuePlaylistId,
            tracks,
            reconcile: false,
          );
          await _player.playlist.setActivePlaylist(
            _player.playlist.queuePlaylistId,
            startIndex: restoredIndex,
            autoPlay: false,
          );
        }
        _restoreTargetTrackId =
            _player.playlist.currentTrack?.id ??
            _player.playlist.currentTrack?.uri ??
            currentSong.path;
        _pendingInitialMusic = null;

        final maxPositionMs = _duration.inMilliseconds > 0
            ? _duration.inMilliseconds
            : songDurationMs;
        final safeMaxMs = maxPositionMs > 0
            ? maxPositionMs
            : (session.positionMs < 0 ? 0 : session.positionMs);
        final restorePosition = Duration(
          milliseconds: session.positionMs.clamp(0, safeMaxMs).toInt(),
        );
        if (restorePosition > Duration.zero &&
            _player.player.currentState != PlayerState.error) {
          _holdRestorePosition(
            restorePosition,
            trackId: _restoreTargetTrackId,
          );
          _position = restorePosition;
          try {
            await seek(restorePosition);
          } catch (e) {
            debugPrint('AudioService: failed to seek during restore: $e');
          }
        } else {
          _clearRestorePositionHold();
        }
        _position = restorePosition;
        _isPlaying = false;

        await _restoreCurrentThemeColors();
        AppLog.log(
          '[RestorePlaybackSession] triggering _refreshCurrentWaveform at ${restoreSw.elapsedMilliseconds}ms...',
          mirrorToConsole: true,
        );
        await _refreshCurrentWaveform();

        final duration = _duration > Duration.zero
            ? _duration
            : Duration(milliseconds: currentSong.durationMillis ?? 0);
        unawaited(
          _sessionManager.saveHeadToPrefs(
            settingsService.prefs,
            song: currentMusic ?? currentSong,
            currentIndex: restoredIndex,
            positionMs: _position.inMilliseconds,
            durationMs: duration.inMilliseconds,
            playbackMode: _playbackMode,
          ),
        );
        _windowsIntegration?.updateMetadata(currentSong);
        _androidIntegration?.updateMetadata(currentSong);
        _darwinIntegration?.updateMetadata(currentSong);
        _linuxIntegration?.updateMetadata(currentSong);
        _windowsIntegration?.updatePlaybackStatus(_isPlaying);
        _androidIntegration?.updatePlaybackStatus(_isPlaying);
        _darwinIntegration?.updatePlaybackStatus(_isPlaying);
        _linuxIntegration?.updatePlaybackStatus(_isPlaying);
        _windowsIntegration?.updateTimeline(_position, duration);
        _androidIntegration?.updateTimeline(_position, duration);
        _darwinIntegration?.updateTimeline(_position, duration);
        _linuxIntegration?.updateTimeline(_position, duration);
        unawaited(_updateCurrentMetadata(currentSong));
        unawaited(_applyLoudnessNormalizationForPath(currentSong.path));
      } else {
        await _player.playlist.clear();
        _pendingInitialMusic = null;
        _clearRestorePositionHold();
        _position = Duration.zero;
        _duration = Duration.zero;
        _isPlaying = false;
        _isMuted = false;
        _lastActionNext = null;
        _isTransitioning = false;
        _resetPlaybackTrackingForSong(null);
        await _sessionManager.clearFromPrefs(settingsService.prefs);
      }

      await _restoreRandomPlaybackSession(session.randomPlayback);

      _playbackSessionReady = true;
      _updatePlaybackSessionAutoSaveTimer();
      notifyListeners();
    } catch (e) {
      debugPrint('AudioService: failed to restore playback session: $e');
      _clearRestorePositionHold();
      _playbackSessionReady = true;
    } finally {
      _pendingInitialMusic = null;
      _restoringPlaybackSession = false;
    }
  }

  Future<void> _restoreRandomPlaybackSession(RandomPlaybackData random) async {
    if (!random.enabled) {
      _player.playlist.setRandomPolicy(null);
      return;
    }

    _applyRandomPolicy(globalSongs: queue);

    _player.playlist.restoreRandomPlaybackState(
      policy: _player.playlist.randomPolicy,
      history: random.history,
      historyCursor: random.historyCursor,
      deck: random.deck,
      deckCursor: random.deckCursor,
      deckSignature: random.deckSignature,
      stashedNextTrackId: random.stashedNextTrackId,
      stashedForTrackId: random.stashedForTrackId,
    );
  }

  Future<void> _restoreCurrentThemeColors() async {
    final song = currentMusic;
    if (song == null) {
      _dynamicStartColor = null;
      _dynamicEndColor = null;
      _updateThemeColorsMap(const {});
      notifyListeners();
      return;
    }

    final themeColorsBlob = song.themeColorsBlob;
    if (themeColorsBlob != null && themeColorsBlob.isNotEmpty) {
      _applyThemeColors(ThemeColorHelper.blobToColors(themeColorsBlob));
      notifyListeners();
      return;
    }

    await _updatePalette();
  }

  bool get isAppBackgrounded => _isAppBackgrounded;

  void _updatePlaybackSessionAutoSaveTimer() {
    if (!_playbackSessionReady || _disposed) return;

    // 这里只问「队列空不空」，不能走 `_queue` —— 那个 getter 会把整个播放
    // 队列 map 成新的 MusicFile 列表并分配一次，队列几千首时每次都是 O(n)。
    // 本方法由 [_handlePlayerChanges] 高频调用，profile 上这一行独占 11% 的
    // UI isolate 时间。`items` 本身就是 List，判空是 O(1)。
    final shouldRun = _player.playlist.items.isNotEmpty && _isPlaying;
    if (shouldRun) {
      final interval = _isAppBackgrounded
          ? _backgroundHeadSaveInterval
          : _foregroundHeadSaveInterval;
      _sessionManager.ensureAutoSaveTimer(
        () => unawaited(_persistPlaybackHead()),
        interval: interval,
      );
    } else {
      _sessionManager.stopAutoSaveTimer();
    }
  }

  void _stopPlaybackSessionAutoSaveTimer() {
    _sessionManager.stopAutoSaveTimer();
  }

  Future<void> persistPlaybackSessionNow() async {
    await _persistPlaybackHead();
    if (_sessionFileDirty) {
      await _persistPlaybackSession();
    }
    await _sessionManager.flushPendingWrites();
  }

  Future<void> _persistPlaybackHead({bool allowWhenDisposed = false}) async {
    if ((_disposed && !allowWhenDisposed) ||
        _restoringPlaybackSession ||
        !_playbackSessionReady) {
      return;
    }

    final items = _player.playlist.items;
    final idx = _currentIndex;
    if (items.isEmpty || idx < 0 || idx >= items.length) {
      return;
    }

    final song = currentMusic;
    if (song == null) return;

    final effectiveDurMs = _duration.inMilliseconds > 0
        ? _duration.inMilliseconds
        : (song.durationMillis ?? 0);
    await _sessionManager.saveHeadToPrefs(
      settingsService.prefs,
      song: song,
      currentIndex: idx,
      positionMs: _position.inMilliseconds,
      durationMs: effectiveDurMs,
      playbackMode: _playbackMode,
    );
  }

  Future<void> _persistPlaybackSession({bool allowWhenDisposed = false}) async {
    if ((_disposed && !allowWhenDisposed) ||
        _restoringPlaybackSession ||
        !_playbackSessionReady) {
      return;
    }

    final prefs = settingsService.prefs;
    final items = _player.playlist.items;
    final idx = _currentIndex;
    if (items.isEmpty || idx < 0 || idx >= items.length) {
      _sessionFileDirty = false;
      await _sessionManager.clearFromPrefs(prefs);
      return;
    }

    final snapshotQueue = queue;
    if (snapshotQueue.isEmpty || idx >= snapshotQueue.length) {
      _sessionFileDirty = false;
      await _sessionManager.clearFromPrefs(prefs);
      return;
    }

    _sessionFileDirty = false;
    final data = PlaybackSessionData(
      queue: snapshotQueue,
      currentIndex: idx,
      positionMs: _position.inMilliseconds,
      durationMs: _duration.inMilliseconds,
      playbackMode: _playbackMode,
      randomPlayback: _captureRandomPlaybackSession(),
      source: _currentSource,
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );

    await _sessionManager.saveToPrefs(prefs, data);
    _updatePlaybackSessionAutoSaveTimer();
  }

  RandomPlaybackData _captureRandomPlaybackSession() {
    return RandomPlaybackData(
      enabled: isRandomMode,
      history: _player.playlist.randomHistory.toList(),
      historyCursor: _player.playlist.historyCursor,
      deck: List<String>.unmodifiable(_player.playlist.currentDeck),
      deckCursor: _player.playlist.deckCursor,
      deckSignature: _player.playlist.deckSignature,
      stashedNextTrackId: _player.playlist.stashedNextTrackId,
      stashedForTrackId: _player.playlist.stashedForTrackId,
    );
  }

  LyricsControllerDependencies get lyricsControllerDependencies {
    return LyricsControllerDependencies(
      db: _db,
      currentMusic: () => currentMusic,
      queue: () => _queue,
      currentIndex: () => _currentIndex,
      playerDuration: () => _duration,
      isLyricsActive: () => isLyricsNeeded,
      cacheSongDuration: _cacheSongDuration,
      updateSongInPlaylist: _updateSongInPlaylist,
    );
  }

  void _updateSongInPlaylist(MusicFile song) {
    for (final track in _player.playlist.items) {
      if (track.id == song.path || track.uri == song.path) {
        _player.playlist.replaceTrack(_queueTrackForSong(song));
      }
    }
  }

  LyricsController get _lyricsController {
    return ref.read(lyricsControllerProvider.notifier);
  }

  LyricsControllerState get _lyricsState {
    return ref.read(lyricsControllerProvider);
  }

  void _initializeMiniPlayerFftStream() {
    // 创建独立的 FFT 输出流，专用于迷你播放器
    _miniPlayerFftStream = _player.visualizer.createOutput(
      const VisualizerOutputConfig(
        id: 'mini_player',
        label: 'Mini Player',
        options: VisualizerOptimizationOptions(
          smoothingCoefficient: 0.2,
          gravityCoefficient: 3,
          logarithmicScale: 5.0,
          normalizationFloorDb: -75,
          aggregationMode: FftAggregationMode.peak,
          frequencyGroups: 128,
          targetFrameRate: 60,
          groupContrastExponent: 0.5,
          // skipHighFrequencyGroups: 10,
          // overallMultiplier: 1.2
        ),
      ),
    );
  }

  /// 独立的 FFT 流，用于迷你播放器
  Stream<FftFrame>? get miniPlayerFftStream => _miniPlayerFftStream?.fftStream;

  VisualizerOptionsService get visualizerOptions => _visualizerOptions;

  Future<void> saveVisualizerOptions() async {
    await _visualizerOptions.saveOptions();
  }

  void applyVisualizerSettings({required Orientation orientation}) {
    _visualizerOptions.applySettings(orientation: orientation);
    notifyListeners();
  }

  void setScannerService(ScannerService? scanner) {
    _scannerService = scanner;
  }

  void setPlaylistService(PlaylistService? playlistService) {
    _playlistService = playlistService;
  }

  /// 只更新内存队列上的「缺失」标记，**不碰数据库**。
  ///
  /// 播放前的存在性探测在 Apple 平台并不可靠：security scope 被系统回收后，
  /// 原生仍缓存着「已授权」，探测会误报文件不存在。若在这里顺手删库，
  /// 一次失权就会把歌从曲库里抹掉（表现就是「某些列表的歌没了、也播不了」）。
  /// 真正的清理只由扫描器负责（`ScannerMetadataStore.purgeMissingSongPaths`），
  /// 它是在完整遍历目录、确认文件确实不在之后才动作。
  void setSongMissingStateByPath(String path, bool isMissing) {
    var changed = false;
    for (final track in _player.playlist.items) {
      if (track.id == path) {
        final song = _musicFileForTrack(track);
        if (song != null && song.isMissing != isMissing) {
          final updated = song.copyWith(isMissing: isMissing);
          _player.playlist.replaceTrack(_queueTrackForSong(updated));
          changed = true;
        }
      }
    }

    if (changed) {
      if (isMissing &&
          currentMusic?.path == path &&
          !_isTransitioning &&
          _player.playlist.items.isNotEmpty) {
        unawaited(_skipMissingCurrentTrack());
      } else {
        notifyListeners();
      }
    }
  }

  void setMissingSongNoticeHandler(
    void Function({required bool skipped})? handler,
  ) {
    _missingSongNoticeHandler = handler;
  }

  void setCorruptedSongNoticeHandler(
    void Function({required bool skipped})? handler,
  ) {
    _corruptedSongNoticeHandler = handler;
  }

  void setRemotePlaybackErrorHandler(void Function(String message)? handler) {
    _remotePlaybackErrorHandler = handler;
  }

  void _showMissingSongNotice({required bool skipped}) {
    _missingSongNoticeHandler?.call(skipped: skipped);
  }

  void _showCorruptedSongNotice({required bool skipped}) {
    _corruptedSongNoticeHandler?.call(skipped: skipped);
  }

  void _showRemotePlaybackError(String message) {
    _remotePlaybackErrorHandler?.call(message);
  }

  /// 为外部拖入 / 传入的路径登记常驻授权（Apple 平台）。
  ///
  /// 只写 bookmark，不占播放持有者：真正的 begin 留到引擎加载该曲目时再做。
  /// 拖拽这类入口原本没有登记动作，重启后就失去访问权限，只能靠「恰好播一次」
  /// 顺带补上，这里显式补掉。
  Future<void> registerPersistentAccessForPaths(
    Iterable<String> paths,
  ) async {
    for (final path in paths) {
      if (path.isEmpty || RemoteMediaResolver.isRemoteUri(path)) continue;
      await ScopedFileAccess.registerPersistentGrant(path);
    }
    // 拖入的可能是目录，也可能只是文件；授权状态变了就清一次目录封面负缓存。
    MetadataHelper.invalidateDirectoryCoverCache();
  }

  Future<bool> _songExists(String path) async {
    final exists = await PlaybackSessionManager.songExists(path);
    // 之前被失权误判成「缺失」的曲目，这里探测到文件其实在，就顺手把标记复位，
    // 否则它的元数据刷新与队列预热会被 isMissing 一直挡掉。
    if (exists) {
      setSongMissingStateByPath(path, false);
    }
    return exists;
  }

  Future<void> _skipMissingCurrentTrack() async {
    if (_isTransitioning || _player.playlist.items.isEmpty) return;

    _isTransitioning = true;
    try {
      final success = await _player.playlist.playNext(
        reason: PlaybackReason.autoNext,
        fadeSetting: _player.player.fadeSettings,
      );
      if (success) {
        final song = currentMusic;
        if (song != null) {
          _resetPlaybackTrackingForSong(song);
          await _syncCurrentPlaybackSong(song);
          _startQueueBackgroundProcessing(priorityPath: song.path);
        }
      } else {
        await _player.player.pause(bypassGuard: true);
        await _player.clearPlayback();
        _isPlaying = false;
        _duration = Duration.zero;
        _position = Duration.zero;
      }
      _showMissingSongNotice(skipped: true);
    } finally {
      _isTransitioning = false;
      notifyListeners();
    }
  }

  MusicFile _songFromMetadata(
    MusicFile song,
    SongMetadata metadata, {
    Uint8List? artworkBytes,
  }) {
    return song.copyWith(
      title: metadata.title,
      artist: metadata.artist,
      albumArtist: metadata.albumArtist,
      album: metadata.album,
      trackNumber: metadata.trackNumber,
      thumbnailPath: metadata.thumbnailPath,
      artworkPath: metadata.artworkPath,
      artworkWidth: metadata.artworkWidth,
      artworkHeight: metadata.artworkHeight,
      themeColorsBlob: metadata.themeColorsBlob,
      waveformBlob: metadata.waveformBlob,
      artworkBytes: artworkBytes != null
          ? (artworkBytes.isEmpty ? null : artworkBytes)
          : song.artworkBytes,
      lastModifiedTime: metadata.lastModifiedTime,
      lyrics: song.lyrics,
    );
  }

  void _replaceQueueSongsByPath(
    String path,
    MusicFile updatedSong, {
    bool preserveExistingBlobs = true,
    bool clearArtwork = false,
  }) {
    for (final track in _player.playlist.items) {
      if (track.id == path) {
        _player.playlist.replaceTrack(
          _queueTrackForSong(
            mergeQueueSongUpdate(
              updatedSong,
              _musicFileForTrack(track),
              preserveExistingBlobs: preserveExistingBlobs,
              clearArtwork: clearArtwork,
            ),
          ),
        );
      }
    }
  }

  /// 把一次曲目元数据更新合并进队列项。
  ///
  /// 抽成静态纯函数是为了能单测——`AudioService` 依赖 Rust 内核与播放器实例，
  /// 测试里起不来。两条容易踩的规则都集中在这里：
  /// - 「新值为 null 就沿用旧值」是默认合并规则，这样局部元数据更新不会把
  ///   歌词 / 波形顶掉；
  /// - 但**封面被清除**时（[clearArtwork]）不能走这条规则：旧字节会被整份
  ///   搬回队列，播放页背景与轮播就会一直显示那张已经删掉的封面。清除时连
  ///   主题色一起丢——它是封面的衍生数据，留着就是旧封面的颜色。
  static MusicFile mergeQueueSongUpdate(
    MusicFile updatedSong,
    MusicFile? existingSong, {
    bool preserveExistingBlobs = true,
    bool clearArtwork = false,
  }) {
    return updatedSong.copyWith(
      lyrics: updatedSong.lyrics ?? existingSong?.lyrics,
      waveformBlob: preserveExistingBlobs
          ? (updatedSong.waveformBlob ?? existingSong?.waveformBlob)
          : updatedSong.waveformBlob,
      themeColorsBlob: clearArtwork
          ? null
          : (preserveExistingBlobs
                ? (updatedSong.themeColorsBlob ??
                      existingSong?.themeColorsBlob)
                : updatedSong.themeColorsBlob),
      artworkBytes: clearArtwork
          ? null
          : (preserveExistingBlobs
                ? (updatedSong.artworkBytes ?? existingSong?.artworkBytes)
                : updatedSong.artworkBytes),
    );
  }

  bool _hasMeaningfulTrackText(String? value) {
    final text = value?.trim();
    if (text == null || text.isEmpty) {
      return false;
    }

    final lower = text.toLowerCase();
    return lower != 'unknown' &&
        lower != 'unknown artist' &&
        lower != 'unknown album';
  }

  bool _needsPlaybackMetadataRefresh(MusicFile song) {
    return !_hasMeaningfulTrackText(song.title) ||
        !_hasMeaningfulTrackText(song.artist) ||
        !_hasMeaningfulTrackText(song.album) ||
        song.durationMillis == null ||
        song.durationMillis! <= 0;
  }

  Future<MusicFile> _resolveMetadataForPlayback(MusicFile song) async {
    if (song.isMissing || song.path.isEmpty) {
      return song;
    }

    final isRemote = RemoteMediaResolver.isRemoteUri(song.path);
    if (isRemote) {
      final dbMeta = await _db.getSongMetadata(song.path);
      if (dbMeta != null) {
        final updatedSong = song.copyWith(
          title: (dbMeta.title.trim().isNotEmpty) ? dbMeta.title : song.title,
          artist:
              (dbMeta.artist.trim().isNotEmpty &&
                  dbMeta.artist != 'Unknown Artist')
              ? dbMeta.artist
              : song.artist,
          album:
              (dbMeta.album.trim().isNotEmpty &&
                  dbMeta.album != 'Unknown Album')
              ? dbMeta.album
              : song.album,
          trackNumber: dbMeta.trackNumber ?? song.trackNumber,
          durationMillis: dbMeta.duration ?? song.durationMillis,
          artworkPath: dbMeta.artworkPath ?? song.artworkPath,
          thumbnailPath: dbMeta.thumbnailPath ?? song.thumbnailPath,
          artworkWidth: dbMeta.artworkWidth ?? song.artworkWidth,
          artworkHeight: dbMeta.artworkHeight ?? song.artworkHeight,
          themeColorsBlob: dbMeta.themeColorsBlob ?? song.themeColorsBlob,
          waveformBlob: dbMeta.waveformBlob ?? song.waveformBlob,
        );
        _replaceQueueSongsByPath(song.path, updatedSong);
        return updatedSong;
      }
      return song;
    }

    if (!await ScopedFileAccess.fileExists(song.path)) {
      return song;
    }

    if (!_needsPlaybackMetadataRefresh(song)) {
      return song;
    }

    final result = await MetadataHelper.loadMetadataForPlayback(
      song.path,
      generateThumbnail: song.thumbnailPath == null,
      forceRefresh: true,
    );
    if (result == null) {
      return song;
    }

    final metadata = result.$1;
    final artworkBytes = result.$2;
    final updatedSong = _songFromMetadata(
      song,
      metadata,
      artworkBytes: artworkBytes,
    );

    _replaceQueueSongsByPath(song.path, updatedSong);
    // 目录树只写路径类字段，不写封面字节。
    // ScannerService 的 folder.files 会随目录树常驻整个会话（重扫才重建），
    // 若把 artworkBytes 写进去，每首在会话里播过一次的歌都会留下一整张封面
    // （100KB~1MB，且不走 ImageCache），无标签曲库很容易累积到几十上百 MB。
    // 播放链路需要的字节已经在 updatedSong 里（currentMusic / 队列），
    // 列表行只需 thumbnailPath；这里生成的缩略图已随 metadata 一并写回。
    _scannerService?.updateMetadataForPath(metadata);
    return updatedSong;
  }

  /// 切歌后放掉上一首留在队列里的二进制列（封面原图 + 波形）。
  ///
  /// 队列项是会话级常驻，不主动清就会一路累积。只在真正换曲目时扫一遍，
  /// 正常情况下每轮只有一两首过期，代价可以忽略。
  ///
  /// 「保留谁」只由 `playlist.currentTrack` 决定，不吃调用方传进来的路径：
  /// `_syncCurrentPlaybackSong` 有多个调用点，不能保证入参与当前曲一致，
  /// 传错就会清掉正在播的那首。
  void _releaseStaleQueueBlobs() {
    final keepPath = _player.playlist.currentTrack?.uri;
    // 没有当前曲时不清：那不是「切歌」，是队列被清空/还没起播。
    if (keepPath == null || keepPath.isEmpty) return;
    // 先收集再替换：replaceTrack 会原地改写 _activePlaylistTracks，
    // 边迭代边替换会读到刚被换进去的新对象。
    final stale = <MusicFile>[];
    for (final track in _player.playlist.items) {
      if (!shouldStripQueueBinaryBlobs(
        songPath: track.id,
        keepPath: keepPath,
      )) {
        continue;
      }
      final song = _musicFileForTrack(track);
      if (song == null) continue;
      if (song.artworkBytes == null && song.waveformBlob == null) continue;
      stale.add(song);
    }
    if (stale.isEmpty) return;
    for (final song in stale) {
      _player.playlist.replaceTrack(_queueTrackForSong(song));
    }
  }

  Future<void> _syncCurrentPlaybackSong(MusicFile song) async {
    _logPlaybackTrace(
      '_syncCurrentPlaybackSong start -> ${_debugSongLabel(song)} '
      'currentBefore=${_debugSongLabel(currentMusic)}',
    );
    if (_trackedPlaybackSongPath != song.path) {
      _releaseStaleQueueBlobs();
      _resetPlaybackTrackingForSong(song);
      _position = Duration.zero;
      _lyricsController.clearState(preserveTaskState: true);
    }
    if (_playbackSessionReady && !_restoringPlaybackSession && !_disposed) {
      unawaited(_persistPlaybackHead());
      if (isRandomMode) {
        _sessionFileDirty = true;
        unawaited(_persistPlaybackSession());
      }
    }
    await _updateCurrentMetadata(song);
    await _refreshCurrentWaveform();
    unawaited(_applyLoudnessNormalizationForPath(song.path));
    _logPlaybackTrace(
      '_syncCurrentPlaybackSong end -> current=${_debugSongLabel(currentMusic)} '
      'queueIndex=$_currentIndex',
    );
  }

  Future<void> _applyLoudnessNormalizationForPath(String? path) async {
    if (_disposed) return;
    final enabled = settingsService.loudnessNormalizationEnabled;
    if (!enabled || path == null || path.isEmpty) {
      await _player.setNormalizationGain(0.0);
      return;
    }

    final mode = LoudnessNormalizationMode.fromStorage(
      settingsService.loudnessNormalizationMode,
    );
    final metadata = await _db.getSongMetadata(path);
    if (_disposed || currentMusic?.path != path) return;

    final gainDb = computeNormalizationGainDb(
      enabled: enabled,
      mode: mode == LoudnessNormalizationMode.off
          ? LoudnessNormalizationMode.track
          : mode,
      targetLufs: settingsService.loudnessTargetLufs,
      clippingProtection: settingsService.loudnessClippingProtection,
      fallbackGainDb: settingsService.loudnessFallbackGainDb,
      trackLufs: metadata?.trackLufs,
      trackPeak: metadata?.trackPeak,
      albumLufs: metadata?.albumLufs,
      albumPeak: metadata?.albumPeak,
    );
    await _player.setNormalizationGain(gainDb);
  }

  void _resetPlaybackTrackingForSong(MusicFile? song) {
    _trackedPlaybackSongPath = song?.path;
    _hasLoggedCurrentPlayback = false;
    _lastPlaybackObservedPosition = Duration.zero;
    if (!_restoringPlaybackSession) {
      final isSameRestoreTrack =
          song != null &&
          _restoreTargetTrackId != null &&
          song.path == _restoreTargetTrackId;
      if (!isSameRestoreTrack) {
        _clearRestorePositionHold();
      }
    }
  }

  void _updatePlaybackTrackingForCurrentSong() {
    if (_isTransitioning) {
      return;
    }

    final song = currentMusic;
    if (song == null) {
      _resetPlaybackTrackingForSong(null);
      return;
    }

    if (_trackedPlaybackSongPath != song.path) {
      _resetPlaybackTrackingForSong(song);
      return;
    } else if (_position <= const Duration(seconds: 2) &&
        _lastPlaybackObservedPosition >= const Duration(seconds: 10)) {
      // Treat a jump back to the beginning after meaningful progress as a new play.
      _resetPlaybackTrackingForSong(song);
      return;
    }

    _lastPlaybackObservedPosition = _position;

    _updateLastFmTracking(song);

    if (!_isPlaying || _hasLoggedCurrentPlayback) {
      return;
    }

    final durationMillis = _duration.inMilliseconds > 0
        ? _duration.inMilliseconds
        : (song.durationMillis ?? 0);
    final positionMillis = _position.inMilliseconds;
    final reachedPlaybackThreshold = positionMillis >= 5000;
    final reachedHalfway =
        durationMillis > 0 && positionMillis * 2 >= durationMillis;

    if (!reachedPlaybackThreshold && !reachedHalfway) {
      return;
    }

    _hasLoggedCurrentPlayback = true;
    final playedAtMillis = DateTime.now().millisecondsSinceEpoch;
    unawaited(
      ref
          .read(libraryInsightsServiceProvider)
          .recordPlayback(
            song: song,
            playedAtMillis: playedAtMillis,
            playedDurationMillis: positionMillis,
            source: 'queue',
          )
          .catchError((Object error, StackTrace stackTrace) {
            _hasLoggedCurrentPlayback = false;
            debugPrint(
              'AudioService: failed to record playback for ${song.path}: $error',
            );
          }),
    );
    unawaited(
      RemotePlaybackReporter.reportFromRef(
        ref,
        song: song,
        positionMillis: positionMillis,
        playedAtMillis: playedAtMillis,
      ),
    );
  }

  /// 把播放进度转发给 Last.fm 上报状态机。
  ///
  /// 上报侧的计入规则（时长过半或满 4 分钟、且曲目不短于 30 秒）与本地
  /// 「5 秒或过半」的播放统计不是一回事，因此判定全部交给上报侧完成，
  /// 这里只转发原始数据。
  ///
  /// 服务实例会缓存：方法由 [_handlePlayerChanges] 高频调用，每帧走一次
  /// `ref.read` 的容器查找在 profile 上占到了 8% 的 UI isolate 时间。
  void _updateLastFmTracking(MusicFile song) {
    try {
      final LastFmScrobbleService service =
          _lastFmScrobbleServiceCache ??
          ref.read(lastFmScrobbleServiceProvider);
      _lastFmScrobbleServiceCache = service;
      service.onPositionUpdate(
        song: song,
        position: _position,
        isPlaying: _isPlaying,
        duration: _duration,
      );
    } catch (error) {
      debugPrint('AudioService: last.fm tracking failed: $error');
    }
  }

  Future<void> _prepareCurrentPlaybackArtwork(MusicFile song) async {
    final sw = Stopwatch()..start();
    MemoryTrace.snapshot(
      'audio:preparePlaybackArtwork',
      details: <String, Object?>{
        'path': song.path,
        'hasArtworkBytes': song.artworkBytes != null,
        'artwork': song.artworkPath ?? '-',
        'thumb': song.thumbnailPath ?? '-',
      },
    );
    try {
      _logPlaybackTrace(
        '_prepareCurrentPlaybackArtwork start -> ${_debugSongLabel(song)} '
        'currentBefore=${_debugSongLabel(currentMusic)}',
      );
      if (song.isMissing ||
          song.path.isEmpty ||
          (!RemoteMediaResolver.isRemoteUri(song.path) &&
              !MetadataHelper.isPlatformMediaUri(song.path) &&
              !await ScopedFileAccess.fileExists(song.path))) {
        return;
      }

      Uint8List? artworkBytes = song.artworkBytes;
      String? artworkPath = song.artworkPath;
      String? thumbnailPath = song.thumbnailPath;
      Uint8List? themeColorsBlob = song.themeColorsBlob;

      final artworkThemeService = TrackArtworkThemeService(db: _db);
      final dbMetadata = await _db.getSongMetadata(song.path);
      if (dbMetadata != null) {
        artworkPath ??= dbMetadata.artworkPath;
        thumbnailPath ??= dbMetadata.thumbnailPath;
        themeColorsBlob ??= dbMetadata.themeColorsBlob;

        final dbArtworkPath = dbMetadata.artworkPath;
        if (dbArtworkPath != null && dbArtworkPath.trim().isNotEmpty) {
          artworkPath = dbArtworkPath;
          try {
            if (await ScopedFileAccess.fileExists(dbArtworkPath)) {
              final swRead = Stopwatch()..start();
              artworkBytes = await ScopedFileAccess.readBytes(dbArtworkPath);
              debugPrint(
                '[PERF] Read artwork file took ${swRead.elapsedMilliseconds}ms, size=${artworkBytes.length} bytes',
              );
            }
          } catch (_) {}
        }
      }

      final isRemote = RemoteMediaResolver.isRemoteUri(song.path);
      if (!isRemote) {
        if (artworkBytes == null) {
          final swDecode = Stopwatch()..start();
          artworkBytes = await MetadataHelper.decodeEmbeddedArtwork(song.path);
          debugPrint(
            '[PERF] decodeEmbeddedArtwork took ${swDecode.elapsedMilliseconds}ms, size=${artworkBytes?.length ?? 0} bytes',
          );
        }

        if (thumbnailPath == null || themeColorsBlob == null) {
          final supportDir = await getApplicationSupportDirectory();
          final swTheme = Stopwatch()..start();
          final artworkTheme = await artworkThemeService.getTrackArtworkTheme(
            song.path,
            controller: _player,
            cacheRootPath: supportDir.path,
            saveLargeArtwork: false,
          );
          debugPrint(
            '[PERF] getTrackArtworkTheme took ${swTheme.elapsedMilliseconds}ms',
          );
          if (artworkTheme != null) {
            artworkPath ??=
                artworkTheme.artworkPath ?? artworkTheme.thumbnailPath;
            thumbnailPath = artworkTheme.thumbnailPath;
            themeColorsBlob = artworkTheme.themeColorsBlob;
          }
        }
      } else {
        if (thumbnailPath == null ||
            themeColorsBlob == null ||
            (artworkBytes == null && !File(thumbnailPath).existsSync())) { // scoped_file_access: allow-private-io
          final supportDir = await getApplicationSupportDirectory();
          final swTheme = Stopwatch()..start();
          final songMeta =
              dbMetadata ??
              SongMetadata(
                path: song.path,
                title: song.title ?? song.name,
                artist: song.artist ?? 'Unknown Artist',
                album: song.album ?? 'Unknown Album',
                artworkPath: song.artworkPath,
              );
          final artworkTheme = await artworkThemeService.getTrackArtworkTheme(
            song.path,
            controller: _player,
            cacheRootPath: supportDir.path,
            saveLargeArtwork: false,
            existingMetadata: songMeta,
          );
          debugPrint(
            '[PERF] remote getTrackArtworkTheme took ${swTheme.elapsedMilliseconds}ms',
          );
          if (artworkTheme != null) {
            artworkPath ??=
                artworkTheme.artworkPath ?? artworkTheme.thumbnailPath;
            thumbnailPath = artworkTheme.thumbnailPath;
            themeColorsBlob = artworkTheme.themeColorsBlob;
          }
        }
      }

      // If we still don't have artworkBytes but we have a thumbnailPath, read it
      var usedThumbnailFallback = false;
      if (artworkBytes == null && thumbnailPath != null) {
        try {
          final file = File(thumbnailPath); // scoped_file_access: allow-private-io
          if (await file.exists()) {
            artworkBytes = await file.readAsBytes();
            usedThumbnailFallback = true;
          }
        } catch (_) {}
      }

      final currentSong = currentMusic;
      if (currentSong != null && currentSong.path == song.path) {
        // song 是入参快照，可能比当前曲目旧（如轮播刚通过 setCachedArtwork 写入
        // 了服务器封面字节）。这里若只是缩略图兜底，不要覆盖已有的封面字节：
        // 两份内容不同会让播放页背景的缓存 key 变一次，观感就是背景闪一下。
        final existingArtwork = currentSong.artworkBytes;
        final appliedArtworkBytes =
            (usedThumbnailFallback &&
                    existingArtwork != null &&
                    existingArtwork.length > (artworkBytes?.length ?? 0))
                ? existingArtwork
                : artworkBytes;
        final updated = currentSong.copyWith(
          artworkBytes: appliedArtworkBytes,
          artworkPath: artworkPath,
          thumbnailPath: thumbnailPath,
          themeColorsBlob: themeColorsBlob ?? currentSong.themeColorsBlob,
        );
        _replaceQueueSongsByPath(song.path, updated);
        notifyListeners();
        _logPlaybackTrace(
          '_prepareCurrentPlaybackArtwork applied -> '
          'current=${_debugSongLabel(currentMusic)}',
        );
      }

      if (artworkBytes != null && artworkBytes.isNotEmpty) {
        // Keep the hero destination image sharp without allowing a full-size
        // decode to block the transition.
        const int limit = 800;
        final provider = ResizeImage(
          MemoryImage(artworkBytes),
          width: limit,
          height: limit,
          allowUpscaling: false,
        );
        provider.resolve(ImageConfiguration.empty);
      }

      if (themeColorsBlob != null && themeColorsBlob.isNotEmpty) {
        _applyThemeColors(ThemeColorHelper.blobToColors(themeColorsBlob));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('AudioService: hero artwork prep failed for ${song.path}: $e');
    } finally {
      MemoryTrace.snapshot(
        'audio:prepareArtwork:end',
        details: <String, Object?>{
          'path': song.path,
          'queue': _queue.length,
          'current': currentMusic?.path ?? '-',
        },
      );
      debugPrint(
        '[PERF] _prepareCurrentPlaybackArtwork TOTAL took ${sw.elapsedMilliseconds}ms',
      );
    }
  }

  Future<List<double>> getWaveform({
    int expectedChunks = 80,
    int sampleStride = 4,
  }) async {
    final path = currentMusic?.path;
    if (path == null) return [];

    return _waveformService.getWaveform(
      path: path,
      expectedChunks: expectedChunks,
      sampleStride: sampleStride,
    );
  }

  bool get hasNextSong {
    if (_player.playlist.items.isEmpty) return false;
    if (_playbackMode == AppPlaybackMode.autoQueueLoop) return true;
    return _player.playlist.hasNext;
  }

  bool get hasPreviousSong {
    if (_player.playlist.items.isEmpty) return false;
    if (settingsService.rewindToStartOnPrevious && _position.inSeconds >= 3) {
      return true;
    }
    return _player.playlist.hasPrev;
  }

  void _handlePlaylistChanges() {
    final currentTrack = _player.playlist.currentTrack;
    if (currentTrack != null && !_restoringPlaybackSession) {
      _pendingInitialMusic = null;
      // 元数据/波形回填会 replaceTrack（id 不变），不能把恢复位置保护清掉；
      // 只有队列真的换到另一首时才释放。
      if (_restoreTargetPosition != null &&
          (_restoreTargetTrackId == null ||
              currentTrack.id != _restoreTargetTrackId)) {
        _clearRestorePositionHold();
      }
    }
    final currentTrackPath = currentTrack?.id ?? currentTrack?.uri;
    if (!_isTransitioning &&
        currentTrackPath != null &&
        currentTrackPath != _trackedPlaybackSongPath) {
      _lastActionNext = true;
    }
    notifyListeners();
  }

  void _handlePlayerChanges() {
    final callbackStartedAt = DateTime.now();
    final previousIsPlaying = _isPlaying;
    _isPlaying = _player.player.isPlaying;
    final playerDuration = _player.player.duration;
    final bool restoreHoldActive = _restoreTargetPosition != null;
    if (playerDuration > Duration.zero ||
        (_playbackSessionReady && !restoreHoldActive)) {
      _duration = playerDuration;
    }

    // 播放/暂停切换要把状态传给频谱输出流：暂停后它们会自行衰减到静止
    // 再停表，否则 60Hz 定时器会一直推送、UI 一直标脏出帧。
    if (previousIsPlaying != _isPlaying) {
      _player.visualizer.updatePlaybackState(_position, _isPlaying);
    }

    final currentSong = currentMusic;
    if (_isTransitioning || _player.isTransitioning) {
      return;
    }
    final activeTrack = _player.playlist.currentTrack;
    if (activeTrack != null &&
        currentSong != null &&
        activeTrack.id != currentSong.path &&
        activeTrack.uri != currentSong.path) {
      return;
    }

    final now = DateTime.now();

    // 本方法由 [PlayerController.updatePosition] 以播放帧率驱动，位置推进本身
    // 只需要「赋值 + 通知监听者」。剩下的活（平台侧时间轴、Last.fm 判定、
    // 自动保存定时器、歌词补抓）按 [_heavyPlayerSyncInterval] 的节奏跑即可。
    final heavyDue =
        _lastHeavyPlayerSyncAt == null ||
        now.difference(_lastHeavyPlayerSyncAt!) >= _heavyPlayerSyncInterval;
    if (heavyDue) {
      _lastHeavyPlayerSyncAt = now;
    }
    final playbackStateChanged = previousIsPlaying != _isPlaying;

    if (_duration > Duration.zero && currentSong != null) {
      final durMs = _duration.inMilliseconds;
      if (currentSong.durationMillis != durMs) {
        _replaceQueueSongsByPath(
          currentSong.path,
          currentSong.copyWith(durationMillis: durMs),
        );
        // 时长首次就绪 —— 若歌词查询正卡在「等 duration」上，这里把它续起来。
        _lyricsController.onSongDurationReady(currentSong.path);
        if (RemoteMediaResolver.isRemoteUri(currentSong.path)) {
          unawaited(() async {
            final existing = await _db.getSongMetadata(currentSong.path);
            if (existing != null) {
              if (existing.duration != durMs) {
                await _db.insertOrUpdateSong(
                  existing.copyWith(duration: durMs),
                );
              }
            } else {
              // WebDAV lacks server-side metadata API. Avoid inserting a placeholder row
              // with 'Unknown Artist' before the file is cached and parsed by TagLib.
              final isWebDav = currentSong.path.startsWith('webdav://');
              final hasRealMetadata =
                  currentSong.artist != null &&
                  currentSong.artist!.trim().isNotEmpty &&
                  currentSong.artist != 'Unknown Artist';
              if (!isWebDav || hasRealMetadata) {
                await _db.insertOrUpdateSong(
                  SongMetadata(
                    path: currentSong.path,
                    title: currentSong.title ?? currentSong.name,
                    artist: currentSong.artist ?? 'Unknown Artist',
                    album: currentSong.album ?? 'Unknown Album',
                    duration: durMs,
                    trackNumber: currentSong.trackNumber,
                    artworkPath: currentSong.artworkPath,
                    thumbnailPath: currentSong.thumbnailPath,
                  ),
                );
              }
            }
          }());
        }
      }
    }

    if (_player.player.currentState == PlayerState.error) {
      final err = _player.player.error;
      final errKey = '${currentMusic?.path}_$err';
      if (_lastReportedPlayerError != errKey) {
        _lastReportedPlayerError = errKey;
        debugPrint(
          '[AudioService] Playback error state detected for track ${currentMusic?.title} (${currentMusic?.path}): $err',
        );
        if (_playbackSessionReady &&
            currentMusic != null &&
            RemoteMediaResolver.isRemoteUri(currentMusic!.path)) {
          _showRemotePlaybackError(currentAppL10n.cannotConnectToMediaServer);
        } else {
          final hasNext = hasNextSong;
          _showCorruptedSongNotice(skipped: hasNext);
        }
      }
    } else {
      _lastReportedPlayerError = null;
    }

    final realPosition = _player.player.position;
    if (now.difference(_lastPositionDebugLogAt) >= const Duration(seconds: 1)) {
      _lastPositionDebugLogAt = now;
      // debugPrint(
      //   '[AudioService] _handlePlayerChanges: pos=${realPosition.inMilliseconds}ms '
      //   'isPlaying=$_isPlaying isAppBg=$_isAppBackgrounded isMin=$_isWindowMinimized',
      // );
    }
    if (_restoreTargetPosition != null) {
      final target = _restoreTargetPosition!;
      final reached =
          (realPosition - target).abs() <= _restoreHoldTolerance &&
          playerDuration > Duration.zero;
      final expired =
          _restoreHoldUntil != null && now.isAfter(_restoreHoldUntil!);
      final errored = _player.player.currentState == PlayerState.error;
      if (reached || expired || errored) {
        _clearRestorePositionHold();
        if (_isSeeking && _seekTargetPosition == target) {
          _isSeeking = false;
          _seekTargetPosition = null;
        }
        _position = realPosition;
      } else {
        _position = target;
      }
    } else if (_isSeeking) {
      final target = _seekTargetPosition ?? Duration.zero;
      final difference = (realPosition - target).abs();
      final timeSinceSeek = _lastSeekTime != null
          ? DateTime.now().difference(_lastSeekTime!)
          : Duration.zero;

      if (difference < const Duration(seconds: 1) ||
          timeSinceSeek > const Duration(milliseconds: 1000)) {
        _isSeeking = false;
        _seekTargetPosition = null;
        _position = realPosition;
      } else {
        _position = target;
      }
    } else {
      _position = realPosition;
    }

    final currentPos = _position;
    for (final listener in List<void Function(Duration)>.from(_positionListeners)) {
      try {
        listener(currentPos);
      } catch (e) {
        debugPrint('[AudioService] Error in position listener: $e');
      }
    }

    if (_initialVolumeApplied) {
      _volume = (_player.player.volume * 100.0).roundToDouble();
    }
    _logPositionDebug();

    // Sync current playback song if path changed
    if (currentSong != null &&
        _playbackSessionReady &&
        !_isTransitioning &&
        !_restoringPlaybackSession &&
        currentSong.path != _trackedPlaybackSongPath) {
      _lastActionNext = true;
      unawaited(_syncCurrentPlaybackSong(currentSong));
      _notifyIfNeeded(force: true);
    }

    // 平台侧（媒体通知 / 锁屏 / SMTC）只在播放态变化时立刻同步，位置按闸走。
    // 每条 updateTimeline / updatePlaybackStatus 都是一次跨平台通道写入，
    // 逐帧打过去会把平台线程也拖住，反过来挤压 vsync。
    if (playbackStateChanged || heavyDue) {
      _windowsIntegration?.updatePlaybackStatus(_isPlaying);
      _androidIntegration?.updatePlaybackStatus(_isPlaying);
      _darwinIntegration?.updatePlaybackStatus(_isPlaying);
      _linuxIntegration?.updatePlaybackStatus(_isPlaying);
    }
    if (heavyDue) {
      _windowsIntegration?.updateTimeline(_position, _duration);
      _androidIntegration?.updateTimeline(_position, _duration);
      _darwinIntegration?.updateTimeline(_position, _duration);
      _linuxIntegration?.updateTimeline(_position, _duration);
      _updatePlaybackTrackingForCurrentSong();
    }

    // 如果当前开启了歌词模式或桌面歌词，但因为切歌瞬间加载太快（时长 Duration 还没准备好）
    // 导致 API 没匹配到或尚未开始加载，当时长变为有效正值时，自动触发补抓取。
    // 按闸执行：这里要读一批 provider 状态，逐帧判定没有意义。
    if (heavyDue &&
        isLyricsNeeded &&
        currentMusic != null &&
        _duration > Duration.zero &&
        !hasLyrics &&
        !isLyricsLoading &&
        !_lyricsController.isLyricsGenerationForSong(currentMusic!.path) &&
        !lyricsSearchAttempted) {
      final song = currentMusic!;
      _logLyricsDebug(
        'auto retry trigger -> index=$_currentIndex title="${song.displayName}" '
        'duration=$_duration hasLyrics=$hasLyrics loading=$isLyricsLoading '
        'searched=$lyricsSearchAttempted',
      );
      unawaited(_lyricsController.fetchAndLog(song));
    }

    _notifyIfNeeded();
    if (previousIsPlaying &&
        !_isPlaying &&
        _playbackSessionReady &&
        !_restoringPlaybackSession &&
        !_disposed) {
      unawaited(_persistPlaybackHead());
    }
    // 定时器的启停取决于 `_isPlaying`，播放态一变就必须重估，不能等闸。
    if (heavyDue || playbackStateChanged) {
      _updatePlaybackSessionAutoSaveTimer();
    }

    _logSlowPlayerChanges(callbackStartedAt);
  }

  /// 回调超预算时打一条告警。
  ///
  /// 这条日志是白屏问题的哨兵：一旦这条链重新变重，UI isolate 的 vsync
  /// 窗口会被挤掉，表现为画面停止刷新而音频照常播放 —— 那种状态下既没有
  /// 异常也没有别的日志，只能靠这种耗时告警定位。
  void _logSlowPlayerChanges(DateTime startedAt) {
    final elapsedMicros = DateTime.now()
        .difference(startedAt)
        .inMicroseconds;
    if (elapsedMicros < _slowPlayerChangesThresholdMicros) return;

    final now = DateTime.now();
    if (now.difference(_lastSlowPlayerChangesLogAt) < const Duration(seconds: 1)) {
      return;
    }
    _lastSlowPlayerChangesLogAt = now;

    debugPrint(
      '[AudioService][SlowPlayerChanges] ${(elapsedMicros / 1000).toStringAsFixed(1)}ms '
      'playing=$_isPlaying queueLen=${_player.playlist.items.length} '
      'pos=${_position.inMilliseconds}ms track=${currentMusic?.displayName ?? '-'}',
    );
  }

  /// 后台节流的唯一入口：audio_core 的 position tick 与本侧的 UI 通知必须
  /// 同开关。只停 tick 不停通知的话，Rust 的 500ms statusStream 仍会把
  /// 整棵 UI 拉起来 rebuild 出帧。
  void _syncBackgroundThrottle() {
    final shouldThrottle =
        (_isAppBackgrounded || _isWindowMinimized) &&
        !_lastDesktopLyricsEnabled;
    final changed = _uiNotificationsThrottled != shouldThrottle;
    _uiNotificationsThrottled = shouldThrottle;
    _player.setBackgroundThrottled(shouldThrottle);
    if (changed && !shouldThrottle) {
      // 恢复可见时立刻把最小化期间攒下的进度推给 UI，不等下一次 status。
      _notifyIfNeeded(force: true);
    }
  }

  void _notifyIfNeeded({bool force = false}) {
    final now = DateTime.now();
    final isBufferingNow = isBuffering;
    final playbackChanged =
        _isPlaying != _lastNotifiedIsPlaying ||
        isBufferingNow != _lastNotifiedIsBuffering ||
        _duration != _lastNotifiedDuration ||
        _currentIndex != _lastNotifiedIndex ||
        currentMusic?.path != _lastNotifiedFilePath;
    final positionJump = (_position - _lastNotifiedPosition)
        .abs()
        .inMilliseconds;
    // 窗口不可见时纯位置推进一律不发布；播放态变化、真 seek 和
    // force 仍立即放行，托盘 / SMTC / 恢复窗口的状态不会被拖住。
    final shouldNotify = shouldNotifyUi(
      force: force,
      playbackChanged: playbackChanged,
      positionJumpMs: positionJump,
      elapsedSinceNotify: now.difference(_lastPlayerNotifyAt),
      isPlaying: _isPlaying,
      throttled: _uiNotificationsThrottled,
    );

    if (!shouldNotify) {
      if (_uiNotificationsThrottled) {
        // 位置推进照常「消费」但不发布。否则它会相对上次通知一直累积，
        // 2s 后就命中真 seek 阈值，退化成每 2s 一帧。
        _lastNotifiedPosition = _position;
      }
      return;
    }

    _lastPlayerNotifyAt = now;
    _lastNotifiedPosition = _position;
    _lastNotifiedDuration = _duration;
    _lastNotifiedIsPlaying = _isPlaying;
    _lastNotifiedIsBuffering = isBufferingNow;
    _lastNotifiedIndex = _currentIndex;
    _lastNotifiedFilePath = currentMusic?.path;
    notifyListeners();
  }

  void _logPositionDebug() {
    if (!kDebugMode) return;

    final now = DateTime.now();
    if (now.difference(_lastPositionDebugLogAt) < const Duration(seconds: 1)) {
      return;
    }
    _lastPositionDebugLogAt = now;

    // debugPrint(
    //   '[AudioService][Position] playing=$_isPlaying '
    //   'index=$_currentIndex '
    //   'pos=${_formatDuration(_position)} '
    //   'duration=${_formatDuration(_duration)} '
    //   'volume=${_volume.toStringAsFixed(1)} '
    //   'track=${currentMusic?.displayName ?? 'null'}',
    // );
  }

  bool? get isLastActionNext => _lastActionNext;
  bool get isTransitioning => _isTransitioning || _player.isTransitioning;

  @Deprecated('Use playbackController or dedicated AudioService wrappers.')
  AudioCoreController get player => _player;

  AudioCoreController get playbackController => _player;

  // Keep UI and platform adapters behind this facade so the player
  // implementation can change without spreading direct player access.
  bool get isVisualizerEnabled => _userVisualizerEnabled;

  Stream<FftFrame> get visualizerStream => _player.visualizer.optimizedStream;

  VisualizerOptimizationOptions get currentVisualizerOptions =>
      _player.visualizer.options;

  AppPlaybackMode get playbackMode => _playbackMode;

  EqualizerConfig get equalizerConfig => _player.equalizerConfig;

  /// FFT 采集准入：Pro + 前台。
  ///
  /// 与用户的可视化开关解耦 —— 关闭开关只是让播放页不再画频谱，
  /// 迷你播放器 / 悬浮 Dock 的频谱仍然要有数据，所以前台一律采集。
  /// 切后台、桌面最小化时停采，避免白烧 CPU 与事件通道。
  bool get _isFftCaptureAllowed =>
      _isProUnlocked && !_isAppBackgrounded && !_isWindowMinimized;

  void _updateEffectiveVisualizerState() {
    // 先对齐播放态再决定开关：重新开启频谱时如果正处于暂停，
    // 输出流应当以「暂停态」起表（推一帧后立刻落下停表）。
    _player.visualizer.updatePlaybackState(_position, _isPlaying);
    _player.visualizer.setEnabled(_isFftCaptureAllowed);
    notifyListeners();
  }

  void setVisualizerEnabled(bool enabled) {
    settingsService.isVisualizerEnabled = enabled;
    final isProUnlocked = ref.read(isProUnlockedProvider);
    _isProUnlocked = isProUnlocked;
    _userVisualizerEnabled = enabled && isProUnlocked;
    _updateEffectiveVisualizerState();
  }

  void setPlaybackMode(AppPlaybackMode mode) {
    _playbackMode = mode;
    _player.playlist.setMode(mode.toCoreMode());
    notifyListeners();
    _sessionFileDirty = true;
    unawaited(_persistPlaybackSession());
  }

  /// 当桌面歌词开启或用户界面需要歌词时，确保当前播放歌曲的歌词已被加载或触发拉取。
  void ensureLyricsLoadedForCurrentSong() {
    final song = currentMusic;
    if (song == null) return;
    unawaited(_lyricsController.ensureLyricsForSong(song));
  }

  /// 设置歌词模式是否激活。
  /// 当激活时，由统一入口决定是从内存、本地缓存还是分层查询拿歌词。
  void setLyricsActive(bool active) {
    if (_isLyricsActive == active) return;
    _isLyricsActive = active;
    _logLyricsDebug(
      'lyrics mode ${active ? 'enabled' : 'disabled'} -> '
      'currentIndex=$_currentIndex duration=$_duration hasLyrics=$hasLyrics '
      'loading=$isLyricsLoading searched=$lyricsSearchAttempted',
    );

    if (active && isLyricsNeeded) {
      final song = currentMusic;
      if (song != null) {
        _logLyricsDebug(
          'lyrics mode activating, ensure lyrics -> index=$_currentIndex '
          'title="${song.displayName}" duration=$_duration',
        );
        unawaited(_lyricsController.ensureLyricsForSong(song));
      }
    }
    notifyListeners();
  }

  void _cancelSleepTimer({bool notify = true}) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepTimerEndAt = null;
    _sleepTimerDuration = null;
    _player.cancelStopAfterCurrentTrack();
    _sleepTimerStopAfterCurrentSong = false;
    _sleepTimerWaitingForTrackEnd = false;
    _sleepTimerWaitingTrackPath = null;
    if (notify) {
      notifyListeners();
    }
  }

  void _tickSleepTimer() {
    final endAt = _sleepTimerEndAt;
    if (endAt == null) return;

    if (DateTime.now().isBefore(endAt)) {
      notifyListeners();
      return;
    }

    final shouldWaitForCurrentSong =
        _sleepTimerStopAfterCurrentSong &&
        _isPlaying &&
        _player.player.currentState != PlayerState.completed;

    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepTimerEndAt = null;
    if (shouldWaitForCurrentSong) {
      _player.armStopAfterCurrentTrack();
      _sleepTimerWaitingForTrackEnd = true;
      _sleepTimerWaitingTrackPath = currentMusic?.path;
      notifyListeners();
      return;
    }

    _sleepTimerStopAfterCurrentSong = false;
    _sleepTimerWaitingForTrackEnd = false;
    _sleepTimerWaitingTrackPath = null;
    unawaited(_stopPlaybackForSleepTimer());
    notifyListeners();
  }

  Future<void> _stopPlaybackForSleepTimer() async {
    if (_isPlaying) {
      await _player.player.pause(bypassGuard: true);
    }
  }

  Future<void> startSleepTimer(
    Duration duration, {
    bool stopAfterCurrentSong = false,
  }) async {
    final normalized = Duration(
      milliseconds: duration.inMilliseconds < 0 ? 0 : duration.inMilliseconds,
    );
    if (normalized <= Duration.zero) {
      await cancelSleepTimer();
      return;
    }

    _sleepTimer?.cancel();
    _player.cancelStopAfterCurrentTrack();
    _sleepTimerWaitingForTrackEnd = false;
    _sleepTimerWaitingTrackPath = null;
    _sleepTimerStopAfterCurrentSong = stopAfterCurrentSong;
    _sleepTimerDuration = normalized;
    _sleepTimerEndAt = DateTime.now().add(normalized);
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _tickSleepTimer();
    });
    notifyListeners();
  }

  Future<void> cancelSleepTimer({bool notify = true}) async {
    _cancelSleepTimer(notify: notify);
  }

  void moveQueueTrack(int oldIndex, int newIndex) {
    _player.playlist.moveTrack(oldIndex, newIndex);
    _startQueueBackgroundProcessing();
    notifyListeners();
    _sessionFileDirty = true;
    unawaited(_persistPlaybackSession());
  }

  Future<void> updateQueue(List<MusicFile> newQueue) async {
    final tracks = newQueue.map(_audioTrackForSong).toList(growable: false);
    final activePlaylistId =
        _player.playlist.activePlaylistId ?? _player.playlist.queuePlaylistId;
    await _player.playlist.updatePlaylistTracks(activePlaylistId, tracks);
    _startQueueBackgroundProcessing();
    notifyListeners();
    _sessionFileDirty = true;
    unawaited(_persistPlaybackSession());
  }

  void ensureEqualizerBandCount(int bandCount) {
    if (_player.equalizerConfig.bandCount == bandCount) {
      return;
    }
    _player.setEqualizerBandCount(bandCount);
    settingsService.equalizerBandCount = bandCount;
    notifyListeners();
  }

  List<double> getEqualizerBandCenters({required int bandCount}) {
    return _player.getEqualizerBandCenters(bandCount: bandCount);
  }

  Future<void> setEqualizerEnabled(bool value) async {
    if (value && !ref.read(isProUnlockedProvider)) {
      return;
    }
    settingsService.equalizerEnabled = value;
    final isProUnlocked = ref.read(isProUnlockedProvider);
    await _player.setEqualizerEnabled(value && isProUnlocked);
    notifyListeners();
  }

  Future<void> setEqualizerBandGain(int index, double value) async {
    await _player.setEqualizerBandGain(index, value);
    settingsService.equalizerGains = _player.equalizerConfig.bandGainsDb
        .toList();
    notifyListeners();
  }

  Future<void> setEqualizerBandGains(List<double> gains) async {
    await _player.setEqualizerBandGains(gains);
    settingsService.equalizerGains = _player.equalizerConfig.bandGainsDb
        .toList();
    notifyListeners();
  }

  Future<void> setBassBoost(double value) async {
    await _player.setBassBoost(value);
    settingsService.equalizerBassBoost = value;
    notifyListeners();
  }

  Future<void> setEqualizerPreamp(double value) async {
    await _player.setEqualizerPreamp(value);
    settingsService.equalizerPreamp = value;
    notifyListeners();
  }

  Future<void> resetEqualizerDefaults() async {
    _player.resetEqualizerDefaults();
    settingsService.equalizerEnabled = false;
    settingsService.equalizerGains = const [];
    settingsService.equalizerPreamp = 0.0;
    settingsService.equalizerBassBoost = 0.0;
    notifyListeners();
  }

  SpatialAudioMode get spatialAudioMode => settingsService.spatialAudioMode;

  Future<void> setSpatialAudioMode(SpatialAudioMode mode) async {
    final isProUnlocked = ref.read(isProUnlockedProvider);
    if (mode != SpatialAudioMode.off && !isProUnlocked) {
      return;
    }
    settingsService.spatialAudioMode = mode;
    await _player.setReverbConfig(
      mode.toReverbConfig(isProUnlocked: isProUnlocked),
    );
    notifyListeners();
  }

  bool get isRandomMode => _player.playlist.randomPolicy != null;
  AudioSnapshot get snapshot => AudioSnapshot(
    isPlaying: _isPlaying,
    isBuffering: isBuffering,
    isTransitioning: isTransitioning,
    isLastActionNext: _lastActionNext,
    currentMusic: currentMusic,
    position: _position,
    duration: _duration,
    volume: _volume,
    isMuted: _isMuted,
    playbackQueue: List<MusicFile>.unmodifiable(_queue),
    currentIndex: _currentIndex,
    isRandomMode: isRandomMode,
    isShuffleRandomMode: isShuffleRandomMode,
    playbackMode: playbackMode,
    equalizerConfig: equalizerConfig,
    spatialAudioMode: spatialAudioMode,
    currentVisualizerOptions: currentVisualizerOptions,
    randomHistory: List<MusicFile>.unmodifiable(randomHistory),
    randomQueue: List<MusicFile>.unmodifiable(randomQueue),
    historyCursor: historyCursor,
    deckCursor: deckCursor,
    isVisualizerEnabled: isVisualizerEnabled,
    dynamicStartColor: _dynamicStartColor,
    dynamicEndColor: _dynamicEndColor,
    currentThemeColorsMap: _unmodifiableCurrentThemeColorsMap,
    isLyricsActive: isLyricsActive,
    sleepTimerRemaining: sleepTimerRemaining,
    sleepTimerDuration: sleepTimerDuration,
    playbackSpeed: _player.player.playbackSpeed,
    userTrackSwitchVersion: _userTrackSwitchVersion,
  );

  static String safeDecodeUri(String? uri) {
    if (uri == null) return '';
    if (!uri.contains('%')) return uri;
    try {
      return Uri.decodeFull(uri);
    } catch (_) {
      return uri;
    }
  }

  /// 曲目封面被替换后，把内存封面缓存同步成新字节（或直接丢弃旧字节）。
  ///
  /// 磁盘上的封面文件按**封面内容的 md5** 命名（Rust `generate_track_artwork`），
  /// 换封面天然换路径，所以列表里的 `SongThumbnail` 会跟着刷新；但 [_artworkCache]
  /// 是按**曲目路径**做 key 的，不主动失效就会一直命中旧字节 —— 而播放页
  /// （`CoverCarousel._buildCoverImage`）的第一优先级正是这份缓存。表现为
  /// 「队列页/列表封面更新了，播放页还是旧图」。
  ///
  /// 注意不能指望 [getCachedArtwork] 里的「字节更大者更清晰」兜底：那条只在
  /// 权威值**更大**时替换，而 MusicBrainz / 手动换的封面通常比播放时解码出的
  /// 内嵌原图更小，正好落进替换不了的区间。
  ///
  /// 抽成静态纯函数是为了可回归测试（`AudioService` 依赖 Rust 内核，单测里
  /// 起不了实例）。凡是改写曲目封面的路径都必须过这里。
  static void syncArtworkCacheAfterReplace(
    Map<String, Uint8List> cache, {
    required String path,
    required Uint8List? artworkBytes,
    int maxEntries = 200,
  }) {
    cache.remove(path);
    // 队列/库里可能一份是百分号编码、一份是解码后的路径，两个槽位都得清，
    // 否则播放页换个入口查就又能读到旧图。
    final decoded = safeDecodeUri(path);
    if (decoded != path) {
      cache.remove(decoded);
    }

    if (artworkBytes == null || artworkBytes.isEmpty) {
      return;
    }

    if (cache.length >= maxEntries) {
      cache.remove(cache.keys.first);
    }
    cache[path] = artworkBytes;
    if (decoded != path) {
      cache[decoded] = artworkBytes;
    }
  }

  /// 丢弃某曲目在内存里的封面字节（封面被替换或被清除时）。
  void invalidateCachedArtwork(String? path) {
    if (path == null || path.isEmpty) return;
    syncArtworkCacheAfterReplace(_artworkCache, path: path, artworkBytes: null);
    _nonMd5CoverHashCache.remove(path);
  }

  Uint8List? getCachedArtwork(String? path) {
    if (path == null) return null;
    final cached = _artworkCache[path];
    if (cached != null) {
      // 同一首歌会先后产生两种规格的封面字节：扫描/后台流程落的是 500px 缩略图，
      // 播放页解码内嵌得到的是原图。若只按「先写入先命中」，缩略图一旦进入缓存就
      // 永久占位 —— currentMusic 后来拿到原图，播放页仍停在缩略图（观感就是封面糊）。
      // 这里收敛为「字节更大者更清晰」：当前曲目的权威值更大时直接替换缓存。
      final current = currentMusic;
      final authoritative = current?.artworkBytes;
      if (current != null &&
          authoritative != null &&
          authoritative.isNotEmpty &&
          authoritative.length > cached.length &&
          (current.path == path ||
              safeDecodeUri(current.path) == safeDecodeUri(path))) {
        _artworkCache[path] = authoritative;
        return authoritative;
      }
      return cached;
    }
    if (path.contains('%')) {
      final decoded = safeDecodeUri(path);
      final decodedCached = _artworkCache[decoded];
      if (decodedCached != null) {
        _artworkCache[path] = decodedCached;
        return decodedCached;
      }
    }
    if (currentMusic?.path == path && currentMusic?.artworkBytes != null) {
      final bytes = currentMusic!.artworkBytes!;
      if (_artworkCache.length > 200) {
        _artworkCache.remove(_artworkCache.keys.first);
      }
      _artworkCache[path] = bytes;
      return bytes;
    }
    final decoded = safeDecodeUri(path);
    final song = _queue.firstWhereOrNull(
      (s) => s.path == path || s.path == decoded || (s.path.contains('%') && safeDecodeUri(s.path) == decoded),
    );
    final bytes = song?.artworkBytes;
    if (bytes != null) {
      if (_artworkCache.length > 200) {
        _artworkCache.remove(_artworkCache.keys.first);
      }
      _artworkCache[path] = bytes;
      if (decoded != path) {
        _artworkCache[decoded] = bytes;
      }
      return bytes;
    }
    return null;
  }

  void setCachedArtwork(
    String path,
    Uint8List artworkBytes, {
    String? thumbnailPath,
  }) {
    if (_artworkCache.length > 200) {
      _artworkCache.remove(_artworkCache.keys.first);
    }
    _artworkCache[path] = artworkBytes;
    final decoded = safeDecodeUri(path);
    if (decoded != path) {
      _artworkCache[decoded] = artworkBytes;
    }
    for (final track in _player.playlist.items) {
      final qPath = track.id;
      if (qPath == path || qPath == decoded || (qPath.contains('%') && safeDecodeUri(qPath) == decoded)) {
        final existing = _musicFileForTrack(track);
        if (existing != null && (existing.artworkBytes == null ||
            (existing.thumbnailPath == null && thumbnailPath != null))) {
          // `replaceTrack` 会让 PlaylistController 发一次通知，进而经
          // `_handlePlaylistChanges` 触发 AudioService 的状态更新，
          // 这里再补一次 notifyListeners 就是同一次写入推两遍快照。
          _replaceQueueSongsByPath(
            qPath,
            existing.copyWith(
              artworkBytes: existing.artworkBytes ?? artworkBytes,
              thumbnailPath: existing.thumbnailPath ?? thumbnailPath,
            ),
          );
        }
      }
    }
  }

  bool get isShuffleRandomMode =>
      _player.playlist.randomPolicy?.label == 'shuffleRandom';

  int? get historyCursor => _player.playlist.historyCursor;

  List<MusicFile> get randomHistory {
    final history = _player.playlist.randomHistory;
    return history.map((entry) {
      if (entry.trackIndex >= 0 && entry.trackIndex < _queue.length) {
        return _queue[entry.trackIndex];
      }
      final match = _queue.firstWhereOrNull((s) => s.path == entry.trackId);
      if (match != null) return match;
      return MusicFile(
        path: entry.trackId,
        name: 'Unknown',
      );
    }).toList();
  }

  List<MusicFile> get randomQueue {
    final deck = _player.playlist.currentDeck;
    return deck.map((id) {
      final match = _queue.firstWhereOrNull((s) => s.path == id);
      if (match != null) return match;
      return MusicFile(
        path: id,
        name: 'Unknown',
      );
    }).toList();
  }

  int? get deckCursor => _player.playlist.deckCursor;

  double get progress => _duration.inMilliseconds > 0
      ? _position.inMilliseconds / _duration.inMilliseconds
      : 0.0;

  Future<void> updateDynamicColors() async {
    await _updatePalette();
    notifyListeners();
  }

  Future<void> applyUpdatedSongMetadata(
    SongMetadata metadata, {
    Uint8List? artworkBytes,
  }) async {
    clearAudioDetailsCache(metadata.path);
    final existingSong = _queue.firstWhereOrNull((s) => s.path == metadata.path);
    final queueChanged = existingSong != null;
    // 空字节代表「用户把封面删了」，和「本次没有改封面（null）」是两回事。
    final bool artworkCleared = artworkBytes != null && artworkBytes.isEmpty;
    if (existingSong != null) {
      final updated = _songFromMetadata(
        existingSong,
        metadata,
        artworkBytes: artworkBytes,
      );
      _replaceQueueSongsByPath(
        metadata.path,
        updated,
        clearArtwork: artworkCleared,
      );
    }

    // 只有真的动了封面才需要处理这份缓存：
    // - `null`：纯文本编辑，封面没换，缓存保留（否则播放页会白重解析一次）；
    // - 空字节：封面被清除，旧图必须消失；
    // - 非空：新封面，旧字节一律丢弃。
    //
    // 必须排在队列替换之后：队列替换会把 `currentMusic.artworkBytes` 换成新值，
    // 而 `getCachedArtwork` 的「字节更大者更清晰」是拿当前曲目的字节去覆盖缓存的，
    // 先同步缓存再换队列，正好留出一个「旧大图盖掉新封面」的窗口。
    if (artworkBytes != null) {
      ArtworkResolver.invalidateCacheForPath(metadata.path);
      syncArtworkCacheAfterReplace(
        _artworkCache,
        path: metadata.path,
        artworkBytes: artworkBytes,
      );
    }

    final isCurrentTrack = currentMusic?.path == metadata.path;

    await _updatePalette();

    if (queueChanged || isCurrentTrack) {
      if (isCurrentTrack &&
          isLyricsNeeded &&
          !hasLyrics &&
          !isLyricsLoading &&
          !_lyricsController.isLyricsGenerationForSong(metadata.path)) {
        final current = currentMusic;
        if (current != null) {
          unawaited(_lyricsController.fetchAndLog(current));
        }
      }
      notifyListeners();
    }
  }

  Future<void> _refreshCurrentWaveform({
    bool notify = true,
    bool force = false,
  }) async {
    final path = currentMusic?.path;
    if (path == null || !settingsService.isWaveformProgressBarEnabled) {
      _waveformReadingPath = null;
      if (notify) {
        notifyListeners();
      }
      return;
    }
    if (!force && _waveformReadingPath == path) {
      AppLog.log(
        '[WaveformRead] SKIP: already reading waveform for "$path"',
        mirrorToConsole: true,
      );
      return;
    }
    // 被切歌打断的旧订阅不会再回调 onDone，这里先清掉上一轮的标记；
    // 真要继续读会在下面重新赋值，早退分支则保持「没有人正在读」。
    _waveformReadingPath = null;
    final isRemote = RemoteMediaResolver.isRemoteUri(path);
    final isPlatformMedia = MetadataHelper.isPlatformMediaUri(path);
    if (!isRemote &&
        !isPlatformMedia &&
        !await ScopedFileAccess.fileExists(path)) {
      if (notify) {
        notifyListeners();
      }
      return;
    }

    final sessionId = ++_waveformReadingSessionId;
    _waveformReadingLogTimer?.cancel();
    _currentWaveformSubscription?.cancel();
    _waveformReadingPath = path;

    final sw = Stopwatch()..start();
    String currentPhase = 'initiating';
    // AppLog.log(
    //   '[WaveformRead #$sessionId] START reading waveform for "$path", notify=$notify',
    //   mirrorToConsole: true,
    // );

    _waveformReadingLogTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (timer) {
        if (_waveformReadingSessionId != sessionId) {
          timer.cancel();
          return;
        }
        AppLog.log(
          '[WaveformRead #$sessionId] in-progress: elapsed=${sw.elapsedMilliseconds}ms, phase=$currentPhase, notify=$notify, currentMusicPath=${currentMusic?.path}',
          mirrorToConsole: true,
        );
      },
    );

    _currentWaveformSubscription = _waveformService
        .streamWaveform(
          path: path,
          expectedChunks: settingsService.waveformChunks,
          sampleStride: settingsService.sampleStride,
          onPhaseChanged: (phase) {
            currentPhase = phase;
            AppLog.log(
              '[WaveformRead #$sessionId] phase changed -> $phase (at ${sw.elapsedMilliseconds}ms)',
              mirrorToConsole: true,
            );
          },
        )
        .listen(
          (waveformChunk) {
            if (_waveformReadingSessionId != sessionId) {
              AppLog.log(
                '[WaveformRead #$sessionId] IGNORED: session superseded (current is $_waveformReadingSessionId)',
                mirrorToConsole: true,
              );
              return;
            }
            if (path == currentMusic?.path && waveformChunk.isNotEmpty) {
              final song = currentMusic;
              if (song != null && song.path == path) {
                final blob = _waveformService.waveformToBlob(waveformChunk);
                MusicFile.invalidateWaveformCache(path);
                final updatedSong = song.copyWith(waveformBlob: blob);
                _replaceQueueSongsByPath(path, updatedSong);
                if (_playbackSessionReady && !_disposed) {
                  final effectiveDurMs = _duration.inMilliseconds > 0
                      ? _duration.inMilliseconds
                      : (updatedSong.durationMillis ?? 0);
                  unawaited(
                    _sessionManager.saveHeadToPrefs(
                      settingsService.prefs,
                      song: updatedSong,
                      currentIndex: _currentIndex,
                      positionMs: _position.inMilliseconds,
                      durationMs: effectiveDurMs,
                      playbackMode: _playbackMode,
                    ),
                  );
                }
                _waveformReadingLogTimer?.cancel();
                _waveformReadingLogTimer = null;
                sw.stop();
                AppLog.log(
                  '[WaveformRead #$sessionId] SUCCESS: read waveform in ${sw.elapsedMilliseconds}ms (${waveformChunk.length} chunks, blobLen=${blob.length}), notify=$notify',
                  mirrorToConsole: true,
                );
                if (notify) {
                  notifyListeners();
                } else {
                  AppLog.log(
                    '[WaveformRead #$sessionId] WARNING: notify=false was passed, notifyListeners() was SKIPPED! UI will NOT update until another trigger!',
                    mirrorToConsole: true,
                  );
                }
              }
            }
          },
          onError: (e, stack) {
            if (_waveformReadingSessionId != sessionId) return;
            _waveformReadingPath = null;
            _waveformReadingLogTimer?.cancel();
            _waveformReadingLogTimer = null;
            sw.stop();
            AppLog.log(
              '[WaveformRead #$sessionId] ERROR: failed after ${sw.elapsedMilliseconds}ms: $e',
              mirrorToConsole: true,
              stackTrace: stack,
            );
          },
          onDone: () {
            if (_waveformReadingSessionId == sessionId) {
              // 读完了（或生成器结束）：让队列预热重新接管这首的波形检查。
              _waveformReadingPath = null;
              _waveformReadingLogTimer?.cancel();
              _waveformReadingLogTimer = null;
            }
          },
        );
  }

  Future<void> clearWaveformCache() async {
    await _db.clearWaveformCache();
    _clearInMemoryWaveformCache();

    if (settingsService.isWaveformProgressBarEnabled) {
      await _refreshCurrentWaveform(force: true);
    } else {
      notifyListeners();
    }
  }

  Future<void> _handleWaveformChunkChange() async {
    await clearWaveformCache();
  }

  void _clearInMemoryWaveformCache() {
    MusicFile.clearCache();
    bool changed = false;
    for (final track in _player.playlist.items) {
      final song = _musicFileForTrack(track);
      if (song != null && song.waveformBlob != null) {
        _replaceQueueSongsByPath(
          song.path,
          song.copyWith(waveformBlob: null),
          preserveExistingBlobs: false,
        );
        changed = true;
      }
    }

    if (changed) {
      notifyListeners();
    }
  }

  void _applyRawThemeColors(Map<String, Color> colors) {
    _updateThemeColorsMap(colors);
    _dynamicStartColor = colors['dominant'] ?? colors['vibrant'];
    _dynamicEndColor =
        (colors['vibrant']?.withValues(alpha: 0.8)) ?? colors['muted'];
  }

  Future<void> _ensureArtworkPalettesLoaded() async {
    if (_artworkPalettesLoaded) return;
    final existing = _artworkPalettesLoadFuture;
    if (existing != null) {
      await existing;
      return;
    }
    await _loadArtworkPalettes(expectedGeneration: ++_artworkPalettesLoadGeneration);
  }

  /// 强制重新从数据库加载封面配色方案（例如跨设备同步完成后）。
  ///
  /// 先等待进行中的加载完成，再以递增世代号拉取最新全表并刷新当前曲目配色，
  /// 避免旧加载结果后到达覆盖新数据。
  Future<void> reloadArtworkPalettes() async {
    final existing = _artworkPalettesLoadFuture;
    if (existing != null) {
      try {
        await existing;
      } catch (_) {}
    }
    final generation = ++_artworkPalettesLoadGeneration;
    await _loadArtworkPalettes(expectedGeneration: generation);
    if (!_disposed && generation == _artworkPalettesLoadGeneration) {
      _refreshCurrentThemeColorsIfLoaded();
    }
  }

  Future<void> _loadArtworkPalettes({required int expectedGeneration}) async {
    final future = () async {
      try {
        final rawMap = await _db.getAllArtworkPalettes();
        if (expectedGeneration != _artworkPalettesLoadGeneration) return;
        _artworkPaletteProfiles.clear();
        for (final entry in rawMap.entries) {
          _artworkPaletteProfiles[entry.key] =
              ThemeColorHelper.decodePaletteProfile(entry.value);
        }
        _artworkPalettesLoaded = true;
      } catch (e) {
        debugPrint('[AudioService] Failed to load artwork palettes: $e');
      } finally {
        if (expectedGeneration == _artworkPalettesLoadGeneration) {
          _artworkPalettesLoadFuture = null;
        }
      }
    }();
    _artworkPalettesLoadFuture = future;
    await future;
  }

  void _refreshCurrentThemeColorsIfLoaded() {
    if (_disposed) return;
    final song = currentMusic ?? _pendingInitialMusic;
    if (song == null) return;
    if (_lastAppliedBaseThemeColors.isNotEmpty) {
      _applyThemeColors(_lastAppliedBaseThemeColors);
      notifyListeners();
      return;
    }
    final blob = song.themeColorsBlob;
    if (blob != null && blob.isNotEmpty) {
      _applyThemeColors(ThemeColorHelper.blobToColors(blob));
      notifyListeners();
    }
  }

  String? _resolveCurrentSongArtworkHashSync(MusicFile? song) {
    if (song == null) return null;
    final syncHash = resolveArtworkHashSync(
      thumbnailPath: song.thumbnailPath,
      artworkPath: song.artworkPath,
      artworkBytes: song.artworkBytes ?? getCachedArtwork(song.path),
    );
    if (syncHash != null) return syncHash;
    final fallbackKey = song.artworkPath ?? song.thumbnailPath ?? '';
    if (fallbackKey.isNotEmpty) {
      return _nonMd5CoverHashCache[fallbackKey];
    }
    return null;
  }

  void _applyThemeColors(Map<String, Color> baseColors) {
    _lastAppliedBaseThemeColors = Map<String, Color>.unmodifiable(baseColors);
    if (baseColors.isEmpty) {
      _applyRawThemeColors(const {});
      return;
    }
    final song = currentMusic ?? _pendingInitialMusic;
    final artworkHash = _resolveCurrentSongArtworkHashSync(song);
    if (artworkHash != null) {
      final profile = _artworkPaletteProfiles[artworkHash];
      if (profile != null) {
        _applyRawThemeColors(
          ThemeColorHelper.resolveActiveColors(baseColors, profile),
        );
        return;
      }
      _applyRawThemeColors(baseColors);
      return;
    }

    _applyRawThemeColors(baseColors);
    final coverPath = song?.artworkPath ?? song?.thumbnailPath;
    if (song != null && coverPath != null && coverPath.isNotEmpty) {
      unawaited(
        resolveArtworkHashAsync(
          thumbnailPath: song.thumbnailPath,
          artworkPath: song.artworkPath,
          artworkBytes: song.artworkBytes ?? getCachedArtwork(song.path),
        ).then((hash) {
          if (_disposed || hash == null) return;
          _nonMd5CoverHashCache[coverPath] = hash;
          final current = currentMusic ?? _pendingInitialMusic;
          if (current?.path != song.path) return;
          if (_artworkPaletteProfiles.containsKey(hash)) {
            _applyThemeColors(_lastAppliedBaseThemeColors);
            notifyListeners();
          }
        }),
      );
    }
  }

  /// 临时预览配色（仅更新内存中的播放页配色流，不写入数据库）。
  ///
  /// 用于 AI 配色建议弹窗中的实时预览；取消时调用方应传回原始配色以恢复。
  void previewThemeColors(Map<String, Color> colors) {
    _applyRawThemeColors(colors);
    notifyListeners();
  }

  /// 读取指定曲目所对应封面的配色档案（按封面 MD5 全局共享）。
  Future<SongPaletteProfile> getPaletteProfileForSong(
    MusicFile song, {
    Uint8List? artworkBytes,
  }) async {
    await _ensureArtworkPalettesLoaded();
    final hash = await resolveArtworkHashAsync(
      thumbnailPath: song.thumbnailPath,
      artworkPath: song.artworkPath,
      artworkBytes:
          artworkBytes ?? song.artworkBytes ?? getCachedArtwork(song.path),
    );
    if (hash == null) return const SongPaletteProfile();
    return _artworkPaletteProfiles[hash] ?? const SongPaletteProfile();
  }

  Future<String?> _resolveSongArtworkHash(
    String songPath, {
    Uint8List? artworkBytes,
  }) async {
    final activeSong = currentMusic?.path == songPath ? currentMusic : null;
    final dbMeta = await _db.getSongMetadata(songPath);
    return resolveArtworkHashAsync(
      thumbnailPath: activeSong?.thumbnailPath ?? dbMeta?.thumbnailPath,
      artworkPath: activeSong?.artworkPath ?? dbMeta?.artworkPath,
      artworkBytes:
          artworkBytes ??
          activeSong?.artworkBytes ??
          getCachedArtwork(songPath),
    );
  }

  Future<void> _refreshCurrentIfMatchingArtwork({
    required String songPath,
    required String artworkHash,
  }) async {
    final activeSong = currentMusic ?? _pendingInitialMusic;
    if (activeSong == null) return;
    final activeHash =
        _resolveCurrentSongArtworkHashSync(activeSong) ??
        await resolveArtworkHashAsync(
          thumbnailPath: activeSong.thumbnailPath,
          artworkPath: activeSong.artworkPath,
          artworkBytes:
              activeSong.artworkBytes ?? getCachedArtwork(activeSong.path),
        );
    if (activeSong.path != songPath && activeHash != artworkHash) return;
    _refreshCurrentThemeColorsIfLoaded();
  }

  /// 仅将 AI 生成的配色方案（动态流变与融合封面）按封面 MD5 持久化保存至
  /// `artwork_palettes` 表，不改动当前启用的 `meshActive` / `blendedActive`。
  Future<bool> saveAiPaletteSchemesForSong({
    required String songPath,
    Uint8List? artworkBytes,
    List<SavedMeshPaletteScheme>? aiMeshSchemes,
    List<SavedBlendedPaletteScheme>? aiBlendedSchemes,
  }) async {
    final hasMesh = aiMeshSchemes != null && aiMeshSchemes.isNotEmpty;
    final hasBlended = aiBlendedSchemes != null && aiBlendedSchemes.isNotEmpty;
    if (!hasMesh && !hasBlended) return false;

    await _ensureArtworkPalettesLoaded();
    final artworkHash = await _resolveSongArtworkHash(
      songPath,
      artworkBytes: artworkBytes,
    );
    if (artworkHash == null) return false;

    final currentProfile =
        _artworkPaletteProfiles[artworkHash] ?? const SongPaletteProfile();
    final updatedProfile = currentProfile.withSavedAiSchemes(
      aiMeshSchemes: hasMesh ? aiMeshSchemes : null,
      aiBlendedSchemes: hasBlended ? aiBlendedSchemes : null,
    );

    final blob = ThemeColorHelper.encodePaletteProfile(updatedProfile);
    await _db.upsertArtworkPalette(artworkHash, blob);
    _artworkPaletteProfiles[artworkHash] = updatedProfile;

    notifyListeners();
    return true;
  }

  /// 将 AI 生成的配色方案按封面 MD5 保存至 `artwork_palettes` 表，
  /// 对所有使用相同封面的曲目（含后续新入库曲目）全局生效。
  Future<bool> applyAiPaletteToSong({
    required String songPath,
    Uint8List? artworkBytes,
    List<SavedMeshPaletteScheme>? aiMeshSchemes,
    int selectedMeshIndex = 0,
    List<SavedBlendedPaletteScheme>? aiBlendedSchemes,
    int selectedBlendedIndex = 0,
    bool applyMesh = true,
    bool applyBlended = true,
  }) async {
    final shouldApplyMesh =
        applyMesh && aiMeshSchemes != null && aiMeshSchemes.isNotEmpty;
    final shouldApplyBlended =
        applyBlended && aiBlendedSchemes != null && aiBlendedSchemes.isNotEmpty;
    if (!shouldApplyMesh && !shouldApplyBlended) return false;

    await _ensureArtworkPalettesLoaded();
    final artworkHash = await _resolveSongArtworkHash(
      songPath,
      artworkBytes: artworkBytes,
    );
    if (artworkHash == null) return false;

    final currentProfile =
        _artworkPaletteProfiles[artworkHash] ?? const SongPaletteProfile();
    final updatedProfile = currentProfile.copyWith(
      meshActive: shouldApplyMesh
          ? PaletteChoice.ai
          : currentProfile.meshActive,
      aiMeshSchemes: shouldApplyMesh
          ? List<SavedMeshPaletteScheme>.unmodifiable(aiMeshSchemes)
          : currentProfile.aiMeshSchemes,
      activeAiMeshIndex: shouldApplyMesh
          ? selectedMeshIndex.clamp(0, aiMeshSchemes.length - 1)
          : currentProfile.activeAiMeshIndex,
      blendedActive: shouldApplyBlended
          ? PaletteChoice.ai
          : currentProfile.blendedActive,
      aiBlendedSchemes: shouldApplyBlended
          ? List<SavedBlendedPaletteScheme>.unmodifiable(aiBlendedSchemes)
          : currentProfile.aiBlendedSchemes,
      activeAiBlendedIndex: shouldApplyBlended
          ? selectedBlendedIndex.clamp(0, aiBlendedSchemes.length - 1)
          : currentProfile.activeAiBlendedIndex,
    );

    final blob = ThemeColorHelper.encodePaletteProfile(updatedProfile);
    await _db.upsertArtworkPalette(artworkHash, blob);
    _artworkPaletteProfiles[artworkHash] = updatedProfile;

    await _refreshCurrentIfMatchingArtwork(
      songPath: songPath,
      artworkHash: artworkHash,
    );
    notifyListeners();
    return true;
  }

  /// 按模式独立切换「算法配色」、「已保存的 AI 配色」与「手动自定义配色」，
  /// 持久化到封面 MD5 对应的 `artwork_palettes` 记录中，全局自动生效。
  Future<bool> applyPaletteChoicesToSong({
    required String songPath,
    Uint8List? artworkBytes,
    PaletteChoice? meshChoice,
    int? meshAiIndex,
    List<Color>? customMeshColors,
    PaletteChoice? blendedChoice,
    int? blendedAiIndex,
    BlendedPaletteColors? customBlendedColors,
  }) async {
    await _ensureArtworkPalettesLoaded();
    final artworkHash = await _resolveSongArtworkHash(
      songPath,
      artworkBytes: artworkBytes,
    );
    if (artworkHash == null) return false;

    final currentProfile =
        _artworkPaletteProfiles[artworkHash] ?? const SongPaletteProfile();
    final hasIncomingCustomMesh =
        customMeshColors != null && customMeshColors.length >= 4;
    final List<Color>? effectiveCustomMesh = hasIncomingCustomMesh
        ? List<Color>.unmodifiable(
            customMeshColors.take(4).map((c) => c.withAlpha(255)),
          )
        : currentProfile.customMeshColors;
    final BlendedPaletteColors? effectiveCustomBlended =
        customBlendedColors != null
        ? BlendedPaletteColors(
            landscapeNear: customBlendedColors.landscapeNear.withAlpha(255),
            landscapeFar: customBlendedColors.landscapeFar.withAlpha(255),
            portraitNear: customBlendedColors.portraitNear.withAlpha(255),
            portraitFar: customBlendedColors.portraitFar.withAlpha(255),
          )
        : currentProfile.customBlendedColors;

    final nextMeshActive = switch (meshChoice) {
      PaletteChoice.algorithm => PaletteChoice.algorithm,
      PaletteChoice.ai when currentProfile.hasAiMesh => PaletteChoice.ai,
      PaletteChoice.custom
          when effectiveCustomMesh != null && effectiveCustomMesh.length >= 4 =>
        PaletteChoice.custom,
      _ => currentProfile.meshActive,
    };
    final nextBlendedActive = switch (blendedChoice) {
      PaletteChoice.algorithm => PaletteChoice.algorithm,
      PaletteChoice.ai when currentProfile.hasAiBlended => PaletteChoice.ai,
      PaletteChoice.custom when effectiveCustomBlended != null =>
        PaletteChoice.custom,
      _ => currentProfile.blendedActive,
    };

    final nextMeshAiIndex = (meshAiIndex != null && currentProfile.hasAiMesh)
        ? meshAiIndex.clamp(0, currentProfile.aiMeshSchemes.length - 1)
        : currentProfile.activeAiMeshIndex;
    final nextBlendedAiIndex =
        (blendedAiIndex != null && currentProfile.hasAiBlended)
        ? blendedAiIndex.clamp(0, currentProfile.aiBlendedSchemes.length - 1)
        : currentProfile.activeAiBlendedIndex;

    final updatedProfile = currentProfile.copyWith(
      meshActive: nextMeshActive,
      activeAiMeshIndex: nextMeshAiIndex,
      blendedActive: nextBlendedActive,
      activeAiBlendedIndex: nextBlendedAiIndex,
      customMeshColors: effectiveCustomMesh,
      customBlendedColors: effectiveCustomBlended,
    );

    final blob = ThemeColorHelper.encodePaletteProfile(updatedProfile);
    await _db.upsertArtworkPalette(artworkHash, blob);
    _artworkPaletteProfiles[artworkHash] = updatedProfile;

    await _refreshCurrentIfMatchingArtwork(
      songPath: songPath,
      artworkHash: artworkHash,
    );
    notifyListeners();
    return true;
  }

  /// 重置封面配色方案。
  /// 若传入 [mode]，仅将对应模式切回算法配色且不丢弃已保存方案；
  /// 若未传入 [mode]，直接删除该封面在 `artwork_palettes` 中的记录，恢复纯净算法配色。
  Future<bool> resetSongThemeColorsToDefault({
    required String songPath,
    Uint8List? artworkBytes,
    PaletteBackgroundMode? mode,
  }) async {
    await _ensureArtworkPalettesLoaded();
    if (mode != null) {
      return applyPaletteChoicesToSong(
        songPath: songPath,
        artworkBytes: artworkBytes,
        meshChoice: mode == PaletteBackgroundMode.mesh
            ? PaletteChoice.algorithm
            : null,
        blendedChoice: mode == PaletteBackgroundMode.blended
            ? PaletteChoice.algorithm
            : null,
      );
    }

    final artworkHash = await _resolveSongArtworkHash(
      songPath,
      artworkBytes: artworkBytes,
    );
    if (artworkHash == null) return false;

    await _db.deleteArtworkPalette(artworkHash);
    _artworkPaletteProfiles.remove(artworkHash);

    await _refreshCurrentIfMatchingArtwork(
      songPath: songPath,
      artworkHash: artworkHash,
    );
    notifyListeners();
    return true;
  }

  Future<void> saveCurrentSongThemeColors(
    Map<String, Color> colors, {
    String? source,
  }) async {
    final current = currentMusic;
    if (current == null) return;
    final existingMetadata = await _db.getSongMetadata(current.path);
    final resolvedSource =
        source ??
        ThemeColorHelper.readPaletteSource(existingMetadata?.themeColorsBlob);

    final themeColorsBlob = ThemeColorHelper.colorsMapToBlob(
      colors,
      source: resolvedSource,
    );
    final updatedSong = current.copyWith(themeColorsBlob: themeColorsBlob);

    // 必须以数据库里的现成记录为基准做增量更新：insertOrUpdateSong 是整行写入，
    // 这里若重新构造一个 SongMetadata 而漏填字段，未列出的列（year、genres、
    // 音频规格、sourceFlags、albumArtist、fileRating 等）会被一并写成 null，
    // 表现为「播放一次后歌曲从所属年份分组里消失、播放页规格变空」。
    final baseMetadata = existingMetadata ??
        SongMetadata(
          path: updatedSong.path,
          title: updatedSong.title ?? updatedSong.displayName,
          album: updatedSong.album ?? 'Unknown',
          artist: updatedSong.artist ?? 'Unknown',
        );
    final updatedMetadata = baseMetadata.copyWith(
      id: updatedSong.id ?? baseMetadata.id,
      path: updatedSong.path,
      title: updatedSong.title ?? baseMetadata.title,
      album: updatedSong.album ?? baseMetadata.album,
      artist: updatedSong.artist ?? baseMetadata.artist,
      duration: updatedSong.durationMillis ?? baseMetadata.duration,
      artworkPath: updatedSong.artworkPath ?? baseMetadata.artworkPath,
      thumbnailPath: updatedSong.thumbnailPath ?? baseMetadata.thumbnailPath,
      artworkWidth: updatedSong.artworkWidth ?? baseMetadata.artworkWidth,
      artworkHeight: updatedSong.artworkHeight ?? baseMetadata.artworkHeight,
      trackNumber: updatedSong.trackNumber ?? baseMetadata.trackNumber,
      themeColorsBlob: themeColorsBlob,
      waveformBlob: updatedSong.waveformBlob,
      lastModifiedTime:
          updatedSong.lastModifiedTime ?? baseMetadata.lastModifiedTime,
      metadataTextScanned:
          baseMetadata.metadataTextScanned ?? updatedSong.lastModifiedTime,
      metadataImgScanned:
          baseMetadata.metadataImgScanned ?? updatedSong.lastModifiedTime,
    );

    _replaceQueueSongsByPath(current.path, updatedSong);

    _applyThemeColors(colors);
    await _db.insertOrUpdateSong(updatedMetadata);
    // 同 _resolveMetadataForPlayback：目录树只更新路径/主题色，不塞封面字节。
    // 这个函数每首「首次播放且还没算过主题色」的歌都会跑一次，是最主要的
    // 常驻点；播放侧要用的字节已经跟着 updatedSong 进了 currentMusic / 队列。
    _scannerService?.updateMetadataForPath(updatedMetadata);
    await _playlistService?.updateSongMetadataByPath(
      updatedMetadata,
      artworkBytes: updatedSong.artworkBytes,
    );
    notifyListeners();
  }

  Future<void> recomputeThemeColorsWithMaster({
    required String songPath,
    bool forceRecompute = false,
  }) async {
    if (_themePaletteRecomputeInProgressPath == songPath) {
      return;
    }

    final current = currentMusic;
    if (current == null || current.path != songPath) {
      return;
    }

    if (!forceRecompute &&
        ThemeColorHelper.isAiLockedPaletteBlob(current.themeColorsBlob)) {
      return;
    }

    _themePaletteRecomputeInProgressPath = songPath;
    try {
      final artworkThemeService = TrackArtworkThemeService(db: _db);
      final artworkTheme = await artworkThemeService.getTrackArtworkTheme(
        songPath,
        controller: _player,
        saveLargeArtwork: false,
        thumbnailSize: vynodyArtworkThumbnailSize,
        forceRecompute: forceRecompute,
      );

      if (currentMusic?.path != songPath ||
          artworkTheme == null ||
          artworkTheme.themeColorsBlob == null) {
        return;
      }

      if (!forceRecompute &&
          ThemeColorHelper.isAiLockedPaletteBlob(
            currentMusic?.themeColorsBlob,
          )) {
        return;
      }

      await saveCurrentSongThemeColors(
        ThemeColorHelper.blobToColors(artworkTheme.themeColorsBlob!),
        source: forceRecompute
            ? null
            : ThemeColorHelper.readPaletteSource(artworkTheme.themeColorsBlob),
      );
    } catch (e) {
      debugPrint('Error recomputing theme colors for $songPath: $e');
    } finally {
      if (_themePaletteRecomputeInProgressPath == songPath) {
        _themePaletteRecomputeInProgressPath = null;
      }
    }
  }

  Future<void> _updatePalette() async {
    final artworkBytes = currentMusic?.artworkBytes;
    final artworkPath =
        currentMusic?.artworkPath ?? currentMusic?.thumbnailPath;
    final themeColorsBlob = currentMusic?.themeColorsBlob;

    if (artworkBytes == null &&
        artworkPath == null &&
        themeColorsBlob == null) {
      _dynamicStartColor = null;
      _dynamicEndColor = null;
      _updateThemeColorsMap(const {});
      notifyListeners();
      return;
    }

    if (themeColorsBlob != null && themeColorsBlob.isNotEmpty) {
      final colorsMap = ThemeColorHelper.blobToColors(themeColorsBlob);
      // `_applyThemeColors` 内部已经套用定制配色并更新 `_dynamicStartColor` /
      // `_dynamicEndColor`，此处不得再用原始 `colorsMap` 将其覆盖。
      _applyThemeColors(colorsMap);
      notifyListeners();
      return;
    }

    final songPath = currentMusic?.path;
    if (songPath == null) return;

    final artworkThemeService = TrackArtworkThemeService(db: _db);
    final artworkTheme = await artworkThemeService.getTrackArtworkTheme(
      songPath,
      controller: _player,
      saveLargeArtwork: false,
      thumbnailSize: vynodyArtworkThumbnailSize,
    );

    final paletteBlob = artworkTheme?.themeColorsBlob;

    if (paletteBlob == null || paletteBlob.isEmpty) {
      _dynamicStartColor = null;
      _dynamicEndColor = null;
      _updateThemeColorsMap(const {});
      notifyListeners();
      return;
    }

    final colorsMap = ThemeColorHelper.blobToColors(paletteBlob);
    await saveCurrentSongThemeColors(colorsMap);
  }

  /// Synchronizes the currently playing song with the in-memory playback state.
  ///
  /// This method does not "scan" the file or rebuild the database. Its job is to:
  /// - make sure the current queue item reflects the newest `MusicFile` data
  /// - preserve any existing lyrics already attached to that song
  /// - hydrate artwork and theme colors if they are already available
  /// - push the current track metadata to Windows / Android integration layers
  /// - kick off lyrics loading when lyric mode is enabled
  ///
  /// In short: this is the "apply current song metadata to the player/UI" step
  /// that runs after a track becomes current.
  Future<void> _updateCurrentMetadata(MusicFile inputSong) async {
    _logPlaybackTrace(
      '_updateCurrentMetadata start -> input=${_debugSongLabel(inputSong)} '
      'currentBefore=${_debugSongLabel(currentMusic)}',
    );
    final song = await _resolveMetadataForPlayback(inputSong);
    final path = song.path;
    final isCurrentSong = currentMusic?.path == path;
    // Guard against async races:
    // if the queue has already moved on to another track, do not let this call
    // overwrite the newer song's state with stale metadata.
    if (isCurrentSong) {
      // Keep any existing lyrics that are already attached to the current item.
      // A normal metadata refresh should not wipe lyrics that were loaded or cached.
      final existingLyrics = currentMusic?.lyrics;
      final existingWaveform = currentMusic?.waveformBlob;
      final existingTheme = currentMusic?.themeColorsBlob;
      final existingArtwork = currentMusic?.artworkBytes;
      final mergedSong = song.copyWith(
        lyrics: song.lyrics ?? existingLyrics,
        waveformBlob: song.waveformBlob ?? existingWaveform,
        themeColorsBlob: song.themeColorsBlob ?? existingTheme,
        artworkBytes: song.artworkBytes ?? existingArtwork,
      );
      _replaceQueueSongsByPath(path, mergedSong);
      _logPlaybackTrace(
        '_updateCurrentMetadata queue replace -> currentIndex=$_currentIndex '
        'song=${_debugSongLabel(currentMusic)}',
      );
    } else {
      _logLyricsDebug(
        'metadata refresh ignored for stale song -> title="${song.displayName}" '
        'path="$path" currentPath="${currentMusic?.path}"',
      );
      return;
    }

    // Apply cached theme colors immediately so the UI can update without waiting
    // for the slower artwork/palette pipeline.
    final hasCachedThemeColors = song.themeColorsBlob != null;
    if (song.themeColorsBlob != null) {
      final colorsMap = ThemeColorHelper.blobToColors(song.themeColorsBlob!);
      _applyThemeColors(colorsMap);
    }

    // Hydrate artwork bytes asynchronously:
    // prefer the higher-quality file saved in the metadata database, then fall
    // back to embedded artwork inside the audio file.
    unawaited(() async {
      final swHydrate = Stopwatch()..start();
      _logPlaybackTrace(
        '_updateCurrentMetadata artwork hydrate scheduled -> '
        'song=${_debugSongLabel(song)}',
      );
      Uint8List? highResBytes;
      String? highResPath;
      String? thumbnailPath;

      final isRemote = RemoteMediaResolver.isRemoteUri(path);
      final dbMetadata = await _db.getSongMetadata(path);
      if (dbMetadata != null) {
        highResPath = dbMetadata.artworkPath;
        thumbnailPath = dbMetadata.thumbnailPath;
        if (highResPath != null && highResPath.trim().isNotEmpty && !isRemote) {
          try {
            if (await ScopedFileAccess.fileExists(highResPath)) {
              highResBytes = await ScopedFileAccess.readBytes(highResPath);
            }
          } catch (_) {}
        }
      }

      if (!isRemote) {
        final swDecode = Stopwatch()..start();
        highResBytes ??= await MetadataHelper.decodeEmbeddedArtwork(path);
        if (highResBytes != null) {
          debugPrint(
            '[PERF] _updateCurrentMetadata decodeEmbeddedArtwork took ${swDecode.elapsedMilliseconds}ms, size=${highResBytes.length} bytes',
          );
        }
      }

      // Fallback to thumbnail bytes if needed
      var usedThumbnailFallback = false;
      if (highResBytes == null && thumbnailPath != null) {
        try {
          final file = File(thumbnailPath); // scoped_file_access: allow-private-io
          if (await file.exists()) {
            highResBytes = await file.readAsBytes();
            usedThumbnailFallback = true;
          }
        } catch (_) {}
      }

      // If still missing for remote track, fetch via TrackArtworkThemeService
      if (highResBytes == null && isRemote) {
        try {
          final artworkThemeService = TrackArtworkThemeService(db: _db);
          final songMeta =
              dbMetadata ??
              SongMetadata(
                path: path,
                title: song.title ?? song.name,
                artist: song.artist ?? 'Unknown Artist',
                album: song.album ?? 'Unknown Album',
                artworkPath: song.artworkPath,
              );
          final artworkTheme = await artworkThemeService.getTrackArtworkTheme(
            path,
            controller: _player,
            saveLargeArtwork: false,
            existingMetadata: songMeta,
          );
          final resThumbnail = artworkTheme?.thumbnailPath;
          if (resThumbnail != null && File(resThumbnail).existsSync()) { // scoped_file_access: allow-private-io
            thumbnailPath = resThumbnail;
            highResBytes = await File(resThumbnail).readAsBytes(); // scoped_file_access: allow-private-io
            usedThumbnailFallback = true;
          }
        } catch (e) {
          debugPrint('AudioService: remote artwork hydrate error: $e');
        }
      }

      if (highResBytes == null && Platform.isAndroid && song.id != null) {
        try {
          final queryBytes = await MetadataHelper.safeQueryArtwork(
            song.id!,
            size: 800,
          );
          if (queryBytes != null && queryBytes.isNotEmpty) {
            highResBytes = queryBytes;
            unawaited(
              MetadataHelper.saveArtworkAndThumbnail(
                path,
                queryBytes,
                saveLarge: false,
              ).then((info) async {
                if (info != null) {
                  final db = MetadataDatabase();
                  final existingSong = await db.getSongMetadata(path);
                  if (existingSong != null) {
                    await db.insertOrUpdateSong(
                      existingSong.copyWith(
                        artworkPath: info['artworkPath'] as String?,
                        thumbnailPath: info['thumbnailPath'] as String?,
                        artworkWidth: info['width'] as int?,
                        artworkHeight: info['height'] as int?,
                        themeColorsBlob: info['themeColorsBlob'] as Uint8List?,
                      ),
                    );
                  }
                }
              }),
            );
          }
        } catch (e) {
          debugPrint(
            'AudioService: queryArtwork fallback error for ${song.id}: $e',
          );
        }
      }

      if (currentMusic?.path == path) {
        final current = currentMusic!;
        // 远程曲目拿不到 hi-res 封面时，这里会退化成「缩略图字节」（几十 KB）
        // 甚至 null。若当前已经有一份封面字节（例如服务器封面），不要用更差的
        // 来源覆盖它：两者内容不同，会让播放页背景的缓存 key 变两次，观感就是
        // 进播放页后背景连切两次。
        final existingArtwork = current.artworkBytes;
        final bool isDowngrade = highResBytes == null ||
            (usedThumbnailFallback &&
                existingArtwork != null &&
                highResBytes.length < existingArtwork.length);
        final appliedArtworkBytes =
            isDowngrade ? existingArtwork : highResBytes;
        final updatedSong = current.copyWith(
          artworkBytes: appliedArtworkBytes,
          artworkPath: highResPath,
          thumbnailPath: thumbnailPath,
        );
        _replaceQueueSongsByPath(path, updatedSong);

        notifyListeners();
        _logPlaybackTrace(
          '_updateCurrentMetadata artwork hydrate applied -> '
          'current=${_debugSongLabel(currentMusic)}',
        );

        _windowsIntegration?.updateMetadata(updatedSong);
        _androidIntegration?.updateMetadata(updatedSong);
        _darwinIntegration?.updateMetadata(updatedSong);
        _linuxIntegration?.updateMetadata(updatedSong);

        // If we already have cached theme colors from the database, keep them
        // as the final source of truth to avoid a second visual color change.
        if (!hasCachedThemeColors) {
          final swPalette = Stopwatch()..start();
          await _updatePalette();
          debugPrint(
            '[PERF] _updateCurrentMetadata _updatePalette took ${swPalette.elapsedMilliseconds}ms',
          );
        }
      }
      debugPrint(
        '[PERF] _updateCurrentMetadata artwork hydrate TOTAL took ${swHydrate.elapsedMilliseconds}ms',
      );
    }());

    // Prefer the latest current queue item here rather than the async input
    // snapshot. A lyrics fetch can complete while metadata refresh is still in
    // flight, and the queue entry may already contain the freshly attached
    // lyrics even if `song` was captured earlier without them.
    // 当前曲目已带歌词时直接恢复；其余交给下面的统一入口决定
    // 是走本地缓存还是分层查询，避免这里和入口各写一套判定。
    final latestCurrentSong = currentMusic ?? song;
    final songLyrics = latestCurrentSong.lyrics;
    if (!isLyricsNeeded) {
      _lyricsController.clearState(preserveTaskState: true);
    } else if (songLyrics != null) {
      _lyricsController.restoreFromSongLyrics(latestCurrentSong);
    } else {
      _lyricsController.clearState(preserveTaskState: true);
    }

    notifyListeners();
    _logPlaybackTrace(
      '_updateCurrentMetadata end -> current=${_debugSongLabel(currentMusic)} '
      'queueIndex=$_currentIndex',
    );

    // Fallback palette refresh:
    // if artwork bytes/path are still missing here, keep the UI color state in
    // sync with whatever is currently available.
    if (!hasCachedThemeColors &&
        currentMusic?.artworkBytes == null &&
        currentMusic?.artworkPath == null) {
      await _updatePalette();
    }

    // Propagate the current track to platform integrations so Windows media
    // controls / Android notification UI stay in sync with playback.
    _windowsIntegration?.updateMetadata(song);
    _androidIntegration?.updateMetadata(song);
    _darwinIntegration?.updateMetadata(song);
    _linuxIntegration?.updateMetadata(song);

    // Trigger lyric loading only when lyric mode / desktop lyric is active and we still do not
    // have lyrics for this track. 统一入口内部先看队列内存、再看本地缓存，
    // 最后才走分层查询，同一首歌重复触发是幂等的。
    if (isLyricsNeeded && !hasLyrics) {
      if (_lyricsController.isLyricsGenerationForSong(song.path)) {
        _logLyricsDebug(
          'post-metadata fetch skipped because lyrics generation is active '
          '-> title="${song.displayName}"',
        );
      } else {
        _logLyricsDebug(
          'post-metadata ensure -> title="${song.displayName}" '
          'duration=$_duration hasLyrics=$hasLyrics loading=$isLyricsLoading',
        );
        unawaited(_lyricsController.ensureLyricsForSong(latestCurrentSong));
      }
    }

    notifyListeners();
  }

  void _cacheSongDuration(String path, int durationMillis) {
    final currentSong = currentMusic;
    if (currentSong == null || currentSong.path != path) return;
    if (currentSong.durationMillis == durationMillis) return;

    _replaceQueueSongsByPath(
      path,
      currentSong.copyWith(durationMillis: durationMillis),
    );
    notifyListeners();
  }

  void _handleRemoteTrackCacheReady(String cacheKey, File file) {
    unawaited(() async {
      String? virtualUri;
      try {
        final storage = await ref.read(remoteServerStorageProvider.future);
        virtualUri = RemoteMediaResolver.uriFromCacheKey(cacheKey, storage);
        if (virtualUri == null || virtualUri.isEmpty) return;

        debugPrint(
          '[AudioService] Remote track cached on disk: $virtualUri (${file.path})',
        );
        final result = await MetadataHelper.processRemoteCachedMetadata(
          virtualUri,
          file.path,
          generateThumbnail: true,
        );
        if (result == null) return;
        final meta = result.$1;
        final artworkBytes = result.$2;

        Uint8List? newWaveformBlob;
        if (settingsService.isWaveformProgressBarEnabled) {
          try {
            final wfResult = await _waveformService.getWaveformData(
              path: virtualUri,
              expectedChunks: settingsService.waveformChunks,
              sampleStride: settingsService.sampleStride,
              localFilePath: file.path,
            );
            if (wfResult.waveformBlob != null) {
              newWaveformBlob = wfResult.waveformBlob;
              MusicFile.invalidateWaveformCache(virtualUri);
            }
          } catch (e) {
            debugPrint(
              '[AudioService] Failed to generate waveform for cached file $virtualUri: $e',
            );
          }
        }

        bool queueModified = false;
        final decodedVirtualUri = safeDecodeUri(virtualUri);
        for (final track in _player.playlist.items) {
          final queuePath = track.id;
          if (queuePath == virtualUri ||
              safeDecodeUri(queuePath) == decodedVirtualUri) {
            final existing = _musicFileForTrack(track);
            if (existing != null) {
              final updated = existing.copyWith(
                title: meta.title.isNotEmpty ? meta.title : existing.title,
                artist:
                    (meta.artist.isNotEmpty && meta.artist != 'Unknown Artist')
                    ? meta.artist
                    : existing.artist,
                album: (meta.album.isNotEmpty && meta.album != 'Unknown Album')
                    ? meta.album
                    : existing.album,
                trackNumber: meta.trackNumber ?? existing.trackNumber,
                durationMillis: meta.duration ?? existing.durationMillis,
                thumbnailPath: meta.thumbnailPath ?? existing.thumbnailPath,
                artworkPath: meta.artworkPath ?? existing.artworkPath,
                artworkWidth: meta.artworkWidth ?? existing.artworkWidth,
                artworkHeight: meta.artworkHeight ?? existing.artworkHeight,
                themeColorsBlob:
                    meta.themeColorsBlob ?? existing.themeColorsBlob,
                artworkBytes: artworkBytes ?? existing.artworkBytes,
                waveformBlob: newWaveformBlob ?? existing.waveformBlob,
              );
              _replaceQueueSongsByPath(queuePath, updated);
              queueModified = true;
            }
          }
        }

        final currentPath = currentMusic?.path;
        if ((currentPath == virtualUri ||
                (currentPath != null &&
                    safeDecodeUri(currentPath) == decodedVirtualUri))) {
          final updatedCurrent = currentMusic;
          if (updatedCurrent != null) {
            _windowsIntegration?.updateMetadata(updatedCurrent);
            _androidIntegration?.updateMetadata(updatedCurrent);
            _darwinIntegration?.updateMetadata(updatedCurrent);
            _linuxIntegration?.updateMetadata(updatedCurrent);
          }
          if (meta.themeColorsBlob != null) {
            final colorsMap = ThemeColorHelper.blobToColors(
              meta.themeColorsBlob!,
            );
            _applyThemeColors(colorsMap);
          }
          if (newWaveformBlob != null) {
            unawaited(_refreshCurrentWaveform());
          }
        }

        if (queueModified) {
          notifyListeners();
        }
      } catch (e) {
        debugPrint(
          '[AudioService] Failed to process cached remote metadata for ${virtualUri ?? cacheKey}: $e',
        );
      }
    }());
  }

  void _logLyricsDebug(String message) {
    if (!kDebugMode) return;
    // debugPrint('[AudioService][Lyrics] $message');
  }

  String _debugSongLabel(MusicFile? song) {
    if (song == null) return 'null';
    return '${song.displayName} | path=${song.path} | idx=$_currentIndex | '
        'artBytes=${song.artworkBytes?.length ?? 0} | '
        'artPath=${song.artworkPath ?? '-'} | '
        'thumb=${song.thumbnailPath ?? '-'}';
  }

  void _logPlaybackTrace(String message) {
    if (!kDebugMode) return;
    // debugPrint('[AudioService][Trace] $message');
  }

  Future<MusicFile> _buildMusicFileFromPath(
    String path, {
    required String name,
    int? id,
    String? mediaUri,
  }) async {
    if (RemoteMediaResolver.isRemoteUri(path)) {
      return MusicFile(path: path, name: name, id: id, mediaUri: mediaUri);
    }
    final resolved = await MetadataHelper.loadMetadataForPlayback(
      path,
      generateThumbnail: false,
    );
    final metadata = resolved?.$1;
    final artworkBytes = resolved?.$2;

    return MusicFile(
      path: path,
      name: name,
      title: metadata?.title,
      artist: metadata?.artist,
      album: metadata?.album,
      trackNumber: metadata?.trackNumber,
      durationMillis: metadata?.duration,
      thumbnailPath: metadata?.thumbnailPath,
      artworkPath: metadata?.artworkPath,
      artworkWidth: metadata?.artworkWidth,
      artworkHeight: metadata?.artworkHeight,
      themeColorsBlob: metadata?.themeColorsBlob,
      artworkBytes: artworkBytes,
      lastModifiedTime: metadata?.lastModifiedTime,
      id: id,
      mediaUri: mediaUri,
    );
  }

  Future<void> _playQueueTracks({
    required List<MusicFile> songs,
    required int startIndex,
    bool clearPlayerQueue = true,
    bool startBackgroundProcessing = true,
  }) async {
    if (songs.isEmpty) return;

    final safeIndex = startIndex.clamp(0, songs.length - 1);
    final tracks = songs.map(_audioTrackForSong).toList(growable: false);
    final activeId = _player.playlist.activePlaylistId ?? _player.playlist.queuePlaylistId;
    // 换队列与定位当前项必须一次完成：拆成 updatePlaylistTracks + playByIndex
    // 两步时，若当前曲目不在新列表里，currentMusic 会短暂为 null（~100ms），
    // 收起态的浮动 Dock 会据此判定「没有 Mini 播放器」而重播一次展开/收起动画。
    await _player.playlist.replaceActiveTracksAndSelect(
      activeId,
      tracks,
      startIndex: safeIndex,
    );

    final current = currentMusic;
    if (current != null) {
      await _syncCurrentPlaybackSong(current);
      if (startBackgroundProcessing) {
        _startQueueBackgroundProcessing(priorityPath: current.path);
      }
    }
    await _player.player.setVolume(_volume / 100.0);
  }

  Future<void> playFile(
    String path,
    String name, {
    int? id,
    String? mediaUri,
    bool append = false,
    int? insertIndex,
  }) async {
    _vinyl?._release();
    if (!await _songExists(path)) {
      setSongMissingStateByPath(path, true);
      _showMissingSongNotice(skipped: false);
      return;
    }

    // 1. 设置正在切换状态
    _isTransitioning = true;
    notifyListeners();

    try {
      final song = await _buildMusicFileFromPath(
        path,
        name: name,
        id: id,
        mediaUri: mediaUri,
      );
      final track = _audioTrackForSong(song);

      if (!append || _queue.isEmpty) {
        _currentSource = null;
        await _player.playlist.clear();
        await _player.playlist.addTracks([track]);
        await _player.playlist.playByIndex(0);
        _recordUserTrackSwitch();
      } else {
        final existingIndex = _queue.indexWhere((s) => s.path == song.path);
        if (existingIndex >= 0) {
          await _player.playlist.playByIndex(existingIndex);
          _position = Duration.zero;
          _resetPlaybackTrackingForSong(_queue[existingIndex]);
          await _syncCurrentPlaybackSong(_queue[existingIndex]);
          await _player.player.setVolume(_volume / 100.0);
          _startQueueBackgroundProcessing(priorityPath: song.path);
          _recordUserTrackSwitch();
          return;
        }

        final targetIndex =
            (insertIndex == null ||
                insertIndex < 0 ||
                insertIndex > _queue.length)
            ? _queue.length
            : insertIndex;

        await _player.playlist.insertTrack(targetIndex, track);
        await _player.playlist.playByIndex(targetIndex);

        _position = Duration.zero;
        _resetPlaybackTrackingForSong(song);
        await _syncCurrentPlaybackSong(song);
        await _player.player.setVolume(_volume / 100.0);
        _startQueueBackgroundProcessing(priorityPath: song.path);
        _recordUserTrackSwitch();
      }
    } finally {
      _isTransitioning = false;
      notifyListeners();
      _sessionFileDirty = true;
      unawaited(_persistPlaybackSession());
    }
  }

  /// 播放选定的一组歌曲（歌单），由 UI 触发（如点击文件夹中的一首歌）。
  Future<void> playPlaylist(
    List<MusicFile> songs, {
    int initialIndex = 0,
    PlaybackSource? source,
    PlaybackReason reason = PlaybackReason.user,
  }) async {
    if (songs.isEmpty) return;
    if (!identical(_vinyl?._source, source)) _vinyl?._release();
    final safeIndex = initialIndex.clamp(0, songs.length - 1);

    // 如果当前已载入该歌单/来源，直接通过 playAtIndex 快速切换，命中预缓存并避免重置队列
    if (_currentSource != null &&
        source != null &&
        _currentSource == source &&
        _queue.length == songs.length &&
        safeIndex < _queue.length &&
        _queue[safeIndex].path == songs[safeIndex].path) {
      await playAtIndex(safeIndex, reason: reason);
      return;
    }

    _currentSource = source;

    // 1. 同步设置正在切换状态与播放队列并通知 UI
    _isTransitioning = true;
    _queueProcessor.pause();
    _scannerService?.pauseBackgroundTasks();

    _position = Duration.zero;
    _resetPlaybackTrackingForSong(songs[safeIndex]);
    notifyListeners();

    if (!await _songExists(songs[safeIndex].path)) {
      setSongMissingStateByPath(songs[safeIndex].path, true);
      _showMissingSongNotice(skipped: false);
      _isTransitioning = false;
      _queueProcessor.resume();
      _scannerService?.resumeBackgroundTasks();
      notifyListeners();
      return;
    }

    try {
      final current = songs[safeIndex];

      await _playQueueTracks(
        songs: songs,
        startIndex: safeIndex,
        clearPlayerQueue: true,
        startBackgroundProcessing: true,
      );
      if (reason == PlaybackReason.user) {
        _recordUserTrackSwitch();
      }

      await _prepareCurrentPlaybackArtwork(current);
      _sessionFileDirty = true;
      unawaited(_persistPlaybackSession());
    } catch (e) {
      debugPrint('AudioService: failed to start playlist playback: $e');
    } finally {
      _isTransitioning = false;
      _queueProcessor.resume();
      _scannerService?.resumeBackgroundTasks();
      notifyListeners();
    }
  }

  Future<void> addToPlaylist(List<MusicFile> songs) async {
    if (songs.isEmpty) return;

    final bool wasEmpty = _queue.isEmpty;
    final tracks = songs.map(_audioTrackForSong).toList(growable: false);

    if (wasEmpty) {
      await _playQueueTracks(
        songs: songs,
        startIndex: 0,
        clearPlayerQueue: true,
      );
      _recordUserTrackSwitch();
      notifyListeners();
      _sessionFileDirty = true;
      unawaited(_persistPlaybackSession());
      return;
    }

    await _player.playlist.addTracks(tracks);
    _startQueueBackgroundProcessing();
    notifyListeners();
    _sessionFileDirty = true;
    unawaited(_persistPlaybackSession());
  }

  /// Append songs to the end of the playback queue without changing the
  /// currently playing song.
  Future<void> appendToQueue(List<MusicFile> songs) async {
    if (songs.isEmpty) return;

    final tracks = songs.map(_audioTrackForSong).toList(growable: false);
    await _player.playlist.addTracks(tracks);

    _startQueueBackgroundProcessing();
    notifyListeners();
    _sessionFileDirty = true;
    unawaited(_persistPlaybackSession());
  }

  /// Insert songs into the playback queue at a specific index.
  ///
  /// The current track keeps playing, and the current index is shifted forward
  /// when the insertion happens before it.
  Future<void> insertIntoQueueAt(int index, List<MusicFile> songs) async {
    if (songs.isEmpty) return;

    final insertAt = index.clamp(0, _queue.length).toInt();
    if (insertAt >= _queue.length) {
      await appendToQueue(songs);
      return;
    }

    final tracks = songs.map(_audioTrackForSong).toList(growable: false);
    await _player.playlist.insertTracks(insertAt, tracks);

    _startQueueBackgroundProcessing(priorityPath: currentMusic?.path);
    notifyListeners();
    _sessionFileDirty = true;
    unawaited(_persistPlaybackSession());
  }

  @visibleForTesting
  static Future<AudioDetails> resolveRemoteAudioDetails({
    required String path,
    required AudioStreamCacheManager streamCacheManager,
    required Future<AudioDetails> Function({
      required String path,
      String? fallbackMediaUri,
    }) engineGetAudioDetails,
    String? fallbackMediaUri,
  }) async {
    final info = RemoteMediaResolver.parseUri(path);
    if (info != null) {
      final cacheKey = '${info.serverId}:${info.trackIdOrPath}';
      final isCached = await streamCacheManager.isTrackCached(cacheKey);
      if (isCached) {
        final cacheFile = await streamCacheManager.getCacheFile(cacheKey);
        if (await cacheFile.exists()) {
          return engineGetAudioDetails(
            path: cacheFile.path,
            fallbackMediaUri: fallbackMediaUri ?? path,
          );
        }
      }
    }
    throw StateError('Remote audio track is not cached locally yet: $path');
  }

  Future<AudioDetails> getAudioDetails({
    required String path,
    String? fallbackMediaUri,
    bool forceRefresh = false,
    int? lastModifiedTime,
    int? fileSize,
  }) async {
    if (!forceRefresh) {
      final cached = getCachedAudioDetails(
        path,
        lastModifiedTime: lastModifiedTime,
        fileSize: fileSize,
      );
      if (cached != null) return cached;
    }

    if (RemoteMediaResolver.isRemoteUri(path)) {
      final details = await resolveRemoteAudioDetails(
        path: path,
        streamCacheManager: _player.streamCacheManager,
        engineGetAudioDetails: _player.engine.getAudioDetails,
        fallbackMediaUri: fallbackMediaUri,
      );
      setCachedAudioDetails(
        path,
        details,
        lastModifiedTime: lastModifiedTime,
        fileSize: fileSize,
      );
      return details;
    }

    int? mtime = lastModifiedTime;
    int? size = fileSize;
    if (mtime == null || size == null) {
      try {
        final fileStat = await ScopedFileAccess.stat(path);
        if (fileStat != null && fileStat.exists) {
          mtime ??= fileStat.lastModified?.millisecondsSinceEpoch;
          size ??= fileStat.size;
        }
      } catch (_) {}
    }
    final details = await ScopedFileAccess.withNativeTarget(path, (
      nativeTarget,
    ) {
      return _player.engine.getAudioDetails(
        path: nativeTarget.target,
        fallbackMediaUri: fallbackMediaUri,
      );
    });
    setCachedAudioDetails(
      path,
      details,
      lastModifiedTime: mtime,
      fileSize: size,
    );
    return details;
  }

  Future<void> enqueueNext(List<MusicFile> songs) async {
    if (songs.isEmpty) return;

    if (_queue.isEmpty) {
      await playPlaylist(songs);
      return;
    }

    final insertAt = (_currentIndex >= 0 && _currentIndex < _queue.length)
        ? _currentIndex + 1
        : _queue.length;

    final tracks = songs.map(_audioTrackForSong).toList(growable: false);
    await _player.playlist.insertTracks(insertAt, tracks);

    _startQueueBackgroundProcessing(priorityPath: currentMusic?.path);
    notifyListeners();
    _sessionFileDirty = true;
    unawaited(_persistPlaybackSession());
  }

  Future<void> removeFromPlaylist(int index) async {
    if (index >= 0 && index < _queue.length) {
      await _player.playlist.removeTrackAt(index);
      _startQueueBackgroundProcessing();
      notifyListeners();
      _sessionFileDirty = true;
      unawaited(_persistPlaybackSession());
    }
  }

  Future<void> removeTracksAt(Iterable<int> indices) async {
    final sortedIndices = indices.toSet().toList()..sort();
    if (sortedIndices.isEmpty) return;

    for (int i = sortedIndices.length - 1; i >= 0; i--) {
      final index = sortedIndices[i];
      if (index >= 0 && index < _queue.length) {
        await _player.playlist.removeTrackAt(index);
      }
    }

    _startQueueBackgroundProcessing();
    notifyListeners();
    _sessionFileDirty = true;
    unawaited(_persistPlaybackSession());
  }

  bool _isSongUnderRoot(String songPath, String rootPath) {
    if (RemoteMediaResolver.isRemoteUri(songPath) ||
        RemoteMediaResolver.isRemoteUri(rootPath)) {
      final normalizedSong = songPath.toLowerCase();
      final normalizedRoot = rootPath.toLowerCase();
      return normalizedSong.startsWith(normalizedRoot);
    }
    return ScannerPathUtils.pathContains(rootPath, songPath);
  }

  Future<void> purgeSongsFromQueue({
    Iterable<String>? paths,
    Iterable<String>? rootPaths,
  }) async {
    if (_queue.isEmpty) return;
    final pathSet = paths != null && paths.isNotEmpty
        ? paths.map(ScannerPathUtils.normalizePath).toSet()
        : const <String>{};
    final roots = rootPaths != null && rootPaths.isNotEmpty
        ? rootPaths.map(ScannerPathUtils.normalizePath).toList()
        : const <String>[];

    if (pathSet.isEmpty && roots.isEmpty) return;

    bool shouldRemove(AudioTrack track) {
      final normPath = ScannerPathUtils.normalizePath(track.uri);
      if (pathSet.contains(normPath)) return true;
      for (final root in roots) {
        if (_isSongUnderRoot(track.uri, root)) return true;
      }
      return false;
    }

    await _player.playlist.removeTracksWhere(shouldRemove);
    _startQueueBackgroundProcessing();
    notifyListeners();
    _sessionFileDirty = true;
    unawaited(_persistPlaybackSession());
  }

  Future<void> clearPlaylist() async {
    _vinyl?._release();
    _cancelSleepTimer(notify: false);
    _currentSource = null;
    _resetPlaybackTrackingForSong(null);

    await _player.playlist.clear();
    await _player.clearPlayback();
    // 队列清空后没有任何曲目在播，播放名下累积的 scope 一并归还，
    // 否则一整个会话里听过的每首歌都会一直占着一份系统授权。
    if (Platform.isIOS || Platform.isMacOS) {
      await ScopedFileAccess.releaseHolder(
        ScopedAccessHolder.playback,
      );
    }
    _duration = Duration.zero;
    _position = Duration.zero;
    _isPlaying = false;
    notifyListeners();
    _sessionFileDirty = true;
    unawaited(_persistPlaybackSession());
  }

  Future<void> _handleQueueFinished({
    PlaybackReason reason = PlaybackReason.autoNext,
  }) async {
    if (_isHandlingQueueFinished) return;
    _isHandlingQueueFinished = true;
    _lastActionNext = true;

    try {
      final source = _currentSource;
      if (source == null) {
        debugPrint(
          '[AudioService] _handleQueueFinished: currentSource is null',
        );
        return;
      }

      debugPrint(
        '[AudioService] _handleQueueFinished: type=${source.type} id=${source.id}',
      );

      switch (source.type) {
        case PlaybackSourceType.playlist:
          final list = _playlistService?.playlists ?? [];
          final playableList = list.where((p) => p.songs.isNotEmpty).toList();
          if (playableList.isEmpty) return;
          int idx = playableList.indexWhere((p) => p.id == source.id);
          if (idx == -1) {
            idx = 0;
          } else {
            idx = (idx + 1) % playableList.length;
          }
          final nextPlaylist = playableList[idx];
          await playPlaylist(
            nextPlaylist.songs,
            source: PlaybackSource(
              type: PlaybackSourceType.playlist,
              id: nextPlaylist.id,
              name: nextPlaylist.name,
            ),
            reason: reason,
          );
          break;

        case PlaybackSourceType.folder:
          if (_scannerService == null) return;
          final nextFolder = _scannerService!.findNextFolderWithMusic(
            source.id,
          );
          if (nextFolder == null || nextFolder.allSongs.isEmpty) return;
          await playPlaylist(
            nextFolder.allSongs,
            source: PlaybackSource(
              type: PlaybackSourceType.folder,
              id: nextFolder.path,
              name: nextFolder.name,
            ),
            reason: reason,
          );
          break;

        case PlaybackSourceType.album:
          final allSongs = await _db.getAllSongMetadata();
          final albums = buildAlbumSummaries(allSongs);
          final playableAlbums = albums
              .where((a) => a.songs.isNotEmpty)
              .toList();
          if (playableAlbums.isEmpty) return;
          int idx = playableAlbums.indexWhere((a) => a.id == source.id);
          if (idx == -1) {
            idx = 0;
          } else {
            idx = (idx + 1) % playableAlbums.length;
          }
          final nextAlbum = playableAlbums[idx];
          await playPlaylist(
            nextAlbum.songs,
            source: PlaybackSource(
              type: PlaybackSourceType.album,
              id: nextAlbum.id,
              name: nextAlbum.title,
            ),
            reason: reason,
          );
          break;

        case PlaybackSourceType.artist:
          final repository = ArtistLibraryRepository(database: _db);
          final artists = await repository.watchArtistSummaries().first;
          final playableArtists = artists
              .where((a) => a.songs.isNotEmpty)
              .toList();
          if (playableArtists.isEmpty) return;
          int idx = playableArtists.indexWhere((a) => a.queryKey == source.id);
          if (idx == -1) {
            idx = 0;
          } else {
            idx = (idx + 1) % playableArtists.length;
          }
          final nextArtist = playableArtists[idx];
          await playPlaylist(
            nextArtist.songs,
            source: PlaybackSource(
              type: PlaybackSourceType.artist,
              id: nextArtist.queryKey,
              name: nextArtist.name,
            ),
            reason: reason,
          );
          break;
        case PlaybackSourceType.genre:
          break;
        case PlaybackSourceType.year:
          break;
      }
    } catch (e) {
      debugPrint('[AudioService] Error handling queue finished: $e');
    } finally {
      _isHandlingQueueFinished = false;
    }
  }

  Future<void> next({PlaybackReason reason = PlaybackReason.user}) async {
    debugPrint(
      '[AudioService] next() called | position=${_position.inSeconds}s '
      '(${_position.inMilliseconds}ms), transitioning=$_isTransitioning, '
      'queueLength=${_queue.length}, currentMusic=${_debugSongLabel(currentMusic)}, reason=$reason',
    );
    if (_isTransitioning) return;
    if (_queue.isEmpty) return;

    _isTransitioning = true;
    _lastActionNext = true;
    _logPlaybackTrace(
      'next() start | current=${_debugSongLabel(currentMusic)} '
      'transitioning=$_isTransitioning',
    );
    notifyListeners();

    try {
      if (_playbackMode == AppPlaybackMode.autoQueueLoop &&
          !_player.playlist.hasNext) {
        await _handleQueueFinished(reason: reason);
        return;
      }

      final success = await _player.playlist.playNext(reason: reason);
      if (success && currentMusic != null) {
        final song = currentMusic!;
        _position = Duration.zero;
        _resetPlaybackTrackingForSong(song);
        await _syncCurrentPlaybackSong(song);
        _startQueueBackgroundProcessing(priorityPath: song.path);
        if (reason == PlaybackReason.user) {
          _recordUserTrackSwitch();
        }
      } else {
        if (_playbackMode == AppPlaybackMode.autoQueueLoop) {
          await _handleQueueFinished(reason: reason);
        } else {
          await _player.player.pause(bypassGuard: true);
          _isPlaying = false;
          _duration = Duration.zero;
          _position = Duration.zero;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('[AudioService] next() error: $e');
      _isPlaying = false;
      _duration = Duration.zero;
      _position = Duration.zero;
      notifyListeners();
    } finally {
      _isTransitioning = false;
      _logPlaybackTrace(
        'next() end | current=${_debugSongLabel(currentMusic)} '
        'transitioning=$_isTransitioning',
      );
      notifyListeners();
      if (isRandomMode) {
        _sessionFileDirty = true;
        unawaited(_persistPlaybackSession());
      } else {
        unawaited(_persistPlaybackHead());
      }
    }
  }

  Future<void> playAtIndex(
    int index, {
    PlaybackReason reason = PlaybackReason.user,
  }) async {
    if (index < 0 || index >= _queue.length) return;
    if (!await _songExists(_queue[index].path)) {
      setSongMissingStateByPath(_queue[index].path, true);
      _showMissingSongNotice(skipped: false);
      return;
    }
    if (_isTransitioning) return;
    if (index == _currentIndex && _isPlaying) return;

    _isTransitioning = true;
    _lastActionNext = (index > _currentIndex);
    _logPlaybackTrace(
      'playAtIndex($index) start | current=${_debugSongLabel(currentMusic)} '
      'transitioning=$_isTransitioning',
    );
    notifyListeners();
    try {
      final success = await _player.playlist.playByIndex(index);
      if (success && currentMusic != null) {
        final actualSong = currentMusic!;
        _position = Duration.zero;
        _resetPlaybackTrackingForSong(actualSong);
        await _syncCurrentPlaybackSong(actualSong);
        _startQueueBackgroundProcessing(priorityPath: actualSong.path);
        if (reason == PlaybackReason.user) {
          _recordUserTrackSwitch();
        }
      } else {
        _isPlaying = false;
        _position = Duration.zero;
        _duration = Duration.zero;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[AudioService] playAtIndex($index) error: $e');
      _isPlaying = false;
      _position = Duration.zero;
      _duration = Duration.zero;
      notifyListeners();
    } finally {
      _isTransitioning = false;
      _logPlaybackTrace(
        'playAtIndex($index) end | current=${_debugSongLabel(currentMusic)} '
        'transitioning=$_isTransitioning',
      );
      notifyListeners();
      if (isRandomMode) {
        _sessionFileDirty = true;
        unawaited(_persistPlaybackSession());
      } else {
        unawaited(_persistPlaybackHead());
      }
    }
  }

  Future<void> _handleQueuePrevious({
    PlaybackReason reason = PlaybackReason.user,
  }) async {
    if (_isHandlingQueueFinished) return;
    _isHandlingQueueFinished = true;

    try {
      final source = _currentSource;
      if (source == null) {
        debugPrint(
          '[AudioService] _handleQueuePrevious: currentSource is null',
        );
        return;
      }

      debugPrint(
        '[AudioService] _handleQueuePrevious: type=${source.type} id=${source.id}',
      );

      switch (source.type) {
        case PlaybackSourceType.playlist:
          final list = _playlistService?.playlists ?? [];
          final playableList = list.where((p) => p.songs.isNotEmpty).toList();
          if (playableList.isEmpty) return;
          int idx = playableList.indexWhere((p) => p.id == source.id);
          if (idx == -1) {
            idx = playableList.length - 1;
          } else {
            idx = (idx - 1 + playableList.length) % playableList.length;
          }
          final nextPlaylist = playableList[idx];
          await playPlaylist(
            nextPlaylist.songs,
            initialIndex: nextPlaylist.songs.length - 1,
            source: PlaybackSource(
              type: PlaybackSourceType.playlist,
              id: nextPlaylist.id,
              name: nextPlaylist.name,
            ),
            reason: reason,
          );
          break;

        case PlaybackSourceType.folder:
          if (_scannerService == null) return;
          final nextFolder = _scannerService!.findPreviousFolderWithMusic(
            source.id,
          );
          if (nextFolder == null || nextFolder.allSongs.isEmpty) return;
          await playPlaylist(
            nextFolder.allSongs,
            initialIndex: nextFolder.allSongs.length - 1,
            source: PlaybackSource(
              type: PlaybackSourceType.folder,
              id: nextFolder.path,
              name: nextFolder.name,
            ),
            reason: reason,
          );
          break;

        case PlaybackSourceType.album:
          final allSongs = await _db.getAllSongMetadata();
          final albums = buildAlbumSummaries(allSongs);
          final playableAlbums = albums
              .where((a) => a.songs.isNotEmpty)
              .toList();
          if (playableAlbums.isEmpty) return;
          int idx = playableAlbums.indexWhere((a) => a.id == source.id);
          if (idx == -1) {
            idx = playableAlbums.length - 1;
          } else {
            idx = (idx - 1 + playableAlbums.length) % playableAlbums.length;
          }
          final nextAlbum = playableAlbums[idx];
          await playPlaylist(
            nextAlbum.songs,
            initialIndex: nextAlbum.songs.length - 1,
            source: PlaybackSource(
              type: PlaybackSourceType.album,
              id: nextAlbum.id,
              name: nextAlbum.title,
            ),
            reason: reason,
          );
          break;

        case PlaybackSourceType.artist:
          final repository = ArtistLibraryRepository(database: _db);
          final artists = await repository.watchArtistSummaries().first;
          final playableArtists = artists
              .where((a) => a.songs.isNotEmpty)
              .toList();
          if (playableArtists.isEmpty) return;
          int idx = playableArtists.indexWhere((a) => a.queryKey == source.id);
          if (idx == -1) {
            idx = playableArtists.length - 1;
          } else {
            idx = (idx - 1 + playableArtists.length) % playableArtists.length;
          }
          final nextArtist = playableArtists[idx];
          await playPlaylist(
            nextArtist.songs,
            initialIndex: nextArtist.songs.length - 1,
            source: PlaybackSource(
              type: PlaybackSourceType.artist,
              id: nextArtist.queryKey,
              name: nextArtist.name,
            ),
            reason: reason,
          );
          break;
        case PlaybackSourceType.genre:
          break;
        case PlaybackSourceType.year:
          break;
      }
    } catch (e) {
      debugPrint('[AudioService] Error handling queue previous: $e');
    } finally {
      _isHandlingQueueFinished = false;
    }
  }

  Future<void> previous({PlaybackReason reason = PlaybackReason.user}) async {
    debugPrint(
      '[AudioService] previous() called | position=${_position.inSeconds}s '
      '(${_position.inMilliseconds}ms), transitioning=$_isTransitioning, '
      'queueLength=${_queue.length}, currentMusic=${_debugSongLabel(currentMusic)}, reason=$reason',
    );
    if (_isTransitioning) return;
    if (_queue.isEmpty) return;

    if (settingsService.rewindToStartOnPrevious && _position.inSeconds >= 3) {
      debugPrint(
        '[AudioService] previous(): position is >= 3s (${_position.inSeconds}s), '
        'rewinding current song to beginning instead of skipping to previous track',
      );
      await seek(Duration.zero);
      return;
    }

    _isTransitioning = true;
    _lastActionNext = false;
    _logPlaybackTrace(
      'previous() start | current=${_debugSongLabel(currentMusic)} '
      'transitioning=$_isTransitioning',
    );
    notifyListeners();

    try {
      if (_playbackMode == AppPlaybackMode.autoQueueLoop &&
          !_player.playlist.hasPrev) {
        await _handleQueuePrevious(reason: reason);
        return;
      }

      final success = await _player.playlist.playPrevious(reason: reason);
      if (success && currentMusic != null) {
        final song = currentMusic!;
        _position = Duration.zero;
        _resetPlaybackTrackingForSong(song);
        await _syncCurrentPlaybackSong(song);
        _startQueueBackgroundProcessing(priorityPath: song.path);
        if (reason == PlaybackReason.user) {
          _recordUserTrackSwitch();
        }
      } else {
        if (_playbackMode == AppPlaybackMode.autoQueueLoop) {
          await _handleQueuePrevious(reason: reason);
        } else if (isRandomMode) {
          await seek(Duration.zero);
        } else {
          await _player.player.pause(bypassGuard: true);
          _isPlaying = false;
          _duration = Duration.zero;
          _position = Duration.zero;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('[AudioService] previous() error: $e');
      _isPlaying = false;
      _duration = Duration.zero;
      _position = Duration.zero;
      notifyListeners();
    } finally {
      _isTransitioning = false;
      _logPlaybackTrace(
        'previous() end | current=${_debugSongLabel(currentMusic)} '
        'transitioning=$_isTransitioning',
      );
      notifyListeners();
      if (isRandomMode) {
        _sessionFileDirty = true;
        unawaited(_persistPlaybackSession());
      } else {
        unawaited(_persistPlaybackHead());
      }
    }
  }

  Future<void> togglePlay() async {
    debugPrint(
      '[AudioService] togglePlay() called | isPlaying=$_isPlaying '
      'playerState=${_player.player.currentState} '
      'sessionTransitioning=${_player.player.isAudioSessionTransitioning}',
    );
    await _player.player.togglePlayPause();
  }

  Future<void> seek(Duration position) async {
    debugPrint(
      '[AudioService] seek() called | target=${position.inSeconds}s '
      '(${position.inMilliseconds}ms), currentPosition=${_position.inSeconds}s, '
      'currentMusic=${_debugSongLabel(currentMusic)}',
    );
    if (_restoreTargetPosition != null &&
        _restoreTargetPosition != position) {
      _clearRestorePositionHold();
    }
    _seekTargetPosition = position;
    _isSeeking = true;
    _lastSeekTime = DateTime.now();
    _position = position;
    notifyListeners();

    await _player.player.seek(position);
    unawaited(_persistPlaybackHead());
  }

  bool get shouldShowVolumeHudForLastVolumeChange =>
      _showVolumeHudForLastVolumeChange;

  Future<void> setVolume(double volume, {bool showVolumeHud = true}) async {
    _volume = volume.clamp(0.0, 100.0);
    _showVolumeHudForLastVolumeChange = showVolumeHud;
    if (_volume > 0) {
      _isMuted = false;
    }
    await _player.player.setVolume(_volume / 100.0);

    final prefs = settingsService.prefs;
    if (_usbExclusiveVolumeVault.isActive) {
      _usbExclusiveVolumeVault.recordExclusiveVolume(prefs, _volume);
      _androidIntegration?.updateExclusiveVolumeState(
        exclusiveActive: true,
        volumePercent: _volume,
      );
    } else {
      unawaited(prefs.setDouble(_volumeStorageKey, _volume));
      unawaited(prefs.setBool(_isMutedStorageKey, _isMuted));
    }

    notifyListeners();
  }

  Future<void> enterAndroidUsbExclusiveVolume() async {
    final next = _usbExclusiveVolumeVault.enter(
      prefs: settingsService.prefs,
      currentNormalVolume: _volume,
      currentNormalMuted: _isMuted,
      currentNormalPreviousVolume: _previousVolume,
    );
    if (next == null) return;

    _volume = next.volume;
    _isMuted = next.isMuted;
    _previousVolume = next.previousVolume;
    _showVolumeHudForLastVolumeChange = false;
    await _player.player.setVolume(_volume / 100.0);
    _androidIntegration?.updateExclusiveVolumeState(
      exclusiveActive: true,
      volumePercent: _volume,
    );
    notifyListeners();
  }

  Future<void> exitAndroidUsbExclusiveVolume() async {
    final restored = _usbExclusiveVolumeVault.exit();
    if (restored == null) return;

    _volume = restored.volume;
    _isMuted = restored.isMuted;
    _previousVolume = restored.previousVolume;
    _showVolumeHudForLastVolumeChange = false;
    await _player.player.setVolume(_volume / 100.0);
    _androidIntegration?.updateExclusiveVolumeState(
      exclusiveActive: false,
      volumePercent: _volume,
    );
    notifyListeners();
  }

  Future<void> adjustAndroidExclusiveVolumeByStep(
    int direction, {
    bool showVolumeHud = true,
  }) async {
    if (!_usbExclusiveVolumeVault.isActive || direction == 0) return;
    final mapper =
        _androidIntegration?.volumeMapper ??
        const AndroidExclusiveVolumeMapper();
    final nextVolume = mapper.adjustVolumePercent(_volume, direction);
    await setVolume(nextVolume, showVolumeHud: showVolumeHud);
  }

  Future<void> setAndroidExclusiveVolumeByIndex(
    int volumeIndex, {
    bool showVolumeHud = false,
  }) async {
    if (!_usbExclusiveVolumeVault.isActive) return;
    final mapper =
        _androidIntegration?.volumeMapper ??
        const AndroidExclusiveVolumeMapper();
    final nextVolume = mapper.volumeIndexToPercent(volumeIndex);
    await setVolume(nextVolume, showVolumeHud: showVolumeHud);
  }

  Future<void> setPlaybackSpeed(double speed) async {
    if (speed != 1.0 && !ref.read(isProUnlockedProvider)) {
      speed = 1.0;
    }
    await _player.player.setPlaybackSpeed(speed);
    notifyListeners();
  }

  Future<void> toggleMute() async {
    final prefs = settingsService.prefs;
    final inUsbExclusive = _usbExclusiveVolumeVault.isActive;
    if (_isMuted) {
      _isMuted = false;
      if (!inUsbExclusive) {
        unawaited(prefs.setBool(_isMutedStorageKey, false));
      }
      await setVolume(_previousVolume);
    } else {
      _previousVolume = _volume;
      if (!inUsbExclusive) {
        unawaited(prefs.setDouble(_previousVolumeStorageKey, _previousVolume));
      }
      _isMuted = true;
      if (!inUsbExclusive) {
        unawaited(prefs.setBool(_isMutedStorageKey, true));
      }
      await setVolume(0);
    }
  }

  Future<void> seekRelative(Duration delta) async {
    final target = _position + delta;
    final clampedTarget = Duration(
      milliseconds: target.inMilliseconds.clamp(0, _duration.inMilliseconds),
    );
    await seek(clampedTarget);
  }

  void updateVisualOptions(VisualizerOptimizationOptions options) {
    _visualizerOptions.updateOptions(options);
    notifyListeners();
  }

  void resetVisualizerOptions({required Orientation orientation}) {
    _visualizerOptions.resetToAutoSettings(orientation: orientation);
    notifyListeners();
  }

  void toggleRandomMode({List<MusicFile>? globalSongs}) {
    if (isRandomMode) {
      _player.playlist.setRandomPolicy(null);
    } else {
      _applyRandomPolicy(globalSongs: globalSongs);
    }
    notifyListeners();
    _sessionFileDirty = true;
    unawaited(_persistPlaybackSession());
  }

  void _applyRandomPolicy({List<MusicFile>? globalSongs}) {
    final range = settingsService.randomRange;
    final method = settingsService.randomMethod;

    if (range == 1 && globalSongs != null) {
      _expandPlaylistToGlobal(globalSongs);
    }

    final strategy = method == 0
        ? RandomStrategy.random()
        : RandomStrategy.fisherYates();

    _player.playlist.setRandomPolicy(
      RandomPolicy(
        scope: RandomScope.all(),
        strategy: strategy,
        label: method == 0 ? 'completeRandom' : 'shuffleRandom',
      ),
    );
  }

  void _expandPlaylistToGlobal(List<MusicFile> globalSongs) {
    // Merge current playlist with global songs, deduplicate by path
    final existingPaths = _queue.map((s) => s.path).toSet();
    final newSongs = globalSongs
        .where((s) => !existingPaths.contains(s.path))
        .toList();

    if (newSongs.isEmpty) return;

    final newTracks = newSongs.map(_audioTrackForSong).toList(growable: false);
    final activeId = _player.playlist.activePlaylistId ?? _player.playlist.queuePlaylistId;
    unawaited(_player.playlist.addTracksToPlaylist(activeId, newTracks));
    _startQueueBackgroundProcessing();
  }

  void _startQueueBackgroundProcessing({String? priorityPath}) {
    _queueBackgroundProcessor.start(
      queue: _queue,
      priorityPath: priorityPath,
      isBackground: _isAppBackgrounded,
      onChanged: notifyListeners,
      onThemeChanged: _applyThemeColors,
      currentMusic: () => currentMusic,
      logTrace: _logPlaybackTrace,
      debugSongLabel: _debugSongLabel,
      onSongUpdated: _scheduleQueueMetadataWriteBack,
    );
  }

  /// 把后台解析出的元数据回写到播放队列。
  ///
  /// 队列抽屉通过 `audioPlaybackQueueProvider` 读的是 `_player.playlist` 里
  /// track 缓存的 `MusicFile`；后台处理器只改了它自己那份局部 list，不覆盖
  /// track 就不会出现在 UI 上（表现就是「文件名 + 默认封面 + 0:00」一直不变）。
  ///
  /// 一次批量解析会连续产生很多次单曲更新，这里按路径合并、160ms 集中刷一次，
  /// 避免每首每字段都触发一次 playlist 通知和整棵队列重建。
  void _scheduleQueueMetadataWriteBack(MusicFile song) {
    if (_disposed) return;
    _pendingQueueMetadataWrites[song.path] = song;
    _queueMetadataWriteBackTimer ??= Timer(
      const Duration(milliseconds: 160),
      _flushQueueMetadataWriteBack,
    );
  }

  void _flushQueueMetadataWriteBack() {
    _queueMetadataWriteBackTimer = null;
    if (_disposed || _pendingQueueMetadataWrites.isEmpty) return;

    final pending = Map<String, MusicFile>.of(_pendingQueueMetadataWrites);
    _pendingQueueMetadataWrites.clear();

    for (final updated in pending.values) {
      final thumbPath = updated.thumbnailPath;
      if (thumbPath == null || thumbPath.isEmpty) continue;
      ArtworkResolver.recordCachedThumbnail(updated.path, thumbPath);
      final scanner = _scannerService;
      if (scanner != null &&
          scanner.metadataMap[updated.path]?.thumbnailPath != thumbPath) {
        unawaited(scanner.updateSongThumbnailPath(updated.path, thumbPath));
      }
    }

    var changed = false;
    for (final track in _player.playlist.items) {
      final updated = pending[track.id] ?? pending[track.uri];
      if (updated == null) continue;
      final current = _musicFileForTrack(track);
      if (current != null && _sameQueueMetadata(current, updated)) continue;
      _player.playlist.replaceTrack(_queueTrackForSong(updated));
      changed = true;
    }
    if (changed) notifyListeners();
  }

  static bool _sameQueueMetadata(MusicFile a, MusicFile b) {
    return a.title == b.title &&
        a.artist == b.artist &&
        a.album == b.album &&
        a.trackNumber == b.trackNumber &&
        a.durationMillis == b.durationMillis &&
        a.thumbnailPath == b.thumbnailPath &&
        a.artworkPath == b.artworkPath &&
        a.artworkWidth == b.artworkWidth &&
        a.artworkHeight == b.artworkHeight;
  }

  Future<void> completeHeroTransition({String? priorityPath}) async {
    if (_disposed) return;

    _queueProcessor.resume();
    _scannerService?.resumeBackgroundTasks();

    if (_isTransitioning) {
      _isTransitioning = false;
    }

    if (_queue.isNotEmpty) {
      _startQueueBackgroundProcessing(
        priorityPath: priorityPath ?? currentMusic?.path,
      );
    }

    notifyListeners();
  }

  /// Gets the available output audio devices on Windows.
  Future<List<AudioDeviceDesc>> getAudioOutputDevices() async {
    return await _player.getAudioOutputDevices();
  }

  /// Gets the current active hardware audio output format.
  Future<ActiveAudioHardwareFormat?> getActiveAudioHardwareFormat() async {
    return await _player.getActiveAudioHardwareFormat();
  }

  /// Updates Windows audio output configuration and applies it immediately.
  Future<void> updateWindowsAudioOutput({
    required String mode,
    String? deviceId,
    bool? releaseOnPause,
    bool? bitPerfect,
  }) async {
    if (!Platform.isWindows) return;
    settingsService.windowsAudioOutputMode = mode;
    if (deviceId != null) {
      settingsService.windowsAudioDeviceId = deviceId;
    }
    if (releaseOnPause != null) {
      settingsService.wasapiReleaseOnPause = releaseOnPause;
    }
    if (bitPerfect != null) {
      settingsService.wasapiBitPerfect = bitPerfect;
    }

    final isExclusive = mode == 'wasapi_exclusive';
    final targetDevId = settingsService.windowsAudioDeviceId.trim().isEmpty
        ? null
        : settingsService.windowsAudioDeviceId.trim();

    await _player.setAudioOutputMode(
      mode: isExclusive
          ? AudioOutputMode.wasapiExclusive
          : AudioOutputMode.shared,
      deviceId: targetDevId,
      releaseOnPause: settingsService.wasapiReleaseOnPause,
      bitPerfect: settingsService.wasapiBitPerfect,
    );
    notifyListeners();
  }

  void _dispose() {
    _vinyl?._release();
    _stopPlaybackSessionAutoSaveTimer();
    unawaited(_persistPlaybackHead(allowWhenDisposed: true));
    if (_sessionFileDirty) {
      unawaited(_persistPlaybackSession(allowWhenDisposed: true));
    }
    _disposed = true;
    _sessionManager.dispose();
    _waveformReadingLogTimer?.cancel();
    _currentWaveformSubscription?.cancel();
    _waveformReadingPath = null;
    _trackEndedSubscription?.cancel();
    _sleepTimer?.cancel();
    _queueMetadataWriteBackTimer?.cancel();
    _queueMetadataWriteBackTimer = null;
    _pendingQueueMetadataWrites.clear();
    _lastFmScrobbleServiceCache = null;
    _player.removeListener(_handlePlayerChanges);
    _player.playlist.removeListener(_handlePlaylistChanges);
    _player.equalizer.removeListener(notifyListeners);
    settingsService.removeListener(_settingsListener);
    _queueProcessor.dispose();
    _queueBackgroundProcessor.dispose();
    _player.visualizer.removeOutput('mini_player');
    _windowsIntegration?.dispose();
    _linuxIntegration?.dispose();
    _desktopTrayIntegration?.dispose();
    _player.dispose();
  }
}
