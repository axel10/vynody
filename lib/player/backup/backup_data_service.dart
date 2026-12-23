import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/backup/backup_models.dart';
import 'package:vynody/player/backup/backup_settings_policy.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/player/lyrics/lyrics_cache_repository.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/remote_song_matcher.dart';
import 'package:vynody/utils/language_code_utils.dart';

/// 歌词冲突策略：保留本地已有歌词，或用备份覆盖。
enum LyricsRestorePolicy { keepLocal, preferCloud }

/// 同名歌单冲突策略。
enum PlaylistConflictPolicy { merge, overwrite, copy }

class BackupExportService {
  const BackupExportService();

  Future<BackupPackage> buildPackage({
    required SharedPreferences prefs,
    required PlaylistService playlistService,
    required LyricsCacheRepository lyricsRepository,
    required Set<BackupScope> scopes,
    required String appVersion,
    required String deviceId,
    required String deviceName,
    DateTime? now,
  }) async {
    final createdAt = now ?? DateTime.now();

    final settings = scopes.contains(BackupScope.settings)
        ? BackupSettingsSection(
            values: BackupSettingsPolicy.exportSettings(prefs),
          )
        : const BackupSettingsSection();

    BackupLyricsSection lyricsSection = const BackupLyricsSection();
    if (scopes.contains(BackupScope.lyrics)) {
      final caches = await lyricsRepository.getAllLyricsCaches();
      final translations = await lyricsRepository
          .getAllLyricsTranslationCaches();
      lyricsSection = BackupLyricsSection(
        caches: caches,
        translations: translations,
      );
    }

    BackupPlaylistsSection playlistsSection = const BackupPlaylistsSection();
    if (scopes.contains(BackupScope.playlists)) {
      playlistsSection = BackupPlaylistsSection(
        playlists: playlistService.playlists
            .map(_backupPlaylistFromLocal)
            .toList(growable: false),
      );
    }

    final manifest = BackupManifest(
      createdAtMillis: createdAt.millisecondsSinceEpoch,
      appVersion: appVersion,
      platform: defaultTargetPlatform.name,
      deviceId: deviceId,
      deviceName: deviceName,
      scopes: scopes.toList(growable: false),
      settingsCount: settings.values.length,
      lyricsCount: lyricsSection.caches.length,
      translationCount: lyricsSection.translations.length,
      playlistCount: playlistsSection.playlists.length,
    );

    return BackupPackage(
      schemaVersion: BackupPackage.currentSchemaVersion,
      manifest: manifest,
      settings: settings,
      lyrics: lyricsSection,
      playlists: playlistsSection,
    );
  }

  BackupPlaylist _backupPlaylistFromLocal(Playlist playlist) {
    return BackupPlaylist(
      id: playlist.id,
      name: playlist.name,
      createdAtMillis: playlist.createdAt.millisecondsSinceEpoch,
      updatedAtMillis: playlist.updatedAt.millisecondsSinceEpoch,
      songs: playlist.songs
          .map(
            (song) => BackupSong(
              path: song.path,
              title: song.title,
              artist: song.artist,
              album: song.album,
              durationMillis: song.durationMillis,
            ),
          )
          .toList(growable: false),
    );
  }
}

class BackupPlaylistPreview {
  final BackupPlaylist playlist;
  final int matchedSongs;
  final int missingSongs;
  final int ambiguousSongs;
  final String? conflictingLocalPlaylistId;
  final int resolvedSongs;

  const BackupPlaylistPreview({
    required this.playlist,
    required this.matchedSongs,
    required this.missingSongs,
    required this.ambiguousSongs,
    required this.conflictingLocalPlaylistId,
    required this.resolvedSongs,
  });

  bool get hasNameConflict => conflictingLocalPlaylistId != null;
  bool get isBuiltIn =>
      playlist.isBuiltInFavorite || playlist.isBuiltInDefault;
}

class BackupRestorePreview {
  final int settingsKeyCount;
  final int lyricsTotal;
  final int lyricsAdded;
  final int lyricsModified;
  final int lyricsUnchanged;
  final int translationsTotal;
  final List<BackupPlaylistPreview> playlists;

  const BackupRestorePreview({
    required this.settingsKeyCount,
    required this.lyricsTotal,
    required this.lyricsAdded,
    required this.lyricsModified,
    required this.lyricsUnchanged,
    required this.translationsTotal,
    required this.playlists,
  });

