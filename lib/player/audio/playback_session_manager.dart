import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audio_core/audio_core.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/app_playback_mode.dart';
import 'package:vynody/player/audio/playback_source.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';

class RandomPlaybackData {
  const RandomPlaybackData({
    required this.enabled,
    required this.history,
    required this.historyCursor,
    required this.deck,
    required this.deckCursor,
    required this.deckSignature,
    required this.stashedNextTrackId,
    required this.stashedForTrackId,
  });

  final bool enabled;
  final List<RandomHistoryEntry> history;
  final int? historyCursor;
  final List<String> deck;
  final int? deckCursor;
  final String? deckSignature;
  final String? stashedNextTrackId;
  final String? stashedForTrackId;
}

class PlaybackHeadData {
  const PlaybackHeadData({
    required this.song,
    this.currentIndex,
    required this.positionMs,
    required this.durationMs,
    required this.playbackMode,
    this.updatedAtMs = 0,
  });

  final MusicFile song;
  final int? currentIndex;
  final int positionMs;
  final int durationMs;
  final AppPlaybackMode playbackMode;
  final int updatedAtMs;
}

class PlaybackSessionData {
  const PlaybackSessionData({
    required this.queue,
    required this.currentIndex,
    required this.positionMs,
    this.durationMs = 0,
    required this.playbackMode,
    required this.randomPlayback,
    this.source,
    this.updatedAtMs = 0,
  });

  final List<MusicFile> queue;
  final int currentIndex;
  final int positionMs;
  final int durationMs;
  final AppPlaybackMode playbackMode;
  final PlaybackSource? source;
  final RandomPlaybackData randomPlayback;
  final int updatedAtMs;
}

class _PendingHeadWrite {
  _PendingHeadWrite({
    required this.prefs,
    this.payloadJson,
    this.remove = false,
  });

  SharedPreferences prefs;
  String? payloadJson;
  bool remove;
  final Completer<void> completer = Completer<void>();
}

class _PendingFileWrite {
  _PendingFileWrite({
    required this.prefs,
    required this.data,
    required this.updatedAtMs,
  });

  SharedPreferences? prefs;
  PlaybackSessionData data;
  int updatedAtMs;
  final Completer<void> completer = Completer<void>();
}

class PlaybackSessionManager {
  static const _legacyStorageKey = 'playback_session_v1';
  static const _headStorageKey = 'playback_head_v1';
  static const _sessionFileName = 'playback_session.json';
  static const _autoSaveInterval = Duration(seconds: 2);
  static int _tmpFileCounter = 0;

