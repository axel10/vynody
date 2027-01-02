part of 'vinyl_inspector.dart';

const _paper = Color(0xfff4eede);
const _ink = Color(0xff212124);
const _amber = Color(0xffffbc65);
const _center = Offset(_half, _half);

class _Laminate extends CustomPainter {
  const _Laminate(this.light, this.peel, this.front);
  final double light, peel;
  final bool front;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint();
    void wash(Gradient gradient, Rect area) {
      canvas.drawRect(area, paint..shader = gradient.createShader(area));
      paint.shader = null;
    }

    // 压痕、纸板边缘及随角度移动的漫反射。
    wash(
      LinearGradient(
        begin: Alignment(-1, light),
        end: Alignment(1, -light),
        colors: [
          Colors.white.withValues(alpha: .05 + .08 * light.abs()),
          Colors.transparent,
          Colors.black26,
        ],
        stops: const [0, .69, 1],
      ),
      rect,
    );
    wash(
      const LinearGradient(
        colors: [
          Colors.black45,
          Colors.white24,
          Colors.black26,
          Colors.transparent,
        ],
        stops: [0, .14, .47, 1],
      ),
      const Rect.fromLTWH(0, 0, 15, _side),
    );
    canvas.drawRect(
      rect.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white30
        ..strokeWidth = 2,
    );
    if (peel >= 1) return;
    canvas.save();
    canvas.clipRect(rect);
    final fold = _side * peel;
    canvas.clipPath(
      Path()
        ..moveTo(0, fold)
        ..lineTo(_side, fold - 65 * math.sin(math.pi * peel))
        ..lineTo(_side, _side)
        ..lineTo(0, _side)
        ..close(),
    );
    final shine = .56 + light * .43;
    wash(
      LinearGradient(
        begin: const Alignment(-1, -.6),
        end: const Alignment(1, .6),
        colors: const [
          Colors.white10,
          Colors.transparent,
          Color(0x44ffffff),
          Color(0x18ffffff),
          Colors.transparent,
          Colors.white10,
        ],
        stops: [
          0,
          (shine - .20).clamp(0, 1),
          shine.clamp(0, 1),
          (shine + .038).clamp(0, 1),
          (shine + .18).clamp(0, 1),
          1,
        ],
      ),
      rect,
    );
    // 封膜边缘的细褶和角部折线。
    for (var i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(_half, _half);
      canvas.rotate(i * math.pi / 2);
      canvas.translate(-_half, -_half);
      wash(
        const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white54,
            Colors.black26,
            Colors.white24,
            Colors.transparent,
          ],
          stops: [0, .15, .27, 1],
        ),
        const Rect.fromLTWH(0, 0, _side, 8),
      );
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(56, 35)
          ..lineTo(12, 5)
          ..lineTo(103, 8)
          ..close(),
        paint..color = Colors.white24,
      );
      canvas.drawPath(
        Path()
          ..moveTo(1, 0)
          ..lineTo(22, 75)
          ..lineTo(2, 18)
          ..close(),
        paint..color = Colors.white12,
      );
      canvas.restore();
    }
    if (front) {
      const x = 545.0;
      for (final dx in [-5.0, 5.0]) {
        canvas.drawLine(
          Offset(x + dx, 0),
          Offset(x + dx, _side),
          paint
            ..color = Colors.black26
            ..strokeWidth = 2,
        );
        canvas.drawLine(
          Offset(x + dx + 1, 0),
          Offset(x + dx + 1, _side),
          paint
            ..color = Colors.white60
            ..strokeWidth = 1,
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 18, fold - 6, 36, 68),
          const Radius.circular(10),
        ),
        paint..color = _amber,
      );
      for (final dy in [31, 40]) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 9, fold + dy)
            ..relativeLineTo(9, 8)
            ..relativeLineTo(9, -8),
          Paint()
            ..color = _ink
            ..strokeWidth = 2.8
            ..style = PaintingStyle.stroke,
        );
      }
    }
    if (peel > 0) {
      canvas.translate(0, fold);
      canvas.rotate(-.107 * math.sin(math.pi * peel));
      wash(
        const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white70,
            Colors.black26,
            Colors.white24,
            Colors.transparent,
          ],
        ),
        const Rect.fromLTWH(0, 0, 620, 27),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Laminate old) =>
      light != old.light || peel != old.peel || front != old.front;
}

class _DiscRim extends CustomPainter {
  const _DiscRim();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      _center,
      _radius - 2,
      Paint()
        ..color = const Color(0xff19191b)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(_DiscRim old) => false;
}

