import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:scoped_file_access/scoped_file_access.dart';

import 'package:vynody/models/music_folder.dart';
import 'package:vynody/player/metadata/artwork_resolver.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/metadata/thumbnail_scheduler.dart';
import 'package:vynody/player/audio/playback_session_manager.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';

class ScannerMetadataStore {
  ScannerMetadataStore({
    required Iterable<MusicFolder> Function() rootFolders,
    required MusicFolder? Function() systemMediaFolder,
    required void Function() notifyListeners,
    required void Function() scheduleMetadataNotify,
    required void Function() onMetadataMutated,
    required void Function() onAlbumMetadataMutated,
    required void Function(String path, bool isMissing) notifySongMissingState,
    required String Function(String path) normalizePath,
    required bool Function(String left, String right) pathsEqual,
    void Function(String path, String thumbnailPath)? onThumbnailUpdated,
    void Function(List<String> removedPaths)? onVisibleTreeSongsRemoved,
  }) : _rootFolders = rootFolders,
       _systemMediaFolder = systemMediaFolder,
       _notifyListeners = notifyListeners,
       _scheduleMetadataNotify = scheduleMetadataNotify,
       _onMetadataMutated = onMetadataMutated,
       _onAlbumMetadataMutated = onAlbumMetadataMutated,
       _notifySongMissingState = notifySongMissingState,
       _normalizePath = normalizePath,
       _pathsEqual = pathsEqual,
       _onThumbnailUpdated = onThumbnailUpdated,
       _onVisibleTreeSongsRemoved = onVisibleTreeSongsRemoved;

  final Iterable<MusicFolder> Function() _rootFolders;
  final MusicFolder? Function() _systemMediaFolder;
  final void Function() _notifyListeners;
  final void Function() _scheduleMetadataNotify;
  final void Function() _onMetadataMutated;
  final void Function() _onAlbumMetadataMutated;
  final void Function(String path, bool isMissing) _notifySongMissingState;
  final String Function(String path) _normalizePath;
  final bool Function(String left, String right) _pathsEqual;
  final void Function(String path, String thumbnailPath)? _onThumbnailUpdated;

  /// 就地删歌后通知宿主：这些路径已从可见树里移除，需要重算受影响目录的统计。
  ///
  /// 这条路径不经过 `_upsertScannedRootFolder`（那是整根重建才走的），所以
  /// 宿主要自己补一次落盘调度，否则 `folder_entries` 里的数字会一直停在删歌前。
  final void Function(List<String> removedPaths)? _onVisibleTreeSongsRemoved;

  final Map<String, SongMetadata> _metadataMap = {};

  Map<String, SongMetadata> get metadataMap => _metadataMap;

  SongMetadata? getMetadata(String path) {
    final direct = _metadataMap[path];
    if (direct != null) return direct;
    final resolved = ScannerPathUtils.resolveIosSandboxPath(path);
    if (resolved != path) {
      return _metadataMap[resolved];
    }
    return null;
  }

  void replaceAllMetadata(Iterable<SongMetadata> metadataList) {
    _metadataMap
      ..clear()
      ..addEntries(
        metadataList.map(
          (metadata) => MapEntry(
            metadata.path,
            metadata.copyWith(
              waveformBlob: null,
              sourceFlags: metadata.sourceFlags,
            ),
          ),
        ),
      );
    _onMetadataMutated();
    _onAlbumMetadataMutated();
  }

  bool _albumRelevantMetadataChanged(
    SongMetadata? previous,
    SongMetadata next,
  ) {
    if (previous == null) {
      return true;
    }

    return previous.title != next.title ||
        previous.album != next.album ||
        previous.artist != next.artist ||
        previous.duration != next.duration ||
        previous.trackNumber != next.trackNumber;
  }

  void _logTiming(String label, Stopwatch stopwatch) {
    if (!kDebugMode) return;
    // debugPrint(
    //   '[ScannerMetadataStore][timing] $label ${stopwatch.elapsedMilliseconds} ms',
    // );
  }

  void cacheMetadata(SongMetadata metadata) {
    final existing = _metadataMap[metadata.path];
    final albumChanged = _albumRelevantMetadataChanged(existing, metadata);
    _metadataMap[metadata.path] = metadata.copyWith(
      waveformBlob: null,
      sourceFlags: _mergeSourceFlags(
        existing?.sourceFlags,
        metadata.sourceFlags,
      ),
    );
    _onMetadataMutated();
    if (albumChanged) {
      _onAlbumMetadataMutated();
    }
  }

