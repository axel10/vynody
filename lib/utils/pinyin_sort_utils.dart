import 'package:collection/collection.dart';
import 'package:lpinyin/lpinyin.dart';

final Map<String, String> _pinyinKeyCache = <String, String>{};

const Map<int, String> _latinFoldMap = <int, String>{
  0x00C0: 'a', 0x00C1: 'a', 0x00C2: 'a', 0x00C3: 'a', 0x00C4: 'a', 0x00C5: 'a',
  0x00E0: 'a', 0x00E1: 'a', 0x00E2: 'a', 0x00E3: 'a', 0x00E4: 'a', 0x00E5: 'a',
  0x00C6: 'ae', 0x00E6: 'ae',
  0x00C7: 'c', 0x00E7: 'c',
  0x00C8: 'e', 0x00C9: 'e', 0x00CA: 'e', 0x00CB: 'e',
  0x00E8: 'e', 0x00E9: 'e', 0x00EA: 'e', 0x00EB: 'e',
  0x00CC: 'i', 0x00CD: 'i', 0x00CE: 'i', 0x00CF: 'i',
  0x00EC: 'i', 0x00ED: 'i', 0x00EE: 'i', 0x00EF: 'i',
  0x00D1: 'n', 0x00F1: 'n',
  0x00D2: 'o', 0x00D3: 'o', 0x00D4: 'o', 0x00D5: 'o', 0x00D6: 'o', 0x00D8: 'o',
  0x00F2: 'o', 0x00F3: 'o', 0x00F4: 'o', 0x00F5: 'o', 0x00F6: 'o', 0x00F8: 'o',
  0x0152: 'oe', 0x0153: 'oe',
  0x0160: 's', 0x0161: 's',
  0x00DF: 'ss',
  0x00D9: 'u', 0x00DA: 'u', 0x00DB: 'u', 0x00DC: 'u',
  0x00F9: 'u', 0x00FA: 'u', 0x00FB: 'u', 0x00FC: 'u',
  0x00DD: 'y', 0x00FD: 'y', 0x00FF: 'y', 0x0178: 'y',
  0x017D: 'z', 0x017E: 'z',
};

bool _isIgnorableLeadingRune(int rune) {
  if (rune <= 0x20) return true;
  if (rune >= 0x21 && rune <= 0x2F) return true;
  if (rune >= 0x3A && rune <= 0x40) return true;
  if (rune >= 0x5B && rune <= 0x60) return true;
  if (rune >= 0x7B && rune <= 0xBF) return true;
  if (rune == 0xD7 || rune == 0xF7) return true;
  if (rune >= 0x2000 && rune <= 0x2BFF) return true;
  if (rune >= 0x3000 && rune <= 0x303F) return true;
  if (rune >= 0xFE00 && rune <= 0xFE0F) return true;
  if (rune == 0xFEFF) return true;
  if (rune >= 0xFF01 && rune <= 0xFF0F) return true;
  if (rune >= 0xFF1A && rune <= 0xFF20) return true;
  if (rune >= 0xFF3B && rune <= 0xFF40) return true;
  if (rune >= 0xFF5B && rune <= 0xFF65) return true;
  if (rune >= 0x1F000 && rune <= 0x1FAFF) return true;
  return false;
}

/// 剥离字符串开头的所有空白、标点及装饰性符号。
///
/// 若全为符号则返回空字符串。
String _stripLeadingSymbols(String text) {
  if (text.isEmpty) return '';
  final runes = text.runes.toList(growable: false);
  var start = 0;
  while (start < runes.length && _isIgnorableLeadingRune(runes[start])) {
    start++;
  }
  if (start == 0) return text.trimRight();
  if (start >= runes.length) return '';
  return String.fromCharCodes(runes, start).trimRight();
}

String? _normalizeAsciiOrFolded(int rune) {
  if (rune >= 0xFF10 && rune <= 0xFF19) {
    return String.fromCharCode(rune - 0xFEE0);
  }
  if (rune >= 0xFF21 && rune <= 0xFF3A) {
    return String.fromCharCode(rune - 0xFEE0 + 32);
  }
  if (rune >= 0xFF41 && rune <= 0xFF5A) {
    return String.fromCharCode(rune - 0xFEE0);
  }
  return _latinFoldMap[rune];
}

