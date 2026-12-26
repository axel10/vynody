import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'artwork_fade.dart';
import 'artwork_reveal_scope.dart';

/// Apple Music 风格的艺术家麦克风矢量图标
class ArtistMicIcon extends StatelessWidget {
  const ArtistMicIcon({
    super.key,
    this.size = 24.0,
    this.color,
  });

  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final effectiveSize = size ?? iconTheme.size ?? 24.0;
    final effectiveColor =
        color ?? iconTheme.color ?? Theme.of(context).colorScheme.onSurface;

    return SizedBox(
      width: effectiveSize,
      height: effectiveSize,
      child: CustomPaint(
        size: Size(effectiveSize, effectiveSize),
        painter: _ArtistMicPainter(color: effectiveColor),
      ),
    );
  }
}

class _ArtistMicPainter extends CustomPainter {
  const _ArtistMicPainter({required this.color});

  final Color color;

  static final Path _cachedPath = _createPath();

  static Path _createPath() {
    final path = Path()..fillType = PathFillType.evenOdd;

    // Subpath 1: 话筒立架与外夹 (Stand & Clamp)
    path.moveTo(6.4936, 13.1841);
    path.cubicTo(6.8174, 13.1841, 7.0713, 12.9302, 7.0713, 12.6128);
    path.lineTo(7.0713, 7.9029);
    path.lineTo(8.9692, 6.1509);
    path.cubicTo(9.6929, 6.2461, 10.4546, 5.9478, 11.1211, 5.2813);
    path.lineTo(7.6299, 1.7837);
    path.cubicTo(6.9570, 2.4502, 6.6777, 3.1992, 6.7793, 3.9292);
    path.lineTo(0.8760, 10.2832);
    path.cubicTo(0.6348, 10.5435, 0.5967, 10.9053, 0.8950, 11.2036);
    path.lineTo(0.0825, 12.2510);
    path.cubicTo(0.0063, 12.3526, 0.0000, 12.4986, 0.1143, 12.6128);
    path.lineTo(0.2983, 12.8032);
    path.cubicTo(0.4063, 12.9111, 0.5522, 12.9175, 0.6665, 12.8286);
    path.lineTo(1.7139, 12.0098);
    path.cubicTo(1.9995, 12.3081, 2.3677, 12.2700, 2.6216, 12.0288);
    path.lineTo(5.9160, 8.9820);
    path.lineTo(5.9160, 12.6128);
    path.cubicTo(5.9160, 12.9302, 6.1699, 13.1841, 6.4936, 13.1841);
    path.close();

    // Subpath 2: 话筒主体手柄 (Microphone Body)
    path.moveTo(1.5298, 10.8037);
    path.lineTo(7.1284, 4.8623);
    path.cubicTo(7.2363, 5.0464, 7.3633, 5.2178, 7.5220, 5.3892);
    path.cubicTo(7.6743, 5.5479, 7.8520, 5.6939, 8.0171, 5.7954);
    path.lineTo(2.1138, 11.3877);
    path.close();

    // Subpath 3: 话筒网罩圆头 (Microphone Capsule)
    path.moveTo(8.2646, 1.1426);
    path.lineTo(11.7622, 4.6402);
    path.cubicTo(12.8794, 3.5357, 12.9238, 2.1201, 11.8511, 1.0537);
    path.cubicTo(10.7847, 0.0000, 9.3818, 0.0254, 8.2646, 1.1426);
    path.close();

    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..isAntiAlias = true
      ..style = PaintingStyle.fill;

    const origWidth = 12.923817;
    const origHeight = 13.184098;

    final scale = (size.width / origWidth < size.height / origHeight)
        ? size.width / origWidth
        : size.height / origHeight;
    final dx = (size.width - origWidth * scale) / 2;
    final dy = (size.height - origHeight * scale) / 2;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);
    canvas.drawPath(_cachedPath, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArtistMicPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Apple Music 风格的艺术家圆形头像，支持本地文件/网络图片并自动降级为矢量麦克风
class ArtistAvatar extends StatefulWidget {
  const ArtistAvatar({
    super.key,
    required this.diameter,
    this.imagePath,
    this.imageUrl,
    this.backgroundColor,
    this.iconColor,
  });

  final double diameter;
  final String? imagePath;
  final String? imageUrl;
  final Color? backgroundColor;
  final Color? iconColor;

  @override
  State<ArtistAvatar> createState() => _ArtistAvatarState();
}

class _ArtistAvatarState extends State<ArtistAvatar> {
  ArtworkRevealCoordinator? _revealCoordinator;
  ArtworkRevealEntry? _revealEntry;
  bool _revealAllowed = true;
  bool _revealFadeActive = false;
  bool _revealMarkedReady = false;

  void _unregisterRevealEntry() {
    final entry = _revealEntry;
    final coordinator = _revealCoordinator;
    if (entry != null && coordinator != null) {
      coordinator.unregister(entry);
    }
    _revealEntry = null;
  }

  String? _revealKey() {
    final path = widget.imagePath?.trim();
    if (path != null && path.isNotEmpty) {
      return 'artist_file:$path';
    }
    final url = widget.imageUrl?.trim();
    if (url != null && url.isNotEmpty) {
      return 'artist_url:$url';
    }
    return null;
  }

  void _registerRevealEntry(ArtworkRevealCoordinator coordinator) {
    _unregisterRevealEntry();
    _revealCoordinator = coordinator;
    final scopedKey = _revealKey();
    if (coordinator.isKeyRevealed(scopedKey)) {
      _revealAllowed = true;
      _revealFadeActive = false;
      _revealMarkedReady = true;
      return;
    }
    _revealAllowed = false;
    _revealFadeActive = false;
    _revealMarkedReady = false;
    final entry = ArtworkRevealEntry(
      revealKey: scopedKey,
      resolveRectInScope: () =>
          mounted ? coordinator.rectForContext(context) : null,
      onReveal: () {
        if (!mounted) return;
        setState(() {
          _revealAllowed = true;
          _revealFadeActive = true;
        });
      },
    );
    _revealEntry = entry;
    coordinator.register(entry);
  }

  void _markRevealReady() {
    if (_revealCoordinator == null || _revealMarkedReady) return;
    _revealMarkedReady = true;
    _revealEntry?.markReady();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final coordinator = ArtworkRevealScope.maybeOf(context);
    if (!identical(coordinator, _revealCoordinator)) {
      if (coordinator == null) {
        _unregisterRevealEntry();
        _revealCoordinator = null;
        _revealAllowed = true;
        _revealFadeActive = false;
        _revealMarkedReady = false;
      } else {
        _registerRevealEntry(coordinator);
      }
    }
  }

  @override
  void didUpdateWidget(covariant ArtistAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath ||
        oldWidget.imageUrl != widget.imageUrl) {
      final coordinator = _revealCoordinator;
      if (coordinator != null) {
        _registerRevealEntry(coordinator);
      }
    }
  }

  @override
  void dispose() {
    _unregisterRevealEntry();
    super.dispose();
  }

  Widget _wrapRevealOpacity(Widget child) {
    return AnimatedOpacity(
      opacity: _revealAllowed ? 1.0 : 0.0,
      duration: (_revealAllowed && _revealFadeActive)
          ? kArtworkRevealFadeDuration
          : Duration.zero,
      curve: Curves.easeOutCubic,
      onEnd: () {
        _revealFadeActive = false;
      },
      child: child,
    );
  }

  Widget _revealFrameBuilder(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasSynchronouslyLoaded,
  ) {
    if (frame != null || wasSynchronouslyLoaded) {
      _markRevealReady();
    }
    return child;
  }

  @override
  Widget build(BuildContext context) {
    final hasRevealScope = _revealCoordinator != null;
    final validPath = widget.imagePath != null &&
        widget.imagePath!.trim().isNotEmpty &&
        File(widget.imagePath!).existsSync();

    final Widget content;
    if (validPath) {
      content = ClipOval(
        child: Image.file(
          File(widget.imagePath!),
          width: widget.diameter,
          height: widget.diameter,
          fit: BoxFit.cover,
          // 与 SongThumbnail 同一套淡入：解码出首帧前不绘制，首帧到达后淡入。
          frameBuilder:
              hasRevealScope ? _revealFrameBuilder : artworkFadeInFrameBuilder,
          errorBuilder: (context, error, stackTrace) {
            if (hasRevealScope) _markRevealReady();
            return _buildPlaceholder(context);
          },
        ),
      );
    } else if (widget.imageUrl != null && widget.imageUrl!.trim().isNotEmpty) {
      content = ClipOval(
        child: Image.network(
          widget.imageUrl!,
          width: widget.diameter,
          height: widget.diameter,
          fit: BoxFit.cover,
          frameBuilder:
              hasRevealScope ? _revealFrameBuilder : artworkFadeInFrameBuilder,
          errorBuilder: (context, error, stackTrace) {
            if (hasRevealScope) _markRevealReady();
            return _buildPlaceholder(context);
          },
        ),
      );
    } else {
      if (hasRevealScope) _markRevealReady();
      content = _buildPlaceholder(context);
    }

    return hasRevealScope ? _wrapRevealOpacity(content) : content;
  }

  Widget _buildPlaceholder(BuildContext context) {
    return ArtistPlaceholder(
      size: widget.diameter,
      backgroundColor: widget.backgroundColor,
      iconColor: widget.iconColor,
    );
  }
}

/// 艺术家默认占位图标组件，支持自定义尺寸、形状与圆角，带有 Apple Music 风格的线性渐变背景
class ArtistPlaceholder extends StatelessWidget {
  const ArtistPlaceholder({
    super.key,
    this.size,
    this.width,
    this.height,
    this.iconSize,
    this.borderRadius,
    this.shape = BoxShape.circle,
    this.backgroundColor,
    this.iconColor,
  });

