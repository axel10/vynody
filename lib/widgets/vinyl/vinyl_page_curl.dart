part of 'vinyl_inspector.dart';

const _pageSize = Size(360, 480);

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
    // Give the painter room for the lifted sheet without enlarging the
    // reader's layout or the area that intercepts taps on the background.
    final bounds = Rect.fromLTWH(
      forward ? -_pageSize.width : 0,
      0,
      _pageSize.width * 2,
      _pageSize.height,
    ).inflate(160);
    return SizedBox.fromSize(
      key: const ValueKey('booklet-curl'),
      size: _pageSize,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          underneath,
          ClipPath(clipper: _FlatPaper(fold), child: sheet),
          Positioned.fromRect(
            rect: bounds,
            child: CustomPaint(painter: _PaperBack(fold, -bounds.topLeft)),
          ),
        ],
      ),
    );
  }
}

class _Fold {
  _Fold(double progress, double bend, bool forward) {
    // Start at the selected corner, then straighten the crease as the
    // opposite edge lifts. At the spine the back turns edge-on.
    final settle = ((progress - .48) / .52).clamp(0.0, 1.0);
    final tilt =
        bend *
        (.125 + .35 * math.pow(1 - progress, 9)) *
        (1 - Curves.easeInOut.transform(settle));
    depth =
        1 - Curves.easeIn.transform(((progress - .62) / .38).clamp(0.0, 1.0));
    angle = forward ? tilt : math.pi - tilt;
    final corner = Offset(
      forward ? _pageSize.width : 0,
      bend > 0 ? _pageSize.height : 0,
    );
    final span =
        _pageSize.width * normal.dx.abs() + _pageSize.height * normal.dy.abs();
    origin = corner - normal * (span * progress);
    radius = 2 + (16 + 6 * bend.abs()) * math.sin(progress * math.pi);
  }

  late final double angle;
  late final normal = Offset(math.cos(angle), math.sin(angle));
  late final Offset origin;
  late final double radius;
  late final double depth;
  late final center = local(_pageSize.center(Offset.zero));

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
    // The raised rim is closer to the viewer. Keep the crease anchored,
    // expanding the free edges along it as the paper rises.
    final lift = (radius - 2) * (1 - math.exp(-point.dx / (2 * radius)));
    return Offset(-x * depth, point.dy + (point.dy - center.dy) * lift / 300);
  }

  late final corners = [
    Offset.zero,
    _pageSize.topRight(Offset.zero),
    _pageSize.bottomRight(Offset.zero),
    _pageSize.bottomLeft(Offset.zero),
  ].map(local).toList();

  Path back() {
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
        final segments = math.min(start.dx, end.dx) > radius * 10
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
  const _PaperBack(this.fold, this.inset);
  final _Fold fold;
  final Offset inset;

  @override
  void paint(Canvas canvas, Size size) {
    final back = fold.back();
    final r = fold.radius;
    canvas.save();
    canvas.translate(inset.dx, inset.dy);
    canvas.translate(fold.origin.dx, fold.origin.dy);
    canvas.rotate(fold.angle);
    // Only the contact shadow is confined to the underlying sheet.
    canvas.save();
    canvas.clipPath(Path()..addPolygon(fold.corners, true));
    canvas.drawRect(
      Rect.fromLTRB(0, -700, r * 2.1, 700),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(r * 2.1 * fold.depth, 0),
          const [Color(0x75352312), Color(0x22352312), Color(0x00352312)],
          const [0, .37, 1],
        ),
    );
    canvas.restore();
    // Cast the shadow downwards in screen space in both directions.
    final shadow = fold.local(fold.origin + Offset(0, r * .55));
    canvas.drawPath(
      back.shift((shadow - Offset(r * .38, 0)) * fold.depth),
      Paint()
        ..color = const Color(0x66342717)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .46),
    );
    canvas.drawPath(
      back,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(-r * 4 * fold.depth, 0),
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
