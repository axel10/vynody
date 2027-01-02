import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:vynody/player/sharing/lan_sync_models.dart';
import 'package:vynody/player/sharing/lan_sync_protocol.dart';
import 'package:vynody/player/sharing/metadata_sync_models.dart';

enum MetadataSyncSessionState {
  accepted,
  preflighted,
  resolved,
  committing,
  completed,
  aborted,
}

/// 预检阶段在接收端内存中缓存的单个静态封面待绑定记录。
class PendingArtworkBinding {
  final String key;
  final String localSongPath;
  final String displayName;
  final String artworkHash;
  final int artworkSource;
  final int incomingUpdatedAtMillis;
  final int localUpdatedAtMillis;
  final bool isForcedOverwrite;
  final bool isRawOriginal;
  final String blobMd5;
  final int sizeBytes;
  final String ext;
  final bool needsBlob;

  const PendingArtworkBinding({
    required this.key,
    required this.localSongPath,
    required this.displayName,
    required this.artworkHash,
    required this.artworkSource,
    required this.incomingUpdatedAtMillis,
    required this.localUpdatedAtMillis,
    required this.isForcedOverwrite,
    required this.isRawOriginal,
    required this.blobMd5,
    required this.sizeBytes,
    required this.ext,
    required this.needsBlob,
  });
}

/// 预检阶段在接收端内存中缓存的单个视频封面待绑定记录。
class PendingVideoBinding {
  final String key;
  final String localSongPath;
  final String displayName;
  final String videoCoverHash;
  final int videoSizeBytes;
  final String videoExt;
  final int incomingUpdatedAtMillis;
  final int localUpdatedAtMillis;
  final bool isForcedOverwrite;
  final String firstFrameArtworkHash;
  final String firstFrameBlobMd5;
  final int firstFrameSizeBytes;
  final bool firstFrameIsRaw;
  final String firstFrameExt;
  final bool needsVideoBlob;
  final bool needsFirstFrameBlob;

  const PendingVideoBinding({
    required this.key,
    required this.localSongPath,
    required this.displayName,
    required this.videoCoverHash,
    required this.videoSizeBytes,
    required this.videoExt,
    required this.incomingUpdatedAtMillis,
    required this.localUpdatedAtMillis,
    required this.isForcedOverwrite,
    required this.firstFrameArtworkHash,
    required this.firstFrameBlobMd5,
    required this.firstFrameSizeBytes,
    required this.firstFrameIsRaw,
    required this.firstFrameExt,
    required this.needsVideoBlob,
    required this.needsFirstFrameBlob,
  });
}

/// 接收端一次 `preflight` 在内存中保存的完整规划快照（零 DB 写入）。
class MetadataPreflightPlan {
  final Set<LanMetadataScope> scopes;
  final MetadataPreflightResponse response;

  // 歌词
  final Map<String, LyricsPreflightItem> lyricsItemsByKey;
  final Map<String, String> lyricsItemKeyByTargetKey;
  final Map<String, String> lyricsMatchedSongPathByKey;
  final Map<String, String> lyricsMatchedCacheKeyByKey;
  final Set<String> lyricsAutoApplyKeys;
  final Set<String> lyricsAutoSkipKeys;
  final Map<String, MetadataConflictItem> lyricsConflictsByKey;

  // 配色
  final Map<String, PalettePreflightItem> paletteItemsByHash;
  final Set<String> paletteAutoApplyHashes;
  final Set<String> paletteAutoSkipHashes;
  final Map<String, MetadataConflictItem> paletteConflictsByHash;

  // 自定义封面
  final Map<String, ArtworkPreflightItem> artworkItemsByKey;
  final Map<String, String> artworkItemKeyByTargetKey;
  final Map<String, String> artworkMatchedSongPathByKey;
  final Set<String> artworkAutoApplyKeys;
  final Set<String> artworkAutoSkipKeys;
  final Map<String, MetadataConflictItem> artworkConflictsByKey;
  final Map<String, int> artworkLocalUpdatedAtByKey;

  // 视频封面
  final Map<String, VideoCoverPreflightItem> videoItemsByKey;
  final Map<String, String> videoItemKeyByTargetKey;
  final Map<String, String> videoMatchedSongPathByKey;
  final Set<String> videoAutoApplyKeys;
  final Set<String> videoAutoSkipKeys;
  final Map<String, MetadataConflictItem> videoConflictsByKey;
  final Map<String, int> videoLocalUpdatedAtByKey;

