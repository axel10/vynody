import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_desktop_lyrics/flutter_desktop_lyrics.dart';
import 'package:oktoast/oktoast.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/models/music_lyric.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_controller_state.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/localized_text.dart';
import 'package:vynody/widgets/lyrics_interlude_indicator.dart';

class DesktopLyricsManager {
  final Ref ref;

  ProviderSubscription<SettingsService>? _settingsSub;
  ProviderSubscription<bool>? _isPlayingSub;
  ProviderSubscription<double>? _speedSub;
  ProviderSubscription<MusicFile?>? _musicSub;
  ProviderSubscription<LyricsControllerState>? _lyricsSub;

  DesktopLyricLine? _lastSentLine;
  List<LyricLine>? _cachedSourceLines;
  List<LyricsDisplayEntry>? _cachedEntries;
  String? _lastSongPath;
  Duration _lastSentPosition = Duration.zero;
  DateTime _lastSentTime = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastPositionLogTime = DateTime.fromMillisecondsSinceEpoch(0);

  Duration _currentPosition = Duration.zero;

  DesktopLyricsManager(this.ref) {
    if (!Platform.isWindows && !Platform.isLinux && !Platform.isMacOS) return;
    _init();
  }

  void _init() {
    final settings = ref.read(settingsServiceProvider);
    final audio = ref.read(audioServiceProvider);

    // 1. 设置从桌面歌词子窗口发回的操作监听
    DesktopLyrics.controller.setActionListener(_handleChildAction);

    // 2. 监听设置变化（开关、锁定、字号等）
    _settingsSub = ref.listen<SettingsService>(
      settingsServiceProvider,
      (previous, current) {
        _onSettingsChanged(current);
      },
    );

    // 3. 监听播放与倍速状态
    _isPlayingSub = ref.listen<bool>(
      audioIsPlayingProvider,
      (prev, next) => _syncPlaybackState(),
    );

    _speedSub = ref.listen<double>(
      audioSnapshotProvider.select((s) => s.playbackSpeed),
      (prev, next) => _syncPlaybackState(),
    );

    // 直接向 AudioService 注册原生高频播放位置监听
    // 确保无论 Navigator 覆盖多少层页面（如设置页、下载管理页），歌词时钟都不受 Widget 树生命周期影响
    audio.addPositionListener(_onPositionChanged);

    _musicSub = ref.listen<MusicFile?>(
      audioCurrentMusicProvider,
      (prev, next) => _onMusicChanged(next),
    );

    // 4. 监听歌词解析与加载完成状态，确保后台/异步拉取到歌词或调整偏移后立即刷新桌面歌词
    _lyricsSub = ref.listen<LyricsControllerState>(
      lyricsControllerProvider,
      (prev, next) {
        if (!DesktopLyrics.controller.isShowing) return;
        _syncCurrentLine(force: true);
      },
    );

    // 如果初始设置已经是开启桌面歌词，则直接显示
    if (settings.enableDesktopLyrics) {
      _openDesktopLyrics(settings);
    }
  }

  void _handleChildAction(DesktopLyricsAction action) {
    final audio = ref.read(audioServiceProvider);
    final settings = ref.read(settingsServiceProvider);

    switch (action.type) {
      case DesktopLyricsActionType.togglePlay:
        audio.togglePlay();
        break;
      case DesktopLyricsActionType.next:
        audio.next();
        break;
      case DesktopLyricsActionType.previous:
        audio.previous();
        break;
      case DesktopLyricsActionType.toggleLock:
        if (action.data != null && action.data!['locked'] is bool) {
          settings.desktopLyricsLocked = action.data!['locked'] as bool;
        } else {
          settings.desktopLyricsLocked = !settings.desktopLyricsLocked;
        }
        break;
      case DesktopLyricsActionType.toggleBackground:
        if (action.data != null && action.data!['showBackground'] is bool) {
          settings.desktopLyricsShowBackground = action.data!['showBackground'] as bool;
        } else {
          settings.desktopLyricsShowBackground = !settings.desktopLyricsShowBackground;
        }
        break;
      case DesktopLyricsActionType.increaseFontSize:
      case DesktopLyricsActionType.decreaseFontSize:
        if (action.data != null && action.data!['fontSize'] is num) {
          settings.desktopLyricsFontSize = (action.data!['fontSize'] as num).toDouble();
        }
        break;
      case DesktopLyricsActionType.windowMoved:
        if (action.data != null) {
          final x = (action.data!['x'] as num?)?.toDouble();
          final y = (action.data!['y'] as num?)?.toDouble();
          if (x != null && y != null) {
            settings.desktopLyricsWindowX = x;
            settings.desktopLyricsWindowY = y;
          }
        }
        break;
      case DesktopLyricsActionType.close:
        settings.enableDesktopLyrics = false;
        break;
    }
  }

