import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/sharing/lan_device.dart';
import 'package:vynody/player/sharing/metadata_sync_collector.dart';
import 'package:vynody/player/sharing/metadata_sync_models.dart';
import 'package:vynody/utils/blur_constants.dart';

const String _kSelectedScopesPrefKey = 'lan_metadata_sync_scopes_v1';

/// 格式化字节数为人类可读文本。
String formatMetadataSyncBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

/// 跨设备元数据同步配置与体积预估弹窗。
Future<Set<LanMetadataScope>?> showMetadataSyncDialog(
  BuildContext context, {
  required LanDevice device,
  required MetadataSyncCollector collector,
}) {
  return showDialog<Set<LanMetadataScope>>(
    context: context,
    builder: (_) => _MetadataSyncDialog(device: device, collector: collector),
  );
}

class _MetadataSyncDialog extends StatefulWidget {
  const _MetadataSyncDialog({
    required this.device,
    required this.collector,
  });

  final LanDevice device;
  final MetadataSyncCollector collector;

  @override
  State<_MetadataSyncDialog> createState() => _MetadataSyncDialogState();
}

class _MetadataSyncDialogState extends State<_MetadataSyncDialog> {
  final Set<LanMetadataScope> _selected = <LanMetadataScope>{
    LanMetadataScope.lyrics,
    LanMetadataScope.palettes,
    LanMetadataScope.customArtwork,
    LanMetadataScope.videoCover,
  };
  MetadataSyncSummary? _summary;
  bool _loading = true;
  Object? _error;

  bool get _isLegacyPeer => !widget.device.supportsMetadataSync;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_kSelectedScopesPrefKey);
      if (saved != null && saved.isNotEmpty) {
        final restored = <LanMetadataScope>{};
        for (final name in saved) {
          final scope = LanMetadataScope.values
              .where((e) => e.name == name)
              .firstOrNull;
          if (scope != null) restored.add(scope);
        }
        if (restored.isNotEmpty) {
          _selected
            ..clear()
            ..addAll(restored);
        }
      }
      if (_isLegacyPeer) {
        _selected
          ..clear()
          ..add(LanMetadataScope.lyrics);
      }

      final scopesToEstimate = _isLegacyPeer
          ? const {LanMetadataScope.lyrics}
          : LanMetadataScope.values.toSet();
      final summary = await widget.collector.collectSummary(scopesToEstimate);
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _confirm() async {
    if (!_isLegacyPeer) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(
          _kSelectedScopesPrefKey,
          _selected.map((e) => e.name).toList(growable: false),
        );
      } catch (_) {}
    }
    if (!mounted) return;
    Navigator.of(context).pop(Set<LanMetadataScope>.from(_selected));
  }

  int get _selectedTotalBytes {
    final summary = _summary;
    if (summary == null) return 0;
    return _selected.fold<int>(
      0,
      (sum, scope) => sum + (summary.byScope[scope]?.estimatedBytes ?? 0),
    );
  }

  String _scopeTitle(AppLocalizations l10n, LanMetadataScope scope) =>
      switch (scope) {
        LanMetadataScope.lyrics => l10n.metadataSyncScopeLyrics,
        LanMetadataScope.palettes => l10n.metadataSyncScopePalettes,
        LanMetadataScope.customArtwork => l10n.metadataSyncScopeArtwork,
        LanMetadataScope.videoCover => l10n.metadataSyncScopeVideoCover,
      };

  String _scopeDetail(
    AppLocalizations l10n,
    LanMetadataScope scope,
    MetadataScopeSummary? info,
  ) {
    if (info == null) return '';
    final sizeText = formatMetadataSyncBytes(info.estimatedBytes);
    final base = info.blobCount > 0
        ? l10n.metadataSyncScopeSummaryWithBlobs(
            info.itemCount,
            info.blobCount,
            sizeText,
          )
        : l10n.metadataSyncScopeSummary(info.itemCount, sizeText);
    if (info.hasEmbeddedArtworkFallback) {
      return '$base · ${l10n.metadataSyncEmbeddedArtworkHint}';
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AppBackdropFilter(
      filter: AppBlur.mediumFilter,
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        title: Text(
          l10n.metadataSyncDialogTitle(widget.device.name),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isLegacyPeer) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer.withValues(
                        alpha: 0.65,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      l10n.metadataSyncLegacyPeerHint,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      '$_error',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  )
                else ...[
                  for (final scope in LanMetadataScope.values)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      value: _selected.contains(scope),
                      onChanged: (_isLegacyPeer && scope != LanMetadataScope.lyrics)
                          ? null
                          : (checked) {
                              setState(() {
                                if (checked == true) {
                                  _selected.add(scope);
                                } else {
                                  _selected.remove(scope);
                                }
                              });
                            },
                      title: Text(
                        _scopeTitle(l10n, scope),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        _scopeDetail(l10n, scope, _summary?.byScope[scope]),
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.metadataSyncEstimatedTotal,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        formatMetadataSyncBytes(_selectedTotalBytes),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.metadataSyncEstimateFootnote,
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: Text(l10n.lanSyncCancel),
          ),
          FilledButton(
            onPressed: _loading || _selected.isEmpty || _error != null
                ? null
                : _confirm,
            child: Text(l10n.metadataSyncStartAction),
          ),
        ],
      ),
    );
  }
}
