part of 'vinyl_inspector.dart';

/// Local x is perpendicular to the moving crease. Negative x stays flat,
/// positive x rolls around the crease and becomes the exposed paper back.
class _PageCurl extends StatelessWidget {
  const _PageCurl({
    required this.progress,
    required this.bend,
    required this.forward,
    required this.sheet,
    required this.underneath,
  });

  final double progress, bend;
  final bool forward;
  final Widget sheet, underneath;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0) return sheet;
    if (progress >= 1) return underneath;
    final fold = _Fold(progress, bend, forward);
    return SizedBox(
      key: const ValueKey('booklet-curl'),
      width: 360,
      height: 480,
      child: CustomPaint(
        foregroundPainter: _PaperBack(fold),
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            underneath,
            ClipPath(clipper: _FlatPaper(fold), child: sheet),
          ],
        ),
      ),
    );
  }
}

class _Fold {
  _Fold(double progress, double bend, bool forward) {
    final tilt = bend * (.13 + .33 * (1 - progress));
    angle = forward ? tilt : math.pi - tilt;
    final corner = Offset(forward ? 360 : 0, bend > 0 ? 480 : 0);
    final span = 360 * normal.dx.abs() + 480 * normal.dy.abs();
    origin = corner - normal * (span * progress);
    radius = 2 + 21 * math.sin(progress * math.pi);
  }

  late final double angle;
  late final normal = Offset(math.cos(angle), math.sin(angle));
  late final Offset origin;
  late final double radius;

  Offset local(Offset p) {
    final d = p - origin;
    return Offset(
      d.dx * normal.dx + d.dy * normal.dy,
      d.dy * normal.dx - d.dx * normal.dy,
    );
  }

  // Project the curved rim of a quarter cylinder, continuing on the flat
  // back once the paper is parallel to the page again.
  Offset project(Offset point) {
    final arc = math.min(point.dx / radius, math.pi / 2);
    final x = radius * (1 - math.cos(arc)) + (point.dx - radius * arc);
    return Offset(-x, point.dy);
  }

  Path back(Size size) {
    final rect = Offset.zero & size;
    final corners = [
      rect.topLeft,
      rect.topRight,
      rect.bottomRight,
      rect.bottomLeft,
    ].map(local);
    final path = Path();
    var a = corners.last;
    var started = false;
    for (final b in corners) {
      if (a.dx >= 0 || b.dx >= 0) {
        // Trim each outside edge to its intersection with the crease.
        var start = a, end = b;
        if (a.dx < 0 || b.dx < 0) {
          final cut = Offset.lerp(a, b, -a.dx / (b.dx - a.dx))!;
          if (a.dx < 0) {
            start = cut;
          } else {
            end = cut;
          }
        }
        final p = project(start);
        if (!started) {
          path.moveTo(p.dx, p.dy);
          started = true;
        } else {
          path.lineTo(p.dx, p.dy);
        }
        final segments = math.min(start.dx, end.dx) > radius * math.pi / 2
            ? 1
            : math.max(1, ((end.dx - start.dx).abs() / 3).ceil());
        for (var i = 1; i <= segments; i++) {
          final q = project(Offset.lerp(start, end, i / segments)!);
          path.lineTo(q.dx, q.dy);
        }
      }
      a = b;
    }
    return path..close();
  }
}

class _FlatPaper extends CustomClipper<Path> {
  const _FlatPaper(this.fold);
  final _Fold fold;
  @override
  Path getClip(Size size) {
    final extent = size.longestSide * 2;
    final along = Offset(-fold.normal.dy, fold.normal.dx) * extent;
    final a = fold.origin - along, b = fold.origin + along;
    final across = fold.normal * extent;
    return Path()..addPolygon([a, b, b - across, a - across], true);
  }

  @override
  bool shouldReclip(_FlatPaper old) => old.fold != fold;
}

class _PaperBack extends CustomPainter {
  const _PaperBack(this.fold);
  final _Fold fold;

  @override
  void paint(Canvas canvas, Size size) {
    final back = fold.back(size);
    final r = fold.radius;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(fold.origin.dx, fold.origin.dy);
    canvas.rotate(fold.angle);
    // Contact shadow on the revealed page, then the softer lifted edge
    // shadow on the sheet that is still being read.
    canvas.drawRect(
      Rect.fromLTRB(0, -700, r * 2.1, 700),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(r * 2.1, 0),
          const [Color(0x75352312), Color(0x22352312), Color(0x00352312)],
          const [0, .37, 1],
        ),
    );
    canvas.drawPath(
      back.shift(Offset(-r * .35, r * .24)),
      Paint()
        ..color = const Color(0x66342717)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .46),
    );
    canvas.drawPath(
      back,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(-r * 4, 0),
          const [
            Color(0xffad9d83),
            Color(0xffe5d9be),
            Color(0xfffffbed),
            Color(0xfff5efdf),
            Color(0xffece3cf),
            Color(0xffe4dac5),
          ],
          const [0, .055, .19, .38, .74, 1],
        ),
    );
    canvas.drawPath(
      back,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .65
        ..color = const Color(0xaafff9e8),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PaperBack old) => old.fold != fold;
}
