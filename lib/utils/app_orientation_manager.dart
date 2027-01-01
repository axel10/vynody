import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../pages/main_layout_riverpod.dart';
import '../player/audio/audio_riverpod.dart';
import '../player/settings/settings_service.dart';
import 'layout_constants.dart';

enum AppOrientationMode {
  unrestricted,
  portraitOnly,
  landscapeOnly,
}

/// 屏幕旋转转场遮罩状态
class AppOrientationCurtainState {
  final double opacity;
  final int durationMs;
  final Color? color;
  final bool isTransitioning;

  const AppOrientationCurtainState({
    this.opacity = 0.0,
    this.durationMs = 140,
    this.color,
    this.isTransitioning = false,
  });

  AppOrientationCurtainState copyWith({
    double? opacity,
    int? durationMs,
    Color? color,
    bool? isTransitioning,
  }) {
    return AppOrientationCurtainState(
      opacity: opacity ?? this.opacity,
      durationMs: durationMs ?? this.durationMs,
      color: color ?? this.color,
      isTransitioning: isTransitioning ?? this.isTransitioning,
    );
  }
}

class AppOrientationCurtainNotifier extends Notifier<AppOrientationCurtainState> {
  @override
  AppOrientationCurtainState build() => const AppOrientationCurtainState();

  void fadeIn({required Color color, int durationMs = 140}) {
    state = AppOrientationCurtainState(
      opacity: 1.0,
      durationMs: durationMs,
      color: color,
      isTransitioning: true,
    );
  }

  void fadeOut({int durationMs = 180}) {
    state = state.copyWith(
      opacity: 0.0,
      durationMs: durationMs,
      isTransitioning: false,
    );
  }
}

final appOrientationCurtainProvider =
    NotifierProvider<AppOrientationCurtainNotifier, AppOrientationCurtainState>(
  AppOrientationCurtainNotifier.new,
);

/// 移动端屏幕方向自适应管理器
/// - 手机端（Android 手机 / iPhone，shortestSide < 600）：默认全局锁定竖屏；打开播放页时解除锁定允许横竖屏自由旋转；进入 3D 唱片封面墙（Cover Flow）时自动切为横屏，退出恢复竖屏。
/// - 平板与桌面模式（iPad、Android 平板、折叠屏展开态、Android 桌面模式，shortestSide >= 600）：允许所有方向自由旋转。
/// - 桌面平台（Windows / macOS / Linux）：不设限制。
class AppOrientationManager {
  static const double tabletShortestSideBreakpoint = 600.0;

  @visibleForTesting
  static AppOrientationMode? currentMode;

  @visibleForTesting
  static SystemUiMode? currentSystemUiMode;

  @visibleForTesting
  static bool? isMobileOverride;

  @visibleForTesting
  static bool? isWindowedOverride;

  @visibleForTesting
  static bool skipAnimationForTest = false;

  static Timer? _manualStatusBarRehideTimer;

  @visibleForTesting
  static Duration manualStatusBarRehideDelay = const Duration(seconds: 3);

  static bool get isMobile =>
      isMobileOverride ?? (Platform.isAndroid || Platform.isIOS);

  static bool get isImmersiveSticky =>
      currentSystemUiMode == SystemUiMode.immersiveSticky;

  static bool get isStatusBarHidden =>
      currentSystemUiMode == SystemUiMode.immersiveSticky ||
      currentSystemUiMode == SystemUiMode.manual;

  static void _cancelManualStatusBarRehideTimer() {
    _manualStatusBarRehideTimer?.cancel();
    _manualStatusBarRehideTimer = null;
  }

