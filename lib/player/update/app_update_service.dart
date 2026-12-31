import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart' show ResponseType;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/update/windows_release.dart';
import 'package:vynody/utils/app_log.dart';
import 'package:vynody/utils/network_client.dart';

/// Metadata describing an available GitHub release.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.version,
    required this.releaseUrl,
    this.isPrerelease = false,
    this.windows,
  });

  final String version;
  final String releaseUrl;
  final bool isPrerelease;
  final WindowsRelease? windows;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUpdateInfo &&
          runtimeType == other.runtimeType &&
          version == other.version &&
          releaseUrl == other.releaseUrl &&
          isPrerelease == other.isPrerelease &&
          windows == other.windows;

  @override
  int get hashCode => Object.hash(version, releaseUrl, isPrerelease, windows);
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
typedef ManifestFetcher = Future<String?> Function(
  Uri uri,
  Duration timeout,
);
typedef CurrentVersionReader = Future<String> Function();
typedef ClockReader = DateTime Function();

/// Handles SemVer comparison, cooldown throttling, ignored versions, and
/// per-platform channel manifest checks via [NetworkClient].
class AppUpdateService {
  AppUpdateService({
    required SharedPreferences prefs,
    ManifestFetcher? fetchManifest,
    RedirectLocationFetcher? fetchRedirectLocation,
    CurrentVersionReader? getCurrentVersion,
    ClockReader? now,
    bool? isGitHubRelease,
    String? platformKey,
  }) : _prefs = prefs,
       _fetchManifest = fetchManifest ?? _defaultFetchManifest,
       _fetchRedirectLocation =
           fetchRedirectLocation ?? _defaultFetchRedirectLocation,
       _getCurrentVersion = getCurrentVersion ?? readCurrentAppVersion,
       _now = now ?? DateTime.now,
       _isGitHubRelease = isGitHubRelease ?? AppChannel.isGitHubRelease,
       _platformKey = platformKey ?? resolveCurrentPlatformKey();

  static final Uri manifestUri = Uri.parse(
    'https://raw.githubusercontent.com/axel10/vynody/update-channel/updates.json',
  );
  static final Uri latestReleaseUri = Uri.parse(
    'https://github.com/axel10/vynody/releases/latest',
  );
  static const Duration autoCheckCooldown = Duration(hours: 24);
  static const Duration failureBackoff = Duration(hours: 2);
  static const Duration requestTimeout = Duration(seconds: 8);

  static const String _compiledDisplayVersion = String.fromEnvironment(
    'APP_DISPLAY_VERSION',
    defaultValue: '',
  );

  static const String _autoCheckEnabledKey = 'app_update_auto_check_enabled';
  static const String _includePrereleaseKey = 'app_update_include_prerelease';
  static const String _lastCheckMsKey = 'app_update_last_check_ms';
  static const String _lastFailureMsKey = 'app_update_last_failure_ms';
  static const String _ignoredVersionKey = 'app_update_ignored_version';
  static const String _notifiedVersionKey = 'app_update_notified_version';

  final SharedPreferences _prefs;
  final ManifestFetcher _fetchManifest;
  final RedirectLocationFetcher _fetchRedirectLocation;
  final CurrentVersionReader _getCurrentVersion;
  final ClockReader _now;
  final bool _isGitHubRelease;
  final String? _platformKey;

  bool get isAutoCheckEnabled =>
      _prefs.getBool(_autoCheckEnabledKey) ?? true;

  Future<void> setAutoCheckEnabled(bool enabled) async {
    await _prefs.setBool(_autoCheckEnabledKey, enabled);
  }

  bool get isIncludePrereleaseEnabled =>
      _prefs.getBool(_includePrereleaseKey) ?? false;

  Future<void> setIncludePrereleaseEnabled(bool enabled) async {
    await _prefs.setBool(_includePrereleaseKey, enabled);
  }

