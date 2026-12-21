import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import 'package:vynody/models/album_summary.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/library/album_track_order.dart';
import 'package:vynody/player/library/artist_names.dart';
import 'package:vynody/player/library/library_catalog.dart';
import 'package:vynody/player/metadata/disc_number_utils.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/utils/pinyin_sort_utils.dart';

/// 专辑列表 Provider：从 [libraryCatalogProvider] 派生，
/// 自身不再订阅 songs 表，因此不会重复付出全表查询与反序列化。
final albumLibraryProvider = StreamProvider<List<AlbumSummary>>(
  (ref) => catalogDerived(ref, (catalog) => catalog.albums),
);

/// 专辑聚合实现：同时被曲库快照与 `audio_service` 的「播放下一张专辑」复用。
List<AlbumSummary> buildAlbumSummaries(Iterable<SongMetadata> songs) {
  final validEntries = <(SongMetadata, MusicFile)>[];

  for (final metadata in songs) {
    final flags = metadata.sourceFlags ?? 0;
    if ((flags & SongSourceFlags.external) != 0) continue;
    final path = metadata.path;
    if (path.isEmpty) continue;

    final title = _cleanMetadataText(
      metadata.album,
      fallback: 'Unknown Album',
    );
    final rawAlbumArtist = metadata.albumArtist?.trim();
    final artist = _cleanMetadataText(
      metadata.artist,
      fallback: 'Unknown Artist',
    );
    final albumArtist = (rawAlbumArtist != null && rawAlbumArtist.isNotEmpty)
        ? rawAlbumArtist
        : null;

    final song = MusicFile(
      path: path,
      name: p.basename(path),
      title: _cleanMetadataText(
        metadata.title,
        fallback: 'Unknown',
      ),
      artist: artist,
      albumArtist: albumArtist,
      album: title,
      trackNumber: metadata.trackNumber,
      discNumber: metadata.discNumber,
      discTotal: metadata.discTotal,
      id: metadata.id,
      artworkPath: metadata.artworkPath,
      thumbnailPath: metadata.thumbnailPath,
      artworkWidth: metadata.artworkWidth,
      artworkHeight: metadata.artworkHeight,
      durationMillis: metadata.duration,
      lastModifiedTime: metadata.lastModifiedTime,
      year: metadata.year,
      genres: metadata.genres,
    );

    validEntries.add((metadata, song));
  }

  // 1) 先按「专辑所在目录 + 专辑名」识别同一张专辑。
  // 多碟专辑按 CD1/、CD2/ 分目录存储时，去掉碟子目录层级后归并到同一候选集。
  final albumCandidates = <String, List<MusicFile>>{};
  for (final (_, song) in validEntries) {
    final candidateKey = _albumCandidateKey(song);
    (albumCandidates[candidateKey] ??= <MusicFile>[]).add(song);
  }

  // 2) 在整张专辑范围（含全部碟）内统一计算专辑艺术家署名，
  // 再以「专辑名::署名」作为聚合键，保证同一张专辑不因 albumArtist
  // 缺失或写法差异被拆成多张卡片，且结果与输入顺序无关。
  final groups = <String, List<MusicFile>>{};
  final groupArtists = <String, String>{};

  for (final candidateSongs in albumCandidates.values) {
    final orderedSongs = sortAlbumTracks(candidateSongs);
    final title = orderedSongs.first.album ?? 'Unknown Album';
    final artist = resolveAlbumArtistName(orderedSongs) ?? unknownArtistLabel;
    final key = '${title.toLowerCase()}::${artist.toLowerCase()}';
    (groups[key] ??= <MusicFile>[]).addAll(orderedSongs);
    groupArtists[key] = artist;
  }

  final albums = groups.entries.map((entry) {
    final sortedSongs = sortAlbumTracks(entry.value);
    final representativeSong = sortedSongs.firstWhere(
      (song) => _hasMusicFileArtwork(song),
      orElse: () => sortedSongs.first,
    );
    final totalDurationMillis = sortedSongs.fold<int>(
      0,
      (sum, song) => sum + (song.durationMillis ?? 0),
    );

    final albumYears = <int>{};
    final genreFreq = <String, int>{};
    for (final song in sortedSongs) {
      if (song.year != null && song.year! > 0) {
        albumYears.add(song.year!);
      }
      final songGenres = song.genres;
      if (songGenres != null) {
        for (final g in songGenres) {
          final trimmed = g.trim();
          if (trimmed.isNotEmpty) {
            genreFreq[trimmed] = (genreFreq[trimmed] ?? 0) + 1;
          }
        }
      }
    }

    final sortedGenres = genreFreq.keys.toList()
      ..sort((a, b) {
        final countCompare = genreFreq[b]!.compareTo(genreFreq[a]!);
        if (countCompare != 0) return countCompare;
        return a.compareTo(b);
      });

    final int? minYear = albumYears.isNotEmpty
        ? albumYears.reduce((a, b) => a < b ? a : b)
        : null;
    final int? maxYear = albumYears.isNotEmpty
        ? albumYears.reduce((a, b) => a > b ? a : b)
        : null;

    final albumArtist = groupArtists[entry.key] ??
        resolveAlbumArtistName(sortedSongs) ??
        unknownArtistLabel;

    return AlbumSummary(
      id: entry.key,
      title: sortedSongs.first.album ?? 'Unknown Album',
      artist: albumArtist,
      songs: sortedSongs,
      representativeSong: representativeSong,
      totalDurationMillis: totalDurationMillis,
      genres: sortedGenres,
      minYear: minYear,
      maxYear: maxYear,
    );
  }).toList(growable: false)
    ..sort((a, b) {
      final artistCompare = compareAlphabetically(a.artist, b.artist);
      if (artistCompare != 0) return artistCompare;
      return compareAlphabetically(a.title, b.title);
    });

  return albums;
}

/// 专辑候选集标识：去掉碟子目录层级后的目录 + 小写专辑名。
///
/// 例如 `Album/CD1/` 与 `Album/CD2/` 会归并到 `Album/` 下同一候选集，
/// 从而在整张专辑范围内统一计算署名。
String _albumCandidateKey(MusicFile song) {
  final dir = p.dirname(song.path);
  final parent = p.dirname(dir);
  var albumDir = dir;
  if (parent.isNotEmpty && parent != dir) {
    final dirName = p.basename(dir);
    if (parseDiscNumberFromName(dirName) != null) {
      albumDir = parent;
    }
  }
  final normalizedDir = albumDir.replaceAll('\\', '/').toLowerCase();
  final title = (song.album ?? 'Unknown Album').trim().toLowerCase();
  return '$normalizedDir::$title';
}

bool _hasMusicFileArtwork(MusicFile song) {
  final hasThumbnail = song.thumbnailPath?.isNotEmpty ?? false;
  final hasArtwork = song.artworkPath?.isNotEmpty ?? false;
  return hasThumbnail || hasArtwork;
}

String _cleanMetadataText(String? value, {required String fallback}) {
  final trimmed = value?.trim() ?? '';
  if (trimmed.isEmpty) {
    return fallback;
  }
  return trimmed;
}