String _normalizeSortText(String text) {
  var hasSpecial = false;
  for (final rune in text.runes) {
    if (rune > 127) {
      hasSpecial = true;
      break;
    }
  }
  if (!hasSpecial) return text.toLowerCase();

  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final folded = _normalizeAsciiOrFolded(rune);
    if (folded != null) {
      buffer.write(folded);
    } else if (rune >= 65 && rune <= 90) {
      buffer.writeCharCode(rune + 32);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

/// 提取文本用于快速定位的索引字符（返回 `'0'`、`'A'`-`'Z'` 或 `'#'`）。
///
/// - 会先剥离前导空白、标点及装饰性符号（如 `"a"` 看 `A`、`♪ Music` 看 `M`）；
/// - 数字 `0-9`（含全角）开头归入 `'0'`；
/// - 英文/重音拉丁首字符统一归入大写 `A-Z`；
/// - 汉字首字符基于全串拼音首字母归入 `A-Z`，与排序键保持一致；
/// - 纯符号或非汉字/拉丁字符（如日文假名、韩文、生僻字）统一归入 `'#'`。
String extractAlphabetIndex(String text) {
  final stripped = _stripLeadingSymbols(text);
  if (stripped.isEmpty) return '#';

  final firstRune = stripped.runes.first;
  final folded = _normalizeAsciiOrFolded(firstRune);
  final checkChar = folded ?? String.fromCharCode(firstRune);
  final code = checkChar.codeUnitAt(0);

  if (code >= 48 && code <= 57) {
    return '0';
  }
  if (code >= 65 && code <= 90) {
    return checkChar[0];
  }
  if (code >= 97 && code <= 122) {
    return checkChar[0].toUpperCase();
  }

  final firstChar = String.fromCharCode(firstRune);
  if (ChineseHelper.isChinese(firstChar)) {
    final sortKey = buildAlphabetSortKey(stripped);
    if (sortKey.isNotEmpty) {
      final upper = sortKey[0].toUpperCase();
      final upperCode = upper.codeUnitAt(0);
      if (upperCode >= 65 && upperCode <= 90) {
        return upper;
      }
    }
  }

  return '#';
}

/// 生成用于拼音感知排序的小写排序键。
///
/// 先剥离前导符号并归一化全角/重音字母，再将汉字转换为无声调全拼、统一转小写。
String buildAlphabetSortKey(String text) {
  final stripped = _stripLeadingSymbols(text);
  if (stripped.isEmpty) return '';

  final cached = _pinyinKeyCache[stripped];
  if (cached != null) return cached;

  final key = _computeSortKey(stripped);
  if (_pinyinKeyCache.length > 8192) {
    _pinyinKeyCache.clear();
  }
  _pinyinKeyCache[stripped] = key;
  return key;
}

String _computeSortKey(String text) {
  final normalized = _normalizeSortText(text);

  // 纯 ASCII 快速路径，避免逐字检查汉字
  var hasNonAscii = false;
  for (var i = 0; i < normalized.length; i++) {
    if (normalized.codeUnitAt(i) > 127) {
      hasNonAscii = true;
      break;
    }
  }
  if (!hasNonAscii) {
    return normalized;
  }

  try {
    return PinyinHelper.getPinyin(
      normalized,
      separator: '',
      format: PinyinFormat.WITHOUT_TONE,
    ).toLowerCase();
  } catch (_) {
    // 含生僻字时逐字降级转换，确保不抛异常
    final buffer = StringBuffer();
    for (final rune in normalized.runes) {
      final ch = String.fromCharCode(rune);
      if (ChineseHelper.isChinese(ch)) {
        try {
          buffer.write(
            PinyinHelper.getPinyin(
              ch,
              separator: '',
              format: PinyinFormat.WITHOUT_TONE,
            ).toLowerCase(),
          );
        } catch (_) {
          buffer.write(ch);
        }
      } else {
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }
}

int _alphabetBucketWeight(String letter) {
  if (letter == '0') return 0;
  final code = letter.codeUnitAt(0);
  if (code >= 65 && code <= 90) return code - 64;
  return 27;
}

/// 全应用统一的名称排序单一入口（拼音感知 + 数字自然序）：
/// 1. 数字分组（`'0'`）最前，字母/汉字分组（`'A-Z'`）居中，符号/其他分组（`'#'`）末尾；
/// 2. 同组内按全拼/ASCII 小写排序键做自然序比较（支持 `1 < 2 < 10`）；
/// 3. 排序键相同时按原小写字符串做自然序比较以保证稳定性。
int compareAlphabetically(String a, String b) {
  if (identical(a, b) || a == b) return 0;

  final bucketA = _alphabetBucketWeight(extractAlphabetIndex(a));
  final bucketB = _alphabetBucketWeight(extractAlphabetIndex(b));
  if (bucketA != bucketB) {
    return bucketA.compareTo(bucketB);
  }

  final keyA = buildAlphabetSortKey(a);
  final keyB = buildAlphabetSortKey(b);
  final keyCmp = compareNatural(keyA, keyB);
  if (keyCmp != 0) {
    return keyCmp;
  }

  return compareNatural(a.toLowerCase(), b.toLowerCase());
}
