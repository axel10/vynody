import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/models/music_folder.dart';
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

  group('ScannerService empty root cleanup', () {
    late Directory supportDirectory;

    setUpAll(() async {
      supportDirectory = await Directory.systemTemp.createTemp(
        'scanner_empty_root_rescan_test_',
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

    test(
      'scan clears stale folder stats and entries when root directory becomes empty',
      () async {
        final rootDir = await Directory.systemTemp.createTemp('empty_root_scan_');
        addTearDown(() async {
          if (await rootDir.exists()) {
            await rootDir.delete(recursive: true);
          }
        });

        await MetadataDatabase().batchWriteFolderStats([
          FolderStatsSnapshot(
            folderPath: rootDir.path,
            rootPath: rootDir.path,
            songCount: 14,
            totalDurationMs: 140000,
          ),
        ]);

        final scanner = ScannerService(autoInitialize: false);
        addTearDown(scanner.dispose);

        await scanner.addRootPath(rootDir.path);
        // Load seeded folder_entries into _folderSongCounts via loadFromCache-style init,
        // or verify after scan() that stale stats are wiped.
        await scanner.scan(clearScannedRoots: false);

        final rootFolder = scanner.rootFolders.firstWhere(
          (f) => f.path == rootDir.path,
          orElse: () => MusicFolder(path: rootDir.path, name: 'zips'),
        );
        expect(scanner.getSongCountForFolder(rootFolder), 0);
        expect(scanner.getSongDurationForFolder(rootFolder), 0);
        expect(scanner.getRepresentativeSongForFolder(rootFolder), isNull);

        final entries = await MetadataDatabase().loadAllFolderEntries();
        expect(
          entries.where((e) => e.rootPath == rootDir.path || e.folderPath == rootDir.path),
          isEmpty,
        );
      },
    );

    test(
      'loadRootFolderSongs clears stale folder stats when database has no songs',
      () async {
        final rootDir = await Directory.systemTemp.createTemp('empty_root_load_');
        addTearDown(() async {
          if (await rootDir.exists()) {
            await rootDir.delete(recursive: true);
          }
        });

        await MetadataDatabase().batchWriteFolderStats([
          FolderStatsSnapshot(
            folderPath: rootDir.path,
            rootPath: rootDir.path,
            songCount: 14,
            totalDurationMs: 140000,
          ),
        ]);

        final scanner = ScannerService(autoInitialize: false);
        addTearDown(scanner.dispose);

        await scanner.addRootPath(rootDir.path);
        await scanner.loadRootFolderSongs(rootDir.path);

        final rootFolder = MusicFolder(path: rootDir.path, name: 'zips');
        expect(scanner.getSongCountForFolder(rootFolder), 0);
        expect(scanner.getSongDurationForFolder(rootFolder), 0);

        final entries = await MetadataDatabase().loadAllFolderEntries();
        expect(
          entries.where((e) => e.rootPath == rootDir.path || e.folderPath == rootDir.path),
          isEmpty,
        );
      },
    );
  });
}
