import 'package:vynody/models/music_file.dart';

/// 合辑在专辑卡片 / 专辑详情页头使用的统一署名。
const String variousArtistsAlbumLabel = 'Various Artists';

/// 缺失艺术家时的兜底展示名。
const String unknownArtistLabel = 'Unknown Artist';

/// 统一的艺术家拆分规则：只按 `;`（含全角 `；`）与 `feat.` 拆分。
///
/// 其他常见分隔形式（TagLib 多值合并产生的 `" / "`、`&`、`,`、`×` 等）
/// 一律保留原样，避免误拆乐队名。
List<String> splitArtistNames(String? value) {
  final raw = value?.trim() ?? '';
  if (raw.isEmpty) return const <String>[];

  // 先处理括号形式的客串署名，如 `A (feat. B)`、`A【feat. B】`，
  // 避免拆开后把括号残留在艺术家名里。
  var normalized = raw.replaceAllMapped(
    RegExp(
      r'\s*[\(\[（【]\s*feat\.\s*([^\)\]）】]*)[\)\]）】]',
      caseSensitive: false,
    ),
    (match) => '; ${match.group(1) ?? ''}',
  );

  normalized = normalized.replaceAll(
    RegExp(r'(?:^|[\s;；])feat\.\s*', caseSensitive: false),
    ';',
  );

  return normalized
      .split(RegExp(r'\s*[;；]\s*'))
      .map((artist) => artist.trim())
      .where((artist) => artist.isNotEmpty)
      .toList(growable: false);
}

/// 专辑艺术家署名规则：
/// 1. 有 `ALBUMARTIST`：显示该值；同一专辑出现多个不同值时按拆分结果去重，
///    ≤3 位用 `"; "` 拼接，>3 位显示 `Various Artists`。
/// 2. 没有 `ALBUMARTIST`：汇总整张专辑的曲目艺术家，按 [splitArtistNames] 拆分去重，
///    按首次出现顺序排列；≤3 位用 `"; "` 拼接，>3 位显示 `Various Artists`。
///
/// 没有可用艺术家信息时返回 `null`，由调用方决定兜底文案。
String? resolveAlbumArtistName(Iterable<MusicFile> songs) {
  final declared = <String, String>{};
  final trackArtists = <String, String>{};

  for (final song in songs) {
    final rawAlbumArtist = song.albumArtist?.trim() ?? '';
    if (rawAlbumArtist.isNotEmpty) {
      declared.putIfAbsent(rawAlbumArtist.toLowerCase(), () => rawAlbumArtist);
    }

    final rawArtist = song.artist?.trim() ?? '';
    if (rawArtist.isNotEmpty) {
      for (final name in splitArtistNames(rawArtist)) {
        if (_isUnknownArtistPlaceholder(name)) continue;
        trackArtists.putIfAbsent(name.toLowerCase(), () => name);
      }
    }
  }

  if (declared.isNotEmpty) {
    // 单一 ALBUMARTIST 值原样展示，不改写标签写法。
    if (declared.length == 1) {
      return declared.values.first;
    }

    final names = <String, String>{};
    for (final value in declared.values) {
      for (final name in splitArtistNames(value)) {
        if (_isUnknownArtistPlaceholder(name)) continue;
        names.putIfAbsent(name.toLowerCase(), () => name);
      }
    }
    if (names.isEmpty) return declared.values.first;
    return _joinArtistNames(names.values);
  }

  if (trackArtists.isEmpty) return null;
  return _joinArtistNames(trackArtists.values);
}

String _joinArtistNames(Iterable<String> names) {
  final list = names.toList(growable: false);
  if (list.length > 3) return variousArtistsAlbumLabel;
  return list.join('; ');
}

bool _isUnknownArtistPlaceholder(String name) =>
    name.trim().toLowerCase() == unknownArtistLabel.toLowerCase();
