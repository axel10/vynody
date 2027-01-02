import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../widgets/app_tooltip.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:oktoast/oktoast.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:window_manager/window_manager.dart';

import '../l10n/app_localizations.dart';
import '../main.dart' show navigatorKey;
import '../utils/app_icons.dart';
import '../utils/app_log.dart';
import '../utils/app_orientation_manager.dart';
import 'package:vynody/utils/blur_constants.dart';
import 'package:vynody/player/audio/android_usb_exclusive_controller.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/lyrics/lyrics_preheat_controller.dart';
import 'package:vynody/player/lyrics/lyrics_riverpod.dart';
import 'package:vynody/player/settings/settings_service.dart';
import '../pages/folder_page.dart';
import '../pages/playback_page.dart';
import '../pages/library_page.dart';
import '../pages/queue_page.dart';
import '../pages/settings_page.dart';
import '../pages/sharing_page.dart';
import '../pages/remote/remote_library_page.dart';
import '../player/remote/remote_server_riverpod.dart';
import 'package:vynody/player/sharing/sharing_riverpod.dart';
import 'package:vynody/player/sharing/sharing_service.dart';
import 'package:vynody/player/sharing/remote_control/remote_control_service.dart';
import 'package:vynody/dialogs/transfer_dialogs.dart';
import 'package:vynody/dialogs/lan_sync_dialogs.dart';
import 'package:vynody/dialogs/remote_pair_dialogs.dart';
import 'package:vynody/player/library/music_file_utils.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/update/app_update_provider.dart';
import 'package:vynody/player/update/app_update_service.dart';
import 'package:vynody/models/music_file.dart';
import 'package:collection/collection.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/utils/playlist_name.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/audio/playback_source.dart';
import 'main_layout_riverpod.dart';
import '../dialogs/music_folders_dialog.dart';
import '../dialogs/trial_reset_notice_dialog.dart';
import '../widgets/desktop_window_title_bar.dart';
import '../widgets/floating_dock_bottom_bar.dart';
import '../widgets/lyrics_task_status_banner.dart';
import '../widgets/playback/playback_cover_flight.dart';
import '../widgets/playback_hero_card.dart';
import '../widgets/playback_ui_tuning.dart';
import '../widgets/global_drop_target.dart';
import '../widgets/library_selection_scope.dart';
import '../utils/layout_constants.dart';
import 'package:vynody/player/platform/right_queue_drawer_controller.dart';
import '../widgets/right_queue_panel.dart';
import '../widgets/sidebar_resize_handle.dart';
import '../widgets/settled_view_insets_builder.dart';
import 'package:vynody/utils/deleted_song_snack.dart';
import 'package:vynody/utils/corrupted_song_snack.dart';
import 'package:vynody/utils/app_snack_bar.dart';

Route<void> buildMainLayoutRoute({
  required List<String> args,
  required int initialIndex,
  int? fromIndex,
}) {
  return PageRouteBuilder<void>(
    settings: RouteSettings(name: 'main-tab-$initialIndex'),
    pageBuilder: (context, animation, secondaryAnimation) =>
        MainLayout(args: args, initialIndex: initialIndex),
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (initialIndex == kMainTabPlayback) {
        // 进入播放页：Apple Music 风格平滑饱满微缓入滑入（0.2, 0.0, 0.15, 1.0）；退出播放页：自顶向下滑落顺势滑出收起（easeInQuad）
        final slideAnimation =
            Tween<Offset>(
              begin: const Offset(0.0, 1.0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: const Cubic(0.2, 0.0, 0.15, 1.0),
                reverseCurve: Curves.easeInQuad,
              ),
            );
        return SlideTransition(position: slideAnimation, child: child);
      } else if (fromIndex == kMainTabPlayback) {
        final curvedAnimation = CurvedAnimation(
          parent: animation,
          curve: const Cubic(0.2, 0.0, 0.15, 1.0),
          reverseCurve: Curves.easeInQuad,
        );
        return FadeTransition(opacity: curvedAnimation, child: child);
      }
      return child;
    },
  );
}

Future<void> navigateToMainTab(
  BuildContext context, {
  required int index,
  int? fromIndex,
  List<String> args = const [],
}) async {
  // 切页前先收起所有 tooltip，避免鼠标事件在切换期间继续驱动
  Tooltip.dismissAllToolTips();
  if (index == kMainTabPlayback && context.mounted) {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(playbackCoverFlightControllerProvider).captureOriginFromContext(
      context,
    );
  }

  await Future<void>.delayed(Duration.zero);
  if (!context.mounted) return;

  final navigator = Navigator.of(context, rootNavigator: true);
  final container = ProviderScope.containerOf(context, listen: false);

  if (index == kMainTabPlayback) {
    container
        .read(playbackCoverFlightControllerProvider)
        .captureOriginIfNeeded();
    // 目标是播放页：完全不产生路由跳转，若在二级页面则退回根页面后滑开抽屉
    if (navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    }
    container.read(isPlaybackDrawerOpenProvider.notifier).open();
  } else {
    // 目标是普通主页面：收起播放页抽屉
    container.read(isPlaybackDrawerOpenProvider.notifier).close();
    if (navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    }
    container.read(mainTabIndexProvider.notifier).setIndex(index);
  }
}

class MainLayout extends ConsumerStatefulWidget {
  final List<String> args;
  final int initialIndex;
  final int initialLibraryTabIndex;
  final bool initialAlbums3DView;
  final int initialAlbums3DIndex;

  const MainLayout({
    super.key,
    required this.args,
    this.initialIndex = 1,
    this.initialLibraryTabIndex = 0,
    this.initialAlbums3DView = false,
    this.initialAlbums3DIndex = 0,
  });

  @override
  ConsumerState<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends ConsumerState<MainLayout>
    with WindowListener, TickerProviderStateMixin {
  late int _currentIndex;
  double? _lastVolume;
  bool _showMiniVolumeSlider = false;
  late final AudioService _audioService;
  DateTime? _ignoreResizeEventsUntil;
  Timer? _windowResizeDebounceTimer;
  late final MainLayoutUiController _uiController;
  final GlobalKey<FoldersPageState> _foldersPageKey =
      GlobalKey<FoldersPageState>();
  final GlobalKey<LibraryPageState> _libraryPageKey =
      GlobalKey<LibraryPageState>();
  /// 远程媒体库一级页面的状态入口：返回键分发（分类页 → 概览）要用。
  final GlobalKey<RemoteLibraryPageState> _remoteLibraryPageKey =
      GlobalKey<RemoteLibraryPageState>();
  final Set<int> _visitedTabs = <int>{};
  final FloatingDockScrollHelper _dockScrollHelper = FloatingDockScrollHelper();

  late final AnimationController _playbackDrawerAnimController;
  late final PlaybackCoverFlightController _flightController;
  bool _isPlaybackDrawerOpen = false;
  bool _isInteractivePlaybackDragging = false;
  double _interactiveDragStartProgress = 1.0;
  double _interactiveAccumulatedDy = 0.0;

  bool _isOnboardingDialogOpen = false;
  bool _isTrialResetNoticeDialogOpen = false;
  bool _isMouseActive = false;
  Timer? _mouseInactiveTimer;
  Timer? _startupUpdateTimer;

  MainLayoutUiController get _ui => _uiController;

  Future<void> _checkAndShowTrialResetNotice() async {
    if (_isTrialResetNoticeDialogOpen || _isOnboardingDialogOpen || !mounted) {
      return;
    }
    final proService = ref.read(proLicenseServiceProvider);
    if (!proService.pendingTrialResetNotice) return;

    _isTrialResetNoticeDialogOpen = true;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) {
      _isTrialResetNoticeDialogOpen = false;
      return;
    }

    await proService.consumeTrialResetNotice();
    if (!mounted) {
      _isTrialResetNoticeDialogOpen = false;
      return;
    }

    await showTrialResetNoticeDialog(context);
    _isTrialResetNoticeDialogOpen = false;
  }

  void _handleDesktopPointerActivity(PointerEvent event) {
    final settings = ref.read(settingsServiceProvider);
    if (settings.isSmallWindowMode) {
      settings.resetInactivity();
    }

    final isMouseOrTrackpad =
        event.kind == PointerDeviceKind.mouse ||
        event.kind == PointerDeviceKind.trackpad;

    if (isMouseOrTrackpad) {
      if (event is PointerHoverEvent ||
          event is PointerMoveEvent ||
          event is PointerDownEvent) {
        settings.resetInactivity();
        if (!_isMouseActive) {
          setState(() {
            _isMouseActive = true;
          });
        }
        _mouseInactiveTimer?.cancel();
        _mouseInactiveTimer = Timer(const Duration(seconds: 3), () {
          if (mounted && _isMouseActive) {
            setState(() {
              _isMouseActive = false;
            });
          }
        });
      }
    } else if (event.kind == PointerDeviceKind.touch) {
      // 触控输入：移动端（Android/iOS）触摸不展示左上角按钮，立即将其隐藏
      if (_isMouseActive) {
        _mouseInactiveTimer?.cancel();
        setState(() {
          _isMouseActive = false;
        });
      }
    }

    if (event is PointerDownEvent) {
      debugPrint('event.buttons: ${event.buttons}');
      if (event.buttons == 16) {
        // Forward button
        _ui.setVolumeHudVisible(true);
        _audioService.setVolume((_audioService.volume + 5).roundToDouble());
      } else if (event.buttons == 8) {
        // Back button
        _ui.setVolumeHudVisible(true);
        _audioService.setVolume((_audioService.volume - 5).roundToDouble());
      }
    }
  }

  void _syncPlaybackFlightProgress() {
    if (!mounted) return;
    final isSmallWin = PlaybackPageUiTuning.isSmallWindowModeActive(
      isSmallWindowMode: ref.read(settingsServiceProvider).isSmallWindowMode,
    );
    final double? screenHeight = MediaQuery.maybeSizeOf(context)?.height;
    _flightController.updateProgress(
      _playbackDrawerAnimController.value,
      isSmallWindow: isSmallWin,
      screenHeight: screenHeight,
      isDrawerOpen: _isPlaybackDrawerOpen,
    );
  }

  void _handleInteractivePlaybackDragStart() {
    if (_playbackDrawerAnimController.isAnimating) {
      _playbackDrawerAnimController.stop();
    }
    _isInteractivePlaybackDragging = true;
    _interactiveDragStartProgress = _playbackDrawerAnimController.value.clamp(
      0.0,
      1.0,
    );
    _interactiveAccumulatedDy = 0.0;
    _flightController.refreshOriginFromLiveAnchor();
  }

  void _handleInteractivePlaybackDragUpdate(
    double deltaDy,
    double screenHeight,
  ) {
    if (!_isInteractivePlaybackDragging) return;
    final double effectiveHeight = math.max(1.0, screenHeight);
    _interactiveAccumulatedDy = (_interactiveAccumulatedDy + deltaDy).clamp(
      0.0,
      effectiveHeight,
    );
    final double nextProgress =
        (_interactiveDragStartProgress -
                _interactiveAccumulatedDy / effectiveHeight)
            .clamp(0.0, 1.0);
    _playbackDrawerAnimController.value = nextProgress;
  }

  void _handleInteractivePlaybackDragEnd(double velocityY) {
    if (!_isInteractivePlaybackDragging) return;
    _isInteractivePlaybackDragging = false;
    final double currentProgress = _playbackDrawerAnimController.value;
    if (_interactiveAccumulatedDy > 80.0 ||
        velocityY > 280.0 ||
        currentProgress < 0.78) {
      _collapsePlayback(animated: true);
    } else {
      _playbackDrawerAnimController
          .animateTo(
            1.0,
            duration: const Duration(milliseconds: 260),
            curve: const Cubic(0.2, 0.0, 0.15, 1.0),
          )
          .then((_) {
            if (!mounted) return;
            _flightController.resetCoverFlightMode();
            if (_isPlaybackDrawerOpen &&
                _playbackDrawerAnimController.value >= 0.999) {
              _dockScrollHelper.reset(ref, animated: false);
            }
          });
    }
  }

  void _handleInteractivePlaybackDragCancel() {
    if (!_isInteractivePlaybackDragging) return;
    _isInteractivePlaybackDragging = false;
    _playbackDrawerAnimController
        .animateTo(
          1.0,
          duration: const Duration(milliseconds: 260),
          curve: const Cubic(0.2, 0.0, 0.15, 1.0),
        )
        .then((_) {
          if (!mounted) return;
          _flightController.resetCoverFlightMode();
        });
  }

  void _expandPlayback({bool animated = true}) {
    if (_isPlaybackDrawerOpen &&
        _playbackDrawerAnimController.value >= 0.9999 &&
        !_playbackDrawerAnimController.isAnimating) {
      return;
    }
    _isInteractivePlaybackDragging = false;
    _flightController.resetCoverFlightMode();
    if (_playbackDrawerAnimController.value <= 0.0001) {
      _flightController.captureOriginIfNeeded();
    }
    if (ref.read(settingsServiceProvider).defaultToLyricsModeOnPlaybackOpen) {
      _audioService.setLyricsActive(true);
    }
    setState(() {
      _isPlaybackDrawerOpen = true;
    });
    ref.read(isPlaybackDrawerOpenProvider.notifier).setOpen(true);
    if (animated) {
      _playbackDrawerAnimController
          .animateTo(
            1.0,
            duration: const Duration(milliseconds: 380),
            curve: const Cubic(0.2, 0.0, 0.15, 1.0),
          )
          .then((_) {
            if (!mounted) return;
            if (_isPlaybackDrawerOpen &&
                _playbackDrawerAnimController.value >= 0.999) {
              _dockScrollHelper.reset(ref, animated: false);
            }
          });
    } else {
      _playbackDrawerAnimController.value = 1.0;
      _dockScrollHelper.reset(ref, animated: false);
    }
    _syncPlaybackFlightProgress();
  }