  void cacheMetadataBatch(Iterable<SongMetadata> items) {
    if (items.isEmpty) return;
    var anyAlbumChanged = false;
    for (final metadata in items) {
      final existing = _metadataMap[metadata.path];
      if (!anyAlbumChanged && _albumRelevantMetadataChanged(existing, metadata)) {
        anyAlbumChanged = true;
      }
      _metadataMap[metadata.path] = metadata.copyWith(
        waveformBlob: null,
        sourceFlags: _mergeSourceFlags(
          existing?.sourceFlags,
          metadata.sourceFlags,
        ),
      );
    }
    _onMetadataMutated();
    if (anyAlbumChanged) {
      _onAlbumMetadataMutated();
    }
  }

  void clear() {
    _metadataMap.clear();
    _onMetadataMutated();
    _onAlbumMetadataMutated();
  }

  Future<void> loadMetadataForPath(String path) async {
    final stopwatch = Stopwatch()..start();
    if (!await ScopedFileAccess.fileExists(path)) {
      await purgeMissingSongPath(path);
      stopwatch.stop();
      _logTiming('loadMetadataForPath missing($path)', stopwatch);
      return;
    }

    final cached = _metadataMap[path];
    if (cached != null) {
      return;
    }

    final db = MetadataDatabase();
    SongMetadata? metadata = await db.getSongMetadata(path);
    final result = metadata == null
        ? await MetadataHelper.processMetadata(path, generateThumbnail: false)
        : null;
    metadata ??= result?.$1;

    if (metadata != null) {
      final mergedMetadata = metadata.copyWith(
        sourceFlags: _mergeSourceFlags(
          _metadataMap[path]?.sourceFlags,
          metadata.sourceFlags,
        ),
      );
      final albumChanged = _albumRelevantMetadataChanged(
        _metadataMap[path],
        mergedMetadata,
      );
      _metadataMap[path] = mergedMetadata;
      _onMetadataMutated();
      if (albumChanged) {
        _onAlbumMetadataMutated();
      }
      _notifyListeners();
    }
    stopwatch.stop();
    _logTiming('loadMetadataForPath($path)', stopwatch);
  }

  final Set<String> _thumbnailsInFlight = {};

  Future<void> loadThumbnailForPath(String path) async {
    final cached = _metadataMap[path];
    if (cached != null && (cached.thumbnailPath?.isNotEmpty ?? false)) {
      return;
    }
    if (!_thumbnailsInFlight.add(path)) {
      return;
    }

    // 名额与浏览侧（ArtworkResolver）共用，见 ThumbnailScheduler 的说明：
    // 两侧各自计数时，扫描中浏览专辑页会叠成两份并发。
    final remote = ThumbnailScheduler.isRemote(path);
    await ThumbnailScheduler.instance.acquire(
      remote: remote,
      priority: ThumbnailScheduler.backgroundPriority,
    );

    try {
      final stopwatch = Stopwatch()..start();
      if (!await PlaybackSessionManager.songExists(path)) {
        await purgeMissingSongPath(path);
        stopwatch.stop();
        _logTiming('loadThumbnailForPath missing($path)', stopwatch);
        return;
      }

      final db = MetadataDatabase();
      SongMetadata? metadata = await db.getSongMetadata(path);
      if (metadata == null || (metadata.thumbnailPath?.isEmpty ?? true)) {
        final result = await MetadataHelper.processMetadata(
          path,
          generateThumbnail: true,
        );
        metadata = result?.$1 ?? metadata;
      }

      if (metadata != null) {
        final previousThumbnail = _metadataMap[path]?.thumbnailPath;
        final mergedMetadata = metadata.copyWith(
          sourceFlags: _mergeSourceFlags(
            _metadataMap[path]?.sourceFlags,
            metadata.sourceFlags,
          ),
        );
        final albumChanged = _albumRelevantMetadataChanged(
          _metadataMap[path],
          mergedMetadata,
        );
        final newlyGeneratedThumbnail =
            (mergedMetadata.thumbnailPath?.isNotEmpty ?? false) &&
            mergedMetadata.thumbnailPath != previousThumbnail;

        _metadataMap[path] = mergedMetadata;
        _onMetadataMutated();
        if (albumChanged) {
          _onAlbumMetadataMutated();
        }
        if (newlyGeneratedThumbnail) {
          _onThumbnailUpdated?.call(path, mergedMetadata.thumbnailPath!);
        }
        _scheduleMetadataNotify();
      }
      stopwatch.stop();
      _logTiming('loadThumbnailForPath($path)', stopwatch);
    } finally {
      _thumbnailsInFlight.remove(path);
      ThumbnailScheduler.instance.release(remote: remote);
    }
  }

