import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';
import '../l10n/app_localizations.dart';
import '../utils/layout_constants.dart';
import 'package:vynody/player/audio/android_usb_exclusive_controller.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/player/lyrics/lyrics_riverpod.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import '../widgets/playback_hero_card.dart';
import '../widgets/playback/playback_cover_flight.dart';
import '../widgets/playback/playback_visualizer_layer.dart';
import '../widgets/playback/blurred_artwork_rasterizer.dart';
import '../widgets/playback/blended_artwork_background.dart';
import '../widgets/volume_controls.dart';
import '../widgets/dynamic_mesh_background.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import '../player/settings/theme_color_helper.dart';
import 'package:vynody/utils/artwork_signature.dart';
import 'package:vynody/utils/blur_constants.dart';
import 'package:vynody/utils/app_surface_palette.dart';
import 'package:vynody/utils/playback_utils.dart';
import 'package:vynody/models/music_file.dart';
import '../dialogs/visualizer_options_dialog.dart';
import '../dialogs/song_tag_edit_dialog.dart';
import '../dialogs/song_tag_completion_dialog.dart';
import '../dialogs/sleep_timer_sheet.dart';
import '../dialogs/playlist_mode_sheet.dart';
import 'package:vynody/utils/memory_trace.dart';
import '../widgets/equalizer_panel.dart';
import '../widgets/app_bottom_sheet.dart';
import '../widgets/lyrics_task_status_banner.dart';
import '../widgets/playback_ui_tuning.dart';
import '../widgets/mini_queue_view.dart';
import '../widgets/mini_lyrics_view.dart';
import 'package:vynody/player/pro/pro_models.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import '../player/platform/right_queue_drawer_controller.dart';
import 'main_layout_riverpod.dart';
import 'main_layout.dart' show navigateToMainTab;
import '../widgets/app_tooltip.dart';
import '../utils/app_orientation_manager.dart';
import 'package:vynody/utils/app_snack_bar.dart';
import 'package:oktoast/oktoast.dart';

// PlaybackPage is now cleaner as volume HUD is handled globally

/// 在状态栏已隐藏时（横屏沉浸模式或竖屏仅隐藏顶部状态栏），忽略从屏幕顶部边缘发起的下滑手势，
/// 避免拉出系统状态栏时误将播放页拉下。
@visibleForTesting
bool shouldIgnorePlaybackTopEdgeDrag({
  required bool isStatusBarHidden,
  required double dragStartY,
  required double systemGestureInsetTop,
  double minTopEdgeGuard = 32.0,
}) {
  if (!isStatusBarHidden) return false;
  final double edgeThreshold = math.max(minTopEdgeGuard, systemGestureInsetTop);
  return dragStartY <= edgeThreshold;
}

/// 判定是否显示播放页顶部拖动指示条：
/// 移动端全屏横屏沉浸模式下顶部边缘已让位给系统状态栏下滑手势，隐藏指示条以避免误导；
/// 若用户将状态栏设为 `alwaysShow`，横屏时也保留顶部拖动指示条。
@visibleForTesting
bool shouldShowPlaybackTopDragHandle({
  required bool enableDragDismiss,
  required bool settingEnabled,
  required bool isLandscape,
  required bool isWindowed,
  PlaybackStatusBarMode statusBarMode = PlaybackStatusBarMode.landscapeOnly,
}) {
  if (!enableDragDismiss || !settingEnabled) return false;
  final bool isImmersiveLandscape =
      isLandscape &&
      !isWindowed &&
      statusBarMode != PlaybackStatusBarMode.alwaysShow;
  return !isImmersiveLandscape;
}

class PlaybackPage extends ConsumerStatefulWidget {
  final void Function({bool animated})? onCollapse;
  final bool isMouseActive;
  const PlaybackPage({
    super.key,
    this.onCollapse,
    this.isMouseActive = true,
  });

  @override
  ConsumerState<PlaybackPage> createState() => _PlaybackPageState();
}

class _PlaybackPageState extends ConsumerState<PlaybackPage> {
  final GlobalKey _coverKey = GlobalKey();
  final GlobalKey _lyricsKey = GlobalKey();
  bool _showVolumeSlider = false;

  /// 拖动/抛掷进度条时的预览进度（null = 未在拖动）。
  ///
  /// 刻意不用 setState：滚动波形在拖动期间每个指针事件、抛掷期间每一帧都会上报一次，
  /// setState 会让整页（封面轮播 / 歌词面板 / 可视化 / Dock）按指针频率重建。
  /// 这里只广播给真正需要跟随的那一小块（已播放时间文本），波形本身由自己的
  /// CustomPainter repaint 驱动。
  final ValueNotifier<double?> _scrubProgressNotifier =
      ValueNotifier<double?>(null);

  /// 融合封面模式下，封面左上角（返回按钮下方）是否为高亮背景。
  /// 使用 ValueNotifier 局部驱动返回按钮深浅外观切换，避免触发整页重建。
  final ValueNotifier<bool> _blendedTopLeftIsBrightNotifier =
      ValueNotifier<bool>(false);
  String? _activeBlendedSongKey;
  Orientation? _lastOrientation;
  Uint8List? _pendingArtworkBytes;
  String? _pendingArtworkPath;
  Timer? _heroWarmupTimer;
  bool _isPageEnterTransitionCompleted = false;
  Timer? _volumeSliderTimer;
  final Map<String, Uint8List> _fileArtworkBytesCache = {};
  final Set<String> _loadingPaths = {};
  bool _animateLyricsTransition = false;
  Timer? _lyricsTransitionResetTimer;
  bool _mountSmallWinBackground = false;

  void _resetLyricsTransitionAnimation() {
    _lyricsTransitionResetTimer?.cancel();
    _lyricsTransitionResetTimer = null;
    _animateLyricsTransition = false;
  }

  /// 文件存在性缓存（path → exists）。
  ///
  /// 背景解析链在每次重建里会对自定义背景图、artwork、thumbnail 共计做 4~6 次
  /// 同步 `existsSync()`（stat 系统调用）。文件在运行期被删掉时这里会残留 true，
  /// 由 `Image.file` / `Image.memory` 的 `errorBuilder` 兜住，不影响正确性。
  final Map<String, bool> _pathExistsCache = {};

  bool _pathExists(String? path) {
    if (path == null || path.isEmpty) return false;
    final cached = _pathExistsCache[path];
    if (cached != null) return cached;
    // 只是省一次同步 stat，容量到上限就整体清空，避免长会话里无限增长。
    if (_pathExistsCache.length >= 512) {
      _pathExistsCache.clear();
    }
    // 不能只 stat：沙盒里「存在但打不开」的路径交给 Image.file 会抛
    // PathAccessException（例如外部拖入歌曲的同目录封面、未授权的自定义背景图）。
    final exists = MetadataHelper.isFileReadable(path);
    _pathExistsCache[path] = exists;
    return exists;
  }

  bool _isDraggingDown = false;
  double? _verticalDragDownY;

