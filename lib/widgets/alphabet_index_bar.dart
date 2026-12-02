import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/alphabet_index_utils.dart';

/// 计算页面内容区为避让右侧 [AlphabetIndexBar] 所需的额外右侧内边距。
///
/// [outerAvailableWidth] 为索引条所在 `Stack` 分配给内容区的可用宽度，
/// [contentWidth] 为居中约束后的内容区宽度（通常不超过 `kFolderPageMaxWidth`），
/// [baseRightPadding] 为内容区自身已有的右侧内边距（如 `kGridHorizontalPadding`）。
double alphabetIndexBarExtraRightPadding({
  required double outerAvailableWidth,
  required double contentWidth,
  required double baseRightPadding,
  double gap = 6.0,
  double? indexBarRightPadding,
}) {
  final isDesktop = Platform.isWindows || Platform.isLinux || Platform.isMacOS;
  final barRight = indexBarRightPadding ?? (isDesktop ? 12.0 : 4.0);
  const barWidth = 22.0;
  final requiredClearance = barRight + barWidth + gap;
  final naturalRightMargin =
      math.max(0.0, (outerAvailableWidth - contentWidth) / 2);
  return math.max(
    0.0,
    requiredClearance - naturalRightMargin - baseRightPadding,
  );
}

/// 计算竖屏模式下 [AlphabetIndexBar] 的底部内边距。
///
/// 竖屏下索引条不避让底部浮动 Dock 栏（由 Dock 栏直接覆盖在其上方），
/// 保持与顶部内边距对称，使索引条在屏幕中垂直居中且保留充足的字母间距。
double portraitAlphabetIndexBarBottomPadding(
  BuildContext context, {
  required double topPadding,
}) {
  return math.max(topPadding, MediaQuery.paddingOf(context).bottom + 12.0);
}

/// 索引条默认字母字号。
const double kAlphabetIndexBarFontSize = 10.0;

/// 索引条单个字母槽位的默认理想高度（决定字母间纵向间距）。
const double kAlphabetIndexBarItemHeight = 24.0;

/// 右侧 A-Z 快速定位条（全平台常驻）。
///
/// 支持点击与垂直滑动手势，并在按压/拖拽期间于左侧弹出放大字母气泡提示。
/// 若当前列表高度较紧凑，字母列会自动等比缩放以防止溢出。
class AlphabetIndexBar extends StatefulWidget {
  const AlphabetIndexBar({
    super.key,
    required this.availableLetters,
    required this.onLetterSelected,
    this.letters = kAlphabetIndexLetters,
    this.ascending = true,
    this.topPadding = 8.0,
    this.bottomPadding = 8.0,
    this.rightPadding,
    this.minItemCountMet = true,
    this.fontSize = kAlphabetIndexBarFontSize,
    this.itemHeight = kAlphabetIndexBarItemHeight,
  });

  /// 当前列表中实际存在的索引集合（如 `{'0', 'A', 'C', 'Z', '#'}`）。
  final Set<String> availableLetters;

  /// 选中或滑动命中某个可用索引时的回调。
  final ValueChanged<String> onLetterSelected;

  /// 展示的索引序列，默认 `0` + `A-Z` + `#`。
  final List<String> letters;

  /// 是否为升序；降序时索引条自动反转为 `#` + `Z-A` + `0`。
  final bool ascending;

  /// 顶部避让距离（例如悬浮工具栏高度）。
  final double topPadding;

  /// 底部避让距离（例如 MiniPlayer 或多选面板高度）。
  final double bottomPadding;

  /// 右侧安全边距；桌面端默认预留原生滚动条厚度。
  final double? rightPadding;

  /// 是否满足显示条件（例如条目数达到阈值且为名称排序）。
  final bool minItemCountMet;

  /// 索引字母字号，默认 [kAlphabetIndexBarFontSize]。
  final double fontSize;

  /// 单个索引字母槽位的理想高度（空间不足时等比缩放），默认 [kAlphabetIndexBarItemHeight]。
  final double itemHeight;

  @override
  State<AlphabetIndexBar> createState() => _AlphabetIndexBarState();
}

class _AlphabetIndexBarState extends State<AlphabetIndexBar> {
  final GlobalKey _columnKey = GlobalKey();
  String? _activeLetter;
  String? _bubbleLetter;
  bool _isInteracting = false;
  bool _isHovered = false;
  double? _indicatorCenterY;
  Timer? _hideBubbleTimer;

  List<String> get _effectiveLetters => widget.ascending
      ? widget.letters
      : widget.letters.reversed.toList(growable: false);

  @override
  void dispose() {
    _hideBubbleTimer?.cancel();
    super.dispose();
  }

  double get _effectiveRightPadding {
    if (widget.rightPadding != null) return widget.rightPadding!;
    final isDesktop =
        Platform.isWindows || Platform.isLinux || Platform.isMacOS;
    return isDesktop ? 12.0 : 4.0;
  }

  void _handleTouchAt(Offset localPosition) {
    final renderBox =
        _columnKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize || renderBox.size.height <= 0) {
      return;
    }

    final height = renderBox.size.height;
    final letters = _effectiveLetters;
    final count = letters.length;
    if (count == 0) return;

    final clampedY = localPosition.dy.clamp(0.0, height - 0.01);
    final index = ((clampedY / height) * count).floor().clamp(0, count - 1);
    final targetLetter = _resolveNearestAvailableLetter(letters, index);
    final displayLetter = targetLetter ?? letters[index];

