part of 'vinyl_inspector.dart';

class _Booklet {
  const _Booklet(
    this.album,
    this.lyrics, {
    required this.artwork,
    required this.artworkOpaque,
    this.ink = const Color(0xff873e30),
  });
  final VinylCover album;
  final List<String> lyrics;
  final Widget artwork;
  final ValueListenable<bool> artworkOpaque;
  final Color ink;

  _Booklet withInk(Color color) => _Booklet(
    album,
    lyrics,
    artwork: artwork,
    artworkOpaque: artworkOpaque,
    ink: color,
  );

  Future<void> open(
    BuildContext context,
    Offset origin, {
    int? track,
    VinylTransport? transport,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: const Color(0xc00c0b0a),
      transitionDuration: const Duration(milliseconds: 370),
      transitionBuilder: (context, animation, _, child) {
        final t = Curves.easeOutCubic.transform(animation.value);
        final delta = origin - MediaQuery.sizeOf(context).center(Offset.zero);
        return Opacity(
          opacity: t,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xff141210),
                        Color(0xff141210),
                        Colors.transparent,
                        Colors.transparent,
                        Color(0xff141210),
                        Color(0xff141210),
                      ],
                      stops: [0, .09, .28, .69, .89, 1],
                    ),
                  ),
                ),
              ),
              Transform.translate(
                offset: delta * (1 - t),
                child: Transform.scale(scale: .27 + .73 * t, child: child),
              ),
            ],
          ),
        );
      },
      pageBuilder: (_, _, _) => _BookReader(this, track, transport),
    );
  }
}

class _BookReader extends StatefulWidget {
  const _BookReader(this.book, this.track, this.transport);
  final _Booklet book;
  final int? track;
  final VinylTransport? transport;

  @override
  State<_BookReader> createState() => _BookReaderState();
}

