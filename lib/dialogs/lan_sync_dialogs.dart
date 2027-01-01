import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/sharing/lan_sync_history.dart';
import 'package:vynody/player/sharing/lan_sync_models.dart';
import 'package:vynody/player/sharing/lan_sync_progress.dart';

/// 进度对话框当前是否开着。
///
/// 从 `showDialog` 到路由真正销毁（`dispose`）全程为 true。**不能**用
/// `showDialog().whenComplete` 清零：那个 future 是路由的 `popped`，在
/// `didPop` 那一刻就完成（`Route.didPop` → `didComplete`），退场动画还没跑完。
/// 标志一清，下面那条「自己退栈」的 post-frame 就会再 pop 一次。
bool _progressDialogOpen = false;

/// 已经请求关闭（任务结束 / 失败 / 取消），但路由可能还没铺开。
///
/// 同步失败得比 `showDialog` 铺开还快时（比如同设备互斥直接抛
/// `LanSyncBusyException`），`hide` 会先于路由入栈执行。所以关闭只置标志，
/// 路由晚到就由它自己的 build 兜底退出。
bool _hideRequested = false;

/// 进度对话框**自己那条**路由的句柄。
///
/// 关闭只能按这条路由的身份退栈：`Navigator.pop()` 弹的是导航器的**栈顶**，
/// 不保证是它自己。同步收尾时栈顶常常已经换人（结果卡片、确认框的退场动画），
/// pop 出去就把主页面弹掉了 —— 表现就是整页下滑然后白屏、返回键直接退到后台。
ModalRoute<dynamic>? _dialogRoute;

/// 退掉一条指定路由。
///
/// - 它就是栈顶：走正常 `pop()`，带退场动画。
/// - 上面还压着别的路由：`removeRoute` 按身份摘掉自己，绝不动栈顶。
/// - 已经在退场（`isActive` 为假）：什么都不做 —— 重复 pop 会连带弹掉页面。
void _dismissRoute(ModalRoute<dynamic>? route) {
  if (route == null || !route.isActive) return;
  final navigator = route.navigator;
  if (navigator == null) return;
  if (route.isCurrent) {
    navigator.pop();
  } else {
    navigator.removeRoute(route);
  }
}

/// 打开进度对话框。已经开着就不重复开。
///
/// 这里不用 `showDialog().then()` 串起任务，是因为任务本身在调用方手里：
/// 对话框只是这块屏幕上的一个「正在做什么」的显示器，任务结束由调用方摘掉它。
void showLanSyncProgressDialog(BuildContext context) {
  final existing = _dialogRoute;
  // `_progressDialogOpen` 现在要等路由销毁才清零，所以「已经退栈、正在跑退场
  // 动画」这一小段不能算作开着 —— 否则连着两次同步时，第二次的进度框会被
  // 上一个对话框的残余状态挡掉。
  if (_progressDialogOpen && (existing == null || existing.isActive)) return;
  _progressDialogOpen = true;
  _hideRequested = false;
  _dialogRoute = null;
  showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (_) => const _LanSyncProgressDialog(),
  );
}

/// 关闭进度对话框。找不到可退的路由时静默 — 用户可能已经切到别的页面，
/// 或者整个导航树正在被销毁（退出应用），这时不该抛异常打断同步收尾。
void hideLanSyncProgressDialog() {
  if (!_progressDialogOpen) return;
  _hideRequested = true;
  _dismissRoute(_dialogRoute);
}

bool get isLanSyncProgressDialogOpen => _progressDialogOpen;

class _LanSyncProgressDialog extends ConsumerStatefulWidget {
  const _LanSyncProgressDialog();

  @override
  ConsumerState<_LanSyncProgressDialog> createState() =>
      _LanSyncProgressDialogState();
}

