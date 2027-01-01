import 'package:vynody/player/sharing/lan_sync_models.dart';

/// 跨设备元数据同步的四个独立类目。
enum LanMetadataScope {
  lyrics,
  palettes,
  customArtwork,
  videoCover,
}

/// 冲突项的默认或用户选择动作。
enum MetadataConflictAction {
  overwrite,
  skip,
}

/// 单个类目的发送前预估统计。
class MetadataScopeSummary {
  final LanMetadataScope scope;
  final int itemCount;
  final int blobCount;
  final int estimatedBytes;

  /// 自定义封面存在已写回源文件、`artworkPath == null` 需发送时从内嵌原图读取的曲目。
  final bool hasEmbeddedArtworkFallback;

  const MetadataScopeSummary({
    required this.scope,
    this.itemCount = 0,
    this.blobCount = 0,
    this.estimatedBytes = 0,
    this.hasEmbeddedArtworkFallback = false,
  });

  Map<String, dynamic> toJson() => {
    'scope': scope.name,
    'item_count': itemCount,
    'blob_count': blobCount,
    'estimated_bytes': estimatedBytes,
    if (hasEmbeddedArtworkFallback) 'has_embedded_artwork_fallback': true,
  };

  factory MetadataScopeSummary.fromJson(Map<String, dynamic> json) {
    final scopeName = json['scope'] as String? ?? '';
    final scope = LanMetadataScope.values
        .where((e) => e.name == scopeName)
        .firstOrNull ??
        LanMetadataScope.lyrics;
    return MetadataScopeSummary(
      scope: scope,
      itemCount: (json['item_count'] as int?) ?? 0,
      blobCount: (json['blob_count'] as int?) ?? 0,
      estimatedBytes: (json['estimated_bytes'] as int?) ?? 0,
      hasEmbeddedArtworkFallback:
          json['has_embedded_artwork_fallback'] as bool? ?? false,
    );
  }
}

/// 整次元数据同步的发送前体积预估摘要。
class MetadataSyncSummary {
  final Set<LanMetadataScope> scopes;
  final Map<LanMetadataScope, MetadataScopeSummary> byScope;

  const MetadataSyncSummary({
    required this.scopes,
    required this.byScope,
  });

  int get totalItems => scopes.fold<int>(
    0,
    (sum, scope) => sum + (byScope[scope]?.itemCount ?? 0),
  );

  int get totalBytes => scopes.fold<int>(
    0,
    (sum, scope) => sum + (byScope[scope]?.estimatedBytes ?? 0),
  );

  Map<String, dynamic> toJson() => {
    'scopes': scopes.map((s) => s.name).toList(growable: false),
    'by_scope': {
      for (final entry in byScope.entries) entry.key.name: entry.value.toJson(),
    },
    'total_items': totalItems,
    'total_bytes': totalBytes,
  };

  factory MetadataSyncSummary.fromJson(Map<String, dynamic> json) {
    final rawScopes = json['scopes'] as List<dynamic>? ?? const [];
    final scopes = <LanMetadataScope>{};
    for (final raw in rawScopes) {
      if (raw is String) {
        final match = LanMetadataScope.values
            .where((e) => e.name == raw)
            .firstOrNull;
        if (match != null) scopes.add(match);
      }
    }
    final byScope = <LanMetadataScope, MetadataScopeSummary>{};
    final rawByScope = json['by_scope'];
    if (rawByScope is Map) {
      rawByScope.forEach((key, value) {
        if (key is String && value is Map<String, dynamic>) {
          final scope = LanMetadataScope.values
              .where((e) => e.name == key)
              .firstOrNull;
          if (scope != null) {
            byScope[scope] = MetadataScopeSummary.fromJson(value);
          }
        }
      });
    }
    return MetadataSyncSummary(scopes: scopes, byScope: byScope);
  }
}

/// 歌词预检条目（不含歌词正文与译文内容）。
class LyricsPreflightItem {
  final String key;
  final String? senderPath;
  final String title;
  final String artist;
  final String? album;
  final int? durationMs;
  final String contentHash;
  final String source;
  final int updatedAtMillis;
  final int translationCount;

  const LyricsPreflightItem({
    required this.key,
    this.senderPath,
    required this.title,
    required this.artist,
    this.album,
    this.durationMs,
    required this.contentHash,
    required this.source,
    required this.updatedAtMillis,
    this.translationCount = 0,
  });