  const MetadataPreflightPlan({
    required this.scopes,
    required this.response,
    required this.lyricsItemsByKey,
    required this.lyricsItemKeyByTargetKey,
    required this.lyricsMatchedSongPathByKey,
    required this.lyricsMatchedCacheKeyByKey,
    required this.lyricsAutoApplyKeys,
    required this.lyricsAutoSkipKeys,
    required this.lyricsConflictsByKey,
    required this.paletteItemsByHash,
    required this.paletteAutoApplyHashes,
    required this.paletteAutoSkipHashes,
    required this.paletteConflictsByHash,
    required this.artworkItemsByKey,
    required this.artworkItemKeyByTargetKey,
    required this.artworkMatchedSongPathByKey,
    required this.artworkAutoApplyKeys,
    required this.artworkAutoSkipKeys,
    required this.artworkConflictsByKey,
    required this.artworkLocalUpdatedAtByKey,
    required this.videoItemsByKey,
    required this.videoItemKeyByTargetKey,
    required this.videoMatchedSongPathByKey,
    required this.videoAutoApplyKeys,
    required this.videoAutoSkipKeys,
    required this.videoConflictsByKey,
    required this.videoLocalUpdatedAtByKey,
  });
}

/// 单个 v3 元数据同步会话（仅存在于接收端内存 + 专属临时目录）。
class MetadataSyncSession {
  MetadataSyncSession({
    required this.token,
    required this.senderId,
    required this.senderName,
    required this.scopes,
    required this.tempDir,
  }) : lastTouched = DateTime.now();

  final String token;
  final String senderId;
  final String senderName;
  final Set<LanMetadataScope> scopes;
  final Directory tempDir;

  MetadataSyncSessionState state = MetadataSyncSessionState.accepted;
  DateTime lastTouched;

  MetadataPreflightPlan? preflightPlan;

  // resolve 阶段产物
  final Set<String> neededLyricsKeys = <String>{};
  final Set<String> forceOverwriteLyricsKeys = <String>{};
  final Set<String> forceOverwriteLyricsSenderPaths = <String>{};
  final Set<String> forceOverwriteLyricsCacheKeys = <String>{};
  final Set<String> skipLyricsCacheKeys = <String>{};
  final Set<String> neededPaletteHashes = <String>{};
  final Set<String> forceOverwritePaletteHashes = <String>{};
  final Map<String, MetadataNeededArtwork> neededArtworks =
      <String, MetadataNeededArtwork>{};
  final Map<String, MetadataNeededVideo> neededVideos =
      <String, MetadataNeededVideo>{};

  final List<PendingArtworkBinding> pendingArtworkBindings =
      <PendingArtworkBinding>[];
  final List<PendingVideoBinding> pendingVideoBindings =
      <PendingVideoBinding>[];

  // resolve 阶段预统计的 skipped / missing / ambiguous（合并入最终回执）
  final Map<LanMetadataScope, LanSyncScopeResult> baseScopeResults =
      <LanMetadataScope, LanSyncScopeResult>{};

  // 数据阶段产物
  int totalReceivedBlobBytes = 0;
  final Map<String, String> receivedArtworkPaths = <String, String>{};
  final Map<String, String> receivedVideoPaths = <String, String>{};
  final Set<String> failedArtworkHashes = <String>{};
  final Set<String> failedVideoHashes = <String>{};

  LanSyncScopeResult? lyricsScopeResult;
  LanSyncScopeResult? palettesScopeResult;

  // finish 幂等缓存
  Map<String, dynamic>? cachedFinishResponse;

  void touch() {
    lastTouched = DateTime.now();
  }
}

/// 管理接收端活动 `MetadataSyncSession` 的生命周期、TTL 与临时目录清理。
class MetadataSyncSessionStore {
  MetadataSyncSessionStore({Duration? ttl, Future<Directory> Function()? tempRootProvider})
    : _ttl = ttl ?? LanSyncLimits.metadataSessionTtl,
      _tempRootProvider = tempRootProvider;