class _Grooves extends CustomPainter {
  const _Grooves(this.light, this.tracks, this.front);
  final double light;
  final List<MusicFile> tracks;
  final bool front;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: _center, radius: _radius);
    final surface = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(rect)
      ..addOval(Rect.fromCircle(center: _center, radius: 7));
    canvas.drawShadow(surface, Colors.black, 18, true);
    canvas.drawPath(surface, Paint()..color = const Color(0xff0c0c10));
    // 两束方向性高光固定在光源方向，盘芯和标签随手势转动。
    const streak = [
      0xff101014,
      0xff1e1e23,
      0xff61616b,
      0xff32323a,
      0xff16161a,
      0xff0e0e12,
      0xff202025,
      0xff101014,
    ];
    final gloss = SweepGradient(
      colors: [
        for (final value in [...streak, ...streak.skip(1)]) Color(value),
      ],
      stops: const [
        0,
        .068,
        .113,
        .132,
        .185,
        .31,
        .39,
        .5,
        .568,
        .613,
        .632,
        .685,
        .81,
        .89,
        1,
      ],
      transform: GradientRotation(-1.8 + light * .72),
    );
    canvas.drawPath(surface, Paint()..shader = gloss.createShader(rect));
    final paint = Paint()..style = PaintingStyle.stroke;
    void ring(double radius, double width, Color color) {
      canvas.drawCircle(
        _center,
        radius,
        paint
          ..color = color
          ..strokeWidth = width,
      );
    }

    ring(284, 2, Colors.white24);
    ring(278, 4, Colors.black54);
    ring(275, 1, Colors.white30);
    for (var i = 0; i < 121; i++) {
      ring(271 - i * 1.37, .63, i % 4 == 1 ? Colors.white12 : Colors.black38);
    }
    final split = (tracks.length + 1) ~/ 2;
    final side = front ? tracks.take(split) : tracks.skip(split);
    final weights = side
        .take(24)
        .map((s) => math.max(1, s.durationMillis ?? 180000))
        .toList();
    final total = weights.fold<int>(0, (a, b) => a + b);
    double r = 271;
    for (final w in weights) {
      r -= w / total * 166;
      ring(r, 3.5, Colors.black87);
      ring(r + 1.5, .8, Colors.white24);
    }
    ring(101, 1.5, Colors.white24);
    ring(96, 2, Colors.black54);
    ring(8, 2, Colors.white38);
  }

  @override
  bool shouldRepaint(_Grooves old) =>
      light != old.light || front != old.front || tracks != old.tracks;
}

class _Label extends StatelessWidget {
  const _Label(this.album, this.front);
  final VinylCover album;
  final bool front;
  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const _LabelClipper(),
      child: SizedBox.square(
        dimension: 184,
        child: Stack(
          fit: StackFit.expand,
          children: [
            album.artwork,
            const Positioned.fill(top: 100, child: ColoredBox(color: _paper)),
            Positioned(
              left: 18,
              right: 18,
              top: 118,
              child: _Print(album.title, 15, bold: true, center: true),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 140,
              child: _Print(
                'SIDE  ${front ? 'A' : 'B'}',
                11,
                bold: true,
                center: true,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                  BorderSide(color: Colors.white60, width: 2),
                ),
              ),
            ),
            const Center(
              child: SizedBox.square(
                dimension: 32,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _paper,
                    border: Border.fromBorderSide(
                      BorderSide(color: Colors.black26),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabelClipper extends CustomClipper<Path> {
  const _LabelClipper();
  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addOval(Offset.zero & size)
    ..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: 8));
  @override
  bool shouldReclip(_LabelClipper old) => false;
}

class _Print extends StatelessWidget {
  const _Print(this.text, this.size, {this.bold = false, this.center = false});
  final String text;
  final double size;
  final bool bold, center;
  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    textScaler: TextScaler.noScaling,
    textAlign: center ? TextAlign.center : TextAlign.start,
    style: TextStyle(
      fontSize: size,
      height: 1.2,
      color: _ink,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
    ),
  );
}

class _Edge extends StatelessWidget {
  const _Edge(this.album, this.opening, this.film);
  final VinylCover album;
  final bool opening;
  final double film;
  @override
  Widget build(BuildContext context) => RotatedBox(
    quarterTurns: 1,
    child: ColoredBox(
      color: opening ? _ink : _paper,
      child: opening
          ? Center(
              child: Container(
                height: 10,
                color: film < .72 ? Colors.white24 : Colors.black,
              ),
            )
          : _Print(
              '${album.artist}     /     ${album.title}                  VYNODY   •   LP',
              11,
              bold: true,
              center: true,
            ),
    ),
  );
}

class _BackCover extends StatelessWidget {
  const _BackCover(this.album);
  final VinylCover album;
  @override
  Widget build(BuildContext context) {
    final tracks = album.tracks;
    final split = (tracks.length + 1) ~/ 2;
    Widget column(String side, Iterable<MusicFile> songs, int start) {
      final count = songs.length;
      final rows = songs.take(count > 16 ? 15 : 16).indexed;
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Print('SIDE   $side', 14, bold: true),
            const SizedBox(height: 15),
            for (final (i, song) in rows)
              SizedBox(
                height: count > 12 ? 18 : 24,
                child: Row(
                  children: [
                    _Print(
                      '${(i + start).toString().padLeft(2, '0')}   ',
                      12,
                      bold: true,
                    ),
                    Expanded(child: _Print(song.displayName, 14)),
                  ],
                ),
              ),
            if (count > 16) _Print('+ ${count - 15}', 13),
          ],
        ),
      );
    }

    return ColoredBox(
      color: _paper,
      child: Padding(
        padding: const EdgeInsets.all(46),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Print(album.title, 40, bold: true),
            _Print(album.artist, 22),
            const Divider(height: 50, color: _ink),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                column('A', tracks.take(split), 1),
                const SizedBox(width: 24),
                column('B', tracks.skip(split), split + 1),
              ],
            ),
            const Spacer(),
            const Divider(height: 26, color: _ink),
            Row(
              children: [
                const _Print('V Y N O D Y', 15, bold: true),
                const SizedBox(width: 12),
                Expanded(
                  child: FittedBox(
                    alignment: Alignment.centerRight,
                    fit: BoxFit.scaleDown,
                    child: _Print(
                      '${album.year ?? ''}       STEREO     /     33 1/3 RPM',
                      13,
                      bold: true,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
