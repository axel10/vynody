import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:path/path.dart' as p;
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:oktoast/oktoast.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';
import 'package:flutter/services.dart';
import 'package:audio_core/audio_core.dart'
    show configureFlutterTaglibFileAccess;
import 'package:scoped_file_access/scoped_file_access.dart';
import 'dialogs/close_window_action_dialog.dart';
import 'l10n/app_localizations.dart';
import 'pages/main_layout.dart';
import 'utils/layout_constants.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/lyrics/lyrics_ai_temp_files.dart';
import 'package:vynody/player/library/music_file_utils.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'utils/app_log.dart';
import 'utils/app_orientation_manager.dart';
import 'utils/app_surface_palette.dart';
import 'utils/memory_trace.dart';
import 'utils/startup_gate.dart';
import 'package:vynody/player/sharing/security/tls_certificate_service.dart';
import 'widgets/dock_reset_navigator_observer.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/platform/desktop_tray_service.dart';
import 'package:vynody/player/lyrics/custom_font_service.dart';
import 'package:vynody/player/pro/iap_service.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/update/windows_update_controller.dart';
import 'package:vynody/utils/app_snack_bar.dart';
import 'widgets/app_global_shortcuts.dart';
import 'widgets/volume_controls.dart';
import 'pages/main_layout_riverpod.dart';
import 'package:flutter_desktop_lyrics/flutter_desktop_lyrics.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/platform/standalone_queue_window_manager.dart';
import 'package:vynody/player/platform/right_queue_drawer_controller.dart';
import 'package:vynody/standalone_queue_app.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final List<String> _pendingFileOpenArgs = <String>[];
Timer? _pendingFileOpenRetryTimer;

/// 处理从外部（如双击、命令行）打开的文件列表
/// [args] 是外部传入的路径参数列表
void queueFileOpen(List<String> args) {
  if (args.isEmpty) return;
  AppLog.log(
    '[external-open] queueFileOpen args=$args pendingBefore=${_pendingFileOpenArgs.length}',
    mirrorToConsole: true,
  );
  _pendingFileOpenArgs.addAll(args);
  _tryDrainPendingFileOpenArgs();
}

void _tryDrainPendingFileOpenArgs() {
  if (_pendingFileOpenArgs.isEmpty) return;

  final context = navigatorKey.currentContext; // 获取全局导航上下文以访问 Provider
  if (context == null) {
    AppLog.log(
      '[external-open] navigator context not ready, will retry; pending=${_pendingFileOpenArgs.length}',
      mirrorToConsole: true,
    );
    _pendingFileOpenRetryTimer ??= Timer(const Duration(milliseconds: 100), () {
      _pendingFileOpenRetryTimer = null;
      _tryDrainPendingFileOpenArgs();
    });
    return;
  }

  final args = List<String>.from(_pendingFileOpenArgs);
  _pendingFileOpenArgs.clear();
  _pendingFileOpenRetryTimer?.cancel();
  _pendingFileOpenRetryTimer = null;

  AppLog.log('[external-open] draining args=$args', mirrorToConsole: true);

  unawaited(_handleFileOpenArgs(context, args));
}

