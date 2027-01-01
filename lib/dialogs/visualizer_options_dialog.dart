import 'dart:io';
import 'dart:math' as math;
import 'package:audio_core/audio_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import '../utils/file_selector_helper.dart';
import 'package:vynody/utils/app_surface_palette.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../l10n/app_localizations.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/pro/pro_models.dart';
import 'package:vynody/widgets/pro/pro_badge.dart';
import '../widgets/app_bottom_sheet.dart';

import 'playback_button_layout_dialog.dart';
import 'progress_bar_style_dialog.dart';
import '../pages/settings/widgets/settings_dropdown_tile.dart';

import 'package:vynody/utils/app_icons.dart';
class VisualizerOptionsDialog extends ConsumerWidget {
  const VisualizerOptionsDialog({
    super.key,
    required this.audio,
    required this.settings,
  });

  final AudioService audio;
  final SettingsService settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DefaultTabController(
      length: 3,
      child: StatefulBuilder(
        builder: (context, setDialogState) {
          final l10n = AppLocalizations.of(context)!;

          return AppAdaptiveSheet(
            title: l10n.visualizerSettings,
            sheetMaxWidth: 800,
            dialogMaxWidth: 760,
            landscapeMaxWidth: 1040,
            dialogHeight: 740,
            expandHeight: true,
            headerBottom: TabBar(
              tabs: [
                Tab(text: l10n.appearance),
                Tab(text: l10n.algorithm),
                Tab(text: l10n.buttonLayoutSettings),
              ],
              labelColor: theme.colorScheme.primary,
              unselectedLabelColor: isDark
                  ? Colors.white70
                  : theme.colorScheme.onSurfaceVariant,
              indicatorColor: theme.colorScheme.primary,
              dividerColor: isDark ? Colors.white10 : Colors.black12,
            ),
            child: TabBarView(
              children: [
                _buildAppearanceTab(context, ref, settings, setDialogState),
                _buildAlgorithmTab(context, ref, setDialogState),
                PlaybackButtonLayoutView(
                  settings: settings,
                  onChanged: () => setDialogState(() {}),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAlgorithmTab(
    BuildContext context,
    WidgetRef ref,
    StateSetter setDialogState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final isAuto = settings.isAutoMode;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.only(top: 8, bottom: math.max(16.0, bottomInset + 12.0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionCard(
            context: context,
            padding: EdgeInsets.zero,
            child: SwitchListTile.adaptive(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                l10n.autoMode,
                style: TextStyle(
                  color: isDark ? Colors.white : theme.colorScheme.onSurface,
                  fontSize: 14,
                ),
              ),
              value: isAuto,
              activeThumbColor: theme.colorScheme.primary,
              activeTrackColor: theme.colorScheme.primary.withValues(alpha: 0.5),
              onChanged: (val) {
                settings.isAutoMode = val;
                if (val) {
                  final Orientation orientation = MediaQuery.of(
                    context,
                  ).orientation;
                  audio.applyVisualizerSettings(orientation: orientation);
                } else {
                  audio.visualizerOptions.loadOptions();
                }
                setDialogState(() {});
              },
            ),
          ),
          const SizedBox(height: 16),
          if (isAuto) ...[
            _buildAutoModeControls(context, setDialogState),
          ] else ...[
            _buildSectionHeader(
              context,
              l10n.spectrumAdvancedOptions,
              resetLabel: l10n.resetAlgorithm,
              onReset: () {
                audio.resetVisualizerOptions(
                  orientation: MediaQuery.of(context).orientation,
                );
                setDialogState(() {});
              },
            ),
            const SizedBox(height: 12),
            _buildSpectrumAdvancedControls(context, ref, setDialogState),
          ],
          const SizedBox(height: 16),
          _buildSpectrumAppearanceControls(context, setDialogState),
        ],
      ),
    );
  }

  Widget _buildAutoModeControls(
    BuildContext context,
    StateSetter setDialogState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    return _buildSectionCard(
      context: context,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: isPortrait ? 0 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.spectrumQuantity,
              style: TextStyle(
                color: isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            _buildSegmentedControl<String>(
              context,
              value: settings.autoSpectrumQuantity,
              items: {
                'low': l10n.quantityLow,
                'medium': l10n.quantityMedium,
                'high': l10n.quantityHigh,
              },
              onChanged: (val) {
                settings.autoSpectrumQuantity = val;
                audio.applyVisualizerSettings(
                  orientation: MediaQuery.of(context).orientation,
                );
                setDialogState(() {});
              },
            ),
            const SizedBox(height: 24),
            Text(
              l10n.speed,
              style: TextStyle(
                color: isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            _buildSegmentedControl<String>(
              context,
              value: settings.autoSpeed,
              items: {
                'slow': l10n.speedSlow,
                'medium': l10n.speedMedium,
                'fast': l10n.speedFast,
              },
              onChanged: (val) {
                settings.autoSpeed = val;
                audio.applyVisualizerSettings(
                  orientation: MediaQuery.of(context).orientation,
                );
                setDialogState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpectrumAdvancedControls(
    BuildContext context,
    WidgetRef ref,
    StateSetter setDialogState,
  ) {
    final options = ref.watch(audioCurrentVisualizerOptionsProvider);

    return _buildSectionCard(
      context: context,
      child: Wrap(
        spacing: 20,
        runSpacing: 10,
        children: [
          _buildOptionSlider(
            context,
            label: AppLocalizations.of(context)!.smoothing,
            value: options.smoothingCoefficient,
            min: 0.0,
            max: 1.0,
            onChanged: (val) {
              audio.updateVisualOptions(
                options.copyWith(smoothingCoefficient: val),
              );
              setDialogState(() {});
            },
            onChangeEnd: () => audio.saveVisualizerOptions(),
          ),
          _buildOptionSlider(
            context,
            label: AppLocalizations.of(context)!.gravity,
            value: options.gravityCoefficient,
            min: 0.1,
            max: 5.0,
            onChanged: (val) {
              audio.updateVisualOptions(
                options.copyWith(gravityCoefficient: val),
              );
              setDialogState(() {});
            },
            onChangeEnd: () => audio.saveVisualizerOptions(),
          ),
          if (settings.visualizerStyle == VisualizerStyle.floatingBars)
            _buildOptionSlider(
              context,
              label: AppLocalizations.of(context)!.visualizerCapDropSpeed,
              value: settings.visualizerCapDropSpeed,
              min: 0.05,
              max: 1.0,
              onChanged: (val) {
                settings.visualizerCapDropSpeed = val;
                setDialogState(() {});
              },
            ),
          _buildOptionSlider(
            context,
            label: AppLocalizations.of(context)!.logScale,
            value: options.logarithmicScale,
            min: 1.0,
            max: 5.0,
            onChanged: (val) {
              audio.updateVisualOptions(
                options.copyWith(logarithmicScale: val),
              );
              setDialogState(() {});
            },
            onChangeEnd: () => audio.saveVisualizerOptions(),
          ),
          _buildOptionSlider(
            context,
            label: AppLocalizations.of(context)!.contrast,
            value: options.groupContrastExponent,
            min: 0.1,
            max: 3.0,
            onChanged: (val) {
              audio.updateVisualOptions(
                options.copyWith(groupContrastExponent: val),
              );
              setDialogState(() {});
            },
            onChangeEnd: () => audio.saveVisualizerOptions(),
          ),
          _buildOptionSlider(
            context,
            label: AppLocalizations.of(context)!.normalization,
            value: options.normalizationFloorDb,
            min: -100.0,
            max: 0.0,
            onChanged: (val) {
              audio.updateVisualOptions(
                options.copyWith(normalizationFloorDb: val),
              );
              setDialogState(() {});
            },
            onChangeEnd: () => audio.saveVisualizerOptions(),
          ),
          _buildOptionSlider(
            context,
            label: AppLocalizations.of(context)!.multiplier,
            value: options.overallMultiplier,
            min: 0.5,
            max: 5.0,
            onChanged: (val) {
              audio.updateVisualOptions(
                options.copyWith(overallMultiplier: val),
              );
              setDialogState(() {});
            },
            onChangeEnd: () => audio.saveVisualizerOptions(),
          ),
          _buildOptionSlider(
            context,
            label: AppLocalizations.of(context)!.skipHighFrequency,
            value: options.skipHighFrequencyGroups.toDouble(),
            min: 0,
            max: 50,
            onChanged: (val) {
              audio.updateVisualOptions(
                options.copyWith(skipHighFrequencyGroups: val.toInt()),
              );
              setDialogState(() {});
            },
            onChangeEnd: () => audio.saveVisualizerOptions(),
          ),
          if (settings.visualizerStyle == VisualizerStyle.radial) ...[
            _buildOptionSlider(
              context,
              label: AppLocalizations.of(context)!.spectrumQuantity,
              value: (MediaQuery.of(context).orientation == Orientation.landscape
                      ? settings.landscapeFrequencyGroups
                      : settings.portraitFrequencyGroups)
                  .toDouble(),
              min: 8,
              max: 512,
              onChanged: (val) {
                final count = val.toInt();
                settings.landscapeFrequencyGroups = count;
                settings.portraitFrequencyGroups = count;
                audio.updateVisualOptions(
                  options.copyWith(frequencyGroups: count),
                );
                setDialogState(() {});
              },
              onChangeEnd: () => audio.saveVisualizerOptions(),
            ),
          ] else ...[
            _buildOptionSlider(
              context,
              label: AppLocalizations.of(context)!.landscapeFrequencyGroups,
              value: settings.landscapeFrequencyGroups.toDouble(),
              min: 8,
              max: 512,
              onChanged: (val) {
                settings.landscapeFrequencyGroups = val.toInt();
                if (MediaQuery.of(context).orientation == Orientation.landscape) {
                  audio.updateVisualOptions(
                    options.copyWith(frequencyGroups: val.toInt()),
                  );
                }
                setDialogState(() {});
              },
              onChangeEnd: () => audio.saveVisualizerOptions(),
            ),
            _buildOptionSlider(
              context,
              label: AppLocalizations.of(context)!.portraitFrequencyGroups,
              value: settings.portraitFrequencyGroups.toDouble(),
              min: 8,
              max: 512,
              onChanged: (val) {
                settings.portraitFrequencyGroups = val.toInt();
                if (MediaQuery.of(context).orientation == Orientation.portrait) {
                  audio.updateVisualOptions(
                    options.copyWith(frequencyGroups: val.toInt()),
                  );
                }
                setDialogState(() {});
              },
              onChangeEnd: () => audio.saveVisualizerOptions(),
            ),
            _buildOptionSlider(
              context,
              label: AppLocalizations.of(context)!.landscapeGap,
              value: settings.landscapeGap,
              min: 0.0,
              max: 10.0,
              onChanged: (val) {
                settings.landscapeGap = val;
                setDialogState(() {});
              },
            ),
            _buildOptionSlider(
              context,
              label: AppLocalizations.of(context)!.portraitGap,
              value: settings.portraitGap,
              min: 0.0,
              max: 10.0,
              onChanged: (val) {
                settings.portraitGap = val;
                setDialogState(() {});
              },
            ),
          ],
          _buildAggregationModeDropdown(context, options, setDialogState),
        ],
      ),
    );
  }

  Widget _buildSegmentedControl<T>(
    BuildContext context, {
    required T value,
    required Map<T, String> items,
    required ValueChanged<T> onChanged,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SegmentedButton<T>(
      segments: items.entries.map((e) {
        return ButtonSegment<T>(
          value: e.key,
          label: Text(e.value, style: const TextStyle(fontSize: 13)),
        );
      }).toList(),
      selected: {value},
      onSelectionChanged: (Set<T> selection) {
        onChanged(selection.first);
      },
      style: SegmentedButton.styleFrom(
        backgroundColor: theme.colorScheme.surfaceContainerHigh,
        selectedBackgroundColor: theme.colorScheme.primary,
        selectedForegroundColor: theme.colorScheme.onPrimary,
        foregroundColor: isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant,
        side: BorderSide(
          color: isDark ? Colors.white12 : theme.colorScheme.outlineVariant,
        ),
      ),
    );
  }

  Widget _buildAggregationModeDropdown(
    BuildContext context,
    VisualizerOptimizationOptions options,
    StateSetter setDialogState,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isPortrait ? 0 : 12),
      child: SizedBox(
        width: 270,
        child: SettingsDropdownTile<FftAggregationMode>(
          contentPadding: EdgeInsets.zero,
          title: l10n.aggregationMode,
          titleStyle: TextStyle(
            color: isDark ? Colors.white : theme.colorScheme.onSurface,
            fontSize: 13,
          ),
          value: options.aggregationMode,
          options: FftAggregationMode.values.map((mode) {
            return SettingsDropdownOption<FftAggregationMode>(
              value: mode,
              label: _aggregationModeLabel(context, mode),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              audio.updateVisualOptions(
                options.copyWith(aggregationMode: val),
              );
              audio.saveVisualizerOptions();
              setDialogState(() {});
            }
          },
        ),
      ),
    );
  }

  Widget _buildAppearanceTab(
    BuildContext context,
    WidgetRef ref,
    SettingsService settings,
    StateSetter setDialogState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    // 1 = 动态流变（mesh_gradient）；4 = 动态流变 v2（mesh_flow）。
    final isMeshGradientBackground = settings.playbackBackgroundType == 1;
    final isMeshFlowBackground = settings.playbackBackgroundType == 4;
    final isDynamicMeshBackground =
        isMeshGradientBackground || isMeshFlowBackground;
    final isSolidColorBackground = settings.playbackBackgroundType == 2;
    final isCustomImageBackground = settings.playbackBackgroundType == 3;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    final isProUnlocked = ref.watch(isProUnlockedProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.only(top: 8, bottom: math.max(16.0, bottomInset + 12.0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            context,
            l10n.playbackElementsGroup,
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            context: context,
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Column(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () async {
                        await showProgressBarStyleDialog(context, ref, settings);
                        setDialogState(() {});
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color:
                                    theme.colorScheme.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                AppIcons.pick(AppIcons.faders, Icons.linear_scale_rounded),
                                color: theme.colorScheme.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    l10n.progressBarStyle,
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white
                                          : theme.colorScheme.onSurface,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    getProgressBarStyleLabel(
                                      l10n,
                                      (isProUnlocked ||
                                              settings.progressBarStyle ==
                                                  ProgressBarStyle.standard)
                                          ? settings.progressBarStyle
                                          : ProgressBarStyle.standard,
                                    ),
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white70
                                          : theme.colorScheme.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              AppIcons.pick(AppIcons.chevronRight, Icons.chevron_right_rounded),
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: isDark ? 0.5 : 0.4),
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 16,
                    endIndent: 16,
                    color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
                  ),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        AppIcons.pick(AppIcons.info, Icons.info_outline_rounded),
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      l10n.showPlaybackAudioInfo,
                      style: TextStyle(
                        color: isDark ? Colors.white : theme.colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      l10n.showPlaybackAudioInfoDescription,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white70
                            : theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    value: settings.showPlaybackAudioInfo,
                    activeThumbColor: theme.colorScheme.primary,
                    activeTrackColor:
                        theme.colorScheme.primary.withValues(alpha: 0.5),
                    onChanged: (val) {
                      settings.showPlaybackAudioInfo = val;
                      setDialogState(() {});
                    },
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 16,
                    endIndent: 16,
                    color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
                  ),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        AppIcons.pick(AppIcons.ratedSongsActive, Icons.star_rounded),
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      l10n.showSongRating,
                      style: TextStyle(
                        color: isDark ? Colors.white : theme.colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      l10n.showSongRatingDescription,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white70
                            : theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    value: settings.showSongRating,
                    activeThumbColor: theme.colorScheme.primary,
                    activeTrackColor:
                        theme.colorScheme.primary.withValues(alpha: 0.5),
                    onChanged: (val) {
                      settings.showSongRating = val;
                      setDialogState(() {});
                    },
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 16,
                    endIndent: 16,
                    color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06),
                  ),
                  SettingsDropdownTile<PlaybackCoverDisplayMode>(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        AppIcons.pick(AppIcons.fullscreen, Icons.aspect_ratio_rounded),
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    title: l10n.playbackCoverDisplayMode,
                    titleStyle: TextStyle(
                      color: isDark ? Colors.white : theme.colorScheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    subtitle: l10n.playbackCoverDisplayModeDescription,
                    value: settings.playbackCoverDisplayMode,
                    options: [
                      SettingsDropdownOption(
                        value: PlaybackCoverDisplayMode.contain,
                        label: l10n.playbackCoverDisplayModeContain,
                      ),
                      SettingsDropdownOption(
                        value: PlaybackCoverDisplayMode.cover,
                        label: l10n.playbackCoverDisplayModeCover,
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        settings.playbackCoverDisplayMode = val;
                        setDialogState(() {});
                      }
                    },
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 16,
                    endIndent: 16,
                    color: isDark
                        ? Colors.white10
                        : Colors.black.withValues(alpha: 0.06),
                  ),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        AppIcons.pick(AppIcons.lyrics, Icons.lyrics_rounded),
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      l10n.defaultToLyricsModeOnPlaybackOpen,
                      style: TextStyle(
                        color: isDark ? Colors.white : theme.colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      l10n.defaultToLyricsModeOnPlaybackOpenDescription,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white70
                            : theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    value: settings.defaultToLyricsModeOnPlaybackOpen,
                    activeThumbColor: theme.colorScheme.primary,
                    activeTrackColor:
                        theme.colorScheme.primary.withValues(alpha: 0.5),
                    onChanged: (val) {
                      settings.defaultToLyricsModeOnPlaybackOpen = val;
                      setDialogState(() {});
                    },
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 16,
                    endIndent: 16,
                    color: isDark
                        ? Colors.white10
                        : Colors.black.withValues(alpha: 0.06),
                  ),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        AppIcons.pick(
                          AppIcons.eyeSlash,
                          Icons.visibility_off_rounded,
                        ),
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      l10n.immersiveTabBar,
                      style: TextStyle(
                        color: isDark ? Colors.white : theme.colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      l10n.immersiveTabBarDescription,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white70
                            : theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    value: settings.isImmersiveTabBarEnabled,
                    activeThumbColor: theme.colorScheme.primary,
                    activeTrackColor:
                        theme.colorScheme.primary.withValues(alpha: 0.5),
                    onChanged: (val) {
                      settings.isImmersiveTabBarEnabled = val;
                      setDialogState(() {});
                    },
                  ),
                  if (Platform.isAndroid || Platform.isIOS) ...[
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                      color: isDark
                          ? Colors.white10
                          : Colors.black.withValues(alpha: 0.06),
                    ),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.12,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          AppIcons.pick(AppIcons.dragHandle, Icons.drag_handle_rounded),
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        l10n.showPlaybackTopDragHandle,
                        style: TextStyle(
                          color: isDark
                              ? Colors.white
                              : theme.colorScheme.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        l10n.showPlaybackTopDragHandleDescription,
                        style: TextStyle(
                          color: isDark
                              ? Colors.white70
                              : theme.colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      value: settings.showPlaybackTopDragHandle,
                      activeThumbColor: theme.colorScheme.primary,
                      activeTrackColor: theme.colorScheme.primary.withValues(
                        alpha: 0.5,
                      ),
                      onChanged: (val) {
                        settings.showPlaybackTopDragHandle = val;
                        setDialogState(() {});
                      },
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                      color: isDark
                          ? Colors.white10
                          : Colors.black.withValues(alpha: 0.06),
                    ),
                    SettingsDropdownTile<PlaybackStatusBarMode>(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.12,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          AppIcons.pick(
                            AppIcons.fullscreen,
                            Icons.fullscreen_rounded,
                          ),
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      title: l10n.playbackStatusBarMode,
                      titleStyle: TextStyle(
                        color: isDark
                            ? Colors.white
                            : theme.colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      subtitle: l10n.playbackStatusBarModeDescription,
                      value: settings.playbackStatusBarMode,
                      options: [
                        SettingsDropdownOption(
                          value: PlaybackStatusBarMode.landscapeOnly,
                          label: l10n.playbackStatusBarLandscapeOnly,
                        ),
                        SettingsDropdownOption(
                          value: PlaybackStatusBarMode.alwaysHide,
                          label: l10n.playbackStatusBarAlwaysHide,
                        ),
                        SettingsDropdownOption(
                          value: PlaybackStatusBarMode.alwaysShow,
                          label: l10n.playbackStatusBarAlwaysShow,
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          settings.playbackStatusBarMode = val;
                          setDialogState(() {});
                        }
                      },
                    ),
                  ],
                  if (Platform.isAndroid) ...[
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                      color: isDark
                          ? Colors.white10
                          : Colors.black.withValues(alpha: 0.06),
                    ),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.12,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          AppIcons.pick(AppIcons.visualizer, Icons.blur_on_rounded),
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        l10n.lyricsBlurEffect,
                        style: TextStyle(
                          color: isDark
                              ? Colors.white
                              : theme.colorScheme.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        l10n.lyricsBlurEffectDescription,
                        style: TextStyle(
                          color: isDark
                              ? Colors.white70
                              : theme.colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      value: settings.isLyricsBlurEffectEnabled,
                      activeThumbColor: theme.colorScheme.primary,
                      activeTrackColor: theme.colorScheme.primary.withValues(
                        alpha: 0.5,
                      ),
                      onChanged: (val) {
                        settings.isLyricsBlurEffectEnabled = val;
                        setDialogState(() {});
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildSectionHeader(
            context,
            l10n.playbackBackground,
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            context: context,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBackgroundTypeDropdown(context, ref, settings, setDialogState),
                if (settings.playbackBackgroundType == 0) ...[
                  const SizedBox(height: 20),
                  _buildOpacitySettings(context, settings, setDialogState),
                ],
                if (settings.playbackBackgroundType == 5) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          AppIcons.pick(AppIcons.info, Icons.info_outline_rounded),
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.blendedArtworkRequirementHint,
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white70
                                  : theme.colorScheme.onSurfaceVariant,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (isDynamicMeshBackground) ...[
                  const SizedBox(height: 16),
                  // 边缘风格只属于 v2（网格地形），v1 没有对应概念。
                  if (isMeshFlowBackground) ...[
                    _buildMeshEdgeStyleDropdown(
                      context,
                      settings,
                      setDialogState,
                    ),
                    const SizedBox(height: 16),
                  ],
                  _buildOptionSlider(
                    context,
                    label: l10n.speed,
                    value: isMeshGradientBackground
                        ? settings.playbackMeshGradientSpeed
                        : settings.playbackMeshBackgroundSpeed,
                    min: 0.02,
                    max: 2.0,
                    onChanged: (val) {
                      if (isMeshGradientBackground) {
                        settings.playbackMeshGradientSpeed = val;
                      } else {
                        settings.playbackMeshBackgroundSpeed = val;
                      }
                      setDialogState(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: isPortrait
                        ? EdgeInsets.zero
                        : const EdgeInsets.symmetric(horizontal: 12),
                    shape: isPortrait
                        ? null
                        : RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                    title: Text(
                      l10n.autoDarkLayer,
                      style: TextStyle(
                        color:
                            isDark ? Colors.white : theme.colorScheme.onSurface,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      l10n.autoDarkLayerDesc,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white54
                            : theme.colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                    value: settings.playbackMeshBackgroundAutoDarkLayer,
                    activeThumbColor: theme.colorScheme.primary,
                    activeTrackColor:
                        theme.colorScheme.primary.withValues(alpha: 0.5),
                    onChanged: (val) {
                      settings.playbackMeshBackgroundAutoDarkLayer = val;
                      setDialogState(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  Opacity(
                    opacity: settings.playbackMeshBackgroundAutoDarkLayer
                        ? 0.45
                        : 1.0,
                    child: IgnorePointer(
                      ignoring: settings.playbackMeshBackgroundAutoDarkLayer,
                      child: _buildOptionSlider(
                        context,
                        label: l10n.normalOpacity,
                        value: isMeshGradientBackground
                            ? settings.playbackMeshGradientNormalOpacity
                            : settings.playbackMeshBackgroundNormalOpacity,
                        min: 0.0,
                        max: 1.0,
                        onChanged: (val) {
                          if (isMeshGradientBackground) {
                            settings.playbackMeshGradientNormalOpacity = val;
                          } else {
                            settings.playbackMeshBackgroundNormalOpacity =
                                val;
                          }
                          setDialogState(() {});
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildOptionSlider(
                    context,
                    label: l10n.lyricsOpacity,
                    value: isMeshGradientBackground
                        ? settings.playbackMeshGradientLyricsOpacity
                        : settings.playbackMeshBackgroundLyricsOpacity,
                    min: 0.0,
                    max: 1.0,
                    onChanged: (val) {
                      if (isMeshGradientBackground) {
                        settings.playbackMeshGradientLyricsOpacity = val;
                      } else {
                        settings.playbackMeshBackgroundLyricsOpacity = val;
                      }
                      setDialogState(() {});
                    },
                  ),
                ],
                if (isSolidColorBackground)
                  _buildSolidColorControls(context, settings, setDialogState),
                if (isCustomImageBackground)
                  _buildCustomImageControls(context, ref, settings, setDialogState),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: isPortrait ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 12),
                  shape: isPortrait ? null : RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: Text(
                    l10n.playbackRadialGradient,
                    style: TextStyle(
                      color: isDark ? Colors.white : theme.colorScheme.onSurface,
                      fontSize: 13,
                    ),
                  ),
                  value: settings.playbackRadialGradientEnabled,
                  activeThumbColor: theme.colorScheme.primary,
                  activeTrackColor: theme.colorScheme.primary.withValues(alpha: 0.5),
                  onChanged: (val) {
                    settings.playbackRadialGradientEnabled = val;
                    setDialogState(() {});
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildSectionHeader(
            context,
            l10n.lyricsSectionTitle,
          ),
          const SizedBox(height: 12),
          _buildSectionCard(
            context: context,
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                l10n.expandPortraitLyricsControlsOnScroll,
                style: TextStyle(
                  color: isDark ? Colors.white : theme.colorScheme.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                l10n.expandPortraitLyricsControlsOnScrollDescription,
                style: TextStyle(
                  color: isDark
                      ? Colors.white70
                      : theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              value: settings.expandPortraitLyricsControlsOnScroll,
              activeThumbColor: theme.colorScheme.primary,
              activeTrackColor:
                  theme.colorScheme.primary.withValues(alpha: 0.5),
              onChanged: (val) {
                settings.expandPortraitLyricsControlsOnScroll = val;
                setDialogState(() {});
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpectrumAppearanceControls(
    BuildContext context,
    StateSetter setDialogState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          l10n.spectrumAppearanceGroup,
          resetLabel: l10n.resetAppearance,
          onReset: () {
            settings.resetVisualizerAppearance();
            final Orientation orientation = MediaQuery.of(
              context,
            ).orientation;
            audio.applyVisualizerSettings(orientation: orientation);
            setDialogState(() {});
          },
        ),
        const SizedBox(height: 12),
        _buildSectionCard(
          context: context,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildVisualStyleDropdown(context, settings, setDialogState),
              const SizedBox(height: 12),
              _buildOptionSlider(
                context,
                label: l10n.opacity,
                value: settings.visualizerOpacity,
                min: 0.0,
                max: 1.0,
                onChanged: (val) {
                  settings.visualizerOpacity = val;
                  setDialogState(() {});
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: isPortrait ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 12),
                shape: isPortrait ? null : RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                title: Text(
                  l10n.enableGradient,
                  style: TextStyle(
                    color: isDark ? Colors.white : theme.colorScheme.onSurface,
                    fontSize: 13,
                  ),
                ),
                value: settings.isVisualizerGradientEnabled,
                activeThumbColor: theme.colorScheme.primary,
                activeTrackColor: theme.colorScheme.primary.withValues(alpha: 0.5),
                onChanged: (val) {
                  settings.isVisualizerGradientEnabled = val;
                  setDialogState(() {});
                },
              ),
              const SizedBox(height: 4),
              if (settings.isVisualizerGradientEnabled) ...[
                _buildColorPickerRow(
                  context,
                  label: l10n.startColor,
                  color: settings.visualizerStartColor,
                  isDynamic: settings.isVisualizerDynamicStartColor,
                  onDynamicChanged: (val) {
                    settings.isVisualizerDynamicStartColor = val;
                    if (val) {
                      audio.updateDynamicColors();
                    }
                    setDialogState(() {});
                  },
                  onColorChanged: (c) {
                    settings.visualizerStartColor = c;
                    setDialogState(() {});
                  },
                ),
                const SizedBox(height: 16),
                _buildColorPickerRow(
                  context,
                  label: l10n.endColor,
                  color: settings.visualizerEndColor,
                  isDynamic: settings.isVisualizerDynamicEndColor,
                  onDynamicChanged: (val) {
                    settings.isVisualizerDynamicEndColor = val;
                    if (val) {
                      audio.updateDynamicColors();
                    }
                    setDialogState(() {});
                  },
                  onColorChanged: (c) {
                    settings.visualizerEndColor = c;
                    setDialogState(() {});
                  },
                ),
                const SizedBox(height: 16),
                _buildOptionSlider(
                  context,
                  label: l10n.gradientRangeStop1,
                  value: settings.visualizerGradientStop1,
                  min: 0.0,
                  max: 1.0,
                  onChanged: (val) {
                    settings.visualizerGradientStop1 = val;
                    setDialogState(() {});
                  },
                ),
                const SizedBox(height: 16),
                _buildOptionSlider(
                  context,
                  label: l10n.gradientRangeStop2,
                  value: settings.visualizerGradientStop2,
                  min: 0.0,
                  max: 1.0,
                  onChanged: (val) {
                    settings.visualizerGradientStop2 = val;
                    setDialogState(() {});
                  },
                ),
              ] else ...[
                _buildColorPickerRow(
                  context,
                  label: l10n.color,
                  color: settings.visualizerColor,
                  isDynamic: settings.isVisualizerDynamicColor,
                  onDynamicChanged: (val) {
                    settings.isVisualizerDynamicColor = val;
                    if (val) {
                      audio.updateDynamicColors();
                    }
                    setDialogState(() {});
                  },
                  onColorChanged: (c) {
                    settings.visualizerColor = c;
                    setDialogState(() {});
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOptionSlider(
    BuildContext context, {
    required String label,
    required double value,
    required double min,
    required double max,
    int? divisions,
    required ValueChanged<double> onChanged,
    VoidCallback? onChangeEnd,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isPortrait ? 0 : 12),
      child: SizedBox(
        width: 270,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Text(
                '$label: ${value.toStringAsFixed(2)}',
                style: TextStyle(
                  color: isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
            ),
            SliderTheme(
              data: SliderThemeData(
                activeTrackColor: theme.colorScheme.primary,
                inactiveTrackColor: isDark ? Colors.white12 : theme.colorScheme.primary.withValues(alpha: 0.12),
                thumbColor: theme.colorScheme.primary,
              ),
              child: Slider(
                value: value,
                min: min,
                max: max,
                divisions: divisions,
                onChanged: onChanged,
                onChangeEnd: (val) => onChangeEnd?.call(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpacitySettings(
    BuildContext context,
    SettingsService settings,
    StateSetter setDialogState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildOptionSlider(
          context,
          label: l10n.normalOpacity,
          value: settings.playbackBackgroundNormalOpacity,
          min: 0.0,
          max: 1.0,
          onChanged: (val) {
            settings.playbackBackgroundNormalOpacity = val;
            setDialogState(() {});
          },
        ),
        const SizedBox(height: 12),
        _buildOptionSlider(
          context,
          label: l10n.lyricsOpacity,
          value: settings.playbackBackgroundLyricsOpacity,
          min: 0.0,
          max: 1.0,
          onChanged: (val) {
            settings.playbackBackgroundLyricsOpacity = val;
            setDialogState(() {});
          },
        ),
        const SizedBox(height: 12),
        _BlurredArtworkSigmaSlider(
          value: settings.playbackBlurredArtworkBlurSigma,
          onChangeEnd: (val) {
            settings.playbackBlurredArtworkBlurSigma = val;
            setDialogState(() {});
          },
        ),
        const SizedBox(height: 12),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isPortrait ? 0 : 12),
          child: TextButton.icon(
            onPressed: () {
              settings.playbackBackgroundNormalOpacity =
                  SettingsService.defaultPlaybackBackgroundNormalOpacity;
              settings.playbackBackgroundLyricsOpacity =
                  SettingsService.defaultPlaybackBackgroundLyricsOpacity;
              settings.playbackBlurredArtworkBlurSigma =
                  SettingsService.defaultPlaybackBlurredArtworkBlurSigma;
              settings.playbackCustomImageBlurSigma =
                  SettingsService.defaultPlaybackCustomImageBlurSigma;
              setDialogState(() {});
            },
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: Icon(AppIcons.pick(AppIcons.refresh, Icons.refresh_rounded), size: 16),
            label: Text(
              l10n.reset,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildColorPickerRow(
    BuildContext context, {
    required String label,
    required Color color,
    required ValueChanged<Color> onColorChanged,
    bool isDynamic = false,
    ValueChanged<bool>? onDynamicChanged,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isPortrait ? 0 : 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isDark ? Colors.white : theme.colorScheme.onSurface,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 16),
              if (!isDynamic)
                InkWell(
                  onTap: () => _pickColor(context, color, onColorChanged),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      border: Border.all(
                        color: isDark ? Colors.white70 : theme.colorScheme.outlineVariant,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ],
          ),
          if (onDynamicChanged != null)
            Row(
              children: [
                Text(
                  AppLocalizations.of(context)!.followCoverColor,
                  style: TextStyle(
                    color: isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                Switch(
                  value: isDynamic,
                  activeThumbColor: theme.colorScheme.primary,
                  activeTrackColor: theme.colorScheme.primary.withValues(alpha: 0.5),
                  onChanged: onDynamicChanged,
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _pickColor(
    BuildContext context,
    Color initialColor,
    ValueChanged<Color> onColorChanged,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    Color selectedColor = initialColor;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppSurfacePalette.elevatedSurface(theme.colorScheme),
          title: Text(
            AppLocalizations.of(context)!.selectColor,
            style: TextStyle(color: isDark ? Colors.white : theme.colorScheme.onSurface),
          ),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: initialColor,
              onColorChanged: (c) => selectedColor = c,
              pickerAreaHeightPercent: 0.8,
              enableAlpha: false,
              displayThumbColor: true,
              paletteType: PaletteType.hsv,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                AppLocalizations.of(context)!.cancel,
                style: TextStyle(
                  color: isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                onColorChanged(selectedColor);
                Navigator.pop(context);
              },
              child: Text(
                AppLocalizations.of(context)!.confirm,
                style: TextStyle(color: theme.colorScheme.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBackgroundTypeDropdown(
    BuildContext context,
    WidgetRef ref,
    SettingsService settings,
    StateSetter setDialogState,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    final l10n = AppLocalizations.of(context)!;
    final isProUnlocked = ref.watch(isProUnlockedProvider);

    return SettingsDropdownTile<int>(
      contentPadding: EdgeInsets.symmetric(
        horizontal: isPortrait ? 0 : 12,
        vertical: 4,
      ),
      title: l10n.playbackBackground,
      titleStyle: TextStyle(
        color: isDark ? Colors.white : theme.colorScheme.onSurface,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      value: settings.playbackBackgroundType,
      options: [
        SettingsDropdownOption(
          value: 0,
          label: l10n.blurredArtwork,
        ),
        SettingsDropdownOption(
          value: 1,
          label: l10n.dynamicMesh,
          trailing: !isProUnlocked ? const ProBadge(size: 9.5) : null,
        ),
        SettingsDropdownOption(
          value: 4,
          label: l10n.dynamicMeshV2,
          trailing: !isProUnlocked ? const ProBadge(size: 9.5) : null,
        ),
        SettingsDropdownOption(
          value: 5,
          label: l10n.blendedArtwork,
          trailing: !isProUnlocked ? const ProBadge(size: 9.5) : null,
        ),
        SettingsDropdownOption(
          value: 2,
          label: l10n.solidColor,
        ),
        SettingsDropdownOption(
          value: 3,
          label: l10n.customImage,
          trailing: !isProUnlocked ? const ProBadge(size: 9.5) : null,
        ),
      ],
      onChanged: (val) async {
        if (val != null) {
          if (val == 1 || val == 4) {
            final allowed = await checkProGate(
              context,
              ref,
              feature: ProFeature.dynamicMeshBackground,
            );
            if (!allowed) {
              setDialogState(() {});
              return;
            }
          } else if (val == 5) {
            final allowed = await checkProGate(
              context,
              ref,
              feature: ProFeature.blendedArtworkBackground,
            );
            if (!allowed) {
              setDialogState(() {});
              return;
            }
          } else if (val == 3) {
            final allowed = await checkProGate(
              context,
              ref,
              feature: ProFeature.customImageBackground,
            );
            if (!allowed) {
              setDialogState(() {});
              return;
            }
          }
          settings.playbackBackgroundType = val;
          setDialogState(() {});
        }
      },
    );
  }

  Widget _buildMeshEdgeStyleDropdown(
    BuildContext context,
    SettingsService settings,
    StateSetter setDialogState,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    final l10n = AppLocalizations.of(context)!;

    return SettingsDropdownTile<int>(
      contentPadding: EdgeInsets.symmetric(
        horizontal: isPortrait ? 0 : 12,
        vertical: 4,
      ),
      title: l10n.meshFlowEdgeStyle,
      titleStyle: TextStyle(
        color: isDark ? Colors.white : theme.colorScheme.onSurface,
        fontSize: 13,
      ),
      value: settings.playbackMeshBackgroundEdgeStyle,
      options: [
        SettingsDropdownOption(
          value: 0,
          label: l10n.meshFlowEdgeStyleRandom,
        ),
        SettingsDropdownOption(
          value: 1,
          label: l10n.meshFlowEdgeStyleSoft,
        ),
        SettingsDropdownOption(
          value: 2,
          label: l10n.meshFlowEdgeStyleSharp,
        ),
      ],
      onChanged: (val) {
        if (val != null) {
          settings.playbackMeshBackgroundEdgeStyle = val;
          setDialogState(() {});
        }
      },
    );
  }

  Widget _buildSolidColorControls(
    BuildContext context,
    SettingsService settings,
    StateSetter setDialogState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    final presetColors = isDark
        ? [
            0xFF121212, // Classic Dark
            0xFF1A1F2C, // Midnight Blue
            0xFF2D1B4E, // Deep Purple
            0xFF0D2D20, // Dark Emerald
            0xFF3A1A22, // Velvet Burgundy
            0xFF202225, // Slate Gray
          ]
        : [
            0xFFF5F5F7, // Classic Light
            0xFFE8ECEF, // Soft Blue
            0xFFF0EBF4, // Soft Purple
            0xFFE2EBE5, // Soft Emerald
            0xFFF5EBF0, // Soft Burgundy
            0xFFECEFF1, // Soft Gray
          ];
    final activeColor = settings.playbackBackgroundColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isPortrait ? 0 : 12),
          child: Text(
            l10n.presetColors,
            style: TextStyle(
              color: isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isPortrait ? 0 : 12),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ...presetColors.map((colorValue) {
              final color = Color(colorValue);
              final isSelected = activeColor == colorValue;
              return GestureDetector(
                onTap: () {
                  settings.playbackBackgroundColor = colorValue;
                  setDialogState(() {});
                },
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : (isDark ? Colors.white24 : theme.colorScheme.outlineVariant),
                      width: isSelected ? 3 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: theme.colorScheme.primary.withValues(alpha: 0.4),
                              blurRadius: 8,
                              spreadRadius: 1,
                            )
                          ]
                        : null,
                  ),
                  child: isSelected
                      ? Icon(
                          AppIcons.pick(AppIcons.check, Icons.check),
                          color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                          size: 18,
                        )
                      : null,
                ),
              );
            }),
            GestureDetector(
              onTap: () {
                _pickColor(
                  context,
                  Color(settings.playbackBackgroundColor),
                  (c) {
                    settings.playbackBackgroundColor = c.toARGB32();
                    setDialogState(() {});
                  },
                );
              },
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: !presetColors.contains(activeColor)
                        ? theme.colorScheme.primary
                        : (isDark ? Colors.white24 : theme.colorScheme.outlineVariant),
                    width: !presetColors.contains(activeColor) ? 3 : 1,
                  ),
                ),
                child: Icon(
                  AppIcons.pick(AppIcons.palette, Icons.color_lens_outlined),
                  color: !presetColors.contains(activeColor)
                      ? theme.colorScheme.primary
                      : (isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
        const SizedBox(height: 20),
        _buildOpacitySettings(context, settings, setDialogState),
      ],
    );
  }

  Widget _buildCustomImageControls(
    BuildContext context,
    WidgetRef ref,
    SettingsService settings,
    StateSetter setDialogState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final path = settings.playbackBackgroundCustomImagePath;
    final hasImage = path.isNotEmpty && File(path).existsSync();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isPortrait ? 0 : 12),
          child: Text(
            l10n.customImage,
            style: TextStyle(
              color: isDark ? Colors.white70 : theme.colorScheme.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: isPortrait ? 0 : 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (hasImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(path),
                    width: 90,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 90,
                        height: 60,
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.black.withValues(alpha: 0.05),
                        child: Icon(
                          AppIcons.pick(AppIcons.imageBroken, Icons.broken_image_rounded),
                          color: isDark ? Colors.white38 : Colors.black38,
                          size: 24,
                        ),
                      );
                    },
                  ),
                ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _pickCustomImage(context, ref, settings, setDialogState),
                icon: Icon(AppIcons.pick(AppIcons.upload, Icons.upload_file_rounded), size: 18),
                label: Text(l10n.uploadImage),
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildOpacitySettings(context, settings, setDialogState),
      ],
    );
  }

  Future<void> _pickCustomImage(
    BuildContext context,
    WidgetRef ref,
    SettingsService settings,
    StateSetter setDialogState,
  ) async {
    final allowed = await checkProGate(
      context,
      ref,
      feature: ProFeature.customImageBackground,
    );
    if (!allowed) return;

    try {
      final originalPath = await FileSelectorHelper.pickFile(
        label: 'Images',
        extensions: const ['jpg', 'jpeg', 'png', 'webp', 'bmp'],
        fileType: FileType.image,
      );

      if (originalPath != null) {
        final appSupportDir = await getApplicationSupportDirectory();
        
        // Create custom_backgrounds directory under Application Support
        final targetDir = Directory(p.join(appSupportDir.path, 'custom_backgrounds'));
        if (!await targetDir.exists()) {
          await targetDir.create(recursive: true);
        }
        
        // Delete the previous custom background image if it was also in this directory
        final oldPath = settings.playbackBackgroundCustomImagePath;
        if (oldPath.isNotEmpty) {
          final oldFile = File(oldPath);
          if (p.isWithin(targetDir.path, oldPath) && await oldFile.exists()) {
            try {
              await oldFile.delete();
            } catch (e) {
              debugPrint('Error deleting old custom background image: $e');
            }
          }
        }
        
        // Copy selected file to our custom_backgrounds directory
        final extension = p.extension(originalPath);
        final newFileName = 'custom_bg_${DateTime.now().millisecondsSinceEpoch}$extension';
        final newPath = p.join(targetDir.path, newFileName);

        final bytes = await ScopedFileAccess.readBytes(originalPath);
        await File(newPath).writeAsBytes(bytes, flush: true);
        
        settings.playbackBackgroundCustomImagePath = newPath;
        setDialogState(() {});
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title, {
    String? resetLabel,
    VoidCallback? onReset,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: isDark ? Colors.white : theme.colorScheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (onReset != null)
          TextButton.icon(
            onPressed: onReset,
            style: TextButton.styleFrom(
              foregroundColor: Colors.redAccent,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              visualDensity: VisualDensity.compact,
            ),
            icon: Icon(AppIcons.pick(AppIcons.refresh, Icons.restart_alt_rounded), size: 18),
            label: Text(resetLabel ?? AppLocalizations.of(context)!.reset),
          ),
      ],
    );
  }

  String _visualizerStyleLabel(BuildContext context, VisualizerStyle style) {
    final l10n = AppLocalizations.of(context)!;
    return switch (style) {
      VisualizerStyle.bars => l10n.visualizerStyleBars,
      VisualizerStyle.smoothWave => l10n.visualizerStyleSmoothWave,
      VisualizerStyle.floatingBars => l10n.visualizerStyleFloatingBars,
      VisualizerStyle.radial => l10n.visualizerStyleRadial,
      VisualizerStyle.matrix => l10n.visualizerStyleMatrix,
      VisualizerStyle.mirroredWave => l10n.visualizerStyleMirroredWave,
    };
  }

  Widget _buildVisualStyleDropdown(
    BuildContext context,
    SettingsService settings,
    StateSetter setDialogState,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    final l10n = AppLocalizations.of(context)!;

    return SettingsDropdownTile<VisualizerStyle>(
      contentPadding: EdgeInsets.symmetric(
        horizontal: isPortrait ? 0 : 12,
        vertical: 4,
      ),
      title: l10n.visualizerStyle,
      titleStyle: TextStyle(
        color: isDark ? Colors.white : theme.colorScheme.onSurface,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      value: settings.visualizerStyle,
      options: VisualizerStyle.values.map((style) {
        return SettingsDropdownOption<VisualizerStyle>(
          value: style,
          label: _visualizerStyleLabel(context, style),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) {
          settings.visualizerStyle = val;
          final orientation = MediaQuery.of(context).orientation;
          if (settings.isAutoMode) {
            audio.applyVisualizerSettings(
              orientation: orientation,
            );
          } else {
            audio.visualizerOptions.loadOptions(
              style: val,
              orientation: orientation,
            );
          }
          setDialogState(() {});
        }
      },
    );
  }

  String _aggregationModeLabel(BuildContext context, FftAggregationMode mode) {
    final l10n = AppLocalizations.of(context)!;
    return switch (mode) {
      FftAggregationMode.peak => l10n.aggregationPeak,
      FftAggregationMode.mean => l10n.aggregationMean,
      FftAggregationMode.rms => l10n.aggregationRms,
    };
  }

  Widget _buildSectionCard({
    required BuildContext context,
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: child,
      ),
    );
  }
}

Future<void> showVisualizerOptionsDialog(
  BuildContext context,
  AudioService audio,
  SettingsService settings,
) {
  return showAppAdaptiveModal(
    context: context,
    useRootNavigator: true,
    builder: (context) =>
        VisualizerOptionsDialog(audio: audio, settings: settings),
  );
}

class _BlurredArtworkSigmaSlider extends StatefulWidget {
  final double value;
  final ValueChanged<double> onChangeEnd;

  const _BlurredArtworkSigmaSlider({
    required this.value,
    required this.onChangeEnd,
  });

  @override
  State<_BlurredArtworkSigmaSlider> createState() =>
      _BlurredArtworkSigmaSliderState();
}

class _BlurredArtworkSigmaSliderState
    extends State<_BlurredArtworkSigmaSlider> {
  late double _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
  }

  @override
  void didUpdateWidget(covariant _BlurredArtworkSigmaSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _currentValue = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isPortrait ? 0 : 12),
      child: SizedBox(
        width: 270,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Text(
                '${l10n.blurIntensity}: ${_currentValue.toStringAsFixed(0)}',
                style: TextStyle(
                  color: isDark
                      ? Colors.white70
                      : theme.colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
            ),
            SliderTheme(
              data: SliderThemeData(
                activeTrackColor: theme.colorScheme.primary,
                inactiveTrackColor: isDark
                    ? Colors.white12
                    : theme.colorScheme.primary.withValues(alpha: 0.12),
                thumbColor: theme.colorScheme.primary,
              ),
              child: Slider(
                value: _currentValue.clamp(5.0, 50.0),
                min: 5.0,
                max: 50.0,
                divisions: 45,
                onChanged: (val) {
                  setState(() {
                    _currentValue = val;
                  });
                },
                onChangeEnd: (val) {
                  widget.onChangeEnd(val);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
