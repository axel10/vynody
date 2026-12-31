import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/dialogs/ai_palette_suggestion_dialog.dart';
import 'package:vynody/dialogs/custom_palette_editor_dialog.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/settings/theme_color_helper.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/app_snack_bar.dart';
import 'package:vynody/utils/app_surface_palette.dart';
import 'package:vynody/utils/artwork_export_helper.dart';
import 'package:vynody/widgets/playback/blended_artwork_background.dart';

/// 打开「配色方案」选择面板，允许用户分别在「动态流变」与「融合封面」模式下
/// 无损切换算法配色与已生成的 AI 配色，互不影响。
Future<void> showPaletteSchemePickerDialog(
  BuildContext context,
  WidgetRef ref,
  MusicFile song,
) async {
  final audioService = ref.read(audioServiceProvider);
  final rawBytes = song.artworkBytes ?? audioService.getCachedArtwork(song.path);
  final coverPath = song.artworkPath ?? song.thumbnailPath;
  final resolvedBytes = await ArtworkExportHelper.resolveCoverBytes(
    bytes: rawBytes,
    filePath: coverPath,
  );
  if (!context.mounted) return;

  final edgeSample = (resolvedBytes != null && resolvedBytes.isNotEmpty)
      ? await BlendedArtworkEdgeSampler.instance.getOrSample(
          key: 'ai_palette_${song.path}',
          artworkBytes: resolvedBytes,
          artworkPath: coverPath,
        )
      : null;
  if (!context.mounted) return;

  final originalColors = Map<String, Color>.from(
    ref.read(audioCurrentThemeColorsMapProvider),
  );
  final profile = ThemeColorHelper.readPaletteProfile(song.themeColorsBlob);
  final backgroundType = ref.read(settingsServiceProvider).playbackBackgroundType;
  final initialMode = backgroundType == kPlaybackBackgroundBlendedArtwork
      ? PaletteBackgroundMode.blended
      : PaletteBackgroundMode.mesh;

  final openGenerator = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (dialogContext) {
      return _PaletteSchemePickerDialog(
        song: song,
        profile: profile,
        edgeSample: edgeSample,
        coverBytes: resolvedBytes,
        originalColors: originalColors,
        initialMode: initialMode,
      );
    },
  );

  if (openGenerator == true && context.mounted && AppFeatures.enableAi) {
    await showAiPaletteSuggestionDialog(context, ref, song);
  }
}

class _PaletteSchemePickerDialog extends ConsumerStatefulWidget {
  const _PaletteSchemePickerDialog({
    required this.song,
    required this.profile,
    required this.edgeSample,
    required this.coverBytes,
    required this.originalColors,
    required this.initialMode,
  });

  final MusicFile song;
  final SongPaletteProfile profile;
  final BlendedArtworkEdgeSample? edgeSample;
  final Uint8List? coverBytes;
  final Map<String, Color> originalColors;
  final PaletteBackgroundMode initialMode;

  @override
  ConsumerState<_PaletteSchemePickerDialog> createState() =>
      _PaletteSchemePickerDialogState();
}