  static void _scheduleManualStatusBarRehide() {
    _cancelManualStatusBarRehideTimer();
    _manualStatusBarRehideTimer = Timer(manualStatusBarRehideDelay, () {
      _manualStatusBarRehideTimer = null;
      if (isMobile && currentSystemUiMode == SystemUiMode.manual) {
        SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.manual,
          overlays: const [SystemUiOverlay.bottom],
        );
      }
    });
  }

  @visibleForTesting
  static void resetSystemUiStateForTest() {
    _cancelManualStatusBarRehideTimer();
    manualStatusBarRehideDelay = const Duration(seconds: 3);
    currentSystemUiMode = null;
    SystemChrome.setSystemUIChangeCallback(null);
  }

  /// 应用启动时尽早初始化默认屏幕方向
  static void init() {
    if (!isMobile) {
      return;
    }

    try {
      final view = PlatformDispatcher.instance.views.firstOrNull;
      if (view != null) {
        final pixelRatio = view.devicePixelRatio > 0 ? view.devicePixelRatio : 1.0;
        final logicalSize = view.physicalSize / pixelRatio;
        if (logicalSize.shortestSide < tabletShortestSideBreakpoint) {
          currentMode = AppOrientationMode.portraitOnly;
          SystemChrome.setPreferredOrientations(const [
            DeviceOrientation.portraitUp,
            DeviceOrientation.portraitDown,
          ]);
          return;
        }
      }
      currentMode = AppOrientationMode.unrestricted;
      SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    } catch (_) {
      // 避免早期初始化异常影响应用启动
    }
  }

  /// 依据当前屏幕尺寸、Cover Flow 与播放页展开状态同步设置屏幕方向
  static void syncWithMetrics({
    required double shortestSide,
    required bool isCoverFlowActive,
    bool isPlaybackOpen = false,
  }) {
    if (!isMobile) {
      return;
    }

    final bool isTabletOrDesktop = shortestSide >= tabletShortestSideBreakpoint;

    final AppOrientationMode targetMode;
    if (isTabletOrDesktop) {
      targetMode = AppOrientationMode.unrestricted;
    } else if (isCoverFlowActive) {
      targetMode = AppOrientationMode.landscapeOnly;
    } else if (isPlaybackOpen) {
      targetMode = AppOrientationMode.unrestricted;
    } else {
      targetMode = AppOrientationMode.portraitOnly;
    }

    if (currentMode == targetMode) {
      return;
    }

    currentMode = targetMode;

    switch (targetMode) {
      case AppOrientationMode.unrestricted:
        SystemChrome.setPreferredOrientations(DeviceOrientation.values);
        break;
      case AppOrientationMode.landscapeOnly:
        SystemChrome.setPreferredOrientations(const [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        break;
      case AppOrientationMode.portraitOnly:
        SystemChrome.setPreferredOrientations(const [
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]);
        break;
    }
  }

  /// 依据当前横竖屏、播放页展开状态、是否处于窗口化/分屏模式及用户设置的
  /// [statusBarMode] 同步系统栏模式：
  /// - 退出播放页、窗口化/分屏或设置为 `alwaysShow`：恢复 `edgeToEdge`
  /// - 全屏横屏播放页：启用粘性沉浸模式（`immersiveSticky`）
  /// - 全屏竖屏播放页且设置为 `alwaysHide`：启用 `manual` 仅保留底部栏（隐藏顶部状态栏）
  /// - 其余情况（默认 `landscapeOnly` 的竖屏播放页）：保持 `edgeToEdge`
  static void syncSystemUiMode({
    required bool isLandscape,
    required bool isPlaybackOpen,
    bool isWindowed = false,
    PlaybackStatusBarMode statusBarMode = PlaybackStatusBarMode.landscapeOnly,
  }) {
    if (!isMobile) {
      return;
    }

    final SystemUiMode targetUiMode;
    if (!isPlaybackOpen ||
        isWindowed ||
        statusBarMode == PlaybackStatusBarMode.alwaysShow) {
      targetUiMode = SystemUiMode.edgeToEdge;
    } else if (isLandscape) {
      targetUiMode = SystemUiMode.immersiveSticky;
    } else if (statusBarMode == PlaybackStatusBarMode.alwaysHide) {
      targetUiMode = SystemUiMode.manual;
    } else {
      targetUiMode = SystemUiMode.edgeToEdge;
    }

    if (currentSystemUiMode == null &&
        targetUiMode == SystemUiMode.edgeToEdge) {
      currentSystemUiMode = SystemUiMode.edgeToEdge;
      return;
    }

    if (currentSystemUiMode == targetUiMode) {
      return;
    }

    currentSystemUiMode = targetUiMode;
    if (targetUiMode == SystemUiMode.manual) {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: const [SystemUiOverlay.bottom],
      );
      SystemChrome.setSystemUIChangeCallback((
        bool systemOverlaysAreVisible,
      ) async {
        if (systemOverlaysAreVisible &&
            isMobile &&
            currentSystemUiMode == SystemUiMode.manual) {
          _scheduleManualStatusBarRehide();
        }
      });
    } else {
      _cancelManualStatusBarRehideTimer();
      SystemChrome.setSystemUIChangeCallback(null);
      SystemChrome.setEnabledSystemUIMode(targetUiMode);
    }
  }

  /// 应用从后台回到前台时，若当前应处于沉浸或隐藏状态栏模式则重新应用，避免部分 Android 机型状态栏未自动收回。
  static void reapplySystemUiModeIfImmersive() {
    if (!isMobile) {
      return;
    }
    if (currentSystemUiMode == SystemUiMode.immersiveSticky) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else if (currentSystemUiMode == SystemUiMode.manual) {
      _cancelManualStatusBarRehideTimer();
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: const [SystemUiOverlay.bottom],
      );
    }
  }

  /// 平滑切换 Cover Flow 沉浸模式（带暗转/亮转遮罩过渡）
  /// - 手机端：暗色模式淡入暗色遮罩，亮色模式淡入白色遮罩，在遮罩掩护下旋转屏幕并切换视图，渲染完成后淡出遮罩。
  /// - 平板/桌面端：无需强制横竖屏旋转，直接切换视图。
  static Future<void> toggleCoverFlow(
    WidgetRef ref,
    BuildContext context, {
    required bool target,
  }) async {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    final bool isPhone = isMobile && shortestSide < tabletShortestSideBreakpoint;

    // 非手机端（平板或桌面），无需旋转屏幕，直接切换
    if (!isPhone || skipAnimationForTest) {
      ref.read(isAlbum3DViewActiveProvider.notifier).set(target);
      return;
    }

    final curtainState = ref.read(appOrientationCurtainProvider);
    if (curtainState.isTransitioning) {
      // 转场中避免重复触发
      return;
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // 暗色模式用纯黑遮罩，亮色模式用纯白遮罩
    final Color curtainColor = isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);

    final notifier = ref.read(appOrientationCurtainProvider.notifier);

    // 1. 遮罩淡入（画面快速变暗或变白，遮盖即将发生的拉伸变形）
    const int fadeInMs = 140;
    notifier.fadeIn(color: curtainColor, durationMs: fadeInMs);
    await Future.delayed(const Duration(milliseconds: fadeInMs));

    // 2. 此时屏幕已被完全遮盖，安全更新 3D 状态并请求系统屏幕旋转
    ref.read(isAlbum3DViewActiveProvider.notifier).set(target);
    syncWithMetrics(
      shortestSide: shortestSide,
      isCoverFlowActive: target,
    );

    // 3. 等待系统屏幕旋转与底层首帧布局完成
    // target 为 true 则等待横屏，false 则等待竖屏
    final stopwatch = Stopwatch()..start();
    const timeoutMs = 450;
    while (context.mounted && stopwatch.elapsedMilliseconds < timeoutMs) {
      final view = PlatformDispatcher.instance.views.firstOrNull;
      if (view != null) {
        final size = view.physicalSize;
        final bool isTargetReached = target
            ? (size.width > size.height)
            : (size.height >= size.width);
        if (isTargetReached) {
          break;
        }
      }
      await Future.delayed(const Duration(milliseconds: 20));
    }

    // 确保当前方向下的新布局与排版在 GPU 上渲染完成
    try {
      await WidgetsBinding.instance.endOfFrame;
    } catch (_) {
      // 避免在测试环境等特殊情况下由于 frame 未调度抛出异常
    }

    // 4. 遮罩平滑淡出，呈现排版完美的视图
    const int fadeOutMs = 180;
    notifier.fadeOut(durationMs: fadeOutMs);
    await Future.delayed(const Duration(milliseconds: fadeOutMs));
  }
}