Future<void> _handleFileOpenArgs(
  BuildContext context,
  List<String> args,
) async {
  final container = ProviderScope.containerOf(context);
  final audio = container.read(audioServiceProvider);

  AppLog.log(
    '[external-open] handleFileOpenArgs start args=$args',
    mirrorToConsole: true,
  );

  for (var arg in args) {
    // 处理路径中可能的双引号和两端空格
    final path = arg.replaceAll('"', '').trim();
    if (path.isEmpty) {
      AppLog.log(
        '[external-open] skip empty arg: "$arg"',
        mirrorToConsole: true,
      );
      continue;
    }

    // 检查文件是否存在
    final exists = path.startsWith('ipod-library://') ||
        await ScopedFileAccess.fileExists(path);
    final isMusic = path.startsWith('content://') ||
        path.startsWith('ipod-library://') ||
        MusicFileUtils.isMusicFilePath(path);
    AppLog.log(
      '[external-open] inspect path=$path exists=$exists isMusic=$isMusic',
      mirrorToConsole: true,
    );
    if (!exists) {
      continue;
    }

    // 如果是支持的音频文件
    if (isMusic) {
      AppLog.log(
        '[external-open] playFile begin path=$path',
        mirrorToConsole: true,
      );
      // 将文件添加到播放队列并开始播放
      // append: false 表示清空队列并将此歌曲设为唯一歌曲播放
      await audio.playFile(path, p.basename(path), append: false);
      AppLog.log(
        '[external-open] playFile done path=$path',
        mirrorToConsole: true,
      );

      // 自动跳转到播放详情界面（索引为1的 Tab）
      AppLog.log(
        '[external-open] navigateToMainTab(1) begin path=$path',
        mirrorToConsole: true,
      );
      if (!context.mounted) {
        return;
      }
      await navigateToMainTab(context, index: kMainTabPlayback);
      AppLog.log(
        '[external-open] navigateToMainTab(1) done path=$path',
        mirrorToConsole: true,
      );

      // 逻辑：匹配到第一个支持的文件即处理并跳出，避免一次打开大量文件导致界面混乱
      break;
    }
  }

  AppLog.log('[external-open] handleFileOpenArgs end', mirrorToConsole: true);
}