class _PaletteSchemePickerDialogState
    extends ConsumerState<_PaletteSchemePickerDialog> {
  late PaletteBackgroundMode _activeMode;
  late PaletteChoice _meshChoice;
  late int _meshAiIndex;
  late PaletteChoice _blendedChoice;
  late int _blendedAiIndex;
  List<Color>? _customMeshColors;
  BlendedPaletteColors? _customBlendedColors;
  bool _applyToSameAlbum = false;
  bool _isApplying = false;
  bool _applied = false;

  bool get _canApplyToSameAlbum {
    final album = widget.song.album?.trim() ?? '';
    return album.isNotEmpty &&
        album.toLowerCase() != 'unknown album' &&
        album.toLowerCase() != 'unknown';
  }

  @override
  void initState() {
    super.initState();
    _activeMode = widget.initialMode;
    _meshChoice = widget.profile.meshActive;
    _meshAiIndex = widget.profile.activeAiMeshIndex;
    _blendedChoice = widget.profile.blendedActive;
    _blendedAiIndex = widget.profile.activeAiBlendedIndex;
    _customMeshColors = widget.profile.customMeshColors;
    _customBlendedColors = widget.profile.customBlendedColors;
  }

  @override
  void dispose() {
    if (!_applied) {
      final audioService = ref.read(audioServiceProvider);
      if (audioService.currentMusic?.path == widget.song.path) {
        audioService.previewThemeColors(widget.originalColors);
      }
    }
    super.dispose();
  }

  SongPaletteProfile _buildPreviewProfile() {
    return widget.profile.copyWith(
      meshActive: _meshChoice,
      activeAiMeshIndex: _meshAiIndex,
      blendedActive: _blendedChoice,
      activeAiBlendedIndex: _blendedAiIndex,
      customMeshColors: _customMeshColors,
      customBlendedColors: _customBlendedColors,
    );
  }

  List<Color> _resolveCurrentMeshColorsForEdit() {
    if (_meshChoice == PaletteChoice.custom &&
        _customMeshColors != null &&
        _customMeshColors!.length >= 4) {
      return _customMeshColors!.take(4).toList(growable: false);
    }
    if (_meshChoice == PaletteChoice.ai && widget.profile.hasAiMesh) {
      final index = _meshAiIndex.clamp(
        0,
        widget.profile.aiMeshSchemes.length - 1,
      );
      return widget.profile.aiMeshSchemes[index].colors
          .take(4)
          .toList(growable: false);
    }
    final algo = _resolveAlgorithmMeshPreviewColors();
    if (algo.length >= 4) return algo;
    return ThemeColorHelper.resolveMeshColors(widget.originalColors);
  }

  BlendedPaletteColors _resolveCurrentBlendedColorsForEdit() {
    if (_blendedChoice == PaletteChoice.custom &&
        _customBlendedColors != null) {
      return _customBlendedColors!;
    }
    if (_blendedChoice == PaletteChoice.ai && widget.profile.hasAiBlended) {
      final index = _blendedAiIndex.clamp(
        0,
        widget.profile.aiBlendedSchemes.length - 1,
      );
      return widget.profile.aiBlendedSchemes[index].colors;
    }
    return _resolveAlgorithmBlendedPreview();
  }

  Future<void> _openCustomEditor(PaletteBackgroundMode mode) async {
    final result = await showCustomPaletteEditorDialog(
      context: context,
      ref: ref,
      song: widget.song,
      mode: mode,
      coverBytes: widget.coverBytes,
      edgeSample: widget.edgeSample,
      initialMeshColors: _resolveCurrentMeshColorsForEdit(),
      initialBlendedColors: _resolveCurrentBlendedColorsForEdit(),
      originalThemeColors: widget.originalColors,
      baseProfile: _buildPreviewProfile(),
    );
    if (!mounted) return;
    if (result == null) {
      _previewCurrentSelection();
      return;
    }
    setState(() {
      if (mode == PaletteBackgroundMode.mesh && result.meshColors != null) {
        _customMeshColors = result.meshColors;
        _meshChoice = PaletteChoice.custom;
      } else if (mode == PaletteBackgroundMode.blended &&
          result.blendedColors != null) {
        _customBlendedColors = result.blendedColors;
        _blendedChoice = PaletteChoice.custom;
      }
    });
    _previewCurrentSelection();
  }

  void _previewCurrentSelection() {
    final audioService = ref.read(audioServiceProvider);
    if (audioService.currentMusic?.path != widget.song.path) return;
    final previewColors = ThemeColorHelper.resolveActiveColors(
      widget.originalColors,
      _buildPreviewProfile(),
    );
    audioService.previewThemeColors(previewColors);
  }

  List<Color> _resolveAlgorithmMeshPreviewColors() {
    final algoMesh = widget.profile.algoMeshColors;
    if (algoMesh != null && algoMesh.length >= 4) {
      return algoMesh.take(4).toList(growable: false);
    }
    if (widget.profile.meshActive == PaletteChoice.algorithm) {
      return ThemeColorHelper.resolveMeshColors(widget.originalColors);
    }
    return const [];
  }

  BlendedPaletteColors _resolveAlgorithmBlendedPreview() {
    final algoThemeColors = ThemeColorHelper.resolveActiveColors(
      widget.originalColors,
      widget.profile.copyWith(
        meshActive: PaletteChoice.algorithm,
        blendedActive: PaletteChoice.algorithm,
      ),
    );
    final landscape = BlendedArtworkPalette.resolve(
      edgeColor: widget.edgeSample?.rightEdgeColor,
      themeColors: algoThemeColors,
      isLandscape: true,
    );
    final portrait = BlendedArtworkPalette.resolve(
      edgeColor: widget.edgeSample?.bottomEdgeColor,
      themeColors: algoThemeColors,
      isLandscape: false,
    );
    return BlendedPaletteColors(
      landscapeNear: landscape.settledNearColor,
      landscapeFar: landscape.farColor,
      portraitNear: portrait.settledNearColor,
      portraitFar: portrait.farColor,
    );
  }

  Future<void> _applyChoices() async {
    if (_isApplying) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isApplying = true;
    });

    try {
      final audioService = ref.read(audioServiceProvider);
      final count = await audioService.applyPaletteChoicesToSong(
        songPath: widget.song.path,
        meshChoice: _meshChoice,
        meshAiIndex: _meshAiIndex,
        customMeshColors: _customMeshColors,
        blendedChoice: _blendedChoice,
        blendedAiIndex: _blendedAiIndex,
        customBlendedColors: _customBlendedColors,
        applyToSameAlbum: _canApplyToSameAlbum && _applyToSameAlbum,
      );
      _applied = true;
      if (!mounted) return;
      Navigator.of(context).pop(false);
      AppSnackBar.show(
        context,
        ref,
        SnackBar(
          content: Text(
            count > 1
                ? l10n.aiPaletteSchemeSwitchedAlbum(count)
                : l10n.aiPaletteSchemeSwitchedSuccess,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isApplying = false;
      });
      AppSnackBar.show(
        context,
        ref,
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isMeshTab = _activeMode == PaletteBackgroundMode.mesh;
    final currentChoice = isMeshTab ? _meshChoice : _blendedChoice;
    final currentAiIndex = isMeshTab ? _meshAiIndex : _blendedAiIndex;
    final hasAiForTab = isMeshTab
        ? widget.profile.hasAiMesh
        : widget.profile.hasAiBlended;

    final algoMeshColors = isMeshTab
        ? _resolveAlgorithmMeshPreviewColors()
        : const <Color>[];
    final algoBlended = isMeshTab ? null : _resolveAlgorithmBlendedPreview();

    return AlertDialog(
      backgroundColor: AppSurfacePalette.elevatedSurface(colorScheme),
      title: Row(
        children: [
          Icon(
            AppIcons.pick(AppIcons.sliders, Icons.tune_rounded),
            size: 20,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.aiPaletteSchemePanelTitle,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.aiPaletteSchemePanelHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<PaletteBackgroundMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: PaletteBackgroundMode.mesh,
                    label: Text(l10n.aiPaletteScopeMesh),
                  ),
                  ButtonSegment(
                    value: PaletteBackgroundMode.blended,
                    label: Text(l10n.aiPaletteScopeBlended),
                  ),
                ],
                selected: {_activeMode},
                onSelectionChanged: (selection) {
                  if (selection.isEmpty) return;
                  setState(() {
                    _activeMode = selection.first;
                  });
                },
              ),
              const SizedBox(height: 14),
              // 算法配色卡片
              _SchemeOptionCard(
                title: l10n.aiPaletteAlgorithmSchemeTitle,
                description: l10n.aiPaletteAlgorithmSchemeDesc,
                selected: currentChoice == PaletteChoice.algorithm,
                preview: isMeshTab
                    ? (algoMeshColors.isNotEmpty
                          ? _SchemePreviewBar(
                              label: l10n.aiPaletteMeshLabel,
                              colors: algoMeshColors,
                            )
                          : null)
                    : _BlendedPreviewRow(
                        rightEdgeColor: widget.edgeSample?.rightEdgeColor,
                        bottomEdgeColor: widget.edgeSample?.bottomEdgeColor,
                        blended: algoBlended!,
                      ),
                onTap: () {
                  setState(() {
                    if (isMeshTab) {
                      _meshChoice = PaletteChoice.algorithm;
                    } else {
                      _blendedChoice = PaletteChoice.algorithm;
                    }
                  });
                  _previewCurrentSelection();
                },
              ),
              const SizedBox(height: 10),
              // 手动自定义配色卡片
              if (isMeshTab
                  ? (_customMeshColors != null && _customMeshColors!.length >= 4)
                  : _customBlendedColors != null)
                _SchemeOptionCard(
                  title: l10n.paletteCustomSchemeTitle,
                  description: l10n.paletteCustomSchemeDesc,
                  selected: currentChoice == PaletteChoice.custom,
                  trailing: TextButton.icon(
                    onPressed: _isApplying
                        ? null
                        : () => _openCustomEditor(_activeMode),
                    icon: const Icon(Icons.colorize_rounded, size: 16),
                    label: Text(l10n.paletteCustomEditAction),
                  ),
                  preview: isMeshTab
                      ? _SchemePreviewBar(
                          label: l10n.aiPaletteMeshLabel,
                          colors: _customMeshColors!,
                        )
                      : _BlendedPreviewRow(
                          rightEdgeColor: widget.edgeSample?.rightEdgeColor,
                          bottomEdgeColor: widget.edgeSample?.bottomEdgeColor,
                          blended: _customBlendedColors!,
                        ),
                  onTap: () {
                    setState(() {
                      if (isMeshTab) {
                        _meshChoice = PaletteChoice.custom;
                      } else {
                        _blendedChoice = PaletteChoice.custom;
                      }
                    });
                    _previewCurrentSelection();
                  },
                )
              else
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.25,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.paletteCustomNotConfigured,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        onPressed: _isApplying
                            ? null
                            : () => _openCustomEditor(_activeMode),
                        icon: const Icon(Icons.colorize_rounded, size: 16),
                        label: Text(l10n.paletteCustomPickAction),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              // AI 配色卡片（按暗调 / 亮调分组展示全部已保存方案及首选/备选标记）
              if (hasAiForTab)
                ..._buildGroupedAiSchemeCards(
                  context: context,
                  l10n: l10n,
                  theme: theme,
                  colorScheme: colorScheme,
                  isMeshTab: isMeshTab,
                  currentChoice: currentChoice,
                  currentAiIndex: currentAiIndex,
                )
              else
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.25,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.aiPaletteNotGeneratedForMode,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (AppFeatures.enableAi) ...[
                        const SizedBox(width: 8),
                        FilledButton.tonal(
                          onPressed: _isApplying
                              ? null
                              : () => Navigator.of(context).pop(true),
                          child: Text(l10n.aiPaletteGenerateNow),
                        ),
                      ],
                    ],
                  ),
                ),
              if (_canApplyToSameAlbum) ...[
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    setState(() {
                      _applyToSameAlbum = !_applyToSameAlbum;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: Checkbox(
                            value: _applyToSameAlbum,
                            onChanged: (value) {
                              setState(() {
                                _applyToSameAlbum = value ?? false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.aiPaletteApplyToSameAlbum,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        if (AppFeatures.enableAi)
          TextButton.icon(
            onPressed: _isApplying
                ? null
                : () => Navigator.of(context).pop(true),
            icon: Icon(
              AppIcons.pick(AppIcons.palette, Icons.palette_outlined),
              size: 16,
            ),
            label: Text(l10n.aiPaletteRegenerate),
          )
        else
          const SizedBox.shrink(),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: _isApplying
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: _isApplying ? null : _applyChoices,
              child: _isApplying
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.aiPaletteApply),
            ),
          ],
        ),
      ],
    );
  }
  List<Widget> _buildGroupedAiSchemeCards({
    required BuildContext context,
    required AppLocalizations l10n,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required bool isMeshTab,
    required PaletteChoice currentChoice,
    required int currentAiIndex,
  }) {
    final count = isMeshTab
        ? widget.profile.aiMeshSchemes.length
        : widget.profile.aiBlendedSchemes.length;
    PaletteTone? toneAt(int i) => isMeshTab
        ? widget.profile.aiMeshSchemes[i].tone
        : widget.profile.aiBlendedSchemes[i].tone;

    Widget buildCard(int i) {
      if (isMeshTab) {
        final scheme = widget.profile.aiMeshSchemes[i];
        final title = scheme.name.isNotEmpty
            ? scheme.name
            : '${l10n.aiPaletteAiSchemeTitle} ${i + 1}';
        final showBadge = scheme.tone != null || scheme.isPrimary;
        return _SchemeOptionCard(
          title: title,
          description: scheme.description.isNotEmpty
              ? scheme.description
              : l10n.aiPalettePreviewHint,
          badgeLabel: showBadge
              ? (scheme.isPrimary
                    ? l10n.aiPalettePrimaryBadge
                    : l10n.aiPaletteAlternativeBadge)
              : null,
          isPrimaryBadge: scheme.isPrimary,
          selected: currentChoice == PaletteChoice.ai && currentAiIndex == i,
          preview: _SchemePreviewBar(
            label: l10n.aiPaletteMeshLabel,
            colors: scheme.colors,
          ),
          onTap: () {
            setState(() {
              _meshChoice = PaletteChoice.ai;
              _meshAiIndex = i;
            });
            _previewCurrentSelection();
          },
        );
      }
      final scheme = widget.profile.aiBlendedSchemes[i];
      final title = scheme.name.isNotEmpty
          ? scheme.name
          : '${l10n.aiPaletteAiSchemeTitle} ${i + 1}';
      final showBadge = scheme.tone != null || scheme.isPrimary;
      return _SchemeOptionCard(
        title: title,
        description: scheme.description.isNotEmpty
            ? scheme.description
            : l10n.aiPalettePreviewHint,
        badgeLabel: showBadge
            ? (scheme.isPrimary
                  ? l10n.aiPalettePrimaryBadge
                  : l10n.aiPaletteAlternativeBadge)
            : null,
        isPrimaryBadge: scheme.isPrimary,
        selected: currentChoice == PaletteChoice.ai && currentAiIndex == i,
        preview: _BlendedPreviewRow(
          rightEdgeColor: widget.edgeSample?.rightEdgeColor,
          bottomEdgeColor: widget.edgeSample?.bottomEdgeColor,
          blended: scheme.colors,
        ),
        onTap: () {
          setState(() {
            _blendedChoice = PaletteChoice.ai;
            _blendedAiIndex = i;
          });
          _previewCurrentSelection();
        },
      );
    }

    final hasAnyTone = List<int>.generate(count, (i) => i).any(
      (i) => toneAt(i) != null,
    );
    if (!hasAnyTone) {
      return [
        for (var i = 0; i < count; i++) ...[
          buildCard(i),
          if (i != count - 1) const SizedBox(height: 10),
        ],
      ];
    }

    final darkIndices = <int>[
      for (var i = 0; i < count; i++)
        if (toneAt(i) == PaletteTone.dark) i,
    ];
    final brightIndices = <int>[
      for (var i = 0; i < count; i++)
        if (toneAt(i) == PaletteTone.bright) i,
    ];
    final untonedIndices = <int>[
      for (var i = 0; i < count; i++)
        if (toneAt(i) == null) i,
    ];

    Widget sectionHeader(String label) => Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 6, left: 2),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    final widgets = <Widget>[];
    void appendGroup(String? header, List<int> indices) {
      if (indices.isEmpty) return;
      if (header != null) {
        widgets.add(sectionHeader(header));
      }
      for (var idx = 0; idx < indices.length; idx++) {
        widgets.add(buildCard(indices[idx]));
        if (idx != indices.length - 1) {
          widgets.add(const SizedBox(height: 8));
        }
      }
    }

    appendGroup(l10n.aiPaletteToneDarkGroup, darkIndices);
    if (darkIndices.isNotEmpty && brightIndices.isNotEmpty) {
      widgets.add(const SizedBox(height: 6));
    }
    appendGroup(l10n.aiPaletteToneBrightGroup, brightIndices);
    if (untonedIndices.isNotEmpty) {
      if (widgets.isNotEmpty) widgets.add(const SizedBox(height: 8));
      appendGroup(null, untonedIndices);
    }
    return widgets;
  }
}

