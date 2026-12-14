import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/update/app_update_service.dart';

class AppUpdateState {
  const AppUpdateState({
    this.isChecking = false,
    this.availableUpdate,
    this.autoCheckEnabled = true,
  });

  final bool isChecking;
  final AppUpdateInfo? availableUpdate;
  final bool autoCheckEnabled;

  AppUpdateState copyWith({
    bool? isChecking,
    AppUpdateInfo? availableUpdate,
    bool clearAvailableUpdate = false,
    bool? autoCheckEnabled,
  }) {
    return AppUpdateState(
      isChecking: isChecking ?? this.isChecking,
      availableUpdate: clearAvailableUpdate
          ? null
          : (availableUpdate ?? this.availableUpdate),
      autoCheckEnabled: autoCheckEnabled ?? this.autoCheckEnabled,
    );
  }
}

final appUpdateServiceProvider = Provider<AppUpdateService>((ref) {
  final prefs = ref.watch(settingsServiceProvider).prefs;
  return AppUpdateService(prefs: prefs);
});

class AppUpdateNotifier extends Notifier<AppUpdateState> {
  bool _startupCheckStarted = false;

  @override
  AppUpdateState build() {
    final service = ref.watch(appUpdateServiceProvider);
    return AppUpdateState(autoCheckEnabled: service.isAutoCheckEnabled);
  }

  /// Triggers the automatic startup check at most once per app session.
  Future<AppUpdateCheckResult> checkOnStartup() async {
    if (_startupCheckStarted) {
      return const AppUpdateCheckResult(
        status: AppUpdateCheckStatus.idle,
        skipped: true,
      );
    }
    _startupCheckStarted = true;

    final service = ref.read(appUpdateServiceProvider);
    final result = await service.checkForUpdates(manual: false);
    if (!ref.mounted) return result;

    if (result.status == AppUpdateCheckStatus.available &&
        result.update != null) {
      state = state.copyWith(availableUpdate: result.update);
    }
    return result;
  }

  /// Manually checks for updates, bypassing cooldowns and ignored versions.
  Future<AppUpdateCheckResult> checkManually() async {
    if (state.isChecking) {
      return const AppUpdateCheckResult(
        status: AppUpdateCheckStatus.checking,
        skipped: true,
      );
    }

    state = state.copyWith(isChecking: true);
    try {
      final service = ref.read(appUpdateServiceProvider);
      final result = await service.checkForUpdates(manual: true);
      if (!ref.mounted) return result;

      if (result.status == AppUpdateCheckStatus.available &&
          result.update != null) {
        state = state.copyWith(
          isChecking: false,
          availableUpdate: result.update,
        );
      } else if (result.status == AppUpdateCheckStatus.upToDate) {
        state = state.copyWith(
          isChecking: false,
          clearAvailableUpdate: true,
        );
      } else {
        state = state.copyWith(isChecking: false);
      }
      return result;
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(isChecking: false);
      }
      return const AppUpdateCheckResult(status: AppUpdateCheckStatus.failed);
    }
  }

  Future<void> ignoreVersion(String version) async {
    final service = ref.read(appUpdateServiceProvider);
    await service.ignoreVersion(version);
    if (!ref.mounted) return;

    final current = state.availableUpdate;
    if (current != null &&
        current.version == AppUpdateService.normalizeVersion(version)) {
      state = state.copyWith(clearAvailableUpdate: true);
    }
  }

  Future<void> markToastShown(String version) async {
    final service = ref.read(appUpdateServiceProvider);
    await service.markToastShown(version);
  }

  Future<void> setAutoCheckEnabled(bool enabled) async {
    final service = ref.read(appUpdateServiceProvider);
    await service.setAutoCheckEnabled(enabled);
    if (!ref.mounted) return;
    state = state.copyWith(autoCheckEnabled: enabled);
  }
}

final appUpdateProvider = NotifierProvider<AppUpdateNotifier, AppUpdateState>(
  AppUpdateNotifier.new,
);

/// Whether the Settings / About navigation items should display an update dot.
final hasAvailableUpdateBadgeProvider = Provider<bool>((ref) {
  if (!AppChannel.isGitHubRelease) return false;
  return ref.watch(appUpdateProvider.select((s) => s.availableUpdate != null));
});