  void _startVolumeSliderTimer() {
    _volumeSliderTimer?.cancel();
    _volumeSliderTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showVolumeSlider = false;
        });
      }
    });
  }

  void _cancelVolumeSliderTimer() {
    _volumeSliderTimer?.cancel();
    _volumeSliderTimer = null;
  }

  SettingsService? _settingsService;
  AudioService? _audioService;
  late final PlaybackCoverFlightController _flightController;
  bool? _lastSuppressCoverFlight;
  bool? _lastIsSmallWindow;

  MainLayoutUiController get _ui =>
      ref.read(mainLayoutUiControllerProvider.notifier);

  void _logPlaybackPageTrace(String message) {
    if (!kDebugMode) return;
    debugPrint('[PlaybackPage][Trace] $message');
  }

  void _triggerCollapse({bool animated = true}) {
    if (widget.onCollapse != null) {
      widget.onCollapse!(animated: animated);
    } else {
      final previousTab = ref.read(previousMainTabIndexProvider);
      final targetIndex =
          (previousTab == kMainTabPlayback || previousTab < 0)
              ? kMainTabFolders
              : previousTab;
      navigateToMainTab(
        context,
        index: targetIndex,
        fromIndex: kMainTabPlayback,
      );
    }
  }

  void _handleVerticalDragDown(DragDownDetails details) {
    _verticalDragDownY = details.globalPosition.dy;
  }

  void _handleVerticalDragStart(DragStartDetails details) {
    final double startY = _verticalDragDownY ?? details.globalPosition.dy;
    final double systemGestureTop = MediaQuery.systemGestureInsetsOf(context).top;
    if (shouldIgnorePlaybackTopEdgeDrag(
      isStatusBarHidden: AppOrientationManager.isStatusBarHidden,
      dragStartY: startY,
      systemGestureInsetTop: systemGestureTop,
    )) {
      return;
    }
    _isDraggingDown = true;
    ref.read(playbackCoverFlightControllerProvider).startInteractiveDrag();
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    if (!_isDraggingDown) return;
    final delta = details.primaryDelta ?? 0.0;
    final screenHeight = MediaQuery.sizeOf(context).height;
    ref
        .read(playbackCoverFlightControllerProvider)
        .updateInteractiveDrag(delta, screenHeight);
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    _verticalDragDownY = null;
    if (!_isDraggingDown) return;
    _isDraggingDown = false;
    final velocityY = details.primaryVelocity ?? 0.0;
    ref
        .read(playbackCoverFlightControllerProvider)
        .endInteractiveDrag(velocityY);
  }

  void _handleVerticalDragCancel() {
    _verticalDragDownY = null;
    if (!_isDraggingDown) return;
    _isDraggingDown = false;
    ref.read(playbackCoverFlightControllerProvider).cancelInteractiveDrag();
  }

  Widget _buildTopDragHandle() {
    return AppTooltip(
      message: AppLocalizations.of(context)?.collapsePlaybackTip ??
          'Drag down or tap to collapse',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _triggerCollapse(animated: true),
        onVerticalDragDown: _handleVerticalDragDown,
        onVerticalDragStart: _handleVerticalDragStart,
        onVerticalDragUpdate: _handleVerticalDragUpdate,
        onVerticalDragEnd: _handleVerticalDragEnd,
        onVerticalDragCancel: _handleVerticalDragCancel,
        child: Container(
          width: 96,
          height: 28,
          alignment: Alignment.center,
          color: Colors.transparent,
          child: Container(
            width: 38,
            height: 4.5,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(2.25),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaybackCollapseButton(
    BuildContext context, {
    bool isLightBackground = false,
  }) {
    final Color fillColor = isLightBackground
        ? Colors.black.withValues(alpha: 0.06)
        : Colors.white.withValues(alpha: 0.18);
    final Color borderColor = isLightBackground
        ? Colors.black.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.25);
    final Color shadowColor = isLightBackground
        ? Colors.black.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.10);
    final Color iconColor = isLightBackground
        ? Colors.black.withValues(alpha: 0.72)
        : Colors.white;
    final Color? hoverColor = isLightBackground
        ? Colors.black.withValues(alpha: 0.08)
        : null;
    final Color? splashColor = isLightBackground
        ? Colors.black.withValues(alpha: 0.10)
        : null;

    final Widget buttonBody = SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (isLightBackground)
            Positioned.fill(
              child: ClipOval(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: borderColor,
                width: 0.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                hoverColor: hoverColor,
                splashColor: splashColor,
                onTap: () => _triggerCollapse(animated: true),
                child: Center(
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: iconColor),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    builder: (context, animatedColor, _) {
                      return Icon(
                        AppIcons.pick(
                          AppIcons.chevronDown,
                          Icons.keyboard_arrow_down_rounded,
                        ),
                        color: animatedColor ?? iconColor,
                        size: AppIcons.isDesktopPlatform ? 22 : 26,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return AppTooltip(
      message: AppLocalizations.of(context)?.collapsePlayback ??
          'Collapse Playback',
      child: buttonBody,
    );
  }

  @override
  void initState() {
    super.initState();
    _audioService = ref.read(audioServiceProvider);
    _flightController = ref.read(playbackCoverFlightControllerProvider);
    final initialMusic = ref.read(audioCurrentMusicProvider);
    _pendingArtworkBytes = initialMusic?.artworkBytes;
    _pendingArtworkPath = initialMusic?.path;

    if (ref.read(isPlaybackDrawerOpenProvider) &&
        ref
            .read(settingsServiceProvider)
            .defaultToLyricsModeOnPlaybackOpen) {
      _audioService?.setLyricsActive(true);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          ref.read(isPlaybackDrawerOpenProvider) &&
          ref
              .read(settingsServiceProvider)
              .defaultToLyricsModeOnPlaybackOpen) {
        _audioService?.setLyricsActive(true);
      }
      MemoryTrace.snapshot(
        'playbackPage:init',
        details: <String, Object?>{
          'pendingBytes': _pendingArtworkBytes?.length ?? 0,
          'pendingPath': _pendingArtworkPath ?? '-',
        },
      );
      ref.read(settingsServiceProvider).resetInactivity();
    });

    // Keep the hero flight smooth: defer background warmup until after the
    // route transition finishes. The current main layout transition is 320ms.
    _heroWarmupTimer = Timer(const Duration(milliseconds: 320), () {
      if (!mounted) return;
      _isPageEnterTransitionCompleted = true;
      _audioService?.completeHeroTransition();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _settingsService ??= ref.read(settingsServiceProvider);
  }

  @override
  void dispose() {
    _heroWarmupTimer?.cancel();
    _volumeSliderTimer?.cancel();
    _fileArtworkBytesCache.clear();
    // 播放页是封面字节的唯一长期持有者（轮播 / 背景需要原图）。
    // 页面销毁就把引用一起放掉，让大图字节随 State 一起被回收。
    _pendingArtworkBytes = null;
    _loadingPaths.clear();
    // 延迟重置，避免在 dispose 过程中触发 notifyListeners 导致的 "locked" 错误
    final settings = _settingsService;
    if (settings != null) {
      Future.microtask(() {
        settings.isUserInactive = false;
      });
    }
    // 离开播放页时，显式关闭 AudioService 的歌词激活标记。
    // 这将停止在歌曲切换时自动从网络抓取歌词，从而节省网络资源。
    // 使用已缓存的服务实例，避免在 dispose 时查找 ref/context
    final audio = _audioService;
    if (audio != null) {
      Future.microtask(() {
        audio.setLyricsActive(false);
      });
    }
    final flightController = _flightController;
    Future.microtask(() {
      flightController.setSuppressCoverFlight(false);
    });
    _lyricsTransitionResetTimer?.cancel();
    _scrubProgressNotifier.dispose();
    _blendedTopLeftIsBrightNotifier.dispose();
    super.dispose();
  }

  void _startInactivityTimer() {
    ref.read(settingsServiceProvider).resetInactivity();
  }

  void toNextMusic(AudioService audio) {
    audio.next();
  }

  /// 指针事件的最小重置间隔。
  ///
  /// [Listener] 的 move / hover 在拖动或鼠标悬停时按 100Hz 级别触发，而
  /// `resetInactivity()` 每次都会 `cancel()` 再新建一个 3 秒 `Timer`。节流到
  /// 0.5 秒一次对"无操作计时"的语义没有影响（它只需要在用户真的停下来之后
  /// 才开始计时），但把 Timer 的创建次数从每帧数次降到每秒两次。
  static const int _interactionThrottleMicros = 500 * 1000;
  int _lastInteractionAt = 0;

  void _handleInteraction({bool throttled = false}) {
    final now = DateTime.now().microsecondsSinceEpoch;
    if (throttled && now - _lastInteractionAt < _interactionThrottleMicros) {
      return;
    }
    _lastInteractionAt = now;
    _startInactivityTimer();
  }

  void _onCarouselAnimationComplete(
    Uint8List? artworkBytes,
    String? sourcePath,
  ) {
    if (!mounted) return;
    if (_isPageEnterTransitionCompleted) {
      ref.read(currentAudioDetailsProvider.notifier).loadRefinedImmediately();
    }
    if (sourcePath != null && artworkBytes != null && artworkBytes.isNotEmpty) {
      _fileArtworkBytesCache[sourcePath] = artworkBytes;
    }
    if (sourcePath == _pendingArtworkPath &&
        artworkBytes?.length == _pendingArtworkBytes?.length) {
      return;
    }
    _logPlaybackPageTrace(
      'carousel animation complete | source=$sourcePath '
      'bytes=${artworkBytes?.length ?? 0} '
      'pendingBefore=${_pendingArtworkPath ?? '-'}',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _pendingArtworkBytes = artworkBytes;
        _pendingArtworkPath = sourcePath;
      });
      MemoryTrace.snapshot(
        'playbackPage:carouselComplete',
        details: <String, Object?>{
          'source': sourcePath ?? '-',
          'bytes': artworkBytes?.length ?? 0,
        },
      );
      _logPlaybackPageTrace(
        'pending artwork updated from carousel | source=$sourcePath '
        'bytes=${artworkBytes?.length ?? 0}',
      );
    });
  }



  /// 当用户点击专辑封面时触发，切换歌词模式显示状态。
  ///
  /// 此函数的执行流程如下：
  /// 1. 切换当前的歌词模式布尔值（true -> false 或 false -> true）。
  /// 2. 调用 `setState()` 触发 UI 重绘。
  /// 3. 重绘过程中，`PlaybackHeroCard` 会接收到新的 `isLyricsMode` 状态。
  /// 4. `PlaybackHeroCard` 内部的 `TweenAnimationBuilder` 会启动一个 400ms 的动画。
  /// 5. 动画根据 `isLyricsMode` 线性插值计算封面、歌曲信息、控制栏及歌词面板的位置和尺寸，
  ///    实现从“普通模式”到“歌词模式”的平滑过渡效果（封面缩小并移至左上角，歌词面板从屏幕下方滑入并变亮）。
  void _toggleLyricsMode() {
    final settings = ref.read(settingsServiceProvider);
    if (!settings.hasShownCoverTapLyricTip) {
      settings.hasShownCoverTapLyricTip = true;
    }
    setState(() {
      _animateLyricsTransition = true;
    });
    _lyricsTransitionResetTimer?.cancel();
    _lyricsTransitionResetTimer = Timer(
      PlaybackHeroCardUiTuning.transitionDuration,
      () {
        if (mounted) {
          setState(() {
            _animateLyricsTransition = false;
          });
        }
      },
    );
    final nextLyricsMode = !ref.read(audioIsLyricsActiveProvider);
    _audioService?.setLyricsActive(nextLyricsMode);
  }

  void _flushLyricsTranslationsAfterSmallWindowExit(bool isSmallWindow) {
    final previousIsSmallWindow = _lastIsSmallWindow;
    _lastIsSmallWindow = isSmallWindow;

    if (previousIsSmallWindow != true || isSmallWindow) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ref
            .read(lyricsControllerProvider.notifier)
            .flushPendingLyricsTranslationUpdates(),
      );
    });
  }

  void _adjustVolumeFromDrag(
    AudioService audio,
    double dragDelta, {
    bool showVolumeHud = true,
  }) {
    if (showVolumeHud) {
      _ui.setVolumeHudVisible(true);
    }
    audio.setVolume(
      (audio.volume - dragDelta * 0.2).roundToDouble(),
      showVolumeHud: showVolumeHud,
    );
  }

  void _adjustVolumeFromScroll(
    AudioService audio,
    double scrollDeltaY, {
    bool showVolumeHud = true,
  }) {
    if (showVolumeHud) {
      _ui.setVolumeHudVisible(true);
    }
    audio.setVolume(
      (audio.volume - scrollDeltaY * 0.1).roundToDouble(),
      showVolumeHud: showVolumeHud,
    );
  }

  Future<void> _toggleVisualizer(AudioService audio) async {
    final nextVisible = !ref.read(audioIsVisualizerEnabledProvider);
    if (nextVisible) {
      final allowed = await checkProGate(
        context,
        ref,
        feature: ProFeature.fftVisualizer,
      );
      if (!allowed) return;
    }
    audio.setVisualizerEnabled(nextVisible);
  }

  void _cyclePlaylistMode(AudioService audio) {
    final currentMode = audio.playbackMode;
    final nextMode = AppPlaybackMode
        .values[(currentMode.index + 1) % AppPlaybackMode.values.length];
    audio.setPlaybackMode(nextMode);
  }

  Future<void> _ensureRegularWindowMode() async {
    final settings = ref.read(settingsServiceProvider);
    if (settings.isSmallWindowMode) {
      settings.isSmallWindowMode = false;
      // Allow window transition & layout rebuild to complete before showing heavy bottom sheets/dialogs
      await Future.delayed(const Duration(milliseconds: 300));
    }
  }

  Future<void> _showEqualizerPanel(BuildContext context) async {
    final allowed = await checkProGate(
      context,
      ref,
      feature: ProFeature.equalizer,
    );
    if (!allowed) return;

    if (!context.mounted) return;
    await _ensureRegularWindowMode();
    if (!context.mounted) return;

    showAppAdaptiveModal(
      context: context,
      useRootNavigator: true,
      builder: (context) => const EqualizerPanel(),
    );
  }

  void _showSleepTimerSheet(BuildContext context) {
    showAppAdaptiveModal(
      context: context,
      useRootNavigator: true,
      builder: (context) => const SleepTimerSheet(),
    );
  }

  Future<void> _showSongTagCompletionSheet(
    BuildContext context,
    AudioService audio,
  ) async {
    final allowed = await checkProGate(
      context,
      ref,
      feature: ProFeature.tagCompletion,
    );
    if (!allowed || !context.mounted) return;

    final song = ref.read(audioCurrentMusicProvider);
    if (song == null) return;
    final duration = ref.read(audioDurationProvider);

    await _ensureRegularWindowMode();
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final popped =
        await showAppModalBottomSheet<SongTagCompletionPopResult>(
          context: context,
          useRootNavigator: true,
          builder: (context) => SongTagCompletionSheet(
            songPath: song.path,
            currentTitle: song.displayName,
            currentArtist: song.artist,
            currentAlbum: song.album,
            durationMillis: duration.inMilliseconds,
          ),
        );

    if (popped == null || !context.mounted) return;
    final result = popped.selection;
    final savedToSourceFile = popped.savedToSourceFile;
    final updatedSiblings = popped.updatedDirectorySiblings;

    if (updatedSiblings.isNotEmpty) {
      final scanner = ref.read(scannerServiceProvider);
      final playlistService = ref.read(playlistServiceProvider);
      for (final sibling in updatedSiblings) {
        scanner.updateMetadataForPath(
          sibling,
          artworkBytes: result.artworkBytes,
        );
        await playlistService.updateSongMetadataByPath(
          sibling,
          artworkBytes: result.artworkBytes,
        );
      }
    }

    final successMessage = updatedSiblings.isNotEmpty
        ? l10n.tagCompletionSuccessWithDirectoryCover(
            updatedSiblings.length + 1,
          )
        : (savedToSourceFile
              ? l10n.songTagsSavedToSourceFileAndApp
              : (result.artworkBytes != null
                    ? l10n.tagCompletionSuccessWithCover
                    : l10n.tagCompletionSuccess));

    if (!context.mounted) return;
    await _applySongMetadataResult(
      messenger,
      audio: audio,
      metadata: result.metadata,
      artworkBytes: result.artworkBytes,
      successMessage: successMessage,
    );
  }

  Future<void> _showSongTagEditSheet(
    BuildContext context,
    AudioService audio,
  ) async {
    await _ensureRegularWindowMode();
    if (!context.mounted) return;

    final l10n = AppLocalizations.of(context)!;
    final song = ref.read(audioCurrentMusicProvider);
    if (song == null) return;
    final messenger = ScaffoldMessenger.of(context);

    final result = await showSongTagEditSheet(context, song: song);
    if (result == null || !context.mounted) return;

    await _applySongMetadataResult(
      messenger,
      audio: audio,
      metadata: result.metadata,
      artworkBytes: result.artworkBytes,
      successMessage: songTagEditResultMessage(l10n, result),
    );
  }

  Future<void> _applySongMetadataResult(
    ScaffoldMessengerState messenger, {
    required AudioService audio,
    required SongMetadata metadata,
    required Uint8List? artworkBytes,
    required String successMessage,
  }) async {
    final scanner = ref.read(scannerServiceProvider);
    final playlistService = ref.read(playlistServiceProvider);

    await audio.applyUpdatedSongMetadata(metadata, artworkBytes: artworkBytes);
    scanner.updateMetadataForPath(metadata, artworkBytes: artworkBytes);
    await playlistService.updateSongMetadataByPath(
      metadata,
      artworkBytes: artworkBytes,
    );

    if (mounted) {
      setState(() {
        _pendingArtworkBytes = artworkBytes;
        if (artworkBytes != null) {
          _fileArtworkBytesCache[metadata.path] = artworkBytes;
        } else {
          _fileArtworkBytesCache.remove(metadata.path);
        }
      });
    }

    if (mounted) {
      AppSnackBar.show(context, ref, SnackBar(content: Text(successMessage)));
    }
  }

  Future<void> _showTagSaveMenu(
    BuildContext context,
    AudioService audio, {
    required bool isModified,
  }) async {
    await _ensureRegularWindowMode();
    if (!context.mounted) return;

    final l10n = AppLocalizations.of(context)!;
    final currentSong = ref.read(audioCurrentMusicProvider);
    final queue = ref.read(audioPlaybackQueueProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final isEditEnabled = currentSong != null;
    final isSaveEnabled =
        currentSong != null &&
        isMetadataWritable(currentSong.path) &&
        isModified;
    final isQueueEnabled = queue.isNotEmpty;

    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppSurfacePalette.elevatedSurface(theme.colorScheme),
        title: Text(
          l10n.saveTagsToFile,
          style: TextStyle(
            color: isDark ? Colors.white : theme.colorScheme.onSurface,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                AppIcons.pick(AppIcons.edit, Icons.edit_rounded),
                color: isEditEnabled
                    ? Colors.orangeAccent
                    : (isDark ? Colors.white30 : theme.disabledColor),
              ),
              title: Text(
                l10n.editSongTagsTitle,
                style: TextStyle(
                  color: isEditEnabled
                      ? (isDark ? Colors.white : theme.colorScheme.onSurface)
                      : (isDark ? Colors.white38 : theme.disabledColor),
                ),
              ),
              enabled: isEditEnabled,
              onTap: () {
                Navigator.pop(dialogContext);
                _showSongTagEditSheet(context, audio);
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                AppIcons.pick(AppIcons.song, Icons.music_note),
                color: isSaveEnabled
                    ? Colors.blueAccent
                    : (isDark ? Colors.white30 : theme.disabledColor),
              ),
              title: Text(
                l10n.saveCurrentTagsToFile,
                style: TextStyle(
                  color: isSaveEnabled
                      ? (isDark ? Colors.white : theme.colorScheme.onSurface)
                      : (isDark ? Colors.white38 : theme.disabledColor),
                ),
              ),
              enabled: isSaveEnabled,
              onTap: () {
                Navigator.pop(dialogContext);
                _saveCurrentSongTags(audio);
              },
            ),
            ListTile(
              leading: Icon(
                AppIcons.pick(AppIcons.queue, Icons.queue_music),
                color: isQueueEnabled
                    ? Colors.greenAccent
                    : (isDark ? Colors.white30 : theme.disabledColor),
              ),
              title: Text(
                l10n.saveQueueTagsToFile,
                style: TextStyle(
                  color: isQueueEnabled
                      ? (isDark ? Colors.white : theme.colorScheme.onSurface)
                      : (isDark ? Colors.white38 : theme.disabledColor),
                ),
              ),
              enabled: isQueueEnabled,
              onTap: () {
                Navigator.pop(dialogContext);
                _saveQueueTags(audio);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              l10n.cancel,
              style: TextStyle(color: theme.colorScheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveCurrentSongTags(AudioService audio) async {
    final l10n = AppLocalizations.of(context)!;
    final snapshot = ref.read(audioSnapshotProvider);
    final song = snapshot.currentMusic;
    if (song == null) return;

    // Check if format is supported
    if (!isMetadataWritable(song.path)) {
      if (context.mounted) {
        AppSnackBar.show(
          context,
          ref,
          SnackBar(content: Text(l10n.unsupportedFormatSingle)),
        );
      }
      return;
    }

    // Show loading
    if (mounted) {
      AppSnackBar.show(context, ref, SnackBar(content: Text(l10n.savingTags)));
    }

    try {
      final success = await MetadataHelper.saveDatabaseMetadataToFile(
        song.path,
        fallbackMediaUri: song.mediaUri,
      );

      if (success) {
        final db = MetadataDatabase();
        final updatedMetadata = await db.getSongMetadata(song.path);
        if (updatedMetadata != null) {
          if (!mounted) return;
          final messenger = ScaffoldMessenger.of(context);
          await _applySongMetadataResult(
            messenger,
            audio: audio,
            metadata: updatedMetadata,
            artworkBytes: song.artworkBytes,
            successMessage: l10n.tagsSaved,
          );
        }
      } else {
        if (!mounted) return;
        final isOccupied = MetadataHelper.lastWriteError == 'file_occupied';
        showToast(
          isOccupied ? l10n.fileOccupiedByOtherApp : l10n.tagsSaveFailed,
        );
      }
    } catch (e) {
      if (!mounted) return;
      final isOccupied = MetadataHelper.lastWriteError == 'file_occupied';
      showToast(isOccupied ? l10n.fileOccupiedByOtherApp : l10n.tagsSaveFailed);
    }
  }

  Future<void> _saveQueueTags(AudioService audio) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final queue = ref.read(audioPlaybackQueueProvider);
    if (queue.isEmpty) return;

    // Show initial loading message
    AppSnackBar.show(
      context,
      ref,
      SnackBar(
        content: Text(l10n.savingTags),
        duration: const Duration(seconds: 5),
      ),
    );

    // First, get metadata from database for each song
    final db = MetadataDatabase();
    final queuePaths = queue.map((s) => s.path).toList();
    final metadataMap = <String, SongMetadata>{};

    for (final path in queuePaths) {
      final metadata = await db.getSongMetadata(path);
      if (metadata != null) {
        metadataMap[path] = metadata;
      }
    }

    // Filter songs that are modified and have writable format
    final modifiedSongs = <SongMetadata>[];
    final artworkBytesMap = <String, Uint8List?>{};
    final mediaUriMap = <String, String?>{};

    for (final song in queue) {
      if (!isMetadataWritable(song.path)) continue;

      final metadata = metadataMap[song.path];
      if (metadata != null && metadata.isModified) {
        modifiedSongs.add(metadata);
        artworkBytesMap[song.path] = song.artworkBytes;
        mediaUriMap[song.path] = song.mediaUri;
      }
    }

    if (modifiedSongs.isEmpty) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      AppSnackBar.show(
        context,
        ref,
        SnackBar(content: Text(l10n.noModifiedTagsToSave)),
      );
      return;
    }

    // Show initial snackbar with progress
    if (!mounted) return;
    messenger.hideCurrentSnackBar();
    AppSnackBar.show(
      context,
      ref,
      SnackBar(
        content: Text('${l10n.savingTags} 0/${modifiedSongs.length}'),
        duration: Duration(seconds: modifiedSongs.length + 2),
      ),
    );

    // Start background saving task
    _runBackgroundSaveTask(
      modifiedSongs,
      artworkBytesMap,
      mediaUriMap,
      messenger,
      l10n,
    );
  }

  void _runBackgroundSaveTask(
    List<SongMetadata> songs,
    Map<String, Uint8List?> artworkBytesMap,
    Map<String, String?> mediaUriMap,
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
  ) async {
    int savedCount = 0;
    int unsupportedCount = 0;
    int failedCount = 0;

    for (int i = 0; i < songs.length; i++) {
      final song = songs[i];
      final artworkBytes = artworkBytesMap[song.path];
      final mediaUri = mediaUriMap[song.path];

      final success = await MetadataHelper.saveDatabaseMetadataToFile(
        song.path,
        fallbackMediaUri: mediaUri,
      );

      if (success) {
        savedCount++;
        final db = MetadataDatabase();
        final updatedMetadata = await db.getSongMetadata(song.path);
        if (updatedMetadata != null) {
          final audio = ref.read(audioServiceProvider);
          final scanner = ref.read(scannerServiceProvider);
          final playlistService = ref.read(playlistServiceProvider);

          await audio.applyUpdatedSongMetadata(
            updatedMetadata,
            artworkBytes: artworkBytes,
          );
          scanner.updateMetadataForPath(
            updatedMetadata,
            artworkBytes: artworkBytes,
          );
          await playlistService.updateSongMetadataByPath(
            updatedMetadata,
            artworkBytes: artworkBytes,
          );
        }
      } else {
        if (isMetadataWritable(song.path)) {
          if (MetadataHelper.lastWriteError == 'file_occupied') {
            showToast(
              '${p.basename(song.path)}: ${l10n.fileOccupiedByOtherApp}',
            );
          }
          failedCount++;
        } else {
          unsupportedCount++;
        }
      }

      // Update progress snackbar
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      AppSnackBar.show(
        context,
        ref,
        SnackBar(
          content: Text('${l10n.savingTags} ${i + 1}/${songs.length}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }

    // Show final result
    if (!mounted) return;
    messenger.hideCurrentSnackBar();
    final messages = <String>[];
    if (savedCount > 0) {
      messages.add(l10n.tagsSavedCount(savedCount));
    }
    if (failedCount > 0) {
      messages.add(l10n.tagsSaveFailedCount(failedCount));
    }
    if (unsupportedCount > 0) {
      messages.add(l10n.unsupportedFormat(unsupportedCount));
    }

    AppSnackBar.show(context, ref, SnackBar(content: Text(messages.join(' '))));
  }

  void _showPlaylistModeSelector(BuildContext context, AudioService audio) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const PlaylistModeSheet(),
    );
  }

  Future<void> _showMoreMenu(BuildContext context, AudioService audio) async {
    await _ensureRegularWindowMode();
    if (!context.mounted) return;
    final settings = ref.read(settingsServiceProvider);
    showVisualizerOptionsDialog(context, audio, settings);
  }

  @override
  Widget build(BuildContext context) {
    // Separate UI status from rendering visibility to avoid flicker
    final audio = ref.read(audioServiceProvider);
    final currentMusic = ref.watch(audioCurrentMusicProvider);
    final isEffectiveWaveform = ref.watch(isEffectiveWaveformEnabledProvider);
    final size = MediaQuery.sizeOf(context);
    final settings = ref.watch(settingsServiceProvider);
    final bool isSmallWin = PlaybackPageUiTuning.isSmallWindow(
      size,
      isWaveformEnabled: isEffectiveWaveform,
      isSmallWindowMode: settings.isSmallWindowMode,
    );
    ref.listen<bool>(isPlaybackDrawerOpenProvider, (previous, next) {
      if (next && previous != true) {
        _resetLyricsTransitionAnimation();
        if (ref.read(settingsServiceProvider).defaultToLyricsModeOnPlaybackOpen) {
          audio.setLyricsActive(true);
        }
      } else if (!next && previous == true) {
        _resetLyricsTransitionAnimation();
        final defaultLyrics =
            ref.read(settingsServiceProvider).defaultToLyricsModeOnPlaybackOpen;
        if (!defaultLyrics) {
          // 如果未开启「进入默认歌词模式」，等抽屉完全滑出屏幕后（350ms）再在后台静默重置，
          // 避免在抽屉退出动画（280ms）进行中把歌词模式切掉导致界面突变。
          Future.delayed(const Duration(milliseconds: 350), () {
            if (mounted && !ref.read(isPlaybackDrawerOpenProvider)) {
              audio.setLyricsActive(false);
            }
          });
        }
      }
    });
    ref.listen<bool>(
      settingsServiceProvider.select((s) => s.defaultToLyricsModeOnPlaybackOpen),
      (previous, next) {
        if (next && ref.read(isPlaybackDrawerOpenProvider)) {
          audio.setLyricsActive(true);
        }
      },
    );
    ref.listen<MusicFile?>(audioCurrentMusicProvider, (previous, next) {
      if (!mounted) return;
      if (isSmallWin) {
        if (next?.path == _pendingArtworkPath &&
            next?.artworkBytes?.length == _pendingArtworkBytes?.length) {
          return;
        }
        _logPlaybackPageTrace(
          'currentMusic listener | prev=${previous?.path ?? '-'} '
          'next=${next?.path ?? '-'} '
          'prevBytes=${previous?.artworkBytes?.length ?? 0} '
          'nextBytes=${next?.artworkBytes?.length ?? 0} '
          'pendingBefore=${_pendingArtworkPath ?? '-'}',
        );
        setState(() {
          _pendingArtworkBytes = next?.artworkBytes;
          _pendingArtworkPath = next?.path;
        });
        _logPlaybackPageTrace(
          'currentMusic listener applied pending | pendingAfter=${_pendingArtworkPath ?? '-'} '
          'bytes=${_pendingArtworkBytes?.length ?? 0}',
        );
      }
    });
    final currentMetadataAsync = currentMusic != null
        ? ref.watch(songMetadataProvider(currentMusic.path))
        : null;
    final isModified = currentMetadataAsync?.value?.isModified ?? false;
    final isLyricsMode = ref.watch(audioIsLyricsActiveProvider);
    final isVisualizerEnabled = ref.watch(audioIsVisualizerEnabledProvider);
    final isTransitioning = ref.watch(audioIsTransitioningProvider);
    final shouldDrawVisualizer = isVisualizerEnabled && !isTransitioning;
    final backgroundType = ref.watch(effectivePlaybackBackgroundTypeProvider);

    return Listener(
      onPointerDown: (event) {
        _handleInteraction();
      },
      onPointerMove: (event) => _handleInteraction(throttled: true),
      onPointerHover: (event) => _handleInteraction(throttled: true),
      child: Builder(
        builder: (context) {
          final size = MediaQuery.sizeOf(context);
          final targetPlatform = Theme.of(context).platform;
          final isDesktop = targetPlatform == TargetPlatform.windows ||
              targetPlatform == TargetPlatform.macOS ||
              targetPlatform == TargetPlatform.linux;
          final isMobile = targetPlatform == TargetPlatform.android ||
              targetPlatform == TargetPlatform.iOS;
          // 这里原来又 ref.watch 了一次 settingsServiceProvider，与 build 顶部
          // 那次重复；订阅同一 provider 只会有一份依赖，删掉避免误以为有两处。
          final bool isSmallWin = PlaybackPageUiTuning.isSmallWindow(
            size,
            isWaveformEnabled: isEffectiveWaveform,
            isSmallWindowMode: settings.isSmallWindowMode,
          );
          final bool isRightDrawerOpen =
              isDesktop && !isSmallWin && ref.watch(rightQueueDrawerProvider);
          final double rightDrawerWidth = isRightDrawerOpen
              ? ref.watch(rightQueueDrawerWidthProvider)
              : 0.0;
          final Size effectiveViewportSize =
              resolvePlaybackEffectiveViewportSize(
                windowSize: size,
                isDesktop: isDesktop,
                isSmallWindow: isSmallWin,
                isRightQueueDrawerOpen: isRightDrawerOpen,
                rightQueueDrawerWidth: rightDrawerWidth,
              );
          // 这里原来是 OrientationBuilder，而它内部就是 LayoutBuilder：
          // 布局构建器会把整棵页面子树的重建推迟到 layout 阶段，任何页面级
          // setState 都要在布局期再全量重建一遍，是拖动卡顿的放大器。
          // 桌面端展开右侧队列抽屉时扣除抽屉宽度，确保方向判定与 main_layout.dart 一致；
          // 保留 Builder 只是为了不改动下面这一大段闭包的缩进。
          final orientation =
              effectiveViewportSize.width > effectiveViewportSize.height
              ? Orientation.landscape
              : Orientation.portrait;
          final l10n = AppLocalizations.of(context)!;
          _flushLyricsTranslationsAfterSmallWindowExit(isSmallWin);
          final isLandscape =
              !isSmallWin && (orientation == Orientation.landscape);
          final bool showCoverTip = !settings.hasShownCoverTapLyricTip &&
              !isLyricsMode &&
              !isSmallWin &&
              currentMusic != null;
          final bool showLyricsTip = !settings.hasShownLyricsMenuTip &&
              isLyricsMode &&
              !isSmallWin &&
              currentMusic != null;

          if (_lastOrientation != orientation) {
            _lastOrientation = orientation;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              audio.applyVisualizerSettings(orientation: orientation);
            });
          }
          final bottomPadding = MediaQuery.paddingOf(context).bottom;

          final shouldReserveBottomNavSpace = false;

          // In portrait mode, FloatingDockBottomBar is positioned in a Stack over the content with height (60 + bottomPadding)
          // unless immersive tab bar hides it, in which case only the system safe area (bottomPadding) is reserved.
          // Both normal mode and lyrics mode are rendered full-height, and PlaybackHeroCard internally reserves this height.
          double effectiveBottomPadding = bottomPadding;
          final lyricsBottomSpacerHeight = 0.0;
          final double lyricsBottomTabBarHeight =
              PlaybackPageUiTuning.portraitBottomTabBarHeight(
                isLandscape: isLandscape,
                isSmallWin: isSmallWin,
                isImmersiveTabBarEnabled: settings.isImmersiveTabBarEnabled,
                bottomPadding: bottomPadding,
              );

          if (!isLandscape && !isSmallWin) {
            effectiveBottomPadding = 0.0;
          }

          final smallWindowPanelMode = settings.smallWindowBottomPanelMode;
          final showMiniPanel =
              isSmallWin &&
              smallWindowPanelMode != SmallWindowBottomPanelMode.collapsed;

          final isTablet = size.shortestSide >=
              AppOrientationManager.tabletShortestSideBreakpoint;
          final isMobilePhone = isMobile && !isTablet;
          final bool isMobileWindowedMode =
              !isDesktop && isWindowedEnvironment(context);
          final bool isBlendedCoverEligible = isBlendedArtworkLayoutEligible(
            isDesktop: isDesktop,
            isSmallWindow: isSmallWin,
            isMobileWindowedMode: isMobileWindowedMode,
            viewportSize: effectiveViewportSize,
          );
          final int resolvedBackgroundType =
              (backgroundType == kPlaybackBackgroundBlendedArtwork &&
                      !isBlendedCoverEligible)
                  ? 0
                  : backgroundType;
          final bool isBlendedCoverActive =
              resolvedBackgroundType == kPlaybackBackgroundBlendedArtwork;
          final bool suppressCoverFlight =
              isBlendedCoverActive && !(!isLandscape && isLyricsMode);
          if (_lastSuppressCoverFlight != suppressCoverFlight) {
            _lastSuppressCoverFlight = suppressCoverFlight;
            final flightController = _flightController;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              flightController.setSuppressCoverFlight(suppressCoverFlight);
            });
          }

          final viewPadding = MediaQuery.paddingOf(context);
          final resolvedContentPadding = PlaybackPageUiTuning.contentPadding(
            isLandscape: isLandscape,
            isLyricsMode: isLyricsMode,
            bottomPadding: effectiveBottomPadding,
            reserveBottomNavSpace: shouldReserveBottomNavSpace,
            isSmallWin: isSmallWin,
            isMobilePhone: isMobilePhone,
          );
          final double safeLeft = !isLandscape ? viewPadding.left : 0.0;
          final double safeTop = !isLandscape ? viewPadding.top : 0.0;
          final double topSpacer =
              isDesktop ? PlaybackPageUiTuning.desktopTopSpacer : 0.0;
          final Offset cardOriginOffset = Offset(
            safeLeft + resolvedContentPadding.left,
            safeTop + resolvedContentPadding.top + topSpacer,
          );
          final double effectiveCardWidth = math.max(
            0.0,
            effectiveViewportSize.width -
                (!isLandscape ? (viewPadding.left + viewPadding.right) : 0.0) -
                resolvedContentPadding.horizontal,
          );
          final double effectiveCardHeight = math.max(
            0.0,
            effectiveViewportSize.height -
                (!isLandscape ? viewPadding.top : 0.0) -
                resolvedContentPadding.vertical -
                topSpacer -
                ((isLandscape && isDesktop)
                    ? PlaybackPageUiTuning.desktopTopSpacer
                    : 0.0),
          );
          final bool isCompactLandscapeLyrics = isLandscape &&
              PlaybackHeroCardUiTuning.isCompactLandscapeLyrics(
                width: effectiveCardWidth,
                height: effectiveCardHeight,
                screenHeight:
                    logicalDisplaySizeOf(context)?.height ?? effectiveCardHeight,
                isWaveformEnabled: isEffectiveWaveform,
                collapseButtonsInLandscapeLyrics:
                    settings.collapseButtonsInLandscapeLyrics,
                showAudioInfo: ref.watch(showPlaybackAudioInfoRowProvider),
                uiScale: settings.uiScale,
              );

          Widget buildPlayerCardWithOrigin() {
            return Builder(
              builder: (context) {
                final isNext = ref.watch(audioLastActionNextProvider) ?? true;
                final currentMusic = ref.watch(audioCurrentMusicProvider);
                final duration = ref.watch(audioDurationProvider);
                final isVisualizerEnabled = ref.watch(
                  audioIsVisualizerEnabledProvider,
                );

                return PlaybackHeroCard(
                  coverKey: _coverKey,
                  lyricsKey: _lyricsKey,
                  cardOriginOffset: cardOriginOffset,
                  isMini: false,
                  isLandscape: isLandscape,
                  isLyricsMode: isLyricsMode,
                  isBlendedCoverMode: isBlendedCoverActive,
                  animateLyricsTransition: _animateLyricsTransition,
                  isNext: isNext,
                  lyricsBottomSpacerHeight: lyricsBottomSpacerHeight,
                  lyricsBottomTabBarHeight: lyricsBottomTabBarHeight,
                  scrubProgressListenable: _scrubProgressNotifier,
                  showVisualizerToggle: isVisualizerEnabled,
                  onShowMoreMenu: () => _showMoreMenu(context, audio),
                  onCyclePlaylistMode: () => _cyclePlaylistMode(audio),
                  onShowPlaylistModeSelector: () =>
                      _showPlaylistModeSelector(context, audio),
                  onScrubbing: (val) {
                    if (_scrubProgressNotifier.value == null) {
                      _handleInteraction();
                    }
                    _scrubProgressNotifier.value = val.clamp(0.0, 1.0);
                  },
                  onSeek: (val) {
                    final target = Duration(
                      milliseconds: (val * duration.inMilliseconds).round(),
                    );
                    _scrubProgressNotifier.value = null;
                    audio.seek(target);
                  },
                  onToggleVisualizer: () => _toggleVisualizer(audio),
                  onTagCompletionTap: currentMusic == null
                      ? null
                      : () => _showSongTagCompletionSheet(context, audio),
                  onTagCompletionLongPress: currentMusic == null
                      ? null
                      : () => _showTagSaveMenu(
                          context,
                          audio,
                          isModified: isModified,
                        ),
                  onSleepTimerTap: () => _showSleepTimerSheet(context),
                  onEqualizerTap: () => _showEqualizerPanel(context),
                  onCoverTap: _toggleLyricsMode,
                  onPrevious: audio.previous,
                  onPlayPause: audio.togglePlay,
                  onNext: () => toNextMusic(audio),
                  onVolumeTap: () {
                    _handleInteraction();
                    setState(() {
                      _showVolumeSlider = !_showVolumeSlider;
                      if (_showVolumeSlider) {
                        _startVolumeSliderTimer();
                      } else {
                        _cancelVolumeSliderTimer();
                      }
                    });
                  },
                  onVolumeDrag: (delta) {
                    _handleInteraction();
                    _adjustVolumeFromDrag(audio, delta);
                  },
                  onVolumeScroll: (deltaY) {
                    _handleInteraction();
                    _adjustVolumeFromScroll(audio, deltaY);
                  },
                  onCarouselAnimationComplete: _onCarouselAnimationComplete,
                );
              },
            );
          }

          final content = SafeArea(
            left: !isLandscape,
            top: !isLandscape,
            right: !isLandscape,
            bottom: false,
            child: AnimatedPadding(
              duration: _animateLyricsTransition
                  ? const Duration(milliseconds: 400)
                  : Duration.zero,
              curve: Curves.fastOutSlowIn,
              padding: resolvedContentPadding,
              child: Column(
                children: [
                  if (isDesktop)
                    const DragToMoveArea(
                      child: SizedBox(
                        height: PlaybackPageUiTuning.desktopTopSpacer,
                      ),
                    ),
                  if (showMiniPanel) ...[
                    SizedBox(
                      height: 360.0 - (isDesktop ? PlaybackPageUiTuning.desktopTopSpacer : 0.0),
                      child: Center(child: buildPlayerCardWithOrigin()),
                    ),
                    Expanded(
                      child: switch (smallWindowPanelMode) {
                        SmallWindowBottomPanelMode.queue =>
                          const MiniQueueView(),
                        SmallWindowBottomPanelMode.lyrics =>
                          const MiniLyricsView(),
                        SmallWindowBottomPanelMode.collapsed =>
                          const SizedBox.shrink(),
                      },
                    ),
                  ] else
                    Expanded(child: Center(child: buildPlayerCardWithOrigin())),
                  if (isLandscape && isDesktop)
                    const SizedBox(
                      height: PlaybackPageUiTuning.desktopTopSpacer,
                    ),
                ],
              ),
            ),
          );

          final bool enableDragDismiss =
              (Platform.isAndroid || Platform.isIOS) && !isSmallWin;
          final bool showTopDragHandle = shouldShowPlaybackTopDragHandle(
            enableDragDismiss: enableDragDismiss,
            settingEnabled: settings.showPlaybackTopDragHandle,
            isLandscape: isLandscape,
            isWindowed: isMobileWindowedMode,
            statusBarMode: settings.playbackStatusBarMode,
          );

          final double safeTopInset = math.max(
            MediaQuery.paddingOf(context).top,
            MediaQuery.viewPaddingOf(context).top,
          );

          final double collapseButtonTop;
          if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
            collapseButtonTop = 44.0;
          } else if (Platform.isIOS) {
            final isTablet =
                MediaQuery.sizeOf(context).shortestSide >=
                AppOrientationManager.tabletShortestSideBreakpoint;
            collapseButtonTop = isTablet
                ? math.max(56.0, safeTopInset + 8.0)
                : math.max(12.0, safeTopInset + 8.0);
          } else {
            collapseButtonTop = math.max(12.0, safeTopInset + 8.0);
          }
          final double collapseButtonLeft = math.max(
            16.0,
            MediaQuery.paddingOf(context).left + 8.0,
          );

          if (isDesktop && isSmallWin) {
            _mountSmallWinBackground = true;
          }
          final bool shouldMountSmallWinBackground =
              isDesktop && (isSmallWin || _mountSmallWinBackground);

          final Widget backgroundLayers = ClipRect(
            child: RepaintBoundary(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Colors.black),
                IgnorePointer(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    opacity: isSmallWin ? 0.0 : 1.0,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 800),
                      child: _buildBackgroundWidget(
                        context,
                        resolvedBackgroundType,
                        settings,
                        forceSmallWin: false,
                        isLandscape: isLandscape,
                        isLyricsMode: isLyricsMode,
                        isCompactLandscapeLyrics: isCompactLandscapeLyrics,
                        keySuffix: 'normal',
                      ),
                    ),
                  ),
                ),
                IgnorePointer(
                  ignoring: !isSmallWin,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    opacity: isSmallWin ? 1.0 : 0.0,
                    onEnd: () {
                      if (!isSmallWin && _mountSmallWinBackground && mounted) {
                        setState(() {
                          _mountSmallWinBackground = false;
                        });
                      }
                    },
                    // 小窗背景层仅桌面端且处于小窗（或小窗退场淡出）时按需挂载，
                    // 避免桌面常规窗口进入播放页首帧时仍构建并布局隐藏的
                    // LayoutBuilder / 双背景树（含 ImageFiltered / ShaderMask）。
                    child: shouldMountSmallWinBackground
                        ? Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: ClipRect(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 800),
                                    child: _buildBackgroundWidget(
                                      context,
                                      resolvedBackgroundType,
                                      settings,
                                      forceSmallWin: true,
                                      isLandscape: isLandscape,
                                      isLyricsMode: isLyricsMode,
                                      keySuffix: 'small_clear',
                                    ),
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final progressBarStyle = ref.watch(
                                      effectiveProgressBarStyleProvider,
                                    );
                                    final showAudioInfo = ref.watch(
                                      showPlaybackAudioInfoRowProvider,
                                    );
                                    final isScrollingWaveform =
                                        progressBarStyle ==
                                        ProgressBarStyle.scrollingWaveform;
                                    final isFullWaveform =
                                        progressBarStyle ==
                                        ProgressBarStyle.fullWaveform;
                                    final isOverlayStyle = isScrollingWaveform;
                                    const double scaleFactor = 0.82;

                                    final pNormalControlsBaseIdealHeight =
                                        (PlaybackHeroCardUiTuning
                                                .controlsTopButtonsHeight +
                                            (isOverlayStyle
                                                ? PlaybackHeroCardUiTuning
                                                      .waveformStandardTimeRowSpacing
                                                : PlaybackHeroCardUiTuning
                                                      .controlsRowPortraitGap) +
                                            (isOverlayStyle
                                                ? PlaybackHeroCardUiTuning
                                                      .waveformOverlayHeight
                                                : (isFullWaveform
                                                      ? PlaybackHeroCardUiTuning
                                                            .waveformStaticPortraitHeight
                                                      : 48.0)) +
                                            (isOverlayStyle
                                                ? (PlaybackHeroCardUiTuning
                                                          .waveformOverlayTimeTopGap +
                                                      PlaybackHeroCardUiTuning
                                                          .waveformOverlayTimeRowHeight)
                                                : (8.0 +
                                                      PlaybackHeroCardUiTuning
                                                          .controlsTimeRowHeight +
                                                      PlaybackHeroCardUiTuning
                                                          .controlsRowPortraitGap +
                                                      PlaybackHeroCardUiTuning
                                                          .controlsMainButtonsHeight)) +
                                            (showAudioInfo
                                                ? ((isOverlayStyle
                                                          ? PlaybackHeroCardUiTuning
                                                                .waveformOverlayAudioInfoGap
                                                          : PlaybackHeroCardUiTuning
                                                                .audioInfoGap) +
                                                      PlaybackHeroCardUiTuning
                                                          .audioInfoHeight)
                                                : 0.0)) *
                                        scaleFactor;

                                    final pNormalScale =
                                        PlaybackHeroCardUiTuning
                                            .portraitControlsScale(
                                              size.width,
                                              height: size.height,
                                              isSmallWindow: isSmallWin,
                                            );
                                    final double maxControlsHeightFactor =
                                        isSmallWin
                                        ? 0.85
                                        : PlaybackHeroCardUiTuning
                                              .pControlsHeightFactor;
                                    final pNormalControlsHeight =
                                        (pNormalControlsBaseIdealHeight *
                                                pNormalScale)
                                            .clamp(
                                              0.0,
                                              size.height *
                                                  maxControlsHeightFactor,
                                            )
                                            .ceilToDouble();
                                    final pNormalInfoHeight =
                                        PlaybackHeroCardUiTuning.pInfoHeight *
                                        pNormalScale;
                                    final pNormalBottomLimit =
                                        size.height -
                                        PlaybackHeroCardUiTuning
                                            .portraitBottomReservedSpace;

                                    const double bottomPadding = 12.0;
                                    final pNormalControlsTop =
                                        pNormalBottomLimit -
                                        pNormalControlsHeight -
                                        bottomPadding;
                                    final pNormalInfoTop =
                                        pNormalControlsTop -
                                        pNormalInfoHeight -
                                        4.0;

                                    final double fadeStart =
                                        (pNormalInfoTop - 48.0) / size.height;
                                    final double fadeEnd =
                                        pNormalInfoTop / size.height;
                                    final double clampedStart = fadeStart.clamp(
                                      0.0,
                                      1.0,
                                    );
                                    final double clampedEnd = fadeEnd.clamp(
                                      0.0,
                                      1.0,
                                    );

                                    if (showMiniPanel) {
                                      // 小窗队列 / 小窗歌词模式统一对整块小窗做模糊，
                                      // 上下两个面板共享同一层背景，不再做分区处理。
                                      return ClipRect(
                                        child: AppBackdropFilter(
                                          filter: AppBlur.heavyFilter,
                                          child: const SizedBox.expand(),
                                        ),
                                      );
                                    }

                                    final Widget blurredBackground =
                                        ImageFiltered(
                                          imageFilter: AppBlur.heavyFilter,
                                          child: AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 800,
                                            ),
                                            child: _buildBackgroundWidget(
                                              context,
                                              resolvedBackgroundType,
                                              settings,
                                              forceSmallWin: true,
                                              isLandscape: isLandscape,
                                              isLyricsMode: isLyricsMode,
                                              keySuffix: 'small_blurred',
                                            ),
                                          ),
                                        );

                                    return ClipRect(
                                      child: ShaderMask(
                                        shaderCallback: (rect) {
                                          return LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: const [
                                              Colors.transparent,
                                              Colors.black,
                                            ],
                                            stops: [clampedStart, clampedEnd],
                                          ).createShader(rect);
                                        },
                                        blendMode: BlendMode.dstIn,
                                        child: blurredBackground,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
                _buildBackgroundScrim(
                  isLyricsMode,
                  resolvedBackgroundType,
                  settings,
                  isSmallWin,
                ),
                if (shouldDrawVisualizer)
                  PlaybackVisualizerLayer(orientation: orientation),
                _buildLyricsModeScrim(
                  isLyricsMode,
                  resolvedBackgroundType,
                  settings,
                  isSmallWin,
                ),
              ],
            ),
          ),
          );

          final Widget topOverlays = Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: PlaybackPageUiTuning.statusBannerTop,
                child: SafeArea(
                  bottom: false,
                  child: LyricsTaskStatusBanner(
                    key: const ValueKey('lyrics_task_status_banner'),
                  ),
                ),
              ),
              if (_showVolumeSlider)
                Builder(
                  builder: (context) {
                    final volume = ref.watch(audioVolumeProvider);
                    final isMuted = ref.watch(audioIsMutedProvider);
                    return VolumeSliderOverlay(
                      volume: volume,
                      isMuted: isMuted,
                      onToggleMute: () {
                        _handleInteraction();
                        _startVolumeSliderTimer();
                        audio.toggleMute();
                      },
                      onVolumeChanged: (val) {
                        _handleInteraction();
                        _startVolumeSliderTimer();
                        audio.setVolume(
                          val.roundToDouble(),
                          showVolumeHud: false,
                        );
                      },
                      onDismiss: () {
                        _cancelVolumeSliderTimer();
                        setState(() => _showVolumeSlider = false);
                      },
                      isLandscape: isLandscape,
                      getVolumeIcon: AppIcons.isDesktopPlatform
                          ? getModernVolumeIcon
                          : getVolumeIcon,
                      onDrag: (delta) {
                        _startVolumeSliderTimer();
                        _adjustVolumeFromDrag(
                          audio,
                          delta,
                          showVolumeHud: false,
                        );
                      },
                      onScroll: (deltaY) {
                        _startVolumeSliderTimer();
                        _adjustVolumeFromScroll(
                          audio,
                          deltaY,
                          showVolumeHud: false,
                        );
                      },
                      onInteraction: () {
                        _handleInteraction();
                        _startVolumeSliderTimer();
                      },
                    );
                  },
                ),
              if (showCoverTip)
                _TipOverlay(
                  targetKey: _coverKey,
                  isLandscape: isLandscape,
                  isLyricsMode: false,
                  onDismiss: () {
                    settings.hasShownCoverTapLyricTip = true;
                  },
                  tipCard: _buildTipCard(
                    context,
                    tipText: l10n.tapCoverToEnterLyricsMode,
                    onDismiss: () {
                      settings.hasShownCoverTapLyricTip = true;
                    },
                  ),
                )
              else if (showLyricsTip)
                _TipOverlay(
                  targetKey: _lyricsKey,
                  isLandscape: isLandscape,
                  isLyricsMode: true,
                  onDismiss: () {
                    settings.hasShownLyricsMenuTip = true;
                  },
                  tipCard: _buildTipCard(
                    context,
                    tipText: l10n.longPressLyricsPanelToOpenMenu,
                    onDismiss: () {
                      settings.hasShownLyricsMenuTip = true;
                    },
                  ),
                ),
              if (showTopDragHandle)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(top: safeTopInset + 8.0),
                      child: _buildTopDragHandle(),
                    ),
                  ),
                ),
              if (!isSmallWin)
                Positioned(
                  top: collapseButtonTop,
                  left: collapseButtonLeft,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: widget.isMouseActive ? 1.0 : 0.0,
                    curve: Curves.easeInOut,
                    child: IgnorePointer(
                      ignoring: !widget.isMouseActive,
                      child: isBlendedCoverActive
                          ? ValueListenableBuilder<bool>(
                              valueListenable: _blendedTopLeftIsBrightNotifier,
                              builder: (context, isLightBg, _) {
                                return _buildPlaybackCollapseButton(
                                  context,
                                  isLightBackground: isLightBg,
                                );
                              },
                            )
                          : _buildPlaybackCollapseButton(context),
                    ),
                  ),
                ),
            ],
          );

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: backgroundLayers),
              Positioned.fill(
                child: RepaintBoundary(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onVerticalDragDown: (!isLyricsMode && enableDragDismiss)
                        ? _handleVerticalDragDown
                        : null,
                    onVerticalDragStart: (!isLyricsMode && enableDragDismiss)
                        ? _handleVerticalDragStart
                        : null,
                    onVerticalDragUpdate: (!isLyricsMode && enableDragDismiss)
                        ? _handleVerticalDragUpdate
                        : null,
                    onVerticalDragEnd: (!isLyricsMode && enableDragDismiss)
                        ? _handleVerticalDragEnd
                        : null,
                    onVerticalDragCancel: (!isLyricsMode && enableDragDismiss)
                        ? _handleVerticalDragCancel
                        : null,
                    child: content,
                  ),
                ),
              ),
              Positioned.fill(child: topOverlays),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBackgroundWidget(
    BuildContext context,
    int backgroundType,
    SettingsService settings, {
    bool? forceSmallWin,
    bool isLandscape = true,
    bool isLyricsMode = false,
    bool isCompactLandscapeLyrics = false,
    String? keySuffix,
  }) {
    final int effectiveType =
        (forceSmallWin == true &&
                backgroundType == kPlaybackBackgroundBlendedArtwork)
            ? 0
            : backgroundType;
    final Widget content;
    switch (effectiveType) {
      case 1:
        content = RepaintBoundary(
          key: ValueKey('mesh_gradient_bg_${keySuffix ?? 'default'}'),
          child: const DynamicMeshBackground(),
        );
        break;
      case 4:
        content = RepaintBoundary(
          key: ValueKey('mesh_flow_bg_${keySuffix ?? 'default'}'),
          child: const MeshFlowBackground(),
        );
        break;
      case kPlaybackBackgroundBlendedArtwork:
        content = _buildBlendedArtworkBackground(
          context,
          settings,
          isLandscape: isLandscape,
          isLyricsMode: isLyricsMode,
          isCompactLandscapeLyrics: isCompactLandscapeLyrics,
          keySuffix: keySuffix,
        );
        break;
      case 2:
        content = Container(
          key: ValueKey(
            'solid_color_bg_${settings.playbackBackgroundColor}_${keySuffix ?? 'default'}',
          ),
          color: Color(settings.playbackBackgroundColor),
          width: double.infinity,
          height: double.infinity,
        );
        break;
      case 3:
        final path = settings.playbackBackgroundCustomImagePath;
        if (!_pathExists(path)) {
          content = Container(
            key: ValueKey('custom_image_empty_${keySuffix ?? 'default'}'),
            color: Colors.black,
            width: double.infinity,
            height: double.infinity,
          );
        } else {
          final imageWidget = Image.file(
            File(path),
            key: ValueKey('custom_image_bg_${path}_${keySuffix ?? 'default'}'),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.black,
                width: double.infinity,
                height: double.infinity,
                child: Center(
                  child: Icon(
                    AppIcons.pick(AppIcons.imageBroken, Icons.broken_image_rounded),
                    color: Colors.white24,
                    size: 48,
                  ),
                ),
              );
            },
          );
          final size = MediaQuery.sizeOf(context);
          final bool isSmallWinValue =
              forceSmallWin ??
              PlaybackPageUiTuning.isSmallWindow(
                size,
                isWaveformEnabled: ref.read(isEffectiveWaveformEnabledProvider),
                isSmallWindowMode: settings.isSmallWindowMode,
              );
          final blur = settings.playbackCustomImageBlurSigma;
          if (blur > 0.0 && !isSmallWinValue) {
            content = ImageFiltered(
              key: ValueKey(
                'custom_image_bg_blurred_${path}_${keySuffix ?? 'default'}',
              ),
              imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: Transform.scale(scale: 1.2, child: imageWidget),
            );
          } else {
            content = Transform.scale(scale: 1.2, child: imageWidget);
          }
        }
        break;
      case 0:
      default:
        content = _buildBlurredBackground(
          context,
          settings,
          forceSmallWin: forceSmallWin,
          keySuffix: keySuffix,
        );
        break;
    }
    return ExcludeSemantics(child: content);
  }

  Widget _buildBackgroundScrim(
    bool isLyricsMode,
    int backgroundType,
    SettingsService settings,
    bool isSmallWin,
  ) {
    double opacity = 0.0;
    if (backgroundType == 1 || backgroundType == 4) {
      // v1（mesh_gradient）与 v2（mesh_flow）各自持有暗色层不透明度：
      // 网格地形自带明暗层次，v1 的纯色流体渐变需要更强的托底。
      final double normalOpacity = backgroundType == 1
          ? settings.playbackMeshGradientNormalOpacity
          : settings.playbackMeshBackgroundNormalOpacity;
      if (settings.playbackMeshBackgroundAutoDarkLayer) {
        final themeColors = ref.watch(audioCurrentThemeColorsMapProvider);
        final dynamicStartColor = ref.watch(audioDynamicStartColorProvider);
        final dynamicEndColor = ref.watch(audioDynamicEndColorProvider);
        final colors = ThemeColorHelper.resolveMeshColors(
          themeColors,
          dynamicStartColor: dynamicStartColor,
          dynamicEndColor: dynamicEndColor,
        );
        final double baseTargetOpacity = normalOpacity > 0.0
            ? normalOpacity
            : 0.30;
        opacity = ThemeColorHelper.calculateAutoMeshDarkOpacity(
          colors,
          targetOpacity: baseTargetOpacity,
        );
      } else {
        opacity = normalOpacity;
      }
    } else if (backgroundType == 0 || backgroundType == 2 || backgroundType == 3) {
      opacity = settings.playbackBackgroundNormalOpacity;
    }

    final double targetOpacity =
        (isSmallWin || backgroundType == kPlaybackBackgroundBlendedArtwork)
            ? 0.0
            : (isLyricsMode ? 0.0 : 1.0);

    return Positioned.fill(
      child: ExcludeSemantics(
        child: AnimatedOpacity(
          duration: _animateLyricsTransition
              ? PlaybackHeroCardUiTuning.transitionDuration
              : Duration.zero,
          curve: Curves.fastOutSlowIn,
          opacity: targetOpacity,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: settings.playbackRadialGradientEnabled
                    ? null
                    : Colors.black.withValues(alpha: opacity),
                gradient: settings.playbackRadialGradientEnabled
                    ? RadialGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: opacity),
                        ],
                        stops: const [0.1, 1.0],
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLyricsModeScrim(
    bool isLyricsMode,
    int backgroundType,
    SettingsService settings,
    bool isSmallWin,
  ) {
    double opacity = SettingsService.defaultPlaybackBackgroundLyricsOpacity;
    if (backgroundType == kPlaybackBackgroundBlendedArtwork) {
      opacity = 0.0;
    } else if (backgroundType == 1) {
      opacity = settings.playbackMeshGradientLyricsOpacity;
    } else if (backgroundType == 4) {
      opacity = settings.playbackMeshBackgroundLyricsOpacity;
    } else if (backgroundType == 0 || backgroundType == 2 || backgroundType == 3) {
      opacity = settings.playbackBackgroundLyricsOpacity;
    }

    return Positioned.fill(
      child: AnimatedOpacity(
        duration: _animateLyricsTransition
            ? PlaybackHeroCardUiTuning.transitionDuration
            : Duration.zero,
        curve: Curves.fastOutSlowIn,
        opacity: isSmallWin || !isLyricsMode ? 0.0 : 1.0,
        child: IgnorePointer(
          child: ColoredBox(color: Colors.black.withValues(alpha: opacity)),
        ),
      ),
    );
  }

  ({
    String songKey,
    Uint8List? cachedBytes,
    String? artworkPath,
    String? thumbnailPath,
  }) _resolveCurrentArtworkForBackground(
    BuildContext context, {
    required bool isSmallWinValue,
  }) {
    final currentMusic = ref.watch(audioCurrentMusicProvider);
    final String? songPath = isSmallWinValue
        ? currentMusic?.path
        : (_pendingArtworkPath ?? currentMusic?.path);
    final songKey = songPath ?? 'empty';

    final metadata = songPath != null
        ? ref.read(scannerServiceProvider).metadataMap[songPath]
        : null;
    String? safeDecode(String? uri) {
      if (uri == null) return null;
      try {
        return Uri.decodeFull(uri);
      } catch (_) {
        return uri;
      }
    }

    final decodedSongPath = safeDecode(songPath);
    final isCurrentSong =
        songPath == currentMusic?.path ||
        (currentMusic != null &&
            decodedSongPath != null &&
            safeDecode(currentMusic.path) == decodedSongPath);
    final isPendingSong =
        songPath == _pendingArtworkPath ||
        (_pendingArtworkPath != null &&
            decodedSongPath != null &&
            safeDecode(_pendingArtworkPath) == decodedSongPath);

    final rawArtworkPath =
        metadata?.artworkPath ??
        (isCurrentSong ? currentMusic?.artworkPath : null);
    final artworkPath = rawArtworkPath != null
        ? ScannerPathUtils.resolveIosSandboxPath(rawArtworkPath)
        : null;
    final rawThumbnailPath =
        metadata?.thumbnailPath ??
        (isCurrentSong ? currentMusic?.thumbnailPath : null);
    final thumbnailPath = rawThumbnailPath != null
        ? ScannerPathUtils.resolveIosSandboxPath(rawThumbnailPath)
        : null;
    final audioService = ref.read(audioServiceProvider);
    final Uint8List? cachedArtworkBytes = songPath != null
        ? audioService.getCachedArtwork(songPath)
        : null;

    // 封面被清除后，`_pendingArtworkBytes` / `_fileArtworkBytesCache`
    // 里还留着旧字节（这两份缓存只在切歌 / 轮播回调时刷新，不感知
    // 「封面被删」）。曲库记录明确说这首歌没有封面、队列与封面缓存里
    // 也都没有字节时，这几层兜底必须让位——否则背景会一直贴着那张
    // 已经被删掉的图。只要还有任何一份字节可用，就维持原有优先级
    // （冷启动未水合、远程曲目都靠它）。
    final bool artworkGone =
        isCurrentSong &&
        metadata != null &&
        metadata.artworkPath == null &&
        metadata.thumbnailPath == null &&
        (currentMusic?.artworkBytes?.isEmpty ?? true) &&
        cachedArtworkBytes == null;
    final Uint8List? cachedBytes = (songPath != null && !artworkGone)
        ? (((isCurrentSong ? currentMusic?.artworkBytes : null) ??
                  (isPendingSong ? _pendingArtworkBytes : null) ??
                  _fileArtworkBytesCache[songPath] ??
                  (decodedSongPath != null
                      ? _fileArtworkBytesCache[decodedSongPath]
                      : null)) ??
              cachedArtworkBytes ??
              audioService.getCachedArtwork(
                ScannerPathUtils.resolveIosSandboxPath(songPath),
              ))
        : null;

    return (
      songKey: songKey,
      cachedBytes: cachedBytes,
      artworkPath: artworkPath,
      thumbnailPath: thumbnailPath,
    );
  }

  String _resolveBackgroundVisualKey({
    Uint8List? cachedBytes,
    String? artworkPath,
    String? videoCoverPath,
  }) => resolvePlaybackBackgroundVisualKey(
    cachedBytes: cachedBytes,
    artworkPath: artworkPath,
    videoCoverPath: videoCoverPath,
  );

  Widget _buildBlendedArtworkBackground(
    BuildContext context,
    SettingsService settings, {
    required bool isLandscape,
    required bool isLyricsMode,
    bool isCompactLandscapeLyrics = false,
    String? keySuffix,
  }) {
    final String finalSuffix = keySuffix ?? 'normal';
    final bool showLandscapeLeftScrim =
        isLandscape &&
        isLyricsMode &&
        !isCompactLandscapeLyrics &&
        !settings.isUserInactive;

    return RepaintBoundary(
      key: ValueKey('blended_artwork_bg_$finalSuffix'),
      child: Builder(
        builder: (context) {
          final resolved = _resolveCurrentArtworkForBackground(
            context,
            isSmallWinValue: false,
          );
          final effectiveArtworkPath = _pathExists(resolved.artworkPath)
              ? resolved.artworkPath
              : (_pathExists(resolved.thumbnailPath)
                  ? resolved.thumbnailPath
                  : null);
          final currentMusic = ref.watch(audioCurrentMusicProvider);
          final scanner = ref.read(scannerServiceProvider);
          final rawVideoCoverPath =
              scanner.metadataMap[resolved.songKey]?.videoCoverPath ??
              (currentMusic?.path == resolved.songKey
                  ? currentMusic?.videoCoverPath
                  : null);
          final effectiveVideoCoverPath =
              (rawVideoCoverPath != null && rawVideoCoverPath.isNotEmpty)
              ? ScannerPathUtils.resolveIosSandboxPath(rawVideoCoverPath)
              : null;
          final String visualKey = _resolveBackgroundVisualKey(
            cachedBytes: resolved.cachedBytes,
            artworkPath: effectiveArtworkPath,
            videoCoverPath: effectiveVideoCoverPath,
          );
          _activeBlendedSongKey = visualKey;
          final Widget content = BlendedArtworkBackground(
            key: ValueKey('${visualKey}_blended_cover_$finalSuffix'),
            songKey: visualKey,
            isLandscape: isLandscape,
            isLyricsMode: isLyricsMode,
            animateLyricsTransition: _animateLyricsTransition,
            showLandscapeLeftScrim: showLandscapeLeftScrim,
            cachedBytes: resolved.cachedBytes,
            artworkPath: effectiveArtworkPath,
            videoCoverPath: effectiveVideoCoverPath,
            onTopLeftBrightnessChanged: (isBright) {
              if (!mounted || _activeBlendedSongKey != visualKey) return;
              if (_blendedTopLeftIsBrightNotifier.value != isBright) {
                _blendedTopLeftIsBrightNotifier.value = isBright;
              }
            },
          );
          return _SafeBackgroundSwitcher(
            songKey: visualKey,
            duration: const Duration(milliseconds: 800),
            child: content,
          );
        },
      ),
    );
  }

  /// 构建毛玻璃背景组件。
  ///
  /// 该组件实现了当音乐切换或封面更新时，背景图的平滑过渡效果。
  /// 使用 _pendingArtworkBytes，在轮播动画完成后才更新背景。
  Widget _buildBlurredBackground(
    BuildContext context,
    SettingsService settings, {
    bool? forceSmallWin,
    String? keySuffix,
  }) {
    final String finalSuffix =
        keySuffix ??
        (forceSmallWin == null ? 'auto' : (forceSmallWin ? 'small' : 'normal'));
    final size = MediaQuery.sizeOf(context);
    final bool isSmallWinValue =
        forceSmallWin ??
        PlaybackPageUiTuning.isSmallWindow(
          size,
          isWaveformEnabled: ref.read(isEffectiveWaveformEnabledProvider),
          isSmallWindowMode: settings.isSmallWindowMode,
        );

    return RepaintBoundary(
      key: ValueKey('blurred_bg_$finalSuffix'),
      child: Stack(
        children: [
          // 简化后的背景渲染逻辑：在轮播动画完成后才更新背景。
          // 拿到原始大图后，利用 Image.memory 的 cacheWidth/cacheHeight 属性
          // 在解码阶段即完成缩小，从而替代之前手动生成的低清图逻辑。
          Builder(
            builder: (context) {
              final resolved = _resolveCurrentArtworkForBackground(
                context,
                isSmallWinValue: isSmallWinValue,
              );
              final cachedBytes = resolved.cachedBytes;
              final artworkPath = resolved.artworkPath;
              final thumbnailPath = resolved.thumbnailPath;
              final effectiveArtworkPath = _pathExists(artworkPath)
                  ? artworkPath
                  : (_pathExists(thumbnailPath) ? thumbnailPath : null);
              final visualKey = _resolveBackgroundVisualKey(
                cachedBytes: cachedBytes,
                artworkPath: effectiveArtworkPath,
              );

              // 与 CoverCarousel 保持完全一致的缓存尺寸与 ImageProvider 优先级，
              // 确保 100% 命中 Flutter ImageCache，直接复用已解码显存纹理，杜绝二次解码与重复内存占用。
              final bool isLowMidEnd = ref.read(isLowMidEndDeviceProvider);
              final int bgCacheWidth = PlaybackArtworkTuning.calculateCoverCacheWidth(
                context,
                isLowMidEnd: isLowMidEnd,
              );

              Widget? imageWidget;

              if (cachedBytes != null && cachedBytes.isNotEmpty) {
                imageWidget = Image.memory(
                  cachedBytes,
                  width: double.infinity,
                  height: double.infinity,
                  cacheWidth: bgCacheWidth,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.low,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                );
              } else if (_pathExists(artworkPath)) {
                imageWidget = Image.file(
                  File(artworkPath!),
                  width: double.infinity,
                  height: double.infinity,
                  cacheWidth: bgCacheWidth,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.low,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                );
              } else if (_pathExists(thumbnailPath)) {
                imageWidget = Image.file(
                  File(thumbnailPath!),
                  width: double.infinity,
                  height: double.infinity,
                  cacheWidth: bgCacheWidth,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.low,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                );
              }

              final Widget content;
              if (isSmallWinValue) {
                if (imageWidget != null) {
                  content = Transform.scale(scale: 1.2, child: imageWidget);
                } else {
                  content = Container(
                    key: ValueKey('bg_empty_${visualKey}_$finalSuffix'),
                    color: Colors.black,
                    width: double.infinity,
                    height: double.infinity,
                  );
                }
              } else {
                if ((cachedBytes != null && cachedBytes.isNotEmpty) ||
                    effectiveArtworkPath != null) {
                  content = StaticBlurredArtwork(
                    key: ValueKey('${visualKey}_bg_cover_$finalSuffix'),
                    songKey: visualKey,
                    cachedBytes: cachedBytes,
                    artworkPath: effectiveArtworkPath,
                    blurSigma: settings.playbackBlurredArtworkBlurSigma,
                    fallback: Container(
                      key: ValueKey('bg_empty_${visualKey}_$finalSuffix'),
                      color: Colors.black,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  );
                } else {
                  content = Container(
                    key: ValueKey('bg_empty_${visualKey}_$finalSuffix'),
                    color: Colors.black,
                    width: double.infinity,
                    height: double.infinity,
                  );
                }
              }

              // 过渡动画逻辑：新封面直接淡入盖在旧封面之上。
              // 这种方式避免了传统的“双向淡入淡出（Cross-fade）”可能导致的背景短暂变暗或跳动。
              return _SafeBackgroundSwitcher(
                songKey: visualKey,
                duration: const Duration(milliseconds: 1000),
                child: content,
              );
            },
          ),
        ],
      ),
    );
  }



  Widget _buildTipCard(
    BuildContext context, {
    required String tipText,
    required VoidCallback onDismiss,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final dismissText = l10n.gotIt;
    final tipTheme = Theme.of(context);
    final tipIsDark = tipTheme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onDismiss,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppSurfacePalette.elevatedSurface(
            tipTheme.colorScheme,
          ).withValues(alpha: tipIsDark ? 0.9 : 0.95),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: tipIsDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.08),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  AppIcons.pick(AppIcons.handTap, Icons.touch_app_rounded),
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tipText,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: onDismiss,
                child: Text(
                  dismissText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafeBackgroundSwitcher extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Object songKey;

  const _SafeBackgroundSwitcher({
    required this.child,
    required this.duration,
    required this.songKey,
  });

  @override
  State<_SafeBackgroundSwitcher> createState() =>
      _SafeBackgroundSwitcherState();
}

class _SafeBackgroundSwitcherState extends State<_SafeBackgroundSwitcher>
    with TickerProviderStateMixin {
  final List<_SwitcherItem> _items = [];

  void _log(String message) {
    if (kDebugMode) {
      debugPrint('[_SafeBackgroundSwitcher] $message');
    }
  }

  @override
  void initState() {
    super.initState();
    _addNewChild(widget.child, animate: false);
  }

  @override
  void didUpdateWidget(_SafeBackgroundSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.songKey != oldWidget.songKey) {
      _log('song changed ${oldWidget.songKey} -> ${widget.songKey}, adding layer');
      _addNewChild(widget.child, animate: true);
    } else {
      if (_items.isNotEmpty) {
        final last = _items.last;
        if (last.child.key != widget.child.key) {
          final isFromEmpty = last.child.key.toString().contains('bg_empty');
          if (isFromEmpty) {
            _log('bg_empty -> ${widget.child.key}, adding layer');
            _addNewChild(widget.child, animate: true);
          } else {
            _log(
              'in-place replace ${last.child.key} -> ${widget.child.key} '
              '(no animation)',
            );
            // 只换 child，不新建 _SwitcherItem：Stack 的子节点用 ObjectKey(item)
            // 做匹配，换一个 item 实例等于换 key，会把整棵背景子树销毁重建，
            // 正在展示的位图（StaticBlurredArtwork._blurredImage）随之丢失。
            setState(() {
              last.child = widget.child;
            });
          }
        } else if (last.child != widget.child) {
          setState(() {
            last.child = widget.child;
          });
        }
      }
    }
  }

  void _addNewChild(Widget child, {required bool animate}) {
    final key = child.key;
    _log(
      'Add new child: key=$key, animate=$animate, '
      'items=${_items.map((i) => i.child.key).toList()}',
    );

    final controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    final item = _SwitcherItem(
      child: child,
      controller: controller,
      animation: CurvedAnimation(parent: controller, curve: Curves.easeOut),
    );

    setState(() {
      _items.add(item);
      // Immediately remove and dispose any background switcher items older than the last 2 items
      while (_items.length > 2) {
        final removed = _items.removeAt(0);
        removed.controller.dispose();
      }
    });

    if (animate) {
      controller.forward(from: 0.0).then((_) {
        if (mounted) {
          _cleanUpPreviousItems();
        }
      }).catchError((_) {});
    } else {
      controller.value = 1.0;
    }
  }

  void _cleanUpPreviousItems() {
    setState(() {
      if (_items.isNotEmpty && _items.last.controller.isCompleted) {
        final last = _items.last;
        final removedCount = _items.length - 1;
        _log(
          'Clean up previous items. Removing $removedCount items, keeping last key=${last.child.key}',
        );
        for (var i = 0; i < _items.length - 1; i++) {
          _items[i].controller.dispose();
        }
        _items.clear();
        _items.add(last);
      }
    });
  }

  @override
  void dispose() {
    for (final item in _items) {
      item.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      // 所有层统一用 FadeTransition 包裹：若「非最后一层」换成 KeyedSubtree，
      // 新层插入时旧层的 runtimeType 会变，元素被重建 → 旧层位图丢失 → 变黑，
      // 而它正好垫在新层淡入的下方，观感就是切歌时背景先塌黑。
      children: _items.map((item) {
        return FadeTransition(
          key: ObjectKey(item),
          opacity: item.animation,
          child: item.child,
        );
      }).toList(),
    );
  }
}

class _SwitcherItem {
  /// 可变：同一层内更新封面时只替换 child，保持 [ObjectKey] 不变，
  /// 避免 Stack 重新创建整棵子树（会丢掉已光栅化的模糊位图，露出一帧黑底）。
  Widget child;
  final AnimationController controller;
  final Animation<double> animation;

  _SwitcherItem({
    required this.child,
    required this.controller,
    required this.animation,
  });
}

class _CoverCutoutClipper extends CustomClipper<Path> {
  final Rect coverRect;
  final double borderRadius;

  _CoverCutoutClipper({required this.coverRect, required this.borderRadius});

  @override
  Path getClip(Size size) {
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final cutoutPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        coverRect,
        Radius.circular(borderRadius),
      ));
    return Path.combine(PathOperation.difference, path, cutoutPath);
  }

  @override
  bool shouldReclip(covariant _CoverCutoutClipper oldClipper) {
    return oldClipper.coverRect != coverRect || oldClipper.borderRadius != borderRadius;
  }
}

class _TipOverlay extends StatefulWidget {
  final GlobalKey targetKey;
  final bool isLandscape;
  final bool isLyricsMode;
  final VoidCallback onDismiss;
  final Widget tipCard;

  const _TipOverlay({
    required this.targetKey,
    required this.isLandscape,
    required this.isLyricsMode,
    required this.onDismiss,
    required this.tipCard,
  });

  @override
  State<_TipOverlay> createState() => _TipOverlayState();
}

class _TipOverlayState extends State<_TipOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityAnimation;
  Rect? _targetRect;
  double _targetRadius = 24.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _opacityAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scheduleMeasurement();
    });
  }

  void _scheduleMeasurement() {
    if (!mounted) return;
    _measureTarget();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scheduleMeasurement();
    });
  }

  void _measureTarget() {
    final contextTarget = widget.targetKey.currentContext;
    if (contextTarget == null) return;

    final RenderBox? renderBox = contextTarget.findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.hasSize && renderBox.size.width > 0 && renderBox.size.height > 0) {
      final overlayRenderBox = context.findRenderObject() as RenderBox?;
      if (overlayRenderBox != null && overlayRenderBox.hasSize) {
        final position = renderBox.localToGlobal(Offset.zero, ancestor: overlayRenderBox);
        final rect = position & renderBox.size;
        if (_targetRect != rect) {
          setState(() {
            _targetRect = rect;
            _targetRadius = widget.isLyricsMode
                ? math.min(24.0, math.min(renderBox.size.width, renderBox.size.height) * 0.08)
                : math.min(24.0, renderBox.size.width * 0.2);
          });
        }
        if (_controller.status == AnimationStatus.dismissed) {
          _controller.forward();
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacityAnimation,
      builder: (context, child) {
        final rect = _targetRect;
        if (_opacityAnimation.value == 0.0 || rect == null) {
          return const SizedBox.shrink();
        }
        
        final size = MediaQuery.sizeOf(context);
        final double screenWidth = size.width;
        final double screenHeight = size.height;
        
        final double cardWidth = math.min(280.0, screenWidth - 32.0);
        
        final double left;
        final double top;

        if (widget.isLyricsMode) {
          left = (rect.left + (rect.width - cardWidth) / 2)
              .clamp(16.0, math.max(16.0, screenWidth - cardWidth - 16));
          top = widget.isLandscape
              ? (rect.top + (rect.height - 110) / 2)
                  .clamp(16.0, math.max(16.0, screenHeight - 130))
              : (rect.top + 48.0)
                  .clamp(rect.top + 16.0, math.max(rect.top + 16.0, rect.bottom - 130.0));
        } else {
          left = widget.isLandscape
              ? (rect.right + 24)
                  .clamp(16.0, math.max(16.0, screenWidth - cardWidth - 16))
              : (rect.left + (rect.width - cardWidth) / 2)
                  .clamp(16.0, math.max(16.0, screenWidth - cardWidth - 16));
          top = widget.isLandscape
              ? rect.top + (rect.height - 110) / 2
              : rect.bottom + 24;
        }

        return Positioned.fill(
          child: IgnorePointer(
            ignoring: _opacityAnimation.value < 0.1,
            child: FadeTransition(
              opacity: _opacityAnimation,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onDismiss,
                      child: ClipPath(
                        clipper: _CoverCutoutClipper(
                          coverRect: rect,
                          borderRadius: _targetRadius,
                        ),
                        child: Container(
                          color: Colors.black.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: rect.left,
                    top: rect.top,
                    width: rect.width,
                    height: rect.height,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(_targetRadius),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                            width: 2.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: top,
                    left: left,
                    width: cardWidth,
                    child: widget.tipCard,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Resolves a stable visual key for playback background switchers.
///
/// Switching tracks that share the same static cover (same bytes signature or
/// file signature) or, when no static cover exists, the same video cover path
/// yields the identical key so background layers keep their state without
/// re-animating or flashing.
@visibleForTesting
String resolvePlaybackBackgroundVisualKey({
  Uint8List? cachedBytes,
  String? artworkPath,
  String? videoCoverPath,
}) {
  final String? coverSig = artworkSignatureOf(
    bytes: cachedBytes,
    filePath: artworkPath,
  );
  if (coverSig != null) return coverSig;
  if (videoCoverPath != null && videoCoverPath.isNotEmpty) {
    return 'v:$videoCoverPath';
  }
  return 'no_cover';
}
