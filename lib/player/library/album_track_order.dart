import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/metadata/disc_number_utils.dart';
import 'package:vynody/utils/pinyin_sort_utils.dart';

/// 专辑内曲目的有效碟号：优先使用标签碟号，缺失时从路径兜底，仍缺失视为第 1 碟。
int effectiveDiscNumber(MusicFile song) =>
    song.discNumber ?? parseDiscNumberFromPath(song.path) ?? 1;

/// 专辑曲目统一排序规则：碟号 → 轨号（缺失排后）→ 标题 → 路径。
///
/// 本地专辑聚合、`AlbumSection` 复用页面与远程专辑详情都使用这一份比较器，
/// 保证展示顺序、播放顺序与下标顺序一致。
int compareAlbumTracks(MusicFile a, MusicFile b) {
  final discCompare =
      effectiveDiscNumber(a).compareTo(effectiveDiscNumber(b));
  if (discCompare != 0) return discCompare;

  final leftTrack = a.trackNumber;
  final rightTrack = b.trackNumber;
  if (leftTrack != null && rightTrack != null && leftTrack != rightTrack) {
    return leftTrack.compareTo(rightTrack);
  }
  if (leftTrack != null && rightTrack == null) return -1;
  if (leftTrack == null && rightTrack != null) return 1;

  final titleCompare = compareAlphabetically(a.displayName, b.displayName);
  if (titleCompare != 0) return titleCompare;
  return a.path.toLowerCase().compareTo(b.path.toLowerCase());
}

/// 返回按 [compareAlbumTracks] 排好序的新列表，不修改入参。
List<MusicFile> sortAlbumTracks(Iterable<MusicFile> songs) =>
    List<MusicFile>.of(songs)..sort(compareAlbumTracks);

/// 专辑内按碟号划分的一组曲目。
class AlbumDiscSection {
  const AlbumDiscSection({
    required this.discNumber,
    required this.indices,
    this.discTotal,
  });

  /// 碟号（从 1 开始）。
  final int discNumber;

  /// 该碟曲目在已排序专辑曲目列表中的下标，升序。
  final List<int> indices;

  /// 该碟声明的总碟数；缺失或无效时为 `null`。
  final int? discTotal;
}

/// 按有效碟号把已排序的专辑曲目划分为碟分组。
///
/// 输入应已按 [compareAlbumTracks] 排序；分组按碟号升序返回，每个碟号只出现一次。
List<AlbumDiscSection> buildAlbumDiscSections(List<MusicFile> songs) {
  if (songs.isEmpty) return const <AlbumDiscSection>[];

  final indicesByDisc = <int, List<int>>{};
  final totalByDisc = <int, int>{};

  for (var i = 0; i < songs.length; i++) {
    final song = songs[i];
    final disc = effectiveDiscNumber(song);
    (indicesByDisc[disc] ??= <int>[]).add(i);
    final total = song.discTotal;
    if (total != null && total > 1) {
      final existing = totalByDisc[disc];
      if (existing == null || total > existing) {
        totalByDisc[disc] = total;
      }
    }
  }

  final orderedDiscs = indicesByDisc.keys.toList()..sort();
  return [
    for (final disc in orderedDiscs)
      AlbumDiscSection(
        discNumber: disc,
        indices: indicesByDisc[disc]!,
        discTotal: totalByDisc[disc],
      ),
  ];
}

/// 多碟场景下每个曲目下标对应的“碟内 1 起始序号”。
Map<int, int> buildDiscLocalTrackNumbers(List<AlbumDiscSection> sections) {
  final result = <int, int>{};
  for (final section in sections) {
    for (var i = 0; i < section.indices.length; i++) {
      result[section.indices[i]] = i + 1;
    }
  }
  return result;
}
