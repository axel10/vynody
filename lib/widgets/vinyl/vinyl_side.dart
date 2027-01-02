import 'package:vynody/models/music_file.dart';

/// Radii in the same 600-unit plane as the sleeve and platter.
class VinylSide {
  static const outer = 271.0, inner = 105.0;
  static int split(int count) => (count + 1) ~/ 2;

  VinylSide(List<MusicFile> tracks, bool front)
    : start = front ? 0 : split(tracks.length),
      end = front ? split(tracks.length) : tracks.length {
    final durations = [
      for (var i = start; i < end; i++)
        (tracks[i].durationMillis ?? 0) > 0
            ? tracks[i].durationMillis!
            : 180000,
    ];
    final total = durations.fold<int>(0, (sum, d) => sum + d);
    var time = 0;
    for (final duration in durations) {
      time += duration;
      edges.add(outer - (outer - inner) * time / total);
    }
  }

  final int start, end;
  final edges = <double>[outer];

  double radius(int index, double fraction) {
    final i = index - start;
    return edges[i] + (edges[i + 1] - edges[i]) * fraction;
  }

  ({int index, double fraction})? locate(double radius) {
    if (end == start || radius > outer + 14) return null;
    for (var i = 0; i < edges.length - 1; i++) {
      final span = edges[i] - edges[i + 1];
      final t = (edges[i] - radius) / span;
      if (t < 1 || i == edges.length - 2) {
        if (t > .9 && i + 1 < end - start && radius - edges[i + 1] < 3) {
          return (index: start + i + 1, fraction: 0.0);
        }
        return (
          index: start + i,
          fraction: t < .1 && edges[i] - radius < 3 ? 0.0 : t.clamp(0.0, .995),
        );
      }
    }
    return null;
  }
}
