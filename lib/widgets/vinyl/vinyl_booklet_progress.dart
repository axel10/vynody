part of 'vinyl_inspector.dart';

/// Page selection stays local until release. Audio notifications only rebuild
/// the marker, so a track change can't interrupt a drag or turn the page.
class _BookProgress extends StatefulWidget {
  const _BookProgress({
    required this.tracks,
    required this.pages,
    required this.page,
    required this.counter,
    required this.transport,
    required this.onJump,
    required this.onCover,
  });

  final List<MusicFile> tracks;
  final List<_Leaf> pages;
  final int page;
  final String counter;
  final VinylTransport? transport;
  final ValueChanged<int> onJump;
  final VoidCallback onCover;

  @override
  State<_BookProgress> createState() => _BookProgressState();
}

class _BookProgressState extends State<_BookProgress> {
  late final _starts = <int, int>{
    for (final (i, leaf) in widget.pages.indexed)
      if (i == 0 || widget.pages[i - 1].track != leaf.track) leaf.track: i,
  };
  int? _preview;
  int? _pointer;
  int get _last => widget.pages.length - 1;

  void _select(int? page) {
    if (page != _preview) setState(() => _preview = page);
  }

  String _title(int page) {
    final i = widget.pages[page].track;
    return '${_trackNo(i, widget.tracks.length)} · ${widget.tracks[i].displayName}';
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _layout);

  Widget _layout(BuildContext context, BoxConstraints box) {
    final width = box.maxWidth;
    final sideB = _starts[VinylSide.split(widget.tracks.length)];
    final inset = sideB == null ? 10.0 : 23.0;
    final length = math.max(1.0, width - 2 * inset);
    double x(int page) => inset + length * (_last == 0 ? 1 : page / _last);
    int at(Offset offset) =>
        (((offset.dx - inset) / length).clamp(0.0, 1.0) * _last).round();
    final page = _preview ?? widget.page;
    String describe(int i) =>
        '${_title(i)}   ${i + 1} / ${widget.pages.length}';
    final transport = widget.transport;
    final bubbleWidth = math.min(268.0, width);
    const lettering = TextStyle(
      color: Colors.white70,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      height: 1,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (sideB != null) ...[
          const Positioned(
            left: 0,
            top: 15,
            child: Text('A', style: lettering),
          ),
          const Positioned(
            right: 0,
            top: 15,
            child: Text('B', style: lettering),
          ),
        ],
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 40,
          child: Semantics(
            slider: true,
            label: AppLocalizations.of(context)!.vinylBooklet,
            value: describe(page),
            increasedValue: page < _last ? describe(page + 1) : null,
            decreasedValue: page > 0 ? describe(page - 1) : null,
            onIncrease: page < _last ? () => widget.onJump(page + 1) : null,
            onDecrease: page > 0 ? () => widget.onJump(page - 1) : null,
            child: MouseRegion(
              cursor: _last == 0 ? MouseCursor.defer : SystemMouseCursors.click,
              // A drag recognizer also reports an end when the OS cancels
              // an accepted drag. Commit only on an actual pointer release.
              child: Listener(
                key: const ValueKey('booklet-progress'),
                behavior: HitTestBehavior.opaque,
                onPointerDown: (d) {
                  if (_pointer != null ||
                      d.buttons != kPrimaryButton ||
                      _last == 0) {
                    return;
                  }
                  _pointer = d.pointer;
                  _select(at(d.localPosition));
                },
                onPointerMove: (d) {
                  if (_pointer == d.pointer) _select(at(d.localPosition));
                },
                onPointerUp: (d) {
                  if (_pointer != d.pointer) return;
                  _pointer = null;
                  _select(null);
                  widget.onJump(at(d.localPosition));
                },
                onPointerCancel: (d) {
                  if (_pointer != d.pointer) return;
                  _pointer = null;
                  _select(null);
                },
                child: CustomPaint(
                  painter: _PageRail(
                    inset,
                    x(page),
                    _starts.values.map(x).toList(),
                    sideB == null ? null : x(sideB),
                    _preview != null,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          top: 44,
          child: Center(
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: _paper,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: widget.onCover,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.counter,
                  style: const TextStyle(
                    fontSize: 13,
                    fontFeatures: [ui.FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (transport != null)
          Positioned.fill(
            child: ListenableBuilder(
              listenable: transport,
              builder: (context, _) {
                final first = _starts[transport.index];
                if (first == null) return const SizedBox.shrink();
                final label = AppLocalizations.of(context)!.locateCurrentSong;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: x(first) - 19,
                      top: 28,
                      width: 38,
                      height: 22,
                      child: IconButton(
                        key: const ValueKey('booklet-playing'),
                        tooltip: '$label · ${_title(first)}',
                        padding: EdgeInsets.zero,
                        onPressed: () => widget.onJump(first),
                        icon: const Icon(
                          Icons.arrow_drop_up_rounded,
                          size: 22,
                          color: _amber,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        if (_preview != null)
          Positioned(
            left: (x(page) - bubbleWidth / 2).clamp(0.0, width - bubbleWidth),
            width: bubbleWidth,
            bottom: box.maxHeight + 5,
            child: IgnorePointer(
              child: Container(
                key: const ValueKey('booklet-preview'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xf51e1b18),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Colors.white24),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 10),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _title(page),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _paper,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${page + 1} / ${widget.pages.length}',
                      style: const TextStyle(color: _amber, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PageRail extends CustomPainter {
  const _PageRail(
    this.inset,
    this.position,
    this.starts,
    this.sideB,
    this.dragging,
  );
  final double inset, position;
  final List<double> starts;
  final double? sideB;
  final bool dragging;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final thumb = Offset(position, y);
    final brush = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(inset, y),
      Offset(size.width - inset, y),
      brush..color = Colors.white38,
    );
    canvas.drawLine(Offset(inset, y), thumb, brush..color = _amber);
    brush.strokeWidth = 1;
    for (final x in starts) {
      final split = x == sideB;
      final h = split ? 8.0 : 4.0;
      canvas.drawLine(
        Offset(x, y - h),
        Offset(x, y + h),
        brush..color = split ? _paper : Colors.white60,
      );
    }
    if (dragging) {
      canvas.drawCircle(
        thumb,
        12,
        brush..color = _amber.withValues(alpha: .16),
      );
    }
    canvas.drawCircle(thumb, dragging ? 6 : 4.5, brush..color = _amber);
  }

  @override
  bool shouldRepaint(_PageRail old) =>
      old.inset != inset ||
      old.position != position ||
      old.sideB != sideB ||
      old.dragging != dragging ||
      old.starts.length != starts.length;
}
