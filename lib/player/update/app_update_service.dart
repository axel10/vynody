import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart' show ResponseType;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/utils/app_log.dart';
import 'package:vynody/utils/network_client.dart';

/// Metadata describing an available GitHub release.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.version,
    required this.releaseUrl,
  });

  final String version;
  final String releaseUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUpdateInfo &&
          runtimeType == other.runtimeType &&
          version == other.version &&
          releaseUrl == other.releaseUrl;

  @override
  int get hashCode => Object.hash(version, releaseUrl);
}

enum AppUpdateCheckStatus {
  idle,
  checking,
  available,
  upToDate,
  failed,
}

/// Outcome of an update check (startup automatic check or manual check).
class AppUpdateCheckResult {
  const AppUpdateCheckResult({
    required this.status,
    this.update,
    this.shouldShowStartupToast = false,
    this.skipped = false,
  });

  final AppUpdateCheckStatus status;
  final AppUpdateInfo? update;
  final bool shouldShowStartupToast;
  final bool skipped;
}

typedef RedirectLocationFetcher = Future<String?> Function(
  Uri uri,
  Duration timeout,
);
typedef CurrentVersionReader = Future<String> Function();
typedef ClockReader = DateTime Function();

/// Handles version comparison, cooldown throttling, ignored versions, and
/// redirect-based GitHub release checks via [NetworkClient].
class AppUpdateService {
  AppUpdateService({
    required SharedPreferences prefs,
    RedirectLocationFetcher? fetchRedirectLocation,
    CurrentVersionReader? getCurrentVersion,
    ClockReader? now,
    bool? isGitHubRelease,
  }) : _prefs = prefs,
       _fetchRedirectLocation =
           fetchRedirectLocation ?? _defaultFetchRedirectLocation,
       _getCurrentVersion = getCurrentVersion ?? _defaultGetCurrentVersion,
       _now = now ?? DateTime.now,
       _isGitHubRelease = isGitHubRelease ?? AppChannel.isGitHubRelease;

  static final Uri latestReleaseUri = Uri.parse(
    'https://github.com/axel10/vynody/releases/latest',
  );
  static const Duration autoCheckCooldown = Duration(hours: 24);
  static const Duration failureBackoff = Duration(hours: 2);
  static const Duration requestTimeout = Duration(seconds: 8);

  static const String _autoCheckEnabledKey = 'app_update_auto_check_enabled';
  static const String _lastCheckMsKey = 'app_update_last_check_ms';
  static const String _lastFailureMsKey = 'app_update_last_failure_ms';
  static const String _ignoredVersionKey = 'app_update_ignored_version';
  static const String _notifiedVersionKey = 'app_update_notified_version';

  final SharedPreferences _prefs;
  final RedirectLocationFetcher _fetchRedirectLocation;
  final CurrentVersionReader _getCurrentVersion;
  final ClockReader _now;
  final bool _isGitHubRelease;

  bool get isAutoCheckEnabled =>
      _prefs.getBool(_autoCheckEnabledKey) ?? true;

  Future<void> setAutoCheckEnabled(bool enabled) async {
    await _prefs.setBool(_autoCheckEnabledKey, enabled);
  }

  String? getIgnoredVersion() {
    final value = _prefs.getString(_ignoredVersionKey)?.trim();
    return (value == null || value.isEmpty) ? null : value;
  }

  Future<void> ignoreVersion(String version) async {
    final normalized = normalizeVersion(version);
    if (normalized.isEmpty) return;
    await _prefs.setString(_ignoredVersionKey, normalized);
  }

  String? getNotifiedVersion() {
    final value = _prefs.getString(_notifiedVersionKey)?.trim();
    return (value == null || value.isEmpty) ? null : value;
  }

  Future<void> markToastShown(String version) async {
    final normalized = normalizeVersion(version);
    if (normalized.isEmpty) return;
    await _prefs.setString(_notifiedVersionKey, normalized);
  }