  Map<String, dynamic> toJson() => {
    'key': key,
    if (senderPath != null) 'sender_path': senderPath,
    'title': title,
    'artist': artist,
    if (album != null) 'album': album,
    if (durationMs != null) 'duration_ms': durationMs,
    'content_hash': contentHash,
    'source': source,
    'updated_at_millis': updatedAtMillis,
    'translation_count': translationCount,
  };

  factory LyricsPreflightItem.fromJson(Map<String, dynamic> json) =>
      LyricsPreflightItem(
        key: json['key'] as String? ?? '',
        senderPath: json['sender_path'] as String?,
        title: json['title'] as String? ?? '',
        artist: json['artist'] as String? ?? '',
        album: json['album'] as String?,
        durationMs: json['duration_ms'] as int?,
        contentHash: json['content_hash'] as String? ?? '',
        source: json['source'] as String? ?? '',
        updatedAtMillis: (json['updated_at_millis'] as int?) ?? 0,
        translationCount: (json['translation_count'] as int?) ?? 0,
      );
}

/// 配色方案预检条目（不含 profileBlob）。
class PalettePreflightItem {
  final String artworkHash;
  final String profileMd5;
  final int sizeBytes;
  final int updatedAtMillis;

  const PalettePreflightItem({
    required this.artworkHash,
    required this.profileMd5,
    required this.sizeBytes,
    required this.updatedAtMillis,
  });

  Map<String, dynamic> toJson() => {
    'artwork_hash': artworkHash,
    'profile_md5': profileMd5,
    'size_bytes': sizeBytes,
    'updated_at_millis': updatedAtMillis,
  };

  factory PalettePreflightItem.fromJson(Map<String, dynamic> json) =>
      PalettePreflightItem(
        artworkHash: (json['artwork_hash'] as String? ?? '').toLowerCase(),
        profileMd5: (json['profile_md5'] as String? ?? '').toLowerCase(),
        sizeBytes: (json['size_bytes'] as int?) ?? 0,
        updatedAtMillis: (json['updated_at_millis'] as int?) ?? 0,
      );
}

/// 自定义静态封面预检条目（不含图片字节）。
class ArtworkPreflightItem {
  final String key;
  final String? senderPath;
  final String title;
  final String artist;
  final String? album;
  final int? durationMs;
  final String artworkHash;
  final int artworkSource;
  final int updatedAtMillis;
  final String blobMd5;
  final int sizeBytes;
  final bool isRawOriginal;
  final String ext;

  const ArtworkPreflightItem({
    required this.key,
    this.senderPath,
    required this.title,
    required this.artist,
    this.album,
    this.durationMs,
    required this.artworkHash,
    required this.artworkSource,
    required this.updatedAtMillis,
    required this.blobMd5,
    required this.sizeBytes,
    required this.isRawOriginal,
    required this.ext,
  });

  Map<String, dynamic> toJson() => {
    'key': key,
    if (senderPath != null) 'sender_path': senderPath,
    'title': title,
    'artist': artist,
    if (album != null) 'album': album,
    if (durationMs != null) 'duration_ms': durationMs,
    'artwork_hash': artworkHash,
    'artwork_source': artworkSource,
    'updated_at_millis': updatedAtMillis,
    'blob_md5': blobMd5,
    'size_bytes': sizeBytes,
    'is_raw_original': isRawOriginal,
    'ext': ext,
  };

  factory ArtworkPreflightItem.fromJson(Map<String, dynamic> json) =>
      ArtworkPreflightItem(
        key: json['key'] as String? ?? '',
        senderPath: json['sender_path'] as String?,
        title: json['title'] as String? ?? '',
        artist: json['artist'] as String? ?? '',
        album: json['album'] as String?,
        durationMs: json['duration_ms'] as int?,
        artworkHash: (json['artwork_hash'] as String? ?? '').toLowerCase(),
        artworkSource: (json['artwork_source'] as int?) ?? 1,
        updatedAtMillis: (json['updated_at_millis'] as int?) ?? 0,
        blobMd5: (json['blob_md5'] as String? ?? '').toLowerCase(),
        sizeBytes: (json['size_bytes'] as int?) ?? 0,
        isRawOriginal: json['is_raw_original'] as bool? ?? false,
        ext: json['ext'] as String? ?? 'webp',
      );
}

/// 视频封面预检条目（首帧直接复用静态封面 `artwork` Blob 通道）。
class VideoCoverPreflightItem {
  final String key;
  final String? senderPath;
  final String title;
  final String artist;
  final String? album;
  final int? durationMs;
  final String videoCoverHash;
  final int videoSizeBytes;
  final String videoExt;
  final int updatedAtMillis;
  final String firstFrameArtworkHash;
  final String firstFrameBlobMd5;
  final int firstFrameSizeBytes;
  final bool firstFrameIsRaw;
  final String firstFrameExt;