void main(List<String> args) async {

  // 录制启动时cpu占用，需要用时解除注释

  // StartupProfiler.recordStartup(duration: const Duration(seconds: 10));
  WidgetsFlutterBinding.ensureInitialized();
  if (DesktopLyrics.isLyricsWindow(args)) {
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      debugPrint('[DesktopLyrics FlutterError] ${details.exceptionAsString()}');
      if (details.stack != null) {
        debugPrint('[DesktopLyrics FlutterError Stack] ${details.stack}');
      }
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      debugPrint('[DesktopLyrics PlatformDispatcher Error] $error\n$stack');
      return true;
    };
    runApp(DesktopLyrics.createLyricsWindowApp(args));
    return;
  }

  if (StandaloneQueueWindowManager.isStandaloneQueueWindow(args)) {
    final windowId = args[1];
    final argumentStr = args.length > 2 ? args[2] : '';
    runApp(StandaloneQueueApp(windowId: windowId, arguments: argumentStr));
    return;
  }

  await AppLog.init();
  AppLog.install();
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details); // 强制在控制台显示
    AppLog.log(
      'Caught FlutterError: ${details.exceptionAsString()}',
      mirrorToConsole: true,
      stackTrace: details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLog.log(
      'Caught PlatformDispatcher error: $error',
      mirrorToConsole: true,
      stackTrace: stack,
    );
    return true;
  };

  HttpOverrides.global = LanHttpOverrides();

  if (Platform.isAndroid) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
  if (Platform.isIOS || Platform.isMacOS) {
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final libDir = await getApplicationSupportDirectory();
      final prefs = await SharedPreferences.getInstance();
      final rootPaths = prefs.getStringList('root_paths');
      final currentUuid = p.basename(p.dirname(docDir.path));
      if (Platform.isIOS) {
        AppLog.log('[iOS] Current UUID: $currentUuid', mirrorToConsole: true);
      }
      final lastUuid = prefs.getString('last_vynody_sandbox_uuid') ??
          (prefs.getString('last_known_sandbox_path') != null
              ? p.basename(prefs.getString('last_known_sandbox_path')!)
              : null);
      final historicalUuids = <String>{};
      if (lastUuid != null && lastUuid != currentUuid) {
        historicalUuids.add(lastUuid);
      }
      final knownUuidsList = prefs.getStringList('known_vynody_sandbox_uuids');
      if (knownUuidsList != null) {
        historicalUuids.addAll(knownUuidsList.where((u) => u.isNotEmpty && u != currentUuid));
      }

      ScannerPathUtils.setIosSandboxDirs(
        docDir: docDir.path,
        libDir: libDir.path,
        externalRoots: rootPaths,
        historicalSandboxUuids: historicalUuids.isNotEmpty ? historicalUuids : null,
      );
    } catch (e) {
      AppLog.log('Failed to initialize iOS sandbox directories: $e', mirrorToConsole: true);
    }
  }
  AppOrientationManager.init();
  AppLog.log('main start args=$args', mirrorToConsole: true);
  final traceMemory =
      args.any(
        (arg) => arg == '--trace-memory' || arg == '--memory-trace',
      ) ||
      Platform.environment['VYNODY_TRACE_MEMORY'] == '1';
  MemoryTrace.configure(enabled: traceMemory);
  MemoryTrace.snapshot(
    'main:start',
    details: <String, Object?>{'args': args.length},
  );

  if (Platform.isWindows || Platform.isLinux) {
    AppLog.log(
      'registering single instance handler',
      mirrorToConsole: true,
    );
    const singleInstanceChannel = MethodChannel('vynody/single_instance');
    singleInstanceChannel.setMethodCallHandler((call) async {
      if (call.method == 'onSecondInstance') {
        try {
          if (await windowManager.isMinimized()) {
            await windowManager.restore();
          }
          await windowManager.show();
          await windowManager.focus();
        } catch (e) {
          AppLog.log('Failed to restore window on second instance: $e', mirrorToConsole: true);
        }

        final List<dynamic> rawArgs = call.arguments;
        final argsList = rawArgs.cast<String>();
        AppLog.log(
          'second window args=$argsList count=${argsList.length}',
          mirrorToConsole: true,
        );
        queueFileOpen(argsList);
      }
    });
  }

  configureFlutterTaglibFileAccess();

  // 「用 Vynody 打开文件」三端统一走插件的 opened-files 通道：
  // - iOS：UIScene 生命周期
  // - macOS：AppDelegate 把 URL 交给插件
  // - Android：插件自己收 intent，把 content:// 解析成可读路径
  // security scope 与书签登记都在插件内完成，业务层只消费路径——不判平台，
  // 也不需要事后补 registerPersistentGrant。
  AppLog.log('[external-open] attaching opened-files relay');
  ScopedFileAccess.attachOpenedFilesHandler(queueFileOpen);
  try {
    final pending = await ScopedFileAccess.drainPendingOpenedFiles();
    if (pending.isNotEmpty) {
      AppLog.log(
        '[external-open] pending paths=$pending',
        mirrorToConsole: true,
      );
      queueFileOpen(pending);
    }
  } catch (e) {
    AppLog.log('[external-open] relay attach failed: $e', mirrorToConsole: true);
  }

  AppLog.log('initializing custom font service', mirrorToConsole: true);
  await CustomFontService.instance.init();
  AppLog.log('initializing settings service', mirrorToConsole: true);
  final settingsService = await SettingsService.init();
  MemoryTrace.snapshot('main:settings-ready');

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    AppLog.log('initializing window manager', mirrorToConsole: true);
    await windowManager.ensureInitialized();
    // 抽屉在启动时若是展开状态，窗口初始宽度必须容得下「抽屉 + 内容区最小宽度」，
    // 否则主界面一进来就被压成一条缝（歌词面板 0 宽 → 负宽度断言）。
    final double startupMinWindowWidth = settingsService.isRightQueueDrawerOpen
        ? minWindowWidthForDrawer(settingsService.rightQueueDrawerWidth)
        : kDefaultRegularMinWindowSize.width;
    final Size savedRegularSize = settingsService.savedRegularWindowSize;
    final double startupWindowWidth =
        savedRegularSize.width < startupMinWindowWidth
        ? startupMinWindowWidth
        : savedRegularSize.width;
    WindowOptions windowOptions = WindowOptions(
      size: Size(startupWindowWidth, savedRegularSize.height),
      minimumSize: Size(
        startupMinWindowWidth,
        kDefaultRegularMinWindowSize.height,
      ),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden,
      title: 'Vynody',
    );
    if (Platform.isWindows) {
      StartupGate.expectWindowShow();
    }
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      AppLog.log('window ready to show', mirrorToConsole: true);
      MemoryTrace.snapshot('main:window-ready');
      await windowManager.show();
      if (settingsService.isRegularWindowMaximized &&
          !settingsService.isSmallWindowMode) {
        await windowManager.maximize();
      }
      await windowManager.focus();
      StartupGate.markWindowShown();
    });
  }

  if (Platform.isWindows) {
    try {
      if (settingsService.windowsAutoRepairShortcut) {
        const MethodChannel(
          'vynody/single_instance',
        ).invokeMethod('registerShortcut');
      }
    } catch (e) {
      AppLog.log(
        'failed to trigger registerShortcut: $e',
        mirrorToConsole: true,
      );
    }
  }
  AppLog.log(
    'cleaning lyrics AI temporary transcode files',
    mirrorToConsole: true,
  );
  unawaited(cleanupLyricsAiTempArtifacts());
  // 优化内存占用：将默认 100MB / 1000 张的图片缓存限制调整为更合理的 40MB / 100 张
  PaintingBinding.instance.imageCache.maximumSizeBytes = 40 * 1024 * 1024;
  AppLog.log('calling runApp', mirrorToConsole: true);
  MemoryTrace.snapshot('main:runApp');
  runApp(
    ProviderScope(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settingsService),
      ],
      child: MyApp(args: args),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  final List<String> args;
  const MyApp({super.key, required this.args});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

