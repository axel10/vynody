import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/pages/settings/sections/windows_update_panel.dart';
import 'package:vynody/player/update/app_update_provider.dart';
import 'package:vynody/player/update/app_update_service.dart';
import 'package:vynody/player/update/windows_release.dart';
import 'package:vynody/player/update/windows_update_controller.dart';
import 'package:vynody/player/update/windows_update_service.dart';

class _Updates extends AppUpdateNotifier {
  static const version = '3.13.0-beta.1';
  static const url = 'https://github.com/axel10/vynody/releases/tag/$version';

  @override
  AppUpdateState build() => AppUpdateState(
    availableUpdate: AppUpdateInfo(
      version: version,
      releaseUrl: url,
      isPrerelease: true,
      windows: parseWindowsRelease(
        {
          'releaseNotes': {'en': 'Fix playback'},
          'assets': {
            'portable': {'size': 9, 'sha256': 'a' * 64},
          },
        },
        version,
        url,
      ),
    ),
  );

  void clear() => state = const AppUpdateState();
}

class _Service implements WindowsUpdateService {
  int downloads = 0;
  bool fail = false;
  bool manual = false;
  bool? restart;
  CancelToken? token;
  Completer<void>? pause;

  @override
  Future<bool> cleanUpPreviousJobs() async => false;

  @override
  Future<WindowsInstallKind?> detectInstallKind() async =>
      manual ? WindowsInstallKind.setup : WindowsInstallKind.portable;

  @override
  Future<Directory> download(
    WindowsUpdateAsset asset,
    CancelToken cancel,
    void Function(double) progress,
  ) async {
    downloads++;
    token = cancel;
    progress(0.6);
    await pause?.future;
    if (fail) throw const FormatException();
    return Directory('unused');
  }

  @override
  Future<void> handOff(
    Directory job,
    WindowsUpdateAsset asset, {
    required bool restart,
  }) async {
    if (fail) throw StateError('test failure');
    this.restart = restart;
  }
}

void main() {
  late _Service service;
  late _Updates updates;
  late ProviderContainer container;
  late WindowsUpdateController controller;

  setUp(() {
    service = _Service();
    updates = _Updates();
    container = ProviderContainer.test(
      overrides: [
        appUpdateProvider.overrideWith(() => updates),
        windowsUpdateServiceProvider.overrideWithValue(service),
      ],
    );
    controller = container.read(windowsUpdateProvider.notifier);
  });

  UpdatePhase? phase() =>
      container.read(windowsUpdateProvider).asData?.value?.phase;

  test(
    'one download, no installation before consent, explicit restart only once',
    () async {
      await container.read(windowsUpdateProvider.future);
      expect(service.downloads, 0);
      await Future.wait([controller.download(), controller.download()]);
      expect(service.downloads, 1);
      expect(phase(), UpdatePhase.ready);
      expect(service.restart, isNull);
      expect(await controller.prepareExit(restart: true), isTrue);
      expect(service.restart, isTrue);
      expect(await controller.prepareExit(restart: true), isFalse);
    },
  );

  test('on-exit install waits for a real quit and does not relaunch', () async {
    await container.read(windowsUpdateProvider.future);
    await controller.download();
    controller.schedule();
    expect(phase(), UpdatePhase.scheduled);
    expect(service.restart, isNull);
    expect(await controller.prepareExit(restart: false), isTrue);
    expect(service.restart, isFalse);
  });

  test('no automatic installation on plain quit or after cancelling', () async {
    await container.read(windowsUpdateProvider.future);
    await controller.download();
    controller.schedule();
    controller.cancel();
    expect(phase(), UpdatePhase.idle);
    expect(await controller.prepareExit(restart: false), isTrue);
    expect(service.restart, isNull);
  });

  test(
    'quitting with a completed but unconfirmed download never installs',
    () async {
      await container.read(windowsUpdateProvider.future);
      await controller.download();
      expect(await controller.prepareExit(restart: false), isTrue);
      expect(service.restart, isNull);
    },
  );

  test(
    'no automatic installation if the selected release disappears',
    () async {
      await container.read(windowsUpdateProvider.future);
      await controller.download();
      controller.schedule();
      updates.clear();
      final current = container.read(windowsUpdateProvider.notifier);
      expect(await current.prepareExit(restart: false), isTrue);
      expect(service.restart, isNull);
    },
  );

  test('a setup installation never falls back to the portable ZIP', () async {
    service.manual = true;
    container.invalidate(windowsUpdateProvider);
    await container.read(windowsUpdateProvider.future);
    final current = container.read(windowsUpdateProvider.notifier);
    await current.download();
    expect(service.downloads, 0);
    expect(await current.prepareExit(restart: true), isFalse);
    expect(service.restart, isNull);
  });

  test(
    'ignoring the release or leaving beta invalidates a pending transfer',
    () async {
      await container.read(windowsUpdateProvider.future);
      service.pause = Completer();
      final download = controller.download();
      expect(phase(), UpdatePhase.downloading);
      updates.clear();
      await container.read(windowsUpdateProvider.future);
      expect(service.token!.isCancelled, isTrue);
      service.pause!.complete();
      await download;
      expect(phase(), isNull);
      expect(await controller.prepareExit(restart: true), isFalse);
      expect(service.restart, isNull);
    },
  );

  test(
    'download and helper errors are retryable and never exit for a failed restart',
    () async {
      await container.read(windowsUpdateProvider.future);
      service.fail = true;
      await controller.download();
      expect(phase(), UpdatePhase.failed);
      service.fail = false;
      await controller.download();
      expect(phase(), UpdatePhase.ready);
      service.fail = true;
      expect(await controller.prepareExit(restart: true), isFalse);
      expect(phase(), UpdatePhase.failed);
      expect(service.restart, isNull);
    },
  );

  testWidgets(
    'download survives navigation and offers both install choices and manual fallback',
    (tester) async {
      var manual = false;
      var restart = false;
      Widget panel() => UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              width: 310,
              child: WindowsUpdatePanel(
                onRestart: () => restart = true,
                onOpenRelease: () => manual = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(panel());
      await tester.pumpAndSettle();
      expect(find.text('Fix playback'), findsOneWidget);
      service.pause = Completer();
      await tester.tap(find.text('Update now'));
      await tester.pump();
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        0.6,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      service.pause!.complete();
      await tester.pump();
      await tester.pumpWidget(panel());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update on exit'));
      await tester.pumpAndSettle();
      expect(phase(), UpdatePhase.scheduled);
      await tester.tap(find.text('Restart and update now'));
      expect(restart, isTrue);
      await tester.tap(find.text('Open Release'));
      expect(manual, isTrue);
    },
  );
}
