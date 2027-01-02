import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/settings/theme_color_helper.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/app_surface_palette.dart';
import 'package:vynody/widgets/playback/blended_artwork_background.dart';

/// 手动取色编辑器确认后返回的结果。
@immutable
class CustomPaletteEditResult {
  const CustomPaletteEditResult.mesh(List<Color> colors)
    : meshColors = colors,
      blendedColors = null;

  const CustomPaletteEditResult.blended(BlendedPaletteColors colors)
    : meshColors = null,
      blendedColors = colors;

  final List<Color>? meshColors;
  final BlendedPaletteColors? blendedColors;
}

/// 根据配色模式与当前横竖屏状态，计算手动取色编辑器默认选中的色槽下标。
///
/// - 动态流变模式：始终从第 1 色槽（`0`）开始；
/// - 融合封面模式：横屏选中横屏近端色（`0`），竖屏选中竖屏近端色（`2`）。
int resolveInitialCustomPaletteSlot({
  required PaletteBackgroundMode mode,
  required bool isLandscape,
}) {
  if (mode == PaletteBackgroundMode.blended && !isLandscape) {
    return 2; // portraitNear
  }
  return 0; // mesh1 or landscapeNear
}

/// 打开手动取色 / 色号编辑弹窗。
///
/// 支持从封面图片点击或拖动实时吸管取色、直接输入 `#RRGGBB` 色号以及打开色盘微调；
/// 编辑过程中会实时预览播放页背景，取消时返回 `null`（由调用方恢复原预览）。
Future<CustomPaletteEditResult?> showCustomPaletteEditorDialog({
  required BuildContext context,
  required WidgetRef ref,
  required MusicFile song,
  required PaletteBackgroundMode mode,
  required Uint8List? coverBytes,
  required BlendedArtworkEdgeSample? edgeSample,
  required List<Color> initialMeshColors,
  required BlendedPaletteColors initialBlendedColors,
  required Map<String, Color> originalThemeColors,
  required SongPaletteProfile baseProfile,
  bool? isLandscape,
}) {
  final bool initialIsLandscape = isLandscape ?? () {
    final size = MediaQuery.sizeOf(context);
    return size.width > size.height;
  }();
  return showDialog<CustomPaletteEditResult>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.42),
    builder: (dialogContext) {
      return _CustomPaletteEditorDialog(
        song: song,
        mode: mode,
        coverBytes: coverBytes,
        edgeSample: edgeSample,
        initialMeshColors: initialMeshColors,
        initialBlendedColors: initialBlendedColors,
        originalThemeColors: originalThemeColors,
        baseProfile: baseProfile,
        initialIsLandscape: initialIsLandscape,
      );
    },
  );
}

class _CustomPaletteEditorDialog extends ConsumerStatefulWidget {
  const _CustomPaletteEditorDialog({
    required this.song,
    required this.mode,
    required this.coverBytes,
    required this.edgeSample,
    required this.initialMeshColors,
    required this.initialBlendedColors,
    required this.originalThemeColors,
    required this.baseProfile,
    required this.initialIsLandscape,
  });

  final MusicFile song;
  final PaletteBackgroundMode mode;
  final Uint8List? coverBytes;
  final BlendedArtworkEdgeSample? edgeSample;
  final List<Color> initialMeshColors;
  final BlendedPaletteColors initialBlendedColors;
  final Map<String, Color> originalThemeColors;
  final SongPaletteProfile baseProfile;
  final bool initialIsLandscape;

  @override
  ConsumerState<_CustomPaletteEditorDialog> createState() =>
      _CustomPaletteEditorDialogState();
}

