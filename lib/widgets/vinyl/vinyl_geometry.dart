part of 'vinyl_inspector.dart';

// 所有面共用 600 单位的封套坐标系，镜头在 +Z，开口在 +X。
const _side = 600.0;
const _half = _side / 2;
const _depth = 16.0;
const _radius = 286.0;
const _eye = 2700.0;

class _Projection {
  _Projection({
    required Size size,
    required double yaw,
    required double pitch,
    required double zoom,
    required double progress,
    required double entrance,
    required Rect origin,
    Rect? ejectFrom,
    double ejectProgress = 1,
  }) {
    final pull = (progress - 1).clamp(0.0, 1.0);
    final peek = ((progress - .72) / .28).clamp(0.0, 1.0);
    final width = size.width;
    final available = math.max(
      64.0,
      size.height - (size.height < 500 ? 110 : 172),
    );
    // 抽到一半时留出可继续向外拖动的空间。窄屏取出后分上下两排展示。
    final base = math.min(available * .85, width * (.78 - .09 * peek));
    final vertical = available > width * 1.14;
    final span = vertical
        ? math.min(width * .74, available * .44)
        : math.min(base, width * .44);
    final extent = ui.lerpDouble(
      origin.width,
      ui.lerpDouble(base, span, pull)! * zoom,
      entrance,
    )!;
    scale = extent / _side;
    final center = Offset.lerp(
      origin.center,
      size.center(const Offset(0, -10)),
      entrance,
    )!;
    final stack = vertical
        ? Curves.easeInOut.transform(((pull - .2) / .8).clamp(0, 1))
        : 0.0;
    final slide = .215 * peek + .84 * pull;
    final offset =
        -extent *
        (.095 * peek * (1 - pull) + .53 * pull - .46 * stack) *
        entrance;
    final lift = extent * .54 * stack;
    final rotation = Matrix4.identity()
      ..rotateX(pitch)
      ..rotateY(yaw);
    Matrix4 project(Offset point, double s) => Matrix4.identity()
      ..translateByDouble(point.dx, point.dy, 0, 1)
      ..scaleByDouble(s, s, s, 1)
      ..multiply(Matrix4.identity()..setEntry(3, 2, -1 / _eye))
      ..multiply(rotation);
    jacket = project(center + Offset(offset, -lift), scale);
    // 露出时唱片与袋口共用坐标，完全抽出后绕自己的轴转动。
    final detach = Curves.easeInOut.transform(pull);
    var point =
        center + Offset(offset + extent * (slide * detach - .92 * stack), lift);
    var discScale = scale;
    if (ejectFrom != null) {
      // 先抬离中轴，再移回封套旁。弧高和放大幅度在两端都归零。
      final travel = Curves.easeInOut.transform(ejectProgress);
      final arc = math.sin(math.pi * travel);
      point =
          Offset.lerp(ejectFrom.center, point, travel)! -
          Offset(0, ejectFrom.width * .10 * arc);
      final startScale = ejectFrom.width / _side * (1 - 2 / _eye);
      discScale = ui.lerpDouble(startScale, scale, travel)! * (1 + .08 * arc);
    }
    record = project(point, discScale)
      ..translateByDouble(_side * slide * (1 - detach), 0, 0, 1);

    // 相机在物体局部坐标中的位置，决定可见面、侧边及材料受光。
    eyeX = rotation.entry(2, 0) * _eye;
    eyeY = rotation.entry(2, 1) * _eye;
    eyeZ = rotation.entry(2, 2) * _eye;
    discCenter = MatrixUtils.transformPoint(record, Offset.zero);
  }

  late final Matrix4 jacket, record;
  late final double eyeX, eyeY, eyeZ, scale;
  late final Offset discCenter;
  bool get front => eyeZ >= 0;
  double get light => eyeX / _eye + .45 * eyeY / _eye;

  // 只逆变换平面投影。直接对 4×4 逆矩阵传入屏幕 z=0 会漏掉透视深度。
  Offset? _local(Matrix4 pose, Offset screen, double z) {
    final plane = pose.clone()..translateByDouble(0, 0, z, 1);
    for (var i = 0; i < 4; i++) {
      plane.setEntry(2, i, i == 2 ? 1 : 0);
      plane.setEntry(i, 2, i == 2 ? 1 : 0);
    }
    if (plane.invert() == 0) return null;
    final point = MatrixUtils.transformPoint(plane, screen);
    return point.isFinite ? point : null;
  }

  Offset? onRecord(Offset screen) => _local(record, screen, front ? 2 : -2);

  // The insert slides out of the same opening, just under the jacket.
  Matrix4 bookPose(double pull, double drag) => jacket.clone()
    ..translateByDouble(114 + 124 * pull + drag, 32, front ? 5 : -5, 1)
    ..rotateY(front ? 0 : math.pi);

  Offset bookCenter(double drag) =>
      MatrixUtils.transformPoint(bookPose(1, drag), Offset.zero);

  bool onBooklet(Offset screen) {
    final point = _local(jacket, screen, front ? 5 : -5);
    return point != null &&
        point.dx >= 296 &&
        point.dx <= 424 &&
        (point.dy - 32).abs() <= 240;
  }

  bool onStrip(Offset screen) {
    final p = _local(jacket, screen, _depth / 2);
    return front && p != null && (p.dx - 245).abs() < 40 && p.dy.abs() <= 320;
  }

