import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../../player/remote/remote_server_models.dart';
import '../../../utils/layout_constants.dart';
import '../../../widgets/app_tooltip.dart';
import '../../../widgets/nav_capsule_island.dart';

import 'package:vynody/utils/app_icons.dart';
/// 分类页页头在普通布局里的插槽。
///
/// 页头（`LibraryCategoryHeader`）自带 16 的左右内边距与 8 的上下内边距，
/// 外层若再套一份 [RemoteContentConstraint] 的 16，标题与网格左边缘会差 16px，
/// 和本地库的二级页对不齐。这里只补「与下方内容之间」的间距。
class RemotePageHeaderSlot extends StatelessWidget {
  const RemotePageHeaderSlot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: child,
      ),
    );
  }
}

/// [RemotePageHeaderSlot] 的 Sliver 版本。
class SliverRemotePageHeaderSlot extends StatelessWidget {
  const SliverRemotePageHeaderSlot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(child: RemotePageHeaderSlot(child: child));
  }
}

/// 统一步调的远程媒体库内容宽度约束容器
class RemoteContentConstraint extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double maxWidth;

  const RemoteContentConstraint({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.maxWidth = kSingleColumnContentMaxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// 专为 CustomScrollView Slivers 提供的受控最大宽度适配器
class SliverRemoteContentConstraint extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double maxWidth;

  const SliverRemoteContentConstraint({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 4),
    this.maxWidth = kSingleColumnContentMaxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: RemoteContentConstraint(
        padding: padding,
        maxWidth: maxWidth,
        child: child,
      ),
    );
  }
}

/// 统一风格的远程服务器全屏加载态（带有服务器品牌标识与旋转微动）
class RemoteLibraryLoadingView extends StatelessWidget {
  final RemoteServer server;
  final IconData icon;
  final String? message;

  const RemoteLibraryLoadingView({
    super.key,
    required this.server,
    required this.icon,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isEmby = server.type == RemoteServerType.emby;
    final isJellyfin = server.type == RemoteServerType.jellyfin;
    final brandColor = isEmby
        ? const Color(0xFF52B54B)
        : (isJellyfin ? const Color(0xFF9D65C9) : Colors.orange);
    final serverName = isEmby
        ? 'Emby'
        : (isJellyfin ? 'Jellyfin' : 'Navidrome');
    final isZh = l10n.localeName.startsWith('zh');

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: brandColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(brandColor),
                  ),
                ),
                Icon(
                  icon,
                  size: 28,
                  color: brandColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            message ??
                (AppLocalizations.of(context)?.loadingRemoteLibrary ??
                    'Loading Remote Library...'),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: brandColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: brandColor.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isEmby
                      ? AppIcons.pick(AppIcons.playCircle, Icons.play_circle_outline_rounded)
                      : (isJellyfin
                          ? AppIcons.pick(AppIcons.server, Icons.movie_filter_rounded)
                          : AppIcons.pick(AppIcons.cloudActive, Icons.cloud_done_rounded)),
                  size: 13,
                  color: brandColor,
                ),
                const SizedBox(width: 5),
                Text(
                  server.name.isNotEmpty
                      ? '${server.name} ($serverName)'
                      : serverName,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 条件变更（排序 / 筛选）再次请求时的轻量加载态。
///
/// 复用 [RemoteLibraryLoadingView]，以半透明遮罩叠在已有内容之上：
/// 既给出明确反馈，又不会整页清空、丢失滚动位置。
/// 遮罩只做视觉提示，不拦截手势 —— 竖屏时顶栏也在 body 里，
/// 吞掉点击会把返回按钮一起锁死。
class RemoteLibraryReloadingOverlay extends StatelessWidget {
  final RemoteServer server;
  final IconData icon;
  final String? message;

  const RemoteLibraryReloadingOverlay({
    super.key,
    required this.server,
    required this.icon,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IgnorePointer(
      child: ColoredBox(
        color: theme.colorScheme.surface.withValues(alpha: 0.72),
        child: RemoteLibraryLoadingView(
          server: server,
          icon: icon,
          message: message,
        ),
      ),
    );
  }
}

/// 统一风格的远程数据加载失败与重试界面
class RemoteLibraryErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  final String? title;

  const RemoteLibraryErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.pick(AppIcons.warning, Icons.error_outline_rounded),
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              title ?? error,
              style: TextStyle(color: theme.colorScheme.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: Icon(AppIcons.pick(AppIcons.refresh, Icons.refresh_rounded)),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

/// 详情页顶部导航栏的横屏刷新按钮，视觉与尺寸均与 [NavCapsuleIsland] 返回键对齐，
/// 配合 [NavActionsCapsule] 渲染为右上角独立正圆胶囊。
class RemoteTopNavRefreshButton extends StatelessWidget {
  const RemoteTopNavRefreshButton({
    super.key,
    required this.onRefresh,
    this.isLoading = false,
  });

  final VoidCallback onRefresh;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final iconColor = theme.colorScheme.onSurface.withValues(
      alpha: isLoading ? 0.38 : 0.9,
    );

    return AppTooltip(
      message: l10n.refresh,
      useRootOverlay: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(kNavCapsuleRadius),
          onTap: isLoading ? null : onRefresh,
          child: SizedBox(
            width: kNavCapsuleButtonSize,
            height: kNavCapsuleButtonSize,
            child: Center(
              child: Icon(
                AppIcons.pick(AppIcons.refresh, Icons.refresh_rounded),
                size: kNavCapsuleIconSize,
                color: iconColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
