import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vynody/dialogs/upgrade_to_pro_dialog.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/lyrics/lyrics_ai_service.dart';
import 'package:vynody/player/lyrics/lyrics_ai_shared.dart';
import 'package:vynody/player/lyrics/lyrics_preheat_controller.dart';
import 'package:vynody/player/lyrics/lyrics_riverpod.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/pro/pro_models.dart';
import 'package:vynody/widgets/app_bottom_sheet.dart';

Future<void> showLyricsPreheatDialog(
  BuildContext context, {
  required List<MusicFile> songs,
  String? collectionTitle,
}) async {
  final dedupedSongs = deduplicateSongsForPreheat(songs);
  if (dedupedSongs.isEmpty) {
    return;
  }

  await showAppAdaptiveModal<void>(
    context: context,
    useRootNavigator: true,
    builder: (_) => LyricsPreheatDialog(
      songs: dedupedSongs,
      collectionTitle: collectionTitle,
    ),
  );
}

class LyricsPreheatDialog extends ConsumerStatefulWidget {
  const LyricsPreheatDialog({
    super.key,
    required this.songs,
    this.collectionTitle,
  });

  final List<MusicFile> songs;
  final String? collectionTitle;

  @override
  ConsumerState<LyricsPreheatDialog> createState() =>
      _LyricsPreheatDialogState();
}

class _LyricsPreheatDialogState extends ConsumerState<LyricsPreheatDialog> {
  LyricsPreheatPreviewStats? _stats;
  bool _isInspecting = true;
  bool _useAiFallback = false;
  bool _generateTranslation = false;

  bool _hasConfiguredGenerationApiKey(LyricsAiRuntimeConfig config) {
    if (config
        .apiKeyForSelection(config.generationPrimaryModel)
        .trim()
        .isNotEmpty) {
      return true;
    }
    if (config.generationFallbackModel.modelId.trim().isNotEmpty &&
        config
            .apiKeyForSelection(config.generationFallbackModel)
            .trim()
            .isNotEmpty) {
      return true;
    }
    return false;
  }

  bool _hasConfiguredTranslationApiKey(LyricsAiRuntimeConfig config) {
    final effectivePrimary =
        config.translationPrimaryModel.modelId.trim().isNotEmpty
        ? config.translationPrimaryModel
        : config.generationPrimaryModel;
    if (config.apiKeyForSelection(effectivePrimary).trim().isNotEmpty) {
      return true;
    }
    if (config.translationFallbackModel.modelId.trim().isNotEmpty &&
        config
            .apiKeyForSelection(config.translationFallbackModel)
            .trim()
            .isNotEmpty) {
      return true;
    }
    return false;
  }

  bool get _hasGenerationApiKey =>
      _hasConfiguredGenerationApiKey(ref.read(lyricsAiRuntimeConfigProvider));

  @override
  void initState() {
    super.initState();
    final isProUnlocked = ref.read(isProUnlockedProvider);
    _useAiFallback =
        AppFeatures.enableAi && isProUnlocked && _hasGenerationApiKey;
    _generateTranslation = false;
    _inspect();
  }

  Future<void> _inspect() async {
    try {
      final stats = await ref
          .read(lyricsPreheatProvider.notifier)
          .inspectSongs(widget.songs);
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _isInspecting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isInspecting = false;
      });
    }
  }

  void _confirm() {
    ref.read(lyricsPreheatProvider.notifier).enqueue(
          songs: widget.songs,
          useAiFallback: _useAiFallback,
          generateTranslation: _generateTranslation,
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isProUnlocked = ref.watch(isProUnlockedProvider);
    final aiConfig = ref.watch(lyricsAiRuntimeConfigProvider);
    final lyricsAiService = ref.read(lyricsAiServiceProvider);
    final targetLangCode = ref.watch(lyricsTranslationLanguageCodeProvider);
    final isQueueRunning = ref.watch(
      lyricsPreheatProvider.select((s) => s.isRunning),
    );

    final hasGenKey = _hasConfiguredGenerationApiKey(aiConfig);
    final hasTransKey = _hasConfiguredTranslationApiKey(aiConfig);

    final targetLangName =
        LyricsAiTranslationTextHelper.targetLanguageName(targetLangCode);
    final generationModelLabel = lyricsAiService.currentGenerationModelLabel;
    final translationModelLabel = lyricsAiService.currentTranslationModelLabel;
    final titleText = widget.collectionTitle?.trim() ?? '';

    final totalCount = _stats?.totalCount ?? widget.songs.length;

    return AppAdaptiveSheet(
      title: l10n.preloadLyricsDialogTitle,
      subtitle: titleText.isNotEmpty ? titleText : null,
      dialogMaxWidth: 460,
      sheetMaxWidth: 520,
      landscapeMaxWidth: 480,
      padding: EdgeInsets.zero,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                child: _isInspecting
                    ? Row(
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            l10n.preloadLyricsSummaryTotal(totalCount),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      )
                    : Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          _StatChip(
                            label: l10n.preloadLyricsSummaryTotal(totalCount),
                            color: colorScheme.onSurface,
                          ),
                          if (_stats != null) ...[
                            _StatChip(
                              label: l10n.preloadLyricsSummaryCached(
                                _stats!.cachedLyricsCount,
                              ),
                              color: colorScheme.primary,
                            ),
                            _StatChip(
                              label: l10n.preloadLyricsSummaryMissing(
                                _stats!.missingLyricsCount,
                              ),
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ],
                      ),
              ),
              if (AppFeatures.enableAi) ...[
                const SizedBox(height: 12),
                _OptionTile(
                  title: l10n.preloadLyricsUseAiFallback,
                  subtitle: !isProUnlocked
                      ? l10n.preloadLyricsProRequiredHint
                      : (!hasGenKey
                            ? l10n.preloadLyricsApiKeyMissingHint
                            : generationModelLabel),
                  value: _useAiFallback && isProUnlocked && hasGenKey,
                  enabled: hasGenKey || !isProUnlocked,
                  onChanged: (value) async {
                    if (!isProUnlocked) {
                      await showUpgradeToProDialog(
                        context,
                        initialFeature: ProFeature.aiLyrics,
                      );
                      return;
                    }
                    if (!hasGenKey) return;
                    setState(() {
                      _useAiFallback = value;
                    });
                  },
                ),
                const SizedBox(height: 8),
                _OptionTile(
                  title: l10n.preloadLyricsGenerateTranslation,
                  subtitle: !isProUnlocked
                      ? l10n.preloadLyricsProRequiredHint
                      : (!hasTransKey
                            ? l10n.preloadLyricsApiKeyMissingHint
                            : '$targetLangName · $translationModelLabel'),
                  value: _generateTranslation && isProUnlocked && hasTransKey,
                  enabled: hasTransKey || !isProUnlocked,
                  onChanged: (value) async {
                    if (!isProUnlocked) {
                      await showUpgradeToProDialog(
                        context,
                        initialFeature: ProFeature.aiTranslation,
                      );
                      return;
                    }
                    if (!hasTransKey) return;
                    setState(() {
                      _generateTranslation = value;
                    });
                  },
                ),
              ],
              const SizedBox(height: 12),
              Text(
                l10n.preloadLyricsSkipHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              if (isQueueRunning) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.preloadLyricsAppendQueueHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _confirm,
                    child: Text(l10n.startPreloadLyrics),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? () => onChanged(!value) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: enabled
                            ? colorScheme.onSurface
                            : colorScheme.onSurface.withValues(alpha: 0.45),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: enabled ? 1.0 : 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: value,
                onChanged: enabled ? onChanged : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