  int get playlistCount => playlists.length;
  int get playlistSongCount =>
      playlists.fold(0, (sum, item) => sum + item.matchedSongs);
  int get playlistMissingSongs =>
      playlists.fold(0, (sum, item) => sum + item.missingSongs);
  int get playlistAmbiguousSongs =>
      playlists.fold(0, (sum, item) => sum + item.ambiguousSongs);
}

class BackupRestoreResult {
  final int settingsWritten;
  final int lyricsAdded;
  final int lyricsUpdated;
  final int lyricsUnchanged;
  final int translationsWritten;
  final int playlistsCreated;
  final int playlistsUpdated;
  final int playlistSongsAdded;
  final int playlistSongsSkipped;
  final int playlistSongsMissing;
  final int playlistSongsAmbiguous;
  final List<String> missingSamples;
  final List<String> ambiguousSamples;

  const BackupRestoreResult({
    this.settingsWritten = 0,
    this.lyricsAdded = 0,
    this.lyricsUpdated = 0,
    this.lyricsUnchanged = 0,
    this.translationsWritten = 0,
    this.playlistsCreated = 0,
    this.playlistsUpdated = 0,
    this.playlistSongsAdded = 0,
    this.playlistSongsSkipped = 0,
    this.playlistSongsMissing = 0,
    this.playlistSongsAmbiguous = 0,
    this.missingSamples = const [],
    this.ambiguousSamples = const [],
  });

  bool get settingsNeedsRestart => settingsWritten > 0;
}

class BackupRestoreService {
  const BackupRestoreService();

  static const int _maxSamples = 20;

  Future<BackupRestorePreview> preview({
    required BackupPackage package,
    required PlaylistService playlistService,
    required LyricsCacheRepository lyricsRepository,
    MetadataDatabase? metadataDatabase,
  }) async {
    final settingsKeyCount = package.includes(BackupScope.settings)
        ? package.settings.values.keys
              .where((key) => !BackupSettingsPolicy.isExcluded(key))
              .length
        : 0;

    var lyricsAdded = 0;
    var lyricsModified = 0;
    var lyricsUnchanged = 0;
    if (package.includes(BackupScope.lyrics)) {
      final localCaches = {
        for (final record in await lyricsRepository.getAllLyricsCaches())
          record.cacheKey: record,
      };
      for (final incoming in package.lyrics.caches) {
        final local = localCaches[incoming.cacheKey];
        if (local == null) {
          lyricsAdded++;
        } else if (_lyricsContentDiffers(incoming, local)) {
          lyricsModified++;
        } else {
          lyricsUnchanged++;
        }
      }
    }

    final playlists = <BackupPlaylistPreview>[];
    if (package.includes(BackupScope.playlists)) {
      final matcher = await RemoteSongMatcher.build(db: metadataDatabase);
      for (final playlist in package.playlists.playlists) {
        String? conflictId;
        if (!playlist.isBuiltInFavorite && !playlist.isBuiltInDefault) {
          final target = playlist.name.trim().toLowerCase();
          for (final local in playlistService.playlists) {
            if (local.id == PlaylistService.favoritePlaylistId ||
                local.id == 'default') {
              continue;
            }
            if (local.name.trim().toLowerCase() == target) {
              conflictId = local.id;
              break;
            }
          }
        }
        final resolved = _resolvePlaylistSongs(playlist, matcher);
        playlists.add(
          BackupPlaylistPreview(
            playlist: playlist,
            matchedSongs: resolved.matched,
            missingSongs: resolved.missing,
            ambiguousSongs: resolved.ambiguous,
            conflictingLocalPlaylistId: conflictId,
            resolvedSongs: resolved.songs.length,
          ),
        );
      }
    }

    return BackupRestorePreview(
      settingsKeyCount: settingsKeyCount,
      lyricsTotal: package.includes(BackupScope.lyrics)
          ? package.lyrics.caches.length
          : 0,
      lyricsAdded: lyricsAdded,
      lyricsModified: lyricsModified,
      lyricsUnchanged: lyricsUnchanged,
      translationsTotal: package.includes(BackupScope.lyrics)
          ? package.lyrics.translations.length
          : 0,
      playlists: playlists,
    );
  }

