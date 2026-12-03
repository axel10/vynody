/// 播放队列后台处理器
///
/// 负责在后台异步处理播放列表中的歌曲。
/// 包括：解析元数据、从封面提取配色方案、生成全曲波形图等耗时操作，不干扰主线程播放。
library;

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:audio_core/audio_core.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/metadata/artwork_constants.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/settings/theme_color_helper.dart';
import 'package:vynody/player/settings/track_artwork_theme_service.dart';
import 'package:vynody/player/audio/waveform_service.dart';
import 'package:path/path.dart' as p;
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/clients/webdav_client.dart';
import 'package:vynody/player/remote/services/webdav_metadata_helper.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/utils/memory_trace.dart';

/// Handles background processing of the playback queue (waveforms, colors, etc.)
class PlaybackQueueProcessor {
  final MetadataDatabase db;
  final AudioCoreController player;
  final SettingsService settingsService;
  final WaveformService waveformService;
  final Future<RemoteMediaResolver?> Function()? remoteMediaResolverGetter;

  /// 这条曲目的波形是否已由播放侧（`AudioService._refreshCurrentWaveform`）在解码。
  ///
  /// 起播瞬间两路会同时盯上当前曲：播放侧要立刻出图，这里要补队列。同一文件
  /// 两份整解码并发会互相抢 IO（外接盘上尤其明显），把后续曲目的预热整体推后。
  final bool Function(String path)? isWaveformReading;

  int _currentProcessId = 0;
  bool _isProcessing = false;
  bool _isPaused = false;
  bool _disposed = false;
  bool get isProcessing => _isProcessing;
  bool get isPaused => _isPaused;

  PlaybackQueueProcessor({
    required this.db,
    required this.player,
    required this.settingsService,
    required this.waveformService,
    this.isWaveformReading,
    this.remoteMediaResolverGetter,
  });

  void pause() {
    _isPaused = true;
    debugPrint('PlaybackQueueProcessor: Paused background processing.');
  }

  void resume() {
    _isPaused = false;
    debugPrint('PlaybackQueueProcessor: Resumed background processing.');
  }

