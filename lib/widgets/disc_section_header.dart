import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../utils/layout_constants.dart';

/// 多碟专辑的碟分组小标题（`Disc 2` / `Disc 2/2`，走本地化文案）。
class DiscSectionHeader extends StatelessWidget {
  const DiscSectionHeader({
    super.key,
    required this.discNumber,
    this.discTotal,
    this.isFirst = false,
  });

  final int discNumber;

  /// 总碟数；大于 1 时标题显示为 `Disc 2/2` 形式。
  final int? discTotal;

  /// 是否为该列表中的第一个碟分组，用于收紧顶部间距。
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final total = discTotal;
    final label = (total != null && total > 1)
        ? l10n.discNumberLabelWithTotal(discNumber, total)
        : l10n.discNumberLabel(discNumber);

    return Align(
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: kSingleColumnContentMaxWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: isFirst ? 8 : 20,
            bottom: 8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.7),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Divider(
                height: 1,
                color: theme.dividerColor.withValues(alpha: 0.05),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