  Future<BackupRestoreResult> apply({
    required BackupPackage package,
    required SharedPreferences prefs,
    required PlaylistService playlistService,
    required LyricsCacheRepository lyricsRepository,
    required bool restoreSettings,
    required bool restoreLyrics,
    required bool restorePlaylists,
    LyricsRestorePolicy lyricsPolicy = LyricsRestorePolicy.keepLocal,
    PlaylistConflictPolicy playlistPolicy = PlaylistConflictPolicy.merge,
    MetadataDatabase? metadataDatabase,
  }) async {
    var settingsWritten = 0;
    if (restoreSettings && package.includes(BackupScope.settings)) {
      settingsWritten = BackupSettingsPolicy.applySettings(
        prefs,
        package.settings.values,
      );
    }

    var lyricsAdded = 0;
    var lyricsUpdated = 0;
    var lyricsUnchanged = 0;
    var translationsWritten = 0;
    if (restoreLyrics && package.includes(BackupScope.lyrics)) {
      final result = await _restoreLyrics(
        package.lyrics,
        lyricsRepository,
        lyricsPolicy,
      );
      lyricsAdded = result.$1;
      lyricsUpdated = result.$2;
      lyricsUnchanged = result.$3;
      translationsWritten = result.$4;
    }

    var playlistsCreated = 0;
    var playlistsUpdated = 0;
    var playlistSongsAdded = 0;
    var playlistSongsSkipped = 0;
    var playlistSongsMissing = 0;
    var playlistSongsAmbiguous = 0;
    final missingSamples = <String>[];
    final ambiguousSamples = <String>[];
    if (restorePlaylists && package.includes(BackupScope.playlists)) {
      final matcher = await RemoteSongMatcher.build(db: metadataDatabase);
      final previousPlaylistId = playlistService.currentPlaylist?.id;
      final playlistOutcome = await _restorePlaylists(
        package.playlists.playlists,
        playlistService,
        matcher,
        playlistPolicy,
      );
      playlistsCreated = playlistOutcome.created;
      playlistsUpdated = playlistOutcome.updated;
      playlistSongsAdded = playlistOutcome.songsAdded;
      playlistSongsSkipped = playlistOutcome.songsSkipped;
      playlistSongsMissing = playlistOutcome.missing;
      playlistSongsAmbiguous = playlistOutcome.ambiguous;
      missingSamples.addAll(playlistOutcome.missingSamples);
      ambiguousSamples.addAll(playlistOutcome.ambiguousSamples);
      if (previousPlaylistId != null &&
          playlistService.playlists.any((item) => item.id == previousPlaylistId)) {
        playlistService.setCurrentPlaylist(previousPlaylistId);
      }
    }

    return BackupRestoreResult(
      settingsWritten: settingsWritten,
      lyricsAdded: lyricsAdded,
      lyricsUpdated: lyricsUpdated,
      lyricsUnchanged: lyricsUnchanged,
      translationsWritten: translationsWritten,
      playlistsCreated: playlistsCreated,
      playlistsUpdated: playlistsUpdated,
      playlistSongsAdded: playlistSongsAdded,
      playlistSongsSkipped: playlistSongsSkipped,
      playlistSongsMissing: playlistSongsMissing,
      playlistSongsAmbiguous: playlistSongsAmbiguous,
      missingSamples: missingSamples,
      ambiguousSamples: ambiguousSamples,
    );
  }

  Future<(int, int, int, int)> _restoreLyrics(
    BackupLyricsSection section,
    LyricsCacheRepository repository,
    LyricsRestorePolicy policy,
  ) async {
    final translationsByKey = <String, List<LyricsTranslationCacheRecord>>{};
    for (final translation in section.translations) {
      final key = translation.cacheKey.trim();
      if (key.isEmpty) continue;
      translationsByKey.putIfAbsent(key, () => []).add(translation);
    }

    var added = 0;
    var updated = 0;
    var unchanged = 0;
    var translationsWritten = 0;

    for (final incoming in section.caches) {
      final cacheKey = incoming.cacheKey.trim();
      if (cacheKey.isEmpty) continue;
      final local = await repository.getLyricsCache(cacheKey);
      final incomingTranslations = translationsByKey[cacheKey] ?? const [];

      if (local == null) {
        await repository.saveLyricsCache(
          incoming.toImported(cacheKey: cacheKey),
        );
        added++;
        translationsWritten += await _mergeTranslations(
          repository,
          cacheKey,
          incomingTranslations,
          overwriteExisting: false,
        );
        continue;
      }

      final differs = _lyricsContentDiffers(incoming, local);
      if (differs) {
        if (policy == LyricsRestorePolicy.preferCloud) {
          final imported = incoming.toImported(cacheKey: cacheKey).copyWith(
            selectedTranslationLanguage: local.selectedTranslationLanguage,
          );
          await repository.saveLyricsCache(imported);
          updated++;
          translationsWritten += await _mergeTranslations(
            repository,
            cacheKey,
            incomingTranslations,
            overwriteExisting: true,
          );
        } else {
          unchanged++;
        }
        continue;
      }

      unchanged++;
      // 歌词本体一致时，仍可补齐本机缺失的译文或更新的译文。
      translationsWritten += await _mergeTranslations(
        repository,
        cacheKey,
        incomingTranslations,
        overwriteExisting: false,
      );
    }

    return (added, updated, unchanged, translationsWritten);
  }