  void _collapsePlayback({bool animated = true}) {
    _isInteractivePlaybackDragging = false;
    ref.read(isPlaybackDrawerOpenProvider.notifier).setOpen(false);
    if (animated && _playbackDrawerAnimController.value > 0.0001) {
      _flightController.refreshOriginFromLiveAnchor();
      final double currentVal = _playbackDrawerAnimController.value.clamp(
        0.0,
        1.0,
      );
      _flightController.beginDeferredCoverFlightFrom(currentVal);
      final int durationMs = (340.0 * currentVal).round().clamp(160, 340);
      _playbackDrawerAnimController
          .animateTo(
            0.0,
            duration: Duration(milliseconds: durationMs),
            curve: const Cubic(0.32, 0.72, 0.0, 1.0),
          )
          .then((_) {
            if (!mounted) return;
            if (!ref.read(isPlaybackDrawerOpenProvider) &&
                _playbackDrawerAnimController.value <= 0.0001) {
              _flightController.clearOrigin();
              setState(() {
                _isPlaybackDrawerOpen = false;
              });
            }
          });
    } else {
      _playbackDrawerAnimController.value = 0.0;
      _flightController.clearOrigin();
      if (mounted && _isPlaybackDrawerOpen) {
        setState(() {
          _isPlaybackDrawerOpen = false;
        });
      }
    }
    _syncPlaybackFlightProgress();
  }

  Future<void> _handleBackPressed() async {
    if (!Platform.isAndroid) return;

    final mainModalRoute = ModalRoute.of(context);
    final rootNav = Navigator.of(context, rootNavigator: true);
    final mainIsCurrent = mainModalRoute?.isCurrent;
    final mainRouteName = mainModalRoute?.settings.name;
    final rootCanPop = rootNav.canPop();
    AppLog.log(
      '[NavTrace] MainLayout._handleBackPressed triggered! '
      '_currentIndex=$_currentIndex, '
      'mainRoute="$mainRouteName", '
      'mainIsCurrent=$mainIsCurrent, '
      'rootCanPop=$rootCanPop, '
      'isPlaybackDrawerOpen=$_isPlaybackDrawerOpen (${_playbackDrawerAnimController.value})',
      mirrorToConsole: true,
    );

    // 如果当前页面之上还有 Modal/浮层路由（例如弹窗、抽屉、底部面板、上下文菜单等），优先关闭最顶层 Modal
    if (mainModalRoute != null && !mainModalRoute.isCurrent) {
      AppLog.log(
        '[NavTrace] MainLayout: rootNav has overlay route, attempting rootNav.maybePop()...',
        mirrorToConsole: true,
      );
      final didPop = await rootNav.maybePop();
      AppLog.log(
        '[NavTrace] MainLayout: rootNav.maybePop result=$didPop',
        mirrorToConsole: true,
      );
      if (didPop) return;
    }

    // 如果播放页抽屉展开，优先收起抽屉
    if (_isPlaybackDrawerOpen || _playbackDrawerAnimController.value > 0.0) {
      AppLog.log(
        '[NavTrace] MainLayout: collapsing playback drawer',
        mirrorToConsole: true,
      );
      _collapsePlayback();
      return;
    }

    // 如果在曲库页且当前处于 3D 唱片封面流视图，则返回普通网格视图并恢复竖屏
    if (_currentIndex == kMainTabLibrary) {
      final is3d = ref.read(isAlbum3DViewActiveProvider);
      final libState = _libraryPageKey.currentState;
      AppLog.log(
        '[NavTrace] MainLayout: index $kMainTabLibrary (LibraryPage), is3dView=$is3d, libraryPageState=${libState != null ? "exists" : "NULL"}',
        mirrorToConsole: true,
      );
      if (is3d) {
        if (!mounted) return;
        AppOrientationManager.toggleCoverFlow(ref, context, target: false);
        return;
      }
      final handled = libState?.handleBackPressed() ?? false;
      AppLog.log(
        '[NavTrace] MainLayout: _libraryPageKey.currentState.handleBackPressed() returned $handled',
        mirrorToConsole: true,
      );
      if (handled) {
        return;
      }
    }

    // 如果在目录页，且当前处于非根目录，则返回上一级目录
    if (_currentIndex == kMainTabFolders) {
      final folderState = _foldersPageKey.currentState;
      AppLog.log(
        '[NavTrace] MainLayout: index $kMainTabFolders (FoldersPage), foldersPageState=${folderState != null ? "exists" : "NULL"}',
        mirrorToConsole: true,
      );
      if (folderState?.handleBackPressed() ?? false) {
        return;
      }
    }

    // 远程媒体库：分类页 → 概览页由页面自己消费（同一套 `handleBackPressed`）。
    // 停在概览页时不再有「上一级」——它与媒体库、队列、分享同为一个一级栏目，
    // 退出远程库是概览页里的显式「断开连接」，不是返回键。
    if (_currentIndex == kMainTabRemoteLibrary) {
      final remoteState = _remoteLibraryPageKey.currentState;
      AppLog.log(
        '[NavTrace] MainLayout: index $kMainTabRemoteLibrary (RemoteLibrary), state=${remoteState != null ? "exists" : "NULL"}',
        mirrorToConsole: true,
      );
      if (remoteState?.handleBackPressed() ?? false) {
        return;
      }
    }

    // 共享页：有正在进行的传输时禁止返回，提示用户留在共享页；
    // 无传输则维持原有行为（继续往下走 → 退出应用）。
    // 注意：判定必须放在这里，而不能放在 SharingPage 自己的 PopScope 里 ——
    // SharingPage 常驻在 IndexedStack 中，挂在它上面的 PopScope 会在其它 tab
    // 按返回键时同样被触发（PopScope 注册在路由上、与可见性无关）。
    if (_currentIndex == kMainTabSharing) {
      final hasActiveTransfers = ref
          .read(activeTransfersProvider)
          .any(
            (s) =>
                s.status == TransferStatus.transferring ||
                s.status == TransferStatus.pending,
          );
      AppLog.log(
        '[NavTrace] MainLayout: index $kMainTabSharing (SharingPage), hasActiveTransfers=$hasActiveTransfers',
        mirrorToConsole: true,
      );
      if (hasActiveTransfers) {
        if (!mounted) return;
        showToast(AppLocalizations.of(context)!.transferInProgressDoNotLeave);
        return;
      }
    }

    AppLog.log(
      '[NavTrace] MainLayout: NO HANDLER CONSUMED BACK EVENT -> Calling SystemNavigator.pop() (EXITING APP!)',
      mirrorToConsole: true,
    );
    await SystemNavigator.pop();
  }

