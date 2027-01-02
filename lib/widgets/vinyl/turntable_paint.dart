part of 'vinyl_inspector.dart';

// All hardware and pointer positions share this unprojected plane.
const _deckSize = Size(860, 680);
const _hub = Offset(336, 329);
const _pivot = Offset(716, 166);
const _power = Offset(70, 605);
const _knob = Offset(778, 594);
const _lever = Offset(802, 397);
const _switch = Offset(646, 599);
const _armLength = 407.0;

Offset _tip(double angle) =>
    _pivot + Offset(-math.sin(angle), math.cos(angle)) * _armLength;

double _armAngle(double radius) {
  final d = (_pivot - _hub).distance;
  return math.atan2(_pivot.dx - _hub.dx, _hub.dy - _pivot.dy) -
      math.acos(
        (d * d + _armLength * _armLength - radius * radius) /
            (2 * d * _armLength),
      );
}

const _steel = [
  Color(0xff555659),
  Color(0xffbbbcbf),
  Color(0xfffaf6e9),
  Color(0xff858487),
  Color(0xff47494d),
  Color(0xffb7b7b7),
];
const _chrome = SweepGradient(
  colors: [
    Color(0xff696a70),
    Color(0xffdad7cc),
    Color(0xff626167),
    Color(0xfff4f2e9),
    Color(0xff9b9994),
    Color(0xff53555a),
    Color(0xffe7e6dd),
    Color(0xff696a70),
  ],
);

void _metal(Canvas c, Offset at, double r, {bool dark = false}) {
  final rect = Rect.fromCircle(center: at, radius: r);
  c.drawCircle(
    at + const Offset(2, 6),
    r + 1,
    Paint()
      ..color = Colors.black87
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
  );
  c.drawCircle(at, r + 1, Paint()..color = const Color(0xff141416));
  c.drawCircle(at, r, Paint()..shader = _chrome.createShader(rect));
  c.drawCircle(
    at,
    r - 2,
    Paint()..color = dark ? const Color(0xe50d0e12) : Colors.black12,
  );
  c.drawCircle(
    at,
    r * .82,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8
      ..color = Colors.white24,
  );
}

void _plate(Canvas c, Rect rect, List<Color> colors, [double bevel = 4]) {
  c.drawRRect(
    RRect.fromRectAndRadius(rect, Radius.circular(bevel)),
    Paint()..shader = LinearGradient(colors: colors).createShader(rect),
  );
}

void _etch(
  Canvas c,
  String text,
  Offset at, {
  double size = 12,
  double spacing = 2,
  Color color = _paper,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'Roboto',
        fontSize: size,
        letterSpacing: spacing,
        color: color,
        fontWeight: FontWeight.w600,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
  tp.dispose();
}

class _Plinth extends CustomPainter {
  const _Plinth();
  @override
  void paint(Canvas c, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, 650);
    final body = RRect.fromRectAndRadius(rect, const Radius.circular(19));
    c.drawRRect(
      body.shift(const Offset(4, 35)),
      Paint()
        ..color = Colors.black87
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );
    c.drawRRect(
      body.shift(const Offset(0, 29)),
      Paint()..color = const Color(0xff161518),
    );
    c.drawRRect(
      body.shift(const Offset(0, 23)),
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xff341c12),
            Color(0xff6e3f28),
            Color(0xff402316),
            Color(0xff29160f),
          ],
        ).createShader(rect),
    );
    c.save();
    c.clipRRect(body);
    c.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xffba7d51),
            Color(0xff77432b),
            Color(0xff905736),
            Color(0xff562e1e),
          ],
        ).createShader(rect),
    );
    final random = math.Random(311);
    final grain = Paint()..style = PaintingStyle.stroke;
    for (var i = 0; i < 1450; i++) {
      final y = random.nextDouble() * 680 - 10;
      final x = random.nextDouble() * 1100 - 360;
      final len = 40 + random.nextDouble() * 790;
      double wave(double t) =>
          y +
          3 * math.sin(t * .012 + y * .02) +
          9 * math.sin(y * .031) * math.sin(.007 * t);
      final path = Path()..moveTo(x, wave(x));
      for (var t = x + 17; t < x + len; t += 17) {
        path.lineTo(t, wave(t));
      }
      grain
        ..color =
            (i % 3 == 0 ? const Color(0xffffdb99) : const Color(0xff2c110b))
                .withValues(alpha: random.nextDouble() * .24)
        ..strokeWidth = .2 + random.nextDouble() * 1.5;
      c.drawPath(path, grain);
    }
    c.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = Colors.black26,
    );
    c.drawRRect(
      body.deflate(4),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white24,
    );
    c.restore();
    for (final p in const [
      Offset(24, 24),
      Offset(836, 24),
      Offset(24, 626),
      Offset(836, 626),
    ]) {
      _metal(c, p, 5);
      c.drawLine(
        p - const Offset(3, 2),
        p + const Offset(3, 2),
        Paint()
          ..color = Colors.black87
          ..strokeWidth = 1.6,
      );
    }
    _etch(c, 'VYNODY', const Offset(100, 49), size: 18, spacing: 4);
    _etch(c, 'STEREO  •  33 1/3', const Offset(100, 70), size: 9);
    _metal(c, _hub, 308, dark: true);
    _metal(c, _hub, 302);
    for (var i = 0; i < 210; i++) {
      final a = i * 2 * math.pi / 210;
      final d = Offset(math.cos(a), math.sin(a));
      c.drawLine(
        _hub + d * 295,
        _hub + d * 300,
        Paint()
          ..color = Colors.black54
          ..strokeWidth = 3,
      );
    }
    c.drawCircle(_hub, 292, Paint()..color = const Color(0xff101115));
    for (var i = 0; i < 28; i++) {
      c.drawCircle(
        _hub,
        30 + i * 9,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Colors.white10
          ..strokeWidth = 2,
      );
    }
    _metal(c, _pivot, 70, dark: true);
    _metal(c, _pivot, 54);
    _metal(c, _pivot, 45, dark: true);
    _metal(c, const Offset(714, 419), 24, dark: true);
    _plate(c, const Rect.fromLTWH(689, 410, 54, 20), _steel);
    _plate(c, const Rect.fromLTWH(705, 410, 22, 20), const [
      Colors.black87,
      Colors.black,
    ]);
    _etch(c, 'CUE', _lever + const Offset(0, 52));
    _etch(c, 'POWER', _power - const Offset(0, 47), size: 11);
    _etch(c, 'AUTO', _switch - const Offset(0, 34));
    _etch(c, 'VOL', _knob - const Offset(0, 58));
    for (var i = 0; i <= 20; i++) {
      final d = Offset.fromDirection(2.35 + i * 4.72 / 20);
      c.drawLine(
        _knob + d * 41,
        _knob + d * (i % 5 == 0 ? 49 : 45),
        Paint()
          ..color = _paper
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_Plinth old) => false;
}