  Future<int> _mergeTranslations(
    LyricsCacheRepository repository,
    String cacheKey,
    List<LyricsTranslationCacheRecord> incoming, {
    required bool overwriteExisting,
  }) async {
    if (incoming.isEmpty) return 0;

    final existing = {
      for (final record in await repository.getLyricsTranslationCaches(cacheKey))
        LanguageCodeUtils.normalizeLanguageCode(record.languageCode): record,
    };

    var written = 0;
    for (final translation in incoming) {
      final languageCode = LanguageCodeUtils.normalizeLanguageCode(
        translation.languageCode,
      );
      if (languageCode.isEmpty) continue;
      final local = existing[languageCode];
      if (local != null &&
          !overwriteExisting &&
          local.updatedAtMillis >= translation.updatedAtMillis) {
        continue;
      }
      await repository.saveLyricsTranslationCache(
        LyricsTranslationCacheRecord(
          cacheKey: cacheKey,
          languageCode: languageCode,
          translatedText: translation.translatedText,
          translatedLines: translation.translatedLines,
          provider: translation.provider,
          updatedAtMillis: translation.updatedAtMillis,
        ),
      );
      written++;
    }
    return written;
  }

  Future<
    ({
      int created,
      int updated,
      int songsAdded,
      int songsSkipped,
      int missing,
      int ambiguous,
      List<String> missingSamples,
      List<String> ambiguousSamples,
    })
  >
  _restorePlaylists(
    List<BackupPlaylist> backups,
    PlaylistService playlistService,
    RemoteSongMatcher matcher,
    PlaylistConflictPolicy policy,
  ) async {
    var created = 0;
    var updated = 0;
    var songsAdded = 0;
    var songsSkipped = 0;
    var missing = 0;
    var ambiguous = 0;
    final missingSamples = <String>[];
    final ambiguousSamples = <String>[];

    for (final backup in backups) {
      final resolved = _resolvePlaylistSongs(backup, matcher);
      missing += resolved.missing;
      ambiguous += resolved.ambiguous;
      for (final sample in resolved.missingSamples) {
        if (missingSamples.length < _maxSamples) missingSamples.add(sample);
      }
      for (final sample in resolved.ambiguousSamples) {
        if (ambiguousSamples.length < _maxSamples) ambiguousSamples.add(sample);
      }

      final songs = resolved.songs;

      // 内置歌单只做合并，避免把用户的收藏 / 默认列表整个替换掉。
      if (backup.isBuiltInFavorite || backup.isBuiltInDefault) {
        final targetId = backup.isBuiltInFavorite
            ? PlaylistService.favoritePlaylistId
            : 'default';
        final existing = playlistService.playlists
            .where((item) => item.id == targetId)
            .firstOrNull;
        if (existing == null) {
          if (songs.isEmpty) {
            songsSkipped += backup.songs.length;
            continue;
          }
          await playlistService.addPlaylist(
            Playlist(
              id: targetId,
              name: backup.name,
              songs: List<MusicFile>.of(songs),
            ),
          );
          created++;
          songsAdded += songs.length;
          continue;
        }
        final existingPaths = existing.songs.map((s) => s.path).toSet();
        final toAdd = songs
            .where((song) => existingPaths.add(song.path))
            .toList(growable: false);
        if (toAdd.isNotEmpty) {
          await playlistService.addSongsToPlaylist(targetId, toAdd);
          songsAdded += toAdd.length;
        }
        songsSkipped += songs.length - toAdd.length;
        continue;
      }

      final targetName = backup.name.trim().isEmpty
          ? '导入的歌单'
          : backup.name.trim();
      final existing = playlistService.playlists
          .where(
            (item) =>
                item.id != PlaylistService.favoritePlaylistId &&
                item.id != 'default' &&
                item.name.trim().toLowerCase() == targetName.toLowerCase(),
          )
          .firstOrNull;

      if (existing != null && policy != PlaylistConflictPolicy.copy) {
        if (policy == PlaylistConflictPolicy.overwrite) {
          await playlistService.updateSongsInPlaylist(existing.id, songs);
          updated++;
          songsAdded += songs.length;
          songsSkipped += backup.songs.length - resolved.matched;
          continue;
        }
        // merge
        final existingPaths = existing.songs.map((s) => s.path).toSet();
        final toAdd = songs
            .where((song) => existingPaths.add(song.path))
            .toList(growable: false);
        if (toAdd.isNotEmpty) {
          await playlistService.addSongsToPlaylist(existing.id, toAdd);
          songsAdded += toAdd.length;
        }
        songsSkipped += songs.length - toAdd.length;
        continue;
      }

      final name = policy == PlaylistConflictPolicy.copy
          ? playlistService.generateUniquePlaylistName(targetName)
          : targetName;
      await playlistService.addPlaylist(
        Playlist(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          songs: List<MusicFile>.of(songs),
        ),
      );
      created++;
      songsAdded += songs.length;
    }

    return (
      created: created,
      updated: updated,
      songsAdded: songsAdded,
      songsSkipped: songsSkipped,
      missing: missing,
      ambiguous: ambiguous,
      missingSamples: missingSamples,
      ambiguousSamples: ambiguousSamples,
    );
  }