  /// 同步读取轻量「当前播放摘要」，供启动首帧直接还原曲目、总时长与历史进度，
  /// 避免在 `runApp` 前解析可能很大的完整队列 `playback_session.json`。
  PlaybackHeadData? loadHeadSync(SharedPreferences? prefs) {
    if (prefs == null) return null;
    try {
      final raw = prefs.getString(_headStorageKey);
      if (raw == null || raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final map = decoded.map((key, value) => MapEntry(key.toString(), value));
      final version = (map['version'] as num?)?.toInt() ?? 0;
      if (version != _version) return null;
      final rawSong = map['song'];
      if (rawSong is! Map) return null;
      final songMap = rawSong.map((key, value) => MapEntry(key.toString(), value));
      final song = _musicFileFromSessionJson(songMap);
      if (song.path.trim().isEmpty) return null;
      final currentIndex = (map['currentIndex'] as num?)?.toInt();
      final positionMs = (map['positionMs'] as num?)?.toInt() ?? 0;
      final durationMs =
          (map['durationMs'] as num?)?.toInt() ?? song.durationMillis ?? 0;
      final playbackMode = _playbackModeFromStorage(
        map['playbackMode'] as String?,
      );
      final updatedAtMs = (map['updatedAtMs'] as num?)?.toInt() ?? 0;
      return PlaybackHeadData(
        song: song,
        currentIndex: currentIndex,
        positionMs: positionMs,
        durationMs: durationMs,
        playbackMode: playbackMode,
        updatedAtMs: updatedAtMs,
      );
    } catch (e) {
      debugPrint('[PlaybackSessionManager] Failed to read playback head: $e');
      return null;
    }
  }

  /// 将更新时间戳更大的轻量 head 合并到完整会话中，避免因后台停表或退出写盘超时
  /// 导致旧的 `playback_session.json` 覆盖较新的曲目与播放进度。
  static PlaybackSessionData mergeHeadIntoSession(
    PlaybackSessionData session,
    PlaybackHeadData? head,
  ) {
    if (head == null || head.updatedAtMs <= session.updatedAtMs) {
      return session;
    }

    int matchedIndex = -1;
    final headIndex = head.currentIndex;
    if (headIndex != null &&
        headIndex >= 0 &&
        headIndex < session.queue.length &&
        session.queue[headIndex].path == head.song.path) {
      matchedIndex = headIndex;
    } else {
      matchedIndex = session.queue.indexWhere((s) => s.path == head.song.path);
    }

    if (matchedIndex < 0) {
      return session;
    }

    return PlaybackSessionData(
      queue: session.queue,
      currentIndex: matchedIndex,
      positionMs: head.positionMs,
      durationMs: head.durationMs > 0 ? head.durationMs : session.durationMs,
      playbackMode: head.playbackMode,
      randomPlayback: session.randomPlayback,
      source: session.source,
      updatedAtMs: head.updatedAtMs,
    );
  }

  Timer? _autoSaveTimer;
  Duration? _autoSaveIntervalCurrent;
  bool _disposed = false;
  _PendingHeadWrite? _pendingHeadWrite;
  Future<void>? _activeHeadWriteFuture;
  _PendingFileWrite? _pendingFileWrite;
  Future<void>? _activeFileWriteFuture;
  Future<void>? _activeClearFuture;

  static Future<File> get sessionFile async {
    final dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, _sessionFileName));
  }

  static Future<void> _writeAtomic(File file, String content) async {
    final parent = file.parent;
    if (!parent.existsSync()) {
      await parent.create(recursive: true);
    }
    final tmpFile = File(
      '${file.path}.tmp.${DateTime.now().microsecondsSinceEpoch}.${_tmpFileCounter++}',
    );
    try {
      await tmpFile.writeAsString(content, flush: true);
      if (Platform.isWindows) {
        try {
          await tmpFile.rename(file.path);
        } on FileSystemException {
          if (await file.exists()) {
            await file.delete();
          }
          await tmpFile.rename(file.path);
        }
      } else {
        await tmpFile.rename(file.path);
      }
    } catch (_) {
      try {
        if (await tmpFile.exists()) {
          await tmpFile.delete();
        }
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> _enqueueHeadWrite({
    required SharedPreferences prefs,
    String? payloadJson,
    bool remove = false,
  }) {
    final existing = _pendingHeadWrite;
    if (existing != null) {
      existing.prefs = prefs;
      existing.payloadJson = payloadJson;
      existing.remove = remove;
      return existing.completer.future;
    }
    final pending = _PendingHeadWrite(
      prefs: prefs,
      payloadJson: payloadJson,
      remove: remove,
    );
    _pendingHeadWrite = pending;
    _activeHeadWriteFuture ??= _drainHeadWrites();
    return pending.completer.future;
  }

  Future<void> _drainHeadWrites() async {
    try {
      while (_pendingHeadWrite != null) {
        final batch = _pendingHeadWrite!;
        _pendingHeadWrite = null;
        try {
          if (batch.remove) {
            if (batch.prefs.containsKey(_headStorageKey)) {
              await batch.prefs.remove(_headStorageKey);
            }
          } else if (batch.payloadJson != null) {
            await batch.prefs.setString(_headStorageKey, batch.payloadJson!);
          }
        } catch (e) {
          debugPrint('[PlaybackSessionManager] Failed to save playback head: $e');
        } finally {
          if (!batch.completer.isCompleted) {
            batch.completer.complete();
          }
        }
      }
    } finally {
      _activeHeadWriteFuture = null;
    }
  }

  Future<void> _enqueueFileWrite({
    required SharedPreferences? prefs,
    required PlaybackSessionData data,
    required int updatedAtMs,
  }) {
    final existing = _pendingFileWrite;
    if (existing != null) {
      existing.prefs = prefs;
      existing.data = data;
      existing.updatedAtMs = updatedAtMs;
      return existing.completer.future;
    }
    final pending = _PendingFileWrite(
      prefs: prefs,
      data: data,
      updatedAtMs: updatedAtMs,
    );
    _pendingFileWrite = pending;
    _activeFileWriteFuture ??= _drainFileWrites();
    return pending.completer.future;
  }

  Future<void> _drainFileWrites() async {
    try {
      while (_pendingFileWrite != null) {
        final batch = _pendingFileWrite!;
        _pendingFileWrite = null;
        try {
          final session = _SessionState.fromData(
            batch.data,
            updatedAtMsOverride: batch.updatedAtMs,
          );
          final jsonString = jsonEncode(session.toJson());
          final file = await sessionFile;
          await _writeAtomic(file, jsonString);
          final prefs = batch.prefs;
          if (prefs != null && prefs.containsKey(_legacyStorageKey)) {
            await prefs.remove(_legacyStorageKey);
          }
        } catch (e) {
          debugPrint('[PlaybackSessionManager] Failed to save session to file: $e');
        } finally {
          if (!batch.completer.isCompleted) {
            batch.completer.complete();
          }
        }
      }
    } finally {
      _activeFileWriteFuture = null;
    }
  }

  Future<void> flushPendingWrites() async {
    while (true) {
      final headFuture = _activeHeadWriteFuture;
      final fileFuture = _activeFileWriteFuture;
      if (headFuture == null && fileFuture == null) break;
      await Future.wait([
        ?headFuture,
        ?fileFuture,
      ]);
    }
  }

  Future<PlaybackSessionData?> loadFromPrefs([SharedPreferences? prefs]) async {
    // 1. Try reading from dedicated JSON file
    try {
      final file = await sessionFile;
      if (await file.exists()) {
        final rawSession = await file.readAsString();
        if (rawSession.trim().isNotEmpty) {
          final decoded = jsonDecode(rawSession);
          if (decoded is Map) {
            final session = _SessionState.fromJson(
              decoded.map((key, value) => MapEntry(key.toString(), value)),
            );
            if (session.version == 1 && session.queue.isNotEmpty) {
              if (prefs != null && prefs.containsKey(_legacyStorageKey)) {
                await prefs.remove(_legacyStorageKey);
              }
              return mergeHeadIntoSession(
                session.toData(),
                loadHeadSync(prefs),
              );
            }
          }
        }
      }
    } catch (e) {
      debugPrint('[PlaybackSessionManager] Failed to read session file: $e');
    }

    // 2. Fallback: migrate from legacy SharedPreferences key if present
    if (prefs != null) {
      try {
        final rawSession = prefs.getString(_legacyStorageKey);
        if (rawSession != null && rawSession.trim().isNotEmpty) {
          final decoded = jsonDecode(rawSession);
          if (decoded is Map) {
            final session = _SessionState.fromJson(
              decoded.map((key, value) => MapEntry(key.toString(), value)),
            );
            if (session.version == 1 && session.queue.isNotEmpty) {
              final data = session.toData();
              await saveToPrefs(prefs, data);
              await prefs.remove(_legacyStorageKey);
              return data;
            }
          }
          await prefs.remove(_legacyStorageKey);
        }
      } catch (e) {
        debugPrint('[PlaybackSessionManager] Failed to migrate session from prefs: $e');
      }
    }

    return null;
  }

  Future<void> saveHeadToPrefs(
    SharedPreferences? prefs, {
    required MusicFile song,
    int? currentIndex,
    required int positionMs,
    required int durationMs,
    required AppPlaybackMode playbackMode,
    int? updatedAtMs,
  }) async {
    if (prefs == null) return;
    try {
      final effectiveDurationMs =
          durationMs > 0 ? durationMs : (song.durationMillis ?? 0);
      final effectiveUpdatedAtMs =
          updatedAtMs ?? DateTime.now().millisecondsSinceEpoch;
      final headPayload = <String, Object?>{
        'version': _version,
        'song': _musicFileToSessionJson(song, includeWaveformBlob: true),
        'currentIndex': ?currentIndex,
        'positionMs': positionMs,
        'durationMs': effectiveDurationMs,
        'playbackMode': playbackMode.name,
        'updatedAtMs': effectiveUpdatedAtMs,
      };
      await _enqueueHeadWrite(
        prefs: prefs,
        payloadJson: jsonEncode(headPayload),
      );
    } catch (e) {
      debugPrint('[PlaybackSessionManager] Failed to save playback head: $e');
    }
  }

  Future<void> saveToPrefs(
    SharedPreferences? prefs,
    PlaybackSessionData data,
  ) async {
    final effectiveUpdatedAtMs = data.updatedAtMs > 0
        ? data.updatedAtMs
        : DateTime.now().millisecondsSinceEpoch;

    Future<void>? headFuture;
    if (prefs != null) {
      final hasCurrent =
          data.queue.isNotEmpty &&
          data.currentIndex >= 0 &&
          data.currentIndex < data.queue.length;
      if (hasCurrent) {
        final currentSong = data.queue[data.currentIndex];
        headFuture = saveHeadToPrefs(
          prefs,
          song: currentSong,
          currentIndex: data.currentIndex,
          positionMs: data.positionMs,
          durationMs: data.durationMs > 0
              ? data.durationMs
              : (currentSong.durationMillis ?? 0),
          playbackMode: data.playbackMode,
          updatedAtMs: effectiveUpdatedAtMs,
        );
      } else if (prefs.containsKey(_headStorageKey)) {
        headFuture = _enqueueHeadWrite(prefs: prefs, remove: true);
      }
    }

    final fileFuture = _enqueueFileWrite(
      prefs: prefs,
      data: data,
      updatedAtMs: effectiveUpdatedAtMs,
    );

    await Future.wait([
      ?headFuture,
      fileFuture,
    ]);
  }

  Future<void> clearFromPrefs([SharedPreferences? prefs]) {
    final existing = _activeClearFuture;
    if (existing != null) {
      return existing.then((_) => _performClearFromPrefs(prefs));
    }
    final future = _performClearFromPrefs(prefs);
    _activeClearFuture = future.whenComplete(() {
      if (identical(_activeClearFuture, future)) {
        _activeClearFuture = null;
      }
    });
    return _activeClearFuture!;
  }

  Future<void> _performClearFromPrefs([SharedPreferences? prefs]) async {
    final pendingHead = _pendingHeadWrite;
    if (pendingHead != null) {
      _pendingHeadWrite = null;
      if (!pendingHead.completer.isCompleted) {
        pendingHead.completer.complete();
      }
    }
    final pendingFile = _pendingFileWrite;
    if (pendingFile != null) {
      _pendingFileWrite = null;
      if (!pendingFile.completer.isCompleted) {
        pendingFile.completer.complete();
      }
    }

    await flushPendingWrites();

    try {
      final file = await sessionFile;
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('[PlaybackSessionManager] Failed to delete session file: $e');
    }
    if (prefs != null) {
      if (prefs.containsKey(_legacyStorageKey)) {
        await prefs.remove(_legacyStorageKey);
      }
      if (prefs.containsKey(_headStorageKey)) {
        await prefs.remove(_headStorageKey);
      }
    }
  }

  void ensureAutoSaveTimer(
    VoidCallback onSave, {
    Duration interval = _autoSaveInterval,
  }) {
    if (_disposed) return;
    if (_autoSaveTimer != null && _autoSaveIntervalCurrent == interval) {
      return;
    }
    _autoSaveTimer?.cancel();
    _autoSaveIntervalCurrent = interval;
    _autoSaveTimer = Timer.periodic(interval, (_) => onSave());
  }

  void stopAutoSaveTimer() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = null;
    _autoSaveIntervalCurrent = null;
  }

  void dispose() {
    _disposed = true;
    stopAutoSaveTimer();
  }

  static Future<bool> songExists(String path, {bool? hasPermission}) async {
    if (path.trim().isEmpty) return false;
    if (RemoteMediaResolver.isRemoteUri(path)) return true;
    if (path.startsWith('content://') || path.startsWith('ipod-library://')) {
      return true;
    }

    if (Platform.isAndroid) {
      // 「是否在应用私有目录外」由插件判定：Android 的 /storage/、/sdcard/、
      // /Android/data/ 等前缀形态不在这里硬编码，包名或挂载形态变化时不会失效。
      final isExternal = !ScopedFileAccess.isAppPrivatePath(path);
      if (isExternal) {
        final permitted = hasPermission ?? await MetadataHelper.hasAndroidAudioPermission();
        if (!permitted) {
          final hasGrant = await ScopedFileAccess.hasPersistentGrant(path);
          if (!hasGrant) {
            // Android 外部存储路径在既无系统媒体权限、又无 SAF 授权时，
            // 探测存在性会因权限限制返回 false。
            // 为防止将无权限误判为文件物理丢失而误清空队列或删除歌曲，此处保守返回 true。
            return true;
          }
        }
      }
    }

    try {
      return await ScopedFileAccess.fileExists(path, refreshOnMiss: true);
    } catch (_) {
      return false;
    }
  }

  static Future<int> resolveRestoredQueueIndex(
    PlaybackSessionData session,
  ) async {
    if (session.queue.isEmpty) return -1;

    final preferredIndex = session.currentIndex.clamp(
      0,
      session.queue.length - 1,
    );
    if (await songExists(session.queue[preferredIndex].path)) {
      return preferredIndex;
    }

    // Probe immediate neighboring songs (up to ±5) without blocking on thousands of files
    for (var offset = 1; offset <= 5; offset++) {
      final nextIdx = preferredIndex + offset;
      if (nextIdx < session.queue.length &&
          await songExists(session.queue[nextIdx].path)) {
        return nextIdx;
      }
      final prevIdx = preferredIndex - offset;
      if (prevIdx >= 0 && await songExists(session.queue[prevIdx].path)) {
        return prevIdx;
      }
    }

    return preferredIndex;
  }
}

int _version = 1;

class _SessionState {
  const _SessionState({
    required this.version,
    required this.queue,
    required this.currentIndex,
    required this.positionMs,
    required this.playbackMode,
    required this.randomPlayback,
    this.source,
    this.updatedAtMs = 0,
  });

  final int version;
  final List<MusicFile> queue;
  final int currentIndex;
  final int positionMs;
  final AppPlaybackMode playbackMode;
  final _RandomPlaybackState randomPlayback;
  final PlaybackSource? source;
  final int updatedAtMs;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'version': version,
      'queue': queue.map(_musicFileToSessionJson).toList(growable: false),
      'currentIndex': currentIndex,
      'positionMs': positionMs,
      'playbackMode': playbackMode.name,
      'randomPlayback': randomPlayback.toJson(),
      'source': source?.toJson(),
      'updatedAtMs': updatedAtMs,
    };
  }

  factory _SessionState.fromJson(Map<String, dynamic> json) {
    final rawQueue = json['queue'];
    final queue = <MusicFile>[];
    if (rawQueue is List) {
      for (final item in rawQueue) {
        if (item is Map<String, dynamic>) {
          queue.add(_musicFileFromSessionJson(item));
        } else if (item is Map) {
          queue.add(
            _musicFileFromSessionJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          );
        }
      }
    }

    final sourceJson = json['source'];
    final source = sourceJson != null
        ? PlaybackSource.fromJson(sourceJson as Map<String, dynamic>)
        : null;

    return _SessionState(
      version: (json['version'] as num?)?.toInt() ?? 1,
      queue: queue,
      currentIndex: (json['currentIndex'] as num?)?.toInt() ?? -1,
      positionMs: (json['positionMs'] as num?)?.toInt() ?? 0,
      playbackMode: _playbackModeFromStorage(json['playbackMode'] as String?),
      randomPlayback: _RandomPlaybackState.fromJson(
        (json['randomPlayback'] as Map? ?? const {}).map(
          (key, value) => MapEntry(key.toString(), value),
        ),
      ),
      source: source,
      updatedAtMs: (json['updatedAtMs'] as num?)?.toInt() ?? 0,
    );
  }

  factory _SessionState.fromData(
    PlaybackSessionData data, {
    int? updatedAtMsOverride,
  }) {
    return _SessionState(
      version: _version,
      queue: List<MusicFile>.unmodifiable(data.queue),
      currentIndex: data.currentIndex,
      positionMs: data.positionMs,
      playbackMode: data.playbackMode,
      randomPlayback: _RandomPlaybackState(
        enabled: data.randomPlayback.enabled,
        history: data.randomPlayback.history
            .map(
              (entry) => _RandomHistoryEntryState(
                trackId: entry.trackId,
                playlistId: entry.playlistId,
                trackIndex: entry.trackIndex,
                generatedAtMillis: entry.generatedAt.millisecondsSinceEpoch,
                policyKey: entry.policyKey,
              ),
            )
            .toList(growable: false),
        historyCursor: data.randomPlayback.historyCursor,
        deck: List<String>.unmodifiable(data.randomPlayback.deck),
        deckCursor: data.randomPlayback.deckCursor,
        deckSignature: data.randomPlayback.deckSignature,
        stashedNextTrackId: data.randomPlayback.stashedNextTrackId,
        stashedForTrackId: data.randomPlayback.stashedForTrackId,
      ),
      source: data.source,
      updatedAtMs: updatedAtMsOverride ?? data.updatedAtMs,
    );
  }

  PlaybackSessionData toData() {
    return PlaybackSessionData(
      queue: queue,
      currentIndex: currentIndex,
      positionMs: positionMs,
      playbackMode: playbackMode,
      source: source,
      updatedAtMs: updatedAtMs,
      randomPlayback: RandomPlaybackData(
        enabled: randomPlayback.enabled,
        history: randomPlayback.history
            .map((entry) => entry.toDomain())
            .toList(growable: false),
        historyCursor: randomPlayback.historyCursor,
        deck: randomPlayback.deck,
        deckCursor: randomPlayback.deckCursor,
        deckSignature: randomPlayback.deckSignature,
        stashedNextTrackId: randomPlayback.stashedNextTrackId,
        stashedForTrackId: randomPlayback.stashedForTrackId,
      ),
    );
  }
}

