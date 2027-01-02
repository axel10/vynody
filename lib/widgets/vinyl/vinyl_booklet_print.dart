part of 'vinyl_inspector.dart';

// Sample the existing artwork, including remote covers, without another lookup.
// Returns `opaque: false` when the boundary has not painted any opaque pixels yet.
Future<({bool opaque, Color? color})> _coverInk(
  RenderRepaintBoundary art,
) async {
  final image = await art.toImage(pixelRatio: 24 / art.size.longestSide);
  try {
    final data = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    if (data == null) return (opaque: false, color: null);
    final weights = List.filled(24, 0.0);
    var opaqueCount = 0;
    for (var i = 0; i < data.lengthInBytes; i += 4) {
      if (data.getUint8(i + 3) < 128) continue;
      opaqueCount++;
      final color = HSLColor.fromColor(
        Color(data.getUint32(i) >>> 8 | 0xff000000),
      );
      weights[color.hue ~/ 15 % 24] +=
          color.saturation * (1 - (2 * color.lightness - 1).abs());
    }
    if (opaqueCount == 0) return (opaque: false, color: null);
    final best = weights.reduce(math.max);
    if (best < 1) return (opaque: true, color: null);
    return (
      opaque: true,
      color: HSLColor.fromAHSL(
        1,
        weights.indexOf(best) * 15 + 7.5,
        .47,
        .31,
      ).toColor(),
    );
  } finally {
    image.dispose();
  }
}

const _serif = ['Georgia', 'Songti SC', 'SimSun', 'Noto Serif CJK SC', 'serif'];
const _sheetShadow = [
  BoxShadow(color: Color(0xffb7ab95), offset: Offset(0, 2)),
  BoxShadow(color: Color(0xffe2d8c1), offset: Offset(0, 3)),
  BoxShadow(color: Colors.black54, offset: Offset(2, 9), blurRadius: 18),
];

class _BookCover extends StatelessWidget {
  const _BookCover(this.book, {this.back = false});
  final _Booklet book;
  final bool back;

