import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../widgets/folder_layout_utils.dart';
import 'pinyin_sort_utils.dart';

export 'pinyin_sort_utils.dart'
    show buildAlphabetSortKey, compareAlphabetically, extractAlphabetIndex;

/// 右侧快速定位条展示的标准索引序列（0 + A-Z + #）。
const List<String> kAlphabetIndexLetters = <String>[
  '0',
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
