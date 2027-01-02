import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:vynody/player/lyrics/lyrics_service.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/metadata/remote_song_matcher.dart';
import 'package:vynody/player/metadata/video_cover_service.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/player/sharing/lan_sync_models.dart';
import 'package:vynody/player/sharing/lan_sync_protocol.dart';
import 'package:vynody/player/sharing/lyrics_import_conflict.dart';
import 'package:vynody/player/sharing/metadata_sync_models.dart';
import 'package:vynody/player/sharing/metadata_sync_session_store.dart';
import 'package:vynody/utils/artwork_signature.dart';

/// 接收端元数据同步核心逻辑：
/// - `runPreflight`：纯内存曲目匹配与冲突判定（零 DB 写入）；
/// - `applyResolution`：根据用户裁决与本地去重返回最小上传集合；
/// - `importPalettes`：保留时间戳批量合并配色方案；
/// - `commitMedia`：零重编码落盘静态封面与视频封面，并汇总最终分 scope 回执。
class MetadataSyncImporter {
  MetadataSyncImporter(
    this._db, {
    Future<Directory> Function()? videoCoversDirProvider,
  }) : _videoCoversDirProvider = videoCoversDirProvider;

  final MetadataDatabase _db;
  final Future<Directory> Function()? _videoCoversDirProvider;