class _LanSyncProgressDialogState
    extends ConsumerState<_LanSyncProgressDialog> {
  /// 本对话框的路由。关闭一律按这个句柄退栈，不碰栈顶。
  ModalRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == null) return;
    _route = route;
    _dialogRoute = route;
  }

  @override
  void dispose() {
    // 路由真正销毁（退场动画跑完、overlay 项被移除）才算关闭完成。
    // 在这里清标志而不是 `showDialog().whenComplete`，是因为后者在 `didPop`
    // 那一刻就触发 —— 那时本 widget 还挂在树上，build 里排的自退栈会再 pop
    // 一次，弹掉的就是下面的主页面。
    if (identical(_dialogRoute, _route)) {
      _dialogRoute = null;
      _progressDialogOpen = false;
      _hideRequested = false;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final progress = ref.watch(lanSyncProgressProvider);

    // 关闭已请求 / 任务已经结束但对话框才刚铺开：自己退栈。
    // 不这么做的话，「同步失败得比弹窗还快」会留下一个关不掉的模态框。
    //
    // `_dismissRoute` 会先确认这条路由还是活的且仍是栈顶 —— pop 是幂等的
    // 那是错觉，重复调用弹掉的是别人的路由。
    if (_hideRequested || progress == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _hideRequested = true;
        _dismissRoute(_route);
      });
    }

    final stage = progress?.stage ?? LanSyncStage.preparing;
    final fraction = progress?.fraction;

    final String deviceName = progress?.deviceName ?? '';
    final Object title = deviceName.isEmpty
        ? l10n.lanSyncProgressTransferring
        : (progress?.direction == LanSyncDirection.incoming
              ? l10n.lanSyncReceivingFrom(deviceName)
              : l10n.lanSyncSendingTo(deviceName));

    final String stageText = switch (stage) {
      LanSyncStage.preparing => l10n.lanSyncProgressPreparing,
      LanSyncStage.transferring => l10n.lanSyncProgressTransferring,
      LanSyncStage.importing => l10n.lanSyncProgressImporting,
      LanSyncStage.ingesting => l10n.lanSyncProgressIngesting,
    };

    return PopScope(
      // 系统返回键不能关：中途退出去只剩一个「同步中」的僵尸状态。
      canPop: false,
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                '$title',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    stageText,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (progress != null && progress.bytesTotal > 0)
                  Text(
                    '${(progress.bytesProcessed / (1024 * 1024)).toStringAsFixed(1)} / ${(progress.bytesTotal / (1024 * 1024)).toStringAsFixed(1)} MB',
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 13,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  )
                else if (progress != null && progress.total > 0)
                  Text(
                    l10n.lanSyncProgressCount(
                      progress.processed,
                      progress.total,
                    ),
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 13,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: fraction,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: theme.colorScheme.primary,
                minHeight: 6,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: (progress?.cancelRequested ?? false)
                ? null
                : () => ref
                      .read(lanSyncProgressProvider.notifier)
                      .requestCancel(),
            child: Text(
              (progress?.cancelRequested ?? false)
                  ? l10n.lanSyncCancelling
                  : l10n.lanSyncCancel,
            ),
          ),
        ],
      ),
    );
  }
}

/// 把回执压成一句人话。
///
/// SnackBar、「最近一次同步」卡片、结果卡片标题都用它 —— 此前这段映射写在
/// main_layout 的 `ref.listen` 里，要在别处展示就得复制一份 switch。
String lanSyncReceiptSummary(AppLocalizations l10n, LanSyncReceipt receipt) {
  final String text;
  switch ((receipt.kind, receipt.direction)) {
    case (LanSyncKind.lyrics, LanSyncDirection.incoming):
      text = l10n.lanSyncLyricsReceived(
        receipt.added,
        receipt.updated,
        receipt.skipped,
      );
    case (LanSyncKind.lyrics, LanSyncDirection.outgoing):
      text = l10n.lanSyncLyricsSent(receipt.added);
    case (LanSyncKind.playlists, LanSyncDirection.incoming):
      text = receipt.missing > 0
          ? l10n.lanSyncPlaylistsReceivedPartial(
              receipt.containers,
              receipt.added,
              receipt.missing,
            )
          : l10n.lanSyncPlaylistsReceived(receipt.containers, receipt.added);
    case (LanSyncKind.playlists, LanSyncDirection.outgoing):
      text = l10n.lanSyncPlaylistsSent(receipt.containers, receipt.added);
    case (LanSyncKind.metadata, LanSyncDirection.incoming):
      text = l10n.lanSyncMetadataReceived(
        receipt.added,
        receipt.updated,
        receipt.skipped,
      );
    case (LanSyncKind.metadata, LanSyncDirection.outgoing):
      text = l10n.lanSyncMetadataSent(
        receipt.added,
        receipt.updated,
        receipt.skipped,
      );
  }

  // 命中多首本地歌（同名不同版本 / 重复目录）时单独提一句，用户才知道结果
  // 不完全确定，而不是以为「导入 N 首」就是 N 首准确的歌。
  final parts = <String>[text];
  if (receipt.ambiguous > 0) {
    parts.add(l10n.lanSyncPlaylistsAmbiguous(receipt.ambiguous));
  }
  if (receipt.failed > 0) {
    parts.add(l10n.lanSyncResultFailedCount(receipt.failed));
  }
  return parts.join('\n');
}

/// 统一结果卡片。
///
/// 统计口径固定为「新增 / 更新 / 跳过 / 未匹配 / 多候选」五项，不再按链路各写
/// 一套文案 —— 之前歌词用 matched/overwritten/skipped，歌单用
/// imported_playlists/imported_songs/missing_songs，同一个概念三个名字。
Future<void> showLanSyncResultDialog(
  BuildContext context,
  LanSyncReceipt receipt,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => _LanSyncResultDialog(receipt: receipt),
  );
}

