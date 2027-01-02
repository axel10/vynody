import 'package:flutter/material.dart';

import 'package:vynody/utils/app_icons.dart';
class SettingsDropdownOption<T> {
  final T value;
  final String label;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;

  const SettingsDropdownOption({
    required this.value,
    required this.label,
    this.leading,
    this.trailing,
    this.enabled = true,
  });
}

class SettingsDropdownTile<T> extends StatefulWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? leading;
  final T value;
  final List<SettingsDropdownOption<T>> options;
  final ValueChanged<T?>? onChanged;
  final bool enabled;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? titleStyle;

  const SettingsDropdownTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    required this.value,
    required this.options,
    required this.onChanged,
    this.enabled = true,
    this.contentPadding,
    this.titleStyle,
  });

  @override
  State<SettingsDropdownTile<T>> createState() => _SettingsDropdownTileState<T>();
}

class _SettingsDropdownTileState<T> extends State<SettingsDropdownTile<T>> {
  final GlobalKey<PopupMenuButtonState<T>> _menuKey =
      GlobalKey<PopupMenuButtonState<T>>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEffectiveEnabled = widget.enabled && widget.onChanged != null;

    SettingsDropdownOption<T>? selectedOption;
    for (final opt in widget.options) {
      if (opt.value == widget.value) {
        selectedOption = opt;
        break;
      }
    }
    selectedOption ??= widget.options.isNotEmpty ? widget.options.first : null;

    final sub = widget.subtitle;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDropdownWidth = (constraints.maxWidth * 0.44).clamp(120.0, 260.0);
        return ListTile(
          contentPadding: widget.contentPadding ??
              const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: widget.leading ?? (widget.icon != null ? Icon(widget.icon) : null),
          onTap: isEffectiveEnabled
              ? () => _menuKey.currentState?.showButtonMenu()
              : null,
          title: Text(
            widget.title,
            style: widget.titleStyle ??
                theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
          subtitle: (sub != null && sub.isNotEmpty)
              ? Text(
                  sub,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              : null,
          trailing: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxDropdownWidth),
            child: PopupMenuButton<T>(
              key: _menuKey,
              enabled: isEffectiveEnabled,
              onSelected: isEffectiveEnabled ? widget.onChanged : null,
              itemBuilder: (context) => widget.options.map((opt) {
                final isSelected = opt.value == widget.value;
                return PopupMenuItem<T>(
                  value: opt.value,
                  enabled: opt.enabled,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (opt.leading != null) ...[
                        opt.leading!,
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          opt.label,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            color: isSelected ? colorScheme.primary : null,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (opt.trailing != null) ...[
                        const SizedBox(width: 8),
                        opt.trailing!,
                      ],
                      if (isSelected) ...[
                        const SizedBox(width: 12),
                        Icon(
                          AppIcons.pick(AppIcons.check, Icons.check_rounded),
                          size: 18,
                          color: colorScheme.primary,
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isEffectiveEnabled
                      ? colorScheme.surfaceContainerHigh
                      : colorScheme.surfaceContainerHigh.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selectedOption?.leading != null) ...[
                      selectedOption!.leading!,
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        selectedOption?.label ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isEffectiveEnabled
                              ? colorScheme.onSurface
                              : colorScheme.onSurface.withValues(alpha: 0.38),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (selectedOption?.trailing != null) ...[
                      const SizedBox(width: 6),
                      selectedOption!.trailing!,
                    ],
                    const SizedBox(width: 6),
                    Icon(
                      AppIcons.pick(AppIcons.arrowsOut, Icons.unfold_more_rounded),
                      size: 18,
                      color: isEffectiveEnabled
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.onSurface.withValues(alpha: 0.38),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