  /// 纯内存预检：不写入任何数据库表或缓存文件。
  Future<MetadataPreflightResponse> runPreflight(
    MetadataSyncSession session,
    Map<String, dynamic> preflightJson,
  ) async {
    final matcher = await RemoteSongMatcher.build(db: _db);
    final allSongs = await _db.getAllSongMetadata();
    final songsByPath = <String, SongMetadata>{
      for (final song in allSongs) _normalizeKey(song.path): song,
    };

    final conflictsByScope = <LanMetadataScope, List<MetadataConflictItem>>{};
    final nonConflictCounts = <LanMetadataScope, LanSyncScopeResult>{};

    // --- 歌词 ---
    final lyricsItemsByKey = <String, LyricsPreflightItem>{};
    final lyricsItemKeyByTargetKey = <String, String>{};
    final lyricsMatchedSongPathByKey = <String, String>{};
    final lyricsMatchedCacheKeyByKey = <String, String>{};
    final lyricsAutoApplyKeys = <String>{};
    final lyricsAutoSkipKeys = <String>{};
    final lyricsConflictsByKey = <String, MetadataConflictItem>{};

    if (session.scopes.contains(LanMetadataScope.lyrics)) {
      final rawLyrics = preflightJson['lyrics'] as List<dynamic>? ?? const [];
      final parsedItems = rawLyrics
          .whereType<Map<String, dynamic>>()
          .map(LyricsPreflightItem.fromJson)
          .where((e) => e.key.isNotEmpty)
          .toList(growable: false);

      final matchedEntries =
          <({
            LyricsPreflightItem item,
            SongMetadata song,
            String targetKey,
            String cacheKey,
            int matchCount,
          })>[];
      final cacheKeysToFetch = <String>{};
      var matched = 0;
      var missing = 0;
      var skipped = 0;
      final missingSamples = <String>[];

      for (final item in parsedItems) {
        lyricsItemsByKey[item.key] = item;
        final resolved = await _matchSongs(
          matcher: matcher,
          songsByPath: songsByPath,
          senderPath: item.senderPath,
          title: item.title,
          artist: item.artist,
          album: item.album,
          durationMs: item.durationMs,
          allowRemote: true,
        );
        switch (resolved.status) {
          case _MatchStatus.missing:
            missing++;
            _pushSample(missingSamples, item.title);
          case _MatchStatus.remoteSkipped:
            skipped++;
          case _MatchStatus.matched:
            final seenCacheKeys = <String>{};
            final matchCount = resolved.songs.length;
            for (final song in resolved.songs) {
              final cacheKey = _lyricsCacheKeyOf(song);
              if (!seenCacheKeys.add(cacheKey)) continue;
              matched++;
              final targetKey = _targetKey(item.key, song.path, matchCount);
              matchedEntries.add((
                item: item,
                song: song,
                targetKey: targetKey,
                cacheKey: cacheKey,
                matchCount: matchCount,
              ));
              cacheKeysToFetch.add(cacheKey);
            }
        }
      }

      final localCaches = cacheKeysToFetch.isEmpty
          ? const <String, LyricsCacheRecord>{}
          : await _db.getLyricsCachesByKeys(cacheKeysToFetch);
      final conflicts = <MetadataConflictItem>[];
      var autoAdded = 0;

      for (final entry in matchedEntries) {
        final item = entry.item;
        final song = entry.song;
        final targetKey = entry.targetKey;
        final cacheKey = entry.cacheKey;
        lyricsItemKeyByTargetKey[targetKey] = item.key;
        lyricsMatchedSongPathByKey[targetKey] = song.path;
        lyricsMatchedCacheKeyByKey[targetKey] = cacheKey;

        final local = localCaches[cacheKey];
        if (local == null || local.source == LyricsCacheSource.none) {
          lyricsAutoApplyKeys.add(targetKey);
          autoAdded++;
          continue;
        }
        final localHash = lyricsContentHashOf(local);
        if (item.contentHash.isNotEmpty && localHash == item.contentHash) {
          lyricsAutoSkipKeys.add(targetKey);
          skipped++;
          continue;
        }
        final incomingSource = LyricsCacheSource.fromDbValue(item.source);
        final decision = decideLyricsImport(
          localSource: local.source,
          localUpdatedAtMillis: local.updatedAtMillis,
          incomingSource: incomingSource,
          incomingUpdatedAtMillis: item.updatedAtMillis,
        );
        final conflict = MetadataConflictItem(
          scope: LanMetadataScope.lyrics,
          key: targetKey,
          title: item.title.isEmpty ? song.title : item.title,
          subtitle: _conflictSubtitle(
            item.artist.isEmpty ? song.artist : item.artist,
            song.path,
            entry.matchCount,
          ),
          senderPath: item.senderPath,
          defaultAction: decision == LyricsImportOutcome.skipped
              ? MetadataConflictAction.skip
              : MetadataConflictAction.overwrite,
          localUpdatedAtMillis: local.updatedAtMillis,
          incomingUpdatedAtMillis: item.updatedAtMillis,
          localSourceLabel: local.source.dbValue,
          incomingSourceLabel: item.source,
        );
        lyricsConflictsByKey[targetKey] = conflict;
        conflicts.add(conflict);
      }

      if (conflicts.isNotEmpty) {
        conflictsByScope[LanMetadataScope.lyrics] = conflicts;
      }
      nonConflictCounts[LanMetadataScope.lyrics] = LanSyncScopeResult(
        matched: matched,
        added: autoAdded,
        skipped: skipped,
        missing: missing,
        missingSamples: missingSamples,
      );
    }

    // --- 配色方案 ---
    final paletteItemsByHash = <String, PalettePreflightItem>{};
    final paletteAutoApplyHashes = <String>{};
    final paletteAutoSkipHashes = <String>{};
    final paletteConflictsByHash = <String, MetadataConflictItem>{};

    if (session.scopes.contains(LanMetadataScope.palettes)) {
      final rawPalettes =
          preflightJson['palettes'] as List<dynamic>? ?? const [];
      final localRecords = await _db.getAllArtworkPaletteRecords();
      final localByHash = <String, ArtworkPaletteRecord>{
        for (final r in localRecords) r.artworkHash.toLowerCase(): r,
      };

      final conflicts = <MetadataConflictItem>[];
      var autoAdded = 0;
      var skipped = 0;

      for (final raw in rawPalettes.whereType<Map<String, dynamic>>()) {
        final item = PalettePreflightItem.fromJson(raw);
        if (!isValidHex32(item.artworkHash) ||
            item.sizeBytes <= 0 ||
            item.sizeBytes > LanSyncLimits.maxPaletteBlobBytes) {
          skipped++;
          continue;
        }
        paletteItemsByHash[item.artworkHash] = item;
        final local = localByHash[item.artworkHash];
        if (local == null) {
          paletteAutoApplyHashes.add(item.artworkHash);
          autoAdded++;
          continue;
        }
        final localMd5 = artworkBytesMd5(local.profileBlob);
        if (item.profileMd5.isNotEmpty && localMd5 == item.profileMd5) {
          paletteAutoSkipHashes.add(item.artworkHash);
          skipped++;
          continue;
        }
        final conflict = MetadataConflictItem(
          scope: LanMetadataScope.palettes,
          key: item.artworkHash,
          title: item.artworkHash.substring(0, 8),
          artworkHash: item.artworkHash,
          defaultAction: item.updatedAtMillis > local.updatedAtMillis
              ? MetadataConflictAction.overwrite
              : MetadataConflictAction.skip,
          localUpdatedAtMillis: local.updatedAtMillis,
          incomingUpdatedAtMillis: item.updatedAtMillis,
        );
        paletteConflictsByHash[item.artworkHash] = conflict;
        conflicts.add(conflict);
      }

      if (conflicts.isNotEmpty) {
        conflictsByScope[LanMetadataScope.palettes] = conflicts;
      }
      nonConflictCounts[LanMetadataScope.palettes] = LanSyncScopeResult(
        matched: paletteItemsByHash.length,
        added: autoAdded,
        skipped: skipped,
      );
    }

    // --- 视频封面（先匹配，以便执行「同曲视频优先于静态封面」） ---
    final videoItemsByKey = <String, VideoCoverPreflightItem>{};
    final videoItemKeyByTargetKey = <String, String>{};
    final videoMatchedSongPathByKey = <String, String>{};
    final videoAutoApplyKeys = <String>{};
    final videoAutoSkipKeys = <String>{};
    final videoConflictsByKey = <String, MetadataConflictItem>{};
    final videoLocalUpdatedAtByKey = <String, int>{};
    final videoMatchedSongPaths = <String>{};

    if (session.scopes.contains(LanMetadataScope.videoCover)) {
      final rawVideos =
          preflightJson['video_covers'] as List<dynamic>? ?? const [];
      final conflicts = <MetadataConflictItem>[];
      var matched = 0;
      var autoAdded = 0;
      var skipped = 0;
      var missing = 0;
      final missingSamples = <String>[];

      for (final raw in rawVideos.whereType<Map<String, dynamic>>()) {
        final item = VideoCoverPreflightItem.fromJson(raw);
        if (item.key.isEmpty ||
            !isValidHex32(item.videoCoverHash) ||
            !isValidHex32(item.firstFrameArtworkHash)) {
          skipped++;
          continue;
        }
        videoItemsByKey[item.key] = item;

        final resolved = await _matchSongs(
          matcher: matcher,
          songsByPath: songsByPath,
          senderPath: item.senderPath,
          title: item.title,
          artist: item.artist,
          album: item.album,
          durationMs: item.durationMs,
          allowRemote: false,
        );
        switch (resolved.status) {
          case _MatchStatus.missing:
            missing++;
            _pushSample(missingSamples, item.title);
          case _MatchStatus.remoteSkipped:
            skipped++;
          case _MatchStatus.matched:
            final matchCount = resolved.songs.length;
            for (final song in resolved.songs) {
              matched++;
              final normPath = _normalizeKey(song.path);
              final targetKey = _targetKey(item.key, song.path, matchCount);
              videoItemKeyByTargetKey[targetKey] = item.key;
              videoMatchedSongPathByKey[targetKey] = song.path;
              videoMatchedSongPaths.add(normPath);
              videoLocalUpdatedAtByKey[targetKey] = song.artworkUpdatedAt ?? 0;

              final localVideoPath = song.videoCoverPath;
              final localVideoHash = extractArtworkHashFromPath(localVideoPath);
              final localHasVideo =
                  localVideoPath != null &&
                  localVideoPath.isNotEmpty &&
                  File(localVideoPath).existsSync(); // scoped_file_access: allow-private-io

              if (!localHasVideo) {
                videoAutoApplyKeys.add(targetKey);
                autoAdded++;
              } else if (localVideoHash == item.videoCoverHash) {
                final localArtHash = resolveArtworkHashSync(
                  artworkPath: song.artworkPath,
                  thumbnailPath: song.thumbnailPath,
                );
                if (localArtHash == item.firstFrameArtworkHash) {
                  videoAutoSkipKeys.add(targetKey);
                  skipped++;
                } else {
                  // 视频相同但首帧配色 Hash 不同：直接补拉首帧，不弹冲突框。
                  videoAutoApplyKeys.add(targetKey);
                }
              } else {
                final conflict = MetadataConflictItem(
                  scope: LanMetadataScope.videoCover,
                  key: targetKey,
                  title: item.title.isEmpty ? song.title : item.title,
                  subtitle: _conflictSubtitle(
                    item.artist.isEmpty ? song.artist : item.artist,
                    song.path,
                    matchCount,
                  ),
                  artworkHash: item.firstFrameArtworkHash,
                  senderPath: item.senderPath,
                  defaultAction:
                      item.updatedAtMillis > (song.artworkUpdatedAt ?? 0)
                      ? MetadataConflictAction.overwrite
                      : MetadataConflictAction.skip,
                  localUpdatedAtMillis: song.artworkUpdatedAt ?? 0,
                  incomingUpdatedAtMillis: item.updatedAtMillis,
                );
                videoConflictsByKey[targetKey] = conflict;
                conflicts.add(conflict);
              }
            }
        }
      }

      if (conflicts.isNotEmpty) {
        conflictsByScope[LanMetadataScope.videoCover] = conflicts;
      }
      nonConflictCounts[LanMetadataScope.videoCover] = LanSyncScopeResult(
        matched: matched,
        added: autoAdded,
        skipped: skipped,
        missing: missing,
        missingSamples: missingSamples,
      );
    }

    // --- 自定义静态封面 ---
    final artworkItemsByKey = <String, ArtworkPreflightItem>{};
    final artworkItemKeyByTargetKey = <String, String>{};
    final artworkMatchedSongPathByKey = <String, String>{};
    final artworkAutoApplyKeys = <String>{};
    final artworkAutoSkipKeys = <String>{};
    final artworkConflictsByKey = <String, MetadataConflictItem>{};
    final artworkLocalUpdatedAtByKey = <String, int>{};

    if (session.scopes.contains(LanMetadataScope.customArtwork)) {
      final rawArtworks =
          preflightJson['artworks'] as List<dynamic>? ?? const [];
      final conflicts = <MetadataConflictItem>[];
      var matched = 0;
      var autoAdded = 0;
      var skipped = 0;
      var missing = 0;
      final missingSamples = <String>[];

      for (final raw in rawArtworks.whereType<Map<String, dynamic>>()) {
        final item = ArtworkPreflightItem.fromJson(raw);
        if (item.key.isEmpty ||
            !isValidHex32(item.artworkHash) ||
            !isValidHex32(item.blobMd5)) {
          skipped++;
          continue;
        }
        artworkItemsByKey[item.key] = item;

        final resolved = await _matchSongs(
          matcher: matcher,
          songsByPath: songsByPath,
          senderPath: item.senderPath,
          title: item.title,
          artist: item.artist,
          album: item.album,
          durationMs: item.durationMs,
          allowRemote: false,
        );
        switch (resolved.status) {
          case _MatchStatus.missing:
            missing++;
            _pushSample(missingSamples, item.title);
          case _MatchStatus.remoteSkipped:
            skipped++;
          case _MatchStatus.matched:
            final matchCount = resolved.songs.length;
            for (final song in resolved.songs) {
              matched++;
              final normPath = _normalizeKey(song.path);
              final targetKey = _targetKey(item.key, song.path, matchCount);
              artworkItemKeyByTargetKey[targetKey] = item.key;
              artworkMatchedSongPathByKey[targetKey] = song.path;
              artworkLocalUpdatedAtByKey[targetKey] = song.artworkUpdatedAt ?? 0;

              // 同曲本次同时命中视频封面，或本机已有活跃视频封面：视频优先，静态项跳过。
              final localHasActiveVideo =
                  song.videoCoverPath != null &&
                  song.videoCoverPath!.isNotEmpty &&
                  File(song.videoCoverPath!).existsSync(); // scoped_file_access: allow-private-io
              if (videoMatchedSongPaths.contains(normPath) ||
                  localHasActiveVideo) {
                artworkAutoSkipKeys.add(targetKey);
                skipped++;
                continue;
              }

              final localHash = resolveArtworkHashSync(
                artworkPath: song.artworkPath,
                thumbnailPath: song.thumbnailPath,
              );
              final localCacheOk =
                  localHash == item.artworkHash &&
                  song.artworkPath != null &&
                  File(song.artworkPath!).existsSync(); // scoped_file_access: allow-private-io
              if (localCacheOk) {
                artworkAutoSkipKeys.add(targetKey);
                skipped++;
                continue;
              }

              if (song.artworkSource == ArtworkSource.auto) {
                // 自动来源被远端自定义封面升级为自定义封面不属于冲突。
                artworkAutoApplyKeys.add(targetKey);
                autoAdded++;
                continue;
              }

              final conflict = MetadataConflictItem(
                scope: LanMetadataScope.customArtwork,
                key: targetKey,
                title: item.title.isEmpty ? song.title : item.title,
                subtitle: _conflictSubtitle(
                  item.artist.isEmpty ? song.artist : item.artist,
                  song.path,
                  matchCount,
                ),
                artworkHash: item.artworkHash,
                senderPath: item.senderPath,
                defaultAction:
                    item.updatedAtMillis > (song.artworkUpdatedAt ?? 0)
                    ? MetadataConflictAction.overwrite
                    : MetadataConflictAction.skip,
                localUpdatedAtMillis: song.artworkUpdatedAt ?? 0,
                incomingUpdatedAtMillis: item.updatedAtMillis,
                localSourceLabel: _artworkSourceLabel(song.artworkSource),
                incomingSourceLabel: _artworkSourceLabel(item.artworkSource),
              );
              artworkConflictsByKey[targetKey] = conflict;
              conflicts.add(conflict);
            }
        }
      }

      if (conflicts.isNotEmpty) {
        conflictsByScope[LanMetadataScope.customArtwork] = conflicts;
      }
      nonConflictCounts[LanMetadataScope.customArtwork] = LanSyncScopeResult(
        matched: matched,
        added: autoAdded,
        skipped: skipped,
        missing: missing,
        missingSamples: missingSamples,
      );
    }

    final response = MetadataPreflightResponse(
      conflictsByScope: conflictsByScope,
      nonConflictCounts: nonConflictCounts,
    );

    session.preflightPlan = MetadataPreflightPlan(
      scopes: session.scopes,
      response: response,
      lyricsItemsByKey: lyricsItemsByKey,
      lyricsItemKeyByTargetKey: lyricsItemKeyByTargetKey,
      lyricsMatchedSongPathByKey: lyricsMatchedSongPathByKey,
      lyricsMatchedCacheKeyByKey: lyricsMatchedCacheKeyByKey,
      lyricsAutoApplyKeys: lyricsAutoApplyKeys,
      lyricsAutoSkipKeys: lyricsAutoSkipKeys,
      lyricsConflictsByKey: lyricsConflictsByKey,
      paletteItemsByHash: paletteItemsByHash,
      paletteAutoApplyHashes: paletteAutoApplyHashes,
      paletteAutoSkipHashes: paletteAutoSkipHashes,
      paletteConflictsByHash: paletteConflictsByHash,
      artworkItemsByKey: artworkItemsByKey,
      artworkItemKeyByTargetKey: artworkItemKeyByTargetKey,
      artworkMatchedSongPathByKey: artworkMatchedSongPathByKey,
      artworkAutoApplyKeys: artworkAutoApplyKeys,
      artworkAutoSkipKeys: artworkAutoSkipKeys,
      artworkConflictsByKey: artworkConflictsByKey,
      artworkLocalUpdatedAtByKey: artworkLocalUpdatedAtByKey,
      videoItemsByKey: videoItemsByKey,
      videoItemKeyByTargetKey: videoItemKeyByTargetKey,
      videoMatchedSongPathByKey: videoMatchedSongPathByKey,
      videoAutoApplyKeys: videoAutoApplyKeys,
      videoAutoSkipKeys: videoAutoSkipKeys,
      videoConflictsByKey: videoConflictsByKey,
      videoLocalUpdatedAtByKey: videoLocalUpdatedAtByKey,
    );
    session.state = MetadataSyncSessionState.preflighted;
    session.touch();
    return response;
  }

