import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lpinyin/lpinyin.dart';

import '../widgets/folder_layout_utils.dart';

/// 右侧快速定位条展示的标准字母序列（A-Z + #）。
const List<String> kAlphabetIndexLetters = <String>[
  'A',
  'B',
  'C',
  'D',
  'E',
  'F',
  'G',
  'H',
  'I',
  'J',
  'K',
  'L',
  'M',
  'N',
  'O',
  'P',
  'Q',
  'R',
  'S',
  'T',
  'U',
  'V',
  'W',
  'X',
  'Y',
  'Z',
  '#',
];

final Map<String, String> _pinyinKeyCache = <String, String>{};
final Map<String, String> _firstLetterCache = <String, String>{};

/// 提取文本用于 A-Z 快速定位的首字母（返回 `'A'`-`'Z'` 或 `'#'`）。
///
/// - 英文首字符直接取大写 `A-Z`；
/// - 汉字首字符通过 `lpinyin` 转换为拼音首字母 `A-Z`；
/// - 数字、符号、空白及其他字符统一归入 `'#'`。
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
  if (letter == '#') return 26;
  final code = letter.codeUnitAt(0);
  if (code >= 65 && code <= 90) return code - 65;
  return 26;
}

/// 拼音感知字符串比较：
/// 1. `A-Z` 分组优先于 `#`；
/// 2. 同组内按全拼/ASCII 小写排序键比较；
/// 3. 排序键相同时按原小写字符串比较以保证稳定性。
int compareAlphabetically(String a, String b) {
  final bucketA = _alphabetBucketWeight(extractAlphabetIndex(a));
  final bucketB = _alphabetBucketWeight(extractAlphabetIndex(b));
  if (bucketA != bucketB) {
    return bucketA.compareTo(bucketB);
  }

  final keyA = buildAlphabetSortKey(a);
  final keyB = buildAlphabetSortKey(b);
  final keyCmp = keyA.compareTo(keyB);
  if (keyCmp != 0) {
    return keyCmp;
  }

  return a.toLowerCase().compareTo(b.toLowerCase());
}

/// 为有序列表构建「首字母 -> 首次出现索引」的映射表。
Map<String, int> buildAlphabetIndexMap<T>(
  List<T> items,
  String Function(T item) labelSelector,
) {
  final map = <String, int>{};
  for (var i = 0; i < items.length; i++) {
    final letter = extractAlphabetIndex(labelSelector(items[i]));
    map.putIfAbsent(letter, () => i);
  }
  return map;
}

/// 计算 [FolderZoomSliverBuilder] / [SliverAnimatedZoomGridDelegate] 中第 [itemIndex] 项的纵向偏移量。
///
/// [leadingOffset] 为该网格段之前所有前置内容（如悬浮栏占位、工具栏、前置分段）的总高度。
double computeZoomGridItemOffset({
  required int itemIndex,
  required FolderZoomLayoutMetrics metrics,
  double leadingOffset = 0.0,
  double listMainAxisSpacing = kFolderListRowSpacing,
  double gridMainAxisSpacing = kGridMainAxisSpacing,
}) {
  if (itemIndex <= 0) return math.max(0.0, leadingOffset);

  final bool isGrid = metrics.isGridTarget;
  final int cols = isGrid ? metrics.animatedGridCols.round().clamp(1, 20) : 1;
  final double rowExtent = isGrid
      ? metrics.targetCardWidth + metrics.animatedGridTextHeight
      : metrics.animatedListExtent;
  final double spacing = isGrid ? gridMainAxisSpacing : listMainAxisSpacing;

  final int rowIndex = itemIndex ~/ cols;
  return math.max(0.0, leadingOffset + rowIndex * (rowExtent + spacing));
}

/// 通过 [GlobalKey] 读取已挂载组件的渲染高度，读取不到时返回 [fallback]。
double measureWidgetHeight(GlobalKey? key, {double fallback = 0.0}) {
  final renderObject = key?.currentContext?.findRenderObject();
  if (renderObject is RenderBox &&
      renderObject.hasSize &&
      renderObject.size.height > 0) {
    return renderObject.size.height;
  }
  return fallback;
}