  Future<void> clearAutoCheckCooldown() async {
    await _prefs.remove(_lastCheckMsKey);
    await _prefs.remove(_lastFailureMsKey);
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

  /// Resolves the platform key used in `updates.json`.
  static String? resolveCurrentPlatformKey() {
    if (Platform.isAndroid) return 'android';
    if (Platform.isWindows) return 'windows';
    if (Platform.isMacOS) return 'macos';
    if (Platform.isLinux) return 'linux';
    return null;
  }

  /// Reads the current app version, preferring compile-time `APP_DISPLAY_VERSION`
  /// so pre-release suffixes (e.g. `3.12.0-beta.1`) are preserved on desktop.
  static Future<String> readCurrentAppVersion() async {
    final compiled = normalizeVersion(_compiledDisplayVersion);
    if (compiled.isNotEmpty) return compiled;
    final packageInfo = await PackageInfo.fromPlatform();
    return normalizeVersion(packageInfo.version);
  }

  /// Strips leading `v`/`V`, build metadata (`+...`), and surrounding whitespace.
  static String normalizeVersion(String version) {
    return version
        .trim()
        .replaceFirst(RegExp(r'^[vV]'), '')
        .split('+')
        .first
        .trim();
  }

  /// Returns `true` when [version] contains a SemVer pre-release suffix.
  static bool isPrereleaseVersion(String version) {
    final normalized = normalizeVersion(version);
    final dashIndex = normalized.indexOf('-');
    return dashIndex >= 0 && normalized.substring(dashIndex + 1).trim().isNotEmpty;
  }

  /// Compares two semantic version strings according to SemVer 2.0 rules.
  ///
  /// Returns `< 0` if [current] is older than [latest], `0` if equal, and
  /// `> 0` if [current] is newer. Pre-release tags (e.g. `-beta.1`) are
  /// ordered earlier than the matching release without a pre-release suffix,
  /// and numeric pre-release identifiers are compared numerically (`beta.10 > beta.2`).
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

    final currentIds = currentPre.split('.');
    final latestIds = latestPre.split('.');
    final minLen = currentIds.length < latestIds.length
        ? currentIds.length
        : latestIds.length;
    for (var i = 0; i < minLen; i++) {
      final a = currentIds[i];
      final b = latestIds[i];
      if (a == b) continue;

      final aNum = int.tryParse(a);
      final bNum = int.tryParse(b);
      if (aNum != null && bNum != null) {
        final diff = aNum.compareTo(bNum);
        if (diff != 0) return diff;
      } else if (aNum != null) {
        // SemVer 2.0: numeric identifiers always have lower precedence than non-numeric.
        return -1;
      } else if (bNum != null) {
        return 1;
      } else {
        final diff = a.compareTo(b);
        if (diff != 0) return diff;
      }
    }
    return currentIds.length.compareTo(latestIds.length);
  }

  static ({List<int> parts, String preRelease}) _parseVersion(String version) {
    final cleaned = normalizeVersion(version);
    final dashIndex = cleaned.indexOf('-');
    final core = dashIndex >= 0 ? cleaned.substring(0, dashIndex) : cleaned;
    final preRelease = dashIndex >= 0
        ? cleaned.substring(dashIndex + 1).trim()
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

    return AppUpdateInfo(
      version: version,
      releaseUrl: releaseUrl,
      isPrerelease: isPrereleaseVersion(version),
    );
  }