  /// 应用发送端提交的冲突裁决并计算最小上传集合（白名单）。
  Future<MetadataResolveResponse> applyResolution(
    MetadataSyncSession session,
    MetadataConflictResolution resolution,
  ) async {
    final plan = session.preflightPlan;
    if (plan == null) {
      throw StateError('Preflight has not been executed for session ${session.token}');
    }

    session.neededLyricsKeys.clear();
    session.forceOverwriteLyricsKeys.clear();
    session.forceOverwriteLyricsSenderPaths.clear();
    session.forceOverwriteLyricsCacheKeys.clear();
    session.skipLyricsCacheKeys.clear();
    session.neededPaletteHashes.clear();
    session.forceOverwritePaletteHashes.clear();
    session.neededArtworks.clear();
    session.neededVideos.clear();
    session.pendingArtworkBindings.clear();
    session.pendingVideoBindings.clear();
    session.baseScopeResults.clear();

    // 1. 歌词
    if (plan.scopes.contains(LanMetadataScope.lyrics)) {
      final base =
          plan.response.nonConflictCounts[LanMetadataScope.lyrics] ??
          const LanSyncScopeResult();
      var skipped = base.skipped;
      for (final targetKey in plan.lyricsAutoApplyKeys) {
        final itemKey = plan.lyricsItemKeyByTargetKey[targetKey];
        if (itemKey != null) {
          session.neededLyricsKeys.add(itemKey);
        }
      }
      for (final targetKey in plan.lyricsAutoSkipKeys) {
        final cacheKey = plan.lyricsMatchedCacheKeyByKey[targetKey];
        if (cacheKey != null) {
          session.skipLyricsCacheKeys.add(cacheKey);
        }
      }

      final overwriteSet =
          resolution.overwriteKeysByScope[LanMetadataScope.lyrics] ?? const {};
      final skipSet =
          resolution.skipKeysByScope[LanMetadataScope.lyrics] ?? const {};

      for (final entry in plan.lyricsConflictsByKey.entries) {
        final targetKey = entry.key;
        final conflict = entry.value;
        final shouldOverwrite = _resolveDecision(
          key: targetKey,
          defaultAction: conflict.defaultAction,
          overwriteSet: overwriteSet,
          skipSet: skipSet,
        );
        final cacheKey = plan.lyricsMatchedCacheKeyByKey[targetKey];
        if (shouldOverwrite) {
          final itemKey = plan.lyricsItemKeyByTargetKey[targetKey];
          if (itemKey != null) {
            session.neededLyricsKeys.add(itemKey);
          }
          session.forceOverwriteLyricsKeys.add(targetKey);
          if (cacheKey != null) {
            session.forceOverwriteLyricsCacheKeys.add(cacheKey);
          }
        } else {
          skipped++;
          if (cacheKey != null) {
            session.skipLyricsCacheKeys.add(cacheKey);
          }
        }
      }

      session.baseScopeResults[LanMetadataScope.lyrics] = LanSyncScopeResult(
        matched: base.matched,
        skipped: skipped,
        missing: base.missing,
        ambiguous: base.ambiguous,
        missingSamples: base.missingSamples,
        ambiguousSamples: base.ambiguousSamples,
      );
    }

    // 2. 配色
    if (plan.scopes.contains(LanMetadataScope.palettes)) {
      final base =
          plan.response.nonConflictCounts[LanMetadataScope.palettes] ??
          const LanSyncScopeResult();
      var skipped = base.skipped;
      session.neededPaletteHashes.addAll(plan.paletteAutoApplyHashes);

      final overwriteSet =
          resolution.overwriteKeysByScope[LanMetadataScope.palettes] ?? const {};
      final skipSet =
          resolution.skipKeysByScope[LanMetadataScope.palettes] ?? const {};

      for (final entry in plan.paletteConflictsByHash.entries) {
        final hash = entry.key;
        final conflict = entry.value;
        final shouldOverwrite = _resolveDecision(
          key: hash,
          defaultAction: conflict.defaultAction,
          overwriteSet: overwriteSet,
          skipSet: skipSet,
        );
        if (shouldOverwrite) {
          session.neededPaletteHashes.add(hash);
          session.forceOverwritePaletteHashes.add(hash);
        } else {
          skipped++;
        }
      }

      session.baseScopeResults[LanMetadataScope.palettes] = LanSyncScopeResult(
        matched: base.matched,
        skipped: skipped,
      );
    }

    final videoCoversDir = await _resolveVideoCoversDir();

    // 3. 视频封面
    if (plan.scopes.contains(LanMetadataScope.videoCover)) {
      final base =
          plan.response.nonConflictCounts[LanMetadataScope.videoCover] ??
          const LanSyncScopeResult();
      var skipped = base.skipped;

      final overwriteSet =
          resolution.overwriteKeysByScope[LanMetadataScope.videoCover] ??
          const {};
      final skipSet =
          resolution.skipKeysByScope[LanMetadataScope.videoCover] ?? const {};

      final approvedKeys = <String, bool>{};
      for (final key in plan.videoAutoApplyKeys) {
        approvedKeys[key] = false;
      }
      for (final entry in plan.videoConflictsByKey.entries) {
        final shouldOverwrite = _resolveDecision(
          key: entry.key,
          defaultAction: entry.value.defaultAction,
          overwriteSet: overwriteSet,
          skipSet: skipSet,
        );
        if (shouldOverwrite) {
          approvedKeys[entry.key] = true;
        } else {
          skipped++;
        }
      }

      for (final entry in approvedKeys.entries) {
        final targetKey = entry.key;
        final itemKey = plan.videoItemKeyByTargetKey[targetKey];
        final item = itemKey == null ? null : plan.videoItemsByKey[itemKey];
        final localSongPath = plan.videoMatchedSongPathByKey[targetKey];
        if (item == null || localSongPath == null) continue;

        final ext = normalizeBlobExtension(item.videoExt, fallback: 'mp4');
        final existingVideoPath = p.join(
          videoCoversDir.path,
          '${item.videoCoverHash}.$ext',
        );
        final needsVideoBlob =
            !File(existingVideoPath).existsSync(); // scoped_file_access: allow-private-io
        if (needsVideoBlob) {
          session.neededVideos.putIfAbsent(
            item.videoCoverHash,
            () => MetadataNeededVideo(
              videoCoverHash: item.videoCoverHash,
              sizeBytes: item.videoSizeBytes,
              ext: ext,
            ),
          );
        }

        final frameExists = await _hasValidArtworkCache(
          item.firstFrameArtworkHash,
        );
        if (!frameExists) {
          session.neededArtworks.putIfAbsent(
            item.firstFrameArtworkHash,
            () => MetadataNeededArtwork(
              artworkHash: item.firstFrameArtworkHash,
              blobMd5: item.firstFrameBlobMd5,
              sizeBytes: item.firstFrameSizeBytes,
              isRawOriginal: item.firstFrameIsRaw,
              ext: normalizeBlobExtension(
                item.firstFrameExt,
                fallback: item.firstFrameIsRaw ? 'jpg' : 'webp',
              ),
            ),
          );
        }

        session.pendingVideoBindings.add(
          PendingVideoBinding(
            key: targetKey,
            localSongPath: localSongPath,
            displayName: item.title.isEmpty ? p.basename(localSongPath) : item.title,
            videoCoverHash: item.videoCoverHash,
            videoSizeBytes: item.videoSizeBytes,
            videoExt: ext,
            incomingUpdatedAtMillis: item.updatedAtMillis,
            localUpdatedAtMillis: plan.videoLocalUpdatedAtByKey[targetKey] ?? 0,
            isForcedOverwrite: entry.value,
            firstFrameArtworkHash: item.firstFrameArtworkHash,
            firstFrameBlobMd5: item.firstFrameBlobMd5,
            firstFrameSizeBytes: item.firstFrameSizeBytes,
            firstFrameIsRaw: item.firstFrameIsRaw,
            firstFrameExt: normalizeBlobExtension(
              item.firstFrameExt,
              fallback: item.firstFrameIsRaw ? 'jpg' : 'webp',
            ),
            needsVideoBlob: needsVideoBlob,
            needsFirstFrameBlob: !frameExists,
          ),
        );
      }

      session.baseScopeResults[LanMetadataScope.videoCover] =
          LanSyncScopeResult(
            matched: base.matched,
            skipped: skipped,
            missing: base.missing,
            ambiguous: base.ambiguous,
            missingSamples: base.missingSamples,
            ambiguousSamples: base.ambiguousSamples,
          );
    }

    // 4. 自定义静态封面
    if (plan.scopes.contains(LanMetadataScope.customArtwork)) {
      final base =
          plan.response.nonConflictCounts[LanMetadataScope.customArtwork] ??
          const LanSyncScopeResult();
      var skipped = base.skipped;

      final overwriteSet =
          resolution.overwriteKeysByScope[LanMetadataScope.customArtwork] ??
          const {};
      final skipSet =
          resolution.skipKeysByScope[LanMetadataScope.customArtwork] ?? const {};

      final approvedKeys = <String, bool>{};
      for (final key in plan.artworkAutoApplyKeys) {
        approvedKeys[key] = false;
      }
      for (final entry in plan.artworkConflictsByKey.entries) {
        final shouldOverwrite = _resolveDecision(
          key: entry.key,
          defaultAction: entry.value.defaultAction,
          overwriteSet: overwriteSet,
          skipSet: skipSet,
        );
        if (shouldOverwrite) {
          approvedKeys[entry.key] = true;
        } else {
          skipped++;
        }
      }

      for (final entry in approvedKeys.entries) {
        final targetKey = entry.key;
        final itemKey = plan.artworkItemKeyByTargetKey[targetKey];
        final item = itemKey == null ? null : plan.artworkItemsByKey[itemKey];
        final localSongPath = plan.artworkMatchedSongPathByKey[targetKey];
        if (item == null || localSongPath == null) continue;

        final cacheOk = await _hasValidArtworkCache(item.artworkHash);
        if (!cacheOk) {
          session.neededArtworks.putIfAbsent(
            item.artworkHash,
            () => MetadataNeededArtwork(
              artworkHash: item.artworkHash,
              blobMd5: item.blobMd5,
              sizeBytes: item.sizeBytes,
              isRawOriginal: item.isRawOriginal,
              ext: normalizeBlobExtension(
                item.ext,
                fallback: item.isRawOriginal ? 'jpg' : 'webp',
              ),
            ),
          );
        }

        session.pendingArtworkBindings.add(
          PendingArtworkBinding(
            key: targetKey,
            localSongPath: localSongPath,
            displayName: item.title.isEmpty ? p.basename(localSongPath) : item.title,
            artworkHash: item.artworkHash,
            artworkSource: item.artworkSource == ArtworkSource.coverCompletion
                ? ArtworkSource.coverCompletion
                : ArtworkSource.userCustom,
            incomingUpdatedAtMillis: item.updatedAtMillis,
            localUpdatedAtMillis:
                plan.artworkLocalUpdatedAtByKey[targetKey] ?? 0,
            isForcedOverwrite: entry.value,
            isRawOriginal: item.isRawOriginal,
            blobMd5: item.blobMd5,
            sizeBytes: item.sizeBytes,
            ext: normalizeBlobExtension(
              item.ext,
              fallback: item.isRawOriginal ? 'jpg' : 'webp',
            ),
            needsBlob: !cacheOk,
          ),
        );
      }

      session.baseScopeResults[LanMetadataScope.customArtwork] =
          LanSyncScopeResult(
            matched: base.matched,
            skipped: skipped,
            missing: base.missing,
            ambiguous: base.ambiguous,
            missingSamples: base.missingSamples,
            ambiguousSamples: base.ambiguousSamples,
          );
    }

    session.state = MetadataSyncSessionState.resolved;
    session.touch();

    return MetadataResolveResponse(
      neededLyricsKeys: Set.unmodifiable(session.neededLyricsKeys),
      neededPaletteHashes: Set.unmodifiable(session.neededPaletteHashes),
      neededArtworks: session.neededArtworks.values.toList(growable: false),
      neededVideos: session.neededVideos.values.toList(growable: false),
    );
  }