  final double? size;
  final double? width;
  final double? height;
  final double? iconSize;
  final BorderRadius? borderRadius;
  final BoxShape shape;
  final Color? backgroundColor;
  final Color? iconColor;

  static const Gradient lightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFA5ACB7), Color(0xFF868B95)],
  );

  static const Gradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF484E57), Color(0xFF2C3038)],
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveWidth = width ?? size ?? 48.0;
    final effectiveHeight = height ?? size ?? 48.0;
    final rawMinSide = math.min(effectiveWidth, effectiveHeight);
    final minSide = rawMinSide.isFinite ? rawMinSide : 48.0;
    final effectiveIconSize = iconSize ?? (minSide * 0.54);

    final effectiveIconColor = iconColor ??
        (isDark ? theme.colorScheme.onSurfaceVariant : Colors.white);

    final Gradient? gradient = backgroundColor == null
        ? (isDark ? darkGradient : lightGradient)
        : null;

    return Container(
      width: effectiveWidth,
      height: effectiveHeight,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: shape == BoxShape.circle ? null : borderRadius,
        color: backgroundColor,
        gradient: gradient,
      ),
      child: Center(
        child: ArtistMicIcon(
          size: effectiveIconSize,
          color: effectiveIconColor,
        ),
      ),
    );
  }
}