  const VideoCoverPreflightItem({
    required this.key,
    this.senderPath,
    required this.title,
    required this.artist,
    this.album,
    this.durationMs,
    required this.videoCoverHash,
    required this.videoSizeBytes,
    required this.videoExt,
    required this.updatedAtMillis,
    required this.firstFrameArtworkHash,
    required this.firstFrameBlobMd5,
    required this.firstFrameSizeBytes,
    required this.firstFrameIsRaw,
    required this.firstFrameExt,
  });

  Map<String, dynamic> toJson() => {
    'key': key,
    if (senderPath != null) 'sender_path': senderPath,
    'title': title,
    'artist': artist,
    if (album != null) 'album': album,
    if (durationMs != null) 'duration_ms': durationMs,
    'video_cover_hash': videoCoverHash,
    'video_size_bytes': videoSizeBytes,
    'video_ext': videoExt,
    'updated_at_millis': updatedAtMillis,
    'first_frame_artwork_hash': firstFrameArtworkHash,
    'first_frame_blob_md5': firstFrameBlobMd5,
    'first_frame_size_bytes': firstFrameSizeBytes,
    'first_frame_is_raw': firstFrameIsRaw,
    'first_frame_ext': firstFrameExt,
  };

  factory VideoCoverPreflightItem.fromJson(Map<String, dynamic> json) =>
      VideoCoverPreflightItem(
        key: json['key'] as String? ?? '',
        senderPath: json['sender_path'] as String?,
        title: json['title'] as String? ?? '',
        artist: json['artist'] as String? ?? '',
        album: json['album'] as String?,
        durationMs: json['duration_ms'] as int?,
        videoCoverHash:
            (json['video_cover_hash'] as String? ?? '').toLowerCase(),
        videoSizeBytes: (json['video_size_bytes'] as int?) ?? 0,
        videoExt: json['video_ext'] as String? ?? 'mp4',
        updatedAtMillis: (json['updated_at_millis'] as int?) ?? 0,
        firstFrameArtworkHash:
            (json['first_frame_artwork_hash'] as String? ?? '').toLowerCase(),
        firstFrameBlobMd5:
            (json['first_frame_blob_md5'] as String? ?? '').toLowerCase(),
        firstFrameSizeBytes: (json['first_frame_size_bytes'] as int?) ?? 0,
        firstFrameIsRaw: json['first_frame_is_raw'] as bool? ?? false,
        firstFrameExt: json['first_frame_ext'] as String? ?? 'webp',
      );
}

/// 方案 A 汇总冲突弹窗中的单条冲突记录。
class MetadataConflictItem {
  final LanMetadataScope scope;
  final String key;
  final String title;
  final String? subtitle;
  final String? artworkHash;
  final String? senderPath;
  final MetadataConflictAction defaultAction;
  final int localUpdatedAtMillis;
  final int incomingUpdatedAtMillis;
  final String? localSourceLabel;
  final String? incomingSourceLabel;

  const MetadataConflictItem({
    required this.scope,
    required this.key,
    required this.title,
    this.subtitle,
    this.artworkHash,
    this.senderPath,
    required this.defaultAction,
    this.localUpdatedAtMillis = 0,
    this.incomingUpdatedAtMillis = 0,
    this.localSourceLabel,
    this.incomingSourceLabel,
  });

  Map<String, dynamic> toJson() => {
    'scope': scope.name,
    'key': key,
    'title': title,
    if (subtitle != null) 'subtitle': subtitle,
    if (artworkHash != null) 'artwork_hash': artworkHash,
    if (senderPath != null) 'sender_path': senderPath,
    'default_action': defaultAction.name,
    'local_updated_at_millis': localUpdatedAtMillis,
    'incoming_updated_at_millis': incomingUpdatedAtMillis,
    if (localSourceLabel != null) 'local_source_label': localSourceLabel,
    if (incomingSourceLabel != null)
      'incoming_source_label': incomingSourceLabel,
  };