class _SchemeOptionCard extends StatelessWidget {
  const _SchemeOptionCard({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
    this.badgeLabel,
    this.isPrimaryBadge = false,
    this.trailing,
    this.preview,
  });

  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;
  final String? badgeLabel;
  final bool isPrimaryBadge;
  final Widget? trailing;
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: selected
          ? colorScheme.primaryContainer.withValues(alpha: 0.32)
          : colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant.withValues(alpha: 0.5),
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 18,
                    color: selected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (badgeLabel != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isPrimaryBadge
                                  ? colorScheme.primaryContainer.withValues(
                                      alpha: 0.9,
                                    )
                                  : colorScheme.surfaceContainerHighest
                                        .withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badgeLabel!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isPrimaryBadge
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: isPrimaryBadge
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 6),
                    trailing!,
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 26),
                child: Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (preview != null) ...[
                const SizedBox(height: 10),
                preview!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BlendedPreviewRow extends StatelessWidget {
  const _BlendedPreviewRow({
    required this.rightEdgeColor,
    required this.bottomEdgeColor,
    required this.blended,
  });

  final Color? rightEdgeColor;
  final Color? bottomEdgeColor;
  final BlendedPaletteColors blended;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: _SchemePreviewBar(
            label: l10n.aiPaletteBlendedLandscapeLabel,
            colors: [
              ?rightEdgeColor,
              BlendedArtworkPalette.clampLuminanceMax(
                blended.landscapeNear,
                BlendedArtworkPalette.aiCustomMaxLuminance,
              ),
              BlendedArtworkPalette.clampLuminanceMax(
                blended.landscapeFar,
                BlendedArtworkPalette.aiCustomMaxLuminance,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SchemePreviewBar(
            label: l10n.aiPaletteBlendedPortraitLabel,
            colors: [
              ?bottomEdgeColor,
              BlendedArtworkPalette.clampLuminanceMax(
                blended.portraitNear,
                BlendedArtworkPalette.aiCustomMaxLuminance,
              ),
              BlendedArtworkPalette.clampLuminanceMax(
                blended.portraitFar,
                BlendedArtworkPalette.aiCustomMaxLuminance,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SchemePreviewBar extends StatelessWidget {
  const _SchemePreviewBar({
    required this.label,
    required this.colors,
  });

  final String label;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        Container(
          height: 18,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: LinearGradient(
              colors: colors.length >= 2
                  ? colors
                  : [colors.first, colors.first],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.14),
              width: 0.6,
            ),
          ),
        ),
      ],
    );
  }
}