  DesktopLyricsStyle _buildStyle(SettingsService settings) {
    final fontToUse = settings.lyricsFontFamily.trim();

    final defaultFallback = (Platform.isMacOS || Platform.isIOS)
        ? const [
            'PingFang SC',
            'PingFang TC',
            'Heiti SC',
            'sans-serif',
          ]
        : const [
            'Microsoft YaHei UI',
            'Microsoft YaHei',
            'PingFang SC',
            'Heiti SC',
            'Noto Sans CJK SC',
            'Noto Sans SC',
            'Source Han Sans SC',
            'sans-serif',
          ];
    final fallback = fontToUse.isNotEmpty
        ? [
            ...defaultFallback.where((f) => f != fontToUse),
          ]
        : null;

    return DesktopLyricsStyle(
      fontSize: settings.desktopLyricsFontSize,
      translationFontSize: (settings.desktopLyricsFontSize * 0.68).clamp(14.0, 38.0),
      showBackground: settings.desktopLyricsShowBackground,
      fontFamily: fontToUse.isNotEmpty ? fontToUse : (Platform.isWindows ? 'Segoe UI' : null),
      fontFamilyFallback: fallback,
    );
  }

  /// 判断当前是否运行在 Linux Wayland 会话下。
  static bool isLinuxWaylandSession({
    bool? isLinuxOverride,
    Map<String, String>? environmentOverride,
  }) {
    final isLinux = isLinuxOverride ?? Platform.isLinux;
    if (!isLinux) return false;
    final env = environmentOverride ?? Platform.environment;
    final sessionType = env['XDG_SESSION_TYPE']?.trim().toLowerCase();
    if (sessionType == 'wayland') return true;
    if (sessionType == 'x11') return false;
    return env['WAYLAND_DISPLAY']?.trim().isNotEmpty ?? false;
  }

  static void _maybeShowWaylandPinToast() {
    if (!isLinuxWaylandSession()) return;
    try {
      showToast(
        currentAppL10n.desktopLyricsWaylandPinHint,
        duration: const Duration(seconds: 5),
      );
    } catch (_) {
      // 测试环境或无 OKToast 宿主时静默降级
    }
  }

  void _onSettingsChanged(SettingsService settings) {
    if (settings.enableDesktopLyrics) {
      if (!DesktopLyrics.controller.isShowing) {
        _openDesktopLyrics(settings);
        _maybeShowWaylandPinToast();
      } else {
        if (DesktopLyrics.controller.isLocked != settings.desktopLyricsLocked) {
          DesktopLyrics.controller.setLocked(settings.desktopLyricsLocked);
        }
        final newStyle = _buildStyle(settings);
        if (DesktopLyrics.controller.style != newStyle) {
          DesktopLyrics.controller.setStyle(newStyle);
        }
      }
    } else {
      if (DesktopLyrics.controller.isShowing) {
        DesktopLyrics.controller.hide();
      }
    }
  }

  MusicLyric? _currentBaseLyrics() {
    final currentMusic = ref.read(audioCurrentMusicProvider);
    final lyricsController = ref.read(lyricsControllerProvider.notifier);
    return lyricsController.currentLyricsForCurrentSong() ?? currentMusic?.lyrics;
  }

  int _currentTimelineOffsetMs() {
    return _currentBaseLyrics()?.timelineOffset.inMilliseconds ?? 0;
  }