  void _syncDeletedSongNoticeHandler() {
    _audioService.setMissingSongNoticeHandler(({required bool skipped}) {
      if (!mounted) return;
      showDeletedSongSnack(context, ref, skipped: skipped);
    });
    _audioService.setCorruptedSongNoticeHandler(({required bool skipped}) {
      if (!mounted) return;
      showCorruptedSongSnack(context, ref, skipped: skipped);
    });
    _audioService.setRemotePlaybackErrorHandler((message) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final text = message.isNotEmpty
          ? message
          : (l10n?.remoteConnectFailed ?? '无法连接到媒体库服务器');
      AppSnackBar.show(context, ref, SnackBar(content: Text(text)));
    });
  }

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsServiceProvider);
    final needOnboarding = !settings.hasShownOnboarding;
    final isStressTest = widget.args.any(
      (arg) => arg == '--stress-test' || arg == '--audio-stress-test',
    );
    final bool shouldOpenPlaybackInitially =
        !isStressTest && !needOnboarding && widget.initialIndex == kMainTabPlayback;

    _flightController = ref.read(playbackCoverFlightControllerProvider);
    _playbackDrawerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
      reverseDuration: const Duration(milliseconds: 340),
      value: shouldOpenPlaybackInitially ? 1.0 : 0.0,
    )..addListener(_syncPlaybackFlightProgress);

    _isPlaybackDrawerOpen = shouldOpenPlaybackInitially;
    _flightController.updateProgress(
      shouldOpenPlaybackInitially ? 1.0 : 0.0,
      isSmallWindow: PlaybackPageUiTuning.isSmallWindowModeActive(
        isSmallWindowMode: settings.isSmallWindowMode,
      ),
      isDrawerOpen: _isPlaybackDrawerOpen,
    );
    _flightController.bindInteractiveDragCallbacks(
      onDragStart: _handleInteractivePlaybackDragStart,
      onDragUpdate: _handleInteractivePlaybackDragUpdate,
      onDragEnd: _handleInteractivePlaybackDragEnd,
      onDragCancel: _handleInteractivePlaybackDragCancel,
    );

    final initialBaseIndex = widget.initialIndex == kMainTabPlayback
        ? kMainTabFolders
        : widget.initialIndex;
    _currentIndex = isStressTest ? 0 : (needOnboarding ? 0 : initialBaseIndex);
    _visitedTabs.add(_currentIndex);
    _lastVolume = ref.read(audioVolumeProvider);
    _audioService = ref.read(audioServiceProvider);
    _uiController = ref.read(mainLayoutUiControllerProvider.notifier);
    _syncDeletedSongNoticeHandler();
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      ref.read(desktopLyricsManagerProvider);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (shouldOpenPlaybackInitially) {
        ref.read(isPlaybackDrawerOpenProvider.notifier).setOpen(true);
      }
      ref.read(mainTabIndexProvider.notifier).setIndex(_currentIndex);
      if (needOnboarding) {
        _triggerOnboardingFlow();
      } else {
        final modalRoute = ModalRoute.of(context);
        if (modalRoute == null || modalRoute.isCurrent) {
          _checkAndShowTrialResetNotice();
        }
        _scheduleStartupUpdateCheck(isStressTest: isStressTest);
      }
    });

    final isProUnlocked = ref.read(isProUnlockedProvider);
    if (settings.lanSharingEnabled && isProUnlocked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final serverState = ref.read(sharingServerStateProvider);
        if (!serverState.isRunning) {
          ref.read(sharingServerStateProvider.notifier).start();
        }
      });
    }

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      windowManager.addListener(this);
      windowManager.isFullScreen().then((isFull) {
        if (mounted) {
          _setWindowFlagSafely(() {
            ref.read(isWindowFullScreenProvider.notifier).state = isFull;
          });
        }
      });
      windowManager.isMaximized().then((isMax) {
        if (mounted) {
          _setWindowFlagSafely(() {
            ref.read(isWindowMaximizedProvider.notifier).state = isMax;
          });
        }
      });
    }

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _handleArgs();
        _checkAndRunStressTestAutomation();
      });
    }
  }

  @override
  void dispose() {
    _flightController.unbindInteractiveDragCallbacks();
    _playbackDrawerAnimController.removeListener(_syncPlaybackFlightProgress);
    _dockScrollHelper.dispose();
    _playbackDrawerAnimController.dispose();
    _windowResizeDebounceTimer?.cancel();
    _mouseInactiveTimer?.cancel();
    _startupUpdateTimer?.cancel();
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      windowManager.removeListener(this);
    }
    _audioService.setMissingSongNoticeHandler(null);
    _audioService.setCorruptedSongNoticeHandler(null);
    _audioService.setRemotePlaybackErrorHandler(null);
    super.dispose();
  }

  @override
  void onWindowMinimize() {
    ref.read(isWindowMinimizedProvider.notifier).state = true;
    debugPrint('[main_layout] Window minimized');
  }

  @override
  void onWindowRestore() {
    ref.read(isWindowMinimizedProvider.notifier).state = false;
    debugPrint('[main_layout] Window restored');
  }

  void _setWindowFlagSafely(VoidCallback update) {
    if (WidgetsBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          update();
        }
      });
    } else {
      update();
    }
  }

  @override
  void onWindowMaximize() {
    ref.read(isWindowMinimizedProvider.notifier).state = false;
    _setWindowFlagSafely(() {
      ref.read(isWindowMaximizedProvider.notifier).state = true;
    });
    final settings = ref.read(settingsServiceProvider);
    if (!settings.isSmallWindowMode) {
      settings.isRegularWindowMaximized = true;
    }
    debugPrint('[main_layout] Window maximized');
  }

  @override
  void onWindowUnmaximize() {
    ref.read(isWindowMinimizedProvider.notifier).state = false;
    _setWindowFlagSafely(() {
      ref.read(isWindowMaximizedProvider.notifier).state = false;
    });
    final settings = ref.read(settingsServiceProvider);
    if (!settings.isSmallWindowMode) {
      settings.isRegularWindowMaximized = false;
    }
    debugPrint('[main_layout] Window unmaximized');
  }

  @override
  void onWindowFocus() {
    // 托盘 / 远程控制恢复时 focus 可能先于 restore 到达。只有确认窗口
    // 确实不再处于最小化状态才复位，否则会把刚生效的后台节流误解除。
    if (ref.read(isWindowMinimizedProvider.notifier).state) {
      unawaited(_clearMinimizedOnRealFocus());
    }
    debugPrint('[main_layout] Window focused');
  }

  Future<void> _clearMinimizedOnRealFocus() async {
    bool minimized;
    try {
      minimized = await windowManager.isMinimized();
    } catch (_) {
      return;
    }
    if (!mounted || minimized) return;
    ref.read(isWindowMinimizedProvider.notifier).state = false;
  }

  @override
  void onWindowEnterFullScreen() {
    ref.read(isWindowFullScreenProvider.notifier).state = true;
    debugPrint('[main_layout] Window entered full screen');
  }

  @override
  void onWindowLeaveFullScreen() {
    ref.read(isWindowFullScreenProvider.notifier).state = false;
    debugPrint('[main_layout] Window left full screen');
  }

  @override
  void onWindowResized() {
    if (_ignoreResizeEventsUntil != null &&
        DateTime.now().isBefore(_ignoreResizeEventsUntil!)) {
      debugPrint(
        '[vynody] onWindowResized: IGNORED because within ignore period',
      );
      return;
    }
    _windowResizeDebounceTimer?.cancel();
    _windowResizeDebounceTimer = Timer(
      const Duration(milliseconds: 300),
      () async {
        if (!mounted) return;
        final settings = ref.read(settingsServiceProvider);
        if (settings.isSmallWindowMode) {
          final size = await windowManager.getSize();
          debugPrint(
            '[vynody] onWindowResized (debounced): size=$size, mode=${settings.smallWindowBottomPanelMode}',
          );
          if (settings.smallWindowBottomPanelMode !=
              SmallWindowBottomPanelMode.collapsed) {
            settings.savedSmallWindowQueueSize = size;
            debugPrint('[vynody] savedSmallWindowQueueSize updated to $size');
          } else {
            settings.savedSmallWindowSize = size;
            debugPrint('[vynody] savedSmallWindowSize updated to $size');
          }
        } else {
          final isMaximized = await windowManager.isMaximized();
          final isFullScreen = await windowManager.isFullScreen();
          final isMinimized = await windowManager.isMinimized();
          if (mounted) {
            _setWindowFlagSafely(() {
              ref.read(isWindowMaximizedProvider.notifier).state = isMaximized;
              ref.read(isWindowFullScreenProvider.notifier).state = isFullScreen;
            });
          }
          if (!isMaximized && !isFullScreen && !isMinimized) {
            settings.isRegularWindowMaximized = false;
            final size = await windowManager.getSize();
            if (size.width >= 400 && size.height >= 650) {
              settings.savedRegularWindowSize = size;
              debugPrint('[vynody] savedRegularWindowSize updated to $size');
            }
          } else if (isMaximized) {
            settings.isRegularWindowMaximized = true;
          }
        }
      },
    );
  }

  /// 处理启动时的命令行参数 (初次启动，例如双击打开应用)
  Future<void> _handleArgs() async {
    // 无参数直接返回
    if (!mounted || widget.args.isEmpty) {
      debugPrint(
        '[external-open] _handleArgs skipped mounted=$mounted args=${widget.args}',
      );
      return;
    }

    final audio = ref.read(audioServiceProvider);
    debugPrint('[external-open] _handleArgs start args=${widget.args}');

    for (var arg in widget.args) {
      // 预处理路径字符串
      final path = arg.replaceAll('"', '').trim();
      if (path.isEmpty) {
        debugPrint('[external-open] _handleArgs skip empty arg="$arg"');
        continue;
      }

      // 文件存在性校验
      final exists = path.startsWith('ipod-library://') ||
          await ScopedFileAccess.fileExists(path);
      final isMusic =
          path.startsWith('content://') ||
          path.startsWith('ipod-library://') ||
          MusicFileUtils.isMusicFilePath(path);
      debugPrint(
        '[external-open] _handleArgs inspect path=$path exists=$exists isMusic=$isMusic',
      );
      if (!exists) {
        continue;
      }

      // 匹配后缀
      if (isMusic) {
        debugPrint('[external-open] _handleArgs playFile begin path=$path');
        // 调用播放服务读取音频并播放
        // append: false 确保清空队列并将此歌曲设为唯一歌曲播放
        await audio.playFile(path, p.basename(path), append: false);
        debugPrint('[external-open] _handleArgs playFile done path=$path');

        if (!mounted) {
          debugPrint(
            '[external-open] _handleArgs abort after playFile, widget unmounted',
          );
          return;
        }

        // 切换到播放详情视图 (索引 1)
        debugPrint(
          '[external-open] _handleArgs navigateToMainTab begin path=$path',
        );
        await navigateToMainTab(context, index: kMainTabPlayback);
        debugPrint(
          '[external-open] _handleArgs navigateToMainTab done path=$path',
        );

        // 处理完一个核心音频文件后停止（通常双击只打开一个文件）
        break;
      }
    }

    debugPrint('[external-open] _handleArgs end');
  }

  Future<void> _checkAndRunStressTestAutomation() async {
    final isStressTest = widget.args.any(
      (arg) => arg == '--stress-test' || arg == '--audio-stress-test',
    );
    if (!isStressTest) return;

    debugPrint(
      '[stress-test] Stress test flag detected, starting root folders playback automation...',
    );

    // Wait for the scanner service to finish loading/initializing.
    final scanner = ref.read(scannerServiceProvider);
    await scanner.ready;

    // Poll for up to 10 seconds (50 * 200ms) until root folders are loaded and we can retrieve allRootSongs.
    AudioService? audioService;
    final allRootSongs = <MusicFile>[];
    final seenAll = <String>{};

    for (int i = 0; i < 50; i++) {
      if (!mounted) return;
      audioService = ref.read(audioServiceProvider);

      final rootFolders = scanner.rootFolders;
      seenAll.clear();
      allRootSongs.clear();
      for (final folder in rootFolders) {
        for (final song in folder.allSongs) {
          if (seenAll.add(song.path)) {
            allRootSongs.add(song);
          }
        }
      }

      if (allRootSongs.isNotEmpty) {
        debugPrint(
          '[stress-test] Found ${allRootSongs.length} root folder songs to play.',
        );
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }

    if (!mounted || audioService == null) return;

    // Fallback: If no root songs are scanned yet, try reading non-external songs from MetadataDatabase
    if (allRootSongs.isEmpty) {
      debugPrint(
        '[stress-test] Root folders empty. Checking database for non-external songs...',
      );
      try {
        final db = MetadataDatabase();
        final songs = await db.getAllSongMetadata();
        final filtered = songs.where((song) {
          final flags = song.sourceFlags ?? 0;
          return (flags & SongSourceFlags.external) == 0;
        });

        for (final firstMetadata in filtered) {
          allRootSongs.add(
            MusicFile(
              path: firstMetadata.path,
              name: p.basename(firstMetadata.path),
              title: firstMetadata.title,
              artist: firstMetadata.artist,
              album: firstMetadata.album,
              trackNumber: firstMetadata.trackNumber,
              id: firstMetadata.id,
              artworkPath: firstMetadata.artworkPath,
              thumbnailPath: firstMetadata.thumbnailPath,
              artworkWidth: firstMetadata.artworkWidth,
              artworkHeight: firstMetadata.artworkHeight,
              durationMillis: firstMetadata.duration,
              lastModifiedTime: firstMetadata.lastModifiedTime,
            ),
          );
        }
        debugPrint(
          '[stress-test] Fallback database query found ${allRootSongs.length} non-external songs.',
        );
      } catch (e) {
        debugPrint('[stress-test] Fallback database query failed: $e');
      }
    }

    if (allRootSongs.isNotEmpty) {
      debugPrint(
        '[stress-test] Triggering "Play All" on root directory and seeking first song to 0ms...',
      );
      await audioService.playPlaylist(
        allRootSongs,
        source: PlaybackSource(
          type: PlaybackSourceType.folder,
          id: 'root',
          name: 'Directory',
        ),
      );

      // Wait a bit for playback to be initialized
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;

      // Seek to 0ms and ensure playback is started
      await audioService.seek(Duration.zero);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;

      final isPlaying = ref.read(audioIsPlayingProvider);
      if (!isPlaying) {
        debugPrint('[stress-test] Starting playback...');
        await audioService.togglePlay();
      }

      // Automatically navigate to the PlaybackPage (index 1) after clicking Play All
      debugPrint('[stress-test] Navigating to playback page...');
      await _onDestinationSelected(kMainTabPlayback);
    } else {
      debugPrint(
        '[stress-test] WARNING: No music files available to run Play All in stress test.',
      );
      // Still navigate to PlaybackPage so the UI is on the correct page
      await _onDestinationSelected(kMainTabPlayback);
    }
  }

  Future<void> _onDestinationSelected(int index) async {
    if (index == kMainTabSettings) {
      await _openSettingsPage();
      return;
    }
    if (index == kMainTabPlayback) {
      _expandPlayback();
      return;
    }
    if (_isPlaybackDrawerOpen) {
      _collapsePlayback();
    }
    _selectTab(index);
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    // if (FloatingDockScrollHelper.traceEnabled) {
    //   AppLog.log(
    //     '[DockTrace] _selectTab $_currentIndex → $index '
    //     'collapsed=${ref.read(floatingDockCollapsedProvider)} '
    //     'prep=${ref.read(floatingDockCollapseProgressProvider).toStringAsFixed(2)}',
    //     mirrorToConsole: true,
    //   );
    // }
    ref.read(previousMainTabIndexProvider.notifier).setIndex(_currentIndex);
    ref.read(mainTabIndexProvider.notifier).setIndex(index);
    // 切页不干预收起态：收起是由滚动派生的状态。这里若强行 setCollapsed(false)，
    // 展开动画（300ms）会和新页面紧接着的向下滚动收起判定撞在一起，
    // 表现为「先展开一下又收起」。只清掉上一页残留的累计距离与半收起进度。
    _dockScrollHelper.reset(ref);
    Tooltip.dismissAllToolTips();
    setState(() {
      _currentIndex = index;
    });
  }

  void _scheduleStartupUpdateCheck({bool? isStressTest}) {
    final stressTest =
        isStressTest ??
        widget.args.any(
          (arg) => arg == '--stress-test' || arg == '--audio-stress-test',
        );
    if (stressTest || !AppChannel.isGitHubRelease) return;
    _startupUpdateTimer?.cancel();
    _startupUpdateTimer = Timer(
      const Duration(seconds: 3),
      _runStartupUpdateCheck,
    );
  }

  Future<void> _runStartupUpdateCheck() async {
    if (!mounted || !AppChannel.isGitHubRelease) return;
    final notifier = ref.read(appUpdateProvider.notifier);
    final result = await notifier.checkOnStartup();
    if (!mounted ||
        result.status != AppUpdateCheckStatus.available ||
        !result.shouldShowStartupToast ||
        result.update == null) {
      return;
    }

    final update = result.update!;
    await notifier.markToastShown(update.version);
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;

    AppSnackBar.show(
      context,
      ref,
      SnackBar(
        content: Text(
          update.isPrerelease
              ? l10n.betaUpdateAvailableToast(update.version)
              : l10n.updateAvailableToast(update.version),
        ),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: l10n.viewUpdate,
          onPressed: () {
            if (!mounted) return;
            _openSettingsPage(initialSection: SettingsSection.about);
          },
        ),
      ),
    );
  }

  Future<void> _openSettingsPage({
    SettingsSection initialSection = SettingsSection.home,
  }) async {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final Widget page =
        (initialSection != SettingsSection.home && !isLandscape)
            ? SettingsDetailPage(section: initialSection)
            : SettingsPage(initialSection: initialSection);

    if (Platform.isIOS || Platform.isMacOS) {
      await Navigator.of(
        context,
      ).push(CupertinoPageRoute<void>(builder: (_) => page));
    } else {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => page));
    }
  }

  Widget _buildCurrentPage(
    bool isDesktop,
    bool useSidebar,
    bool isCoverFlowImmersive,
  ) {
    _visitedTabs.add(_currentIndex);
    // 窗口足够宽时左侧导航栏展开为图标 + 文字，否则收回为纯图标（支持拖拽调节与折叠）
    final double railWidth = useSidebar
        ? ref.watch(sidebarRailWidthProvider(MediaQuery.sizeOf(context).width))
        : 0.0;
    final double leftPadding = railWidth;

    // 远程媒体库是「有活跃会话才有内容」的一级栏目：会话被断开后槽位连同
    // Rail / dock 入口一起消失（`_visitedTabs` 里的记录不影响，槽位由这里判断）。
    final remoteSession = ref.watch(activeRemoteSessionProvider);
    final bool canShowRemoteLibrary =
        (remoteSession?.server.type.isMediaLibrary ?? false) &&
        ref.watch(isProUnlockedProvider);

    return IndexedStack(
      index: _currentIndex.clamp(0, kMainTabSlotCount - 1),
      children: [
        _visitedTabs.contains(kMainTabFolders)
            ? Padding(
                padding: EdgeInsets.only(top: 0, left: leftPadding),
                child: FoldersPage(
                  key: _foldersPageKey,
                  onOpenPlayback: () => _onDestinationSelected(kMainTabPlayback),
                ),
              )
            : const SizedBox.shrink(),
        canShowRemoteLibrary &&
                _visitedTabs.contains(kMainTabRemoteLibrary)
            ? Padding(
                // left 恒为 0：让位下放到 `RemotePageShell(avoidRail: true)`。
                // 远程详情页的封面要能延伸到 Rail 下方、顶栏浮动胶囊贴 Rail 右侧，
                // 与本地库详情页一致；外层一刀切会让它永远做不到。
                padding: const EdgeInsets.only(top: 0, left: 0),
                child: RemoteLibraryPage(
                  // 换服务器时必须整页重建：五个 loader 的 State 全部绑在
                  // server/password 上，复用 State 会拿着旧服务器继续拉数据。
                  key: _remoteLibraryPageKey,
                  server: remoteSession!.server,
                  password: remoteSession.password,
                ),
              )
            : const SizedBox.shrink(),
        // 播放页是覆盖在底层 Tab 之上的抽屉，不占导航槽位（保留占位便于对照索引）
        const SizedBox.shrink(),
        _visitedTabs.contains(kMainTabLibrary)
            ? Padding(
                padding: const EdgeInsets.only(top: 0, left: 0),
                child: LibraryPage(
                  key: _libraryPageKey,
                  initialTabIndex: widget.initialLibraryTabIndex,
                  initialAlbums3DView: widget.initialAlbums3DView,
                  initialAlbums3DIndex: widget.initialAlbums3DIndex,
                  useSidebar: useSidebar,
                  railWidth: railWidth,
                ),
              )
            : const SizedBox.shrink(),
        _visitedTabs.contains(kMainTabQueue)
            ? Padding(
                padding: EdgeInsets.only(top: 0, left: leftPadding),
                child: const QueuePage(),
              )
            : const SizedBox.shrink(),
        _visitedTabs.contains(kMainTabSharing)
            ? Padding(
                padding: EdgeInsets.only(
                  top: isDesktop ? 32 : 0,
                  left: leftPadding,
                ),
                child: const SharingPage(),
              )
            : const SizedBox.shrink(),
      ],
    );
  }

  Future<void> _triggerOnboardingFlow() async {
    if (_isOnboardingDialogOpen || !mounted) return;
    _isOnboardingDialogOpen = true;

    // Ensure all overlying routes (e.g. SettingsPage, dialogs) are closed and return to root
    final nav =
        navigatorKey.currentState ?? Navigator.of(context, rootNavigator: true);
    nav.popUntil((route) => route.isFirst);

    // Ensure we are on directory page (tab 0)
    if (_currentIndex != kMainTabFolders) {
      _isOnboardingDialogOpen = false;
      await _onDestinationSelected(kMainTabFolders);
      return;
    }

    // Give a brief moment for directory page layout/transitions to settle
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) {
      _isOnboardingDialogOpen = false;
      return;
    }

    await MusicFoldersDialog.show(context, isOnboarding: true);

    if (!mounted) return;
    _isOnboardingDialogOpen = false;

    final settings = ref.read(settingsServiceProvider);
    settings.hasShownOnboarding = true;

    if (ref.read(trialResetNoticePendingProvider)) {
      _checkAndShowTrialResetNotice();
    }
    _scheduleStartupUpdateCheck();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Listen for pending trial reset notice
    ref.listen<bool>(trialResetNoticePendingProvider, (previous, next) {
      if (next && !_isTrialResetNoticeDialogOpen && !_isOnboardingDialogOpen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _checkAndShowTrialResetNotice();
          }
        });
      }
    });

    // Listen for onboarding status change (e.g. reset from settings)
    ref.listen<bool>(
      settingsServiceProvider.select((s) => s.hasShownOnboarding),
      (previous, next) {
        if (!next && !_isOnboardingDialogOpen) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _triggerOnboardingFlow();
            }
          });
        }
      },
    );

    // Listen for small window mode transitions
    ref.listen<
      ({bool isSmallMode, SmallWindowBottomPanelMode bottomPanelMode})
    >(
      settingsServiceProvider.select(
        (s) => (
          isSmallMode: s.isSmallWindowMode,
          bottomPanelMode: s.smallWindowBottomPanelMode,
        ),
      ),
      (previous, next) async {
        if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
          final settings = ref.read(settingsServiceProvider);

          final nextSmallMode = next.isSmallMode;
          final prevSmallMode = previous?.isSmallMode ?? false;
          final nextExpanded =
              next.bottomPanelMode != SmallWindowBottomPanelMode.collapsed;
          final prevExpanded =
              previous?.bottomPanelMode != SmallWindowBottomPanelMode.collapsed;

          if (nextSmallMode != prevSmallMode || nextExpanded != prevExpanded) {
            _ignoreResizeEventsUntil = DateTime.now().add(
              const Duration(milliseconds: 800),
            );
          }

          debugPrint(
            '[vynody] transition listener: prevSmall=$prevSmallMode, nextSmall=$nextSmallMode, prevExpanded=$prevExpanded, nextExpanded=$nextExpanded',
          );
          if (nextSmallMode) {
            // Enter small window mode or update small window dimensions
            final isFullScreen = await windowManager.isFullScreen();
            final isMaximized = await windowManager.isMaximized();

            if (isFullScreen) {
              await windowManager.setFullScreen(false);
            }
            if (isMaximized) {
              await windowManager.unmaximize();
            }
            await windowManager.setAlwaysOnTop(
              settings.isSmallWindowAlwaysOnTop,
            );

            // Only save regular size if transitioning from regular mode to small window mode
            // AND only if the window was in a normal state (not maximized and not fullscreen)
            if (!prevSmallMode && !isFullScreen && !isMaximized) {
              final currentSize = await windowManager.getSize();
              debugPrint(
                '[vynody] transitioning from regular to small. currentSize=$currentSize',
              );
              if (currentSize.width >=
                      PlaybackPageUiTuning.smallWindowMaxSize.width ||
                  currentSize.height >=
                      PlaybackPageUiTuning.smallWindowMaxSize.height) {
                settings.savedRegularWindowSize = currentSize;
                debugPrint(
                  '[vynody] savedRegularWindowSize set to $currentSize',
                );
              }
            }

            if (nextExpanded) {
              // Expanded small-window bottom panel mode: resizable within constraints
              const minSize = Size(360.0, 450.0);
              const maxSize = Size(480.0, 99999.0);

              await windowManager.setMinimumSize(minSize);
              await windowManager.setMaximumSize(maxSize);

              // Only change size if we weren't already in expanded mode or small mode
              if (!prevExpanded || !prevSmallMode) {
                final savedSize = settings.savedSmallWindowQueueSize;
                final clampedSize = Size(
                  savedSize.width.clamp(minSize.width, maxSize.width),
                  savedSize.height.clamp(minSize.height, maxSize.height),
                );
                debugPrint(
                  '[vynody] setting size for expanded small mode: clampedSize=$clampedSize (savedSize=$savedSize)',
                );
                await windowManager.setSize(clampedSize);
              }
            } else {
              // Collapsed mode: resizable between 360x360 and 600x600
              const minSize = Size(360.0, 360.0);
              const maxSize = Size(600.0, 600.0);

              await windowManager.setMinimumSize(minSize);
              await windowManager.setMaximumSize(maxSize);

              // Only change size if transitioning from expanded mode back to collapsed, or entering small window mode
              if (prevExpanded || !prevSmallMode) {
                final savedSize = settings.savedSmallWindowSize;
                final clampedSize = Size(
                  savedSize.width.clamp(minSize.width, maxSize.width),
                  savedSize.height.clamp(minSize.height, maxSize.height),
                );
                debugPrint(
                  '[vynody] setting size for collapsed small mode: clampedSize=$clampedSize (savedSize=$savedSize)',
                );
                await windowManager.setSize(clampedSize);
              }
            }
          } else if (prevSmallMode && !nextSmallMode) {
            // Exit small window mode
            // Save the last small window size right before we exit
            final currentSmallSize = await windowManager.getSize();
            debugPrint(
              '[vynody] exiting small window mode. currentSmallSize=$currentSmallSize',
            );
            if (previous?.bottomPanelMode !=
                SmallWindowBottomPanelMode.collapsed) {
              settings.savedSmallWindowQueueSize = currentSmallSize;
              debugPrint(
                '[vynody] exiting: savedSmallWindowQueueSize saved as $currentSmallSize',
              );
            } else {
              settings.savedSmallWindowSize = currentSmallSize;
              debugPrint(
                '[vynody] exiting: savedSmallWindowSize saved as $currentSmallSize',
              );
            }

            final isDrawerOpen = ref.read(rightQueueDrawerProvider);
            final double minWindowWidth = isDrawerOpen
                ? minWindowWidthForDrawer(ref.read(rightQueueDrawerWidthProvider))
                : kDefaultRegularMinWindowSize.width;
            await windowManager.setMinimumSize(
              Size(minWindowWidth, kDefaultRegularMinWindowSize.height),
            );
            await windowManager.setMaximumSize(const Size(99999, 99999));
            final savedSize = settings.savedRegularWindowSize;
            debugPrint(
              '[vynody] restoring regular window size: savedSize=$savedSize '
              'minWindowWidth=$minWindowWidth',
            );
            await windowManager.setSize(
              Size(
                math.max(savedSize.width, minWindowWidth),
                savedSize.height,
              ),
            );
            await windowManager.setAlwaysOnTop(false);
            if (settings.isRegularWindowMaximized) {
              await windowManager.maximize();
            }
          }
        }
      },
    );

    // Listen for incoming LAN file transfers
    ref.listen<IncomingTransferRequest?>(incomingRequestProvider, (
      previous,
      next,
    ) {
      if (next != null) {
        showIncomingTransferDialog(context, next);
      }
    });

    // Listen for incoming LAN lyrics requests
    ref.listen<IncomingLyricsRequest?>(incomingLyricsRequestProvider, (
      previous,
      next,
    ) {
      if (next != null) {
        showIncomingLyricsDialog(context, next);
      }
    });

    // Listen for incoming LAN metadata sync requests (v3)
    ref.listen<IncomingMetadataSyncRequest?>(
      incomingMetadataSyncRequestProvider,
      (previous, next) {
        if (next != null) {
          showIncomingMetadataSyncDialog(context, next);
        }
      },
    );

    // Listen for incoming LAN playlist requests
    ref.listen<IncomingPlaylistRequest?>(incomingPlaylistRequestProvider, (
      previous,
      next,
    ) {
      if (next != null) {
        showIncomingPlaylistDialog(context, next);
      }
    });

    // 跨设备传输完成回执：三条链路共用一条通知，发起方与被动方都会收到。
    // 此前只有歌单在被动方有提示，歌词导入完是静默的，导出方向两边都没有。
    ref.listen<LanSyncReceipt?>(lanSyncReceiptProvider, (previous, next) {
      if (next == null) return;
      // 有明细时不只有一句话，还要能让用户点开看是哪些歌没对上。
      AppSnackBar.show(
        context,
        ref,
        SnackBar(
          content: Text(lanSyncReceiptSummary(l10n, next)),
          action: next.hasDetails
              ? SnackBarAction(
                  label: l10n.lanSyncViewDetails,
                  onPressed: () => showLanSyncResultDialog(context, next),
                )
              : null,
        ),
      );
      ref.read(lanSyncReceiptProvider.notifier).clear();
    });

    // 被动方状态机：pending（确认框）→ running（这里显示进度）→ done（回执）。
    // 发起方的进度框由 sharing_page 自己管，这里只接接收方向 —— 否则同一台
    // 设备既在发又在收时会抢同一个对话框。
    ref.listen<LanSyncProgress?>(lanSyncProgressProvider, (previous, next) {
      if (next == null) {
        hideLanSyncProgressDialog();
        return;
      }
      if (next.direction != LanSyncDirection.incoming) return;
      if (!isLanSyncProgressDialogOpen) {
        showLanSyncProgressDialog(context);
      }
    });

    // Listen for lyrics preheat completion / cancellation
    ref.listen<LyricsPreheatSummary?>(
      lyricsPreheatProvider.select((s) => s.lastCompletedSummary),
      (previous, next) {
        if (next == null || next.completedEventId == previous?.completedEventId) {
          return;
        }
        final message = next.cancelled
            ? l10n.preloadLyricsCancelledSummary(
                next.processedCount,
                next.totalCount,
              )
            : l10n.preloadLyricsCompletedSummary(
                next.fetchedCount,
                next.aiGeneratedCount,
                next.translatedCount,
                next.skippedCount,
                next.failedCount,
              );
        AppSnackBar.show(
          context,
          ref,
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 4),
          ),
        );
      },
    );

    // Listen for incoming remote control pair requests
    ref.listen<IncomingRemotePairRequest?>(incomingRemotePairProvider, (
      previous,
      next,
    ) {
      if (next != null) {
        showIncomingRemotePairDialog(context, next);
      }
    });

    // Listen for Android USB exclusive DAC unexpected detachments
    ref.listen<int>(
      androidUsbExclusiveProvider.select((s) => s.detachedNoticeTick),
      (previous, next) {
        if (previous != null && next > previous) {
          AppSnackBar.show(
            context,
            ref,
            SnackBar(
              content: Text(l10n.androidUsbExclusiveDetachedNotice),
            ),
          );
        }
      },
    );

    // Listen for sharing warnings
    ref.listen<String?>(sharingWarningProvider, (previous, next) {
      if (next != null) {
        AppSnackBar.show(
          context,
          ref,
          SnackBar(
            content: Text(next),
            action: SnackBarAction(
              label: l10n.goToSettings,
              onPressed: () {
                _onDestinationSelected(kMainTabSharing);
              },
            ),
          ),
        );
        ref.read(sharingWarningProvider.notifier).setWarning(null);
      }
    });

    // Listen for transfer session updates to show progress dialogs and completion notifications
    ref.listen<List<TransferSession>>(activeTransfersProvider, (
      previous,
      next,
    ) {
      // 1. Globally show progress dialog for incoming receiving sessions
      for (final session in next) {
        if (!session.isSending &&
            (session.status == TransferStatus.transferring ||
                session.status == TransferStatus.pending)) {
          final wasTransferring =
              previous != null &&
              previous.any(
                (s) =>
                    s.id == session.id &&
                    (s.status == TransferStatus.transferring ||
                        s.status == TransferStatus.pending),
              );
          if (!wasTransferring) {
            showTransferProgressDialog(context, session.id);
          }
        }
      }

      if (previous == null) return;

      // 2. Show completion/failure SnackBar for finished sessions
      for (final session in next) {
        // We only care about receiving files
        if (session.isSending) continue;

        // Check the previous state of this session
        final prevList = previous.where((s) => s.id == session.id).toList();
        final prevSession = prevList.isNotEmpty ? prevList.first : null;

        // If it was already finished in the previous state, don't show the SnackBar again
        final wasFinished =
            prevSession != null &&
            (prevSession.status == TransferStatus.success ||
                prevSession.status == TransferStatus.failed ||
                prevSession.status == TransferStatus.cancelled);

        if (wasFinished) continue;

        // Check if the session has transitioned to a finished state
        final isFinished =
            session.status == TransferStatus.success ||
            session.status == TransferStatus.failed ||
            session.status == TransferStatus.cancelled;

        if (isFinished) {
          // If the progress dialog was shown, the dialog itself already displayed the SnackBar on dismiss
          if (hasShownTransferProgressDialog(session.id)) {
            continue;
          }

          final isSuccess = session.status == TransferStatus.success;
          final text = isSuccess
              ? l10n.receiveCompleted(
                  session.completedFilesCount ?? session.filesCount ?? 1,
                )
              : l10n.receiveFailed(session.fileName);

          AppSnackBar.show(context, ref, SnackBar(content: Text(text)));
        }
      }
    });

    final currentMusic = ref.watch(audioCurrentMusicProvider);
    final selectionScope = ref.watch(librarySelectionScopeProvider);
    final hideMiniPlayerForSelection =
        selectionScope != LibrarySelectionScope.none;
    final isRootSelectionMode =
        selectionScope == LibrarySelectionScope.folderRoot;
    final isPlaylistSelectionMode =
        selectionScope == LibrarySelectionScope.playlist;
    final isQueueSelectionMode = selectionScope == LibrarySelectionScope.queue;
    // 多选面板贴在当前页底部，MiniPlayer / dock 要让开它那 80dp。
    // 每个作用域只在自己所属的 tab 上生效，否则切到别的 tab 会莫名抬高。
    final bool isSelectionOnCurrentTab =
        (isRootSelectionMode && _currentIndex == kMainTabFolders) ||
        (isPlaylistSelectionMode && _currentIndex == kMainTabLibrary) ||
        (isQueueSelectionMode && _currentIndex == kMainTabQueue);
    final double selectionBottomInset = isSelectionOnCurrentTab ? 80.0 : 0.0;
    ref.listen<double>(audioVolumeProvider, (previous, next) {
      if (!mounted) return;
      final volumeChanged =
          _lastVolume != null && (_lastVolume! - next).abs() > 0.1;
      if (volumeChanged &&
          _audioService.shouldShowVolumeHudForLastVolumeChange) {
        _ui.setVolumeHudVisible(true);
      }
      _lastVolume = next;
    });

    ref.listen<bool>(isProUnlockedProvider, (previous, isUnlocked) {
      if (previous == isUnlocked) return;
      final serverState = ref.read(sharingServerStateProvider);
      final lanEnabled = ref.read(settingsServiceProvider).lanSharingEnabled;
      if (!isUnlocked) {
        if (serverState.isRunning) {
          ref.read(sharingServerStateProvider.notifier).stop();
        }
        final audio = ref.read(audioServiceProvider);
        unawaited(audio.setPlaybackSpeed(1.0));
      } else if (lanEnabled && !serverState.isRunning) {
        ref.read(sharingServerStateProvider.notifier).start();
      }
    });

    ref.listen<bool>(isPlaybackDrawerOpenProvider, (previous, next) {
      if (next) {
        _expandPlayback();
      } else {
        _collapsePlayback();
      }
    });

    // 远程媒体库的生命周期绑在 `ActiveRemoteSession` 上，不是路由：
    // * 会话出现（媒体源页点服务器 / 定位远程歌曲）→ 一级栏目才有内容，
    //   同时把分类索引归零，避免带着上一次的子分类直接进二级页；
    // * 会话被断开（概览页「断开连接」/ 服务器被删 / 连接失败放弃）→
    //   栏目与 Rail、dock 入口一起消失，当前停在远程库就退回媒体源。
    ref.listen<ActiveRemoteSession?>(activeRemoteSessionProvider, (
      previous,
      next,
    ) {
      // WebDAV / SMB 是目录树会话，仍在「媒体源」tab 的页面栈里，不进这个栏目。
      if (next != null && next.server.type.isMediaLibrary) {
        if (previous?.server.id == next.server.id) return;
        ref.read(remoteLibraryActiveTabIndexProvider.notifier).set(null);
        if (_isPlaybackDrawerOpen) _collapsePlayback();
        _selectTab(kMainTabRemoteLibrary);
        return;
      }
      ref.read(remoteLibraryActiveTabIndexProvider.notifier).set(null);
      if (_currentIndex == kMainTabRemoteLibrary) {
        _selectTab(kMainTabFolders);
      }
    });

    ref.listen<int>(mainTabIndexProvider, (previous, next) {
      if (next == kMainTabPlayback) {
        _expandPlayback();
      } else if (_currentIndex != next &&
          next >= 0 &&
          next < kMainTabSlotCount) {
        _selectTab(next);
      }
    });

    final settings = ref.watch(settingsServiceProvider);
    final theme = Theme.of(context);
    final bool isDesktop =
        Platform.isWindows || Platform.isLinux || Platform.isMacOS;
    final bool showCustomTitleBar =
        Platform.isWindows || Platform.isLinux || Platform.isMacOS;
    final Size size = MediaQuery.sizeOf(context);
    final bool isSmallWin = PlaybackPageUiTuning.isSmallWindow(
      size,
      isWaveformEnabled: ref.watch(isEffectiveWaveformEnabledProvider),
      isSmallWindowMode: settings.isSmallWindowMode,
    );
    _flightController.updateProgress(
      _playbackDrawerAnimController.value,
      isSmallWindow: isSmallWin,
      screenHeight: size.height,
      isDrawerOpen: _isPlaybackDrawerOpen,
    );
    _flightController.scheduleRefreshForWindowSizeChange(size);
    final bool isPlayback = isSmallWin || _isPlaybackDrawerOpen;
    final navBgBaseColor =
        theme.navigationBarTheme.backgroundColor ?? theme.colorScheme.surface;
    final navIndicatorBaseColor =
        theme.navigationBarTheme.indicatorColor ??
        theme.colorScheme.secondaryContainer;
    final bool isDrawerOpen =
        isDesktop && !isSmallWin && ref.watch(rightQueueDrawerProvider);
    final double rightDrawerWidth =
        isDrawerOpen ? ref.watch(rightQueueDrawerWidthProvider) : 0.0;
    final double effectiveWidth = size.width - rightDrawerWidth;
    final bool isLandscape = !isSmallWin && (effectiveWidth > size.height);
    final bool isCoverFlowImmersive =
        isLandscape && ref.watch(isCoverFlowImmersiveActiveProvider);
    final bool isShortLandscape = isLandscape && size.height < 500;
    final bool isAlbumDetailActive = ref.watch(isAlbumDetailActiveProvider);
    final double extraLeft = (isCoverFlowImmersive && isAlbumDetailActive)
        ? ref.watch(landscapeMiniPlayerExtraLeftProvider)
        : 0.0;
    final bool hideMiniPlayerForCoverFlow =
        isCoverFlowImmersive && isShortLandscape && !isAlbumDetailActive;
    final bool useSidebar = isLandscape;
    ref.listen<int>(audioUserTrackSwitchVersionProvider, (previous, next) {
      if (!mounted || previous == null || previous == next) return;
      if (!useSidebar) {
        resetFloatingDockWithRef(ref, animated: true);
      }
    });
    final bool isSidebarHidden = isCoverFlowImmersive;
    final bool hideImmersiveTabBar = isSidebarHidden;

    final double railWidth = (useSidebar && !isSidebarHidden)
        ? ref.watch(sidebarRailWidthProvider(size.width))
        : 0.0;

    final mainAppWidget = Focus(
      autofocus: true,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          AppLog.log(
            '[NavTrace] MainLayout.PopScope invoked: didPop=$didPop, result=$result',
            mirrorToConsole: true,
          );
          if (didPop) {
            // 主页面自己被弹掉了 —— 意味着有代码在栈顶调了 `Navigator.pop()`。
            // 后果是整个导航器变空，屏幕只剩窗口底色（白），返回键直接退到
            // 后台，只能杀进程重开。这条栈用来指认凶手。
            AppLog.log(
              '[NavTrace] !!! 主路由被 pop 掉了，调用栈：\n'
              '${StackTrace.current.toString().split('\n').take(14).join('\n')}',
              mirrorToConsole: true,
            );
            return;
          }
          _handleBackPressed();
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _handleDesktopPointerActivity,
          onPointerMove: _handleDesktopPointerActivity,
          onPointerHover: _handleDesktopPointerActivity,
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            extendBody: true,
            body: Stack(
              children: [
                Positioned.fill(
                  child: Row(
                    children: [
                      Expanded(
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (notification) => _dockScrollHelper
                              .handleScrollNotification(notification, ref),
                          child: GlobalDropTarget(
                            enable:
                                _currentIndex != kMainTabQueue &&
                                !(isSmallWin &&
                                    settings.smallWindowBottomPanelMode !=
                                        SmallWindowBottomPanelMode.collapsed),
                            child: _buildCurrentPage(
                              isDesktop,
                              useSidebar,
                              isCoverFlowImmersive,
                            ),
                          ),
                        ),
                      ),
                      if (isDesktop && !isSmallWin)
                        _CollapsibleRightQueueDrawer(
                          isOpen: isDrawerOpen,
                          width: ref.watch(rightQueueDrawerWidthProvider),
                          isDragging:
                              ref.watch(isDraggingRightQueueDrawerProvider),
                        ),
                    ],
                  ),
                ),
                if (useSidebar)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: SizedBox(
                      width: railWidth,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        opacity: hideImmersiveTabBar ? 0.0 : 1.0,
                        child: IgnorePointer(
                          ignoring: hideImmersiveTabBar,
                          child: SlidingNavigationRail(
                            backgroundColor: navBgBaseColor.withValues(
                              alpha: AppBlur.heavyAlpha(
                                theme.brightness == Brightness.dark,
                                isBlurEnabled:
                                    ref.watch(isBlurEffectEnabledProvider),
                              ),
                            ),
                            width: railWidth,
                            extended: railWidth > kSidebarRailWidthCollapsed,
                            selectedIndex: _currentIndex,
                            onDestinationSelected: (index) {
                              if (index == kMainTabPlayback) {
                                ref
                                    .read(settingsServiceProvider)
                                    .resetInactivity();
                              }
                              // 只有「再次点击已选中的媒体库主项」才退回仪表盘；
                              // 从其它主页面切回媒体库时不清空子分类索引，让原页面
                              // （含各子分类的路由栈）原样恢复。
                              if (index == kMainTabLibrary &&
                                  _currentIndex == kMainTabLibrary) {
                                ref
                                    .read(
                                      libraryActiveTabIndexProvider.notifier,
                                    )
                                    .set(null);
                              }
                              if (index == kMainTabRemoteLibrary &&
                                  _currentIndex == kMainTabRemoteLibrary) {
                                _remoteLibraryPageKey.currentState?.popToRoot();
                              }
                              _onDestinationSelected(index);
                            },
                            isLibraryExpanded: true,
                            librarySubIndex: ref.watch(
                              libraryActiveTabIndexProvider,
                            ),
                            onLibrarySubDestinationSelected: (subIndex) {
                              Tooltip.dismissAllToolTips();
                              ref
                                  .read(librarySelectionScopeProvider.notifier)
                                  .clear();
                              ref
                                  .read(libraryActiveTabIndexProvider.notifier)
                                  .set(subIndex);
                              if (_currentIndex != kMainTabLibrary) {
                                _onDestinationSelected(kMainTabLibrary);
                              }
                            },
                            indicatorColor: navIndicatorBaseColor,
                            isPlayback: false,
                            isSettingsActive: ref.watch(
                              isSettingsPageActiveProvider,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                if (useSidebar)
                  KeyboardVisibilityBuilder(
                    builder: (context, isKeyboardVisible, child) =>
                        AnimatedPositioned(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      bottom:
                          (currentMusic != null &&
                              !hideMiniPlayerForSelection &&
                              !hideMiniPlayerForCoverFlow &&
                              !isKeyboardVisible)
                          ? (20.0 +
                                MediaQuery.paddingOf(context).bottom +
                                selectionBottomInset)
                          : -120.0,
                      left: railWidth + extraLeft,
                      right: rightDrawerWidth,
                      child: child!,
                    ),
                    child: Center(
                      child: currentMusic != null
                          ? Builder(
                                  builder: (context) {
                                    final audio = ref.read(
                                      audioServiceProvider,
                                    );
                                    final availableWidth =
                                        MediaQuery.sizeOf(context).width -
                                        railWidth -
                                        extraLeft -
                                        rightDrawerWidth;

                                    return IgnorePointer(
                                      ignoring:
                                          _isPlaybackDrawerOpen ||
                                          _playbackDrawerAnimController.value >
                                              0.0001,
                                      child: ValueListenableBuilder<bool>(
                                        valueListenable:
                                            _flightController
                                                .isFullyOpenNotifier,
                                        child: Container(
                                          key: const ValueKey('dynamic-island'),
                                          constraints: BoxConstraints(
                                            maxWidth: availableWidth * 0.9,
                                          ),
                                          child: PlaybackHeroCard(
                                            isMini: true,
                                            isLandscape: isLandscape,
                                            showMiniVolumeSlider:
                                                _showMiniVolumeSlider,
                                            onMiniTap: () =>
                                                _onDestinationSelected(
                                                  kMainTabPlayback,
                                                ),
                                            onPrevious: audio.previous,
                                            onPlayPause: audio.togglePlay,
                                            onNext: audio.next,
                                            onScrubbing: (val) {
                                              // 迷你播放器内部会处理局部 UI 状态
                                            },
                                            onSeek: (val) {
                                              audio.seek(
                                                Duration(
                                                  milliseconds:
                                                      (audio
                                                                  .duration
                                                                  .inMilliseconds *
                                                              val)
                                                          .toInt(),
                                                ),
                                              );
                                            },
                                            onVolumeTap: () {
                                              ref
                                                  .read(settingsServiceProvider)
                                                  .resetInactivity();
                                              final nextVisible =
                                                  !_showMiniVolumeSlider;
                                              setState(() {
                                                _showMiniVolumeSlider =
                                                    nextVisible;
                                              });
                                            },
                                            onMiniMouseExit: () {
                                              if (!_showMiniVolumeSlider) {
                                                return;
                                              }
                                              setState(() {
                                                _showMiniVolumeSlider = false;
                                              });
                                            },
                                            onVolumeChanged: (value) {
                                              ref
                                                  .read(settingsServiceProvider)
                                                  .resetInactivity();
                                              _ui.setVolumeHudVisible(true);
                                              audio.setVolume(
                                                value.roundToDouble(),
                                              );
                                            },
                                            onVolumeScroll: (deltaY) {
                                              ref
                                                  .read(settingsServiceProvider)
                                                  .resetInactivity();
                                              _ui.setVolumeHudVisible(true);
                                              audio.setVolume(
                                                (audio.volume - deltaY * 0.1)
                                                    .clamp(0.0, 100.0)
                                                    .roundToDouble(),
                                              );
                                            },
                                          ),
                                        ),
                                        builder: (context, isFullyOpen, child) {
                                          if (!isFullyOpen || isSmallWin) {
                                            return child!;
                                          }
                                          return Opacity(
                                            opacity: 0.0,
                                            child: child,
                                          );
                                        },
                                      ),
                                    );
                                  },
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey('empty-island'),
                                ),
                        ),
                      ),
                if (!useSidebar)
                  Builder(
                    builder: (context) {
                      final secondaryAnimation = ModalRoute.of(
                        context,
                      )?.secondaryAnimation;
                      final dock = FloatingDockBottomBar(
                        currentIndex: _currentIndex,
                        onDestinationSelected: _onDestinationSelected,
                        isPlayback: false,
                        isHidden: hideMiniPlayerForSelection,
                        hideMiniPlayer: hideMiniPlayerForSelection,
                        rightDrawerWidth: rightDrawerWidth,
                        additionalBottomOffset: selectionBottomInset,
                      );
                      if (secondaryAnimation == null) return dock;
                      return AnimatedBuilder(
                        animation: secondaryAnimation,
                        child: dock,
                        builder: (context, child) =>
                            secondaryAnimation.value >= 1.0
                            ? const SizedBox.shrink()
                            : child!,
                      );
                    },
                  ),
                // 播放页抽屉（Sliding Bottom Sheet）：自底向上滑入覆盖在底层页面与底层 Dock 之上，
                // 内部专辑封面反向抵消抽屉位移以沿屏幕坐标直接飞入轮播图槽位。
                // 桌面端队列抽屉展开时需避让，只覆盖队列抽屉左侧区域
                Builder(
                  builder: (context) {
                    final bool isDrawerActive = isSmallWin ||
                        _isPlaybackDrawerOpen ||
                        _playbackDrawerAnimController.value > 0.0001;
                    return Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      right: rightDrawerWidth,
                      child: IgnorePointer(
                        ignoring: !isDrawerActive,
                        child: TickerMode(
                          enabled: isDrawerActive,
                          child: Opacity(
                            opacity: isDrawerActive ? 1.0 : 0.0,
                            alwaysIncludeSemantics: false,
                            child: ClipRect(
                              child: AnimatedBuilder(
                                animation: _playbackDrawerAnimController,
                                builder: (context, child) {
                                  final double offsetY = isSmallWin
                                      ? 0.0
                                      : _flightController.currentSheetOffsetY;
                                  return Transform.translate(
                                    offset: Offset(0.0, offsetY),
                                    child: child,
                                  );
                                },
                                child: RepaintBoundary(
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned.fill(
                                        child: PlaybackPage(
                                          onCollapse: _collapsePlayback,
                                          isMouseActive: _isMouseActive,
                                        ),
                                      ),
                                      if (!useSidebar &&
                                          !isSmallWin &&
                                          !settings.isImmersiveTabBarEnabled)
                                        FloatingDockBottomBar(
                                          // 播放页是覆盖在底层 Tab 之上的抽屉，它自己不占
                                          // 导航位。这里沿用底层 Tab 的索引，让 Dock 高亮
                                          // 保持与「当前路由位置」一致，而不是全部熄掉。
                                          currentIndex: _currentIndex,
                                          onDestinationSelected: (index) {
                                            if (index == kMainTabPlayback) {
                                              return;
                                            }
                                            if (index == kMainTabSettings) {
                                              _openSettingsPage();
                                              return;
                                            }
                                            _selectTab(index);
                                            _collapsePlayback();
                                          },
                                          isPlayback: true,
                                          isHidden: false,
                                          hideMiniPlayer: true,
                                          rightDrawerWidth: 0.0,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: showCustomTitleBar
                      ? 36.0
                      : PlaybackPageUiTuning.statusBannerTop,
                  child: const SafeArea(
                    bottom: false,
                    child: LyricsTaskStatusBanner(
                      key: ValueKey('lyrics_task_status_banner'),
                    ),
                  ),
                ),
                if (showCustomTitleBar)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: DesktopWindowTitleBar(
                      brightness:
                          (isPlayback && !ref.watch(rightQueueDrawerProvider))
                          ? Brightness.dark
                          : theme.brightness,
                      showSmallWindowButton: true,
                      showButtonGroupBackground:
                          (!isPlayback &&
                              ((_currentIndex == kMainTabLibrary &&
                                      ref.watch(libraryActiveTabIndexProvider) ==
                                          null) ||
                                  (_currentIndex == kMainTabRemoteLibrary &&
                                      (ref
                                              .watch(activeRemoteSessionProvider)
                                              ?.server
                                              .type
                                              .isMediaLibrary ??
                                          false) &&
                                      ref.watch(isProUnlockedProvider) &&
                                      ref.watch(
                                            remoteLibraryActiveTabIndexProvider,
                                          ) ==
                                          null &&
                                      ref.watch(
                                        remoteLibraryOnDashboardProvider,
                                      )))) ||
                          (isPlayback && !ref.watch(rightQueueDrawerProvider)),
                      hideButtonsWhenInactive:
                          isPlayback && !ref.watch(rightQueueDrawerProvider),
                      isPlayback: isPlayback,
                    ),
                  ),
              ],
            ),
            bottomNavigationBar: null,
          ),
        ),
      ),
    );

    return mainAppWidget;
  }
}

/// 左侧导航栏单行条目的布局描述（高度 + 内容），用于逐行累加计算胶囊指示器的 Y 偏移
class _RailRow {
  const _RailRow({required this.height, required this.child});

  final double height;
  final Widget child;
}

class SlidingNavigationRail extends ConsumerStatefulWidget {
  final double width;
  final bool extended;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Color backgroundColor;
  final Color indicatorColor;
  final bool isPlayback;
  final bool isSettingsActive;
  final bool isLibraryExpanded;
  /// 当前选中的媒体库二级分类索引；null 表示停在媒体库仪表盘
  final int? librarySubIndex;
  final ValueChanged<int> onLibrarySubDestinationSelected;

  const SlidingNavigationRail({
    super.key,
    required this.width,
    required this.extended,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.backgroundColor,
    required this.indicatorColor,
    required this.isPlayback,
    required this.isSettingsActive,
    this.isLibraryExpanded = true,
    required this.librarySubIndex,
    required this.onLibrarySubDestinationSelected,
  });

  @override
  ConsumerState<SlidingNavigationRail> createState() =>
      _SlidingNavigationRailState();
}

class _SlidingNavigationRailState extends ConsumerState<SlidingNavigationRail> {
  final ScrollController _scrollController = ScrollController();
  bool _isHoveringLibrary = false;
  bool _isEditingLibrary = false;
  bool _isHoveringPlaylist = false;
  bool _isPlaylistExpanded = true;
  double _dragAccumulatedWidth = 0.0;

  @override
  void didUpdateWidget(covariant SlidingNavigationRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.extended) {
      if (_isEditingLibrary) {
        _isEditingLibrary = false;
      }
      if (_isHoveringPlaylist) {
        _isHoveringPlaylist = false;
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final settings = ref.watch(settingsServiceProvider);
    final isDark = theme.brightness == Brightness.dark;
    final isDesktop = AppIcons.isDesktopPlatform;

    // 远程媒体库是「有活跃会话才存在」的一级栏目：会话断开后条目与 Rail 上
    // 的整段小节（含子分类）一起消失，不会留下点进去是空白的入口。
    final remoteSession = ref.watch(activeRemoteSessionProvider);
    final bool hasRemoteLibrary =
        (remoteSession?.server.type.isMediaLibrary ?? false) &&
        ref.watch(isProUnlockedProvider);

    final destinations = [
      (
        index: kMainTabFolders,
        label: l10n.scanDirectory,
        icon: isDesktop ? AppIcons.folder : Icons.folder_outlined,
        selectedIcon: isDesktop ? AppIcons.folderActive : Icons.folder,
      ),
      if (hasRemoteLibrary)
        (
          index: kMainTabRemoteLibrary,
          label: l10n.remoteLibrary,
          icon: isDesktop ? AppIcons.cloud : Icons.cloud_outlined,
          selectedIcon: isDesktop ? AppIcons.cloudActive : Icons.cloud,
        ),
      (
        index: kMainTabLibrary,
        label: l10n.homeTab,
        icon: isDesktop ? AppIcons.libraryHome : Icons.playlist_play_outlined,
        selectedIcon:
            isDesktop ? AppIcons.libraryHomeActive : Icons.playlist_play,
      ),
      (
        index: kMainTabQueue,
        label: l10n.queueTab,
        icon: isDesktop ? AppIcons.queue : Icons.queue_music_outlined,
        selectedIcon: isDesktop ? AppIcons.queueActive : Icons.queue_music,
      ),
      (
        index: kMainTabSharing,
        label: l10n.share,
        icon: isDesktop ? AppIcons.share : Icons.share_outlined,
        selectedIcon: isDesktop ? AppIcons.shareActive : Icons.share,
      ),
      (
        index: kMainTabSettings,
        label: l10n.settings,
        icon: isDesktop ? AppIcons.settings : Icons.settings_outlined,
        selectedIcon: isDesktop ? AppIcons.settingsActive : Icons.settings,
      ),
    ];

    // 远程媒体库的二级分类，顺序与 `remoteLibraryActiveTabIndexProvider` 一致
    // （也就是 `RemoteLibraryPage._tabNavigatorKeys` 的下标）。主项即概览页。
    final remoteSubDestinations = [
      (
        index: 0,
        label: l10n.albums,
        icon: isDesktop ? AppIcons.album : Icons.album_outlined,
        selectedIcon: isDesktop ? AppIcons.albumActive : Icons.album_rounded,
      ),
      (
        index: 1,
        label: l10n.artists,
        icon: isDesktop ? AppIcons.artist : Icons.mic_external_on_outlined,
        selectedIcon:
            isDesktop ? AppIcons.artistActive : Icons.mic_external_on_rounded,
      ),
      (
        index: 2,
        label: l10n.genres,
        icon: isDesktop ? AppIcons.genre : Icons.style_outlined,
        selectedIcon: isDesktop ? AppIcons.genreActive : Icons.style_rounded,
      ),
      (
        index: 3,
        label: l10n.songs,
        icon: isDesktop ? AppIcons.song : Icons.music_note_outlined,
        selectedIcon:
            isDesktop ? AppIcons.songActive : Icons.music_note_rounded,
      ),
      (
        index: 4,
        label: l10n.playlists,
        icon: isDesktop ? AppIcons.playlist : Icons.queue_music_outlined,
        selectedIcon:
            isDesktop ? AppIcons.playlistActive : Icons.queue_music_rounded,
      ),
      (
        index: 5,
        label: l10n.search,
        icon: isDesktop ? AppIcons.search : Icons.search_rounded,
        selectedIcon: isDesktop ? AppIcons.searchActive : Icons.search_rounded,
      ),
    ];

    // 媒体库的二级分类入口，顺序与 libraryActiveTabIndexProvider 一致
    final librarySubDestinations = [
      (
        id: 'recentlyPlayed',
        index: 1,
        label: l10n.recentlyPlayed,
        icon: isDesktop ? AppIcons.recentlyPlayed : Icons.history_rounded,
        selectedIcon:
            isDesktop ? AppIcons.recentlyPlayedActive : Icons.history_rounded,
      ),
      (
        id: 'mostPlayed',
        index: 2,
        label: l10n.mostPlayed,
        icon:
            isDesktop ? AppIcons.mostPlayed : Icons.local_fire_department_rounded,
        selectedIcon: isDesktop
            ? AppIcons.mostPlayedActive
            : Icons.local_fire_department_rounded,
      ),
      (
        id: 'recentlyAdded',
        index: 3,
        label: l10n.recentlyAdded,
        icon: isDesktop ? AppIcons.recentlyAdded : Icons.auto_awesome_rounded,
        selectedIcon: isDesktop
            ? AppIcons.recentlyAddedActive
            : Icons.auto_awesome_rounded,
      ),
      (
        id: 'albums',
        index: 4,
        label: l10n.albums,
        icon: isDesktop ? AppIcons.album : Icons.album_rounded,
        selectedIcon: isDesktop ? AppIcons.albumActive : Icons.album_rounded,
      ),
      (
        id: 'artists',
        index: 5,
        label: l10n.artists,
        icon: isDesktop ? AppIcons.artist : Icons.mic_external_on_rounded,
        selectedIcon:
            isDesktop ? AppIcons.artistActive : Icons.mic_external_on_rounded,
      ),
      (
        id: 'ratedSongs',
        index: 6,
        label: l10n.ratedSongs,
        icon: isDesktop ? AppIcons.ratedSongs : Icons.star_outline_rounded,
        selectedIcon:
            isDesktop ? AppIcons.ratedSongsActive : Icons.star_rounded,
      ),
      (
        id: 'genres',
        index: 7,
        label: l10n.genres,
        icon: isDesktop ? AppIcons.genre : Icons.style_outlined,
        selectedIcon: isDesktop ? AppIcons.genreActive : Icons.style_rounded,
      ),
      (
        id: 'years',
        index: 8,
        label: l10n.years,
        icon: isDesktop ? AppIcons.years : Icons.calendar_month_outlined,
        selectedIcon:
            isDesktop ? AppIcons.yearsActive : Icons.calendar_month_rounded,
      ),
      (
        id: 'search',
        index: 9,
        label: l10n.search,
        icon: isDesktop ? AppIcons.search : Icons.search_rounded,
        selectedIcon: isDesktop ? AppIcons.searchActive : Icons.search_rounded,
      ),
    ];

    const double itemHeight = 44.0;
    const double subItemHeight = 44.0;
    final double sectionHeaderHeight = widget.extended ? 36.0 : 12.0;

    final double leadingHeight = Platform.isIOS ? 56.0 : 32.0;
    final double topInset = math.max(
      leadingHeight,
      MediaQuery.paddingOf(context).top,
    );

    // Rail 文字色与曲目行（SongZoomItem / AlbumSongTile）保持同一套：
    // 选中 = colorScheme.primary，未选中 = colorScheme.onSurface（正文色，不用变体灰）。
    // 分区小标题对齐曲目行的副标题（艺术家行）用 onSurfaceVariant，保留层级。
    // 播放页/小窗叠在封面模糊背景上，统一取白色保证可读。
    final activeColor = widget.isPlayback
        ? Colors.white
        : theme.colorScheme.primary;
    final inactiveColor = widget.isPlayback
        ? Colors.white
        : theme.colorScheme.onSurface;
    final sectionLabelColor = widget.isPlayback
        ? Colors.white
        : theme.colorScheme.onSurfaceVariant;

    final int activeMainIndex = widget.selectedIndex;
    final int? activeSubIndex = widget.librarySubIndex;
    final bool isLibrarySubActive = activeSubIndex != null;
    /// 远程库当前选中的二级分类；null = 停在概览页。
    final int? remoteSubIndex = ref.watch(remoteLibraryActiveTabIndexProvider);
    final bool hasUpdateBadge = ref.watch(hasAvailableUpdateBadgeProvider);

    // 设置页固定钉在左下角，其余条目放进可滚动区
    final rows = <_RailRow>[];
    int pillRow = -1;

    final bool hasVisibleActiveSub =
        activeSubIndex != null &&
        (activeSubIndex == 0 ||
            settings.isLibraryTabVisible(
              librarySubDestinations
                      .firstWhereOrNull((d) => d.index == activeSubIndex)
                      ?.id ??
                  '',
            ));

    // 1. 上方主要导航区：媒体源(0)、远程媒体库(1，有条件)、媒体库(3)、队列(4)、分享(5)
    for (int i = 0; i < destinations.length - 1; i++) {
      final d = destinations[i];

      if (d.index == kMainTabRemoteLibrary) {
        // 远程媒体库主项 = 概览页；子分类选中时主项不亮（与媒体库同一约定）。
        final bool isHomeSelected =
            d.index == activeMainIndex &&
            !widget.isSettingsActive &&
            remoteSubIndex == null;

        if (isHomeSelected && !_isEditingLibrary) {
          pillRow = rows.length;
        }

        rows.add(
          _RailRow(
            height: itemHeight,
            child: _buildTile(
              icon: d.icon,
              selectedIcon: d.selectedIcon,
              label: d.label,
              isSelected: isHomeSelected,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () {
                if (_isEditingLibrary) {
                  setState(() {
                    _isEditingLibrary = false;
                  });
                }
                widget.onDestinationSelected(d.index);
              },
            ),
          ),
        );
      } else if (d.index == kMainTabLibrary) {
        // 媒体库（媒体库首页独立项）
        final bool isHomeSelected =
            d.index == activeMainIndex &&
            !widget.isSettingsActive &&
            (!isLibrarySubActive ||
                (!_isEditingLibrary && !hasVisibleActiveSub));

        if (isHomeSelected && !_isEditingLibrary) {
          pillRow = rows.length;
        }

        rows.add(
          _RailRow(
            height: itemHeight,
            child: _buildTile(
              icon: d.icon,
              selectedIcon: d.selectedIcon,
              label: d.label,
              isSelected: isHomeSelected,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () {
                if (_isEditingLibrary) {
                  setState(() {
                    _isEditingLibrary = false;
                  });
                }
                widget.onDestinationSelected(d.index);
              },
            ),
          ),
        );
      } else {
        final bool isSelected =
            d.index == activeMainIndex && !widget.isSettingsActive;
        if (isSelected && !_isEditingLibrary) {
          pillRow = rows.length;
        }
        rows.add(
          _RailRow(
            height: itemHeight,
            child: _buildTile(
              icon: d.icon,
              selectedIcon: d.selectedIcon,
              label: d.label,
              isSelected: isSelected,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () {
                if (_isEditingLibrary) {
                  setState(() {
                    _isEditingLibrary = false;
                  });
                }
                widget.onDestinationSelected(d.index);
              },
            ),
          ),
        );
      }
    }

    // 2. 远程媒体库分类（会话存在时才出现；在本地资料库之前呈现）
    if (hasRemoteLibrary) {
      rows.add(
        _RailRow(
          height: sectionHeaderHeight,
          child: _buildStaticSectionLabel(
            title: l10n.remoteLibrary,
            inactiveColor: sectionLabelColor,
          ),
        ),
      );

      for (final sub in remoteSubDestinations) {
        final bool isSubSelected =
            !_isEditingLibrary &&
            kMainTabRemoteLibrary == activeMainIndex &&
            !widget.isSettingsActive &&
            sub.index == remoteSubIndex;

        if (isSubSelected) {
          pillRow = rows.length;
        }

        rows.add(
          _RailRow(
            height: subItemHeight,
            child: _buildTile(
              icon: sub.icon,
              selectedIcon: sub.selectedIcon,
              label: sub.label,
              isSelected: isSubSelected,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () {
                Tooltip.dismissAllToolTips();
                ref.read(librarySelectionScopeProvider.notifier).clear();
                ref
                    .read(remoteLibraryActiveTabIndexProvider.notifier)
                    .set(sub.index);
                // 进退栈由 `RemoteLibraryPage` 统一响应 provider 完成，
                // 这里只保证人已经在远程库这个一级栏目上。
                if (kMainTabRemoteLibrary != activeMainIndex) {
                  widget.onDestinationSelected(kMainTabRemoteLibrary);
                }
              },
            ),
          ),
        );
      }
    }

    // 3. 媒体库小标题行（右侧带「编辑」/「完成」按钮）
    rows.add(
      _RailRow(
        height: sectionHeaderHeight,
        child: _buildSectionHeader(
          title: l10n.list,
          activeColor: activeColor,
          inactiveColor: sectionLabelColor,
          subDestinations: librarySubDestinations,
        ),
      ),
    );

    // 4. 媒体库分类子 Tab
    for (int s = 0; s < librarySubDestinations.length; s++) {
      final sub = librarySubDestinations[s];
      final bool isVisible = settings.isLibraryTabVisible(sub.id);
      if (!_isEditingLibrary && !isVisible) {
        continue;
      }

      final bool isSubSelected =
          !_isEditingLibrary &&
          kMainTabLibrary == activeMainIndex &&
          !widget.isSettingsActive &&
          isLibrarySubActive &&
          sub.index == widget.librarySubIndex;

      if (isSubSelected) {
        pillRow = rows.length;
      }

      Widget? leading;
      if (_isEditingLibrary && widget.extended) {
        leading = _buildCheckbox(
          isChecked: isVisible,
          activeColor: activeColor,
          borderColor: isDark ? Colors.white38 : Colors.black38,
        );
      }

      rows.add(
        _RailRow(
          height: subItemHeight,
          child: _buildTile(
            icon: sub.icon,
            selectedIcon: sub.selectedIcon,
            label: sub.label,
            isSelected: isSubSelected,
            activeColor: activeColor,
            inactiveColor: inactiveColor,
            leading: leading,
            onTap: () {
              if (_isEditingLibrary) {
                ref
                    .read(settingsServiceProvider)
                    .toggleLibraryTabVisibility(sub.id);
              } else {
                widget.onLibrarySubDestinationSelected(sub.index);
              }
            },
          ),
        ),
      );
    }

    // 5. 播放列表分组（带展开收起按钮，下方平铺「全部播放列表」及各个具体歌单）
    final playlistService = ref.watch(playlistServiceProvider);
    final selectedPlaylistId = ref.watch(selectedPlaylistIdProvider);
    final playlists = playlistService.playlists;

    rows.add(
      _RailRow(
        height: sectionHeaderHeight,
        child: _buildPlaylistSectionHeader(
          title: l10n.playlist,
          activeColor: activeColor,
          inactiveColor: sectionLabelColor,
          isExpanded: _isPlaylistExpanded,
          onToggleExpand: () {
            setState(() {
              _isPlaylistExpanded = !_isPlaylistExpanded;
            });
          },
          onTapTitle: () {
            if (!_isPlaylistExpanded) {
              setState(() {
                _isPlaylistExpanded = true;
              });
            }
            ref.read(selectedPlaylistIdProvider.notifier).set(null);
            widget.onLibrarySubDestinationSelected(0);
          },
        ),
      ),
    );

    if (_isPlaylistExpanded) {
      // 全部播放列表入口
      final bool isAllPlaylistsSelected =
          !_isEditingLibrary &&
          kMainTabLibrary == activeMainIndex &&
          !widget.isSettingsActive &&
          isLibrarySubActive &&
          0 == widget.librarySubIndex &&
          selectedPlaylistId == null;

      if (isAllPlaylistsSelected) {
        pillRow = rows.length;
      }

      rows.add(
        _RailRow(
          height: subItemHeight,
          child: _buildTile(
            icon: isDesktop ? AppIcons.playlist : Icons.library_music_outlined,
            selectedIcon:
                isDesktop ? AppIcons.playlistActive : Icons.library_music_rounded,
            label: l10n.allPlaylists,
            isSelected: isAllPlaylistsSelected,
            activeColor: activeColor,
            inactiveColor: inactiveColor,
            onTap: () {
              ref.read(selectedPlaylistIdProvider.notifier).set(null);
              widget.onLibrarySubDestinationSelected(0);
            },
          ),
        ),
      );

      // 各具体歌单
      for (int pIdx = 0; pIdx < playlists.length; pIdx++) {
        final pl = playlists[pIdx];
        final bool isFav = pl.id == PlaylistService.favoritePlaylistId;
        final bool isPlSelected =
            !_isEditingLibrary &&
            kMainTabLibrary == activeMainIndex &&
            !widget.isSettingsActive &&
            isLibrarySubActive &&
            0 == widget.librarySubIndex &&
            selectedPlaylistId == pl.id;

        if (isPlSelected) {
          pillRow = rows.length;
        }

        rows.add(
          _RailRow(
            height: subItemHeight,
            child: _buildTile(
              icon: isFav
                  ? (isDesktop ? AppIcons.favorite : Icons.favorite_border_rounded)
                  : (isDesktop ? AppIcons.queue : Icons.queue_music_rounded),
              selectedIcon: isFav
                  ? (isDesktop ? AppIcons.favoriteActive : Icons.favorite_rounded)
                  : (isDesktop ? AppIcons.queueActive : Icons.queue_music_rounded),
              label: localizedPlaylistName(context, pl),
              isSelected: isPlSelected,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () {
                ref.read(selectedPlaylistIdProvider.notifier).set(pl.id);
                widget.onLibrarySubDestinationSelected(0);
              },
            ),
          ),
        );
      }
    }

    double offsetOf(int rowIndex) {
      double offset = 0.0;
      for (int i = 0; i < rowIndex && i < rows.length; i++) {
        offset += rows[i].height;
      }
      return offset;
    }

    final double contentHeight = offsetOf(rows.length);
    final bool showPill = !_isEditingLibrary && pillRow >= 0;
    final double pillWidth = widget.extended ? widget.width - 16.0 : 44.0;
    final double pillLeft = widget.extended
        ? 8.0
        : (widget.width - pillWidth) / 2.0;
    final double pillHeight = showPill
        ? math.max(30.0, rows[pillRow].height - 6.0)
        : 30.0;
    final double pillTop = showPill
        ? offsetOf(pillRow) + (rows[pillRow].height - pillHeight) / 2.0
        : 0.0;
    final Color pillColor = widget.isPlayback
        ? Colors.white.withValues(alpha: 0.18)
        : (isDark
              ? theme.colorScheme.primary.withValues(alpha: 0.18)
              : theme.colorScheme.primary.withValues(alpha: 0.10));

    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);

    return ClipRect(
      child: AppBackdropFilter(
        filter: AppBlur.heavyFilter,
        child: Container(
          width: widget.width,
          padding: EdgeInsets.zero,
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            border: Border(right: BorderSide(color: borderColor, width: 0.5)),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Column(
                  children: [
                    SizedBox(height: topInset),

                    // 可滚动区：窗口高度不足时可上下滚动
                    Expanded(
                      child: Scrollbar(
                        controller: _scrollController,
                        thumbVisibility: false,
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          child: SizedBox(
                            width: widget.width,
                            height: contentHeight,
                            child: Stack(
                              children: [
                                // 1. 纵向平移滑动的胶囊指示器
                                AnimatedPositioned(
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.easeOutCubic,
                                  left: pillLeft,
                                  top: pillTop,
                                  width: pillWidth,
                                  height: pillHeight,
                                  child: IgnorePointer(
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 180),
                                      decoration: BoxDecoration(
                                        color: showPill
                                            ? pillColor
                                            : pillColor.withValues(alpha: 0.0),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ),

                                // 2. 各条目按累加偏移定位，胶囊可精确对齐任意分组中的条目
                                for (int i = 0; i < rows.length; i++)
                                  Positioned(
                                    top: offsetOf(i),
                                    left: 0,
                                    right: 0,
                                    height: rows[i].height,
                                    child: rows[i].child,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 分割线：把常驻的设置入口与上方的页面导航区分开
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: Container(
                        height: 0.5,
                        color: theme.dividerColor.withValues(alpha: 0.35),
                      ),
                    ),

                    // 设置页常驻左下角，不随上方条目滚动
                    SizedBox(
                      height: itemHeight,
                      child: _buildTile(
                        icon: destinations.last.icon,
                        selectedIcon: destinations.last.selectedIcon,
                        label: destinations.last.label,
                        isSelected: widget.isSettingsActive,
                        activeColor: activeColor,
                        inactiveColor: inactiveColor,
                        showBadge: hasUpdateBadge,
                        onTap: () {
                          if (_isEditingLibrary) {
                            setState(() {
                              _isEditingLibrary = false;
                            });
                          }
                          widget.onDestinationSelected(destinations.last.index);
                        },
                      ),
                    ),
                    SizedBox(
                      height: math.max(10.0, MediaQuery.paddingOf(context).bottom),
                    ),
                  ],
                ),
              ),
              if (MediaQuery.sizeOf(context).width >=
                  kSidebarRailExtendedMinWindowWidth)
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: SidebarResizeHandle(
                    isLeft: false,
                    onDoubleTap: () {
                      ref.read(settingsServiceProvider).sidebarRailCustomWidth =
                          kDefaultSidebarRailWidthExtended;
                    },
                    onDragStart: (_) {
                      _dragAccumulatedWidth = ref
                          .read(settingsServiceProvider)
                          .sidebarRailCustomWidth;
                      ref
                          .read(isDraggingSidebarRailProvider.notifier)
                          .set(true);
                    },
                    onDragUpdate: (details) {
                      final delta = details.primaryDelta ?? 0.0;
                      final s = ref.read(settingsServiceProvider);
                      _dragAccumulatedWidth += delta;
                      s.sidebarRailCustomWidth = _dragAccumulatedWidth.clamp(
                        kMinSidebarRailWidthExtended,
                        kMaxSidebarRailWidthExtended,
                      );
                    },
                    onDragEnd: (_) => ref
                        .read(isDraggingSidebarRailProvider.notifier)
                        .set(false),
                    onDragCancel: () => ref
                        .read(isDraggingSidebarRailProvider.notifier)
                        .set(false),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 静态分区小标题（无「编辑 / 完成」按钮）。
  /// 远程媒体库的分类由服务端能力决定，不可排序也不可隐藏，所以不需要编辑态。
  Widget _buildStaticSectionLabel({
    required String title,
    required Color inactiveColor,
  }) {
    if (!widget.extended) {
      return Center(
        child: Container(
          width: 24.0,
          height: 1.0,
          color: inactiveColor.withValues(alpha: 0.20),
        ),
      );
    }
    return Container(
      height: 36.0,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(
        left: 20.0,
        right: 14.0,
        top: 10.0,
        bottom: 2.0,
      ),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.0,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: inactiveColor,
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required Color activeColor,
    required Color inactiveColor,
    required List<
      ({
        String id,
        int index,
        IconData icon,
        IconData selectedIcon,
        String label,
      })
    >
    subDestinations,
  }) {
    if (!widget.extended) {
      return Center(
        child: Container(
          width: 24.0,
          height: 1.0,
          color: inactiveColor.withValues(alpha: 0.20),
        ),
      );
    }

    Widget? action;
    if (_isEditingLibrary) {
      action = _buildEditActionText(
        label: AppLocalizations.of(context)!.done,
        color: activeColor,
        onTap: () {
          setState(() {
            _isEditingLibrary = false;
          });
          final int? currentSub = ref.read(libraryActiveTabIndexProvider);
          if (currentSub != null && currentSub != 0) {
            final match = subDestinations.firstWhereOrNull((d) => d.index == currentSub);
            if (match != null && !ref.read(settingsServiceProvider).isLibraryTabVisible(match.id)) {
              ref.read(libraryActiveTabIndexProvider.notifier).set(null);
            }
          }
        },
      );
    } else if (_isHoveringLibrary) {
      action = _buildEditActionText(
        label: AppLocalizations.of(context)!.edit,
        color: inactiveColor,
        onTap: () {
          setState(() {
            _isEditingLibrary = true;
          });
        },
      );
    }

    return MouseRegion(
      onEnter: (_) {
        if (!_isHoveringLibrary) {
          setState(() {
            _isHoveringLibrary = true;
          });
        }
      },
      onExit: (_) {
        if (_isHoveringLibrary) {
          setState(() {
            _isHoveringLibrary = false;
          });
        }
      },
      child: Container(
        height: 36.0,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(
          left: 20.0,
          right: 14.0,
          top: 10.0,
          bottom: 2.0,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                  color: inactiveColor,
                ),
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }

  Widget _buildPlaylistSectionHeader({
    required String title,
    required Color activeColor,
    required Color inactiveColor,
    required bool isExpanded,
    required VoidCallback onToggleExpand,
    VoidCallback? onTapTitle,
  }) {
    if (!widget.extended) {
      return const SizedBox.shrink();
    }

    return MouseRegion(
      onEnter: (_) {
        if (!_isHoveringPlaylist) {
          setState(() {
            _isHoveringPlaylist = true;
          });
        }
      },
      onExit: (_) {
        if (_isHoveringPlaylist) {
          setState(() {
            _isHoveringPlaylist = false;
          });
        }
      },
      child: Container(
        height: 36.0,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(
          left: 20.0,
          right: 14.0,
          top: 10.0,
          bottom: 2.0,
        ),
        child: Row(
          children: [
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTapTitle,
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.0),
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                        color: inactiveColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_isHoveringPlaylist)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: onToggleExpand,
                  splashFactory: NoSplash.splashFactory,
                  highlightColor: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.all(3.0),
                    child: Icon(
                      AppIcons.isDesktopPlatform
                          ? (isExpanded
                              ? AppIcons.chevronDown
                              : AppIcons.chevronRight)
                          : (isExpanded
                              ? Icons.keyboard_arrow_down_rounded
                              : Icons.keyboard_arrow_right_rounded),
                      size: AppIcons.isDesktopPlatform ? 14.0 : 16.0,
                      color: inactiveColor,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckbox({
    required bool isChecked,
    required Color activeColor,
    required Color borderColor,
  }) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: isChecked ? activeColor : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isChecked ? activeColor : borderColor,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: isChecked
          ? Icon(
              AppIcons.isDesktopPlatform
                  ? AppIcons.check
                  : Icons.check_rounded,
              size: AppIcons.isDesktopPlatform ? 11 : 12,
              color: Colors.white,
            )
          : null,
    );
  }

  Widget _buildEditActionText({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required bool isSelected,
    required Color activeColor,
    required Color inactiveColor,
    required VoidCallback onTap,
    Widget? leading,
    Widget? trailing,
    bool showBadge = false,
    ValueChanged<bool>? onHover,
  }) {
    final Color color = isSelected ? activeColor : inactiveColor;
    final double iconSize = AppIcons.isDesktopPlatform ? 18.0 : 20.0;
    final Widget baseIcon = Icon(
      isSelected ? selectedIcon : icon,
      size: iconSize,
      color: color,
    );
    final Widget iconWithBadge = showBadge
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              baseIcon,
              Positioned(
                right: -3,
                top: -2,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          )
        : baseIcon;

    final Widget content;
    if (widget.extended) {
      content = Padding(
        padding: EdgeInsets.only(
          left: leading != null ? 14.0 : 20.0,
          right: 14.0,
        ),
        child: Row(
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 8)],
            iconWithBadge,
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      );
    } else {
      content = Center(child: iconWithBadge);
    }

    Widget tile = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        // 导航栏条目只保留悬浮提示，点击时不出现水波纹与高亮底色
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        child: SizedBox.expand(child: content),
      ),
    );

    tile = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: onHover != null ? (_) => onHover(true) : null,
      onExit: onHover != null ? (_) => onHover(false) : null,
      child: tile,
    );

    // 展开态已有文字标签，无需再依赖悬浮提示
    if (!widget.extended) {
      tile = AppTooltip(message: label, child: tile);
    }
    return tile;
  }
}

/// 支持丝滑拖拽调节与开合过渡动画的桌面端右侧队列抽屉容器。
///
/// 使用独立的 [AnimationController] 与 [OverflowBox] 裁剪方案，
/// 避免 [AnimatedSize] 在拖拽与动态重新布局（performLayout）期间自脏变异（mutated）的框架级异常，
/// 并在开合时提供平滑的抽屉滑入滑出视觉效果。
class _CollapsibleRightQueueDrawer extends StatefulWidget {
  final bool isOpen;
  final double width;
  final bool isDragging;

  const _CollapsibleRightQueueDrawer({
    required this.isOpen,
    required this.width,
    required this.isDragging,
  });

  @override
  State<_CollapsibleRightQueueDrawer> createState() =>
      _CollapsibleRightQueueDrawerState();
}

class _CollapsibleRightQueueDrawerState
    extends State<_CollapsibleRightQueueDrawer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: widget.isOpen ? 1.0 : 0.0,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant _CollapsibleRightQueueDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDragging) {
      // 拖拽期间保持完全展开状态，避免动画逻辑干扰手势
      if (_controller.value != 1.0) {
        _controller.value = 1.0;
      }
    } else if (widget.isOpen != oldWidget.isOpen) {
      if (widget.isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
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
      animation: _animation,
      builder: (context, child) {
        final progress = _animation.value;
        if (progress <= 0.0 && !widget.isOpen) {
          return const SizedBox.shrink();
        }
        final currentWidth = widget.width * progress;
        return SizedBox(
          width: currentWidth,
          child: ClipRect(
            child: OverflowBox(
              minWidth: 0.0,
              maxWidth: widget.width,
              alignment: Alignment.topRight,
              child: SizedBox(
                width: widget.width,
                child: child,
              ),
            ),
          ),
        );
      },
      child: const RightQueuePanel(),
    );
  }
}