class _Hardware extends CustomPainter {
  const _Hardware(
    this.angle,
    this.lift,
    this.power,
    this.auto,
    this.volume,
    this.showHub,
  );
  final double angle, lift, auto, volume;
  final bool power, showHub;
  @override
  void paint(Canvas c, Size size) {
    if (showHub) _metal(c, _hub, 8);
    _metal(c, _knob, 36);
    final d = Offset.fromDirection(2.35 + volume * .0472);
    c.drawLine(
      _knob + d * 17,
      _knob + d * 34,
      Paint()
        ..color = _ink
        ..strokeWidth = 3,
    );
    _metal(c, _power, 32, dark: true);
    final lamp = power ? _amber : Colors.white38;
    c.drawArc(
      Rect.fromCircle(center: _power, radius: 13),
      -1.12,
      5.38,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = lamp,
    );
    c.drawLine(
      _power - const Offset(0, 17),
      _power - const Offset(0, 3),
      Paint()
        ..color = lamp
        ..strokeWidth = 3,
    );
    if (power) {
      c.drawCircle(
        _power,
        22,
        Paint()
          ..color = const Color(0x68ff9c2e)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13),
      );
    }
    _plate(c, Rect.fromCenter(center: _switch, width: 72, height: 34), const [
      Colors.black,
      Color(0xff242222),
    ], 17);
    if (auto > 0) {
      c.drawCircle(
        _switch - const Offset(15, 0),
        6,
        Paint()..color = _amber.withValues(alpha: auto),
      );
    }
    _metal(c, _switch + Offset(-18 + 36 * auto, 0), 14);
    _plate(c, Rect.fromCenter(center: _lever, width: 17, height: 74), const [
      Colors.black87,
      Colors.black,
    ], 8);
    _metal(c, _lever + Offset(0, 20 - 40 * lift), 17);
    c.save();
    c.translate(_pivot.dx, _pivot.dy);
    c.rotate(angle);
    final shadow = Paint()
      ..strokeWidth = 18
      ..color = Colors.black54
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 + 5 * lift);
    c.drawLine(
      const Offset(6, -85),
      Offset(9 + lift * 12, 420 + lift * 8),
      shadow,
    );
    c.scale(1, 1 + .013 * lift);
    _plate(c, const Rect.fromLTWH(-9, -126, 18, 508), _steel);
    _plate(c, const Rect.fromLTWH(-36, -114, 72, 64), _steel, 7);
    for (final y in [-108.0, -103.0, -60.0, -56.0]) {
      c.drawLine(
        Offset(-35, y),
        Offset(35, y),
        Paint()
          ..color = Colors.black54
          ..strokeWidth = 2,
      );
    }
    _plate(c, const Rect.fromLTWH(-22, -48, 44, 96), _steel, 8);
    _metal(c, Offset.zero, 30, dark: true);
    _metal(c, Offset.zero, 16);
    _plate(c, const Rect.fromLTWH(-13, 320, 26, 41), _steel);
    c.translate(0, _armLength);
    c.rotate(-.29);
    _plate(c, const Rect.fromLTWH(10, -32, 55, 6), _steel);
    _plate(c, const Rect.fromLTWH(-20, -53, 40, 66), const [
      Color(0xff47484a),
      Color(0xff252629),
      Color(0xff101012),
    ], 6);
    for (final x in [-10.0, 10.0]) {
      _metal(c, Offset(x, -30), 4);
    }
    _plate(c, const Rect.fromLTWH(-16, -10, 32, 18), const [
      Color(0xffc67826),
      _amber,
    ]);
    c.drawCircle(Offset.zero, 3, Paint()..color = _ink);
    c.restore();
  }

  @override
  bool shouldRepaint(_Hardware old) =>
      angle != old.angle ||
      lift != old.lift ||
      power != old.power ||
      auto != old.auto ||
      volume != old.volume ||
      showHub != old.showHub;
}
