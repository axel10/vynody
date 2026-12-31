import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/update/app_update_provider.dart';
import 'package:vynody/player/update/windows_update_controller.dart';

/// Shared by the startup banner and the result of a manual check.
class WindowsUpdatePanel extends ConsumerWidget {
  const WindowsUpdatePanel({
    super.key,
    required this.onRestart,
    required this.onOpenRelease,
    this.onIgnore,
  });

  final VoidCallback onRestart;
  final VoidCallback onOpenRelease;
  final VoidCallback? onIgnore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncState = ref.watch(windowsUpdateProvider);
    final controller = ref.read(windowsUpdateProvider.notifier);
    final state = asyncState.asData?.value;
    final phase = state?.phase;
    final release = ref.watch(
      appUpdateProvider.select((s) => s.availableUpdate?.windows),
    );
    final chinese = Localizations.localeOf(context).languageCode == 'zh';
    final notes = (chinese ? release?.zh : release?.en) ?? '';
    final canDownload = state?.asset != null;
    final busy = asyncState.isLoading || phase == UpdatePhase.starting;
    final colorScheme = Theme.of(context).colorScheme;
    final linkStyle = TextButton.styleFrom(
      foregroundColor: colorScheme.secondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (notes.isNotEmpty) ...[
          Text(l10n.updateNotes, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 160),
            child: SingleChildScrollView(
              primary: false,
              child: Text(notes, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (busy)
          const LinearProgressIndicator()
        else if (!canDownload)
          Text(l10n.updateUnavailable)
        else if (phase == UpdatePhase.failed)
          Text(
            l10n.updateAttemptFailed,
            style: TextStyle(color: colorScheme.error),
          )
        else if (phase == UpdatePhase.downloading) ...[
          Text('${l10n.downloadingTab} · ${(state!.progress * 100).floor()}%'),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: state.progress),
        ] else if (phase == UpdatePhase.ready)
          Text(l10n.updateReady)
        else if (phase == UpdatePhase.scheduled)
          Text(l10n.updateScheduled),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            if (asyncState.hasError && !busy)
              FilledButton.tonal(
                onPressed: () => ref.invalidate(windowsUpdateProvider),
                child: Text(l10n.retry),
              ),
            if (canDownload && !busy) ...[
              if (phase == UpdatePhase.idle || phase == UpdatePhase.failed)
                FilledButton(
                  onPressed: controller.download,
                  child: Text(
                    phase == UpdatePhase.failed ? l10n.retry : l10n.updateNow,
                  ),
                ),
              if (phase == UpdatePhase.ready || phase == UpdatePhase.scheduled)
                FilledButton(
                  onPressed: onRestart,
                  child: Text(l10n.updateRestartNow),
                ),
              if (phase == UpdatePhase.ready)
                FilledButton.tonal(
                  onPressed: controller.schedule,
                  child: Text(l10n.updateOnExit),
                ),
              if (phase == UpdatePhase.downloading ||
                  phase == UpdatePhase.scheduled)
                TextButton(
                  style: linkStyle,
                  onPressed: controller.cancel,
                  child: Text(l10n.cancel),
                ),
            ],
            TextButton(
              style: linkStyle,
              onPressed: onOpenRelease,
              child: Text(l10n.openRelease),
            ),
            if (onIgnore != null &&
                (phase == UpdatePhase.idle ||
                    phase == UpdatePhase.failed ||
                    !canDownload))
              TextButton(
                style: linkStyle,
                onPressed: onIgnore,
                child: Text(l10n.ignoreThisVersion),
              ),
          ],
        ),
      ],
    );
  }
}
