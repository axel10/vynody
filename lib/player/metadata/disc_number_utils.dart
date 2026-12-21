import 'package:path/path.dart' as p;

/// Utilities for extracting disc number / disc total from audio tags or file paths.
final RegExp _discFromPathPattern = RegExp(
  r'(?:^|[\s._\-\(\[\{/\\])(?:cd|disc|disk)[\s._\-]*(\d{1,2})(?=$|[\s._\-\)\]\}/\\])',
  caseSensitive: false,
);

/// Parses `(discNumber, discTotal)` from raw tag values such as `"1/2"`, `"2"`,
/// or separate `DISCNUMBER` + `DISCTOTAL`/`TOTALDISCS` tags.
(int? discNumber, int? discTotal) parseDiscTag(
  String? rawDiscNumber, {
  String? rawDiscTotal,
}) {
  int? discNumber;
  int? discTotal;

  final rawNum = rawDiscNumber?.trim();
  if (rawNum != null && rawNum.isNotEmpty) {
    final parts = rawNum.split('/');
    final parsedNum = int.tryParse(parts[0].trim());
    if (parsedNum != null && parsedNum > 0) {
      discNumber = parsedNum;
    }
    if (parts.length > 1) {
      final parsedTotal = int.tryParse(parts[1].trim());
      if (parsedTotal != null && parsedTotal > 0) {
        discTotal = parsedTotal;
      }
    }
  }

  if (discTotal == null) {
    final rawTot = rawDiscTotal?.trim();
    if (rawTot != null && rawTot.isNotEmpty) {
      final parsedTotal = int.tryParse(rawTot);
      if (parsedTotal != null && parsedTotal > 0) {
        discTotal = parsedTotal;
      }
    }
  }

  return (discNumber, discTotal);
}

/// Attempts to parse a disc number from the file name or its parent directory
/// name (e.g. `CD1-01.flac`, `Disc 2/01 Track.flac`, `Album (CD 2)/03.mp3`).
///
/// Returns `null` when no disc indicator is found or the number is not positive.
int? parseDiscNumberFromPath(String path) {
  if (path.isEmpty) return null;

  final fileName = p.basenameWithoutExtension(path);
  final fromFileName = parseDiscNumberFromName(fileName);
  if (fromFileName != null) return fromFileName;

  final parentDir = p.basename(p.dirname(path));
  if (parentDir.isNotEmpty && parentDir != '.' && parentDir != '/') {
    final fromParent = parseDiscNumberFromName(parentDir);
    if (fromParent != null) return fromParent;
  }

  return null;
}

/// Parses a disc number from a single file or directory name segment
/// (e.g. `CD1`, `Disc 2`, `CD1-01`).
int? parseDiscNumberFromName(String input) {
  final match = _discFromPathPattern.firstMatch(input);
  if (match == null) return null;
  final value = int.tryParse(match.group(1) ?? '');
  if (value == null || value <= 0) return null;
  return value;
}
