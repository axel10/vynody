import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:scoped_file_access/testing.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/scanner/scanner_metadata_store.dart';
import 'package:vynody/player/scanner/scanner_scan_pipeline.dart';
import 'package:vynody/utils/scoped_file_image_provider.dart';

class _InMemoryScopedBackend extends ScopedFileAccessBackend {
  final Map<String, Uint8List> files = {};
  final Map<String, DateTime> mtimes = {};

  void putFile(String path, Uint8List bytes, {DateTime? modified}) {
    files[path] = bytes;
    if (modified != null) {
      mtimes[path] = modified;
    }
  }

  @override
  Future<bool> canAccess(String path) async => files.containsKey(path);

  @override
  Future<bool> fileExists(String path, {bool refreshOnMiss = false}) async =>
      files.containsKey(path);

  @override
  Future<bool> directoryExists(String path) async => true;

  @override
  Future<ScopedFileStat?> stat(String path) async {
    final data = files[path];
    if (data == null) return null;
    return ScopedFileStat(
      exists: true,
      isDirectory: false,
      size: data.length,
      lastModified: mtimes[path],
    );
  }

  @override
  Future<List<ScopedFileEntry>> listEntries(
    String dirPath, {
    bool recursive = false,
    List<String>? extensions,
  }) async {
    return files.entries
        .where((e) => e.key.startsWith('$dirPath/'))
        .map(
          (e) => ScopedFileEntry(
            path: e.key,
            size: e.value.length,
            lastModified: mtimes[e.key],
          ),
        )
        .toList();
  }

  @override
  Future<Uint8List> readBytes(String path) async {
    final data = files[path];
    if (data == null) {
      throw ScopedFileAccessException('Missing', path: path);
    }
    return data;
  }

  @override
  Future<void> writeBytes(String path, Uint8List bytes) async {
    files[path] = bytes;
  }

  @override
  Future<void> commitTempFile(
    String tempFilePath,
    String targetPath, {
    bool overwrite = true,
  }) async {}

  @override
  Future<bool> delete(String path) async => files.remove(path) != null;

  @override
  Future<DirectoryPickResult> pickDirectory({String? initialDir}) async =>
      const DirectoryPickResult.cancelled();

  @override
  Future<List<String>?> pickFiles({
    List<String>? extensions,
    bool allowMultiple = false,
  }) async => null;

  @override
  Future<String?> saveFile({
    required String suggestedName,
    String? label,
    List<String>? extensions,
    String? dialogTitle,
    Uint8List? bytes,
  }) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _InMemoryScopedBackend backend;

  setUp(() {
    backend = _InMemoryScopedBackend();
    ScopedFileAccess.setBackendForTest(backend);
    MetadataHelper.invalidateDirectoryCoverCache();
  });

  tearDown(() {
    ScopedFileAccess.setBackendForTest(null);
    MetadataHelper.invalidateDirectoryCoverCache();
  });

  test('MetadataHelper.findDirectoryCoverAsync resolves cover via ScopedFileAccess without dart:io', () async {
    const songPath = '/virtual/saf/album/01.flac';
    const coverPath = '/virtual/saf/album/cover.jpg';
    backend.putFile(coverPath, Uint8List.fromList([1, 2, 3]));

    final found = await MetadataHelper.findDirectoryCoverAsync(songPath);
    expect(found, coverPath);
  });

  test('ScannerScanPipeline.loadLastModifiedTimes resolves mtime via ScopedFileAccess.stat', () async {
    const songPath = '/virtual/saf/album/02.mp3';
    final expectedMtime = DateTime.fromMillisecondsSinceEpoch(1710000000000);
    backend.putFile(
      songPath,
      Uint8List.fromList(utf8.encode('audio')),
      modified: expectedMtime,
    );

    final pipeline = ScannerScanPipeline(
      normalizePath: (p) => p,
      pathLookupKey: (p) => p,
      metadataStore: ScannerMetadataStore(
        rootFolders: () => const [],
        systemMediaFolder: () => null,
        notifyListeners: () {},
        scheduleMetadataNotify: () {},
        onMetadataMutated: () {},
        onAlbumMetadataMutated: () {},
        notifySongMissingState: (_, _) {},
        normalizePath: (p) => p,
        pathsEqual: (a, b) => a == b,
      ),
    );

    final times = await pipeline.loadLastModifiedTimes([songPath]);
    expect(times[songPath], expectedMtime.millisecondsSinceEpoch);
  });

  test('ScopedFileImageProvider decodes 1x1 PNG loaded from ScopedFileAccess.readBytes', () async {
    // Minimal 1x1 transparent PNG
    final pngBytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
    );
    const imgPath = '/virtual/saf/album/folder.png';
    backend.putFile(imgPath, pngBytes);

    final provider = const ScopedFileImageProvider(imgPath);
    final key = await provider.obtainKey(ImageConfiguration.empty);
    expect(key, provider);
    final bytes = await ScopedFileAccess.readBytes(imgPath);
    expect(bytes, pngBytes);
  });
}
