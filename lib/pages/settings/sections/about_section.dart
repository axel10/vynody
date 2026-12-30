import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vynody/dialogs/upgrade_to_pro_dialog.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/main.dart' show performCleanExit;
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/update/app_update_provider.dart';
import 'package:vynody/player/update/app_update_service.dart';
import 'package:vynody/player/update/windows_update_controller.dart';
import 'package:vynody/utils/app_log.dart';
import 'package:vynody/utils/file_selector_helper.dart';
import 'package:vynody/widgets/pro/pro_badge.dart';
import '../widgets/settings_section_header.dart';
import 'windows_update_panel.dart';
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
      final version = await AppUpdateService.readCurrentAppVersion();
      if (mounted) {
        setState(() {
          _appVersion = version;
        });
      }
    } catch (_) {}
  }

  Future<void> _toggleIncludePrerelease(bool enabled) async {
    final notifier = ref.read(appUpdateProvider.notifier);
    if (!enabled) {
      await notifier.setIncludePrerelease(false);
      if (mounted && AppUpdateService.isPrereleaseVersion(_appVersion)) {
        final l10n = AppLocalizations.of(context)!;
        AppSnackBar.show(
          context,
          ref,
          SnackBar(content: Text(l10n.disablePrereleaseReturnToStableHint)),
        );
      }
      return;
    }

    if (!AppUpdateService.isPrereleaseVersion(_appVersion)) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final dialogL10n = AppLocalizations.of(dialogContext)!;
          return AlertDialog(
            title: Text(dialogL10n.enablePrereleaseDialogTitle),
            content: Text(dialogL10n.enablePrereleaseDialogContent),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(dialogL10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(dialogL10n.enablePrereleaseConfirm),
              ),
            ],
          );
        },
      );
      if (confirmed != true || !mounted) return;
    }

    await notifier.setIncludePrerelease(true);
  }

  Future<void> _launchReleaseUrl(String releaseUrl) async {
    final uri = usesWindowsUpdater &&
            !releaseUrl.startsWith('https://github.com/axel10/vynody/releases/')
        ? AppUpdateService.latestReleaseUri
        : Uri.tryParse(releaseUrl);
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
            if (usesWindowsUpdater) {
              return AlertDialog(
                scrollable: true,
                title: Text(
                  update.isPrerelease
                      ? dialogL10n.betaUpdateAvailableToast(update.version)
                      : dialogL10n.updateAvailableToast(update.version),
                ),
                content: SizedBox(
                  width: 420,
                  child: WindowsUpdatePanel(
                    onRestart: () => performCleanExit(restartForUpdate: true),
                    onOpenRelease: () => _launchReleaseUrl(update.releaseUrl),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(dialogL10n.close),
                  ),
                ],
              );
            }
            return AlertDialog(
              title: Row(
                children: [
                  Flexible(child: Text(dialogL10n.updateAvailable)),
                  if (update.isPrerelease) ...[
                    const SizedBox(width: 8),
                    _BetaTagPill(label: dialogL10n.betaReleaseBadge),
                  ],
                ],
              ),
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

  Future<void> _launchExternalUri(Uri uri, String label) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Failed to open $label: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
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
        _AboutHeroCard(
          appVersion: _appVersion,
          showProBadge: !AppChannel.isGitHubRelease,
        ),
        if (AppChannel.isGitHubRelease && availableUpdate != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _UpdateAvailableBanner(
              update: availableUpdate,
              currentVersion: _appVersion,
              onOpenRelease: () =>
                  _launchReleaseUrl(availableUpdate.releaseUrl),
              onIgnore: () => ref
                  .read(appUpdateProvider.notifier)
                  .ignoreVersion(availableUpdate.version),
            ),
          ),
        if (!AppChannel.isGitHubRelease)
          _AboutGroupCard(
            children: [
              Consumer(
                builder: (context, ref, _) {
                  final license = ref.watch(licenseStateProvider);
                  const proGold = Color(0xFFFFB300);
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        _AboutIconBadge(
                          size: 40,
                          borderRadius: 12,
                          backgroundColor: proGold.withValues(
                            alpha: isDark ? 0.18 : 0.12,
                          ),
                          child: Icon(
                            AppIcons.pick(
                              AppIcons.crown,
                              Icons.workspace_premium_rounded,
                            ),
                            size: 22,
                            color: proGold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                license.isInTrial
                                    ? l10n.proStatusTrialTitle(
                                        license.trialTotalDays,
                                      )
                                    : (license.isTrialExpired
                                          ? l10n.proStatusTrialExpiredTitle
                                          : l10n.proStatusActivatedTitle),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                license.isInTrial
                                    ? l10n.proSettingsTrialRemaining(
                                        license.trialDaysRemaining,
                                      )
                                    : (license.isTrialExpired
                                          ? l10n.proSettingsUpgradePrompt
                                          : l10n.proSettingsLifetimeNotice),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonal(
                          onPressed: () => showUpgradeToProDialog(context),
                          child: Text(
                            license.isTrialExpired
                                ? l10n.proSettingsUpgrade
                                : l10n.proSettingsView,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        _AboutGroupCard(
          children: [
            _AboutActionTile(
              icon: AppIcons.pick(
                AppIcons.download,
                Icons.system_update_alt_rounded,
              ),
              iconBackgroundColor: colorScheme.primary.withValues(
                alpha: isDark ? 0.16 : 0.10,
              ),
              iconColor: colorScheme.primary,
              isLoading: updateState.isChecking,
              title: l10n.checkForUpdates,
              subtitle: _appVersion.isNotEmpty ? 'v$_appVersion' : null,
              onTap: updateState.isChecking ? null : _checkForUpdates,
            ),
            if (AppChannel.isGitHubRelease) ...[
              const Divider(height: 1, indent: 64),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                secondary: _AboutIconBadge(
                  backgroundColor: colorScheme.primary.withValues(
                    alpha: isDark ? 0.16 : 0.10,
                  ),
                  child: Icon(
                    AppIcons.pick(
                      AppIcons.bell,
                      Icons.notifications_outlined,
                    ),
                    size: 18,
                    color: colorScheme.primary,
                  ),
                ),
                title: Text(l10n.autoCheckUpdatesTitle),
                subtitle: Text(l10n.autoCheckUpdatesDescription),
                value: updateState.autoCheckEnabled,
                onChanged: (value) {
                  ref
                      .read(appUpdateProvider.notifier)
                      .setAutoCheckEnabled(value);
                },
              ),
              const Divider(height: 1, indent: 64),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                secondary: _AboutIconBadge(
                  backgroundColor: colorScheme.tertiary.withValues(
                    alpha: isDark ? 0.16 : 0.10,
                  ),
                  child: Icon(
                    Icons.science_outlined,
                    size: 18,
                    color: colorScheme.tertiary,
                  ),
                ),
                title: Text(l10n.includePrereleaseUpdatesTitle),
                subtitle: Text(l10n.includePrereleaseUpdatesDescription),
                value: updateState.includePrerelease,
                onChanged: _toggleIncludePrerelease,
              ),
            ],
            const Divider(height: 1, indent: 64),
            _AboutActionTile(
              icon: AppIcons.pick(
                AppIcons.fileText,
                Icons.description_outlined,
              ),
              iconBackgroundColor: colorScheme.secondary.withValues(
                alpha: isDark ? 0.16 : 0.10,
              ),
              iconColor: colorScheme.secondary,
              isLoading: _isExportingLogs,
              title: l10n.exportLogs,
              onTap: _isExportingLogs ? null : _exportLogs,
            ),
          ],
        ),
        if (AppChannel.isGitHubRelease)
          _AboutGroupCard(
            children: [
              _AboutActionTile(
                icon: AppIcons.pick(AppIcons.code, Icons.code_rounded),
                iconBackgroundColor: colorScheme.onSurface.withValues(
                  alpha: isDark ? 0.10 : 0.06,
                ),
                iconColor: colorScheme.onSurface,
                title: 'GitHub',
                subtitle: 'github.com/axel10/vynody',
                onTap: () => _launchExternalUri(
                  Uri.parse('https://github.com/axel10/vynody'),
                  'GitHub',
                ),
              ),
              const Divider(height: 1, indent: 64),
              _AboutActionTile(
                icon: AppIcons.pick(
                  AppIcons.favoriteActive,
                  Icons.favorite_rounded,
                ),
                iconBackgroundColor: const Color(
                  0xFFE91E63,
                ).withValues(alpha: isDark ? 0.18 : 0.10),
                iconColor: const Color(0xFFE91E63),
                title: l10n.supportOnAfdian,
                subtitle: 'afdian.com/a/vynody',
                onTap: () => _launchExternalUri(
                  Uri.parse('https://afdian.com/a/vynody'),
                  'Afdian',
                ),
              ),
            ],
          ),
        if (_isAppleStore && _icpRecordNumber.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Center(
              child: InkWell(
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
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    'ICP备案号：$_icpRecordNumber',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.8,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Hero brand showcase displaying the app icon, name, Pro badge, and version pill.
class _AboutHeroCard extends StatelessWidget {
  const _AboutHeroCard({
    required this.appVersion,
    required this.showProBadge,
  });

  final String appVersion;
  final bool showProBadge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return _AboutGroupCard(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.35,
              colors: [
                colorScheme.primary.withValues(alpha: isDark ? 0.12 : 0.06),
                Colors.transparent,
              ],
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.12)
                        : Colors.black.withValues(alpha: 0.08),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.35 : 0.10,
                      ),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: colorScheme.primary.withValues(
                        alpha: isDark ? 0.18 : 0.12,
                      ),
                      blurRadius: 24,
                      spreadRadius: -2,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: Image.asset(
                    'assets/images/logo-apple.png',
                    width: 84,
                    height: 84,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Vynody',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (showProBadge) ...[
                    const SizedBox(width: 8),
                    const ProBadge(alwaysShow: true),
                  ],
                ],
              ),
              if (appVersion.isNotEmpty) ...[
                const SizedBox(height: 8),
                Builder(
                  builder: (context) {
                    final isPrerelease = AppUpdateService.isPrereleaseVersion(
                      appVersion,
                    );
                    final pillColor = isPrerelease
                        ? colorScheme.tertiary
                        : colorScheme.primary;
                    final l10n = AppLocalizations.of(context)!;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: pillColor.withValues(
                          alpha: isDark ? 0.16 : 0.10,
                        ),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: pillColor.withValues(
                            alpha: isDark ? 0.28 : 0.18,
                          ),
                        ),
                      ),
                      child: Text(
                        isPrerelease
                            ? 'v$appVersion · ${l10n.betaReleaseBadge}'
                            : 'v$appVersion',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: pillColor,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Card container matching Vynody's Material 3 settings group surface tokens.
class _AboutGroupCard extends StatelessWidget {
  const _AboutGroupCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

/// Rounded icon container used across About list tiles and status badges.
class _AboutIconBadge extends StatelessWidget {
  const _AboutIconBadge({
    required this.backgroundColor,
    required this.child,
    this.size = 36,
    this.borderRadius = 10,
  });

  final Color backgroundColor;
  final Widget child;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

/// Interactive settings-style row with a tinted leading icon badge and chevron.
class _AboutActionTile extends StatelessWidget {
  const _AboutActionTile({
    required this.icon,
    required this.iconBackgroundColor,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.isLoading = false,
    this.onTap,
  });

  final IconData icon;
  final Color iconBackgroundColor;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: _AboutIconBadge(
        backgroundColor: iconBackgroundColor,
        child: isLoading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: iconColor,
                ),
              )
            : Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(title),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            )
          : null,
      trailing: Icon(
        AppIcons.pick(AppIcons.chevronRight, Icons.chevron_right_rounded),
        size: 18,
        color: colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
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
        borderRadius: BorderRadius.circular(16),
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
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${l10n.updateAvailable} · v${update.version}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (update.isPrerelease) ...[
                      const SizedBox(width: 8),
                      _BetaTagPill(label: l10n.betaReleaseBadge),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (currentVersion.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              usesWindowsUpdater
                  ? '${l10n.currentVersion} v$currentVersion'
                  : l10n.updateAvailableBannerSubtitle(currentVersion),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 10),
          if (usesWindowsUpdater)
            WindowsUpdatePanel(
              onRestart: () => performCleanExit(restartForUpdate: true),
              onOpenRelease: onOpenRelease,
              onIgnore: onIgnore,
            )
          else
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

class _BetaTagPill extends StatelessWidget {
  const _BetaTagPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.tertiary.withValues(alpha: isDark ? 0.22 : 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colorScheme.tertiary.withValues(alpha: isDark ? 0.36 : 0.24),
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: colorScheme.tertiary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