  /// 保留时间戳批量合并配色方案（仅允许 `neededPaletteHashes` 白名单内的项）。
  Future<LanSyncScopeResult> importPalettes(
    MetadataSyncSession session,
    List<Map<String, dynamic>> incomingPalettes,
  ) async {
    final base =
        session.baseScopeResults[LanMetadataScope.palettes] ??
        const LanSyncScopeResult();
    final existingRecords = await _db.getAllArtworkPaletteRecords();
    final existingByHash = <String, ArtworkPaletteRecord>{
      for (final r in existingRecords) r.artworkHash.toLowerCase(): r,
    };

    var added = 0;
    var updated = 0;
    var skipped = base.skipped;
    var failed = 0;
    final failedSamples = <String>[];
    final toUpsert = <ArtworkPaletteRecord>[];

    for (final raw in incomingPalettes) {
      final hash = (raw['artwork_hash'] as String? ?? '').trim().toLowerCase();
      final profileB64 = raw['profile_base64'] as String? ?? '';
      final incomingTs = (raw['updated_at_millis'] as int?) ?? 0;

      if (!isValidHex32(hash) ||
          !session.neededPaletteHashes.contains(hash) ||
          profileB64.isEmpty) {
        skipped++;
        continue;
      }

      Uint8List bytes;
      try {
        bytes = base64Decode(profileB64);
      } catch (_) {
        failed++;
        _pushSample(failedSamples, hash);
        continue;
      }
      if (bytes.isEmpty || bytes.length > LanSyncLimits.maxPaletteBlobBytes) {
        failed++;
        _pushSample(failedSamples, hash);
        continue;
      }

      // 基础可解析性校验：确保是合法 JSON 对象。
      try {
        final decoded = jsonDecode(utf8.decode(bytes));
        if (decoded is! Map) {
          failed++;
          _pushSample(failedSamples, hash);
          continue;
        }
      } catch (_) {
        failed++;
        _pushSample(failedSamples, hash);
        continue;
      }

      final local = existingByHash[hash];
      final isForced = session.forceOverwritePaletteHashes.contains(hash);
      if (local == null) {
        toUpsert.add(
          ArtworkPaletteRecord(
            artworkHash: hash,
            profileBlob: bytes,
            updatedAtMillis: incomingTs > 0
                ? incomingTs
                : DateTime.now().millisecondsSinceEpoch,
          ),
        );
        added++;
      } else if (isForced || incomingTs > local.updatedAtMillis) {
        final effectiveTs = isForced
            ? _bumpTimestamp(incoming: incomingTs, local: local.updatedAtMillis)
            : incomingTs;
        toUpsert.add(
          ArtworkPaletteRecord(
            artworkHash: hash,
            profileBlob: bytes,
            updatedAtMillis: effectiveTs,
          ),
        );
        updated++;
      } else {
        skipped++;
      }
    }

    if (toUpsert.isNotEmpty) {
      await _db.upsertArtworkPalettesBatch(toUpsert);
    }

    final result = LanSyncScopeResult(
      matched: base.matched,
      added: added,
      updated: updated,
      skipped: skipped,
      failed: failed,
      failedSamples: failedSamples,
    );
    session.palettesScopeResult = result;
    session.touch();
    return result;
  }

