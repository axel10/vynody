part of 'vinyl_inspector.dart';

class _Turntable extends StatefulWidget {
  const _Turntable({
    required this.entrance,
    required this.album,
    required this.artwork,
    required this.artworkOpaque,
    required this.front,
    required this.booklet,
    required this.onEject,
    required this.ejecting,
    this.onOpenBooklet,
  });
  final Animation<double> entrance;
  final VinylCover album;
  final Widget artwork;
  final ValueListenable<bool> artworkOpaque;
  final bool front;
  final _Booklet? booklet;
  final bool ejecting;
  final void Function(bool front, double angle, RenderBox record) onEject;
  final VoidCallback? onOpenBooklet;
  @override
  State<_Turntable> createState() => _TurntableState();
}

// Integrate a linear speed ramp, then hold 33 1/3 revolutions per minute.
class _Motor extends Simulation {
  _Motor(this.initial, this.speed, this.target);
  final double initial, speed, target;
  static const ramp = .56;
  static const settleTime = Duration(milliseconds: 570);
  @override
  double x(double time) {
    final t = math.min(ramp, time);
    return initial +
        speed * t +
        (target - speed) * t * t / (2 * ramp) +
        target * (time - t);
  }

  @override
  double dx(double time) =>
      ui.lerpDouble(speed, target, (time / ramp).clamp(0, 1))!;
  @override
  bool isDone(double time) => target == 0 && time >= ramp;
}

enum _Part { arm, volume, record }

class _TurntableState extends State<_Turntable> with TickerProviderStateMixin {
  final _recordKey = GlobalKey();
  late final _spin = AnimationController.unbounded(vsync: this);
  late final _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  late final _tracks = List<MusicFile>.unmodifiable(widget.album.tracks);
  late final _audio = widget.album.createTransport!(_tracks);
  late bool _front = widget.front;
  late VinylSide _sideMap = VinylSide(_tracks, _front);
  bool _auto = false,
      _powerOn = false,
      _busy = false,
      _ended = false,
      _failed = false;
  bool _flipping = false;
  int? _target;
  double? _targetFraction;
  bool _hadTrack = false;
  double? _dragAngle;
  double _startVolume = 0;
  Offset _down = Offset.zero;
  _Part? _part;
  bool get _leaving =>
      !mounted || widget.entrance.status == AnimationStatus.reverse;
  bool get _canFlip => _tracks.length > 1;
  int? get _current {
    final i = _audio.index;
    return i != null && i >= _sideMap.start && i < _sideMap.end ? i : null;
  }

  ({int index, double fraction})? get _preview => _dragAngle == null
      ? null
      : _sideMap.locate((_tip(_dragAngle!) - _hub).distance);
  double get _angle {
    final i = _target ?? _current;
    return _dragAngle ??
        (i == null
            ? 0
            : _armAngle(
                _sideMap.radius(i, _targetFraction ?? _audio.progress),
              ));
  }

  @override
  void initState() {
    super.initState();
    _audio
      ..onEnd = _finishTrack
      ..addListener(_sync);
    _move.forward();
  }

  @override
  void dispose() {
    _audio
      ..removeListener(_sync)
      ..onEnd = null
      ..dispose();
    _move.dispose();
    _spin.dispose();
    super.dispose();
  }

  void _motor(bool on) {
    if (_powerOn == on) return;
    _powerOn = on;
    _spin.animateWith(
      _Motor(_spin.value, _spin.velocity, on ? math.pi * 10 / 9 : 0),
    );
  }

  void _sync() {
    if (!mounted) return;
    setState(() {
      if (_audio.playing) _motor(true);
      if (_hadTrack && !_busy && _audio.index == null && _dragAngle == null) {
        _motor(false);
      }
      _hadTrack = _audio.index != null;
    });
  }

