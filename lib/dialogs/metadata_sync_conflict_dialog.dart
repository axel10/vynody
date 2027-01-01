import 'dart:io';

import 'package:flutter/material.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/sharing/metadata_sync_collector.dart';
import 'package:vynody/player/sharing/metadata_sync_models.dart';
import 'package:vynody/utils/blur_constants.dart';

enum _CategoryStrategy { smart, overwriteAll, skipAll, custom }

/// 方案 A：预检发现冲突后，在**发送端**弹出一次统一汇总冲突框。
///
/// - 不同类目互不影响，可各自选择「智能合并 / 全部覆盖 / 全部跳过」；
/// - 展开类目可逐条勾选覆盖或跳过，并就地显示本机缩略图与关联曲名；
/// - 点击「中止同步」返回 `null`，调用方立即通知对端中止，数据库零写入。
Future<MetadataConflictResolution?> showMetadataSyncConflictDialog(
  BuildContext context, {
  required String deviceName,
  required MetadataPreflightResponse preflight,
  required MetadataSyncCollectorSession collectorSession,
}) {
  return showDialog<MetadataConflictResolution>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (_) => _MetadataSyncConflictDialog(
      deviceName: deviceName,
      preflight: preflight,
      collectorSession: collectorSession,
    ),
  );
}

class _MetadataSyncConflictDialog extends StatefulWidget {
  const _MetadataSyncConflictDialog({
    required this.deviceName,
    required this.preflight,
    required this.collectorSession,
  });

  final String deviceName;
  final MetadataPreflightResponse preflight;
  final MetadataSyncCollectorSession collectorSession;

  @override
  State<_MetadataSyncConflictDialog> createState() =>
      _MetadataSyncConflictDialogState();
}