  /// `finish` 阶段收口：绑定已就绪的视频封面与静态封面，并汇总分 scope 回执。
  Future<({LanSyncOutcome outcome, List<SongMetadata> updatedSongs})>
  commitMedia(MetadataSyncSession session) async {
    final updatedSongsByPath = <String, SongMetadata>{};
    final videoCoversDir = await _resolveVideoCoversDir();

    // 1. 绑定视频封面
    var videoAdded = 0;
    var videoUpdated = 0;
    var videoSkipped =
        session.baseScopeResults[LanMetadataScope.videoCover]?.skipped ?? 0;
    var videoFailed = 0;
    final videoFailedSamples = <String>[];

    for (final binding in session.pendingVideoBindings) {
      final existing = await _db.getSongMetadata(binding.localSongPath);
      if (existing == null) {
        videoFailed++;
        _pushSample(videoFailedSamples, binding.displayName);
        continue;
      }

      final destVideoPath =
          session.receivedVideoPaths[binding.videoCoverHash] ??
          p.join(
            videoCoversDir.path,
            '${binding.videoCoverHash}.${binding.videoExt}',
          );
      if (!File(destVideoPath).existsSync()) { // scoped_file_access: allow-private-io
        videoFailed++;
        _pushSample(videoFailedSamples, binding.displayName);
        continue;
      }

      // 首帧就绪检查：若所需首帧缺失或校验失败，不绑定该视频，保证配色一致性。
      Uint8List? frameBytes;
      final frameCacheExists = await _hasValidArtworkCache(
        binding.firstFrameArtworkHash,
      );
      if (frameCacheExists) {
        final cached = await _db.getArtworkCache(binding.firstFrameArtworkHash);
        if (cached?.artworkPath != null &&
            File(cached!.artworkPath!).existsSync()) { // scoped_file_access: allow-private-io
          frameBytes = await File(cached.artworkPath!).readAsBytes(); // scoped_file_access: allow-private-io
        }
      } else {
        final stagedFramePath =
            session.receivedArtworkPaths[binding.firstFrameArtworkHash];
        if (stagedFramePath == null ||
            !File(stagedFramePath).existsSync()) { // scoped_file_access: allow-private-io
          videoFailed++;
          _pushSample(videoFailedSamples, binding.displayName);
          continue;
        }
        frameBytes = await File(stagedFramePath).readAsBytes(); // scoped_file_access: allow-private-io
      }

      if (frameBytes == null || frameBytes.isEmpty) {
        videoFailed++;
        _pushSample(videoFailedSamples, binding.displayName);
        continue;
      }

      final effectiveTs = binding.isForcedOverwrite
          ? _bumpTimestamp(
              incoming: binding.incomingUpdatedAtMillis,
              local: binding.localUpdatedAtMillis,
            )
          : (binding.incomingUpdatedAtMillis > 0
                ? binding.incomingUpdatedAtMillis
                : DateTime.now().millisecondsSinceEpoch);

      final hadVideoBefore =
          existing.videoCoverPath != null &&
          existing.videoCoverPath!.isNotEmpty;

      await VideoCoverService.importVideoCoverForSong(
        songPath: binding.localSongPath,
        sourceVideoPath: destVideoPath,
        stagedVideoPath: destVideoPath,
        preExtractedFrameBytes: frameBytes,
        markAppModified: false,
        artworkUpdatedAt: effectiveTs,
        expectedFirstFrameHash: binding.firstFrameArtworkHash,
        firstFrameIsPreEncodedWebp: frameCacheExists
            ? true
            : !binding.firstFrameIsRaw,
      );
      final updated = await _db.getSongMetadata(binding.localSongPath);
      if (updated != null) {
        updatedSongsByPath[updated.path] = updated;
      }
      if (hadVideoBefore) {
        videoUpdated++;
      } else {
        videoAdded++;
      }
    }

    // 2. 绑定自定义静态封面
    var artAdded = 0;
    var artUpdated = 0;
    var artSkipped =
        session.baseScopeResults[LanMetadataScope.customArtwork]?.skipped ?? 0;
    var artFailed = 0;
    final artFailedSamples = <String>[];

    for (final binding in session.pendingArtworkBindings) {
      final existing = await _db.getSongMetadata(binding.localSongPath);
      if (existing == null) {
        artFailed++;
        _pushSample(artFailedSamples, binding.displayName);
        continue;
      }

      Map<String, dynamic>? savedInfo;
      final cached = await _db.getArtworkCache(binding.artworkHash);
      final cacheReady =
          cached != null &&
          cached.artworkPath != null &&
          File(cached.artworkPath!).existsSync() && // scoped_file_access: allow-private-io
          cached.thumbnailPath != null &&
          File(cached.thumbnailPath!).existsSync(); // scoped_file_access: allow-private-io

      if (cacheReady) {
        savedInfo = {
          'artworkPath': cached.artworkPath,
          'thumbnailPath': cached.thumbnailPath,
          'width': cached.artworkWidth,
          'height': cached.artworkHeight,
          'themeColorsBlob': cached.themeColorsBlob,
        };
      } else {
        final stagedPath = session.receivedArtworkPaths[binding.artworkHash];
        if (stagedPath == null || !File(stagedPath).existsSync()) { // scoped_file_access: allow-private-io
          artFailed++;
          _pushSample(artFailedSamples, binding.displayName);
          continue;
        }
        final bytes = await File(stagedPath).readAsBytes(); // scoped_file_access: allow-private-io
        savedInfo = await MetadataHelper.saveArtworkWithExpectedHash(
          binding.localSongPath,
          bytes,
          binding.artworkHash,
          isPreEncodedWebp: !binding.isRawOriginal,
        );
      }

      if (savedInfo == null) {
        artFailed++;
        _pushSample(artFailedSamples, binding.displayName);
        continue;
      }

      final oldArtPath = existing.artworkPath;
      final effectiveTs = binding.isForcedOverwrite
          ? _bumpTimestamp(
              incoming: binding.incomingUpdatedAtMillis,
              local: binding.localUpdatedAtMillis,
            )
          : (binding.incomingUpdatedAtMillis > 0
                ? binding.incomingUpdatedAtMillis
                : DateTime.now().millisecondsSinceEpoch);

      final updated = await _db.updateSongArtworkFields(
        path: binding.localSongPath,
        artworkPath: savedInfo['artworkPath'] as String?,
        thumbnailPath: savedInfo['thumbnailPath'] as String?,
        artworkWidth: savedInfo['width'] as int?,
        artworkHeight: savedInfo['height'] as int?,
        themeColorsBlob: savedInfo['themeColorsBlob'] as Uint8List?,
        hasArtwork: true,
        artworkSource: binding.artworkSource,
        artworkUpdatedAt: effectiveTs,
      );
      if (oldArtPath != null &&
          oldArtPath.isNotEmpty &&
          oldArtPath != savedInfo['artworkPath']) {
        await MetadataHelper.deleteArtworkFileIfUnreferenced(
          oldArtPath,
          excludingSongPath: binding.localSongPath,
        );
      }
      if (updated != null) {
        updatedSongsByPath[updated.path] = updated;
      }
      if (existing.artworkSource == ArtworkSource.auto) {
        artAdded++;
      } else {
        artUpdated++;
      }
    }

    // 3. 汇总全部 scope 的回执
    final scopeResults = <String, LanSyncScopeResult>{};
    if (session.scopes.contains(LanMetadataScope.lyrics)) {
      final base =
          session.baseScopeResults[LanMetadataScope.lyrics] ??
          const LanSyncScopeResult();
      final actual = session.lyricsScopeResult;
      scopeResults[LanMetadataScope.lyrics.name] = actual == null
          ? base
          : LanSyncScopeResult(
              matched: base.matched,
              added: actual.added,
              updated: actual.updated,
              skipped: base.skipped + actual.skipped,
              missing: base.missing,
              ambiguous: base.ambiguous,
              failed: actual.failed,
              missingSamples: base.missingSamples,
              ambiguousSamples: base.ambiguousSamples,
              failedSamples: actual.failedSamples,
            );
    }
    if (session.scopes.contains(LanMetadataScope.palettes)) {
      scopeResults[LanMetadataScope.palettes.name] =
          session.palettesScopeResult ??
          session.baseScopeResults[LanMetadataScope.palettes] ??
          const LanSyncScopeResult();
    }
    if (session.scopes.contains(LanMetadataScope.customArtwork)) {
      final base =
          session.baseScopeResults[LanMetadataScope.customArtwork] ??
          const LanSyncScopeResult();
      scopeResults[LanMetadataScope.customArtwork.name] = LanSyncScopeResult(
        matched: base.matched,
        added: artAdded,
        updated: artUpdated,
        skipped: artSkipped,
        missing: base.missing,
        ambiguous: base.ambiguous,
        failed: artFailed,
        missingSamples: base.missingSamples,
        ambiguousSamples: base.ambiguousSamples,
        failedSamples: artFailedSamples,
      );
    }
    if (session.scopes.contains(LanMetadataScope.videoCover)) {
      final base =
          session.baseScopeResults[LanMetadataScope.videoCover] ??
          const LanSyncScopeResult();
      scopeResults[LanMetadataScope.videoCover.name] = LanSyncScopeResult(
        matched: base.matched,
        added: videoAdded,
        updated: videoUpdated,
        skipped: videoSkipped,
        missing: base.missing,
        ambiguous: base.ambiguous,
        failed: videoFailed,
        missingSamples: base.missingSamples,
        ambiguousSamples: base.ambiguousSamples,
        failedSamples: videoFailedSamples,
      );
    }

    var totalMatched = 0;
    var totalAdded = 0;
    var totalUpdated = 0;
    var totalSkipped = 0;
    var totalMissing = 0;
    var totalAmbiguous = 0;
    var totalFailed = 0;
    final missingSamples = <String>[];
    final ambiguousSamples = <String>[];
    final failedSamples = <String>[];

    for (final res in scopeResults.values) {
      totalMatched += res.matched;
      totalAdded += res.added;
      totalUpdated += res.updated;
      totalSkipped += res.skipped;
      totalMissing += res.missing;
      totalAmbiguous += res.ambiguous;
      totalFailed += res.failed;
      for (final s in res.missingSamples) {
        _pushSample(missingSamples, s);
      }
      for (final s in res.ambiguousSamples) {
        _pushSample(ambiguousSamples, s);
      }
      for (final s in res.failedSamples) {
        _pushSample(failedSamples, s);
      }
    }

    return (
      outcome: LanSyncOutcome(
        matched: totalMatched,
        added: totalAdded,
        updated: totalUpdated,
        skipped: totalSkipped,
        missing: totalMissing,
        ambiguous: totalAmbiguous,
        failed: totalFailed,
        missingSamples: missingSamples,
        ambiguousSamples: ambiguousSamples,
        failedSamples: failedSamples,
        scopeResults: scopeResults,
      ),
      updatedSongs: updatedSongsByPath.values.toList(growable: false),
    );
  }