bool isExplicitAppExit = false;

Future<void> performCleanExit({bool restartForUpdate = false}) async {
  if (isExplicitAppExit) {
    return;
  }
  isExplicitAppExit = true;
  if (usesWindowsUpdater) {
    final context = navigatorKey.currentContext;
    final container = context == null
        ? null
        : ProviderScope.containerOf(context, listen: false);
    if (container != null && container.read(windowsUpdateProvider.exists)) {
      final ready = await container
          .read(windowsUpdateProvider.notifier)
          .prepareExit(restart: restartForUpdate);
      if (!ready) {
        isExplicitAppExit = false;
        await windowManager.show();
        return;
      }
    } else if (restartForUpdate) {
      isExplicitAppExit = false;
      return;
    }
  }
  AppLog.log(
    'Explicit exit requested, closing database cleanly...',
    mirrorToConsole: true,
  );
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    // 退出前先移除托盘图标，避免 Windows 通知区在进程结束后残留图标。
    await DesktopTrayService.destroyActiveTray().timeout(
      const Duration(milliseconds: 500),
      onTimeout: () {
        AppLog.log(
          'Tray destroy timed out during exit, continuing.',
          mirrorToConsole: true,
        );
      },
    );
    try {
      await windowManager.hide();
    } catch (_) {}
  }
  try {
    final exitContext = navigatorKey.currentContext;
    if (exitContext != null && exitContext.mounted) {
      try {
        final container = ProviderScope.containerOf(exitContext, listen: false);
        await container
            .read(audioServiceProvider)
            .persistPlaybackSessionNow()
            .timeout(
              const Duration(milliseconds: 1000),
              onTimeout: () {
                AppLog.log(
                  'Playback session persist timed out during exit, continuing.',
                  mirrorToConsole: true,
                );
              },
            );
      } catch (e) {
        AppLog.log(
          'Error persisting playback session during exit: $e',
          mirrorToConsole: true,
        );
      }
    }
    await MetadataDatabase().close().timeout(
      const Duration(milliseconds: 300),
      onTimeout: () {
        AppLog.log(
          'Database close timed out during exit, forcing exit.',
          mirrorToConsole: true,
        );
      },
    );
    AppLog.log('Database closed cleanly.', mirrorToConsole: true);
  } catch (e, s) {
    AppLog.log(
      'Error closing database during exit: $e',
      mirrorToConsole: true,
      stackTrace: s,
    );
  }
  if (Platform.isWindows) {
    try {
      await windowManager.setPreventClose(false);
      await windowManager.close();
      // Fallback only if the Win32 message loop fails to terminate cleanly.
      Future<void>.delayed(const Duration(seconds: 2), () {
        exit(0);
      });
      return;
    } catch (e) {
      AppLog.log(
        'Clean window close failed during exit, falling back to exit(0): $e',
        mirrorToConsole: true,
      );
    }
  }
  exit(0);
}

