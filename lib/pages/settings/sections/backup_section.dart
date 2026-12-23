import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/backup/backup_coordinator.dart';
import 'package:vynody/player/backup/backup_data_service.dart';
import 'package:vynody/player/backup/backup_models.dart';
import 'package:vynody/player/backup/backup_settings_policy.dart';
import 'package:vynody/player/backup/backup_target.dart';
import 'package:vynody/player/backup/backup_target_factory.dart';
import 'package:vynody/player/backup/oauth/cloud_backup_credentials.dart';
import 'package:vynody/player/lyrics/lyrics_cache_repository.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/app_snack_bar.dart';

import '../widgets/settings_group_card.dart';
import '../widgets/settings_section_header.dart';

class BackupSection extends ConsumerStatefulWidget {
  final SettingsService settings;

  const BackupSection({super.key, required this.settings});

  @override
  ConsumerState<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<BackupSection> {
  late final BackupStore _store;

  bool _loading = true;
  bool _running = false;
  List<BackupTargetConfig> _targets = const [];
  String? _activeId;
  Map<BackupScopeKey, bool> _scopes = const {
    BackupScopeKey.settings: true,
    BackupScopeKey.lyrics: true,
    BackupScopeKey.playlists: true,
  };
  int _settingsCount = 0;
  int _lyricsCount = 0;
  int _translationCount = 0;
  int _playlistCount = 0;
  Map<String, dynamic>? _lastRecord;

  @override
  void initState() {
    super.initState();
    _store = BackupStore(prefs: widget.settings.prefs);
    _load();
  }

  Future<void> _load() async {
    await _store.ensureDeviceId();
    final targets = _store.loadTargets();
    var active = _store.activeTargetId;
    if (active == null || !targets.any((t) => t.id == active)) {
      active = targets.isNotEmpty ? targets.first.id : null;
    }
    final settingsCount = BackupSettingsPolicy.exportSettings(
      _store.prefs,
    ).length;
    final playlistCount = ref.read(playlistServiceProvider).playlists.length;
    var lyricsCount = 0;
    var translationCount = 0;
    try {
      final repo = LyricsCacheRepository();
      lyricsCount = (await repo.getAllLyricsCaches()).length;
      translationCount = (await repo.getAllLyricsTranslationCaches()).length;
    } catch (e) {
      debugPrint('[Backup] failed to count lyrics: $e');
    }
    if (!mounted) return;
    setState(() {
      _targets = targets;
      _activeId = active;
      _scopes = _store.loadScopes();
      _settingsCount = settingsCount;
      _lyricsCount = lyricsCount;
      _translationCount = translationCount;
      _playlistCount = playlistCount;
      _lastRecord = _store.loadLastRecord();
      _loading = false;
    });
  }

  BackupTargetConfig? get _activeTarget {
    if (_targets.isEmpty) return null;
    return _targets.firstWhere(
      (t) => t.id == _activeId,
      orElse: () => _targets.first,
    );
  }


  BackupScope _scopeOf(BackupScopeKey key) {
    return switch (key) {
      BackupScopeKey.settings => BackupScope.settings,
      BackupScopeKey.lyrics => BackupScope.lyrics,
      BackupScopeKey.playlists => BackupScope.playlists,
    };
  }

  Future<void> _toggleScope(BackupScopeKey key, bool value) async {
    setState(() {
      _scopes = {..._scopes, key: value};
    });
    final enabled = _scopes.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toSet();
    await _store.saveScopes(enabled);
  }

  Future<void> _setActive(String id) async {
    setState(() => _activeId = id);
    await _store.setActiveTargetId(id);
  }

  Future<T> _withProgress<T>(
    String message,
    Future<T> Function() action,
  ) async {
    if (!mounted) return action();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(width: 16),
              Flexible(child: Text(message)),
            ],
          ),
        ),
      ),
    );
    try {
      return await action();
    } finally {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }
  }

  String _errorText(Object error) {
    if (error is BackupTargetException) return error.message;
    return error
        .toString()
        .replaceFirst(RegExp(r'^(Exception|FormatException):\s*'), '');
  }

  String _deviceName() {
    try {
      final hostname = Platform.localHostname.trim();
      if (hostname.isNotEmpty) return hostname;
    } catch (_) {}
    return Platform.operatingSystem;
  }

  Future<void> _runBackup() async {
    if (_running) return;
    final l10n = AppLocalizations.of(context)!;
    final targetConfig = _activeTarget;
    if (targetConfig == null) {
      AppSnackBar.show(
        context,
        ref,
        SnackBar(content: Text(l10n.cloudBackupNoTargetSelected)),
      );
      return;
    }
    final scopes = _scopes.entries
        .where((entry) => entry.value)
        .map((entry) => _scopeOf(entry.key))
        .toSet();
    if (scopes.isEmpty) {
      AppSnackBar.show(
        context,
        ref,
        SnackBar(content: Text(l10n.cloudBackupNoScopeSelected)),
      );
      return;
    }

    setState(() => _running = true);
    try {
      final info = await PackageInfo.fromPlatform();
      final result = await _withProgress(
        l10n.cloudBackupProgressBackup,
        () async {
          final target = await createBackupTarget(_store, targetConfig);
          return const BackupCoordinator().backup(
            store: _store,
            target: target,
            playlistService: ref.read(playlistServiceProvider),
            lyricsRepository: LyricsCacheRepository(),
            scopes: scopes,
            appVersion: '${info.version}+${info.buildNumber}',
            deviceName: _deviceName(),
          );
        },
      );
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      AppSnackBar.show(
        context,
        ref,
        SnackBar(
          content: Text(
            l10n.cloudBackupBackupSuccess(
              result.package.settings.values.length,
              result.package.lyrics.caches.length,
              result.package.playlists.playlists.length,
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        ref,
        SnackBar(
          content: Text(l10n.cloudBackupBackupFailed(_errorText(e))),
        ),
      );
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  Future<void> _addTarget() async {
    final l10n = AppLocalizations.of(context)!;
    final type = await showModalBottomSheet<BackupTargetType>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final desktop = CloudBackupCredentials.isDesktop;
        Widget tile(
          BackupTargetType type,
          String title,
          IconData icon, {
          String? subtitle,
          bool enabled = true,
        }) {
          return ListTile(
            leading: Icon(icon),
            title: Text(title),
            subtitle: subtitle == null ? null : Text(subtitle),
            enabled: enabled,
            onTap: enabled
                ? () => Navigator.of(sheetContext).pop(type)
                : null,
          );
        }

        Widget oauthTile(
          BackupTargetType type,
          String title,
          IconData icon,
          bool configured,
        ) {
          final subtitle = !desktop
              ? l10n.cloudBackupDesktopOnly
              : (!configured ? l10n.cloudBackupNotConfigured : null);
          return tile(
            type,
            title,
            icon,
            subtitle: subtitle,
            enabled: desktop,
          );
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  l10n.cloudBackupChooseType,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              tile(
                BackupTargetType.webdav,
                l10n.cloudBackupTargetTypeWebdav,
                AppIcons.pick(AppIcons.cloud, Icons.cloud_outlined),
              ),
              tile(
                BackupTargetType.smb,
                l10n.cloudBackupTargetTypeSmb,
                AppIcons.pick(AppIcons.server, Icons.dns_outlined),
              ),
              oauthTile(
                BackupTargetType.gdrive,
                l10n.cloudBackupTargetTypeGdrive,
                AppIcons.pick(AppIcons.cloudUpload, Icons.add_to_drive),
                CloudBackupCredentials.isGoogleConfigured,
              ),
              oauthTile(
                BackupTargetType.baidu,
                l10n.cloudBackupTargetTypeBaidu,
                AppIcons.pick(AppIcons.cloudUpload, Icons.cloud_upload_outlined),
                CloudBackupCredentials.isBaiduConfigured,
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (type == null || !mounted) return;
    await _openTargetDialog(type: type);
  }

  Future<void> _openTargetDialog({
    required BackupTargetType type,
    BackupTargetConfig? existing,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    var password = '';
    if (existing != null) {
      password = await _store.readSecret(existing.id);
    }
    if (!mounted) return;
    final result = await showDialog<({BackupTargetConfig config, String password})>(
      context: context,
      builder: (dialogContext) => _TargetEditDialog(
        type: type,
        existing: existing,
        initialPassword: password,
        store: _store,
      ),
    );
    if (result == null || !mounted) return;

    final config = result.config;
    if (config.type == BackupTargetType.webdav ||
        config.type == BackupTargetType.smb) {
      await _store.saveSecret(config.id, result.password);
    }
    final updated = [
      for (final item in _targets)
        if (item.id != config.id) item,
      config,
    ];
    await _store.saveTargets(updated);
    await _store.setActiveTargetId(config.id);
    await _load();
    if (!mounted) return;
    AppSnackBar.show(
      context,
      ref,
      SnackBar(content: Text(l10n.cloudBackupTargetSaved)),
    );
  }

  Future<void> _testTarget(BackupTargetConfig config) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final target = await createBackupTarget(_store, config);
      await target.testConnection();
      if (!mounted) return;
      AppSnackBar.show(
        context,
        ref,
        SnackBar(content: Text(l10n.cloudBackupConnectionSuccess)),
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        ref,
        SnackBar(
          content: Text(l10n.cloudBackupConnectionFailed(_errorText(e))),
        ),
      );
    }
  }

  Future<void> _deleteTarget(BackupTargetConfig config) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(config.name),
        content: Text(l10n.cloudBackupDeleteTargetConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cloudBackupCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.cloudBackupDeleteTarget),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final remaining = _targets.where((t) => t.id != config.id).toList();
    await _store.saveTargets(remaining);
    await _store.deleteTargetData(config.id);
    if (_activeId == config.id) {
      await _store.setActiveTargetId(
        remaining.isNotEmpty ? remaining.first.id : null,
      );
    }
    await _load();
    if (!mounted) return;
    AppSnackBar.show(
      context,
      ref,
      SnackBar(content: Text(l10n.cloudBackupTargetDeleted)),
    );
  }

  Future<void> _restoreFlow() async {
    if (_running) return;
    final l10n = AppLocalizations.of(context)!;
    final targetConfig = _activeTarget;
    if (targetConfig == null) {
      AppSnackBar.show(
        context,
        ref,
        SnackBar(content: Text(l10n.cloudBackupNoTargetSelected)),
      );
      return;
    }

    try {
      final files = await _withProgress(
        l10n.cloudBackupProgressList,
        () async {
          final target = await createBackupTarget(_store, targetConfig);
          return const BackupCoordinator().listBackups(target: target);
        },
      );
      if (!mounted) return;
      if (files.isEmpty) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            content: Text(l10n.cloudBackupRestoreEmpty),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.cloudBackupDone),
              ),
            ],
          ),
        );
        return;
      }

      final picked = await showModalBottomSheet<RemoteBackupFile>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) {
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(
                    l10n.cloudBackupChooseBackup,
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: files.length,
                    itemBuilder: (_, index) {
                      final file = files[index];
                      final time =
                          file.modifiedAt ??
                          BackupCoordinator.parseFileTimestamp(file.fileName);
                      return ListTile(
                        leading: Icon(AppIcons.pick(
                          AppIcons.cloudDownload,
                          Icons.cloud_download_outlined,
                        )),
                        title: Text(
                          time != null
                              ? _formatDateTime(time)
                              : file.fileName,
                        ),
                        subtitle: Text(
                          l10n.cloudBackupRemoteFileSize(
                            _formatBytes(file.size),
                            time != null ? file.fileName : '',
                          ),
                        ),
                        onTap: () => Navigator.of(sheetContext).pop(file),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
      if (picked == null || !mounted) return;

      final package = await _withProgress(
        l10n.cloudBackupProgressDownload,
        () async {
          final target = await createBackupTarget(_store, targetConfig);
          return const BackupCoordinator().download(
            target: target,
            fileName: picked.fileName,
          );
        },
      );
      if (!mounted) return;

      final playlistService = ref.read(playlistServiceProvider);
      final preview = await const BackupRestoreService().preview(
        package: package,
        playlistService: playlistService,
        lyricsRepository: LyricsCacheRepository(),
      );
      if (!mounted) return;

      final choice = await showDialog<_RestoreChoice>(
        context: context,
        builder: (_) => _RestorePreviewDialog(
          package: package,
          preview: preview,
        ),
      );
      if (choice == null || !mounted) return;

      final result = await _withProgress(
        l10n.cloudBackupProgressRestore,
        () async {
          return const BackupRestoreService().apply(
            package: package,
            prefs: _store.prefs,
            playlistService: playlistService,
            lyricsRepository: LyricsCacheRepository(),
            restoreSettings: choice.settings,
            restoreLyrics: choice.lyrics,
            restorePlaylists: choice.playlists,
            lyricsPolicy: choice.lyricsPolicy,
            playlistPolicy: choice.playlistPolicy,
          );
        },
      );
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => _RestoreResultDialog(result: result),
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        ref,
        SnackBar(
          content: Text(l10n.cloudBackupRestoreFailed(_errorText(e))),
        ),
      );
    }
  }

  String _formatDateTime(DateTime value) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        SettingsSectionHeader(
          title: l10n.cloudBackupSectionTitle,
          description: l10n.cloudBackupDescription,
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          _buildStatusCard(context, l10n),
          _buildScopeCard(context, l10n),
          _buildTargetsCard(context, l10n, theme),
          _buildRestoreCard(context, l10n),
          _buildHistoryCard(context, l10n),
        ],
      ],
    );
  }

  Widget _buildStatusCard(BuildContext context, AppLocalizations l10n) {
    final target = _activeTarget;
    if (target == null) {
      return SettingsGroupCard(
        title: l10n.cloudBackupStatusTitle,
        icon: AppIcons.pick(AppIcons.cloud, Icons.cloud_outlined),
        children: [
          ListTile(
            title: Text(l10n.cloudBackupNoTargetTitle),
            subtitle: Text(l10n.cloudBackupNoTargetSubtitle),
            trailing: FilledButton.tonal(
              onPressed: _addTarget,
              child: Text(l10n.cloudBackupAddTarget),
            ),
          ),
        ],
      );
    }

    final record = _lastRecord;
    final matchesTarget = record != null && record['targetId'] == target.id;
    final savedAt = matchesTarget
        ? record['savedAtMillis'] as int?
        : null;
    final timeText = savedAt != null
        ? _formatDateTime(DateTime.fromMillisecondsSinceEpoch(savedAt))
        : null;
    return SettingsGroupCard(
      title: l10n.cloudBackupStatusTitle,
      icon: AppIcons.pick(AppIcons.cloudUpload, Icons.cloud_upload_outlined),
      children: [
        ListTile(
          title: Text(
            matchesTarget && timeText != null
                ? l10n.cloudBackupLastBackup(timeText, target.name)
                : l10n.cloudBackupNeverBackedUp,
          ),
          subtitle: matchesTarget
              ? Text(
                  l10n.cloudBackupLastSummary(
                    (record['settingsCount'] as int?) ?? 0,
                    (record['lyricsCount'] as int?) ?? 0,
                    (record['playlistCount'] as int?) ?? 0,
                  ),
                )
              : null,
          trailing: FilledButton(
            onPressed: _running ? null : _runBackup,
            child: Text(l10n.cloudBackupBackupNow),
          ),
        ),
      ],
    );
  }

  Widget _buildScopeCard(BuildContext context, AppLocalizations l10n) {
    Widget scopeItem(
      BackupScopeKey key,
      String title,
      String description,
      String countText,
    ) {
      return SwitchListTile(
        value: _scopes[key] ?? true,
        onChanged: _running ? null : (v) => _toggleScope(key, v),
        title: Text(title),
        subtitle: Text('$description\n$countText'),
        isThreeLine: false,
      );
    }

    return SettingsGroupCard(
      title: l10n.cloudBackupScopeTitle,
      icon: AppIcons.pick(AppIcons.check, Icons.checklist_rounded),
      children: [
        scopeItem(
          BackupScopeKey.settings,
          l10n.cloudBackupScopeSettings,
          l10n.cloudBackupScopeSettingsDesc,
          l10n.cloudBackupSettingsCount(_settingsCount),
        ),
        const Divider(height: 1),
        scopeItem(
          BackupScopeKey.lyrics,
          l10n.cloudBackupScopeLyrics,
          l10n.cloudBackupScopeLyricsDesc,
          l10n.cloudBackupLyricsCount(_lyricsCount, _translationCount),
        ),
        const Divider(height: 1),
        scopeItem(
          BackupScopeKey.playlists,
          l10n.cloudBackupScopePlaylists,
          l10n.cloudBackupScopePlaylistsDesc,
          l10n.cloudBackupPlaylistsCount(_playlistCount),
        ),
      ],
    );
  }

  Widget _buildTargetsCard(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final children = <Widget>[];
    if (_targets.isEmpty) {
      children.add(
        ListTile(
          title: Text(l10n.cloudBackupNoTargets),
          trailing: TextButton.icon(
            onPressed: _addTarget,
            icon: const Icon(Icons.add),
            label: Text(l10n.cloudBackupAddTarget),
          ),
        ),
      );
    } else {
      for (final target in _targets) {
        final active = target.id == _activeId;
        children.add(
          ListTile(
            leading: Icon(
              active
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: active ? theme.colorScheme.primary : null,
            ),
            title: Row(
              children: [
                Flexible(child: Text(target.name)),
                if (active) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.cloudBackupActiveTag,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Text(
              _targetTypeLabel(l10n, target.type) +
                  (target.accountLabel.isNotEmpty
                      ? ' · ${target.accountLabel}'
                      : ''),
            ),
            onTap: _running ? null : () => _setActive(target.id),
            trailing: PopupMenuButton<String>(
              onSelected: (value) async {
                switch (value) {
                  case 'test':
                    await _testTarget(target);
                  case 'edit':
                    await _openTargetDialog(
                      type: target.type,
                      existing: target,
                    );
                  case 'delete':
                    await _deleteTarget(target);
                }
              },
              itemBuilder: (menuContext) => [
                PopupMenuItem(
                  value: 'test',
                  child: Text(l10n.cloudBackupTestConnection),
                ),
                PopupMenuItem(
                  value: 'edit',
                  child: Text(l10n.cloudBackupEditTarget),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(l10n.cloudBackupDeleteTarget),
                ),
              ],
            ),
          ),
        );
        children.add(const Divider(height: 1));
      }
      children.add(
        ListTile(
          leading: Icon(AppIcons.pick(AppIcons.plus, Icons.add_rounded)),
          title: Text(l10n.cloudBackupAddTarget),
          onTap: _running ? null : _addTarget,
        ),
      );
    }
    return SettingsGroupCard(
      title: l10n.cloudBackupTargetsTitle,
      icon: AppIcons.pick(AppIcons.cloud, Icons.cloud_outlined),
      children: children,
    );
  }

  Widget _buildRestoreCard(BuildContext context, AppLocalizations l10n) {
    return SettingsGroupCard(
      title: l10n.cloudBackupRestoreTitle,
      icon: AppIcons.pick(AppIcons.cloudDownload, Icons.cloud_download_outlined),
      children: [
        ListTile(
          title: Text(l10n.cloudBackupRestoreTitle),
          subtitle: Text(l10n.cloudBackupRestoreDesc),
          trailing: const Icon(Icons.chevron_right),
          onTap: _running ? null : _restoreFlow,
        ),
      ],
    );
  }

  Widget _buildHistoryCard(BuildContext context, AppLocalizations l10n) {
    final record = _lastRecord;
    final theme = Theme.of(context);
    String subtitle = l10n.cloudBackupNeverBackedUp;
    if (record != null) {
      final savedAt = record['savedAtMillis'] as int? ?? 0;
      final targetName = record['targetName'] as String? ?? '';
      final size = (record['sizeBytes'] as int?) ?? 0;
      subtitle =
          '${_formatDateTime(DateTime.fromMillisecondsSinceEpoch(savedAt))}'
          ' · $targetName · ${_formatBytes(size)}';
    }
    return SettingsGroupCard(
      title: l10n.cloudBackupHistoryTitle,
      icon: AppIcons.pick(AppIcons.refresh, Icons.history_rounded),
      children: [
        ListTile(
          title: Text(l10n.cloudBackupHistoryDesc),
          subtitle: Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  String _targetTypeLabel(AppLocalizations l10n, BackupTargetType type) {
    return switch (type) {
      BackupTargetType.webdav => l10n.cloudBackupTargetTypeWebdav,
      BackupTargetType.smb => l10n.cloudBackupTargetTypeSmb,
      BackupTargetType.gdrive => l10n.cloudBackupTargetTypeGdrive,
      BackupTargetType.baidu => l10n.cloudBackupTargetTypeBaidu,
    };
  }
}

class _TargetEditDialog extends StatefulWidget {
  final BackupTargetType type;
  final BackupTargetConfig? existing;
  final String initialPassword;
  final BackupStore store;

  const _TargetEditDialog({
    required this.type,
    required this.store,
    this.existing,
    this.initialPassword = '',
  });

  @override
  State<_TargetEditDialog> createState() => _TargetEditDialogState();
}

class _TargetEditDialogState extends State<_TargetEditDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _urlController;
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;
  late final TextEditingController _shareController;
  late final TextEditingController _remoteDirController;
  late final String _targetId;
  bool _ignoreSsl = false;
  bool _testing = false;
  String? _message;
  bool _messageIsError = false;

  bool get _usesPassword =>
      widget.type == BackupTargetType.webdav ||
      widget.type == BackupTargetType.smb;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _targetId =
        existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString();
    _nameController = TextEditingController(text: existing?.name ?? '');
    _urlController = TextEditingController(
      text: existing?.url ??
          (widget.type == BackupTargetType.webdav ? 'http://' : ''),
    );
    _usernameController = TextEditingController(
      text: existing?.username ?? '',
    );
    _passwordController = TextEditingController(text: widget.initialPassword);
    _shareController = TextEditingController(text: existing?.share ?? '');
    _remoteDirController = TextEditingController(
      text: (existing?.remoteDir.isNotEmpty ?? false)
          ? existing!.remoteDir
          : BackupCoordinator.defaultRemoteDir,
    );
    _ignoreSsl = existing?.ignoreSsl ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _shareController.dispose();
    _remoteDirController.dispose();
    super.dispose();
  }

  BackupTargetConfig _buildConfig() {
    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : _defaultName(l10n);
    return BackupTargetConfig(
      id: _targetId,
      name: name,
      type: widget.type,
      url: _usesPassword ? _urlController.text.trim() : '',
      username: _usesPassword ? _usernameController.text.trim() : '',
      share: widget.type == BackupTargetType.smb
          ? _shareController.text.trim()
          : '',
      remoteDir: _remoteDirController.text.trim(),
      domain: widget.existing?.domain ?? '',
      ignoreSsl: widget.type == BackupTargetType.webdav && _ignoreSsl,
    );
  }

  String _defaultName(AppLocalizations l10n) {
    return switch (widget.type) {
      BackupTargetType.webdav => l10n.cloudBackupTargetTypeWebdav,
      BackupTargetType.smb => l10n.cloudBackupTargetTypeSmb,
      BackupTargetType.gdrive => l10n.cloudBackupTargetTypeGdrive,
      BackupTargetType.baidu => l10n.cloudBackupTargetTypeBaidu,
    };
  }

  String? _validate(AppLocalizations l10n) {
    if (_usesPassword && _urlController.text.trim().isEmpty) {
      return l10n.cloudBackupTargetRequired;
    }
    if (widget.type == BackupTargetType.smb &&
        _shareController.text.trim().isEmpty) {
      return l10n.cloudBackupTargetRequired;
    }
    return null;
  }

  Future<void> _testConnection() async {
    final l10n = AppLocalizations.of(context)!;
    final validation = _validate(l10n);
    if (validation != null) {
      setState(() {
        _message = validation;
        _messageIsError = true;
      });
      return;
    }
    setState(() {
      _testing = true;
      _message = null;
    });
    try {
      final target = _usesPassword
          ? buildPasswordBackupTarget(
              _buildConfig(),
              password: _passwordController.text,
            )
          : await createBackupTarget(widget.store, _buildConfig());
      await target.testConnection();
      if (!mounted) return;
      setState(() {
        _message = l10n.cloudBackupConnectionSuccess;
        _messageIsError = false;
      });
    } catch (e) {
      if (!mounted) return;
      final error = e is BackupTargetException ? e.message : e.toString();
      setState(() {
        _message = l10n.cloudBackupTargetTestFailed(error);
        _messageIsError = true;
      });
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isWebDav = widget.type == BackupTargetType.webdav;
    final isSmb = widget.type == BackupTargetType.smb;

    return AlertDialog(
      title: Text(
        widget.existing == null
            ? l10n.cloudBackupTargetAddTitle
            : l10n.cloudBackupTargetEditTitle,
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.cloudBackupTargetName,
                  hintText: l10n.cloudBackupNamePlaceholder,
                ),
              ),
              if (!_usesPassword) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.cloudBackupOAuthHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (_usesPassword) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _urlController,
                  decoration: InputDecoration(
                    labelText: l10n.cloudBackupTargetUrl,
                    hintText: isWebDav
                        ? l10n.cloudBackupUrlWebdavPlaceholder
                        : l10n.cloudBackupUrlSmbPlaceholder,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: l10n.cloudBackupTargetUsername,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.cloudBackupTargetPassword,
                  ),
                ),
                if (isSmb) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _shareController,
                    decoration: InputDecoration(
                      labelText: l10n.cloudBackupTargetShare,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _remoteDirController,
                decoration: InputDecoration(
                  labelText: l10n.cloudBackupTargetRemoteDir,
                  hintText: l10n.cloudBackupRemoteDirPlaceholder,
                ),
              ),
              if (isWebDav)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.cloudBackupTargetIgnoreSsl),
                  value: _ignoreSsl,
                  onChanged: (value) => setState(() => _ignoreSsl = value),
                ),
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _message!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: _messageIsError
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _testing
              ? null
              : () => Navigator.of(context).pop(),
          child: Text(l10n.cloudBackupCancel),
        ),
        TextButton(
          onPressed: _testing ? null : _testConnection,
          child: _testing
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.cloudBackupTargetTest),
        ),
        FilledButton(
          onPressed: () {
            final validation = _validate(l10n);
            if (validation != null) {
              setState(() {
                _message = validation;
                _messageIsError = true;
              });
              return;
            }
            Navigator.of(context).pop((
              config: _buildConfig(),
              password: _passwordController.text,
            ));
          },
          child: Text(l10n.cloudBackupTargetSave),
        ),
      ],
    );
  }
}

