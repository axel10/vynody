import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:scoped_file_access/scoped_file_access.dart';

import 'package:vynody/player/library/music_file_utils.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/scanner/scanner_scan_support.dart';

class ScannerDirectoryScanner {
  ScannerDirectoryScanner({
    required void Function(ScanProgressState scanState, String filePath)
    emitScanProgress,
  }) : _emitScanProgress = emitScanProgress;

  final void Function(ScanProgressState scanState, String filePath)
  _emitScanProgress;

  Future<List<ScanDiscoveredFile>> discoverMusicFiles(
    String path,
    ScanProgressState scanState, {
    bool Function()? shouldCancel,
  }) {
    return _discoverWithScopedAccess(
      path,
      scanState,
      recursive: true,
      shouldCancel: shouldCancel,
    );
  }

  Future<List<ScanDiscoveredFile>> discoverMusicFilesInDirectory(
    String path,
    ScanProgressState scanState, {
    bool Function()? shouldCancel,
  }) {
    return _discoverWithScopedAccess(
      path,
      scanState,
      recursive: false,
      shouldCancel: shouldCancel,
    );
  }

  Future<List<ScanDiscoveredFile>> _discoverWithScopedAccess(
    String path,
    ScanProgressState scanState, {
    required bool recursive,
    bool Function()? shouldCancel,
  }) async {
    debugPrint(
      '[ScannerDirectoryScanner] discover start recursive=$recursive path=$path',
    );
    final discoveredFiles = <ScanDiscoveredFile>[];
    try {
      await for (final entry in ScopedFileAccess.streamEntries(
        path,
        recursive: recursive,
        extensions: MusicFileUtils.supportedExtensionsWithoutDot,
      )) {
        if (shouldCancel?.call() ?? false) {
          debugPrint(
            '[ScannerDirectoryScanner] discovery cancelled '
            'path=$path discovered=${discoveredFiles.length}',
          );
          break;
        }
        if (_shouldSkipFile(entry.path, rootPath: path)) {
          continue;
        }
        discoveredFiles.add(
          ScanDiscoveredFile(
            path: entry.path,
            lastModifiedTime: entry.lastModified?.millisecondsSinceEpoch,
          ),
        );
        scanState.discoveredCount++;
        _emitScanProgress(scanState, entry.path);
      }
    } catch (e, st) {
      debugPrint(
        '[ScannerDirectoryScanner] discovery error path=$path: $e\n$st',
      );
    }
    debugPrint(
      '[ScannerDirectoryScanner] discover finished recursive=$recursive '
      'path=$path count=${discoveredFiles.length}',
    );
    return discoveredFiles;
  }
}

bool _shouldSkipFile(String path, {String? rootPath}) {
  if (ScannerPathUtils.isHiddenOrExcludedPath(path, rootPath: rootPath)) {
    return true;
  }
  if (MusicFileUtils.isAppleDoubleFilePath(path)) {
    return true;
  }
  return false;
}