  @override
  Widget build(BuildContext context) {
    final album = book.album;
    final ink = book.ink;
    return Container(
      width: 360,
      height: 480,
      decoration: const BoxDecoration(color: _paper, boxShadow: _sheetShadow),
      child: CustomPaint(
        foregroundPainter: _Grain(back),
        child: Stack(
          children: [
            Positioned(
              left: back ? 81 : 27,
              top: 26,
              width: 252,
              bottom: 25,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.album, color: ink, size: 21),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: _Print(
                            'V Y N O D Y    R E C O R D S',
                            10,
                            bold: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 45,
                        child: _Print(
                          album.year ?? 'LP',
                          11,
                          bold: true,
                          center: true,
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 23, thickness: 1, color: ink),
                  if (!back) ...[
                    SizedBox.square(
                      dimension: 252,
                      child: ValueListenableBuilder<bool>(
                        valueListenable: book.artworkOpaque,
                        builder: (_, opaque, art) => Stack(
                          fit: StackFit.expand,
                          children: [
                            if (!opaque) _BlankBookletArt(ink),
                            art!,
                          ],
                        ),
                        child: FittedBox(
                          fit: BoxFit.cover,
                          clipBehavior: Clip.hardEdge,
                          child: SizedBox.square(
                            dimension: _side,
                            child: book.artwork,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    album.title,
                    textScaler: TextScaler.noScaling,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamilyFallback: _serif,
                      height: 1.02,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 7),
                  _Print(album.artist, 16),
                  if (back) ...[
                    const SizedBox(height: 20),
                    for (final (i, track) in album.tracks.take(13).indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: _Print(
                          '${_trackNo(i, album.tracks.length)}     ${track.displayName}',
                          11,
                        ),
                      ),
                    if (album.tracks.length > 13)
                      _Print('+ ${album.tracks.length - 13}', 11),
                  ],
                  const Spacer(),
                  Divider(height: 16, color: ink),
                  _Print(
                    '33 1/3 RPM     /     STEREO     /     ${album.tracks.length} TRACKS',
                    10,
                    bold: true,
                  ),
                ],
              ),
            ),
            Positioned(
              right: back ? null : 0,
              left: back ? 0 : null,
              top: 0,
              bottom: 0,
              width: 60,
              child: ColoredBox(
                color: ink,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const Icon(
                      Icons.menu_book_rounded,
                      size: 29,
                      color: _paper,
                    ),
                    RotatedBox(
                      quarterTurns: back ? 3 : 1,
                      child: const Text(
                        'LYRICS',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontSize: 31,
                          letterSpacing: 7,
                          fontWeight: FontWeight.w800,
                          color: _paper,
                        ),
                      ),
                    ),
                    const _Rosette(_paper, 35),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _trackNo(int i, int count) {
  final split = VinylSide.split(count);
  final n = i < split ? i + 1 : i + 1 - split;
  return '${i < split ? 'A' : 'B'}${n.toString().padLeft(2, '0')}';
}

class _BlankBookletArt extends StatelessWidget {
  const _BlankBookletArt(this.ink);
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('vinyl-blank-booklet-art'),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: .08),
        border: Border.all(color: ink.withValues(alpha: .35), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: ink.withValues(alpha: .22), width: 0.9),
          ),
          child: CustomPaint(
            painter: _BookletRingsPainter(ink),
            child: Center(
              child: _Rosette(ink, 84),
            ),
          ),
        ),
      ),
    );
  }
}

class _BookletRingsPainter extends CustomPainter {
  const _BookletRingsPainter(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = ink.withValues(alpha: .16);
    for (final factor in const [0.28, 0.35, 0.42]) {
      canvas.drawCircle(center, size.shortestSide * factor, paint);
    }
  }

  @override
  bool shouldRepaint(_BookletRingsPainter old) => old.ink != ink;
}

class _Rosette extends StatelessWidget {
  const _Rosette(this.color, this.size);
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        for (var i = 0; i < 9; i++)
          Transform.rotate(
            angle: i * math.pi / 9,
            child: Container(
              width: size,
              height: size * .43,
              decoration: BoxDecoration(
                border: Border.all(color: color, width: .8),
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Grain extends CustomPainter {
  const _Grain(this.left);
  final bool left;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final random = math.Random(31);
    final fiber = Paint()..color = const Color(0x14795e3c);
    final points = <Offset>[];
    for (var i = 0; i < 3200; i++) {
      final p = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      points
        ..add(p)
        ..add(p + const Offset(1.3, .45));
    }
    canvas.drawPoints(ui.PointMode.lines, points, fiber);
    final shade = LinearGradient(
      begin: left ? Alignment.centerRight : Alignment.centerLeft,
      end: left ? Alignment.centerLeft : Alignment.centerRight,
      colors: const [
        Color(0x553a2413),
        Color(0x193a2413),
        Color(0x16ffffff),
        Colors.transparent,
        Color(0x113a2413),
        Color(0x283a2413),
      ],
      stops: const [0, .026, .087, .34, .99, 1],
    );
    canvas.drawRect(rect, Paint()..shader = shade.createShader(rect));
  }

  @override
  bool shouldRepaint(_Grain old) => old.left != left;
}

const _bodyStyle = TextStyle(
  inherit: false,
  fontFamily: 'Georgia',
  fontSize: 15,
  height: 1.45,
  color: _ink,
  fontFamilyFallback: _serif,
);

typedef _Leaf = ({int track, String text});

// Measure soft wraps as well as explicit lyric line breaks. The printed sheet
// stays 360 × 480 in both layouts, so rotating the device preserves pagination.
List<_Leaf> _typeset(List<String> lyrics, TextDirection direction) {
  final result = <_Leaf>[];
  final painter = TextPainter(textDirection: direction);
  try {
    for (final (track, text) in lyrics.indexed) {
      painter.text = TextSpan(text: text, style: _bodyStyle);
      painter.layout(maxWidth: 292);
      final lines = painter.computeLineMetrics();
      var start = 0;
      var height = 0.0;
      for (final line in lines) {
        if (height + line.height > 335) {
          final pos = painter.getPositionForOffset(
            Offset(line.left + line.width / 2, line.baseline - line.ascent / 2),
          );
          final end = painter.getLineBoundary(pos).start;
          final part = text.substring(start, end).trimRight();
          if (part.isNotEmpty) result.add((track: track, text: part));
          start = end;
          height = 0;
        }
        height += line.height;
      }
      final tail = text.substring(start).trimRight();
      if (tail.isNotEmpty) result.add((track: track, text: tail));
    }
  } finally {
    painter.dispose();
  }
  return result;
}

class _PrintedPage extends StatelessWidget {
  const _PrintedPage(this.book, this.leaf, this.number, this.left);
  final _Booklet book;
  final _Leaf? leaf;
  final int number;
  final bool left;

  @override
  Widget build(BuildContext context) {
    final album = book.album;
    final ink = book.ink;
    final page = leaf;
    final folio = number.toString().padLeft(2, '0');
    return RepaintBoundary(
      child: Container(
        width: 360,
        height: 480,
        decoration: const BoxDecoration(color: _paper, boxShadow: _sheetShadow),
        child: CustomPaint(
          foregroundPainter: _Grain(left),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(34, 25, 34, 18),
            child: page == null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Rosette(ink, 78),
                        const SizedBox(height: 22),
                        _Print(
                          album.title,
                          18,
                          bold: true,
                          center: true,
                          maxLines: 3,
                        ),
                        const SizedBox(height: 6),
                        _Print(album.artist, 14, center: true, maxLines: 2),
                        const SizedBox(height: 24),
                        const _Print(
                          'V Y N O D Y    R E C O R D S',
                          10,
                          center: true,
                        ),
                        const SizedBox(height: 10),
                        SvgPicture.asset(
                          'assets/icons/logo.svg',
                          width: 20,
                          colorFilter: ColorFilter.mode(
                            ink.withValues(alpha: 0.8),
                            BlendMode.srcIn,
                          ),
                          excludeFromSemantics: true,
                        ),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            color: ink,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            child: Text(
                              _trackNo(page.track, album.tracks.length),
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.2,
                                letterSpacing: 1,
                                color: _paper,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: _Print(album.artist, 11, bold: true)),
                          _Rosette(ink, 20),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        album.tracks[page.track].displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamilyFallback: _serif,
                          color: ink,
                          fontSize: 24,
                          height: 1.15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Divider(color: ink, height: 18, thickness: 1),
                      Expanded(
                        child: RichText(
                          text: TextSpan(text: page.text, style: _bodyStyle),
                        ),
                      ),
                      Divider(height: 11, color: ink),
                      Row(
                        children: [
                          if (left) _Print('$folio     ', 11, bold: true),
                          Expanded(child: _Print(album.title, 10)),
                          if (!left) _Print('     $folio', 11, bold: true),
                        ],
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