  double _currentPlaybackSpeed() {
    final speed = ref.read(audioSnapshotProvider).playbackSpeed;
    return speed > 0 ? speed : 1.0;
  }

  static String _resolvedTitle(MusicFile? music) {
    if (music == null) return '';
    final title = music.title?.trim() ?? '';
    return title.isNotEmpty ? title : music.name;
  }

  static DesktopLyricLine _buildSongInfoLine(MusicFile music) {
    final artist = music.artist?.trim() ?? '';
    return DesktopLyricLine(
      timestampMs: 0,
      text: _resolvedTitle(music),
      translation: artist.isNotEmpty ? artist : null,
    );
  }

  Future<void> _openDesktopLyrics(SettingsService settings) async {
    final currentMusic = ref.read(audioCurrentMusicProvider);
    final isPlaying = ref.read(audioIsPlayingProvider);
    final position = _currentPosition != Duration.zero
        ? _currentPosition
        : ref.read(audioPositionProvider);
    final timelineOffsetMs = _currentTimelineOffsetMs();
    final playbackSpeed = _currentPlaybackSpeed();

    await DesktopLyrics.controller.show(
      initialStyle: _buildStyle(settings),
      isLocked: settings.desktopLyricsLocked,
      initialX: settings.desktopLyricsWindowX,
      initialY: settings.desktopLyricsWindowY,
    );

    if (settings.desktopLyricsLocked) {
      await DesktopLyrics.controller.setLocked(true);
    }

    _lastSentPosition = position;
    _lastSentTime = DateTime.now();

    await DesktopLyrics.controller.updatePlaybackState(
      isPlaying: isPlaying,
      positionMs: position.inMilliseconds - timelineOffsetMs,
      playbackSpeed: playbackSpeed,
      title: _resolvedTitle(currentMusic),
      artist: currentMusic?.artist?.trim() ?? '',
    );

    ref.read(audioServiceProvider).ensureLyricsLoadedForCurrentSong();
    _syncCurrentLine(currentPosition: position, force: true);
  }

  void _onMusicChanged(MusicFile? music) {
    if (music?.path != _lastSongPath) {
      _lastSongPath = music?.path;
      _lastSentLine = null;
      _cachedSourceLines = null;
      _cachedEntries = null;
      _syncPlaybackState();
      _syncCurrentLine(force: true);
    }
  }

  void _syncPlaybackState({Duration? currentPosition}) {
    if (!DesktopLyrics.controller.isShowing) return;
    final isPlaying = ref.read(audioIsPlayingProvider);
    final Duration position = currentPosition ?? _currentPosition;
    final currentMusic = ref.read(audioCurrentMusicProvider);
    final timelineOffsetMs = _currentTimelineOffsetMs();
    final playbackSpeed = _currentPlaybackSpeed();

    _lastSentPosition = position;
    _lastSentTime = DateTime.now();

    DesktopLyrics.controller.updatePlaybackState(
      isPlaying: isPlaying,
      positionMs: position.inMilliseconds - timelineOffsetMs,
      playbackSpeed: playbackSpeed,
      title: _resolvedTitle(currentMusic),
      artist: currentMusic?.artist?.trim() ?? '',
    );
  }

  @visibleForTesting
  static bool isPositionSeek({
    required Duration actualPosition,
    required Duration lastSentPosition,
    required Duration elapsedSinceLastSync,
    required bool isPlaying,
    required double playbackSpeed,
  }) {
    final Duration expectedElapsed;
    if (!isPlaying) {
      expectedElapsed = Duration.zero;
    } else if ((playbackSpeed - 1.0).abs() > 0.001 && playbackSpeed > 0) {
      expectedElapsed = Duration(
        microseconds: (elapsedSinceLastSync.inMicroseconds * playbackSpeed).round(),
      );
    } else {
      expectedElapsed = elapsedSinceLastSync;
    }
    final expectedPos = lastSentPosition + expectedElapsed;
    return (actualPosition - expectedPos).abs() > const Duration(milliseconds: 500);
  }