  Future<bool> _hasValidArtworkCache(String hash) async {
    final cached = await _db.getArtworkCache(hash);
    if (cached == null) return false;
    final hasArt =
        cached.artworkPath != null &&
        File(cached.artworkPath!).existsSync(); // scoped_file_access: allow-private-io
    final hasThumb =
        cached.thumbnailPath != null &&
        File(cached.thumbnailPath!).existsSync(); // scoped_file_access: allow-private-io
    return hasArt && hasThumb;
  }

  Future<Directory> _resolveVideoCoversDir() async {
    if (_videoCoversDirProvider != null) {
      final dir = await _videoCoversDirProvider();
      if (!await dir.exists()) await dir.create(recursive: true);
      return dir;
    }
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'video_covers'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static bool _resolveDecision({
    required String key,
    required MetadataConflictAction defaultAction,
    required Set<String> overwriteSet,
    required Set<String> skipSet,
  }) {
    if (overwriteSet.contains(key)) return true;
    if (skipSet.contains(key)) return false;
    return defaultAction == MetadataConflictAction.overwrite;
  }

  static int _bumpTimestamp({required int incoming, required int local}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    var result = incoming > now ? incoming : now;
    if (result <= local) {
      result = local + 1;
    }
    return result;
  }

  static Future<_SongMatch> _matchSongs({
    required RemoteSongMatcher matcher,
    required Map<String, SongMetadata> songsByPath,
    required String? senderPath,
    required String title,
    required String artist,
    required String? album,
    required int? durationMs,
    required bool allowRemote,
  }) async {
    final candidates = <String, SongMetadata>{};

    if (senderPath != null && senderPath.isNotEmpty) {
      final exact = songsByPath[_normalizeKey(senderPath)];
      if (exact != null && await matcher.exists(exact.path)) {
        candidates[_normalizeKey(exact.path)] = exact;
      }
    }

    final match = matcher.matchByMetadata(
      title: title,
      artist: artist,
      album: album,
      durationMs: durationMs,
    );
    for (final song in match.matches) {
      candidates.putIfAbsent(_normalizeKey(song.path), () => song);
    }

    if (candidates.isEmpty) {
      return const _SongMatch(_MatchStatus.missing, []);
    }

    final filtered = allowRemote
        ? candidates.values.toList(growable: false)
        : candidates.values
              .where((song) => !RemoteMediaResolver.isRemoteUri(song.path))
              .toList(growable: false);
    if (filtered.isEmpty) {
      return const _SongMatch(_MatchStatus.remoteSkipped, []);
    }
    return _SongMatch(_MatchStatus.matched, filtered);
  }

  static String _targetKey(String itemKey, String songPath, int matchCount) {
    return matchCount <= 1 ? itemKey : '$itemKey#$songPath';
  }

  static String _conflictSubtitle(
    String artist,
    String songPath,
    int matchCount,
  ) {
    if (matchCount <= 1) return artist;
    final folder = p.basename(p.dirname(songPath));
    if (folder.isEmpty || folder == '.' || folder == p.separator) {
      return artist;
    }
    return artist.isEmpty ? folder : '$artist · $folder';
  }

  static String _normalizeKey(String path) {
    final normalized = p.normalize(path.trim());
    return Platform.isWindows ? normalized.toLowerCase() : normalized;
  }

  static String _lyricsCacheKeyOf(SongMetadata song) {
    return LyricsQuery(
      filePath: song.path,
      fileName: p.basename(song.path),
      title: song.title,
      artist: song.artist,
      album: song.album,
      duration: song.duration != null
          ? Duration(milliseconds: song.duration!)
          : null,
    ).cacheKey;
  }

  static String _artworkSourceLabel(int source) {
    return switch (source) {
      ArtworkSource.userCustom => 'custom',
      ArtworkSource.coverCompletion => 'completion',
      ArtworkSource.videoFirstFrame => 'video',
      _ => 'auto',
    };
  }

  static void _pushSample(List<String> target, String sample) {
    if (target.length < LanSyncReceipt.maxSamples) {
      target.add(sample.isEmpty ? '?' : sample);
    }
  }
}

enum _MatchStatus { missing, remoteSkipped, matched }

class _SongMatch {
  final _MatchStatus status;
  final List<SongMetadata> songs;

  const _SongMatch(this.status, this.songs);
}