Map<String, Object?> _musicFileToSessionJson(
  MusicFile song, {
  bool includeWaveformBlob = false,
}) {
  return <String, Object?>{
    'path': song.path,
    'name': song.name,
    'title': song.title,
    'artist': song.artist,
    'album': song.album,
    'trackNumber': song.trackNumber,
    'id': song.id,
    'mediaUri': song.mediaUri,
    'thumbnailPath': song.thumbnailPath,
    'artworkPath': song.artworkPath,
    'artworkWidth': song.artworkWidth,
    'artworkHeight': song.artworkHeight,
    'durationMillis': song.durationMillis,
    'themeColorsBlob': song.themeColorsBlob == null
        ? null
        : base64Encode(song.themeColorsBlob!),
    if (includeWaveformBlob &&
        song.waveformBlob != null &&
        song.waveformBlob!.isNotEmpty)
      'waveformBlob': base64Encode(song.waveformBlob!),
    'lastModifiedTime': song.lastModifiedTime,
    'isMissing': song.isMissing,
  };
}

MusicFile _musicFileFromSessionJson(Map<String, dynamic> json) {
  Uint8List? themeColorsBlob;
  final rawThemeColorsBlob = json['themeColorsBlob'];
  if (rawThemeColorsBlob is String && rawThemeColorsBlob.isNotEmpty) {
    themeColorsBlob = base64Decode(rawThemeColorsBlob);
  }

  Uint8List? waveformBlob;
  final rawWaveformBlob = json['waveformBlob'];
  if (rawWaveformBlob is String && rawWaveformBlob.isNotEmpty) {
    waveformBlob = base64Decode(rawWaveformBlob);
  }

  final rawPath = json['path'] as String? ?? '';
  final rawThumbnail = json['thumbnailPath'] as String?;
  final rawArtwork = json['artworkPath'] as String?;

  final resolvedPath = ScannerPathUtils.resolveIosSandboxPath(rawPath);
  final resolvedThumbnail = rawThumbnail != null
      ? ScannerPathUtils.resolveIosSandboxPath(rawThumbnail)
      : null;
  final resolvedArtwork = rawArtwork != null
      ? ScannerPathUtils.resolveIosSandboxPath(rawArtwork)
      : null;

  return MusicFile(
    path: resolvedPath,
    name: json['name'] as String? ?? '',
    title: json['title'] as String?,
    artist: json['artist'] as String?,
    album: json['album'] as String?,
    trackNumber: (json['trackNumber'] as num?)?.toInt(),
    id: (json['id'] as num?)?.toInt(),
    mediaUri: json['mediaUri'] as String?,
    thumbnailPath: resolvedThumbnail,
    artworkPath: resolvedArtwork,
    artworkWidth: (json['artworkWidth'] as num?)?.toInt(),
    artworkHeight: (json['artworkHeight'] as num?)?.toInt(),
    durationMillis: (json['durationMillis'] as num?)?.toInt(),
    themeColorsBlob: themeColorsBlob,
    waveformBlob: waveformBlob,
    lastModifiedTime: (json['lastModifiedTime'] as num?)?.toInt(),
    isMissing: json['isMissing'] as bool? ?? false,
  );
}

