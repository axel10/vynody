import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/lyrics/lyrics_cache_models.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/utils/lrc_utils.dart';

typedef VinylLyricsReader =
    Future<Map<String, LyricsCacheRecord>> Function(Iterable<String> keys);

/// One snapshot per visit. Duplicate tracks keep their places in the booklet.
Future<List<String>?> readVinylLyrics(
  List<MusicFile> tracks,
  VinylLyricsReader read,
) async {
  if (tracks.isEmpty) return null;
  final keys = [
    for (final track in tracks)
      ScannerPathUtils.normalizeLyricCacheKey(track.path),
  ];
  if (keys.contains('')) return null;
  final records = await read(keys.toSet());
  final lyrics = <String>[];
  for (final key in keys) {
    final record = records[key];
    if (record == null || !record.hasLyrics) return null;
    final raw = record.syncedLyrics ?? '';
    final lines = record.syncedLines.isNotEmpty
        ? record.syncedLines
        : LrcUtils.parseTimedLyrics(raw);
    final text =
        lines.any((line) => line.isTimed && line.text.trim().isNotEmpty) ||
            raw.trim().isEmpty
        ? lines.map((line) => line.text).join('\n').trim()
        : LrcUtils.stripTimestamps(raw);
    if (text.isEmpty) return null;
    lyrics.add(text);
  }
  return lyrics;
}
