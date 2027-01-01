import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/pages/main_layout_riverpod.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/app_orientation_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AppOrientationManager.currentMode = null;
    AppOrientationManager.resetSystemUiStateForTest();
    AppOrientationManager.isMobileOverride = true;
    AppOrientationManager.isWindowedOverride = null;
  });

  tearDown(() {
    AppOrientationManager.currentMode = null;
    AppOrientationManager.resetSystemUiStateForTest();
    AppOrientationManager.isMobileOverride = null;
    AppOrientationManager.isWindowedOverride = null;
  });

  group('AppOrientationManager.syncWithMetrics', () {
    test('On tablet / desktop mode (shortestSide >= 600), mode is unrestricted', () {
      AppOrientationManager.syncWithMetrics(
        shortestSide: 600.0,
        isCoverFlowActive: false,
      );
      expect(AppOrientationManager.currentMode, AppOrientationMode.unrestricted);

      // Even if Cover Flow is active, tablets stay unrestricted
      AppOrientationManager.syncWithMetrics(
        shortestSide: 800.0,
        isCoverFlowActive: true,
      );
      expect(AppOrientationManager.currentMode, AppOrientationMode.unrestricted);
    });

    test('On mobile phone (shortestSide < 600), portrait locked by default', () {
      AppOrientationManager.syncWithMetrics(
        shortestSide: 390.0,
        isCoverFlowActive: false,
      );
      expect(AppOrientationManager.currentMode, AppOrientationMode.portraitOnly);
    });

    test('On mobile phone, switching to Cover Flow locks to landscape', () {
      AppOrientationManager.syncWithMetrics(
        shortestSide: 390.0,
        isCoverFlowActive: false,
      );
      expect(AppOrientationManager.currentMode, AppOrientationMode.portraitOnly);

      AppOrientationManager.syncWithMetrics(
        shortestSide: 390.0,
        isCoverFlowActive: true,
      );
      expect(AppOrientationManager.currentMode, AppOrientationMode.landscapeOnly);
    });

    test('On mobile phone, exiting Cover Flow restores portrait', () {
      AppOrientationManager.syncWithMetrics(
        shortestSide: 412.0,
        isCoverFlowActive: true,
      );
      expect(AppOrientationManager.currentMode, AppOrientationMode.landscapeOnly);

      AppOrientationManager.syncWithMetrics(
        shortestSide: 412.0,
        isCoverFlowActive: false,
      );
      expect(AppOrientationManager.currentMode, AppOrientationMode.portraitOnly);
    });

    test('On mobile phone, opening playback unlocks rotation and closing restores portrait', () {
      AppOrientationManager.syncWithMetrics(
        shortestSide: 390.0,
        isCoverFlowActive: false,
        isPlaybackOpen: true,
      );
      expect(AppOrientationManager.currentMode, AppOrientationMode.unrestricted);

      AppOrientationManager.syncWithMetrics(
        shortestSide: 390.0,
        isCoverFlowActive: false,
        isPlaybackOpen: false,
      );
      expect(AppOrientationManager.currentMode, AppOrientationMode.portraitOnly);
    });

    test('On mobile phone, Cover Flow landscapeOnly takes precedence over playback unrestricted', () {
      AppOrientationManager.syncWithMetrics(
        shortestSide: 390.0,
        isCoverFlowActive: true,
        isPlaybackOpen: true,
      );
      expect(AppOrientationManager.currentMode, AppOrientationMode.landscapeOnly);
    });
  });

  group('PlaybackStatusBarModeX', () {
    test('storageValue and fromStorageValue round-trip and fallback', () {
      expect(PlaybackStatusBarMode.landscapeOnly.storageValue, 'landscape_only');
      expect(PlaybackStatusBarMode.alwaysHide.storageValue, 'always_hide');
      expect(PlaybackStatusBarMode.alwaysShow.storageValue, 'always_show');

      expect(
        PlaybackStatusBarModeX.fromStorageValue('landscape_only'),
        PlaybackStatusBarMode.landscapeOnly,
      );
      expect(
        PlaybackStatusBarModeX.fromStorageValue('always_hide'),
        PlaybackStatusBarMode.alwaysHide,
      );
      expect(
        PlaybackStatusBarModeX.fromStorageValue('always_show'),
        PlaybackStatusBarMode.alwaysShow,
      );
      expect(
        PlaybackStatusBarModeX.fromStorageValue(null),
        PlaybackStatusBarMode.landscapeOnly,
      );
      expect(
        PlaybackStatusBarModeX.fromStorageValue('unknown'),
        PlaybackStatusBarMode.landscapeOnly,
      );
    });
  });

  group('AppOrientationManager.syncSystemUiMode', () {
    late List<MethodCall> systemUiCalls;

    setUp(() {
      systemUiCalls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemChrome.setEnabledSystemUIMode' ||
            call.method == 'SystemChrome.setEnabledSystemUIOverlays') {
          systemUiCalls.add(call);
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });
    });

    test('default portrait playback sets edgeToEdge without redundant platform call', () {
      AppOrientationManager.syncSystemUiMode(
        isLandscape: false,
        isPlaybackOpen: true,
      );
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
      expect(systemUiCalls, isEmpty);
    });

    test('mobile landscape playback enters immersiveSticky and exits to edgeToEdge', () {
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
      );
      expect(
        AppOrientationManager.currentSystemUiMode,
        SystemUiMode.immersiveSticky,
      );
      expect(systemUiCalls, hasLength(1));
      expect(systemUiCalls.last.arguments, SystemUiMode.immersiveSticky.toString());

      // Duplicate call does not resend
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
      );
      expect(systemUiCalls, hasLength(1));

      // Closing playback restores edgeToEdge
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: false,
      );
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
      expect(systemUiCalls, hasLength(2));
      expect(systemUiCalls.last.arguments, SystemUiMode.edgeToEdge.toString());

      // Rotating back to portrait restores edgeToEdge
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
      );
      expect(systemUiCalls, hasLength(3));
      AppOrientationManager.syncSystemUiMode(
        isLandscape: false,
        isPlaybackOpen: true,
      );
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
      expect(systemUiCalls, hasLength(4));
      expect(systemUiCalls.last.arguments, SystemUiMode.edgeToEdge.toString());
    });

    test('windowed landscape playback does not enter immersive and restores edgeToEdge', () {
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
        isWindowed: true,
      );
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
      expect(systemUiCalls, isEmpty);

      // Enter fullscreen landscape playback first
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
        isWindowed: false,
      );
      expect(
        AppOrientationManager.currentSystemUiMode,
        SystemUiMode.immersiveSticky,
      );
      expect(systemUiCalls, hasLength(1));

      // Switch to windowed/split-screen mode restores edgeToEdge
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
        isWindowed: true,
      );
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
      expect(systemUiCalls, hasLength(2));
      expect(systemUiCalls.last.arguments, SystemUiMode.edgeToEdge.toString());
    });

    test('non-mobile platform does nothing', () {
      AppOrientationManager.isMobileOverride = false;
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
      );
      expect(AppOrientationManager.currentSystemUiMode, isNull);
      expect(systemUiCalls, isEmpty);

      AppOrientationManager.reapplySystemUiModeIfImmersive();
      expect(systemUiCalls, isEmpty);
    });

    test('reapplySystemUiModeIfImmersive only resends when immersiveSticky', () {
      AppOrientationManager.syncSystemUiMode(
        isLandscape: false,
        isPlaybackOpen: false,
      );
      AppOrientationManager.reapplySystemUiModeIfImmersive();
      expect(systemUiCalls, isEmpty);

      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
      );
      expect(systemUiCalls, hasLength(1));

      AppOrientationManager.reapplySystemUiModeIfImmersive();
      expect(systemUiCalls, hasLength(2));
      expect(systemUiCalls.last.arguments, SystemUiMode.immersiveSticky.toString());
    });

    test('alwaysHide in portrait hides only top status bar via manual bottom overlay', () {
      AppOrientationManager.syncSystemUiMode(
        isLandscape: false,
        isPlaybackOpen: true,
        statusBarMode: PlaybackStatusBarMode.alwaysHide,
      );
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.manual);
      expect(AppOrientationManager.isStatusBarHidden, isTrue);
      expect(AppOrientationManager.isImmersiveSticky, isFalse);
      expect(systemUiCalls, hasLength(1));
      expect(systemUiCalls.last.method, 'SystemChrome.setEnabledSystemUIOverlays');
      expect(
        systemUiCalls.last.arguments,
        <String>[SystemUiOverlay.bottom.toString()],
      );

      // Reapply re-sends manual bottom overlay
      AppOrientationManager.reapplySystemUiModeIfImmersive();
      expect(systemUiCalls, hasLength(2));
      expect(systemUiCalls.last.method, 'SystemChrome.setEnabledSystemUIOverlays');
      expect(
        systemUiCalls.last.arguments,
        <String>[SystemUiOverlay.bottom.toString()],
      );

      // Closing playback restores edgeToEdge
      AppOrientationManager.syncSystemUiMode(
        isLandscape: false,
        isPlaybackOpen: false,
        statusBarMode: PlaybackStatusBarMode.alwaysHide,
      );
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
      expect(AppOrientationManager.isStatusBarHidden, isFalse);
      expect(systemUiCalls, hasLength(3));
      expect(systemUiCalls.last.method, 'SystemChrome.setEnabledSystemUIMode');
      expect(systemUiCalls.last.arguments, SystemUiMode.edgeToEdge.toString());
    });

    test('alwaysHide in landscape keeps immersiveSticky', () {
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
        statusBarMode: PlaybackStatusBarMode.alwaysHide,
      );
      expect(
        AppOrientationManager.currentSystemUiMode,
        SystemUiMode.immersiveSticky,
      );
      expect(AppOrientationManager.isStatusBarHidden, isTrue);
      expect(AppOrientationManager.isImmersiveSticky, isTrue);
      expect(systemUiCalls, hasLength(1));
      expect(systemUiCalls.last.arguments, SystemUiMode.immersiveSticky.toString());
    });

    test('alwaysHide in windowed portrait stays edgeToEdge', () {
      AppOrientationManager.syncSystemUiMode(
        isLandscape: false,
        isPlaybackOpen: true,
        isWindowed: true,
        statusBarMode: PlaybackStatusBarMode.alwaysHide,
      );
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
      expect(AppOrientationManager.isStatusBarHidden, isFalse);
      expect(systemUiCalls, isEmpty);
    });

    test('alwaysShow keeps edgeToEdge even in fullscreen landscape playback', () {
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
        statusBarMode: PlaybackStatusBarMode.alwaysShow,
      );
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
      expect(AppOrientationManager.isStatusBarHidden, isFalse);
      expect(systemUiCalls, isEmpty);

      // Switching from immersiveSticky to alwaysShow restores edgeToEdge
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
        statusBarMode: PlaybackStatusBarMode.landscapeOnly,
      );
      expect(
        AppOrientationManager.currentSystemUiMode,
        SystemUiMode.immersiveSticky,
      );
      AppOrientationManager.syncSystemUiMode(
        isLandscape: true,
        isPlaybackOpen: true,
        statusBarMode: PlaybackStatusBarMode.alwaysShow,
      );
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
      expect(systemUiCalls, hasLength(2));
      expect(systemUiCalls.last.arguments, SystemUiMode.edgeToEdge.toString());
    });
  });

  group('AppOrientationWatcher Widget', () {
    testWidgets('syncs orientation mode on build and metric change', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: AppOrientationWatcher(
              child: SizedBox(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(AppOrientationManager.currentMode, AppOrientationMode.portraitOnly);

      // Change to tablet size
      tester.view.physicalSize = const Size(800, 1200);
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: AppOrientationWatcher(
              child: SizedBox(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(AppOrientationManager.currentMode, AppOrientationMode.unrestricted);
    });

    testWidgets('unlocks rotation when playback drawer opens and restores portrait when closed', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: AppOrientationWatcher(
              child: SizedBox(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(AppOrientationManager.currentMode, AppOrientationMode.portraitOnly);

      container.read(isPlaybackDrawerOpenProvider.notifier).setOpen(true);
      await tester.pumpAndSettle();

      expect(AppOrientationManager.currentMode, AppOrientationMode.unrestricted);

      container.read(isPlaybackDrawerOpenProvider.notifier).setOpen(false);
      await tester.pumpAndSettle();

      expect(AppOrientationManager.currentMode, AppOrientationMode.portraitOnly);
    });

    testWidgets('curtain widget renders with proper colors for dark and light theme', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Dark theme test
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData.dark(),
            home: const AppOrientationWatcher(
              child: SizedBox(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      container.read(appOrientationCurtainProvider.notifier).fadeIn(color: const Color(0xFF000000));
      await tester.pump();

      expect(container.read(appOrientationCurtainProvider).opacity, 1.0);
      expect(container.read(appOrientationCurtainProvider).color, const Color(0xFF000000));

      container.read(appOrientationCurtainProvider.notifier).fadeOut();
      await tester.pump();
      expect(container.read(appOrientationCurtainProvider).opacity, 0.0);

      // Light theme test
      container.read(appOrientationCurtainProvider.notifier).fadeIn(color: const Color(0xFFFFFFFF));
      await tester.pump();
      expect(container.read(appOrientationCurtainProvider).opacity, 1.0);
      expect(container.read(appOrientationCurtainProvider).color, const Color(0xFFFFFFFF));
    });

    testWidgets('enters immersiveSticky in landscape playback and restores edgeToEdge on close or portrait', (tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: AppOrientationWatcher(
              child: SizedBox(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);

      container.read(isPlaybackDrawerOpenProvider.notifier).setOpen(true);
      await tester.pumpAndSettle();
      expect(
        AppOrientationManager.currentSystemUiMode,
        SystemUiMode.immersiveSticky,
      );

      // Closing playback restores edgeToEdge
      container.read(isPlaybackDrawerOpenProvider.notifier).setOpen(false);
      await tester.pumpAndSettle();
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);

      // Reopen playback in landscape then rotate to portrait
      container.read(isPlaybackDrawerOpenProvider.notifier).setOpen(true);
      await tester.pumpAndSettle();
      expect(
        AppOrientationManager.currentSystemUiMode,
        SystemUiMode.immersiveSticky,
      );

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: AppOrientationWatcher(
              child: SizedBox(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
    });

    testWidgets('keeps edgeToEdge in windowed landscape playback', (tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      AppOrientationManager.isWindowedOverride = true;

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: AppOrientationWatcher(
              child: SizedBox(),
            ),
          ),
        ),
      );
      container.read(isPlaybackDrawerOpenProvider.notifier).setOpen(true);
      await tester.pumpAndSettle();

      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
    });

    testWidgets('hides top status bar in portrait playback when mode is alwaysHide', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          playbackStatusBarModeProvider.overrideWithValue(
            PlaybackStatusBarMode.alwaysHide,
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: AppOrientationWatcher(
              child: SizedBox(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);

      container.read(isPlaybackDrawerOpenProvider.notifier).setOpen(true);
      await tester.pumpAndSettle();
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.manual);
      expect(AppOrientationManager.isStatusBarHidden, isTrue);

      container.read(isPlaybackDrawerOpenProvider.notifier).setOpen(false);
      await tester.pumpAndSettle();
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
    });

    testWidgets('keeps edgeToEdge in landscape playback when mode is alwaysShow', (tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          playbackStatusBarModeProvider.overrideWithValue(
            PlaybackStatusBarMode.alwaysShow,
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: AppOrientationWatcher(
              child: SizedBox(),
            ),
          ),
        ),
      );
      container.read(isPlaybackDrawerOpenProvider.notifier).setOpen(true);
      await tester.pumpAndSettle();
      expect(AppOrientationManager.currentSystemUiMode, SystemUiMode.edgeToEdge);
      expect(AppOrientationManager.isStatusBarHidden, isFalse);
    });
  });
}