  void updateMetadataForPath(
    SongMetadata metadata, {
    Uint8List? artworkBytes,
    bool notify = true,
    bool syncTree = true,
  }) {
    final existing = _metadataMap[metadata.path];
    final isArtworkCleared = artworkBytes != null && artworkBytes.isEmpty;
    if (artworkBytes != null) {
      ArtworkResolver.invalidateCacheForPath(metadata.path);
    }
    final mergedMetadata = metadata.copyWith(
      thumbnailPath: isArtworkCleared ? null : (metadata.thumbnailPath ?? existing?.thumbnailPath),
      artworkPath: isArtworkCleared ? null : (metadata.artworkPath ?? existing?.artworkPath),
      artworkWidth: isArtworkCleared ? null : (metadata.artworkWidth ?? existing?.artworkWidth),
      artworkHeight: isArtworkCleared ? null : (metadata.artworkHeight ?? existing?.artworkHeight),
      sourceFlags: _mergeSourceFlags(
        existing?.sourceFlags,
        metadata.sourceFlags,
      ),
      themeColorsBlob: isArtworkCleared ? null : (metadata.themeColorsBlob ?? existing?.themeColorsBlob),
      waveformBlob: null,
    );
    final albumChanged = _albumRelevantMetadataChanged(
      existing,
      mergedMetadata,
    );
    _metadataMap[metadata.path] = mergedMetadata;
    _onMetadataMutated();
    if (albumChanged) {
      _onAlbumMetadataMutated();
    }

    final isRemote = metadata.path.startsWith('webdav://') ||
        metadata.path.startsWith('subsonic://') ||
        metadata.path.startsWith('jellyfin://') ||
        metadata.path.startsWith('emby://') ||
        metadata.path.startsWith('smb://') ||
        metadata.path.startsWith('http://') ||
        metadata.path.startsWith('https://');

    if (syncTree && !isRemote) {
      for (final root in _rootFolders()) {
        _updateMusicFileInFolder(
          root,
          mergedMetadata,
          artworkBytes: artworkBytes,
        );
      }
      final systemFolder = _systemMediaFolder();
      if (systemFolder != null) {
        _updateMusicFileInFolder(
          systemFolder,
          mergedMetadata,
          artworkBytes: artworkBytes,
        );
      }
    }

    if (notify) {
      _notifyListeners();
    } else {
      _scheduleMetadataNotify();
    }
  }

  String _pathLookupKey(String path) {
    final normalized = _normalizePath(path);
    return Platform.isWindows ? normalized.toLowerCase() : normalized;
  }

  Future<void> purgeMissingSongPaths(Iterable<String> paths) async {
    final normalizedTargets = paths
        .map(_normalizePath)
        .where((path) => path.isNotEmpty)
        .toList(growable: false);
    if (normalizedTargets.isEmpty) return;

    for (final path in normalizedTargets) {
      _notifySongMissingState(path, true);
      await MetadataDatabase().deleteSongByPath(path);
    }
    _removeMetadataForPaths(normalizedTargets);
    _notifyListeners();
  }

  Future<void> purgeMissingSongPath(String path) async {
    await purgeMissingSongPaths([path]);
  }

  void deleteMissingFromCache(
    Iterable<String> paths, {
    bool updateVisibleTrees = true,
  }) {
    _removeMetadataForPaths(paths, updateVisibleTrees: updateVisibleTrees);
  }

  void removeMetadataForPath(String path) {
    _removeMetadataForPaths([path]);
  }

  void clearWaveformForPath(String path) {
    final existing = _metadataMap[path];
    if (existing == null) return;
    _metadataMap[path] = existing.copyWith(waveformBlob: null);
    _onMetadataMutated();
  }

  bool containsPath(String path) {
    return _metadataMap.containsKey(path);
  }

  int? _mergeSourceFlags(int? existing, int? incoming) {
    if (incoming == null) return existing;
    if (existing == null) return incoming;
    return existing | incoming;
  }