  /// Parses `updates.json` and returns the highest-version candidate available
  /// for [platformKey], honoring [includePrerelease].
  ///
  /// Throws [FormatException] when [rawJson] is not a valid manifest object.
  /// Returns `null` when the manifest is valid but has no entry for [platformKey].
  static AppUpdateInfo? parseManifestAndSelectUpdate(
    String rawJson, {
    required String platformKey,
    required bool includePrerelease,
  }) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Update manifest root must be a JSON object');
    }
    final channels = decoded['channels'];
    if (channels is! Map<String, dynamic>) {
      throw const FormatException('Update manifest missing "channels" object');
    }

    final stable = _parseChannelPlatformEntry(
      channels['stable'],
      platformKey: platformKey,
      isBetaChannel: false,
    );
    final beta = includePrerelease
        ? _parseChannelPlatformEntry(
            channels['beta'],
            platformKey: platformKey,
            isBetaChannel: true,
          )
        : null;

    if (stable == null) return beta;
    if (beta == null) return stable;

    // Prefer the higher SemVer; on tie, prefer stable.
    return compareVersions(stable.version, beta.version) < 0 ? beta : stable;
  }

  static AppUpdateInfo? _parseChannelPlatformEntry(
    Object? channelObj, {
    required String platformKey,
    required bool isBetaChannel,
  }) {
    if (channelObj is! Map<String, dynamic>) return null;
    final entry = channelObj[platformKey];
    if (entry is! Map<String, dynamic>) return null;

    final rawVersion = entry['version'];
    final rawUrl = entry['url'];
    if (rawVersion is! String || rawUrl is! String) return null;

    final version = normalizeVersion(rawVersion);
    final url = rawUrl.trim();
    if (version.isEmpty || url.isEmpty) return null;

    return AppUpdateInfo(
      version: version,
      releaseUrl: url,
      isPrerelease: isBetaChannel || isPrereleaseVersion(version),
      windows: platformKey == 'windows'
          ? parseWindowsRelease(entry, version, url)
          : null,
    );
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

    final includePrerelease = isIncludePrereleaseEnabled;
    final AppUpdateInfo? info;
    try {
      info = await _fetchCandidateUpdate(includePrerelease: includePrerelease);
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

    if (info == null) {
      return const AppUpdateCheckResult(status: AppUpdateCheckStatus.upToDate);
    }

    final currentVersion = await _getCurrentVersion();
    // The user can leave the beta channel while the request is in flight.
    // Never offer that release for installation after they opt out.
    if (info.isPrerelease && !isIncludePrereleaseEnabled) {
      return const AppUpdateCheckResult(
        status: AppUpdateCheckStatus.idle,
        skipped: true,
      );
    }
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

  Future<AppUpdateInfo?> _fetchCandidateUpdate({
    required bool includePrerelease,
  }) async {
    final platformKey = _platformKey;
    if (platformKey == null) {
      return null;
    }

    try {
      final rawManifest = await _fetchManifest(manifestUri, requestTimeout);
      if (rawManifest == null || rawManifest.trim().isEmpty) {
        throw const FormatException('Empty update manifest response');
      }
      return parseManifestAndSelectUpdate(
        rawManifest,
        platformKey: platformKey,
        includePrerelease: includePrerelease,
      );
    } catch (manifestError) {
      // Only fall back to GitHub's `/releases/latest` redirect for stable-only
      // checks (e.g. before `update-channel` is initialized). Never fall back
      // when prerelease is enabled so we do not lose prerelease/platform semantics.
      if (includePrerelease) {
        rethrow;
      }
      AppLog.log(
        '[update] manifest fetch failed ($manifestError); falling back to latest release redirect',
      );
      final location = await _fetchRedirectLocation(
        latestReleaseUri,
        requestTimeout,
      );
      final fallbackInfo = extractReleaseInfoFromLocation(location);
      if (fallbackInfo == null) {
        throw const FormatException('Missing or invalid release Location header');
      }
      return fallbackInfo;
    }
  }

  static Future<String?> _defaultFetchManifest(
    Uri uri,
    Duration timeout,
  ) async {
    final cancelToken = CancelToken();
    final response = await NetworkClient.instance.dio
        .getUri<String>(
          uri,
          cancelToken: cancelToken,
          options: Options(
            headers: const {'Accept': 'application/json'},
            responseType: ResponseType.plain,
            sendTimeout: timeout,
            receiveTimeout: timeout,
          ),
        )
        .timeout(
          timeout,
          onTimeout: () {
            if (!cancelToken.isCancelled) {
              cancelToken.cancel('Update manifest check timed out');
            }
            throw TimeoutException('Update manifest check timed out', timeout);
          },
        );
    return response.data;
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
}