class _LanSyncResultDialog extends StatelessWidget {
  const _LanSyncResultDialog({required this.receipt});

  final LanSyncReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final rows = <({String label, int value})>[
      if (receipt.kind == LanSyncKind.playlists)
        (label: l10n.lanSyncResultPlaylists, value: receipt.containers),
      (label: l10n.lanSyncResultAdded, value: receipt.added),
      (label: l10n.lanSyncResultUpdated, value: receipt.updated),
      (label: l10n.lanSyncResultSkipped, value: receipt.skipped),
      if (receipt.missing > 0)
        (label: l10n.lanSyncResultMissing, value: receipt.missing),
      if (receipt.ambiguous > 0)
        (label: l10n.lanSyncResultAmbiguous, value: receipt.ambiguous),
      if (receipt.failed > 0)
        (label: l10n.lanSyncResultFailed, value: receipt.failed),
    ];

    String scopeLabel(String key) => switch (key) {
      'lyrics' => l10n.metadataSyncScopeLyrics,
      'palettes' => l10n.metadataSyncScopePalettes,
      'customArtwork' => l10n.metadataSyncScopeArtwork,
      'videoCover' => l10n.metadataSyncScopeVideoCover,
      _ => key,
    };

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        l10n.lanSyncResultTitle,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (receipt.deviceName != null && receipt.deviceName!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    receipt.deviceName!,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (receipt.kind == LanSyncKind.metadata &&
                  receipt.scopeResults.isNotEmpty) ...[
                for (final entry in receipt.scopeResults.entries) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 2),
                    child: Text(
                      scopeLabel(entry.key),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  Text(
                    l10n.lanSyncScopeBreakdown(
                      entry.value.added,
                      entry.value.updated,
                      entry.value.skipped,
                      entry.value.missing,
                      entry.value.ambiguous,
                      entry.value.failed,
                    ),
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (entry.value.failedSamples.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: _SampleList(
                        title: l10n.lanSyncResultFailed,
                        total: entry.value.failed,
                        samples: entry.value.failedSamples,
                      ),
                    ),
                ],
                const Divider(height: 16),
              ] else
                for (final row in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          row.label,
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        '${row.value}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              if (receipt.missingSamples.isNotEmpty) ...[
                const SizedBox(height: 14),
                _SampleList(
                  title: l10n.lanSyncResultMissing,
                  total: receipt.missing,
                  samples: receipt.missingSamples,
                ),
              ],
              if (receipt.ambiguousSamples.isNotEmpty) ...[
                const SizedBox(height: 10),
                _SampleList(
                  title: l10n.lanSyncResultAmbiguous,
                  total: receipt.ambiguous,
                  samples: receipt.ambiguousSamples,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context)!.done),
        ),
      ],
    );
  }
}

/// 明细样本。
///
/// 只列前 [LanSyncReceipt.maxSamples] 条并显示「还有 N 条」：整库级别的未匹配
/// 清单本来就没法在对话框里看完，用户真正需要的是「大致是哪些歌」。
class _SampleList extends StatelessWidget {
  const _SampleList({
    required this.title,
    required this.total,
    required this.samples,
  });

  final String title;
  final int total;
  final List<String> samples;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final remaining = total - samples.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        for (final sample in samples)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: Text(
              '· $sample',
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (remaining > 0)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              l10n.lanSyncResultMoreSamples(remaining),
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

/// 结果对话框 + 进度对话框的组合入口。
///
/// [task] 返回结果后先关进度框再弹结果卡片，避免两个对话框在路由栈里打架。
/// 抛 [LanSyncCancelledException] 时关掉进度框并返回 null —— 取消不是失败，
/// 由调用方决定要不要给一句「已取消」。
Future<LanSyncOutcome?> runLanSyncWithFeedback({
  required BuildContext context,
  required Future<LanSyncOutcome> Function() task,
  required LanSyncReceipt Function(LanSyncOutcome outcome) toReceipt,
  bool showResultDialog = true,
}) async {
  showLanSyncProgressDialog(context);
  try {
    final outcome = await task();
    hideLanSyncProgressDialog();
    final receipt = toReceipt(outcome);
    // 发起方也要写历史，否则「最近一次同步」只在被动方看得到。
    await LanSyncHistoryStore.record(receipt);
    if (showResultDialog && context.mounted) {
      await showLanSyncResultDialog(context, receipt);
    }
    return outcome;
  } on LanSyncCancelledException {
    hideLanSyncProgressDialog();
    return null;
  } catch (_) {
    hideLanSyncProgressDialog();
    rethrow;
  }
}