  factory MetadataConflictItem.fromJson(Map<String, dynamic> json) {
    final scope = LanMetadataScope.values
        .where((e) => e.name == json['scope'])
        .firstOrNull ??
        LanMetadataScope.lyrics;
    final defaultAction = json['default_action'] == 'overwrite'
        ? MetadataConflictAction.overwrite
        : MetadataConflictAction.skip;
    return MetadataConflictItem(
      scope: scope,
      key: json['key'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String?,
      artworkHash: json['artwork_hash'] as String?,
      senderPath: json['sender_path'] as String?,
      defaultAction: defaultAction,
      localUpdatedAtMillis: (json['local_updated_at_millis'] as int?) ?? 0,
      incomingUpdatedAtMillis:
          (json['incoming_updated_at_millis'] as int?) ?? 0,
      localSourceLabel: json['local_source_label'] as String?,
      incomingSourceLabel: json['incoming_source_label'] as String?,
    );
  }
}

/// `POST /api/metadata/sync/preflight` 响应。
class MetadataPreflightResponse {
  final Map<LanMetadataScope, List<MetadataConflictItem>> conflictsByScope;
  final Map<LanMetadataScope, LanSyncScopeResult> nonConflictCounts;

  const MetadataPreflightResponse({
    required this.conflictsByScope,
    required this.nonConflictCounts,
  });

  bool get hasConflicts =>
      conflictsByScope.values.any((items) => items.isNotEmpty);

  int get totalConflicts =>
      conflictsByScope.values.fold<int>(0, (sum, list) => sum + list.length);

  Map<String, dynamic> toJson() => {
    'conflicts': {
      for (final entry in conflictsByScope.entries)
        if (entry.value.isNotEmpty)
          entry.key.name: entry.value.map((e) => e.toJson()).toList(growable: false),
    },
    'non_conflict_counts': {
      for (final entry in nonConflictCounts.entries)
        entry.key.name: entry.value.toJson(),
    },
  };

  factory MetadataPreflightResponse.fromJson(Map<String, dynamic> json) {
    final conflicts = <LanMetadataScope, List<MetadataConflictItem>>{};
    final rawConflicts = json['conflicts'];
    if (rawConflicts is Map) {
      rawConflicts.forEach((key, value) {
        if (key is String && value is List) {
          final scope = LanMetadataScope.values
              .where((e) => e.name == key)
              .firstOrNull;
          if (scope != null) {
            conflicts[scope] = value
                .whereType<Map<String, dynamic>>()
                .map(MetadataConflictItem.fromJson)
                .toList(growable: false);
          }
        }
      });
    }
    final counts = <LanMetadataScope, LanSyncScopeResult>{};
    final rawCounts = json['non_conflict_counts'];
    if (rawCounts is Map) {
      rawCounts.forEach((key, value) {
        if (key is String && value is Map<String, dynamic>) {
          final scope = LanMetadataScope.values
              .where((e) => e.name == key)
              .firstOrNull;
          if (scope != null) {
            counts[scope] = LanSyncScopeResult.fromJson(value);
          }
        }
      });
    }
    return MetadataPreflightResponse(
      conflictsByScope: conflicts,
      nonConflictCounts: counts,
    );
  }
}

/// 发送端提交至 `POST /api/metadata/sync/resolve` 的冲突裁决结果。
class MetadataConflictResolution {
  final Map<LanMetadataScope, Set<String>> overwriteKeysByScope;
  final Map<LanMetadataScope, Set<String>> skipKeysByScope;

  const MetadataConflictResolution({
    this.overwriteKeysByScope = const {},
    this.skipKeysByScope = const {},
  });

  factory MetadataConflictResolution.fromDefaults(
    MetadataPreflightResponse preflight,
  ) {
    final overwrite = <LanMetadataScope, Set<String>>{};
    final skip = <LanMetadataScope, Set<String>>{};
    for (final entry in preflight.conflictsByScope.entries) {
      for (final item in entry.value) {
        if (item.defaultAction == MetadataConflictAction.overwrite) {
          overwrite.putIfAbsent(entry.key, () => <String>{}).add(item.key);
        } else {
          skip.putIfAbsent(entry.key, () => <String>{}).add(item.key);
        }
      }
    }
    return MetadataConflictResolution(
      overwriteKeysByScope: overwrite,
      skipKeysByScope: skip,
    );
  }

  Map<String, dynamic> toJson() => {
    'overwrite_keys': {
      for (final entry in overwriteKeysByScope.entries)
        entry.key.name: entry.value.toList(growable: false),
    },
    'skip_keys': {
      for (final entry in skipKeysByScope.entries)
        entry.key.name: entry.value.toList(growable: false),
    },
  };

