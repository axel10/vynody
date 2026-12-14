import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vynody/dialogs/upgrade_to_pro_dialog.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/update/app_update_provider.dart';
import 'package:vynody/player/update/app_update_service.dart';
import 'package:vynody/utils/app_log.dart';
import 'package:vynody/utils/file_selector_helper.dart';
import 'package:vynody/widgets/pro/pro_badge.dart';
import '../widgets/settings_group_card.dart';
import '../widgets/settings_section_header.dart';
import 'package:vynody/utils/app_snack_bar.dart';

import 'package:vynody/utils/app_icons.dart';
class AboutSection extends ConsumerStatefulWidget {
  const AboutSection({super.key, @visibleForTesting this.isAppleStoreOverride});

  @visibleForTesting
  final bool? isAppleStoreOverride;

  @override
  ConsumerState<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends ConsumerState<AboutSection> {
  String _appVersion = '';
  bool _isExportingLogs = false;

  static const String _appStoreId = String.fromEnvironment(
    'APP_STORE_ID',
    defaultValue: '6799339894',
  );

  static const String _icpRecordNumber = String.fromEnvironment(
    'ICP_RECORD_NO',
    defaultValue: '闽ICP备2026047128号-1A',
  );

  static final Uri _miitBeianUri = Uri.parse('https://beian.miit.gov.cn/');

  bool get _isAppleStore =>
      widget.isAppleStoreOverride ??
      (Platform.isIOS || (Platform.isMacOS && AppChannel.isStoreRelease));

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _appVersion = packageInfo.version;
        });
      }
    } catch (_) {}
  }

  Future<void> _launchReleaseUrl(String releaseUrl) async {
    final uri = Uri.tryParse(releaseUrl);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Failed to open release page: $e');
    }
  }

  Future<void> _checkForUpdates() async {
    if (_isAppleStore) {
      final storeUri = Uri.parse('https://apps.apple.com/app/id$_appStoreId');
      try {
        if (await canLaunchUrl(storeUri)) {
          await launchUrl(storeUri, mode: LaunchMode.externalApplication);
        }
      } catch (e) {
        debugPrint('Failed to open App Store: $e');
      }
      return;
    }

    if (Platform.isWindows && AppChannel.isStoreRelease) {
      final storeUri = Uri.parse(
        'ms-windows-store://pdp/?productid=${ProConfig.msStoreProductId}',
      );
      try {
        if (await canLaunchUrl(storeUri)) {
          await launchUrl(storeUri, mode: LaunchMode.externalApplication);
        } else {
          final webUri = Uri.parse(
            'https://apps.microsoft.com/detail/${ProConfig.msStoreProductId}',
          );
          if (await canLaunchUrl(webUri)) {
            await launchUrl(webUri, mode: LaunchMode.externalApplication);
          }
        }
      } catch (e) {
        debugPrint('Failed to open Microsoft Store: $e');
      }
      return;
    }

    final result = await ref.read(appUpdateProvider.notifier).checkManually();
    if (!mounted || result.skipped) return;

    final l10n = AppLocalizations.of(context)!;
    switch (result.status) {
      case AppUpdateCheckStatus.upToDate:
        AppSnackBar.show(
          context,
          ref,
          SnackBar(content: Text(l10n.alreadyLatestVersion)),
        );
      case AppUpdateCheckStatus.available:
        final update = result.update;
        if (update == null) return;
        await showDialog<void>(
          context: context,
          builder: (dialogContext) {
            final dialogL10n = AppLocalizations.of(dialogContext)!;
            return AlertDialog(
              title: Text(dialogL10n.updateAvailable),
              content: Text(dialogL10n.newVersionAvailable(update.version)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(dialogL10n.cancel),
                ),
                FilledButton(
                  onPressed: () async {
                    Navigator.of(dialogContext).pop();
                    await _launchReleaseUrl(update.releaseUrl);
                  },
                  child: Text(dialogL10n.openRelease),
                ),
              ],
            );
          },
        );
      case AppUpdateCheckStatus.failed:
        AppSnackBar.show(
          context,
          ref,
          SnackBar(content: Text(l10n.checkUpdateFailedNetwork)),
        );
      case AppUpdateCheckStatus.idle:
      case AppUpdateCheckStatus.checking:
        break;
    }
  }

  Future<void> _exportLogs() async {
    if (_isExportingLogs) return;

    final logPath = AppLog.logFilePath;
    if (logPath == null) {
      if (mounted) {
        AppSnackBar.show(
          context,
          null,
          SnackBar(content: Text(AppLocalizations.of(context)!.noLogFileFound)),
        );
      }
      return;
    }

    final logFile = File(logPath);
    if (!await logFile.exists()) {
      if (mounted) {
        AppSnackBar.show(
          context,
          null,
          SnackBar(content: Text(AppLocalizations.of(context)!.noLogFileFound)),
        );
      }
      return;
    }

    setState(() {
      _isExportingLogs = true;
    });

    try {
      await AppLog.logDeviceInfo();
      await AppLog.flush();

      final bytes = await logFile.readAsBytes();
      final suggestedName = 'vynody_${DateTime.now().millisecondsSinceEpoch}.log';
      final path = await FileSelectorHelper.saveFile(
        suggestedName: suggestedName,
        label: 'Log',
        extensions: const ['log'],
        dialogTitle: 'Export Logs',
        bytes: bytes,
      );

      if (path != null) {
        if (mounted) {
          AppSnackBar.show(
            context,
            null,
            SnackBar(
              content: Text(AppLocalizations.of(context)!.exportLogsSuccess),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.show(
          context,
          null,
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context)!.exportLogsFailed}: $e',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExportingLogs = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final updateState = AppChannel.isGitHubRelease
        ? ref.watch(appUpdateProvider)
        : const AppUpdateState();
    final availableUpdate = updateState.availableUpdate;

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        SettingsSectionHeader(
          title: l10n.about,
          description: l10n.aboutSectionDescription,
        ),
        SettingsGroupCard(
          title: l10n.about,
          icon: AppIcons.pick(AppIcons.info, Icons.info_outline_rounded),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Vynody ${_appVersion.isEmpty ? "" : "v$_appVersion"}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (!AppChannel.isGitHubRelease) ...[
                        const SizedBox(width: 8),
                        const ProBadge(alwaysShow: true),
                      ],
                    ],
                  ),
                  if (!AppChannel.isGitHubRelease) ...[
                    const SizedBox(height: 12),
                    Consumer(
                      builder: (context, ref, _) {
                        final license = ref.watch(licenseStateProvider);
                        final isDark = Theme.of(context).brightness == Brightness.dark;
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.black.withValues(alpha: 0.03),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.black.withValues(alpha: 0.06),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                AppIcons.pick(AppIcons.crown, Icons.workspace_premium_rounded),
                                size: 22,
                                color: Color(0xFFFFB300),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      license.isInTrial
                                          ? l10n.proStatusTrialTitle(license.trialTotalDays)
                                          : (license.isTrialExpired
                                              ? l10n.proStatusTrialExpiredTitle
                                              : l10n.proStatusActivatedTitle),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      license.isInTrial
                                          ? l10n.proSettingsTrialRemaining(license.trialDaysRemaining)
                                          : (license.isTrialExpired
                                              ? l10n.proSettingsUpgradePrompt
                                              : l10n.proSettingsLifetimeNotice),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark ? Colors.white60 : Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => showUpgradeToProDialog(context),
                                icon: Icon(AppIcons.pick(AppIcons.info, Icons.info_outline), size: 16),
                                label: Text(
                                  license.isTrialExpired ? l10n.proSettingsUpgrade : l10n.proSettingsView,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                  if (AppChannel.isGitHubRelease) ...[
                    if (availableUpdate != null) ...[
                      const SizedBox(height: 12),
                      _UpdateAvailableBanner(
                        update: availableUpdate,
                        currentVersion: _appVersion,
                        onOpenRelease: () =>
                            _launchReleaseUrl(availableUpdate.releaseUrl),
                        onIgnore: () => ref
                            .read(appUpdateProvider.notifier)
                            .ignoreVersion(availableUpdate.version),
                      ),
                    ],
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final uri = Uri.parse('https://github.com/axel10/vynody');
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      },
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          'https://github.com/axel10/vynody',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.8),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: () async {
                        final uri = Uri.parse('https://afdian.com/a/vynody');
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AppIcons.pick(AppIcons.favoriteActive, Icons.favorite_rounded),
                              size: 14,
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.8),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.supportOnAfdian,
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.8),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed:
                            updateState.isChecking ? null : _checkForUpdates,
                        icon: updateState.isChecking
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Icon(AppIcons.pick(AppIcons.download, Icons.system_update_alt_rounded)),
                        label: Text(l10n.checkForUpdates),
                      ),
                      TextButton.icon(
                        onPressed: _isExportingLogs ? null : _exportLogs,
                        icon: _isExportingLogs
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Icon(AppIcons.pick(AppIcons.fileText, Icons.description_outlined), size: 18),
                        label: Text(l10n.exportLogs),
                      ),
                    ],
                  ),
                  if (_isAppleStore && _icpRecordNumber.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        try {
                          if (await canLaunchUrl(_miitBeianUri)) {
                            await launchUrl(
                              _miitBeianUri,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        } catch (e) {
                          debugPrint('Failed to open MIIT ICP portal: $e');
                        }
                      },
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          'ICP备案号：$_icpRecordNumber',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.white54
                                : Colors.black54,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (AppChannel.isGitHubRelease) ...[
              const Divider(height: 1),
              SwitchListTile(
                title: Text(l10n.autoCheckUpdatesTitle),
                subtitle: Text(l10n.autoCheckUpdatesDescription),
                value: updateState.autoCheckEnabled,
                onChanged: (value) {
                  ref
                      .read(appUpdateProvider.notifier)
                      .setAutoCheckEnabled(value);
                },
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _UpdateAvailableBanner extends StatelessWidget {
  const _UpdateAvailableBanner({
    required this.update,
    required this.currentVersion,
    required this.onOpenRelease,
    required this.onIgnore,
  });

  final AppUpdateInfo update;
  final String currentVersion;
  final VoidCallback onOpenRelease;
  final VoidCallback onIgnore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: isDark ? 0.30 : 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.pick(AppIcons.bell, Icons.new_releases_rounded),
                size: 20,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${l10n.updateAvailable} · v${update.version}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (currentVersion.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              l10n.updateAvailableBannerSubtitle(currentVersion),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton.tonal(
                onPressed: onOpenRelease,
                child: Text(l10n.openRelease),
              ),
              TextButton(
                onPressed: onIgnore,
                child: Text(l10n.ignoreThisVersion),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
