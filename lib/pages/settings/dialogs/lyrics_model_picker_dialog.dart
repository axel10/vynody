import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/ai/custom_ai_protocol.dart';
import 'package:vynody/player/ai/lyrics_model_catalog_service.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/widgets/lyrics_provider_icon.dart';

import 'package:vynody/utils/app_icons.dart';
class LyricsModelPickerDialog extends ConsumerStatefulWidget {
  const LyricsModelPickerDialog({
    super.key,
    required this.ref,
    required this.purpose,
    required this.slot,
    required this.initialSelection,
  });

  final WidgetRef ref;
  final LyricsAiModelPurpose purpose;
  final LyricsAiModelSlot slot;
  final LyricsAiModelSelection initialSelection;

  @override
  ConsumerState<LyricsModelPickerDialog> createState() =>
      _LyricsModelPickerDialogState();
}

final class _ModelPickerChannel {
  const _ModelPickerChannel({
    required this.provider,
    this.customProviderId,
    required this.displayName,
  });

  final LyricsAiProvider provider;
  final String? customProviderId;
  final String displayName;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is _ModelPickerChannel &&
            other.provider == provider &&
            other.customProviderId == customProviderId;
  }

  @override
  int get hashCode => Object.hash(provider, customProviderId);
}

class _LyricsModelPickerDialogState
    extends ConsumerState<LyricsModelPickerDialog> {
  late _ModelPickerChannel _channel;
  late LyricsAiModelSelection _selection;
  final TextEditingController _searchController = TextEditingController();
  final Map<_ModelPickerChannel, List<LyricsModelInfo>> _modelsByChannel = {};
  final Map<_ModelPickerChannel, String> _statusTextByChannel = {};
  final Set<_ModelPickerChannel> _loadedChannels = {};
  final Set<_ModelPickerChannel> _loadingChannels = {};
  String _statusText = '';
  String _searchQuery = '';
  bool _showRecommendedOnly = true;

  bool get _isLoading => _loadingChannels.contains(_channel);

  Widget _buildProviderIcon(LyricsAiProvider provider) {
    return LyricsProviderIcon(provider: provider, size: 24);
  }

  List<_ModelPickerChannel> _buildAvailableChannels(
    SettingsService settings,
    AppLocalizations? l10n,
  ) {
    final channels = <_ModelPickerChannel>[];
    if (!AppFeatures.aiCustomProviderOnly) {
      final builtIns = [
        LyricsAiProvider.googleAiStudio,
        LyricsAiProvider.openRouter,
        LyricsAiProvider.doubao,
        if (widget.purpose == LyricsAiModelPurpose.translation)
          LyricsAiProvider.deepseek,
      ];
      for (final provider in builtIns) {
        if (settings.hasApiKeyForProvider(provider)) {
          channels.add(
            _ModelPickerChannel(
              provider: provider,
              displayName: provider.displayName,
            ),
          );
        }
      }
    }
    for (final custom in settings.configuredCustomProviders) {
      channels.add(
        _ModelPickerChannel(
          provider: LyricsAiProvider.custom,
          customProviderId: custom.id,
          displayName: custom.displayName(fallback: l10n?.custom ?? 'Custom'),
        ),
      );
    }
    return channels;
  }

  _ModelPickerChannel _resolveInitialChannel(
    SettingsService settings,
    List<_ModelPickerChannel> availableChannels,
  ) {
    final initProvider = AppFeatures.aiCustomProviderOnly
        ? LyricsAiProvider.custom
        : widget.initialSelection.provider;
    final initCustomId = widget.initialSelection.customProviderId?.trim();
    if (initProvider == LyricsAiProvider.custom) {
      for (final channel in availableChannels) {
        if (channel.provider == LyricsAiProvider.custom &&
            (initCustomId == null ||
                initCustomId.isEmpty ||
                channel.customProviderId == initCustomId)) {
          return channel;
        }
      }
    } else {
      for (final channel in availableChannels) {
        if (channel.provider == initProvider) {
          return channel;
        }
      }
    }
    if (availableChannels.isNotEmpty) {
      return availableChannels.first;
    }
    final fallbackCustom = initProvider == LyricsAiProvider.custom
        ? settings.resolveCustomProvider(initCustomId)
        : null;
    return _ModelPickerChannel(
      provider: initProvider,
      customProviderId: fallbackCustom?.id,
      displayName: fallbackCustom != null
          ? fallbackCustom.displayName()
          : initProvider.displayName,
    );
  }

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsServiceProvider);
    if (widget.purpose == LyricsAiModelPurpose.palette) {
      _showRecommendedOnly = false;
    }
    final availableChannels = _buildAvailableChannels(settings, null);
    _channel = _resolveInitialChannel(settings, availableChannels);
    _selection = widget.initialSelection.copyWith(
      provider: _channel.provider,
      customProviderId: _channel.customProviderId,
      clearCustomProviderId: _channel.customProviderId == null,
    );
    _fetchModels();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchModels() async {
    final targetChannel = _channel;
    if (_loadedChannels.contains(targetChannel)) {
      setState(() {
        _statusText = _statusTextByChannel[targetChannel] ?? '';
      });
      return;
    }
    if (_loadingChannels.contains(targetChannel)) {
      return;
    }

    final settings = ref.read(settingsServiceProvider);
    final customProfile = targetChannel.provider == LyricsAiProvider.custom
        ? settings.resolveCustomProvider(targetChannel.customProviderId)
        : null;
    setState(() {
      _loadingChannels.add(targetChannel);
      if (_channel == targetChannel) {
        _statusText = '';
      }
    });

    try {
      final result = await ref
          .read(lyricsModelCatalogServiceProvider)
          .fetchModels(
            provider: targetChannel.provider,
            purpose: widget.purpose,
            apiKey: targetChannel.provider == LyricsAiProvider.custom
                ? (customProfile?.apiKey ?? '')
                : settings.apiKeyForProvider(targetChannel.provider),
            baseUrl: targetChannel.provider == LyricsAiProvider.custom
                ? (customProfile?.baseUrl ?? '')
                : '',
            protocolOverride: targetChannel.provider == LyricsAiProvider.custom
                ? (customProfile?.protocolOverride ??
                    CustomAiProtocolOverride.auto)
                : CustomAiProtocolOverride.auto,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _loadingChannels.remove(targetChannel);
        _modelsByChannel[targetChannel] = result.models;
        _statusTextByChannel[targetChannel] = result.message;
        _loadedChannels.add(targetChannel);

        if (_channel == targetChannel) {
          _statusText = result.message;
          final hasCurrent = result.models.any(
            (item) => item.id == _selection.modelId,
          );
          if (!hasCurrent) {
            _selection = _selection.copyWith(modelId: '');
          }
        }
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadingChannels.remove(targetChannel);
        _statusTextByChannel[targetChannel] = e.toString();
        if (_channel == targetChannel) {
          _statusText = e.toString();
        }
      });
    }
  }

  bool _isModelRecommended(LyricsModelInfo model) {
    if (model.id == _selection.modelId) {
      return true;
    }
    return LyricsModelRecommendation.isRecommended(model.id, model.provider);
  }

  List<LyricsModelInfo> get _filteredModels {
    final models = _modelsByChannel[_channel] ?? const [];
    final baseModels = _showRecommendedOnly
        ? models.where(_isModelRecommended).toList()
        : models;
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return baseModels;
    }

    return baseModels
        .where((model) {
          final label = model.label.toLowerCase();
          final id = model.id.toLowerCase();
          return label.contains(query) || id.contains(query);
        })
        .toList(growable: false);
  }

  void _onChannelChanged(_ModelPickerChannel? channel) {
    if (channel == null) return;
    setState(() {
      _channel = channel;
      _selection = LyricsAiModelSelection(
        provider: channel.provider,
        modelId: '',
        customProviderId: channel.customProviderId,
      );
      _searchQuery = '';
      _searchController.clear();
      _statusText = _statusTextByChannel[channel] ?? '';
    });
    _fetchModels();
  }

  Widget _buildPlatformSelector({
    required BuildContext context,
    required AppLocalizations l10n,
    required _ModelPickerChannel effectiveChannel,
    required List<_ModelPickerChannel> availableChannels,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;
        if (isCompact) {
          return DropdownButtonFormField<_ModelPickerChannel>(
            key: ValueKey(effectiveChannel),
            initialValue: effectiveChannel,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.platform,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: availableChannels
                .map(
                  (channel) => DropdownMenuItem<_ModelPickerChannel>(
                    value: channel,
                    child: Row(
                      children: [
                        _buildProviderIcon(channel.provider),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            channel.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(growable: false),
            onChanged: _onChannelChanged,
          );
        }

        return Row(
          children: [
            Text(
              l10n.platform,
              maxLines: 1,
              softWrap: false,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: PopupMenuButton<_ModelPickerChannel>(
                  onSelected: _onChannelChanged,
                  borderRadius: BorderRadius.circular(16),
                  itemBuilder: (context) => availableChannels
                      .map((channel) {
                        final isSelected = channel == effectiveChannel;
                        return PopupMenuItem<_ModelPickerChannel>(
                          value: channel,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildProviderIcon(channel.provider),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  channel.displayName,
                                  style: TextStyle(
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? colorScheme.primary
                                        : null,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(width: 12),
                                Icon(
                                  AppIcons.pick(
                                    AppIcons.check,
                                    Icons.check_rounded,
                                  ),
                                  size: 18,
                                  color: colorScheme.primary,
                                ),
                              ],
                            ],
                          ),
                        );
                      })
                      .toList(growable: false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildProviderIcon(effectiveChannel.provider),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            effectiveChannel.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          AppIcons.pick(
                            AppIcons.arrowsOut,
                            Icons.unfold_more_rounded,
                          ),
                          size: 18,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isNarrowScreen = MediaQuery.sizeOf(context).width < 600;
    final settings = ref.watch(settingsServiceProvider);
    final availableChannels = _buildAvailableChannels(settings, l10n);
    final canSave =
        widget.slot == LyricsAiModelSlot.fallback ||
        _selection.modelId.trim().isNotEmpty;
    final effectiveChannel = availableChannels.contains(_channel)
        ? _channel
        : (availableChannels.isNotEmpty ? availableChannels.first : _channel);
    final showSelector =
        availableChannels.length > 1 ||
        (!AppFeatures.aiCustomProviderOnly && availableChannels.isNotEmpty);

    return AlertDialog(
      insetPadding: isNarrowScreen
          ? const EdgeInsets.symmetric(horizontal: 20, vertical: 24)
          : const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      title: Text(
        switch (widget.purpose) {
          LyricsAiModelPurpose.generation => l10n.lyricsGenerationModel,
          LyricsAiModelPurpose.karaoke => l10n.lyricsKaraokeModel,
          LyricsAiModelPurpose.translation => l10n.lyricsTranslationModel,
          LyricsAiModelPurpose.palette => l10n.aiPaletteModelTitle,
        },
      ),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (availableChannels.isEmpty) ...[
              Text(l10n.fillApiKeyFirstEnablesModels),
              const SizedBox(height: 12),
            ] else if (showSelector) ...[
              _buildPlatformSelector(
                context: context,
                l10n: l10n,
                effectiveChannel: effectiveChannel,
                availableChannels: availableChannels,
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: l10n.modelSearchHint,
                prefixIcon: Icon(AppIcons.pick(AppIcons.search, Icons.search_rounded), size: 20),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.clearSearch,
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        icon: Icon(AppIcons.pick(AppIcons.close, Icons.clear_rounded), size: 18),
                      ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_statusText.isNotEmpty) ...[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(
                    _statusText,
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (widget.purpose != LyricsAiModelPurpose.palette &&
                      _channel.provider != LyricsAiProvider.deepseek &&
                      _channel.provider != LyricsAiProvider.custom)
                    InkWell(
                      borderRadius: BorderRadius.circular(4),
                      onTap: () {
                        setState(() {
                          _showRecommendedOnly = !_showRecommendedOnly;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: 24,
                              width: 24,
                              child: Checkbox(
                                value: _showRecommendedOnly,
                                onChanged: (value) {
                                  setState(() {
                                    _showRecommendedOnly = value ?? true;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(l10n.showRecommendedOnly),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            Flexible(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 360),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: availableChannels.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(l10n.noAvailableChannels),
                        ),
                      )
                    : _isLoading
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : _filteredModels.isEmpty &&
                          !(effectiveChannel.provider ==
                                  LyricsAiProvider.custom &&
                              _searchQuery.trim().isNotEmpty)
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(l10n.noMatchingModels),
                        ),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          if (widget.slot == LyricsAiModelSlot.fallback)
                            RadioListTile<String>(
                              value: '',
                              groupValue: _selection.modelId,
                              title: Text(l10n.leaveEmpty),
                              subtitle: Text(l10n.leaveEmptyFallbackDescription),
                              onChanged: (value) {
                                setState(() {
                                  _selection = LyricsAiModelSelection(
                                    provider: effectiveChannel.provider,
                                    modelId: value ?? '',
                                    customProviderId:
                                        effectiveChannel.customProviderId,
                                  );
                                });
                              },
                            ),
                          if (effectiveChannel.provider ==
                                  LyricsAiProvider.custom &&
                              _searchQuery.trim().isNotEmpty &&
                              !_filteredModels.any(
                                (m) => m.id == _searchQuery.trim(),
                              ))
                            RadioListTile<String>(
                              value: _searchQuery.trim(),
                              groupValue: _selection.modelId,
                              title: Text(_searchQuery.trim()),
                              subtitle: Text(l10n.custom),
                              onChanged: (value) {
                                setState(() {
                                  _selection = LyricsAiModelSelection(
                                    provider: effectiveChannel.provider,
                                    modelId: value ?? '',
                                    customProviderId:
                                        effectiveChannel.customProviderId,
                                  );
                                });
                              },
                            ),
                          for (final model in _filteredModels)
                            RadioListTile<String>(
                              value: model.id,
                              groupValue: _selection.modelId,
                              title: Text(model.label),
                              subtitle: Text(
                                model.pricingLabel == null
                                    ? model.id
                                    : '${model.id}\n${model.pricingLabel}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onChanged: (value) {
                                setState(() {
                                  _selection = LyricsAiModelSelection(
                                    provider: effectiveChannel.provider,
                                    modelId: value ?? '',
                                    customProviderId:
                                        effectiveChannel.customProviderId,
                                  );
                                });
                              },
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: canSave
              ? () => Navigator.of(context).pop(_selection)
              : null,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
