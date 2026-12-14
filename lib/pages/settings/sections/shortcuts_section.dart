import 'dart:io';

import 'package:flutter/material.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/dialogs/shortcut_settings_dialog.dart';
import 'package:vynody/l10n/app_localizations.dart';
import '../widgets/settings_group_card.dart';
import '../widgets/settings_section_header.dart';

class ShortcutsSection extends StatelessWidget {
  const ShortcutsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isMobile = Platform.isAndroid || Platform.isIOS;
    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        SettingsSectionHeader(
          title: l10n.shortcutSettingsTitle,
          description: isMobile
              ? '${l10n.shortcutSettingsDescription} ${l10n.shortcutPhysicalKeyboardHint}'
              : l10n.shortcutSettingsDescription,
        ),
        SettingsGroupCard(
          title: l10n.shortcutSettingsTitle,
          icon: AppIcons.pick(AppIcons.keyboard, Icons.keyboard_rounded),
          children: [
            ListTile(
              leading: Icon(
                AppIcons.pick(AppIcons.keyboard, Icons.keyboard),
              ),
              title: Text(l10n.shortcutSettingsTitle),
              subtitle: Text(
                isMobile
                    ? '${l10n.shortcutSettingsDescription}\n${l10n.shortcutPhysicalKeyboardHint}'
                    : l10n.shortcutSettingsDescription,
              ),
              trailing: FilledButton.tonal(
                onPressed: () {
                  showShortcutSettingsDialog(context);
                },
                child: Text(l10n.edit),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
