import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';

class ScannerPathUtils {
  static bool isPlatformMediaUri(String path) =>
      path.startsWith('ipod-library://') || path.startsWith('content://');
  static bool isLikelyPackagedWindowsApp() {
    if (!Platform.isWindows) return false;
    try {
      final executablePath = Platform.resolvedExecutable.replaceAll('/', r'\');
      return executablePath.toLowerCase().contains(r'\windowsapps\');
    } catch (_) {
      return false;
    }
  }

  static String normalizePath(String path) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return trimmed;
    if (RemoteMediaResolver.isRemoteUri(trimmed) ||
        isPlatformMediaUri(trimmed)) {
      return trimmed;
    }

    if (Platform.isWindows) {
      if (!trimmed.contains('/') &&
          !trimmed.contains(r'\.\') &&
          !trimmed.contains(r'\..\') &&
          !trimmed.startsWith(r'.\') &&
          !trimmed.startsWith(r'..\')) {
        var s = trimmed;
        if (s.length > 3 && s.endsWith(r'\')) {
          s = s.substring(0, s.length - 1);
        }
        return s;
      }
      var normalized = p.normalize(trimmed).replaceAll('/', r'\');
      if (normalized.length > 3 && normalized.endsWith(r'\')) {
        normalized = normalized.substring(0, normalized.length - 1);
      }
      return normalized;
    } else {
      String result;
      if (!trimmed.contains('//') &&
          !trimmed.contains('/./') &&
          !trimmed.contains('/../') &&
          !trimmed.startsWith('./') &&
          !trimmed.startsWith('../')) {
        var s = trimmed;
        if (s.length > 1 && s.endsWith('/')) {
          s = s.substring(0, s.length - 1);
        }
        result = s;
      } else {
        var normalized = p.normalize(trimmed);
        if (normalized.length > 1 && normalized.endsWith('/')) {
          normalized = normalized.substring(0, normalized.length - 1);
        }
        result = normalized;
      }
      if ((Platform.isIOS || Platform.isMacOS) && result.startsWith('/private/var/')) {
        result = result.substring('/private'.length);
      }
      return result;
    }
  }

  static String normalizeLyricCacheKey(String? rawKey) {
    if (rawKey == null) return '';
    var key = rawKey.trim();
    if (key.isEmpty) return '';
    if (key.contains('|')) {
      key = key.split('|').first.trim();
    }
    if (key.startsWith('subsonic://') ||
        key.startsWith('webdav://') ||
        key.startsWith('smb://') ||
        key.startsWith('jellyfin://') ||
        key.startsWith('emby://') ||
        key.startsWith('http://') ||
        key.startsWith('https://')) {
      return key;
    }
    return normalizePath(key);
  }

  static String pathLookupKey(String path) {
    final normalized = normalizePath(path);
    return Platform.isWindows ? normalized.toLowerCase() : normalized;
  }

  static List<String> normalizeDeclaredRootPaths(Iterable<String> paths) {
    final normalizedPaths = paths
        .map(normalizePath)
        .where((path) => path.isNotEmpty)
        .toList();

    final result = <String>[];
    for (final path in normalizedPaths) {
      if (result.any((existing) => pathsEqual(existing, path))) {
        continue;
      }
      result.add(path);
    }

    return result;
  }

  static List<String> computeScanRoots(Iterable<String> paths) {
    final normalizedPaths = normalizeDeclaredRootPaths(paths);
    normalizedPaths.sort((a, b) => a.length.compareTo(b.length));

    final result = <String>[];
    for (final path in normalizedPaths) {
      if (result.any((existing) => pathContains(existing, path))) {
        continue;
      }
      result.add(path);
    }

    return result;
  }

  static bool pathsEqual(String left, String right) {
    if (identical(left, right) || left == right) return true;
    if (Platform.isWindows &&
        left.length == right.length &&
        left.toLowerCase() == right.toLowerCase()) {
      return true;
    }
    final normalizedLeft = normalizePath(left);
    final normalizedRight = normalizePath(right);
    if (identical(normalizedLeft, normalizedRight) ||
        normalizedLeft == normalizedRight) {
      return true;
    }
    if (Platform.isWindows) {
      return normalizedLeft.length == normalizedRight.length &&
          normalizedLeft.toLowerCase() == normalizedRight.toLowerCase();
    }
    return false;
  }

  static bool isNormalizedPathWithinOrEqual(
    String normalizedParent,
    String normalizedChild,
  ) {
    if (identical(normalizedParent, normalizedChild) ||
        normalizedParent == normalizedChild) {
      return true;
    }
    if (normalizedParent.isEmpty || normalizedChild.isEmpty) {
      return false;
    }

    if (Platform.isWindows) {
      final pLower = normalizedParent.toLowerCase();
      final cLower = normalizedChild.toLowerCase();
      if (pLower == cLower) return true;
      if (cLower.length <= pLower.length) return false;

      if (pLower.endsWith(r'\') || pLower.endsWith('/')) {
        if (cLower.startsWith(pLower)) return true;
      } else {
        if (cLower.startsWith(pLower)) {
          final nextChar = cLower[pLower.length];
          if (nextChar == r'\' || nextChar == '/') return true;
        }
      }
      return p.isWithin(pLower, cLower);
    } else {
      if (normalizedChild.length <= normalizedParent.length) return false;
      if (normalizedParent == '/') {
        return normalizedChild.startsWith('/');
      }
      if (normalizedParent.endsWith('/')) {
        if (normalizedChild.startsWith(normalizedParent)) return true;
      } else {
        if (normalizedChild.startsWith(normalizedParent)) {
          final nextChar = normalizedChild[normalizedParent.length];
          if (nextChar == '/') return true;
        }
      }
      return p.isWithin(normalizedParent, normalizedChild);
    }
  }

  static bool pathContains(String parent, String child) {
    if (identical(parent, child) || parent == child) return true;
    final normalizedParent = normalizePath(parent);
    final normalizedChild = normalizePath(child);
    return isNormalizedPathWithinOrEqual(normalizedParent, normalizedChild);
  }

  static String displayNameForPath(String path) {
    final normalizedPath = normalizePath(path);
    final basename = p.basename(normalizedPath);
    if (basename.isNotEmpty) return basename;

    if (Platform.isWindows) {
      var drive = p.rootPrefix(normalizedPath);
      if (drive.endsWith(r'\') || drive.endsWith('/')) {
        drive = drive.substring(0, drive.length - 1);
      }
      if (drive.isNotEmpty) return drive;
    }

    return normalizedPath;
  }

  static String cleanDisplayPath(String path) {
    var cleaned = normalizePath(path);
    if (Platform.isIOS) {
      // Clean AppGroup path: /private/var/mobile/Containers/Shared/AppGroup/UUID/ -> AppGroup/
      cleaned = cleaned.replaceFirst(
        RegExp(r'^/(private/)?var/mobile/Containers/Shared/AppGroup/[^/]+/'),
        'AppGroup/',
      );
      // Clean Application Documents path: /private/var/mobile/Containers/Data/Application/UUID/Documents/ -> Documents/
      cleaned = cleaned.replaceFirst(
        RegExp(r'^/(private/)?var/mobile/Containers/Data/Application/[^/]+/Documents/'),
        'Documents/',
      );
      // Clean Application Library path: /private/var/mobile/Containers/Data/Application/UUID/Library/ -> Library/
      cleaned = cleaned.replaceFirst(
        RegExp(r'^/(private/)?var/mobile/Containers/Data/Application/[^/]+/Library/'),
        'Library/',
      );
      // Clean general Containers path: /private/var/mobile/Containers/Type/UUID/ -> Container/
      cleaned = cleaned.replaceFirst(
        RegExp(r'^/(private/)?var/mobile/Containers/[^/]+/[^/]+/'),
        'Container/',
      );
    }
    return cleaned;
  }

  static String? _currentIosDocDir;
  static String? _currentIosLibDir;

  static String? get docDir => _currentIosDocDir;
  static String? get libDir => _currentIosLibDir;



  static final Set<String> _externalRoots = <String>{};

  static void setExternalRoots(Iterable<String> roots) {
    _externalRoots
      ..clear()
      ..addAll(roots.map(normalizePath).where((r) => r.isNotEmpty));
    ScopedFileAccess.configureSandbox(externalRoots: roots);
  }

  static bool isWithinExternalRoot(String path) {
    if (path.isEmpty || _externalRoots.isEmpty) return false;
    final normalized = normalizePath(path);
    for (final root in _externalRoots) {
      if (pathsEqual(root, normalized) || pathContains(root, normalized)) {
        return true;
      }
    }
    return false;
  }

  static void setIosSandboxDirs({
    String? docDir,
    String? libDir,
    Iterable<String>? externalRoots,
    Iterable<String>? historicalSandboxUuids,
  }) {
    if (docDir != null) _currentIosDocDir = normalizePath(docDir);
    if (libDir != null) _currentIosLibDir = normalizePath(libDir);
    ScopedFileAccess.configureSandbox(
      docDir: docDir,
      libDir: libDir,
      externalRoots: externalRoots,
      historicalSandboxUuids: historicalSandboxUuids,
    );
  }

  /// Resolves an iOS / macOS sandbox path that may contain a stale container UUID
  /// to the current application container directory.
  static String resolveIosSandboxPath(String path) {
    if (!Platform.isIOS && !Platform.isMacOS) return path;
    return ScopedFileAccess.resolvePathSync(path);
  }

  /// Checks if a path belongs to the current iOS/macOS application sandbox.
  static bool isSandboxInternalPath(String path) {
    if (!Platform.isIOS && !Platform.isMacOS) return false;
    return ScopedFileAccess.isAppPrivatePath(path);
  }

  static const Set<String> _windowsProtectedDirectoryNames = {
    r'$recycle.bin',
    'system volume information',
  };

  /// Checks if any segment of [path] (or segments relative to [rootPath])
  /// represents a hidden directory/file (starts with '.') or a system/trash directory.
  static bool isHiddenOrExcludedPath(String path, {String? rootPath}) {
    final lower = path.toLowerCase();
    if (lower.contains('/.trash/') ||
        lower.contains(r'\.trash\') ||
        lower.contains('/.trashes/') ||
        lower.contains(r'\.trashes\') ||
        lower.contains('/.trash-') ||
        lower.contains(r'\.trash-')) {
      return true;
    }

    String relative;
    if (rootPath != null && rootPath.isNotEmpty) {
      try {
        final normalizedRoot = normalizePath(rootPath);
        final normalizedFile = normalizePath(path);
        if (p.isWithin(normalizedRoot, normalizedFile)) {
          relative = p.relative(normalizedFile, from: normalizedRoot);
        } else {
          final rel = p.relative(path, from: rootPath);
          relative = rel.startsWith('..') ? p.basename(path) : rel;
        }
      } catch (_) {
        relative = p.basename(path);
      }
    } else {
      relative = p.basename(path);
    }

    final segments = p.split(relative);
    for (final segment in segments) {
      if (segment.isEmpty || segment == '.' || segment == '..') continue;
      if (segment.startsWith('.')) {
        return true;
      }
      if (Platform.isWindows &&
          _windowsProtectedDirectoryNames.contains(segment.toLowerCase())) {
        return true;
      }
    }
    return false;
  }
}