class _BookReaderState extends State<_BookReader>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );
  late final _pages = _typeset(widget.book.lyrics, Directionality.of(context));
  // -1 is the front cover. The back follows the final lyric page.
  late int _page = _pages.indexWhere((leaf) => leaf.track == widget.track);
  int? _to;
  Offset _tilt = Offset.zero;
  double _drag = 0;
  double _bend = 1;
  bool _draggingPage = false;
  bool _automaticTurn = false;
  bool _fromTop = false;
  double _vertical = 0;
  int get _end => _pages.length;
  bool _cover(int p) => p < 0 || p == _end;

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  void _go(int target, {bool top = false}) {
    if (_to != null || target == _page) return;
    setState(() {
      _tilt = Offset.zero;
      _automaticTurn = true;
      _bend = top ? -1 : 1;
      _to = target;
    });
    _turn.value = 0;
    _settle(true);
  }

  Future<void> _settle(bool complete) async {
    final manual = _draggingPage;
    _draggingPage = false;
    final end = complete ? 1.0 : 0.0;
    await _turn.animateTo(
      end,
      duration: manual
          ? Duration(
              milliseconds: (130 + 285 * (end - _turn.value).abs()).round(),
            )
          : _turn.duration,
      curve: manual ? Curves.easeOutQuad : Curves.linear,
    );
    if (mounted) {
      setState(() {
        if (complete) _page = _to!;
        _to = null;
      });
    }
  }

  void _pullPage(double width) {
    if (!_draggingPage) {
      if (_drag.abs() < 5 || _drag.abs() < _vertical.abs()) return;
      _draggingPage = true;
      _automaticTurn = false;
    }
    final forward = _drag < 0;
    _to = _page + (forward ? 1 : -1);
    final sign = _fromTop ? -1.0 : 1.0;
    final lift = (-sign * _vertical / width).clamp(-.23, .32);
    _bend = sign * (1 + 2 * lift);
    // The corner travels roughly twice as far as the crease.
    _turn.value = (_drag.abs() / width * .43).clamp(0.0, 1.0);
  }

  Widget _face(int p, {bool left = false}) {
    if (_cover(p)) return _BookCover(widget.book, back: p == _end);
    return _PrintedPage(widget.book, _pages[p], p + 1, left);
  }

  Widget _rotate(
    Widget sheet,
    double angle, {
    Alignment hinge = Alignment.center,
    double pitch = 0,
  }) {
    final shade = math.sin(angle).abs() * .25;
    return Transform(
      alignment: hinge,
      transform: Matrix4.identity()
        ..setEntry(3, 2, -.00031)
        ..rotateX(pitch)
        ..rotateY(angle),
      child: Stack(
        children: [
          sheet,
          if (shade > .001)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: shade),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _book(bool spread, int from, int to, double t) {
    final forward = to > from;
    final closed = _cover(from) && _cover(to);
    if (_automaticTurn) {
      t = (spread || closed ? Curves.easeInOutCubic : Curves.easeInOutSine)
          .transform(t);
    }
    final angle = (forward ? -1 : 1) * math.pi * (t < .5 ? t : t - 1);
    if (closed) {
      final reverse = _tilt.dx.abs() > math.pi / 2;
      final face = reverse ? (from == -1 ? _end : -1) : (t < .5 ? from : to);
      return _rotate(
        _face(face),
        angle + _tilt.dx - (reverse ? _tilt.dx.sign * math.pi : 0),
        pitch: _tilt.dy,
      );
    }
    if (!spread) {
      if (from == to) return _face(from);
      return _PageCurl(
        progress: t,
        bend: _bend,
        forward: forward,
        sheet: _face(from),
        underneath: _face(to),
      );
    }

    // A spread has two stationary leaves and one leaf turning about the spine.
    // Offset the spine as the book opens so each closed cover rests centrally.
    final a = math.min(from, to), b = math.max(from, to);
    final f = forward ? t : 1 - t;
    final shift = a == -1 ? -180 * (1 - f) : (b == _end ? 180 * f : 0.0);
    Widget right(int index) => index + 1 < _end
        ? _face(index + 1)
        : _PrintedPage(widget.book, null, _end + 1, false);
    return SizedBox(
      width: 720,
      height: 480,
      child: Transform.translate(
        offset: Offset(shift, 0),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (a >= 0) Positioned(left: 0, child: _face(a, left: true)),
            if (b < _end && a != b) Positioned(left: 360, child: right(b)),
            if (a == b)
              Positioned(left: 360, child: right(a))
            else if (f < .5)
              Positioned(
                left: 360,
                child: _rotate(
                  a < 0 ? _face(a) : right(a),
                  -math.pi * f,
                  hinge: Alignment.centerLeft,
                ),
              )
            else
              Positioned(
                left: 0,
                child: _rotate(
                  _face(b, left: true),
                  math.pi * (1 - f),
                  hinge: Alignment.centerRight,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _heading(AppLocalizations l) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      children: [
        const SizedBox(width: 48),
        Expanded(
          child: Text(
            widget.book.album.title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _paper,
              fontWeight: FontWeight.w600,
              fontSize: 17,
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('booklet-close'),
          tooltip: l.close,
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded, color: _paper),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: () => Navigator.pop(context),
        ),
        SafeArea(
          child: MediaQuery.withNoTextScaling(
            child: LayoutBuilder(builder: _layout),
          ),
        ),
      ],
    ),
  );

  Widget _layout(BuildContext context, BoxConstraints box) {
    final l = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    final spread = box.maxWidth > (box.maxHeight - 124) * 1.22;
    final step = spread ? 2 : 1;
    int align(int p) => _cover(p) ? p : p - p % step;
    final current = align(_page);
    final cover = _cover(current);
    void next() => _go(current == -1 ? 0 : math.min(current + step, _end));
    void previous() =>
        _go(current == _end ? align(_end - 1) : math.max(-1, current - step));
    void open() => current == -1 ? next() : previous();
    void jump(int page) {
      if (_to != null || page == _page) return;
      if (align(page) == current) {
        // Keep the chosen leaf when switching back to portrait.
        setState(() => _page = page);
      } else {
        _go(page);
      }
    }

    final paper = LayoutBuilder(
      builder: (context, constraints) {
        // Match the hit area to the printed sheet rather than the letterbox.
        final ratio = spread && (!cover || _to != null) ? 1.5 : .75;
        final height = math.min(
          800.0,
          math.min(constraints.maxHeight, constraints.maxWidth / ratio),
        );
        final width = height * ratio;
        return Listener(
          onPointerCancel: (_) {
            if (_draggingPage) _settle(false);
          },
          child: GestureDetector(
            key: const ValueKey('booklet-paper'),
            dragStartBehavior: DragStartBehavior.down,
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) {
              if (cover) {
                open();
                return;
              }
              final left = d.localPosition.dx < width / 2;
              if (!spread) {
                _go(
                  _page + (left ? -1 : 1),
                  top: d.localPosition.dy < height / 2,
                );
              } else if (left) {
                previous();
              } else {
                next();
              }
            },
            onPanStart: (d) {
              _drag = 0;
              _vertical = 0;
              _fromTop = d.localPosition.dy < height / 2;
            },
            onPanUpdate: (d) {
              if (_to != null && !_draggingPage) return;
              _drag += d.delta.dx;
              _vertical += d.delta.dy;
              if (!spread && !cover) {
                _pullPage(width);
                return;
              }
              if (cover) {
                setState(() {
                  _tilt = Offset(
                    (_tilt.dx + d.delta.dx * .013).clamp(-math.pi, math.pi),
                    (_tilt.dy - d.delta.dy * .009).clamp(-1.15, 1.15),
                  );
                });
              }
            },
            onPanCancel: () {
              if (_draggingPage) _settle(false);
              setState(() => _tilt = Offset.zero);
            },
            onPanEnd: (d) {
              if (_draggingPage) {
                final velocity = d.velocity.pixelsPerSecond.dx * _drag.sign;
                _settle(
                  velocity > 340 ||
                      (velocity > -240 && _drag.abs() > width * .30),
                );
              } else if (_to != null) {
                return;
              } else if (cover) {
                setState(() {
                  if (_tilt.dx.abs() > math.pi / 2) {
                    _page = current == -1 ? _end : -1;
                  }
                  _tilt = Offset.zero;
                });
              } else if (spread &&
                  (_drag.abs() > 28 ||
                      d.velocity.pixelsPerSecond.dx.abs() > 280)) {
                if (_drag > 0) {
                  previous();
                } else {
                  next();
                }
              }
            },
            child: SizedBox(
              width: width,
              height: height,
              child: FittedBox(
                child: AnimatedBuilder(
                  animation: _turn,
                  builder: (_, _) {
                    final target = align(_to ?? current);
                    final t = _to == null ? 0.0 : _turn.value;
                    return _book(spread, current, target, t);
                  },
                ),
              ),
            ),
          ),
        );
      },
    );

    final controls = cover
        ? FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton.icon(
                  onPressed: () => _go(current == -1 ? _end : -1),
                  style: TextButton.styleFrom(foregroundColor: _paper),
                  icon: const Icon(Icons.flip_rounded),
                  label: Text(l.vinylFlip),
                ),
                const SizedBox(width: 22),
                FilledButton.icon(
                  key: const ValueKey('booklet-open'),
                  onPressed: open,
                  style: FilledButton.styleFrom(
                    backgroundColor: _paper,
                    foregroundColor: _ink,
                  ),
                  icon: const Icon(Icons.menu_book_rounded),
                  label: Text(l.vinylOpenBooklet),
                ),
              ],
            ),
          )
        : ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  key: const ValueKey('booklet-prev'),
                  tooltip: material.previousPageTooltip,
                  onPressed: previous,
                  icon: const Icon(Icons.chevron_left, color: _paper),
                ),
                Expanded(
                  child: _BookProgress(
                    tracks: widget.book.album.tracks,
                    pages: _pages,
                    page: _to != null && !_cover(_to!) ? _to! : _page,
                    transport: widget.transport,
                    onJump: jump,
                    onCover: () => _go(-1),
                    counter:
                        '${current + 1}${spread && current + 1 < _end ? ' – ${current + 2}' : ''}   /   $_end',
                  ),
                ),
                IconButton(
                  key: const ValueKey('booklet-next'),
                  tooltip: material.nextPageTooltip,
                  onPressed: next,
                  icon: const Icon(Icons.chevron_right, color: _paper),
                ),
              ],
            ),
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): next,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): previous,
      },
      child: Focus(
        autofocus: true,
        child: Column(
          children: [
            _heading(l),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Center(child: paper),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: SizedBox(height: 68, child: Center(child: controls)),
            ),
          ],
        ),
      ),
    );
  }
}
