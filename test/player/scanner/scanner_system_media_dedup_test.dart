import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/scanner/scanner_service.dart';

class _TestPathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _TestPathProviderPlatform({required this.supportPath});

  final String supportPath;

  @override
  Future<String?> getApplicationSupportPath() async => supportPath;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ScannerService.scanSystemMedia deduplication', () {
    late Directory supportDirectory;

    setUpAll(() async {
      supportDirectory = await Directory.systemTemp.createTemp(
        'scanner_system_media_dedup_test_',
      );
      PathProviderPlatform.instance = _TestPathProviderPlatform(
        supportPath: supportDirectory.path,
      );
    });

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await MetadataDatabase().clearAll();
    });

    tearDownAll(() async {
      try {
        if (await supportDirectory.exists()) {
          await supportDirectory.delete(recursive: true);
        }
      } catch (_) {}
    });

    test('concurrent scanSystemMedia calls share one in-flight future and reset on completion', () async {
      final scanner = ScannerService(autoInitialize: false);
      addTearDown(scanner.dispose);

      final first = scanner.scanSystemMedia();
      final second = scanner.scanSystemMedia();
      expect(identical(first, second), isTrue);

      await Future.wait([first, second]);

      final third = scanner.scanSystemMedia();
      expect(identical(first, third), isFalse);
      await third;
    });

    test('checkPermissionStatus guards against duplicate and premature startup scanSystemMedia', () {
      final source = File('lib/player/scanner/scanner_service.dart').readAsStringSync();
      final start = source.indexOf(
        'Future<void> checkPermissionStatus({bool triggerSystemMediaScan = true}) async {',
      );
      expect(start, greaterThanOrEqualTo(0));
      final end = source.indexOf('/// Linux 专属', start);
      expect(end, greaterThan(start));

      final body = source.substring(start, end);
      expect(body.contains('triggerSystemMediaScan'), isTrue);
      expect(body.contains('_systemMediaFolder == null'), isTrue);
      expect(body.contains('_scanSystemMediaInFlight == null'), isTrue);

      final initStart = source.indexOf('Future<void> _init() async {');
      expect(initStart, greaterThanOrEqualTo(0));
      final initEnd = source.indexOf('void _setupMediaObserver()', initStart);
      expect(initEnd, greaterThan(initStart));
      final initBody = source.substring(initStart, initEnd);
      expect(
        initBody.contains('checkPermissionStatus(triggerSystemMediaScan: false)'),
        isTrue,
      );
      expect(
        initBody.contains('const Duration(milliseconds: 1200)'),
        isTrue,
      );
    });
  });
}