AppPlaybackMode _playbackModeFromStorage(String? value) {
  switch (value) {
    case 'single':
      return AppPlaybackMode.single;
    case 'singleLoop':
      return AppPlaybackMode.singleLoop;
    case 'queueLoop':
      return AppPlaybackMode.queueLoop;
    case 'autoQueueLoop':
      return AppPlaybackMode.autoQueueLoop;
    case 'queue':
    default:
      return AppPlaybackMode.queue;
  }
}

class _RandomHistoryEntryState {
  const _RandomHistoryEntryState({
    required this.trackId,
    required this.playlistId,
    required this.trackIndex,
    required this.generatedAtMillis,
    required this.policyKey,
  });

  final String trackId;
  final String? playlistId;
  final int trackIndex;
  final int generatedAtMillis;
  final String policyKey;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'trackId': trackId,
      'playlistId': playlistId,
      'trackIndex': trackIndex,
      'generatedAtMillis': generatedAtMillis,
      'policyKey': policyKey,
    };
  }

  factory _RandomHistoryEntryState.fromJson(Map<String, dynamic> json) {
    return _RandomHistoryEntryState(
      trackId: json['trackId'] as String? ?? '',
      playlistId: json['playlistId'] as String?,
      trackIndex: (json['trackIndex'] as num?)?.toInt() ?? -1,
      generatedAtMillis: (json['generatedAtMillis'] as num?)?.toInt() ?? 0,
      policyKey: json['policyKey'] as String? ?? '',
    );
  }

  RandomHistoryEntry toDomain() {
    return RandomHistoryEntry(
      trackId: trackId,
      playlistId: playlistId,
      trackIndex: trackIndex,
      generatedAt: DateTime.fromMillisecondsSinceEpoch(generatedAtMillis),
      policyKey: policyKey,
    );
  }
}