  final Duration _ttl;
  final Future<Directory> Function()? _tempRootProvider;
  final Map<String, MetadataSyncSession> _sessionsByToken = {};
  final Map<String, String> _activeTokenBySender = {};
  final Random _random = Random.secure();

  MetadataSyncSession? getSession(String? token) {
    if (token == null || token.isEmpty) return null;
    pruneExpired();
    return _sessionsByToken[token];
  }

  /// 检查 [senderId] 当前是否已有未结束的活动会话（避免并发时重复弹确认框）。
  bool hasActiveSessionForSender(String senderId) {
    pruneExpired();
    final existingToken = _activeTokenBySender[senderId];
    if (existingToken == null) return false;
    final existing = _sessionsByToken[existingToken];
    return existing != null &&
        existing.state != MetadataSyncSessionState.completed &&
        existing.state != MetadataSyncSessionState.aborted;
  }

  /// 为 [senderId] 创建新会话；若同一发送方已有未结束会话则抛 [StateError]。
  Future<MetadataSyncSession> createSession({
    required String senderId,
    required String senderName,
    required Set<LanMetadataScope> scopes,
  }) async {
    pruneExpired();
    final existingToken = _activeTokenBySender[senderId];
    if (existingToken != null) {
      final existing = _sessionsByToken[existingToken];
      if (existing != null &&
          existing.state != MetadataSyncSessionState.completed &&
          existing.state != MetadataSyncSessionState.aborted) {
        throw StateError('An active metadata sync session already exists for $senderId');
      }
      _activeTokenBySender.remove(senderId);
    }

    final token = _generateToken();
    final root = _tempRootProvider != null
        ? await _tempRootProvider()
        : Directory(p.join(Directory.systemTemp.path, 'vynody_meta_sync'));
    if (!await root.exists()) {
      await root.create(recursive: true);
    }
    final tempDir = Directory(p.join(root.path, 's_$token')); // scoped_file_access: allow-private-io
    if (!await tempDir.exists()) {
      await tempDir.create(recursive: true);
    }

    final session = MetadataSyncSession(
      token: token,
      senderId: senderId,
      senderName: senderName,
      scopes: Set.unmodifiable(scopes),
      tempDir: tempDir,
    );
    _sessionsByToken[token] = session;
    _activeTokenBySender[senderId] = token;
    return session;
  }

  Future<void> abortSession(String token) async {
    final session = _sessionsByToken.remove(token);
    if (session == null) return;
    if (_activeTokenBySender[session.senderId] == token) {
      _activeTokenBySender.remove(session.senderId);
    }
    session.state = MetadataSyncSessionState.aborted;
    await cleanupTempDir(session);
  }

  /// 标记会话已完成并清理临时目录，保留有限时间以支持 `finish` 幂等重试。
  Future<void> markCompletedAndCleanup(MetadataSyncSession session) async {
    session.state = MetadataSyncSessionState.completed;
    session.touch();
    if (_activeTokenBySender[session.senderId] == session.token) {
      _activeTokenBySender.remove(session.senderId);
    }
    await cleanupTempDir(session);
  }

  Future<void> cleanupTempDir(MetadataSyncSession session) async {
    try {
      if (await session.tempDir.exists()) {
        await session.tempDir.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('[MetadataSyncSessionStore] Temp dir cleanup failed: $e');
    }
  }

  void pruneExpired() {
    final deadline = DateTime.now().subtract(_ttl);
    final expiredTokens = <String>[];
    _sessionsByToken.forEach((token, session) {
      if (session.lastTouched.isBefore(deadline)) {
        expiredTokens.add(token);
      }
    });
    for (final token in expiredTokens) {
      final session = _sessionsByToken.remove(token);
      if (session != null) {
        if (_activeTokenBySender[session.senderId] == token) {
          _activeTokenBySender.remove(session.senderId);
        }
        session.state = MetadataSyncSessionState.aborted;
        cleanupTempDir(session);
      }
    }
  }

  Future<void> clearAll() async {
    final sessions = _sessionsByToken.values.toList(growable: false);
    _sessionsByToken.clear();
    _activeTokenBySender.clear();
    for (final session in sessions) {
      session.state = MetadataSyncSessionState.aborted;
      await cleanupTempDir(session);
    }
  }

  String _generateToken() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
