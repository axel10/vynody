import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/update/app_update_provider.dart';
import 'package:vynody/player/update/windows_release.dart';
import 'package:vynody/player/update/windows_update_service.dart';
import 'package:vynody/utils/app_log.dart';
import 'package:vynody/utils/network_client.dart';

bool get usesWindowsUpdater =>
    Platform.isWindows && kReleaseMode && AppChannel.isGitHubRelease;

final windowsUpdateServiceProvider = Provider((ref) => WindowsUpdateService());

enum UpdatePhase { idle, downloading, ready, scheduled, starting, failed }

class WindowsUpdateState {
  const WindowsUpdateState(
    this.asset, [
    this.phase = UpdatePhase.idle,
    this.progress = 0,
  ]);

  final WindowsUpdateAsset? asset;
  final UpdatePhase phase;
  final double progress;
}

// Deliberately outlive the About page, but never carry an installation choice
// over to another release or a new player session.
final windowsUpdateProvider =
    AsyncNotifierProvider<WindowsUpdateController, WindowsUpdateState?>(
      WindowsUpdateController.new,
      retry: (_, _) => null,
    );

class WindowsUpdateController extends AsyncNotifier<WindowsUpdateState?> {
  CancelToken? _transfer;
  Directory? _job;

  @override
  Future<WindowsUpdateState?> build() async {
    final update = ref.watch(
      appUpdateProvider.select((s) => s.availableUpdate),
    );
    if (update == null) return null;
    ref.onDispose(_discard);
    final release = update.windows;
    if (release?.portable == null && release?.setup == null) {
      return const WindowsUpdateState(null);
    }
    final kind = await ref
        .watch(windowsUpdateServiceProvider)
        .detectInstallKind();
    return WindowsUpdateState(switch (kind) {
      WindowsInstallKind.portable => release?.portable,
      WindowsInstallKind.setup => release?.setup,
      null => null,
    });
  }

  void _discard() {
    _transfer?.cancel();
    _transfer = null;
    final job = _job;
    _job = null;
    if (job != null) unawaited(WindowsUpdateService.discard(job));
  }

  Future<void> download() async {
    final current = state.asData?.value;
    if (current == null ||
        (current.phase != UpdatePhase.idle &&
            current.phase != UpdatePhase.failed)) {
      return;
    }
    final asset = current.asset;
    if (asset == null) return;
    final token = _transfer = CancelToken();
    state = AsyncData(WindowsUpdateState(asset, UpdatePhase.downloading));
    try {
      var percent = 0;
      final job = await ref.read(windowsUpdateServiceProvider).download(
        asset,
        token,
        (value) {
          final next = (value * 100).floor();
          if (token.isCancelled || next == percent) return;
          percent = next;
          state = AsyncData(
            WindowsUpdateState(asset, UpdatePhase.downloading, value),
          );
        },
      );
      if (token.isCancelled) {
        await WindowsUpdateService.discard(job);
        return;
      }
      _job = job;
      state = AsyncData(WindowsUpdateState(asset, UpdatePhase.ready));
    } catch (error) {
      if (token.isCancelled) return;
      AppLog.log('[update] Download failed: $error');
      state = AsyncData(WindowsUpdateState(asset, UpdatePhase.failed));
    } finally {
      if (identical(token, _transfer)) _transfer = null;
    }
  }

  void cancel() {
    final current = state.asData?.value;
    if (current == null || current.phase == UpdatePhase.starting) return;
    _discard();
    state = AsyncData(WindowsUpdateState(current.asset));
  }

  void schedule() {
    final current = state.asData?.value;
    if (current?.phase != UpdatePhase.ready) return;
    state = AsyncData(
      WindowsUpdateState(current!.asset, UpdatePhase.scheduled),
    );
  }

  /// Called only on an explicit restart or a real exit, never on tray hide.
  /// A normal exit without a scheduled installation discards the download.
  Future<bool> prepareExit({required bool restart}) async {
    final current = state.asData?.value;
    final job = _job;
    final scheduled = current?.phase == UpdatePhase.scheduled;
    if (current?.phase == UpdatePhase.starting) return false;
    if (current == null ||
        job == null ||
        !(scheduled || (restart && current.phase == UpdatePhase.ready))) {
      if (!restart) _discard();
      return !restart;
    }
    _job = null;
    state = AsyncData(WindowsUpdateState(current.asset, UpdatePhase.starting));
    try {
      await ref
          .read(windowsUpdateServiceProvider)
          .handOff(job, current.asset!, restart: restart);
      return true;
    } catch (error) {
      AppLog.log('[update] Could not start updater: $error');
      await WindowsUpdateService.discard(job);
      if (ref.mounted) {
        state = AsyncData(
          WindowsUpdateState(current.asset, UpdatePhase.failed),
        );
      }
      return false;
    }
  }
}