  void _onPositionChanged(Duration position) {
    _currentPosition = position;
    final isShowing = DesktopLyrics.controller.isShowing;
    final now = DateTime.now();

    if (now.difference(_lastPositionLogTime) >= const Duration(seconds: 1)) {
      _lastPositionLogTime = now;
    }

    if (!isShowing) return;

    final isPlaying = ref.read(audioIsPlayingProvider);
    final playbackSpeed = _currentPlaybackSpeed();
    // 检测是否发生跳转（Seek）：实际位置与按倍速流逝推算的位置偏差大于 500ms
    final isSeek = isPositionSeek(
      actualPosition: position,
      lastSentPosition: _lastSentPosition,
      elapsedSinceLastSync: now.difference(_lastSentTime),
      isPlaying: isPlaying,
      playbackSpeed: playbackSpeed,
    );
    final needPeriodicSync = now.difference(_lastSentTime) > const Duration(seconds: 2);

    if (isSeek || needPeriodicSync) {
      _syncPlaybackState(currentPosition: position);
    }

    _syncCurrentLine(currentPosition: position, force: isSeek);
  }

  @visibleForTesting
  static bool shouldEnsureLyricsForCurrentSong({
    required MusicFile? currentMusic,
    required LyricsControllerState lyricsState,
  }) {
    return currentMusic != null &&
        !lyricsState.hasLyrics &&
        !lyricsState.isLyricsLoading &&
        !lyricsState.lyricsSearchAttempted &&
        !lyricsState.isLyricsGenerating;
  }

  List<LyricsDisplayEntry> _displayEntriesFor(List<LyricLine> lines) {
    if (identical(_cachedSourceLines, lines) && _cachedEntries != null) {
      return _cachedEntries!;
    }
    final entries = buildLyricsDisplayEntries(lines);
    _cachedSourceLines = lines;
    _cachedEntries = entries;
    return entries;
  }

  static String? _translationAt({
    required MusicLyric? baseLyrics,
    required int index,
    required bool showTranslation,
    required String effectiveTranslationLang,
  }) {
    if (!showTranslation || baseLyrics == null || effectiveTranslationLang.isEmpty) {
      return null;
    }
    final transText = baseLyrics.translatedLineAt(index, effectiveTranslationLang).trim();
    return transText.isNotEmpty ? transText : null;
  }

  static DesktopLyricLine _toDesktopLyricLine(
    LyricLine lyricLine, {
    String? translation,
  }) {
    List<DesktopLyricWord>? desktopWords;
    if (lyricLine.words != null && lyricLine.words!.isNotEmpty) {
      desktopWords = lyricLine.words!.map((w) {
        return DesktopLyricWord(
          timestampMs: w.timestamp.inMilliseconds,
          durationMs: w.durationMs,
          text: w.text,
        );
      }).toList();
    }

    return DesktopLyricLine(
      timestampMs: lyricLine.timestamp.inMilliseconds,
      text: lyricLine.text,
      translation: translation,
      words: desktopWords,
    );
  }