class _MyAppState extends ConsumerState<MyApp>
    with WindowListener, WidgetsBindingObserver {
  bool _isMaximized = false;
  bool _isFullScreen = false;

  static const double _linuxWindowCornerRadius = 18.0;

  @override
  void initState() {
    super.initState();
    ref.read(audioServiceWiringProvider);
    ref.read(iapServiceProvider);
    if (usesWindowsUpdater) unawaited(_checkPreviousUpdate());
    WidgetsBinding.instance.addObserver(this);
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      windowManager.addListener(this);
      windowManager.setPreventClose(true);
      if (Platform.isLinux) {
        _syncWindowState();
      }
    }
  }

  Future<void> _checkPreviousUpdate() async {
    final failed = await ref.read(windowsUpdateServiceProvider).cleanUpPreviousJobs();
    if (!failed || !mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    final context = navigatorKey.currentContext;
    if (mounted && context != null && context.mounted) {
      final message = AppLocalizations.of(context)!.updateAttemptFailed;
      AppSnackBar.show(context, ref, SnackBar(content: Text(message)));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      windowManager.removeListener(this);
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      MetadataHelper.invalidatePermissionCache();
      if (Platform.isIOS || Platform.isMacOS) {
        // 刷新失败不撤持有者：原生只把作用域标为 stale，下一次真正用到时
        // （播放加载 / 探测存在性）会重新 startAccessing。这里记一条日志，
        // 便于真机定位「回前台后某些目录一时读不到」。
        unawaited(() async {
          final failed = await ScopedFileAccess.refreshActiveScopes();
          if (failed.isNotEmpty) {
            debugPrint(
              '[App] refreshActiveScopes failed for ${failed.length} scope(s): $failed',
            );
          }
        }());
      }
      final license = ref.read(proLicenseServiceProvider).state;
      if (!license.isPermanentlyUnlocked && !AppChannel.isGitHubRelease) {
        ref.read(iapServiceProvider).syncPurchasesSilently();
      }
    }
  }

  @override
  void onWindowClose() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final settings = ref.read(settingsServiceProvider);

      // If system tray is disabled, exit directly without prompt or hide
      if (!settings.enableSystemTray) {
        await performCleanExit();
        return;
      }

      var action = settings.closeWindowAction;
      if (action == CloseWindowAction.ask) {
        await windowManager.show();
        await windowManager.focus();

        final context = navigatorKey.currentContext;
        if (context != null && context.mounted) {
          final result = await showDialog<CloseWindowActionResult>(
            context: context,
            barrierDismissible: false,
            builder: (dialogCtx) => const CloseWindowActionDialog(),
          );

          if (result == null) {
            // User cancelled the dialog, do not hide or exit.
            return;
          }

          if (result.remember) {
            settings.closeWindowAction = result.action;
          }
          action = result.action;
        } else {
          await performCleanExit();
          return;
        }
      }

      if (action == CloseWindowAction.minimize) {
        await windowManager.hide();
        // hide() 不触发 onWindowMinimize，手动同步最小化状态，否则
        // FFT 采集、position tick 与 UI 通知节流都不会生效。
        if (mounted) {
          ref.read(isWindowMinimizedProvider.notifier).state = true;
        }
      } else if (action == CloseWindowAction.exit) {
        await performCleanExit();
      }
    }
  }

  @override
  Future<AppExitResponse> didRequestAppExit() async {
    AppLog.log(
      'AppExit request received, closing database cleanly...',
      mirrorToConsole: true,
    );
    await performCleanExit();
    return isExplicitAppExit ? AppExitResponse.exit : AppExitResponse.cancel;
  }

  Future<void> _syncWindowState() async {
    if (!mounted) return;
    final isMax = await windowManager.isMaximized();
    final isFull = await windowManager.isFullScreen();
    if (!mounted) return;
    setState(() {
      _isMaximized = isMax;
      _isFullScreen = isFull;
    });
  }

  @override
  void onWindowMaximize() {
    final settings = ref.read(settingsServiceProvider);
    if (!settings.isSmallWindowMode) {
      settings.isRegularWindowMaximized = true;
    }
    _syncWindowState();
  }

  @override
  void onWindowUnmaximize() {
    final settings = ref.read(settingsServiceProvider);
    if (!settings.isSmallWindowMode) {
      settings.isRegularWindowMaximized = false;
    }
    _syncWindowState();
  }

  @override
  void onWindowEnterFullScreen() {
    _syncWindowState();
  }

  @override
  void onWindowLeaveFullScreen() {
    _syncWindowState();
  }

  @override
  void onWindowRestore() {
    _syncWindowState();
  }

  ThemeData _buildTheme(Brightness brightness, Color primaryColor) {
    final isDark = brightness == Brightness.dark;
    final isPrimaryDark =
        ThemeData.estimateBrightnessForColor(primaryColor) == Brightness.dark;
    final onPrimary = isPrimaryDark ? Colors.white : Colors.black;

    // 中性色由 AppSurfacePalette 钉死（亮色纯白 / 暗色 #0C0C0C），
    // 主题色只参与 primary。详见该类的文档注释。
    final palette = AppSurfacePalette.of(brightness);
    final colorScheme = palette
        .applyTo(
          ColorScheme.fromSeed(
            seedColor: primaryColor,
            brightness: brightness,
          ),
        )
        .copyWith(primary: primaryColor, onPrimary: onPrimary);
    // 暗色 SnackBar 取容器层级里偏亮的一档，保证浮在 #0C0C0C 底色之上仍有层级感。
    final snackBarBackground = isDark
        ? colorScheme.surfaceContainerHigh
        : Colors.white;
    final snackBarForeground = isDark ? Colors.white : Colors.black;

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.surface,
      useMaterial3: true,
      splashFactory: NoSplash.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          // Android 使用与 iOS/macOS 统一的平移滑入转场（CupertinoPageTransitionsBuilder）。
          // 避免 Zoom 转场的快照机制（allowSnapshotting）在首帧图片异步解码尚未就绪时
          // 截取空白画面、导致转场期间留白且结束后闪现的问题；同时带来自然的边缘右滑返回手势。
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(
            allowSnapshotting: false,
          ),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(
            allowSnapshotting: false,
          ),
        },
      ),
      fontFamily: (!kIsWeb && Platform.isWindows) ? 'Segoe UI' : null,
      fontFamilyFallback: (!kIsWeb && (Platform.isMacOS || Platform.isIOS))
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
            ],
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: snackBarBackground,
        contentTextStyle: TextStyle(
          color: snackBarForeground,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: snackBarForeground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
      listTileTheme: const ListTileThemeData(
        enableFeedback: false,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          enableFeedback: false,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        enableFeedback: false,
        color: isDark ? null : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 6,
        surfaceTintColor: Colors.transparent,
      ),

      // 将焦点颜色设为透明
      // focusColor: Colors.transparent,
      // 将悬停颜色设为透明
      // hoverColor: Colors.transparent,
      // 顺便可以处理掉点击时的水波纹按下颜色
      // highlightColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = ref.watch(
      settingsServiceProvider.select((s) => s.themeColor),
    );
    final effectiveLocale = ref.watch(
      settingsServiceProvider.select((s) => s.effectiveLocale),
    );
    final themeMode = ref.watch(
      settingsServiceProvider.select((s) => s.themeMode),
    );
    ref.watch(
      settingsServiceProvider.select((s) => s.iconStyle),
    );
    final scale = ref.watch(
      settingsServiceProvider.select((s) => s.uiScale),
    );
    Widget app = MaterialApp(
        title: 'Vynody',
        navigatorObservers: [DockResetNavigatorObserver()],
        locale: effectiveLocale,
        theme: _buildTheme(Brightness.light, themeColor),
        darkTheme: _buildTheme(Brightness.dark, themeColor),
        themeMode: themeMode,
        builder: (context, child) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;
          final size = MediaQuery.sizeOf(context);
          final padding = MediaQuery.paddingOf(context);
          final isLandscape =
              MediaQuery.orientationOf(context) == Orientation.landscape ||
              size.width > size.height;
          final toastPosition = isLandscape
              ? const ToastPosition(align: Alignment.topRight, offset: 24.0)
              : ToastPosition(
                  align: Alignment.topCenter,
                  offset: (padding.top + 16.0).clamp(44.0, 80.0),
                );

          Widget content = child ?? const SizedBox.shrink();

          if (scale != 1.0) {
            final mediaQuery = MediaQuery.of(context);
            final scaledSize = mediaQuery.size / scale;
            content = MediaQuery(
              data: mediaQuery.copyWith(
                size: scaledSize,
                devicePixelRatio: mediaQuery.devicePixelRatio * scale,
                padding: mediaQuery.padding / scale,
                viewInsets: mediaQuery.viewInsets / scale,
                viewPadding: mediaQuery.viewPadding / scale,
              ),
              child: SizedBox(
                width: mediaQuery.size.width,
                height: mediaQuery.size.height,
                child: FittedBox(
                  fit: BoxFit.contain,
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: scaledSize.width,
                    height: scaledSize.height,
                    child: content,
                  ),
                ),
              ),
            );
          }

          final appContent = AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isDark
                  ? Brightness.light
                  : Brightness.dark,
              statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
              systemNavigationBarColor: Colors.transparent,
              systemNavigationBarIconBrightness: isDark
                  ? Brightness.light
                  : Brightness.dark,
              systemNavigationBarDividerColor: Colors.transparent,
            ),
            child: ColoredBox(
              color: theme.colorScheme.surface,
              child: AppOrientationWatcher(
                child: AppGlobalShortcuts(
                  child: Stack(
                    children: [
                      content,
                      const Positioned(
                        top: 100,
                        left: 0,
                        right: 0,
                        child: _GlobalVolumeHudOverlay(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

          return HeroMode(
            enabled: false,
            child: OKToast(
            backgroundColor: const Color(0xEB1C1D22),
            radius: 18.0,
            textPadding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 11.0,
            ),
            textStyle: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFFF2F2F5),
              height: 1.3,
              letterSpacing: 0.15,
            ),
            position: toastPosition,
            duration: const Duration(milliseconds: 2200),
            animationDuration: const Duration(milliseconds: 220),
            animationCurve: Curves.easeOutCubic,
            dismissOtherOnShow: true,
            movingOnWindowChange: true,
            animationBuilder: (context, child, controller, percent) {
              final curved = CurvedAnimation(
                parent: controller,
                curve: Curves.easeOutCubic,
                reverseCurve: Curves.easeInCubic,
              );
              final slideOffset = isLandscape
                  ? const Offset(0.06, -0.04)
                  : const Offset(0.0, -0.08);

              return FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: slideOffset,
                    end: Offset.zero,
                  ).animate(curved),
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
                    child: child,
                  ),
                ),
              );
            },
            child: appContent,
          ),
        );
        },
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        onGenerateInitialRoutes: (initialRoute) {
          final settings = ref.read(settingsServiceProvider);
          final needOnboarding = !settings.hasShownOnboarding;
          final isStressTest = widget.args.any(
            (arg) => arg == '--stress-test' || arg == '--audio-stress-test',
          );
          final initialIndex =
              (needOnboarding || isStressTest) ? kMainTabFolders : kMainTabPlayback;
          return [
            buildMainLayoutRoute(args: widget.args, initialIndex: initialIndex),
          ];
        },
        onGenerateRoute: (settings) {
          final name = settings.name;
          if (name != null && name.startsWith('main-tab-')) {
            final index = int.tryParse(name.replaceFirst('main-tab-', '')) ?? 0;
            return buildMainLayoutRoute(args: widget.args, initialIndex: index);
          }
          return buildMainLayoutRoute(args: widget.args, initialIndex: 0);
        },
        navigatorKey: navigatorKey,
        onNavigationNotification: (notification) {
          if (Platform.isAndroid) {
            SystemNavigator.setFrameworkHandlesBack(true);
            return true;
          }
          SystemNavigator.setFrameworkHandlesBack(notification.canHandlePop);
          return true;
        },
      );

    if (Platform.isLinux) {
      final double radius = (_isMaximized || _isFullScreen)
          ? 0.0
          : _linuxWindowCornerRadius;
      app = ClipRRect(borderRadius: BorderRadius.circular(radius), child: app);
    }

    return app;
  }
}

class _GlobalVolumeHudOverlay extends ConsumerWidget {
  const _GlobalVolumeHudOverlay();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showVolumeHud = ref.watch(
      mainLayoutUiControllerProvider.select((s) => s.showVolumeHud),
    );
    if (!showVolumeHud) {
      return const SizedBox.shrink();
    }
    return VolumeHUD(
      volume: ref.watch(audioVolumeProvider),
      isMuted: ref.watch(audioIsMutedProvider),
    );
  }
}
