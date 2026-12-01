import 'package:collection/collection.dart';
import 'package:lpinyin/lpinyin.dart';

final Map<String, String> _pinyinKeyCache = <String, String>{};
final Map<String, String> _firstLetterCache = <String, String>{};

/// 提取文本用于快速定位的索引字符（返回 `'0'`、`'A'`-`'Z'` 或 `'#'`）。
///
/// - 数字 `0-9` 开头归入 `'0'`；
/// - 英文首字符直接取大写 `A-Z`；
/// - 汉字首字符通过 `lpinyin` 转换为拼音首字母 `A-Z`；
/// - 符号、空白及其他字符统一归入 `'#'`。
String extractAlphabetIndex(String text) {
  final trimmed = text.trimLeft();
  if (trimmed.isEmpty) return '#';

  final firstChar = String.fromCharCode(trimmed.runes.first);
  final cached = _firstLetterCache[firstChar];
  if (cached != null) return cached;

  final result = _computeFirstLetter(firstChar);
  if (_firstLetterCache.length > 4096) {
    _firstLetterCache.clear();
  }
  _firstLetterCache[firstChar] = result;
  return result;
}

String _computeFirstLetter(String firstChar) {
  final code = firstChar.codeUnitAt(0);
  if (code >= 48 && code <= 57) {
    return '0';
  }
  if (code >= 65 && code <= 90) {
    return firstChar;
  }
  if (code >= 97 && code <= 122) {
    return firstChar.toUpperCase();
  }

  if (ChineseHelper.isChinese(firstChar)) {
    try {
      final pinyin = PinyinHelper.getPinyin(
        firstChar,
        separator: '',
        format: PinyinFormat.WITHOUT_TONE,
      );
      if (pinyin.isNotEmpty) {
        final upper = pinyin[0].toUpperCase();
        final upperCode = upper.codeUnitAt(0);
        if (upperCode >= 65 && upperCode <= 90) {
          return upper;
        }
      }
    } catch (_) {
      // 生僻字无法转换时安全降级为 '#'
    }
  }

  return '#';
}

/// 生成用于拼音感知排序的小写排序键。
///
/// 汉字转换为无声调全拼，非汉字保留小写原字符。
String buildAlphabetSortKey(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return '';

  final cached = _pinyinKeyCache[trimmed];
  if (cached != null) return cached;

  final key = _computeSortKey(trimmed);
  if (_pinyinKeyCache.length > 8192) {
    _pinyinKeyCache.clear();
  }
  _pinyinKeyCache[trimmed] = key;
  return key;
}

String _computeSortKey(String text) {
  // 纯 ASCII 快速路径，避免逐字检查汉字
  var hasNonAscii = false;
  for (var i = 0; i < text.length; i++) {
    if (text.codeUnitAt(i) > 127) {
      hasNonAscii = true;
      break;
    }
  }
  if (!hasNonAscii) {
    return text.toLowerCase();
  }

  try {
    return PinyinHelper.getPinyin(
      text,
      separator: '',
      format: PinyinFormat.WITHOUT_TONE,
    ).toLowerCase();
  } catch (_) {
    // 含生僻字时逐字降级转换，确保不抛异常
    final buffer = StringBuffer();
    for (final rune in text.runes) {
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
          buffer.write(ch.toLowerCase());
        }
      } else {
        buffer.write(ch.toLowerCase());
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