  Future<void> _cue(
    int index, {
    double fraction = 0,
    bool automatic = false,
  }) async {
    if (_leaving || _busy || _move.isAnimating) return;
    final version = _audio.selectionVersion;
    setState(() {
      _busy = true;
      _ended = _failed = false;
      _target = index;
      _targetFraction = fraction;
      _motor(true);
    });
    var ok = false;
    try {
      if (!automatic) {
        await _audio.pause();
        await Future<void>.delayed(const Duration(milliseconds: 380));
        if (_leaving || version != _audio.selectionVersion) {
          ok = true;
          if (mounted) _motor(false);
          return;
        }
      }
      ok = await _audio.cue(index, fraction, automatic: automatic);
    } catch (e) {
      debugPrint('Vinyl cue failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          _target = null;
          _targetFraction = null;
          _busy = false;
          _failed = !ok;
          if (!ok) _motor(false);
        });
      }
    }
  }

  void _finishTrack() {
    if (!mounted || _busy || _current == null) return;
    final next = _current! + 1;
    if (next < _sideMap.end) {
      unawaited(_cue(next, automatic: true));
    } else if (_auto && _front && _canFlip) {
      unawaited(_flip(automatic: true));
    } else {
      _audio.eject();
      setState(() {
        _motor(false);
        _ended = true;
      });
    }
  }

  Future<void> _toggle() async {
    if (_busy || _move.isAnimating) return;
    if (_current == null) return _cue(_sideMap.start);
    if (_audio.playing) {
      await _audio.pause();
    } else {
      setState(() => _motor(true));
      await _audio.resume();
    }
  }

  Future<void> _flip({bool automatic = false}) async {
    if (_busy || _move.isAnimating || !_canFlip) return;
    setState(() {
      _busy = true;
      _ended = _failed = false;
      _motor(false);
    });
    final version = _audio.selectionVersion;
    _audio.eject();
    // The arm must clear the rim before the record lifts off the spindle.
    await Future<void>.delayed(_Motor.settleTime);
    if (!mounted) return;
    setState(() => _flipping = true);
    try {
      await _move.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    setState(() {
      _front = !_front;
      _sideMap = VinylSide(_tracks, _front);
      _flipping = _busy = false;
    });
    if (automatic && version == _audio.selectionVersion) {
      await _cue(_sideMap.start);
    }
  }

  Future<void> _eject() async {
    if (_busy || _move.isAnimating) return;
    final needsSettle = _spin.isAnimating || _current != null;
    setState(() {
      _busy = true;
      _motor(false);
    });
    _audio.eject();
    // 等唱臂归位、转盘停稳后再交给检视界面，保留盘标的最终角度。
    if (needsSettle) await Future<void>.delayed(_Motor.settleTime);
    if (_leaving) return;
    final record = _recordKey.currentContext!.findRenderObject()! as RenderBox;
    widget.onEject(_front, _spin.value, record);
  }

  void _togglePower() {
    if (_powerOn) unawaited(_audio.pause());
    setState(() => _motor(!_powerOn));
  }

  void _tap(Offset p) {
    if (_busy || _move.isAnimating) return;
    if ((p - _power).distance < 56) {
      _togglePower();
    } else if ((p - _switch).distance < 51 && _canFlip) {
      setState(() => _auto = !_auto);
    } else if ((p - _lever).distance < 62 || (p - _tip(_angle)).distance < 46) {
      _toggle();
    } else if ((p - _hub).distance <= _radius) {
      final pick = _sideMap.locate((p - _hub).distance);
      if (pick != null) _cue(pick.index);
    }
  }

  void _start(Offset p) {
    if (_busy || _move.isAnimating) return;
    if ((p - _tip(_angle)).distance < 60 && (p - _knob).distance > 40) {
      _part = _Part.arm;
      _dragAngle = _angle;
      unawaited(_audio.pause());
    } else if ((p - _knob).distance < 61) {
      _part = _Part.volume;
      _startVolume = _audio.volume;
    } else if ((p - _hub).distance < _radius) {
      _part = _Part.record;
    }
  }

  void _drag(DragUpdateDetails d) {
    final p = d.localPosition;
    switch (_part) {
      case _Part.arm:
        final v = p - _pivot;
        setState(
          () => _dragAngle = math
              .atan2(-v.dx, v.dy)
              .clamp(0.0, _armAngle(VinylSide.inner)),
        );
      case _Part.volume:
        unawaited(
          _audio.setVolume(
            (_startVolume + (_down.dy - p.dy + p.dx - _down.dx) * .45).clamp(
              0,
              100,
            ),
          ),
        );
      case _Part.record:
        if ((p.dx - _down.dx).abs() > 112 && _canFlip) {
          _part = null;
          _flip();
        }
      case null:
        break;
    }
  }

  void _end({bool cancel = false}) {
    final pick = _preview;
    final arm = _part == _Part.arm;
    _part = null;
    if (!arm) return;
    setState(() => _dragAngle = null);
    if (cancel) return;
    if (pick == null) {
      _audio.eject();
      setState(() => _motor(false));
    } else {
      _cue(pick.index, fraction: pick.fraction);
    }
  }

  Future<void> _list() async {
    if (_busy || _move.isAnimating) return;
    final chosen = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xff232123),
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: _tracks.length,
          itemBuilder: (context, i) {
            final front = i < VinylSide.split(_tracks.length);
            final n = front ? i + 1 : i + 1 - VinylSide.split(_tracks.length);
            return ListTile(
              leading: Text(
                '${front ? 'A' : 'B'}${n.toString().padLeft(2, '0')}',
              ),
              textColor: _paper,
              selectedColor: _amber,
              selected: i == _current,
              title: Text(
                _tracks[i].displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => Navigator.pop(context, i),
            );
          },
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    if ((chosen < VinylSide.split(_tracks.length)) != _front) await _flip();
    if (mounted) await _cue(chosen);
  }

  Widget _record() {
    return AnimatedBuilder(
      animation: _move,
      builder: (_, child) {
        final t = Curves.easeInOutCubic.transform(_move.value);
        final turn = _flipping ? t * math.pi : 0.0;
        final height = _flipping ? math.sin(t * math.pi) : 1 - t;
        final front = turn > math.pi / 2 ? !_front : _front;
        return Transform(
          key: _recordKey,
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, -.00048)
            ..translateByDouble(
              _flipping ? 0 : 130 * height,
              -72 * height,
              130 * height,
              1,
            )
            ..rotateY(_flipping ? turn : -height * .7)
            ..rotateY(front == _front ? 0 : math.pi),
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _Grooves(0, _tracks, front),
              child: Center(
                child: AnimatedBuilder(
                  animation: _spin,
                  builder: (_, label) =>
                      Transform.rotate(angle: _spin.value, child: label),
                  child: RepaintBoundary(
                    child: _Label(
                      widget.album,
                      front,
                      widget.artwork,
                      artworkOpaque: widget.artworkOpaque,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _deck() {
    final preview = _preview;
    final tracking = _dragAngle == null && _target == null && _current != null;
    return AspectRatio(
      aspectRatio: _deckSize.aspectRatio,
      child: FittedBox(
        child: GestureDetector(
          key: const ValueKey('turntable'),
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => _tap(d.localPosition),
          onPanDown: (d) => _down = d.localPosition,
          onPanStart: (_) => _start(_down),
          onPanUpdate: _drag,
          onPanEnd: (_) => _end(),
          onPanCancel: () => _end(cancel: true),
          child: SizedBox.fromSize(
            size: _deckSize,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _Plinth()),
                  ),
                ),
                if (!widget.ejecting)
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: _hub,
                      width: _side,
                      height: _side,
                    ),
                    child: _record(),
                  ),
                if (preview != null)
                  Positioned.fromRect(
                    rect: Rect.fromCircle(
                      center: _hub,
                      radius: _sideMap.radius(preview.index, 0),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _amber, width: 3),
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    duration: _dragAngle != null
                        ? Duration.zero
                        : tracking
                        ? const Duration(milliseconds: 250)
                        : const Duration(milliseconds: 370),
                    curve: tracking ? Curves.linear : Curves.easeInOut,
                    tween: Tween(end: _angle),
                    builder: (_, angle, _) => TweenAnimationBuilder<double>(
                      tween: Tween(
                        end: _audio.playing && _dragAngle == null ? 0.0 : 1.0,
                      ),
                      duration: const Duration(milliseconds: 180),
                      builder: (_, lift, _) => TweenAnimationBuilder<double>(
                        tween: Tween(end: _auto ? 1.0 : 0.0),
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeInOut,
                        builder: (_, auto, _) => CustomPaint(
                          key: const ValueKey('vinyl-hardware'),
                          painter: _Hardware(
                            angle,
                            lift,
                            _powerOn,
                            auto,
                            _audio.volume,
                            !_flipping,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _read(BuildContext source) {
    widget.onOpenBooklet?.call();
    final box = source.findRenderObject()! as RenderBox;
    widget.booklet!.open(
      context,
      box.localToGlobal(box.size.center(Offset.zero)),
      track: _current ?? _target ?? _sideMap.start,
      transport: _audio,
    );
  }

  Widget _stage() {
    final jacket = GestureDetector(
      onTap: _list,
      child: AspectRatio(
        aspectRatio: 1,
        child: Transform.rotate(
          angle: -.055,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black87,
                  blurRadius: 22,
                  offset: Offset(5, 13),
                ),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox.square(
                dimension: _side,
                child: CustomPaint(
                  foregroundPainter: const _Laminate(.3, 1, true),
                  child: _SleeveFront(
                    widget.album,
                    widget.artwork,
                    widget.artworkOpaque,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final book = widget.booklet;
    final sleeve = book == null
        ? jacket
        : Stack(
            children: [
              jacket,
              Positioned.fill(
                child: Align(
                  alignment: const Alignment(.95, .92),
                  child: FractionallySizedBox(
                    heightFactor: .74,
                    child: Transform.rotate(
                      angle: .13,
                      child: AspectRatio(
                        aspectRatio: .75,
                        child: Builder(
                          builder: (source) => GestureDetector(
                            key: const ValueKey('vinyl-desk-booklet'),
                            onTap: () => _read(source),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: FittedBox(child: _BookCover(book)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth > box.maxHeight * 1.45;
        final tall = box.maxHeight > box.maxWidth * 1.25;
        final width = math.min(
          box.maxWidth * (wide ? .65 : .96),
          box.maxHeight * 1.16,
        );
        final deck = SizedBox(width: width, child: _deck());
        if (wide) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: width * .41, child: sleeve),
              SizedBox(width: width * .055),
              deck,
            ],
          );
        }
        if (tall) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: math.min(
                  width * .46,
                  (box.maxHeight - width * .83) * .85,
                ),
                child: sleeve,
              ),
              SizedBox(height: width * .036),
              deck,
            ],
          );
        }
        return Center(child: deck);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final preview = _preview;
    final index = preview?.index ?? _target ?? _current ?? _sideMap.start;
    final number = (index - _sideMap.start + 1).toString().padLeft(2, '0');
    final playing = _audio.playing;
    final duration = _tracks[index].durationMillis;
    final fraction =
        preview?.fraction ??
        _targetFraction ??
        (_current == index ? _audio.progress : 0.0);
    final seconds = duration == null
        ? null
        : (fraction * duration / 1000).floor();
    final time = seconds == null
        ? ''
        : '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxHeight < 490;
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: compact ? 0 : 12,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: l.vinylEject,
                      onPressed: _busy ? null : _eject,
                      icon: const Icon(Icons.eject_rounded, color: _paper),
                    ),
                    Expanded(
                      child: Text(
                        widget.album.title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: _paper,
                        ),
                      ),
                    ),
                    if (widget.booklet != null)
                      Builder(
                        builder: (source) => IconButton(
                          key: const ValueKey('vinyl-booklet'),
                          tooltip: l.vinylBooklet,
                          onPressed: () => _read(source),
                          icon: const Icon(
                            Icons.menu_book_rounded,
                            color: _paper,
                          ),
                        ),
                      ),
                    IconButton(
                      tooltip: l.close,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: _paper),
                    ),
                  ],
                ),
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    builder: (_, t, child) => Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, (1 - t) * 54),
                        child: child,
                      ),
                    ),
                    child: _stage(),
                  ),
                ),
                TextButton(
                  onPressed: _busy ? null : _list,
                  style: TextButton.styleFrom(
                    foregroundColor: _paper,
                    disabledForegroundColor: _paper,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${_front ? 'A' : 'B'}$number   ',
                        style: const TextStyle(
                          color: _amber,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          _tracks[index].displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (time.isNotEmpty)
                        Text(
                          '   $time',
                          style: const TextStyle(color: Colors.white60),
                        ),
                      const SizedBox(width: 10),
                      if (_target != null)
                        const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _amber,
                          ),
                        )
                      else
                        const Icon(Icons.queue_music_rounded, size: 20),
                    ],
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l.vinylPower,
                        onPressed: _busy ? null : _togglePower,
                        icon: Icon(
                          Icons.power_settings_new_rounded,
                          color: _powerOn ? _amber : Colors.white70,
                        ),
                      ),
                      if (_canFlip)
                        TextButton.icon(
                          onPressed: _busy ? null : () => _flip(),
                          icon: const Icon(Icons.flip_rounded),
                          style: TextButton.styleFrom(foregroundColor: _paper),
                          label: Text(l.vinylFlip),
                        ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: _busy ? null : _toggle,
                        style: FilledButton.styleFrom(
                          foregroundColor: _ink,
                          backgroundColor: _paper,
                          disabledForegroundColor: _ink,
                          disabledBackgroundColor: _paper,
                          minimumSize: const Size(108, 46),
                        ),
                        icon: Icon(
                          playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                        label: Text(playing ? l.vinylLift : l.vinylDrop),
                      ),
                      if (_canFlip) ...[
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: _busy
                              ? null
                              : () => setState(() => _auto = !_auto),
                          style: TextButton.styleFrom(
                            foregroundColor: _auto ? _amber : Colors.white70,
                          ),
                          icon: Icon(
                            _auto
                                ? Icons.toggle_on_rounded
                                : Icons.toggle_off_rounded,
                            size: 28,
                          ),
                          label: Text(l.vinylAuto),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!compact || _ended || _failed)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _failed
                          ? l.vinylFailed
                          : _ended
                          ? l.vinylSideEnd
                          : _canFlip
                          ? l.vinylDeckHint
                          : widget.album.artist,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
