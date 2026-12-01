import 'music_file.dart';

class ArtistSummary {
  const ArtistSummary({
    required this.queryKey,
    required this.name,
    this.canonicalName,
    this.alternateNames = const <String>[],
    required this.songs,
    required this.representativeSong,
    required this.songCount,
    this.albumCount,
    this.artistId,
    this.sortName,
    this.disambiguation,
    this.country,
    this.areaName,
    this.beginDate,
    this.endDate,
    this.imageFileTitle,
    this.imageUrl,
    this.thumbnailUrl,
    this.cachedImagePath,
    this.isImageLoading = false,
    this.tags = const <String>[],
    this.noData = false,
  });

  final String queryKey;
  final String name;
  final String? canonicalName;
  final List<String> alternateNames;
  final List<MusicFile> songs;
  final MusicFile representativeSong;
  final int songCount;
  final int? albumCount;
  final String? artistId;
  final String? sortName;
  final String? disambiguation;
  final String? country;
  final String? areaName;
  final String? beginDate;
  final String? endDate;
  final String? imageFileTitle;
  final String? imageUrl;
  final String? thumbnailUrl;
  final String? cachedImagePath;
  final bool isImageLoading;
  final List<String> tags;
  final bool noData;

  bool get isUnknownArtist => queryKey == _normalizeArtistKey('Unknown Artist');
  bool get hasImage =>
      (cachedImagePath?.trim().isNotEmpty ?? false) ||
      (imageUrl?.trim().isNotEmpty ?? false);

  /// Returns true if a canonical name exists and differs from the local primary display name.
  bool get hasDistinctCanonicalName =>
      canonicalName != null &&
      canonicalName!.trim().isNotEmpty &&
      canonicalName!.trim().toLowerCase() != name.trim().toLowerCase();

  /// Number of distinct albums for this artist, falling back to counting [songs].
  int get resolvedAlbumCount => albumCount ?? countArtistAlbums(songs);

  ArtistSummary copyWith({
    String? queryKey,
    String? name,
    String? canonicalName,
    List<String>? alternateNames,
    List<MusicFile>? songs,
    MusicFile? representativeSong,
    int? songCount,
    int? albumCount,
    String? artistId,
    String? sortName,
    String? disambiguation,
    String? country,
    String? areaName,
    String? beginDate,
    String? endDate,
    String? imageFileTitle,
    String? imageUrl,
    String? thumbnailUrl,
    String? cachedImagePath,
    bool? isImageLoading,
    List<String>? tags,
    bool? noData,
  }) {
    return ArtistSummary(
      queryKey: queryKey ?? this.queryKey,
      name: name ?? this.name,
      canonicalName: canonicalName ?? this.canonicalName,
      alternateNames: alternateNames ?? this.alternateNames,
      songs: songs ?? this.songs,
      representativeSong: representativeSong ?? this.representativeSong,
      songCount: songCount ?? this.songCount,
      albumCount: albumCount ?? this.albumCount,
      artistId: artistId ?? this.artistId,
      sortName: sortName ?? this.sortName,
      disambiguation: disambiguation ?? this.disambiguation,
      country: country ?? this.country,
      areaName: areaName ?? this.areaName,
      beginDate: beginDate ?? this.beginDate,
      endDate: endDate ?? this.endDate,
      imageFileTitle: imageFileTitle ?? this.imageFileTitle,
      imageUrl: imageUrl ?? this.imageUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      cachedImagePath: cachedImagePath ?? this.cachedImagePath,
      isImageLoading: isImageLoading ?? this.isImageLoading,
      tags: tags ?? this.tags,
      noData: noData ?? this.noData,
    );
  }
}

String normalizeArtistKey(String value) => _normalizeArtistKey(value);

/// Counts distinct albums in [songs] using the same grouping rule as album sections
/// (case-insensitive trimmed album title, with empty/missing titles grouped as one).
int countArtistAlbums(Iterable<MusicFile> songs) {
  final keys = <String>{};
  var hasUnknown = false;
  for (final song in songs) {
    final rawAlbum = song.album?.trim();
    if (rawAlbum == null || rawAlbum.isEmpty) {
      hasUnknown = true;
    } else {
      keys.add(rawAlbum.toLowerCase());
    }
  }
  return keys.length + (hasUnknown ? 1 : 0);
}

String _normalizeArtistKey(String value) {
  return value.trim().toLowerCase();
}