  /// 根据当前播放时刻解析桌面歌词应展示的内容：
  /// - 无歌词或处于前奏期：显示歌名与歌手；
  /// - 处于歌中伴奏空行 / 逐字句间长间奏（≥ 5s）：下发三点进度指示区间；
  /// - 其余时刻：下发对应歌词行及其译文、逐字时间戳。
  @visibleForTesting
  static DesktopLyricLine? resolveDesktopLyricLine({
    required MusicFile? currentMusic,
    required List<LyricLine> lines,
    List<LyricsDisplayEntry>? entries,
    required int currentMs,
    MusicLyric? baseLyrics,
    bool showTranslation = false,
    String effectiveTranslationLang = '',
  }) {
    if (lines.isEmpty) {
      return currentMusic != null ? _buildSongInfoLine(currentMusic) : null;
    }

    if (!lines.any((l) => l.isTimed)) {
      final translation = _translationAt(
        baseLyrics: baseLyrics,
        index: 0,
        showTranslation: showTranslation,
        effectiveTranslationLang: effectiveTranslationLang,
      );
      return _toDesktopLyricLine(lines.first, translation: translation);
    }

    final resolvedEntries = entries ?? buildLyricsDisplayEntries(lines);

    LyricsDisplayEntry? firstLyricEntry;
    for (final entry in resolvedEntries) {
      if (!entry.isInterlude) {
        firstLyricEntry = entry;
        break;
      }
    }

    // 前奏（或全空行歌词）：显示歌名与歌手，不展示前奏三点
    if (firstLyricEntry == null || currentMs < firstLyricEntry.timestampMs) {
      return currentMusic != null ? _buildSongInfoLine(currentMusic) : null;
    }

    LyricsDisplayEntry? activeEntry;
    for (final entry in resolvedEntries) {
      if (currentMs >= entry.timestampMs) {
        activeEntry = entry;
      } else {
        break;
      }
    }

    if (activeEntry == null) {
      return currentMusic != null ? _buildSongInfoLine(currentMusic) : null;
    }

    if (activeEntry.isInterlude) {
      final interlude = activeEntry.interlude!;
      return DesktopLyricLine(
        timestampMs: interlude.startMs,
        endTimestampMs: interlude.endMs,
        text: '',
        isInterlude: true,
      );
    }

    final lyricLine = activeEntry.line!;
    final originalIndex = activeEntry.originalIndex!;
    final translation = _translationAt(
      baseLyrics: baseLyrics,
      index: originalIndex,
      showTranslation: showTranslation,
      effectiveTranslationLang: effectiveTranslationLang,
    );
    return _toDesktopLyricLine(lyricLine, translation: translation);
  }

  void _syncCurrentLine({Duration? currentPosition, bool force = false}) {
    final currentMusic = ref.read(audioCurrentMusicProvider);
    final lyricsState = ref.read(lyricsControllerProvider);
    final lyricsController = ref.read(lyricsControllerProvider.notifier);
    final settings = ref.read(settingsServiceProvider);

    final MusicLyric? baseLyrics =
        lyricsController.currentLyricsForCurrentSong() ?? currentMusic?.lyrics;
    final lines = lyricsState.currentLyricsLines.isNotEmpty
        ? lyricsState.currentLyricsLines
        : (baseLyrics?.syncedLines ?? const []);

    final position = currentPosition ?? _currentPosition;
    final timelineOffsetMs = baseLyrics?.timelineOffset.inMilliseconds ?? 0;
    final currentMs = position.inMilliseconds - timelineOffsetMs;

    final effectiveLang = (settings.desktopLyricsShowTranslation && baseLyrics != null)
        ? lyricsController.effectiveTranslationLanguageFor(baseLyrics)
        : '';

    final entries = lines.isNotEmpty ? _displayEntriesFor(lines) : const <LyricsDisplayEntry>[];
    final desktopLine = resolveDesktopLyricLine(
      currentMusic: currentMusic,
      lines: lines,
      entries: entries,
      currentMs: currentMs,
      baseLyrics: baseLyrics,
      showTranslation: settings.desktopLyricsShowTranslation,
      effectiveTranslationLang: effectiveLang,
    );

    if (desktopLine != _lastSentLine || force) {
      _lastSentLine = desktopLine;
      DesktopLyrics.controller.updateLyricLine(desktopLine);
      _syncPlaybackState(currentPosition: position);
    }

    if (lines.isEmpty &&
        shouldEnsureLyricsForCurrentSong(
          currentMusic: currentMusic,
          lyricsState: lyricsState,
        )) {
      ref.read(audioServiceProvider).ensureLyricsLoadedForCurrentSong();
    }
  }

  void dispose() {
    // AppLog.log('[DesktopLyrics] DesktopLyricsManager dispose() CALLED!', mirrorToConsole: true);
    try {
      ref.read(audioServiceProvider).removePositionListener(_onPositionChanged);
    } catch (_) {}
    _settingsSub?.close();
    _isPlayingSub?.close();
    _speedSub?.close();
    _musicSub?.close();
    _lyricsSub?.close();
    DesktopLyrics.controller.hide();
  }
}