/// 监听屏幕方向及 Riverpod 状态的 Widget
class AppOrientationWatcher extends ConsumerStatefulWidget {
  final Widget child;

  const AppOrientationWatcher({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<AppOrientationWatcher> createState() => _AppOrientationWatcherState();
}

class _AppOrientationWatcherState extends ConsumerState<AppOrientationWatcher>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AppOrientationManager.reapplySystemUiModeIfImmersive();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCoverFlowActive = ref.watch(isCoverFlowImmersiveActiveProvider);
    final isPlaybackOpen = ref.watch(isPlaybackDrawerOpenProvider);
    final statusBarMode = ref.watch(playbackStatusBarModeProvider);
    final size = MediaQuery.sizeOf(context);
    final shortestSide = size.shortestSide;
    final isLandscape = size.width > size.height;
    final bool isWindowed = AppOrientationManager.isWindowedOverride ??
        (AppOrientationManager.isMobileOverride == true
            ? false
            : isWindowedEnvironment(context));
    final curtain = ref.watch(appOrientationCurtainProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppOrientationManager.syncWithMetrics(
        shortestSide: shortestSide,
        isCoverFlowActive: isCoverFlowActive,
        isPlaybackOpen: isPlaybackOpen,
      );
      AppOrientationManager.syncSystemUiMode(
        isLandscape: isLandscape,
        isPlaybackOpen: isPlaybackOpen,
        isWindowed: isWindowed,
        statusBarMode: statusBarMode,
      );
    });

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final defaultCurtainColor = isDark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    final Color effectiveCurtainColor = curtain.color ?? defaultCurtainColor;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: curtain.opacity == 0.0,
            child: AnimatedOpacity(
              opacity: curtain.opacity,
              duration: Duration(milliseconds: curtain.durationMs),
              curve: Curves.easeInOut,
              child: ColoredBox(
                color: effectiveCurtainColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