class _RandomPlaybackState {
  const _RandomPlaybackState({
    required this.enabled,
    required this.history,
    required this.historyCursor,
    required this.deck,
    required this.deckCursor,
    required this.deckSignature,
    required this.stashedNextTrackId,
    required this.stashedForTrackId,
  });

  final bool enabled;
  final List<_RandomHistoryEntryState> history;
  final int? historyCursor;
  final List<String> deck;
  final int? deckCursor;
  final String? deckSignature;
  final String? stashedNextTrackId;
  final String? stashedForTrackId;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'enabled': enabled,
      'history': history.map((entry) => entry.toJson()).toList(growable: false),
      'historyCursor': historyCursor,
      'deck': deck,
      'deckCursor': deckCursor,
      'deckSignature': deckSignature,
      'stashedNextTrackId': stashedNextTrackId,
      'stashedForTrackId': stashedForTrackId,
    };
  }

  factory _RandomPlaybackState.fromJson(Map<String, dynamic> json) {
    final rawHistory = json['history'];
    final history = <_RandomHistoryEntryState>[];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is Map<String, dynamic>) {
          history.add(_RandomHistoryEntryState.fromJson(item));
        } else if (item is Map) {
          history.add(
            _RandomHistoryEntryState.fromJson(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          );
        }
      }
    }

    final rawDeck = json['deck'];
    final deck = <String>[];
    if (rawDeck is List) {
      for (final item in rawDeck) {
        if (item is String && item.isNotEmpty) {
          deck.add(item);
        }
      }
    }

    return _RandomPlaybackState(
      enabled: json['enabled'] as bool? ?? false,
      history: history,
      historyCursor: (json['historyCursor'] as num?)?.toInt(),
      deck: deck,
      deckCursor: (json['deckCursor'] as num?)?.toInt(),
      deckSignature: json['deckSignature'] as String?,
      stashedNextTrackId: json['stashedNextTrackId'] as String?,
      stashedForTrackId: json['stashedForTrackId'] as String?,
    );
  }
}