  factory MetadataConflictResolution.fromJson(Map<String, dynamic> json) {
    Map<LanMetadataScope, Set<String>> parseMap(Object? raw) {
      final result = <LanMetadataScope, Set<String>>{};
      if (raw is Map) {
        raw.forEach((key, value) {
          if (key is String && value is List) {
            final scope = LanMetadataScope.values
                .where((e) => e.name == key)
                .firstOrNull;
            if (scope != null) {
              result[scope] = value.whereType<String>().toSet();
            }
          }
        });
      }
      return result;
    }

    return MetadataConflictResolution(
      overwriteKeysByScope: parseMap(json['overwrite_keys']),
      skipKeysByScope: parseMap(json['skip_keys']),
    );
  }
}

/// 需要通过 `POST /api/metadata/sync/media/blob?type=artwork` 推送的去重封面描述。
class MetadataNeededArtwork {
  final String artworkHash;
  final String blobMd5;
  final int sizeBytes;
  final bool isRawOriginal;
  final String ext;

  const MetadataNeededArtwork({
    required this.artworkHash,
    required this.blobMd5,
    required this.sizeBytes,
    required this.isRawOriginal,
    required this.ext,
  });

  Map<String, dynamic> toJson() => {
    'artwork_hash': artworkHash,
    'blob_md5': blobMd5,
    'size_bytes': sizeBytes,
    'is_raw_original': isRawOriginal,
    'ext': ext,
  };

  factory MetadataNeededArtwork.fromJson(Map<String, dynamic> json) =>
      MetadataNeededArtwork(
        artworkHash: (json['artwork_hash'] as String? ?? '').toLowerCase(),
        blobMd5: (json['blob_md5'] as String? ?? '').toLowerCase(),
        sizeBytes: (json['size_bytes'] as int?) ?? 0,
        isRawOriginal: json['is_raw_original'] as bool? ?? false,
        ext: json['ext'] as String? ?? 'webp',
      );
}

/// 需要通过 `POST /api/metadata/sync/media/blob?type=video` 推送的去重视频描述。
class MetadataNeededVideo {
  final String videoCoverHash;
  final int sizeBytes;
  final String ext;

  const MetadataNeededVideo({
    required this.videoCoverHash,
    required this.sizeBytes,
    required this.ext,
  });

  Map<String, dynamic> toJson() => {
    'video_cover_hash': videoCoverHash,
    'size_bytes': sizeBytes,
    'ext': ext,
  };

  factory MetadataNeededVideo.fromJson(Map<String, dynamic> json) =>
      MetadataNeededVideo(
        videoCoverHash:
            (json['video_cover_hash'] as String? ?? '').toLowerCase(),
        sizeBytes: (json['size_bytes'] as int?) ?? 0,
        ext: json['ext'] as String? ?? 'mp4',
      );
}

/// `POST /api/metadata/sync/resolve` 返回的最小上传集合。
class MetadataResolveResponse {
  final Set<String> neededLyricsKeys;
  final Set<String> neededPaletteHashes;
  final List<MetadataNeededArtwork> neededArtworks;
  final List<MetadataNeededVideo> neededVideos;

  const MetadataResolveResponse({
    this.neededLyricsKeys = const {},
    this.neededPaletteHashes = const {},
    this.neededArtworks = const [],
    this.neededVideos = const [],
  });

  int get totalNeededBytes =>
      neededArtworks.fold<int>(0, (sum, a) => sum + a.sizeBytes) +
      neededVideos.fold<int>(0, (sum, v) => sum + v.sizeBytes);

  Map<String, dynamic> toJson() => {
    'needed_lyrics_keys': neededLyricsKeys.toList(growable: false),
    'needed_palette_hashes': neededPaletteHashes.toList(growable: false),
    'needed_artworks': neededArtworks
        .map((e) => e.toJson())
        .toList(growable: false),
    'needed_videos': neededVideos.map((e) => e.toJson()).toList(growable: false),
  };

  factory MetadataResolveResponse.fromJson(Map<String, dynamic> json) =>
      MetadataResolveResponse(
        neededLyricsKeys:
            (json['needed_lyrics_keys'] as List<dynamic>?)
                ?.whereType<String>()
                .toSet() ??
            const {},
        neededPaletteHashes:
            (json['needed_palette_hashes'] as List<dynamic>?)
                ?.whereType<String>()
                .toSet() ??
            const {},
        neededArtworks:
            (json['needed_artworks'] as List<dynamic>?)
                ?.whereType<Map<String, dynamic>>()
                .map(MetadataNeededArtwork.fromJson)
                .toList(growable: false) ??
            const [],
        neededVideos:
            (json['needed_videos'] as List<dynamic>?)
                ?.whereType<Map<String, dynamic>>()
                .map(MetadataNeededVideo.fromJson)
                .toList(growable: false) ??
            const [],
      );
}