class _CustomPaletteEditorDialogState
    extends ConsumerState<_CustomPaletteEditorDialog> {
  // 0..3:
  // - mesh: mesh1..mesh4
  // - blended: 0=landscapeNear, 1=landscapeFar, 2=portraitNear, 3=portraitFar
  late List<Color> _slots;
  int _selectedSlot = 0;

  late final TextEditingController _hexController;
  String? _hexError;
  bool _updatingHexFromCode = false;

  ui.Image? _decodedImage;
  ByteData? _rgbaBytes;
  int _imageWidth = 0;
  int _imageHeight = 0;
  bool _decodeFailed = false;

  // 当前各色槽在封面上的归一化坐标（若通过封面取色设置，用于绘制标记）。
  final Map<int, Offset> _slotPositions = {};
  Offset? _dragNormalizedPos;
  bool _isDraggingCover = false;

  bool get _isMesh => widget.mode == PaletteBackgroundMode.mesh;

  @override
  void initState() {
    super.initState();
    if (_isMesh) {
      final source = widget.initialMeshColors;
      _slots = List<Color>.generate(4, (i) {
        if (i < source.length) return source[i].withAlpha(255);
        return const Color(0xFF242938);
      });
    } else {
      final b = widget.initialBlendedColors;
      _slots = <Color>[
        b.landscapeNear.withAlpha(255),
        b.landscapeFar.withAlpha(255),
        b.portraitNear.withAlpha(255),
        b.portraitFar.withAlpha(255),
      ];
    }

    _selectedSlot = resolveInitialCustomPaletteSlot(
      mode: widget.mode,
      isLandscape: widget.initialIsLandscape,
    );
    _hexController = TextEditingController(
      text: ThemeColorHelper.formatHexRgb(_slots[_selectedSlot]),
    );
    _hexController.addListener(_onHexTextChanged);

    final bytes = widget.coverBytes;
    if (bytes != null && bytes.isNotEmpty) {
      _decodeCover(bytes);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _previewCurrent();
    });
  }

  @override
  void dispose() {
    _hexController.removeListener(_onHexTextChanged);
    _hexController.dispose();
    _decodedImage?.dispose();
    _decodedImage = null;
    super.dispose();
  }

  Future<void> _decodeCover(Uint8List bytes) async {
    try {
      final image = await decodeImageFromList(bytes);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (!mounted) {
        image.dispose();
        return;
      }
      if (data == null || image.width <= 0 || image.height <= 0) {
        image.dispose();
        setState(() => _decodeFailed = true);
        return;
      }
      setState(() {
        _decodedImage = image;
        _rgbaBytes = data;
        _imageWidth = image.width;
        _imageHeight = image.height;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _decodeFailed = true);
      }
    }
  }

  Color? _samplePixel(Offset normalized) {
    final bytes = _rgbaBytes;
    if (bytes == null || _imageWidth <= 0 || _imageHeight <= 0) return null;
    final px = (normalized.dx.clamp(0.0, 1.0) * (_imageWidth - 1)).round();
    final py = (normalized.dy.clamp(0.0, 1.0) * (_imageHeight - 1)).round();
    final offset = (py * _imageWidth + px) * 4;
    if (offset < 0 || offset + 3 >= bytes.lengthInBytes) return null;
    final r = bytes.getUint8(offset);
    final g = bytes.getUint8(offset + 1);
    final b = bytes.getUint8(offset + 2);
    return Color.fromARGB(255, r, g, b);
  }

  void _syncHexField(Color color) {
    final formatted = ThemeColorHelper.formatHexRgb(color);
    _updatingHexFromCode = true;
    _hexController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
    _updatingHexFromCode = false;
    _hexError = null;
  }

  void _onHexTextChanged() {
    if (_updatingHexFromCode) return;
    final parsed = ThemeColorHelper.parseHexColor(_hexController.text);
    if (parsed == null) {
      if (_hexError == null) {
        setState(() => _hexError = 'invalid');
      }
      return;
    }
    setState(() {
      _slots[_selectedSlot] = parsed;
      _slotPositions.remove(_selectedSlot);
      _hexError = null;
    });
    _previewCurrent();
  }

  void _selectSlot(int index) {
    if (index == _selectedSlot) return;
    setState(() {
      _selectedSlot = index;
      _syncHexField(_slots[index]);
    });
  }

  void _applyPickedColor(Color color, {Offset? normalizedPos}) {
    final opaque = color.withAlpha(255);
    setState(() {
      _slots[_selectedSlot] = opaque;
      if (normalizedPos != null) {
        _slotPositions[_selectedSlot] = normalizedPos;
      } else {
        _slotPositions.remove(_selectedSlot);
      }
      _syncHexField(opaque);
    });
    _previewCurrent();
  }

  BlendedPaletteColors _currentBlended() => BlendedPaletteColors(
    landscapeNear: _slots[0],
    landscapeFar: _slots[1],
    portraitNear: _slots[2],
    portraitFar: _slots[3],
  );

  void _previewCurrent() {
    final audioService = ref.read(audioServiceProvider);
    if (audioService.currentMusic?.path != widget.song.path) return;
    final previewProfile = _isMesh
        ? widget.baseProfile.copyWith(
            meshActive: PaletteChoice.custom,
            customMeshColors: List<Color>.unmodifiable(_slots),
          )
        : widget.baseProfile.copyWith(
            blendedActive: PaletteChoice.custom,
            customBlendedColors: _currentBlended(),
          );
    final resolved = ThemeColorHelper.resolveActiveColors(
      widget.originalThemeColors,
      previewProfile,
    );
    audioService.previewThemeColors(resolved);
  }

  void _handleCoverPointer(Offset localPos, Size displaySize, {required bool dragging}) {
    if (displaySize.width <= 0 || displaySize.height <= 0) return;
    final normalized = Offset(
      (localPos.dx / displaySize.width).clamp(0.0, 1.0),
      (localPos.dy / displaySize.height).clamp(0.0, 1.0),
    );
    final sampled = _samplePixel(normalized);
    if (sampled == null) return;
    setState(() {
      _dragNormalizedPos = dragging ? normalized : null;
      _isDraggingCover = dragging;
      _slots[_selectedSlot] = sampled;
      _slotPositions[_selectedSlot] = normalized;
      _syncHexField(sampled);
    });
    _previewCurrent();
  }

  Future<void> _openColorWheel() async {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    Color tempColor = _slots[_selectedSlot];
    final picked = await showDialog<Color>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppSurfacePalette.elevatedSurface(theme.colorScheme),
          title: Text(
            l10n.paletteCustomColorWheel,
            style: theme.textTheme.titleMedium,
          ),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: tempColor,
              onColorChanged: (c) {
                tempColor = c.withAlpha(255);
                final audioService = ref.read(audioServiceProvider);
                if (audioService.currentMusic?.path == widget.song.path) {
                  final nextSlots = List<Color>.from(_slots);
                  nextSlots[_selectedSlot] = tempColor;
                  final previewProfile = _isMesh
                      ? widget.baseProfile.copyWith(
                          meshActive: PaletteChoice.custom,
                          customMeshColors: nextSlots,
                        )
                      : widget.baseProfile.copyWith(
                          blendedActive: PaletteChoice.custom,
                          customBlendedColors: BlendedPaletteColors(
                            landscapeNear: nextSlots[0],
                            landscapeFar: nextSlots[1],
                            portraitNear: nextSlots[2],
                            portraitFar: nextSlots[3],
                          ),
                        );
                  audioService.previewThemeColors(
                    ThemeColorHelper.resolveActiveColors(
                      widget.originalThemeColors,
                      previewProfile,
                    ),
                  );
                }
              },
              pickerAreaHeightPercent: 0.72,
              enableAlpha: false,
              displayThumbColor: true,
              paletteType: PaletteType.hsv,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(null),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(tempColor),
              child: Text(l10n.paletteCustomConfirm),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    if (picked != null) {
      _applyPickedColor(picked);
    } else {
      _previewCurrent();
    }
  }

  void _confirm() {
    if (_isMesh) {
      Navigator.of(context).pop(
        CustomPaletteEditResult.mesh(
          List<Color>.unmodifiable(_slots.map((c) => c.withAlpha(255))),
        ),
      );
    } else {
      Navigator.of(context).pop(
        CustomPaletteEditResult.blended(_currentBlended()),
      );
    }
  }

  String _slotShortLabel(AppLocalizations l10n, int index) {
    if (_isMesh) return l10n.paletteCustomMeshSlot(index + 1);
    return switch (index) {
      0 || 2 => l10n.paletteCustomNearColor,
      _ => l10n.paletteCustomFarColor,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasCoverImage = _decodedImage != null && _rgbaBytes != null;
    final hasCoverBytes =
        widget.coverBytes != null && widget.coverBytes!.isNotEmpty;

    final screenSize = MediaQuery.sizeOf(context);
    final isWideLayout =
        screenSize.width >= 760 && screenSize.width > screenSize.height;
    final double dialogWidth = isWideLayout
        ? (screenSize.width - 112).clamp(660.0, 860.0)
        : (screenSize.width - 64).clamp(280.0, 520.0);
    final double maxCoverHeight = isWideLayout
        ? (screenSize.height * 0.62).clamp(260.0, 440.0)
        : (screenSize.height * 0.50).clamp(260.0, 460.0);
    final double maxContentHeight = (screenSize.height * 0.72).clamp(
      280.0,
      640.0,
    );

    final controlsPanel = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isMesh)
          _buildMeshSlots(context, l10n, theme, colorScheme)
        else
          _buildBlendedSlots(context, l10n, theme, colorScheme),
        const SizedBox(height: 14),
        _buildHexEditorRow(context, l10n, theme, colorScheme),
      ],
    );

    final coverSampler = _buildCoverSampler(
      context: context,
      l10n: l10n,
      theme: theme,
      colorScheme: colorScheme,
      hasCoverImage: hasCoverImage,
      hasCoverBytes: hasCoverBytes,
      maxHeight: maxCoverHeight,
      fillWidth: !isWideLayout,
    );

    return AlertDialog(
      backgroundColor: AppSurfacePalette.elevatedSurface(colorScheme),
      insetPadding: isWideLayout
          ? const EdgeInsets.symmetric(horizontal: 32, vertical: 20)
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      title: Row(
        children: [
          Icon(
            AppIcons.pick(AppIcons.palette, Icons.colorize_rounded),
            size: 20,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.paletteCustomEditorTitle,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: dialogWidth,
        child: isWideLayout
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 11,
                    child: coverSampler,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    flex: 10,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: maxContentHeight),
                      child: SingleChildScrollView(
                        child: controlsPanel,
                      ),
                    ),
                  ),
                ],
              )
            : ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxContentHeight),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      coverSampler,
                      const SizedBox(height: 14),
                      controlsPanel,
                    ],
                  ),
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _confirm,
          child: Text(l10n.paletteCustomConfirm),
        ),
      ],
    );
  }

  Widget _buildCoverSampler({
    required BuildContext context,
    required AppLocalizations l10n,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required bool hasCoverImage,
    required bool hasCoverBytes,
    required double maxHeight,
    required bool fillWidth,
  }) {
    if (!hasCoverBytes || _decodeFailed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              size: 20,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.paletteCustomNoCoverHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (!hasCoverImage) {
      return const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final aspect = (_imageWidth / _imageHeight).clamp(0.4, 2.5);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, outerConstraints) {
            final maxWidth = outerConstraints.maxWidth;
            final double targetWidth = fillWidth
                ? maxWidth
                : (maxHeight * aspect).clamp(0.0, maxWidth);
            final double targetHeight = (targetWidth / aspect).clamp(
              0.0,
              maxHeight,
            );
            final double displayWidth = fillWidth && targetHeight < targetWidth / aspect
                ? targetHeight * aspect
                : targetWidth;

            return Center(
              child: SizedBox(
                width: displayWidth,
                height: targetHeight,
                child: Builder(
                  builder: (context) {
                    final size = Size(displayWidth, targetHeight);
                    final dragPos = _dragNormalizedPos;
                    final activeColor = _slots[_selectedSlot];
                    final hexText = ThemeColorHelper.formatHexRgb(activeColor);

                    return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.precise,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) => _handleCoverPointer(
                          d.localPosition,
                          size,
                          dragging: false,
                        ),
                        onPanStart: (d) => _handleCoverPointer(
                          d.localPosition,
                          size,
                          dragging: true,
                        ),
                        onPanUpdate: (d) => _handleCoverPointer(
                          d.localPosition,
                          size,
                          dragging: true,
                        ),
                        onPanEnd: (_) => setState(() {
                          _isDraggingCover = false;
                          _dragNormalizedPos = null;
                        }),
                        onPanCancel: () => setState(() {
                          _isDraggingCover = false;
                          _dragNormalizedPos = null;
                        }),
                        child: Stack(
                          fit: StackFit.expand,
                          clipBehavior: Clip.none,
                          children: [
                            RawImage(
                              image: _decodedImage,
                              fit: BoxFit.fill,
                              filterQuality: FilterQuality.medium,
                            ),
                            // 各色槽的取色标记点
                            for (final entry in _slotPositions.entries)
                              Positioned(
                                left: entry.value.dx * size.width -
                                    (entry.key == _selectedSlot ? 10 : 7),
                                top: entry.value.dy * size.height -
                                    (entry.key == _selectedSlot ? 10 : 7),
                                child: IgnorePointer(
                                  child: _ReticleMarker(
                                    color: _slots[entry.key],
                                    selected: entry.key == _selectedSlot,
                                    label: _isMesh
                                        ? '${entry.key + 1}'
                                        : switch (entry.key) {
                                            0 => 'H1',
                                            1 => 'H2',
                                            2 => 'V1',
                                            _ => 'V2',
                                          },
                                  ),
                                ),
                              ),
                            // 拖动时的悬浮取色气泡
                            if (_isDraggingCover && dragPos != null)
                              Positioned(
                                left: (dragPos.dx * size.width - 48)
                                    .clamp(4.0, (size.width - 100).clamp(4.0, double.infinity)),
                                top: dragPos.dy * size.height > 44
                                    ? dragPos.dy * size.height - 42
                                    : dragPos.dy * size.height + 16,
                                child: IgnorePointer(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.78),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.35),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 14,
                                          height: 14,
                                          decoration: BoxDecoration(
                                            color: activeColor,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 1.2,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          hexText,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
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
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Text(
          l10n.paletteCustomCoverHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildMeshSlots(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.aiPaletteMeshLabel,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 22,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(colors: _slots),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 0.6,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ColorSlotChip(
                label: _slotShortLabel(l10n, 0),
                color: _slots[0],
                selected: _selectedSlot == 0,
                onTap: () => _selectSlot(0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ColorSlotChip(
                label: _slotShortLabel(l10n, 1),
                color: _slots[1],
                selected: _selectedSlot == 1,
                onTap: () => _selectSlot(1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _ColorSlotChip(
                label: _slotShortLabel(l10n, 2),
                color: _slots[2],
                selected: _selectedSlot == 2,
                onTap: () => _selectSlot(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ColorSlotChip(
                label: _slotShortLabel(l10n, 3),
                color: _slots[3],
                selected: _selectedSlot == 3,
                onTap: () => _selectSlot(3),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBlendedSlots(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final rightEdge = widget.edgeSample?.rightEdgeColor;
    final bottomEdge = widget.edgeSample?.bottomEdgeColor;

    Widget buildSection({
      required String title,
      required Color? edgeColor,
      required int nearIndex,
      required int farIndex,
    }) {
      final gradientColors = <Color>[
        ?edgeColor,
        BlendedArtworkPalette.clampLuminanceMax(
          _slots[nearIndex],
          BlendedArtworkPalette.aiCustomMaxLuminance,
        ),
        BlendedArtworkPalette.clampLuminanceMax(
          _slots[farIndex],
          BlendedArtworkPalette.aiCustomMaxLuminance,
        ),
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            height: 20,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              gradient: LinearGradient(colors: gradientColors),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
                width: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _ColorSlotChip(
                  label: _slotShortLabel(l10n, nearIndex),
                  color: _slots[nearIndex],
                  selected: _selectedSlot == nearIndex,
                  onTap: () => _selectSlot(nearIndex),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ColorSlotChip(
                  label: _slotShortLabel(l10n, farIndex),
                  color: _slots[farIndex],
                  selected: _selectedSlot == farIndex,
                  onTap: () => _selectSlot(farIndex),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        buildSection(
          title: l10n.aiPaletteBlendedLandscapeLabel,
          edgeColor: rightEdge,
          nearIndex: 0,
          farIndex: 1,
        ),
        const SizedBox(height: 12),
        buildSection(
          title: l10n.aiPaletteBlendedPortraitLabel,
          edgeColor: bottomEdge,
          nearIndex: 2,
          farIndex: 3,
        ),
      ],
    );
  }

  Widget _buildHexEditorRow(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final activeColor = _slots[_selectedSlot];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: _openColorWheel,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: activeColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.8),
                width: 1.2,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _hexController,
            decoration: InputDecoration(
              labelText: l10n.paletteCustomHexLabel,
              isDense: true,
              border: const OutlineInputBorder(),
              errorText: _hexError != null ? l10n.paletteCustomHexInvalid : null,
            ),
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 0,
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: OutlinedButton.icon(
              onPressed: _openColorWheel,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.color_lens_outlined, size: 16),
              label: Text(
                l10n.paletteCustomColorWheel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorSlotChip extends StatelessWidget {
  const _ColorSlotChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hex = ThemeColorHelper.formatHexRgb(color);
    return Material(
      color: selected
          ? colorScheme.primaryContainer.withValues(alpha: 0.38)
          : colorScheme.surfaceContainerHighest.withValues(alpha: 0.32),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant.withValues(alpha: 0.45),
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 0.8,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    Text(
                      hex,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: colorScheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReticleMarker extends StatelessWidget {
  const _ReticleMarker({
    required this.color,
    required this.selected,
    required this.label,
  });

  final Color color;
  final bool selected;
  final String label;

  @override
  Widget build(BuildContext context) {
    final size = selected ? 20.0 : 14.0;
    final foreground = color.computeLuminance() > 0.5
        ? Colors.black87
        : Colors.white;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: selected ? 2.2 : 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: selected ? 5 : 3,
          ),
        ],
      ),
      child: selected
          ? Text(
              label,
              style: TextStyle(
                color: foreground,
                fontSize: 8,
                fontWeight: FontWeight.w700,
                height: 1.0,
              ),
            )
          : null,
    );
  }
}
