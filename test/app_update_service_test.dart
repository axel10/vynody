import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/update/app_update_service.dart';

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

    test('strips v prefix, build metadata, and orders pre-releases earlier', () {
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
    });
  });

  group('AppUpdateService.extractReleaseInfoFromLocation', () {
    test('parses absolute and relative GitHub release URLs', () {
      final abs = AppUpdateService.extractReleaseInfoFromLocation(
        'https://github.com/axel10/vynody/releases/tag/v3.11.0',
      );
      expect(abs, isNotNull);
      expect(abs!.version, '3.11.0');
      expect(
        abs.releaseUrl,
        'https://github.com/axel10/vynody/releases/tag/v3.11.0',
      );

      final rel = AppUpdateService.extractReleaseInfoFromLocation(
        '/axel10/vynody/releases/tag/V3.12.1',
      );
      expect(rel, isNotNull);
      expect(rel!.version, '3.12.1');
      expect(
        rel.releaseUrl,
        'https://github.com/axel10/vynody/releases/tag/V3.12.1',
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

  group('AppUpdateService.checkForUpdates', () {
    test('skips startup auto-check on store builds or when disabled', () async {
      final prefs = await SharedPreferences.getInstance();
      var fetchCalls = 0;

      final storeService = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: false,
        getCurrentVersion: () async => '3.10.0',
        fetchRedirectLocation: (_, _) async {
          fetchCalls++;
          return 'https://github.com/axel10/vynody/releases/tag/v3.11.0';
        },
      );
      final storeRes = await storeService.checkForUpdates(manual: false);
      expect(storeRes.skipped, isTrue);
      expect(fetchCalls, 0);

      final ghService = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        getCurrentVersion: () async => '3.10.0',
        fetchRedirectLocation: (_, _) async {
          fetchCalls++;
          return 'https://github.com/axel10/vynody/releases/tag/v3.11.0';
        },
      );
      await ghService.setAutoCheckEnabled(false);
      final disabledRes = await ghService.checkForUpdates(manual: false);
      expect(disabledRes.skipped, isTrue);
      expect(fetchCalls, 0);
    });

    test('enforces 24h cooldown on auto-check while manual bypasses it', () async {
      final prefs = await SharedPreferences.getInstance();
      var currentTime = DateTime(2026, 12, 14, 10, 0);
      var fetchCalls = 0;

      final service = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        now: () => currentTime,
        getCurrentVersion: () async => '3.10.0',
        fetchRedirectLocation: (_, _) async {
          fetchCalls++;
          return 'https://github.com/axel10/vynody/releases/tag/v3.10.0';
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

      // After 24h -> auto-check runs again
      currentTime = currentTime.add(const Duration(hours: 24));
      final third = await service.checkForUpdates(manual: false);
      expect(third.skipped, isFalse);
      expect(fetchCalls, 3);
    });

    test('manual check does not trigger 24h cooldown for startup auto-check', () async {
      final prefs = await SharedPreferences.getInstance();
      var currentTime = DateTime(2026, 12, 14, 10, 0);
      var fetchCalls = 0;

      final service = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        now: () => currentTime,
        getCurrentVersion: () async => '3.10.0',
        fetchRedirectLocation: (_, _) async {
          fetchCalls++;
          return 'https://github.com/axel10/vynody/releases/tag/v3.11.0';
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
        now: () => currentTime,
        getCurrentVersion: () async => '3.10.0',
        fetchRedirectLocation: (_, _) async {
          fetchCalls++;
          if (shouldFail) {
            throw StateError('network offline');
          }
          return 'https://github.com/axel10/vynody/releases/tag/v3.11.0';
        },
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
      var remoteVersion = 'v3.11.0';

      final service = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        now: () => currentTime,
        getCurrentVersion: () async => '3.10.0',
        fetchRedirectLocation: (_, _) async =>
            'https://github.com/axel10/vynody/releases/tag/$remoteVersion',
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
      remoteVersion = 'v3.12.0';
      final newerAutoRes = await service.checkForUpdates(manual: false);
      expect(newerAutoRes.status, AppUpdateCheckStatus.available);
      expect(newerAutoRes.update?.version, '3.12.0');
    });

    test('markToastShown prevents repeat toast for same version but allows newer', () async {
      final prefs = await SharedPreferences.getInstance();
      var currentTime = DateTime(2026, 12, 14, 10, 0);
      var remoteVersion = 'v3.11.0';

      final service = AppUpdateService(
        prefs: prefs,
        isGitHubRelease: true,
        now: () => currentTime,
        getCurrentVersion: () async => '3.10.0',
        fetchRedirectLocation: (_, _) async =>
            'https://github.com/axel10/vynody/releases/tag/$remoteVersion',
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
      remoteVersion = 'v3.12.0';
      final third = await service.checkForUpdates(manual: false);
      expect(third.status, AppUpdateCheckStatus.available);
      expect(third.shouldShowStartupToast, isTrue);
    });
  });
}