  bool onRim(Offset screen) {
    final p = onRecord(screen);
    final j = _local(jacket, screen, front ? 8 : -8);
    return p != null &&
        p.distance < _radius + 16 &&
        j != null &&
        j.dx > _half - 12;
  }

  Offset get outward {
    final axis =
        MatrixUtils.transformPoint(jacket, const Offset(_half, 0)) -
        MatrixUtils.transformPoint(jacket, Offset.zero);
    return axis.distance < 1 ? const Offset(1, 0) : axis / axis.distance;
  }
}

class _VinylScene extends StatelessWidget {
  const _VinylScene(
    this.projection,
    this.album,
    this.art,
    this.progress,
    this.spin, {
    required this.artworkOpaque,
    this.sleeveOpacity = 1,
    this.drag = Offset.zero,
    this.booklet,
    this.bookPull = 0,
    this.film,
  });
  final _Projection projection;
  final VinylCover album;
  final Widget art;
  final ValueListenable<bool> artworkOpaque;
  final double progress;
  final double sleeveOpacity;
  final Animation<double> spin;
  final Offset drag;
  final _Booklet? booklet;
  final double bookPull;
  final double? film;

  @override
  Widget build(BuildContext context) {
    final p = projection;
    final front = p.front;
    final z = front ? 1.0 : -1.0;
    final film = (this.film ?? progress).clamp(0.0, 1.0);
    Widget face(
      Matrix4 matrix,
      Widget child, {
      double width = _side,
      double height = _side,
    }) {
      return Positioned(
        left: 0,
        top: 0,
        width: width,
        height: height,
        child: Transform(
          transform: matrix..translateByDouble(-width / 2, -height / 2, 0, 1),
          child: child,
        ),
      );
    }

    final pose = Matrix4.translationValues(drag.dx, drag.dy, 0)
      ..multiply(p.record);
    final disc = pose.clone()
      ..translateByDouble(0, 0, z * 2, 1)
      ..rotateY(front ? 0 : math.pi);
    final record = <Widget>[
      for (var i = -2; i <= 1; i++)
        face(
          pose.clone()..translateByDouble(0, 0, z * i, 1),
          const CustomPaint(painter: _DiscRim()),
        ),
      face(
        disc,
        CustomPaint(
          painter: _Grooves(p.light, album.tracks, front),
          child: Center(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: spin,
                builder: (_, child) =>
                    Transform.rotate(angle: spin.value * z, child: child),
                child: RepaintBoundary(
                  child: _Label(
                    album,
                    front,
                    art,
                    artworkOpaque: artworkOpaque,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ];
    const h = _depth / 2;
    final insert = booklet != null && progress > 1;
    final discOnTop = progress >= 2 && (!insert || drag != Offset.zero);
    final sleeve = <Widget>[
      if (insert)
        face(
          p.bookPose(progress - 1, bookPull),
          _BookCover(booklet!, back: !front),
          width: 360,
          height: 480,
        ),
      if (p.eyeX.abs() > _half)
        face(
          p.jacket.clone()
            ..translateByDouble(p.eyeX.sign * _half, 0, 0, 1)
            ..rotateY(p.eyeX.sign * math.pi / 2),
          _Edge(album, p.eyeX > 0, film),
          width: _depth,
        ),
      if (p.eyeY.abs() > _half)
        face(
          p.jacket.clone()
            ..translateByDouble(0, p.eyeY.sign * _half, 0, 1)
            ..rotateX(-p.eyeY.sign * math.pi / 2),
          const ColoredBox(color: Color(0xff696563)),
          height: _depth,
        ),
      if (p.eyeZ.abs() > h)
        face(
          p.jacket.clone()
            ..translateByDouble(0, 0, z * h, 1)
            ..rotateY(front ? 0 : math.pi),
          ColoredBox(
            color: const Color(0xff252426),
            child: CustomPaint(
              foregroundPainter: _Laminate(p.light * z, film, front),
              child: RepaintBoundary(
                child: front
                    ? _SleeveFront(album, art, artworkOpaque)
                    : _BackCover(album),
              ),
            ),
          ),
        ),
    ];
    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: sleeveOpacity,
              child: CustomPaint(painter: _JacketShadow(p)),
            ),
          ),
          if (progress > .72 && !discOnTop) ...record,
          Positioned.fill(
            child: Opacity(
              opacity: sleeveOpacity,
              child: Stack(clipBehavior: Clip.none, children: sleeve),
            ),
          ),
          if (discOnTop) ...record,
        ],
      ),
    );
  }
}

// 在屏幕坐标中做模糊，避免透视矩阵下阴影退化成黑色矩形。
class _JacketShadow extends CustomPainter {
  const _JacketShadow(this.p);
  final _Projection p;
  @override
  void paint(Canvas canvas, Size size) {
    final corners = [
      for (final corner in const [
        Offset(-_half, -_half),
        Offset(_half, -_half),
        Offset(_half, _half),
        Offset(-_half, _half),
      ])
        MatrixUtils.transformPoint(p.jacket, corner) + Offset(0, 22 * p.scale),
    ];
    canvas.drawPath(
      Path()..addPolygon(corners, true),
      Paint()
        ..color = Colors.black54
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 26 * p.scale),
    );
  }

  @override
  bool shouldRepaint(_JacketShadow old) => old.p != p;
}