    final itemHeight = height / count;
    final centerY = (index + 0.5) * itemHeight;

    final changed = _activeLetter != displayLetter;
    setState(() {
      _isInteracting = true;
      _activeLetter = displayLetter;
      _bubbleLetter = displayLetter;
      _indicatorCenterY = centerY;
    });

    if (targetLetter != null && changed) {
      if (!(Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        HapticFeedback.selectionClick();
      }
      widget.onLetterSelected(targetLetter);
    }
  }

  /// 若目标字母在列表中不存在，按当前索引条顺序就近吸附到可用字母，保证拖拽跟手不卡顿。
  String? _resolveNearestAvailableLetter(List<String> letters, int rawIndex) {
    if (widget.availableLetters.isEmpty) return null;
    final raw = letters[rawIndex];
    if (widget.availableLetters.contains(raw)) return raw;

    for (var offset = 1; offset < letters.length; offset++) {
      final forward = rawIndex + offset;
      if (forward < letters.length &&
          widget.availableLetters.contains(letters[forward])) {
        return letters[forward];
      }
      final backward = rawIndex - offset;
      if (backward >= 0 &&
          widget.availableLetters.contains(letters[backward])) {
        return letters[backward];
      }
    }
    return null;
  }

  void _endInteraction() {
    _hideBubbleTimer?.cancel();
    _hideBubbleTimer = Timer(const Duration(milliseconds: 280), () {
      if (!mounted) return;
      setState(() {
        _isInteracting = false;
        _activeLetter = null;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.minItemCountMet || widget.availableLetters.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final letters = _effectiveLetters;
    final bubbleVisible = _isInteracting && _bubbleLetter != null;

    return Positioned(
      top: 0,
      bottom: 0,
      right: _effectiveRightPadding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalHeight = constraints.maxHeight;
          final availableHeight =
              totalHeight - widget.topPadding - widget.bottomPadding;
          if (availableHeight < 120) {
            return const SizedBox.shrink();
          }

          // 控制单字母槽位上限为 24dp，既避免在长屏下过度拉散，又保持舒适的点按间距，
          // 并在可用区间内围绕屏幕垂直中线居中。
          final idealHeight = letters.length * widget.itemHeight + 8.0;
          final barHeight = math.min(availableHeight, idealHeight);
          final maxTop = math.max(
            widget.topPadding,
            totalHeight - widget.bottomPadding - barHeight,
          );
          final barTop = ((totalHeight - barHeight) / 2).clamp(
            widget.topPadding,
            maxTop,
          );

          return Padding(
            padding: EdgeInsets.only(top: barTop),
            child: Align(
              alignment: Alignment.topRight,
              child: SizedBox(
                height: barHeight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 左侧悬浮放大字母气泡（带淡入淡出过渡）
                    if (_bubbleLetter != null && _indicatorCenterY != null)
                      IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: bubbleVisible ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 150),
                          curve: Curves.easeOut,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: SizedBox(
                              height: barHeight,
                              width: 52,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned(
                                    top: (_indicatorCenterY! - 26).clamp(
                                      0.0,
                                      (barHeight - 52).clamp(0.0, barHeight),
                                    ),
                                    right: 0,
                                    child: _AlphabetBubble(
                                      letter: _bubbleLetter!,
                                      backgroundColor: colorScheme.primary,
                                      foregroundColor: colorScheme.onPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

              // 索引条本体
              MouseRegion(
                onEnter: (_) => setState(() => _isHovered = true),
                onExit: (_) => setState(() => _isHovered = false),
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    _hideBubbleTimer?.cancel();
                    _handleTouchAt(details.localPosition);
                  },
                  onTapUp: (_) => _endInteraction(),
                  onTapCancel: _endInteraction,
                  onVerticalDragStart: (details) {
                    _hideBubbleTimer?.cancel();
                    _handleTouchAt(details.localPosition);
                  },
                  onVerticalDragUpdate: (details) {
                    _handleTouchAt(details.localPosition);
                  },
                  onVerticalDragEnd: (_) => _endInteraction(),
                  onVerticalDragCancel: _endInteraction,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 22,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: (_isInteracting || _isHovered)
                          ? (isDark
                              ? colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.78)
                              : colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.85))
                          : (isDark
                              ? colorScheme.surface.withValues(alpha: 0.36)
                              : colorScheme.surface.withValues(alpha: 0.45)),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(
                          alpha: (_isInteracting || _isHovered) ? 0.35 : 0.16,
                        ),
                        width: 0.6,
                      ),
                    ),
                    child: Column(
                      key: _columnKey,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        for (final letter in letters)
                          Expanded(
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  letter,
                                  style: TextStyle(
                                    fontSize: widget.fontSize,
                                    height: 1.0,
                                    fontWeight: _activeLetter == letter
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: _activeLetter == letter
                                        ? colorScheme.primary
                                        : widget.availableLetters
                                                .contains(letter)
                                            ? colorScheme.onSurface
                                                .withValues(alpha: 0.82)
                                            : colorScheme.onSurface
                                                .withValues(alpha: 0.25),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AlphabetBubble extends StatelessWidget {
  const _AlphabetBubble({
    required this.letter,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String letter;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      elevation: 6,
      shadowColor: Colors.black26,
      shape: const CircleBorder(),
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          letter,
          style: TextStyle(
            color: foregroundColor,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}