  DateTime? _readTimestamp(String key) {
    final ms = _prefs.getInt(key);
    if (ms == null || ms <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Strips leading `v`/`V` and surrounding whitespace from a version string.
  static String normalizeVersion(String version) {
    return version.trim().replaceFirst(RegExp(r'^[vV]'), '');
  }

  /// Compares two semantic version strings.
  ///
  /// Returns `< 0` if [current] is older than [latest], `0` if equal, and
  /// `> 0` if [current] is newer. Pre-release tags (e.g. `-beta.1`) are
  /// ordered earlier than the matching release without a pre-release suffix.
  static int compareVersions(String current, String latest) {
    final currentParsed = _parseVersion(current);
    final latestParsed = _parseVersion(latest);
    for (var i = 0; i < 3; i++) {
      final diff = currentParsed.parts[i].compareTo(latestParsed.parts[i]);
      if (diff != 0) return diff;
    }

    final currentPre = currentParsed.preRelease;
    final latestPre = latestParsed.preRelease;
    if (currentPre.isEmpty && latestPre.isEmpty) return 0;
    if (currentPre.isEmpty && latestPre.isNotEmpty) return 1;
    if (currentPre.isNotEmpty && latestPre.isEmpty) return -1;
    return currentPre.compareTo(latestPre);
  }

  static ({List<int> parts, String preRelease}) _parseVersion(String version) {
    final cleaned = normalizeVersion(version);
    final withoutBuild = cleaned.split('+').first;
    final dashIndex = withoutBuild.indexOf('-');
    final core = dashIndex >= 0
        ? withoutBuild.substring(0, dashIndex)
        : withoutBuild;
    final preRelease = dashIndex >= 0
        ? withoutBuild.substring(dashIndex + 1).trim()
        : '';
    final segments = core.split('.');
    final parts = List<int>.generate(3, (index) {
      if (index >= segments.length) return 0;
      return int.tryParse(segments[index]) ?? 0;
    });
    return (parts: parts, preRelease: preRelease);
  }

  /// Extracts release version and canonical URL from a GitHub redirect
  /// `Location` header (absolute or relative `/owner/repo/releases/tag/vX.Y.Z`).
  static AppUpdateInfo? extractReleaseInfoFromLocation(String? location) {
    final trimmed = location?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final parsed = Uri.tryParse(trimmed);
    if (parsed == null) return null;

    final segments = parsed.pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);
    final releasesIndex = segments.indexOf('releases');
    if (releasesIndex < 0 ||
        releasesIndex + 2 >= segments.length ||
        segments[releasesIndex + 1] != 'tag') {
      return null;
    }

    final version = normalizeVersion(segments[releasesIndex + 2]);
    if (version.isEmpty) return null;

    final releaseUrl = parsed.hasScheme
        ? parsed.toString()
        : latestReleaseUri.resolveUri(parsed).toString();

    return AppUpdateInfo(version: version, releaseUrl: releaseUrl);
  }

  Future<AppUpdateCheckResult> checkForUpdates({required bool manual}) async {
    final now = _now();

    if (!manual) {
      if (!_isGitHubRelease || !isAutoCheckEnabled) {
        return const AppUpdateCheckResult(
          status: AppUpdateCheckStatus.idle,
          skipped: true,
        );
      }

      final lastCheckAt = _readTimestamp(_lastCheckMsKey);
      if (lastCheckAt != null &&
          now.difference(lastCheckAt) < autoCheckCooldown) {
        return const AppUpdateCheckResult(
          status: AppUpdateCheckStatus.idle,
          skipped: true,
        );
      }

      final lastFailureAt = _readTimestamp(_lastFailureMsKey);
      if (lastFailureAt != null &&
          now.difference(lastFailureAt) < failureBackoff) {
        return const AppUpdateCheckResult(
          status: AppUpdateCheckStatus.idle,
          skipped: true,
        );
      }
    }

    final AppUpdateInfo? info;
    try {
      final location = await _fetchRedirectLocation(
        latestReleaseUri,
        requestTimeout,
      );
      info = extractReleaseInfoFromLocation(location);
      if (info == null) {
        throw const FormatException('Missing or invalid release Location header');
      }
    } catch (e) {
      if (!manual) {
        await _prefs.setInt(_lastFailureMsKey, now.millisecondsSinceEpoch);
      }
      AppLog.log(
        '[update] ${manual ? 'manual' : 'auto'} check failed: $e',
      );
      return const AppUpdateCheckResult(status: AppUpdateCheckStatus.failed);
    }

    if (!manual) {
      await _prefs.setInt(_lastCheckMsKey, now.millisecondsSinceEpoch);
    }
    await _prefs.remove(_lastFailureMsKey);

    final currentVersion = await _getCurrentVersion();
    if (compareVersions(currentVersion, info.version) < 0) {
      if (!manual && getIgnoredVersion() == info.version) {
        return const AppUpdateCheckResult(
          status: AppUpdateCheckStatus.upToDate,
        );
      }

      final shouldShowToast =
          !manual && getNotifiedVersion() != info.version;
      return AppUpdateCheckResult(
        status: AppUpdateCheckStatus.available,
        update: info,
        shouldShowStartupToast: shouldShowToast,
      );
    }

    return const AppUpdateCheckResult(status: AppUpdateCheckStatus.upToDate);
  }

  static Future<String?> _defaultFetchRedirectLocation(
    Uri uri,
    Duration timeout,
  ) async {
    final cancelToken = CancelToken();
    final response = await NetworkClient.instance.dio
        .getUri<String>(
          uri,
          cancelToken: cancelToken,
          options: Options(
            followRedirects: false,
            validateStatus: (status) =>
                status != null && status >= 200 && status < 400,
            headers: const {'Accept': 'text/html'},
            responseType: ResponseType.plain,
            sendTimeout: timeout,
            receiveTimeout: timeout,
          ),
        )
        .timeout(
          timeout,
          onTimeout: () {
            if (!cancelToken.isCancelled) {
              cancelToken.cancel('Update check timed out');
            }
            throw TimeoutException('Update check timed out', timeout);
          },
        );
    return response.headers.value(HttpHeaders.locationHeader);
  }

  static Future<String> _defaultGetCurrentVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }
}