  Future<void> _waitUntilResumed() async {
    while (_isPaused && !_disposed) {
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  Future<bool> _isSongAccessible(MusicFile song, bool isRemote) async {
    if (song.isMissing || song.path.isEmpty) return false;
    if (isRemote || MetadataHelper.isPlatformMediaUri(song.path)) return true;
    return ScopedFileAccess.fileExists(song.path);
  }

  /// Checks if a song already has all required background data (waveform, colors).
  Future<bool> isSongReady(String path) async {
    final existing = await db.getSongMetadata(path);
    if (existing == null) return false;

    final bool showWaveform = settingsService.isWaveformProgressBarEnabled;
    final bool needsWaveform =
        showWaveform && !await waveformService.hasCachedWaveform(path);
    final bool needsThemeColor = existing.themeColorsBlob == null;

    return !needsWaveform && !needsThemeColor;
  }

  Future<void> processQueue({
    required List<MusicFile> playlist,
    required String? currentFilePath,
    required Function(String path, Map<String, dynamic> updates) onUpdate,
    bool isBackground = false,
  }) async {
    if (_disposed) return;
    final artworkThemeService = TrackArtworkThemeService(db: db);
    // If already processing, we signal to stop the current one and start fresh with new priority
    _currentProcessId++;
    final int myId = _currentProcessId;
    MemoryTrace.snapshot(
      'queueProcessor:start',
      details: <String, Object?>{
        'id': myId,
        'playlist': playlist.length,
        'current': currentFilePath ?? '-',
      },
    );

    if (_isProcessing) {
      debugPrint('Signaling background processor to re-prioritize');
    }

    _isProcessing = true;

    try {
      debugPrint('Starting background queue processing (ID: $myId)');

      // 1. Sort the processing list to prioritize current and upcoming songs
      final List<MusicFile> sortedList = List.from(playlist);
      int currentIndex = -1;
      final Set<String> dbPriorityPaths = <String>{};

      if (currentFilePath != null) {
        if (_disposed) return;
        currentIndex = playlist.indexWhere((s) => s.path == currentFilePath);
        if (currentIndex != -1) {
          final Set<String> processed = <String>{};
          final List<MusicFile> prioritized = <MusicFile>[];

          void addIfUnique(int index) {
            final idx = index % playlist.length;
            final song = playlist[idx < 0 ? idx + playlist.length : idx];
            if (processed.add(song.path)) {
              prioritized.add(song);
            }
          }

          // DB check & calculate range: current, prev 2, next 3
          // This range is what we calculate and store in DB
          for (int i = 0; i <= 3; i++) {
            addIfUnique(currentIndex + i);
          }
          for (int i = 1; i <= 2; i++) {
            addIfUnique(currentIndex - i);
          }

          // Save the priority paths for DB calculations
          for (final song in prioritized) {
            dbPriorityPaths.add(song.path);
          }

          // 4: Everything else
          for (int i = 0; i < playlist.length; i++) {
            addIfUnique(i);
          }

          sortedList.clear();
          sortedList.addAll(prioritized);
        }
      }

      // Priority Phase: Immediately process current song's heavy metadata (waveform, colors)
      // so it is available instantly without waiting for the fast-pass of other songs' covers.
      if (sortedList.isNotEmpty) {
        final currentSong = sortedList.first;
        await _processSongHeavyData(
          song: currentSong,
          artworkThemeService: artworkThemeService,
          onUpdate: onUpdate,
          myId: myId,
          isBackground: isBackground,
        );
      }

      // Cache Phase: Ensure current and upcoming remote audio tracks are cached locally
      if (currentFilePath != null &&
          currentIndex != -1 &&
          remoteMediaResolverGetter != null &&
          settingsService.remotePrefetchCount > 0) {
        unawaited(() async {
          if (currentIndex < playlist.length) {
            final currentSong = playlist[currentIndex];
            if (RemoteMediaResolver.isRemoteUri(currentSong.path)) {
              try {
                final resolver = await remoteMediaResolverGetter!();
                if (!_disposed && myId == _currentProcessId && resolver != null) {
                  final source = await resolver.resolvePlayableSource(currentSong.path);
                  if (!_disposed && myId == _currentProcessId) {
                    final cacheKey = source.cacheKey ?? source.uri;
                    if (!await player.streamCacheManager.isTrackCached(cacheKey)) {
                      await player.streamCacheManager.ensureTrackCached(
                        cacheKey: cacheKey,
                        remoteUrl: source.uri,
                        headers: source.headers,
                      );
                      debugPrint(
                        '[PlaybackQueueProcessor] Cached current remote track: ${currentSong.title ?? currentSong.name}',
                      );
                    }
                  }
                }
              } catch (e) {
                debugPrint(
                  '[PlaybackQueueProcessor] Error caching current remote track (${currentSong.path}): $e',
                );
              }
            }
          }

          final int prefetchCount = settingsService.remotePrefetchCount;
          for (int i = 1; i <= prefetchCount; i++) {
            if (_disposed || myId != _currentProcessId) return;
            final idx = (currentIndex + i) % playlist.length;
            final song = playlist[idx];
            if (RemoteMediaResolver.isRemoteUri(song.path)) {
              try {
                final resolver = await remoteMediaResolverGetter!();
                if (_disposed || myId != _currentProcessId || resolver == null) return;
                final source = await resolver.resolvePlayableSource(song.path);
                if (_disposed || myId != _currentProcessId) return;
                final cacheKey = source.cacheKey ?? source.uri;
                await player.streamCacheManager.ensureTrackCached(
                  cacheKey: cacheKey,
                  remoteUrl: source.uri,
                  headers: source.headers,
                );
                debugPrint(
                  '[PlaybackQueueProcessor] Prefetched remote track ($idx): ${song.title ?? song.name}',
                );
              } catch (e) {
                debugPrint(
                  '[PlaybackQueueProcessor] Error prefetching remote track (${song.path}): $e',
                );
              }
            }
          }
        }());
      }

      // Phase 1: Fast Metadata & Thumbnail Pass
      // Immediately process basic tags (title, artist, duration) and thumbnails for all songs
      // in the queue that are missing them, prioritizing the current song and upcoming songs.
      for (final song in sortedList) {
        if (_disposed || myId != _currentProcessId) {
          debugPrint(
            'Background process $myId superseded by $_currentProcessId, exiting.',
          );
          return;
        }

        final isRemote = RemoteMediaResolver.isRemoteUri(song.path);
        if (!await _isSongAccessible(song, isRemote)) {
          continue;
        }

        final bool needsMetaOrThumb = song.title == null ||
            song.durationMillis == null ||
            song.thumbnailPath == null;

        if (needsMetaOrThumb) {
          await _processSongMetadataAndThumbnail(
            song: song,
            onUpdate: onUpdate,
            myId: myId,
            // 远程曲目的网络解析交给 RemoteQueueMetadataEnricher 并发做：
            // 这里是串行循环且随时会被下一次触发打断，把每首一次的网络
            // TagLib 读取塞进来就会十几秒才走完，被打断后又要从头再来。
            allowRemoteFetch: !isRemote,
          );
          await Future.delayed(Duration.zero);
        }
      }

      // 这里曾有一段 Phase 1.5「预热前 1 / 当前 / 后 1 的封面」：它用
      // `ResizeImage(FileImage, width: 800, height: 800)` 往 ImageCache 里塞，
      // 而 UI 侧（CoverCarousel / PlaybackPage）走
      // `Image.file(cacheWidth: W)` → `ResizeImage(FileImage, width: W, height: null)`，
      // W 来自 `PlaybackArtworkTuning.calculateCoverCacheWidth()`（桌面 800~2048、
      // 移动端 400~1200，按 400 分桶）。`ResizeImage` 是逐字段比较 key 的，
      // height 800 与 null 永不相等 → 预热 100% miss，只白占约 2.56MB/张
      // 并挤掉 ImageCache 里真正的热点条目。CoverCarousel 自身已构建
      // center / center±1 三张且 key 正确，预热没有存在必要，故整段移除。

      // Phase 2: SLOW PASS - Process thumbnails, colors and waveforms
      // Only process songs within dbPriorityPaths (prev 2 to next 3) to save CPU.
      // When in background/screen locked, skip Phase 2 to prevent heavy CPU wakeups.
      if (!isBackground) {
        for (final song in sortedList) {
          // Check if we've been superseded by a newer request
          if (_disposed || myId != _currentProcessId) {
            debugPrint(
              'Background process $myId superseded by $_currentProcessId, exiting.',
            );
            return;
          }

          if (dbPriorityPaths.isNotEmpty && !dbPriorityPaths.contains(song.path)) {
            continue;
          }

          await _processSongHeavyData(
            song: song,
            artworkThemeService: artworkThemeService,
            onUpdate: onUpdate,
            myId: myId,
            isBackground: isBackground,
          );
        }
      }
    } finally {
      _isProcessing = false;
      MemoryTrace.snapshot(
        'queueProcessor:end',
        details: <String, Object?>{
          'id': myId,
          'playlist': playlist.length,
        },
      );
      debugPrint('Background queue processing finished');
    }
  }

  Future<void> _processSongMetadataAndThumbnail({
    required MusicFile song,
    required Function(String path, Map<String, dynamic> updates) onUpdate,
    required int myId,
    bool allowRemoteFetch = true,
  }) async {
    if (_disposed || myId != _currentProcessId) return;

    final isRemote = RemoteMediaResolver.isRemoteUri(song.path);
    if (!await _isSongAccessible(song, isRemote)) {
      return;
    }

    try {
      final existing = await db.getSongMetadata(song.path);
      if (existing != null) {
        final Map<String, dynamic> updates = {};
        if (existing.title.isNotEmpty && song.title != existing.title) {
          updates['title'] = existing.title;
        }
        if (existing.artist.isNotEmpty &&
            existing.artist != 'Unknown Artist' &&
            song.artist != existing.artist) {
          updates['artist'] = existing.artist;
        }
        if (existing.album.isNotEmpty &&
            existing.album != 'Unknown Album' &&
            song.album != existing.album) {
          updates['album'] = existing.album;
        }
        if (existing.trackNumber != null &&
            song.trackNumber != existing.trackNumber) {
          updates['trackNumber'] = existing.trackNumber;
        }
        if (existing.duration != null &&
            song.durationMillis != existing.duration) {
          updates['durationMillis'] = existing.duration;
        }
        if (existing.thumbnailPath != null &&
            song.thumbnailPath != existing.thumbnailPath) {
          updates['thumbnailPath'] = existing.thumbnailPath;
        }
        if (existing.artworkPath != null &&
            song.artworkPath != existing.artworkPath) {
          updates['artworkPath'] = existing.artworkPath;
        }
        if (existing.artworkWidth != null &&
            song.artworkWidth != existing.artworkWidth) {
          updates['artworkWidth'] = existing.artworkWidth;
        }
        if (existing.artworkHeight != null &&
            song.artworkHeight != existing.artworkHeight) {
          updates['artworkHeight'] = existing.artworkHeight;
        }
        if (existing.themeColorsBlob != null &&
            song.themeColorsBlob != existing.themeColorsBlob) {
          updates['themeColorsBlob'] = existing.themeColorsBlob;
          updates['themeColors'] =
              ThemeColorHelper.blobToColors(existing.themeColorsBlob!);
        }

        if (updates.isNotEmpty) {
          onUpdate(song.path, updates);
        }

        // If thumbnail was already scanned (present or marked as absent), we are done
        if (existing.thumbnailPath != null ||
            existing.metadataImgScanned != null) {
          return;
        }
      }

      if (!isRemote) {
        final result = await MetadataHelper.processMetadata(
          song.path,
          generateThumbnail: true,
          sourceFlags: SongSourceFlags.external,
        );
        if (_disposed || myId != _currentProcessId) return;

        final m = result?.$1;
        if (m != null) {
          final Map<String, dynamic> updates = {
            if (m.title.isNotEmpty) 'title': m.title,
            if (m.artist.isNotEmpty && m.artist != 'Unknown Artist')
              'artist': m.artist,
            if (m.album.isNotEmpty && m.album != 'Unknown Album')
              'album': m.album,
            if (m.trackNumber != null) 'trackNumber': m.trackNumber,
            if (m.duration != null) 'durationMillis': m.duration,
            if (m.thumbnailPath != null) 'thumbnailPath': m.thumbnailPath,
            if (m.artworkPath != null) 'artworkPath': m.artworkPath,
            if (m.artworkWidth != null) 'artworkWidth': m.artworkWidth,
            if (m.artworkHeight != null) 'artworkHeight': m.artworkHeight,
          };
          if (m.themeColorsBlob != null) {
            updates['themeColorsBlob'] = m.themeColorsBlob;
            updates['themeColors'] =
                ThemeColorHelper.blobToColors(m.themeColorsBlob!);
          }
          if (updates.isNotEmpty) {
            onUpdate(song.path, updates);
          }
        }
      } else {
        if (!allowRemoteFetch) {
          // 只做数据库回填（上面已经做过），网络解析由并发补全器负责。
          return;
        }
        final info = RemoteMediaResolver.parseUri(song.path);
        if (info != null &&
            (info.type == RemoteServerType.webdav ||
                info.type == RemoteServerType.smb)) {
          final resolver = await remoteMediaResolverGetter?.call();
          if (_disposed || myId != _currentProcessId || resolver == null) return;
          final servers = resolver.storage.loadServers();
          final server = servers.cast<RemoteServer?>().firstWhere(
            (s) => s?.id == info.serverId,
            orElse: () => null,
          );
          if (server != null) {
            final password =
                await resolver.storage.getPassword(server.id) ?? '';
            final targetPath = info.trackIdOrPath;
            final m = await RemoteMetadataHelper.fetchSongMetadata(
              file: WebDavFile(
                path: targetPath,
                name: p.basename(targetPath),
                isDirectory: false,
                contentLength: 0,
              ),
              server: server,
              password: password,
              sourceFlags: SongSourceFlags.remote,
            );
            if (_disposed || myId != _currentProcessId) return;
            if (m != null) {
              final Map<String, dynamic> updates = {
                if (m.title.isNotEmpty) 'title': m.title,
                if (m.artist.isNotEmpty && m.artist != 'Unknown Artist')
                  'artist': m.artist,
                if (m.album.isNotEmpty && m.album != 'Unknown Album')
                  'album': m.album,
                if (m.trackNumber != null) 'trackNumber': m.trackNumber,
                if (m.duration != null) 'durationMillis': m.duration,
                if (m.thumbnailPath != null) 'thumbnailPath': m.thumbnailPath,
                if (m.artworkPath != null) 'artworkPath': m.artworkPath,
                if (m.artworkWidth != null) 'artworkWidth': m.artworkWidth,
                if (m.artworkHeight != null) 'artworkHeight': m.artworkHeight,
              };
              if (m.themeColorsBlob != null) {
                updates['themeColorsBlob'] = m.themeColorsBlob;
                updates['themeColors'] =
                    ThemeColorHelper.blobToColors(m.themeColorsBlob!);
              }
              if (updates.isNotEmpty) {
                onUpdate(song.path, updates);
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error processing metadata & thumbnail for ${song.path}: $e');
    }
  }

  Future<void> _processSongHeavyData({
    required MusicFile song,
    required TrackArtworkThemeService artworkThemeService,
    required Function(String path, Map<String, dynamic> updates) onUpdate,
    required int myId,
    bool isBackground = false,
  }) async {
    if (_disposed || myId != _currentProcessId) return;

    await _waitUntilResumed();

    try {
      final isRemote = RemoteMediaResolver.isRemoteUri(song.path);
      if (!await _isSongAccessible(song, isRemote)) {
        return;
      }

      final existing = await db.getSongMetadata(song.path);
      final bool showWaveform = settingsService.isWaveformProgressBarEnabled;

      // Sync existing database values to memory if missing on the in-memory song object
      if (existing != null) {
        final Map<String, dynamic> updates = {};
        if (existing.title.isNotEmpty && song.title != existing.title) {
          updates['title'] = existing.title;
        }
        if (existing.artist.isNotEmpty && existing.artist != 'Unknown Artist' && song.artist != existing.artist) {
          updates['artist'] = existing.artist;
        }
        if (existing.album.isNotEmpty && existing.album != 'Unknown Album' && song.album != existing.album) {
          updates['album'] = existing.album;
        }
        if (existing.trackNumber != null && song.trackNumber != existing.trackNumber) {
          updates['trackNumber'] = existing.trackNumber;
        }
        if (existing.duration != null && song.durationMillis != existing.duration) {
          updates['durationMillis'] = existing.duration;
        }
        if (song.waveformBlob == null && existing.waveformBlob != null) {
          updates['waveformBlob'] = existing.waveformBlob;
          updates['waveform'] = waveformService.waveformFromBlob(existing.waveformBlob);
        }
        if (song.themeColorsBlob == null && existing.themeColorsBlob != null) {
          updates['themeColorsBlob'] = existing.themeColorsBlob;
          updates['themeColors'] = ThemeColorHelper.blobToColors(
            existing.themeColorsBlob!,
          );
        }
        if (song.thumbnailPath == null && existing.thumbnailPath != null) {
          updates['thumbnailPath'] = existing.thumbnailPath;
        }
        if (song.artworkPath == null && existing.artworkPath != null) {
          updates['artworkPath'] = existing.artworkPath;
        }
        if (song.artworkWidth == null && existing.artworkWidth != null) {
          updates['artworkWidth'] = existing.artworkWidth;
        }
        if (song.artworkHeight == null && existing.artworkHeight != null) {
          updates['artworkHeight'] = existing.artworkHeight;
        }
        if (updates.isNotEmpty) {
          onUpdate(song.path, updates);
        }
      }

      // Decide what needs to be done
      int? lastModified = existing?.lastModifiedTime;
      if (lastModified == null) {
        final stat = isRemote ? null : await ScopedFileAccess.stat(song.path);
        lastModified =
            stat?.lastModified?.millisecondsSinceEpoch ??
            DateTime.now().millisecondsSinceEpoch;
      }

      final bool hasScannedImg = existing != null &&
          existing.metadataImgScanned != null &&
          existing.metadataImgScanned == existing.lastModifiedTime;

      // 播放侧正在为这首整首解码时（通常就是刚起的当前曲），后台这轮不再重复解：
      // 结果照样会经 _refreshCurrentWaveform 落库，这里等下一轮再补反而更快。
      final bool waveformHandledByPlayback =
          isWaveformReading?.call(song.path) ?? false;

      final bool needsWaveform = !waveformHandledByPlayback &&
          showWaveform &&
          (existing == null || existing.waveformBlob == null);
      final bool needsThemeColor =
          !hasScannedImg && (existing == null || existing.themeColorsBlob == null);
      final bool needsArtwork =
          !hasScannedImg && (existing == null || existing.thumbnailPath == null);

      // Heavy Processing: Thumbnails, Colors and Waveform
      if (needsWaveform || needsThemeColor || needsArtwork) {
        if (_disposed || myId != _currentProcessId) return;

        debugPrint(
          'Background processing (Thumbnail/Colors/Waveform): ${song.path}',
        );

        // We need a metadata object (either from DB or a quick scan) to get the artwork path
        SongMetadata? m = existing;
        if (m == null || (isRemote && (m.artist == 'Unknown Artist' || m.thumbnailPath == null))) {
          if (!isRemote && !MetadataHelper.isPlatformMediaUri(song.path)) {
            final result = await MetadataHelper.processMetadata(
              song.path,
              generateThumbnail: true,
            );
            if (_disposed || myId != _currentProcessId) return;
            m = result?.$1;
            if (m != null && existing == null) {
              final initialUpdates = <String, dynamic>{
                if (m.title.isNotEmpty) 'title': m.title,
                if (m.artist.isNotEmpty && m.artist != 'Unknown Artist')
                  'artist': m.artist,
                if (m.album.isNotEmpty && m.album != 'Unknown Album')
                  'album': m.album,
                if (m.trackNumber != null) 'trackNumber': m.trackNumber,
                if (m.duration != null) 'durationMillis': m.duration,
                if (m.thumbnailPath != null) 'thumbnailPath': m.thumbnailPath,
                if (m.artworkPath != null) 'artworkPath': m.artworkPath,
                if (m.artworkWidth != null) 'artworkWidth': m.artworkWidth,
                if (m.artworkHeight != null) 'artworkHeight': m.artworkHeight,
              };
              if (m.themeColorsBlob != null) {
                initialUpdates['themeColorsBlob'] = m.themeColorsBlob;
                initialUpdates['themeColors'] =
                    ThemeColorHelper.blobToColors(m.themeColorsBlob!);
              }
              onUpdate(song.path, initialUpdates);
            }
          } else {
            // Check if track is cached in streamCacheManager
            final info = RemoteMediaResolver.parseUri(song.path);
            if (info != null) {
              try {
                final rawKey = '${info.serverId}:${info.trackIdOrPath}';
                String? decodedPath;
                try {
                  decodedPath = Uri.decodeFull(info.trackIdOrPath);
                } catch (_) {}
                String? encodedPath;
                try {
                  encodedPath = Uri.encodeFull(info.trackIdOrPath);
                } catch (_) {}
                final keys = <String>{
                  rawKey,
                  if (decodedPath != null) '${info.serverId}:$decodedPath',
                  if (encodedPath != null) '${info.serverId}:$encodedPath',
                };
                for (final key in keys) {
                  final cacheFile = await player.streamCacheManager.getCacheFile(key);
                  if (await cacheFile.exists() && (await cacheFile.length()) > 0) {
                    final cachedResult = await MetadataHelper.processRemoteCachedMetadata(
                      song.path,
                      cacheFile.path,
                      generateThumbnail: true,
                    );
                    if (cachedResult != null) {
                      m = cachedResult.$1;
                      final updates = <String, dynamic>{
                        'title': m.title,
                        'artist': m.artist,
                        'album': m.album,
                        'trackNumber': m.trackNumber,
                        'durationMillis': m.duration,
                        'thumbnailPath': m.thumbnailPath,
                        'artworkPath': m.artworkPath,
                        'artworkWidth': m.artworkWidth,
                        'artworkHeight': m.artworkHeight,
                      };
                      if (m.themeColorsBlob != null) {
                        updates['themeColorsBlob'] = m.themeColorsBlob;
                        updates['themeColors'] = ThemeColorHelper.blobToColors(m.themeColorsBlob!);
                      }
                      onUpdate(song.path, updates);
                      break;
                    }
                  }
                }
              } catch (e) {
                debugPrint('Error processing remote cache for ${song.path}: $e');
              }
            }

            if (m == null || m.thumbnailPath == null) {
              if (info != null &&
                  (info.type == RemoteServerType.webdav ||
                      info.type == RemoteServerType.smb)) {
                try {
                  final resolver = await remoteMediaResolverGetter?.call();
                  if (!_disposed && myId == _currentProcessId && resolver != null) {
                    final servers = resolver.storage.loadServers();
                    final server = servers.cast<RemoteServer?>().firstWhere(
                      (s) => s?.id == info.serverId,
                      orElse: () => null,
                    );
                    if (server != null) {
                      final password =
                          await resolver.storage.getPassword(server.id) ?? '';
                      final targetPath = info.trackIdOrPath;
                      final fetched = await RemoteMetadataHelper.fetchSongMetadata(
                        file: WebDavFile(
                          path: targetPath,
                          name: p.basename(targetPath),
                          isDirectory: false,
                          contentLength: 0,
                        ),
                        server: server,
                        password: password,
                        sourceFlags: SongSourceFlags.remote,
                      );
                      if (fetched != null) {
                        m = fetched;
                        final updates = <String, dynamic>{
                          if (m.title.isNotEmpty) 'title': m.title,
                          if (m.artist.isNotEmpty && m.artist != 'Unknown Artist')
                            'artist': m.artist,
                          if (m.album.isNotEmpty && m.album != 'Unknown Album')
                            'album': m.album,
                          if (m.trackNumber != null) 'trackNumber': m.trackNumber,
                          if (m.duration != null) 'durationMillis': m.duration,
                          if (m.thumbnailPath != null) 'thumbnailPath': m.thumbnailPath,
                          if (m.artworkPath != null) 'artworkPath': m.artworkPath,
                          if (m.artworkWidth != null) 'artworkWidth': m.artworkWidth,
                          if (m.artworkHeight != null) 'artworkHeight': m.artworkHeight,
                        };
                        if (m.themeColorsBlob != null) {
                          updates['themeColorsBlob'] = m.themeColorsBlob;
                          updates['themeColors'] =
                              ThemeColorHelper.blobToColors(m.themeColorsBlob!);
                        }
                        onUpdate(song.path, updates);
                      }
                    }
                  }
                } catch (e) {
                  debugPrint('Error processing remote metadata in heavy pass: $e');
                }
              }
            }

            m ??= existing ?? SongMetadata(
              path: song.path,
              title: song.title ?? song.name,
              artist: song.artist ?? 'Unknown Artist',
              album: song.album ?? 'Unknown Album',
              trackNumber: song.trackNumber,
              duration: song.durationMillis,
              artworkPath: song.artworkPath,
            );
          }
        }

        if (m != null) {
          // Use a non-nullable reference
          SongMetadata meta = m;
          bool didScanImg = false;

          if (needsThemeColor || needsArtwork) {
            final artworkTheme = await artworkThemeService.getTrackArtworkTheme(
              song.path,
              controller: player,
              saveLargeArtwork: false,
              thumbnailSize: vynodyArtworkThumbnailSize,
            );
            if (_disposed || myId != _currentProcessId) return;
            didScanImg = true;

          if (artworkTheme != null &&
              (artworkTheme.hasArtworkPath || artworkTheme.hasThemeColors)) {
            meta = artworkTheme.toSongMetadata(base: meta);
            meta = meta.copyWith(metadataImgScanned: lastModified);
            final isWebDavUnparsed = song.path.startsWith('webdav://') &&
                (meta.artist == 'Unknown Artist' || meta.artist.isEmpty);
            if (!isWebDavUnparsed) {
              await db.insertOrUpdateSong(meta);
            }
            MemoryTrace.snapshot(
              'queueProcessor:artworkTheme',
              details: <String, Object?>{
                'path': song.path,
                'thumb': artworkTheme.thumbnailPath ?? '-',
                'theme': artworkTheme.themeColorsBlob?.length ?? 0,
              },
            );

            final updates = <String, dynamic>{
              'thumbnailPath': artworkTheme.thumbnailPath ?? meta.thumbnailPath,
              'artworkPath': artworkTheme.artworkPath ?? meta.artworkPath,
              'artworkWidth': meta.artworkWidth,
              'artworkHeight': meta.artworkHeight,
            };
            if (meta.themeColorsBlob != null) {
              updates['themeColorsBlob'] = meta.themeColorsBlob;
              updates['themeColors'] = ThemeColorHelper.blobToColors(
                meta.themeColorsBlob!,
              );
            }

            onUpdate(song.path, updates);
          }
        }

        // Extract waveform if missing or invalid AND enabled in settings (skip in background to save battery).
        // 播放侧仍在解码这首时同样跳过：那一路的结果会落库，这里再解一遍只会抢 IO。
        final needsWaveform = !isBackground &&
            showWaveform &&
            !(isWaveformReading?.call(song.path) ?? false) &&
            (meta.waveformBlob == null ||
                !WaveformService.isWaveformValid(
                  waveformService.waveformFromBlob(meta.waveformBlob),
                ));
        if (needsWaveform) {
          try {
            final waveformResult = await waveformService.getWaveformData(
              path: song.path,
              expectedChunks: settingsService.waveformChunks,
              sampleStride: settingsService.sampleStride,
              baseMetadata: meta,
            );
            if (_disposed || myId != _currentProcessId) return;

            if (waveformResult.waveform.isNotEmpty &&
                waveformResult.waveformBlob != null) {
              meta = meta.copyWith(waveformBlob: waveformResult.waveformBlob);
              onUpdate(song.path, {
                'waveform': waveformResult.waveform,
                'waveformBlob': waveformResult.waveformBlob,
              });
            }
          } catch (e) {
            debugPrint('Waveform extraction error for ${song.path}: $e');
          }
        }

        // If we attempted image scan but didn't save metadataImgScanned above (e.g. because no artwork was found at all),
        // write it to DB now to prevent future repeated scans (skip unparsed WebDAV songs).
        if (didScanImg && meta.metadataImgScanned != lastModified) {
          meta = meta.copyWith(metadataImgScanned: lastModified);
          final isWebDavUnparsed = song.path.startsWith('webdav://') &&
              (meta.artist == 'Unknown Artist' || meta.artist.isEmpty);
          if (!isWebDavUnparsed) {
            await db.insertOrUpdateSong(meta);
          }
        }
      }
    }

    // Small delay between songs to keep main thread snappy
    await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      debugPrint('Error processing background song ${song.path}: $e');
    }
  }

  void dispose() {
    _disposed = true;
  }
}