class _MetadataSyncConflictDialogState
    extends State<_MetadataSyncConflictDialog> {
  final Map<LanMetadataScope, Map<String, bool>> _overwriteSelections = {};
  final Map<LanMetadataScope, _CategoryStrategy> _strategies = {};

  @override
  void initState() {
    super.initState();
    for (final entry in widget.preflight.conflictsByScope.entries) {
      if (entry.value.isEmpty) continue;
      _strategies[entry.key] = _CategoryStrategy.smart;
      _overwriteSelections[entry.key] = {
        for (final item in entry.value)
          item.key: item.defaultAction == MetadataConflictAction.overwrite,
      };
    }
  }

  void _applyCategoryStrategy(
    LanMetadataScope scope,
    _CategoryStrategy strategy,
  ) {
    final items = widget.preflight.conflictsByScope[scope] ?? const [];
    final selection = _overwriteSelections[scope];
    if (selection == null) return;
    setState(() {
      _strategies[scope] = strategy;
      for (final item in items) {
        selection[item.key] = switch (strategy) {
          _CategoryStrategy.smart =>
            item.defaultAction == MetadataConflictAction.overwrite,
          _CategoryStrategy.overwriteAll => true,
          _CategoryStrategy.skipAll => false,
          _CategoryStrategy.custom => selection[item.key] ?? false,
        };
      }
    });
  }

  void _toggleItem(LanMetadataScope scope, String key, bool overwrite) {
    final selection = _overwriteSelections[scope];
    if (selection == null) return;
    setState(() {
      selection[key] = overwrite;
      _strategies[scope] = _CategoryStrategy.custom;
    });
  }

  MetadataConflictResolution _buildResolution() {
    final overwriteMap = <LanMetadataScope, Set<String>>{};
    final skipMap = <LanMetadataScope, Set<String>>{};
    for (final entry in _overwriteSelections.entries) {
      for (final itemEntry in entry.value.entries) {
        if (itemEntry.value) {
          overwriteMap.putIfAbsent(entry.key, () => <String>{}).add(itemEntry.key);
        } else {
          skipMap.putIfAbsent(entry.key, () => <String>{}).add(itemEntry.key);
        }
      }
    }
    return MetadataConflictResolution(
      overwriteKeysByScope: overwriteMap,
      skipKeysByScope: skipMap,
    );
  }

  String _scopeTitle(AppLocalizations l10n, LanMetadataScope scope) =>
      switch (scope) {
        LanMetadataScope.lyrics => l10n.metadataSyncScopeLyrics,
        LanMetadataScope.palettes => l10n.metadataSyncScopePalettes,
        LanMetadataScope.customArtwork => l10n.metadataSyncScopeArtwork,
        LanMetadataScope.videoCover => l10n.metadataSyncScopeVideoCover,
      };

  String _formatTimestamp(int millis) {
    if (millis <= 0) return '—';
    final dt = DateTime.fromMillisecondsSinceEpoch(millis).toLocal();
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  String _displayItemTitle(MetadataConflictItem item) {
    if (item.scope == LanMetadataScope.palettes && item.artworkHash != null) {
      final label =
          widget.collectorSession.paletteSongLabelsByHash[item.artworkHash!];
      if (label != null && label.isNotEmpty) return label;
    }
    return item.title;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final conflictingScopes = widget.preflight.conflictsByScope.entries
        .where((e) => e.value.isNotEmpty)
        .toList(growable: false);

    return AppBackdropFilter(
      filter: AppBlur.mediumFilter,
      child: PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          title: Text(
            l10n.metadataSyncConflictTitle(
              widget.deviceName,
              widget.preflight.totalConflicts,
            ),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 500,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 480),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.metadataSyncConflictHint,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final entry in conflictingScopes)
                      _buildScopeSection(context, l10n, entry.key, entry.value),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: Text(l10n.metadataSyncConflictAbort),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_buildResolution()),
              child: Text(l10n.metadataSyncConflictContinue),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScopeSection(
    BuildContext context,
    AppLocalizations l10n,
    LanMetadataScope scope,
    List<MetadataConflictItem> items,
  ) {
    final theme = Theme.of(context);
    final strategy = _strategies[scope] ?? _CategoryStrategy.smart;
    final selection = _overwriteSelections[scope] ?? const {};
    final overwriteCount = selection.values.where((v) => v).length;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        shape: const Border(),
        collapsedShape: const Border(),
        title: Row(
          children: [
            Expanded(
              child: Text(
                '${_scopeTitle(l10n, scope)} (${items.length})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              l10n.metadataSyncConflictSelectedCount(overwriteCount, items.length),
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              _strategyChip(
                label: l10n.metadataSyncStrategySmart,
                selected: strategy == _CategoryStrategy.smart,
                onTap: () =>
                    _applyCategoryStrategy(scope, _CategoryStrategy.smart),
              ),
              _strategyChip(
                label: l10n.metadataSyncStrategyOverwriteAll,
                selected: strategy == _CategoryStrategy.overwriteAll,
                onTap: () => _applyCategoryStrategy(
                  scope,
                  _CategoryStrategy.overwriteAll,
                ),
              ),
              _strategyChip(
                label: l10n.metadataSyncStrategySkipAll,
                selected: strategy == _CategoryStrategy.skipAll,
                onTap: () =>
                    _applyCategoryStrategy(scope, _CategoryStrategy.skipAll),
              ),
            ],
          ),
        ),
        children: [
          for (final item in items) _buildItemRow(context, l10n, scope, item),
        ],
      ),
    );
  }

  Widget _strategyChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      selected: selected,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      onSelected: (_) => onTap(),
    );
  }

  Widget _buildItemRow(
    BuildContext context,
    AppLocalizations l10n,
    LanMetadataScope scope,
    MetadataConflictItem item,
  ) {
    final theme = Theme.of(context);
    final checked = _overwriteSelections[scope]?[item.key] ?? false;
    final thumbPath = item.artworkHash != null
        ? widget.collectorSession.previewThumbnailsByHash[item.artworkHash!]
        : null;
    final hasThumb =
        thumbPath != null && File(thumbPath).existsSync(); // scoped_file_access: allow-private-io

    final metaParts = <String>[
      if (item.subtitle != null && item.subtitle!.isNotEmpty) item.subtitle!,
      '${l10n.metadataSyncConflictSenderTime}: ${_formatTimestamp(item.incomingUpdatedAtMillis)}',
      '${l10n.metadataSyncConflictLocalTime}: ${_formatTimestamp(item.localUpdatedAtMillis)}',
    ];

    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      value: checked,
      onChanged: (value) => _toggleItem(scope, item.key, value == true),
      secondary: hasThumb
          ? ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(
                File(thumbPath), // scoped_file_access: allow-private-io
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            )
          : null,
      title: Text(
        _displayItemTitle(item),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        metaParts.join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
