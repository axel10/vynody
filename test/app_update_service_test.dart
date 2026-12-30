import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/update/app_update_service.dart';

String _encodeManifest({
  Map<String, Map<String, String>> stable = const {},
  Map<String, Map<String, String>> beta = const {},
}) {
  return jsonEncode({
    'schemaVersion': 1,
    'updatedAt': '2026-12-20T04:00:00Z',
    'channels': {
      'stable': stable,
      'beta': beta,
    },
  });
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AppUpdateService.compareVersions', () {
    test('compares equal, patch, minor, and major versions', () {
      expect(AppUpdateService.compareVersions('3.10.0', '3.10.0'), 0);
      expect(AppUpdateService.compareVersions('3.10.0', '3.10.1'), lessThan(0));
      expect(AppUpdateService.compareVersions('3.10.0', '3.11.0'), lessThan(0));
      expect(AppUpdateService.compareVersions('3.10.0', '4.0.0'), lessThan(0));
      expect(AppUpdateService.compareVersions('3.11.0', '3.10.9'), greaterThan(0));
    });

    test('strips v prefix, build metadata, and follows SemVer 2.0 pre-release ordering', () {
      expect(AppUpdateService.compareVersions('3.10.0+1', 'v3.10.0'), 0);
      expect(AppUpdateService.compareVersions('V3.10.0', '3.10.1+5'), lessThan(0));
      expect(
        AppUpdateService.compareVersions('3.10.0-beta.1', '3.10.0'),
        lessThan(0),
      );
      expect(
        AppUpdateService.compareVersions('3.10.0', '3.10.0-rc.1'),
        greaterThan(0),
      );
      expect(
        AppUpdateService.compareVersions('3.10.0-alpha.1', '3.10.0-beta.1'),
        lessThan(0),
      );
      // Numeric pre-release identifiers compare numerically (beta.10 > beta.2)
      expect(
        AppUpdateService.compareVersions('3.12.0-beta.2', '3.12.0-beta.10'),
        lessThan(0),
      );
      expect(
        AppUpdateService.compareVersions('3.12.0-beta.10', '3.12.0-beta.2'),
        greaterThan(0),
      );
      expect(
        AppUpdateService.compareVersions('3.12.0-beta.10', '3.12.0-rc.1'),
        lessThan(0),
      );
      expect(
        AppUpdateService.compareVersions('3.12.0-1', '3.12.0-alpha'),
        lessThan(0),
      );
    });

    test('detects pre-release versions accurately', () {
      expect(AppUpdateService.isPrereleaseVersion('3.12.0-beta.1'), isTrue);
      expect(AppUpdateService.isPrereleaseVersion('v3.12.0-rc.2+4'), isTrue);
      expect(AppUpdateService.isPrereleaseVersion('3.12.0'), isFalse);
      expect(AppUpdateService.isPrereleaseVersion('3.12.0+1'), isFalse);
    });
  });

  group('AppUpdateService.extractReleaseInfoFromLocation', () {
    test('parses absolute and relative GitHub release URLs', () {
      final abs = AppUpdateService.extractReleaseInfoFromLocation(
        'https://github.com/axel10/vynody/releases/tag/v3.11.0',
      );
      expect(abs, isNotNull);
      expect(abs!.version, '3.11.0');
      expect(abs.isPrerelease, isFalse);
      expect(
        abs.releaseUrl,
        'https://github.com/axel10/vynody/releases/tag/v3.11.0',
      );

      final rel = AppUpdateService.extractReleaseInfoFromLocation(
        '/axel10/vynody/releases/tag/V3.12.1-beta.2',
      );
      expect(rel, isNotNull);
      expect(rel!.version, '3.12.1-beta.2');
      expect(rel.isPrerelease, isTrue);
      expect(
        rel.releaseUrl,
        'https://github.com/axel10/vynody/releases/tag/V3.12.1-beta.2',
      );
    });

    test('returns null for empty or invalid locations', () {
      expect(AppUpdateService.extractReleaseInfoFromLocation(null), isNull);
      expect(AppUpdateService.extractReleaseInfoFromLocation(''), isNull);
      expect(
        AppUpdateService.extractReleaseInfoFromLocation(
          'https://github.com/axel10/vynody/releases',
        ),
        isNull,
      );
      expect(
        AppUpdateService.extractReleaseInfoFromLocation(
          'https://github.com/axel10/vynody/releases/tag/',
        ),
        isNull,
      );
    });
  });

  group('AppUpdateService.parseManifestAndSelectUpdate', () {
    test('selects only the matching platform and honors includePrerelease', () {
      final manifest = _encodeManifest(
        stable: {
          'windows': {
            'version': '3.11.5',
            'url': 'https://github.com/axel10/vynody/releases/tag/v3.11.5',
          },
          'android': {
            'version': '3.11.5',
            'url': 'https://github.com/axel10/vynody/releases/tag/v3.11.5',
          },
        },
        beta: {
          'windows': {
            'version': '3.12.0-beta.2',
            'url': 'https://github.com/axel10/vynody/releases/tag/v3.12.0-beta.2',
          },
        },
      );

      // Stable-only on Windows -> gets stable 3.11.5
      final winStable = AppUpdateService.parseManifestAndSelectUpdate(
        manifest,
        platformKey: 'windows',
        includePrerelease: false,
      );
      expect(winStable?.version, '3.11.5');
      expect(winStable?.isPrerelease, isFalse);

      // Beta enabled on Windows -> gets 3.12.0-beta.2
      final winBeta = AppUpdateService.parseManifestAndSelectUpdate(
        manifest,
        platformKey: 'windows',
        includePrerelease: true,
      );
      expect(winBeta?.version, '3.12.0-beta.2');
      expect(winBeta?.isPrerelease, isTrue);

      // Beta enabled on Android, but beta was only published for Windows -> stays on 3.11.5
      final androidBeta = AppUpdateService.parseManifestAndSelectUpdate(
        manifest,
        platformKey: 'android',
        includePrerelease: true,
      );
      expect(androidBeta?.version, '3.11.5');
      expect(androidBeta?.isPrerelease, isFalse);

      // Platform absent from both channels -> null
      final linuxNone = AppUpdateService.parseManifestAndSelectUpdate(
        manifest,
        platformKey: 'linux',
        includePrerelease: true,
      );
      expect(linuxNone, isNull);
    });

    test('prefers newer stable release over older beta release', () {
      final manifest = _encodeManifest(
        stable: {
          'windows': {
            'version': '3.12.0',
            'url': 'https://github.com/axel10/vynody/releases/tag/v3.12.0',
          },
        },
        beta: {
          'windows': {
            'version': '3.12.0-beta.3',
            'url': 'https://github.com/axel10/vynody/releases/tag/v3.12.0-beta.3',
          },
        },
      );

      final selected = AppUpdateService.parseManifestAndSelectUpdate(
        manifest,
        platformKey: 'windows',
        includePrerelease: true,
      );
      expect(selected?.version, '3.12.0');
      expect(selected?.isPrerelease, isFalse);
    });

    test('throws FormatException on malformed manifest JSON', () {
      expect(
        () => AppUpdateService.parseManifestAndSelectUpdate(
          'not-json',
          platformKey: 'windows',
          includePrerelease: false,
        ),
        throwsFormatException,
      );
      expect(
        () => AppUpdateService.parseManifestAndSelectUpdate(
          '{"schemaVersion": 1}',
          platformKey: 'windows',
          includePrerelease: false,
        ),
        throwsFormatException,
      );
    });
  });

  group('AppUpdateService.checkForUpdates', () {
    test('skips startup auto-check on store builds or when disabled', () async {
      final prefs = await SharedPreferences.getInstance();
      var fetchCalls = 0;

      final storeService = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: false,
        platformKey: 'windows',
        getCurrentVersion: () async => '3.10.0',
        fetchManifest: (_, _) async {
          fetchCalls++;
          return _encodeManifest(
            stable: {
              'windows': {
                'version': '3.11.0',
                'url': 'https://github.com/axel10/vynody/releases/tag/v3.11.0',
              },
            },
          );
        },
      );
      final storeRes = await storeService.checkForUpdates(manual: false);
      expect(storeRes.skipped, isTrue);
      expect(fetchCalls, 0);

      final ghService = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        platformKey: 'windows',
        getCurrentVersion: () async => '3.10.0',
        fetchManifest: (_, _) async {
          fetchCalls++;
          return _encodeManifest(
            stable: {
              'windows': {
                'version': '3.11.0',
                'url': 'https://github.com/axel10/vynody/releases/tag/v3.11.0',
              },
            },
          );
        },
      );
      await ghService.setAutoCheckEnabled(false);
      final disabledRes = await ghService.checkForUpdates(manual: false);
      expect(disabledRes.skipped, isTrue);
      expect(fetchCalls, 0);
    });

    test('does not notify platforms missing from beta release', () async {
      final prefs = await SharedPreferences.getInstance();
      final manifest = _encodeManifest(
        stable: {
          'windows': {
            'version': '3.11.5',
            'url': 'https://github.com/axel10/vynody/releases/tag/v3.11.5',
          },
          'macos': {
            'version': '3.11.5',
            'url': 'https://github.com/axel10/vynody/releases/tag/v3.11.5',
          },
        },
        beta: {
          'windows': {
            'version': '3.12.0-beta.1',
            'url': 'https://github.com/axel10/vynody/releases/tag/v3.12.0-beta.1',
          },
        },
      );

      final macService = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        platformKey: 'macos',
        getCurrentVersion: () async => '3.11.5',
        fetchManifest: (_, _) async => manifest,
      );
      await macService.setIncludePrereleaseEnabled(true);

      final macRes = await macService.checkForUpdates(manual: true);
      expect(macRes.status, AppUpdateCheckStatus.upToDate);
      expect(macRes.update, isNull);

      final winService = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        platformKey: 'windows',
        getCurrentVersion: () async => '3.11.5',
        fetchManifest: (_, _) async => manifest,
      );
      final winRes = await winService.checkForUpdates(manual: true);
      expect(winRes.status, AppUpdateCheckStatus.available);
      expect(winRes.update?.version, '3.12.0-beta.1');
      expect(winRes.update?.isPrerelease, isTrue);
    });

    test('leaving beta during a check suppresses the pending offer', () async {
      late AppUpdateService service;
      service = AppUpdateService(
        prefs: await SharedPreferences.getInstance(),
        platformKey: 'windows',
        isGitHubRelease: true,
        getCurrentVersion: () async => '3.12.0',
        fetchManifest: (_, _) async {
          await service.setIncludePrereleaseEnabled(false);
          return _encodeManifest(beta: {
            'windows': {
              'version': '3.13.0-beta.1',
              'url': 'https://github.com/axel10/vynody/releases/tag/3.13.0-beta.1',
            },
          });
        },
      );
      await service.setIncludePrereleaseEnabled(true);
      final result = await service.checkForUpdates(manual: true);
      expect(result.skipped, isTrue);
      expect(result.update, isNull);
    });

    test('falls back to latest redirect only when prerelease is disabled', () async {
      final prefs = await SharedPreferences.getInstance();
      var redirectCalls = 0;

      final service = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        platformKey: 'windows',
        getCurrentVersion: () async => '3.10.0',
        fetchManifest: (_, _) async => throw StateError('manifest 404'),
        fetchRedirectLocation: (_, _) async {
          redirectCalls++;
          return 'https://github.com/axel10/vynody/releases/tag/v3.11.0';
        },
      );

      final stableRes = await service.checkForUpdates(manual: true);
      expect(stableRes.status, AppUpdateCheckStatus.available);
      expect(stableRes.update?.version, '3.11.0');
      expect(redirectCalls, 1);

      // With prerelease enabled, manifest error fails without calling redirect fallback
      await service.setIncludePrereleaseEnabled(true);
      final betaRes = await service.checkForUpdates(manual: true);
      expect(betaRes.status, AppUpdateCheckStatus.failed);
      expect(redirectCalls, 1);
    });

    test('enforces 24h cooldown on auto-check while manual and clearAutoCheckCooldown bypass it', () async {
      final prefs = await SharedPreferences.getInstance();
      var currentTime = DateTime(2026, 12, 14, 10, 0);
      var fetchCalls = 0;

      final service = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        platformKey: 'windows',
        now: () => currentTime,
        getCurrentVersion: () async => '3.10.0',
        fetchManifest: (_, _) async {
          fetchCalls++;
          return _encodeManifest(
            stable: {
              'windows': {
                'version': '3.10.0',
                'url': 'https://github.com/axel10/vynody/releases/tag/v3.10.0',
              },
            },
          );
        },
      );

      final first = await service.checkForUpdates(manual: false);
      expect(first.skipped, isFalse);
      expect(first.status, AppUpdateCheckStatus.upToDate);
      expect(fetchCalls, 1);

      // Within 24h -> skipped
      currentTime = currentTime.add(const Duration(hours: 23));
      final second = await service.checkForUpdates(manual: false);
      expect(second.skipped, isTrue);
      expect(fetchCalls, 1);

      // Manual check bypasses cooldown
      final manualRes = await service.checkForUpdates(manual: true);
      expect(manualRes.skipped, isFalse);
      expect(manualRes.status, AppUpdateCheckStatus.upToDate);
      expect(fetchCalls, 2);

      // Clearing cooldown allows immediate auto-check
      await service.clearAutoCheckCooldown();
      final clearedRes = await service.checkForUpdates(manual: false);
      expect(clearedRes.skipped, isFalse);
      expect(fetchCalls, 3);

      // After 24h -> auto-check runs again
      currentTime = currentTime.add(const Duration(hours: 24));
      final third = await service.checkForUpdates(manual: false);
      expect(third.skipped, isFalse);
      expect(fetchCalls, 4);
    });

    test('manual check does not trigger 24h cooldown for startup auto-check', () async {
      final prefs = await SharedPreferences.getInstance();
      var currentTime = DateTime(2026, 12, 14, 10, 0);
      var fetchCalls = 0;

      final service = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        platformKey: 'windows',
        now: () => currentTime,
        getCurrentVersion: () async => '3.10.0',
        fetchManifest: (_, _) async {
          fetchCalls++;
          return _encodeManifest(
            stable: {
              'windows': {
                'version': '3.11.0',
                'url': 'https://github.com/axel10/vynody/releases/tag/v3.11.0',
              },
            },
          );
        },
      );

      final manualRes = await service.checkForUpdates(manual: true);
      expect(manualRes.skipped, isFalse);
      expect(manualRes.status, AppUpdateCheckStatus.available);
      expect(fetchCalls, 1);

      // Startup auto-check 1 minute later should still run
      currentTime = currentTime.add(const Duration(minutes: 1));
      final autoRes = await service.checkForUpdates(manual: false);
      expect(autoRes.skipped, isFalse);
      expect(autoRes.status, AppUpdateCheckStatus.available);
      expect(autoRes.shouldShowStartupToast, isTrue);
      expect(fetchCalls, 2);
    });

    test('applies 2h failure backoff without overwriting 24h success cooldown', () async {
      final prefs = await SharedPreferences.getInstance();
      var currentTime = DateTime(2026, 12, 14, 10, 0);
      var shouldFail = true;
      var fetchCalls = 0;

      final service = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        platformKey: 'windows',
        now: () => currentTime,
        getCurrentVersion: () async => '3.10.0',
        fetchManifest: (_, _) async {
          fetchCalls++;
          if (shouldFail) {
            throw StateError('network offline');
          }
          return _encodeManifest(
            stable: {
              'windows': {
                'version': '3.11.0',
                'url': 'https://github.com/axel10/vynody/releases/tag/v3.11.0',
              },
            },
          );
        },
        fetchRedirectLocation: (_, _) async => throw StateError('network offline'),
      );

      final failed = await service.checkForUpdates(manual: false);
      expect(failed.status, AppUpdateCheckStatus.failed);
      expect(fetchCalls, 1);

      // Within 2h -> backed off
      currentTime = currentTime.add(const Duration(minutes: 90));
      final backedOff = await service.checkForUpdates(manual: false);
      expect(backedOff.skipped, isTrue);
      expect(fetchCalls, 1);

      // After 2h -> retries and succeeds
      currentTime = currentTime.add(const Duration(minutes: 35));
      shouldFail = false;
      final recovered = await service.checkForUpdates(manual: false);
      expect(recovered.status, AppUpdateCheckStatus.available);
      expect(recovered.update?.version, '3.11.0');
      expect(fetchCalls, 2);
    });

    test('ignoreVersion suppresses auto-check for that version only', () async {
      final prefs = await SharedPreferences.getInstance();
      var currentTime = DateTime(2026, 12, 14, 10, 0);
      var remoteVersion = '3.11.0';

      final service = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        platformKey: 'windows',
        now: () => currentTime,
        getCurrentVersion: () async => '3.10.0',
        fetchManifest: (_, _) async => _encodeManifest(
          stable: {
            'windows': {
              'version': remoteVersion,
              'url': 'https://github.com/axel10/vynody/releases/tag/v$remoteVersion',
            },
          },
        ),
      );

      await service.ignoreVersion('v3.11.0');

      final autoRes = await service.checkForUpdates(manual: false);
      expect(autoRes.status, AppUpdateCheckStatus.upToDate);
      expect(autoRes.update, isNull);

      // Manual check still surfaces the update
      final manualRes = await service.checkForUpdates(manual: true);
      expect(manualRes.status, AppUpdateCheckStatus.available);
      expect(manualRes.update?.version, '3.11.0');

      // Newer version triggers again after cooldown
      currentTime = currentTime.add(const Duration(hours: 25));
      remoteVersion = '3.12.0';
      final newerAutoRes = await service.checkForUpdates(manual: false);
      expect(newerAutoRes.status, AppUpdateCheckStatus.available);
      expect(newerAutoRes.update?.version, '3.12.0');
    });

    test('markToastShown prevents repeat toast for same version but allows newer', () async {
      final prefs = await SharedPreferences.getInstance();
      var currentTime = DateTime(2026, 12, 14, 10, 0);
      var remoteVersion = '3.11.0';

      final service = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        platformKey: 'windows',
        now: () => currentTime,
        getCurrentVersion: () async => '3.10.0',
        fetchManifest: (_, _) async => _encodeManifest(
          stable: {
            'windows': {
              'version': remoteVersion,
              'url': 'https://github.com/axel10/vynody/releases/tag/v$remoteVersion',
            },
          },
        ),
      );

      final first = await service.checkForUpdates(manual: false);
      expect(first.status, AppUpdateCheckStatus.available);
      expect(first.shouldShowStartupToast, isTrue);

      await service.markToastShown('3.11.0');
      currentTime = currentTime.add(const Duration(hours: 25));

      final second = await service.checkForUpdates(manual: false);
      expect(second.status, AppUpdateCheckStatus.available);
      expect(second.shouldShowStartupToast, isFalse);

      // Manual check never requests startup toast
      final manualRes = await service.checkForUpdates(manual: true);
      expect(manualRes.shouldShowStartupToast, isFalse);

      // Newer version gets startup toast again
      currentTime = currentTime.add(const Duration(hours: 25));
      remoteVersion = '3.12.0';
      final third = await service.checkForUpdates(manual: false);
      expect(third.status, AppUpdateCheckStatus.available);
      expect(third.shouldShowStartupToast, isTrue);
    });
  });
}