class _RestoreChoice {
  final bool settings;
  final bool lyrics;
  final bool playlists;
  final LyricsRestorePolicy lyricsPolicy;
  final PlaylistConflictPolicy playlistPolicy;

  const _RestoreChoice({
    required this.settings,
    required this.lyrics,
    required this.playlists,
    required this.lyricsPolicy,
    required this.playlistPolicy,
  });
}

class _RestorePreviewDialog extends StatefulWidget {
  final BackupPackage package;
  final BackupRestorePreview preview;

  const _RestorePreviewDialog({
    required this.package,
    required this.preview,
  });

  @override
  State<_RestorePreviewDialog> createState() => _RestorePreviewDialogState();
}

class _RestorePreviewDialogState extends State<_RestorePreviewDialog> {
  bool _settings = false;
  bool _lyrics = false;
  bool _playlists = false;
  LyricsRestorePolicy _lyricsPolicy = LyricsRestorePolicy.keepLocal;
  PlaylistConflictPolicy _playlistPolicy = PlaylistConflictPolicy.merge;

  bool get _hasSettings =>
      widget.package.includes(BackupScope.settings) &&
      widget.package.settings.values.isNotEmpty;
  bool get _hasLyrics =>
      widget.package.includes(BackupScope.lyrics) &&
      (widget.package.lyrics.caches.isNotEmpty ||
          widget.package.lyrics.translations.isNotEmpty);
  bool get _hasPlaylists =>
      widget.package.includes(BackupScope.playlists) &&
      widget.package.playlists.playlists.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _settings = _hasSettings;
    _lyrics = _hasLyrics;
    _playlists = _hasPlaylists;
  }

  bool get _anySelected => _settings || _lyrics || _playlists;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final manifest = widget.package.manifest;
    final preview = widget.preview;
    final createdAt = manifest.createdAt;
    final timeText =
        '${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-'
        '${createdAt.day.toString().padLeft(2, '0')} '
        '${createdAt.hour.toString().padLeft(2, '0')}:'
        '${createdAt.minute.toString().padLeft(2, '0')}';
    final device = manifest.deviceName.isNotEmpty
        ? manifest.deviceName
        : l10n.cloudBackupRestoreSourceFallback;
    final version = manifest.appVersion.isNotEmpty
        ? manifest.appVersion
        : l10n.cloudBackupAppVersionUnknown;

    return AlertDialog(
      title: Text(l10n.cloudBackupPreviewTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.cloudBackupPreviewSource(device, version, timeText),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              if (!_anySelected)
                Text(l10n.cloudBackupPreviewNoScope)
              else ...[
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _settings,
                  enabled: _hasSettings,
                  onChanged: (v) => setState(() => _settings = v ?? false),
                  title: Text(l10n.cloudBackupRestoreSettings),
                  subtitle: Text(
                    l10n.cloudBackupPreviewSettings(preview.settingsKeyCount),
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _lyrics,
                  enabled: _hasLyrics,
                  onChanged: (v) => setState(() => _lyrics = v ?? false),
                  title: Text(l10n.cloudBackupRestoreLyrics),
                  subtitle: Text(
                    l10n.cloudBackupPreviewLyrics(
                      preview.lyricsAdded,
                      preview.lyricsModified,
                      preview.lyricsUnchanged,
                    ),
                  ),
                ),
                if (_lyrics && preview.lyricsModified > 0) ...[
                  Text(
                    l10n.cloudBackupRestoreLyricsPolicy,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  RadioGroup<LyricsRestorePolicy>(
                    groupValue: _lyricsPolicy,
                    onChanged: (v) => setState(
                      () => _lyricsPolicy = v ?? _lyricsPolicy,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RadioListTile<LyricsRestorePolicy>(
                          contentPadding: EdgeInsets.zero,
                          value: LyricsRestorePolicy.keepLocal,
                          title: Text(l10n.cloudBackupLyricsKeepLocal),
                        ),
                        RadioListTile<LyricsRestorePolicy>(
                          contentPadding: EdgeInsets.zero,
                          value: LyricsRestorePolicy.preferCloud,
                          title: Text(l10n.cloudBackupLyricsPreferCloud),
                        ),
                      ],
                    ),
                  ),
                ],
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _playlists,
                  enabled: _hasPlaylists,
                  onChanged: (v) => setState(() => _playlists = v ?? false),
                  title: Text(l10n.cloudBackupRestorePlaylists),
                  subtitle: Text(
                    l10n.cloudBackupPreviewPlaylists(
                      preview.playlistCount,
                      preview.playlistSongCount,
                      preview.playlistMissingSongs,
                      preview.playlistAmbiguousSongs,
                    ),
                  ),
                ),
                if (_playlists &&
                    preview.playlists.any((p) => p.hasNameConflict)) ...[
                  Text(
                    l10n.cloudBackupRestorePlaylistPolicy,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  RadioGroup<PlaylistConflictPolicy>(
                    groupValue: _playlistPolicy,
                    onChanged: (v) => setState(
                      () => _playlistPolicy = v ?? _playlistPolicy,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RadioListTile<PlaylistConflictPolicy>(
                          contentPadding: EdgeInsets.zero,
                          value: PlaylistConflictPolicy.merge,
                          title: Text(l10n.cloudBackupPlaylistMerge),
                        ),
                        RadioListTile<PlaylistConflictPolicy>(
                          contentPadding: EdgeInsets.zero,
                          value: PlaylistConflictPolicy.overwrite,
                          title: Text(l10n.cloudBackupPlaylistOverwrite),
                        ),
                        RadioListTile<PlaylistConflictPolicy>(
                          contentPadding: EdgeInsets.zero,
                          value: PlaylistConflictPolicy.copy,
                          title: Text(l10n.cloudBackupPlaylistCopy),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cloudBackupCancel),
        ),
        FilledButton(
          onPressed: !_anySelected
              ? null
              : () => Navigator.of(context).pop(
                  _RestoreChoice(
                    settings: _settings,
                    lyrics: _lyrics,
                    playlists: _playlists,
                    lyricsPolicy: _lyricsPolicy,
                    playlistPolicy: _playlistPolicy,
                  ),
                ),
          child: Text(l10n.cloudBackupRestoreConfirm),
        ),
      ],
    );
  }
}

class _RestoreResultDialog extends StatelessWidget {
  final BackupRestoreResult result;

  const _RestoreResultDialog({required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final lines = <String>[];
    if (result.settingsWritten > 0) {
      lines.add(l10n.cloudBackupRestoreSettingsSummary(result.settingsWritten));
    }
    if (result.lyricsAdded > 0 ||
        result.lyricsUpdated > 0 ||
        result.translationsWritten > 0) {
      lines.add(
        l10n.cloudBackupRestoreLyricsSummary(
          result.lyricsAdded,
          result.lyricsUpdated,
          result.lyricsUnchanged,
          result.translationsWritten,
        ),
      );
    }
    if (result.playlistsCreated > 0 ||
        result.playlistsUpdated > 0 ||
        result.playlistSongsAdded > 0 ||
        result.playlistSongsMissing > 0) {
      lines.add(
        l10n.cloudBackupRestorePlaylistsSummary(
          result.playlistsCreated,
          result.playlistsUpdated,
          result.playlistSongsAdded,
          result.playlistSongsMissing,
          result.playlistSongsAmbiguous,
        ),
      );
    }

    return AlertDialog(
      title: Text(l10n.cloudBackupRestoreDoneTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final line in lines) StepTileText(text: line),
              if (lines.isEmpty)
                Text(l10n.cloudBackupPreviewNoScope),
              if (result.settingsNeedsRestart)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    l10n.cloudBackupRestartNeeded,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              if (result.missingSamples.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.cloudBackupMissingSamples,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(result.missingSamples.join('\n')),
                    ],
                  ),
                ),
              if (result.ambiguousSamples.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.cloudBackupAmbiguousSamples,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(result.ambiguousSamples.join('\n')),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cloudBackupDone),
        ),
      ],
    );
  }
}

class StepTileText extends StatelessWidget {
  final String text;

  const StepTileText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text),
    );
  }
}