  void _removeMetadataForPaths(
    Iterable<String> paths, {
    bool updateVisibleTrees = true,
  }) {
    final normalizedTargets = paths
        .map(_normalizePath)
        .where((path) => path.isNotEmpty)
        .toList(growable: false);
    if (normalizedTargets.isEmpty || _metadataMap.isEmpty) {
      return;
    }

    if (updateVisibleTrees) {
      _removePathsFromVisibleTrees(normalizedTargets);
    }

    final targetLookup = normalizedTargets.map(_pathLookupKey).toSet();
    final beforeLength = _metadataMap.length;
    _metadataMap.removeWhere((key, _) {
      return targetLookup.contains(_pathLookupKey(key));
    });

    if (_metadataMap.length != beforeLength) {
      final removedCount = beforeLength - _metadataMap.length;
      if (removedCount > 5) {
        debugPrint(
          '[ScannerDiag] _removeMetadataForPaths removed=$removedCount '
          'remaining=${_metadataMap.length} updateVisibleTrees=$updateVisibleTrees',
        );
      }
      _onMetadataMutated();
      _onAlbumMetadataMutated();
    }
  }

  void _removePathsFromVisibleTrees(Iterable<String> paths) {
    final normalizedPaths = paths.toList(growable: false);
    final targetLookup = normalizedPaths.map(_pathLookupKey).toSet();
    if (targetLookup.isEmpty) return;

    var removedAny = false;
    for (final root in _rootFolders()) {
      if (_removeSongsFromFolder(root, targetLookup)) {
        removedAny = true;
      }
    }
    final systemFolder = _systemMediaFolder();
    if (systemFolder != null) {
      if (_removeSongsFromFolder(systemFolder, targetLookup)) {
        removedAny = true;
      }
    }

    // 只有真的删掉了才通知：路径可能早就不在树里（重复删/树还没建），
    // 无差别通知会让宿主白跑一次整树落盘。
    if (removedAny) {
      _onVisibleTreeSongsRemoved?.call(normalizedPaths);
    }
  }

  /// 把一条元数据同步到目录树里的 `MusicFile`。
  ///
  /// 硬性规定：**目录树不放二进制列**。`themeColorsBlob` / `waveformBlob` /
  /// `artworkBytes` 在这里一律写死为 null，无论调用方（播放、改标签、存回文件）
  /// 传了什么。原因是树是会话级常驻对象（只有重扫才由 tree builder 重建），
  /// 每首歌各留一份封面（100KB~1MB）或波形（几 KB）会无上限累积，且 GC 收不回。
  /// 这三者都由 SQLite 持有：树上只留 `thumbnailPath` / `artworkPath` 这类引用，
  /// UI 需要时从 DB 读或按需生成，播放态（currentMusic / 队列）自己持有一份。
  ///
  /// [artworkBytes] 在这里只当「用户清空了封面」的哨兵（传空数组表示清空），
  /// 非空时一律忽略其内容。
  void _updateMusicFileInFolder(
    MusicFolder folder,
    SongMetadata metadata, {
    Uint8List? artworkBytes,
  }) {
    final isArtworkCleared = artworkBytes != null && artworkBytes.isEmpty;
    for (var i = 0; i < folder.files.length; i++) {
      final file = folder.files[i];
      if (_pathsEqual(file.path, metadata.path)) {
        folder.files[i] = file.copyWith(
          title: metadata.title,
          artist: metadata.artist,
          albumArtist: metadata.albumArtist,
          album: metadata.album,
          trackNumber: metadata.trackNumber,
          thumbnailPath: isArtworkCleared ? null : (metadata.thumbnailPath ?? file.thumbnailPath),
          artworkPath: isArtworkCleared ? null : (metadata.artworkPath ?? file.artworkPath),
          artworkWidth: isArtworkCleared ? null : (metadata.artworkWidth ?? file.artworkWidth),
          artworkHeight: isArtworkCleared ? null : (metadata.artworkHeight ?? file.artworkHeight),
          themeColorsBlob: null,
          waveformBlob: null,
          artworkBytes: null,
          lastModifiedTime: metadata.lastModifiedTime,
        );
      }
    }
    for (final subFolder in folder.subFolders) {
      _updateMusicFileInFolder(
        subFolder,
        metadata,
        artworkBytes: artworkBytes,
      );
    }
  }

  /// 从可见树里摘掉这些歌曲，返回是否真的删到了东西。
  bool _removeSongsFromFolder(MusicFolder folder, Set<String> targetLookup) {
    var removedAny = false;
    folder.files.removeWhere((file) {
      final hit = targetLookup.contains(_pathLookupKey(file.path));
      if (hit) {
        removedAny = true;
      }
      return hit;
    });
    folder.subFolders.removeWhere((subFolder) {
      if (_removeSongsFromFolder(subFolder, targetLookup)) {
        removedAny = true;
      }
      // 保持原语义：子目录空了就一并摘掉。
      return subFolder.isEmpty;
    });
    return removedAny;
  }
}