  ({
    List<MusicFile> songs,
    int matched,
    int missing,
    int ambiguous,
    List<String> missingSamples,
    List<String> ambiguousSamples,
  })
  _resolvePlaylistSongs(BackupPlaylist playlist, RemoteSongMatcher matcher) {
    final songs = <MusicFile>[];
    final seenPaths = <String>{};
    var matched = 0;
    var missing = 0;
    var ambiguous = 0;
    final missingSamples = <String>[];
    final ambiguousSamples = <String>[];

    for (final song in playlist.songs) {
      final match = matcher.matchByMetadata(
        title: song.title,
        artist: song.artist,
        album: song.album,
        durationMs: song.durationMillis,
      );
      if (match.isEmpty) {
        missing++;
        if (missingSamples.length < _maxSamples) {
          missingSamples.add(song.displayName);
        }
        continue;
      }
      matched++;
      if (match.ambiguous) {
        ambiguous++;
        if (ambiguousSamples.length < _maxSamples) {
          ambiguousSamples.add(song.displayName);
        }
      }
      final best = match.best!;
      if (seenPaths.add(best.path)) {
        songs.add(_musicFileFromMetadata(best));
      }
    }

    return (
      songs: songs,
      matched: matched,
      missing: missing,
      ambiguous: ambiguous,
      missingSamples: missingSamples,
      ambiguousSamples: ambiguousSamples,
    );
  }

  MusicFile _musicFileFromMetadata(SongMetadata song) {
    String? clean(String value) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    return MusicFile(
      path: song.path,
      name: p.basename(song.path),
      title: clean(song.title),
      artist: clean(song.artist),
      album: clean(song.album),
      trackNumber: song.trackNumber,
      durationMillis: song.duration,
      id: song.mediaId ?? song.id,
      thumbnailPath: song.thumbnailPath,
      artworkPath: song.artworkPath,
      artworkWidth: song.artworkWidth,
      artworkHeight: song.artworkHeight,
      lastModifiedTime: song.lastModifiedTime,
      hasArtwork: song.hasArtwork,
      bitrate: song.bitrate,
      sampleRate: song.sampleRate,
      channels: song.channels,
      bitDepth: song.bitDepth,
      format: song.format,
      codec: song.codec,
      fileRating: song.fileRating,
    );
  }

  bool _lyricsContentDiffers(
    LyricsCacheRecord imported,
    LyricsCacheRecord existing,
  ) {
    if (imported.isSynced != existing.isSynced) return true;
    if (imported.syncedLyrics != existing.syncedLyrics) return true;
    if (imported.timelineOffsetMillis != existing.timelineOffsetMillis) {
      return true;
    }
    if (imported.source != existing.source) return true;

    if (imported.syncedLines.length != existing.syncedLines.length) {
      return true;
    }
    for (var i = 0; i < imported.syncedLines.length; i++) {
      if (imported.syncedLines[i].text != existing.syncedLines[i].text ||
          imported.syncedLines[i].timestamp !=
              existing.syncedLines[i].timestamp) {
        return true;
      }
    }
    return false;
  }
}
