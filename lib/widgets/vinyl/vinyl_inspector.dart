import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_service.dart' show VinylTransport;
import 'vinyl_side.dart';

part 'vinyl_geometry.dart';
part 'vinyl_print.dart';
part 'turntable.dart';
part 'turntable_paint.dart';

/// 在原封面上添加检视入口。只在打开时构建大图，并保留原页面自己的转场。
class VinylCover extends StatelessWidget {
  const VinylCover({
    super.key,
    required this.child,
    required this.title,
    required this.artist,
    required this.tracks,
    required this.artwork,
    this.year,
    this.loadOriginal,
    this.createTransport,
  });
  final Widget child, artwork;
  final String title, artist;
  final String? year;
  final List<MusicFile> tracks;
  final Future<Widget?> Function()? loadOriginal;
  final VinylTransport Function(List<MusicFile>)? createTransport;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context)!.vinylInspect,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          final box = context.findRenderObject()! as RenderBox;
          final overlay = Navigator.of(
            context,
            rootNavigator: true,
          ).overlay!.context.findRenderObject();
          final origin = MatrixUtils.transformRect(
            box.getTransformTo(overlay),
            Offset.zero & box.size,
          );
          final original = loadOriginal?.call().onError((_, _) => null);
          showGeneralDialog<void>(
            context: context,
            barrierDismissible: true,
            barrierLabel: MaterialLocalizations.of(
              context,
            ).modalBarrierDismissLabel,
            barrierColor: Colors.transparent,
            transitionDuration: const Duration(milliseconds: 440),
            transitionBuilder: (_, _, _, child) => child,
            pageBuilder: (_, animation, _) =>
                _Inspector(this, origin, animation, original),
          );
        },
        child: child,
      ),
    ),
  );
}

enum _Drag { rotate, peel, pull, spin, zoom, mount }

class _Inspector extends StatefulWidget {
  const _Inspector(this.album, this.origin, this.entrance, this.original);
  final VinylCover album;
  final Rect origin;
  final Animation<double> entrance;
  final Future<Widget?>? original;
  @override
  State<_Inspector> createState() => _InspectorState();
}

class _InspectorState extends State<_Inspector> with TickerProviderStateMixin {
  late final _motion = AnimationController(vsync: this);
  late final _spin = AnimationController.unbounded(vsync: this);
  late final _original = FutureBuilder<Widget?>(
    future: widget.original,
    builder: (_, snapshot) => snapshot.data ?? widget.album.artwork,
  );
  // 0 未拆封，1 已拆封且盘沿外露，2 已取出。
  double _progress = 0, _yaw = -.34, _pitch = -.15, _zoom = 1;
  double _startZoom = 1;
  _Drag? _drag;
  Offset _down = Offset.zero;
  Offset _last = Offset.zero;
  double _startProgress = 0;
  Offset _pullAxis = Offset.zero;
  void Function()? _frame;
  bool? _mountedFront;
  bool get _canMount =>
      widget.album.createTransport != null && widget.album.tracks.isNotEmpty;

  void _mount(bool front) {
    _spin.stop();
    setState(() => _mountedFront = front || widget.album.tracks.length == 1);
  }

  @override
  void initState() {
    super.initState();
    _motion.addListener(() => setState(() => _frame?.call()));
  }

  @override
  void dispose() {
    _motion.dispose();
    _spin.dispose();
    super.dispose();
  }

  void _move({
    double? progress,
    double? yaw,
    double? pitch,
    double? zoom,
    int ms = 460,
  }) {
    final from = _progress, x = _yaw, y = _pitch, s = _zoom;
    final to = progress ?? from;
    if (to < 2) _spin.stop();
    _frame = () {
      final t = Curves.easeOutCubic.transform(_motion.value);
      _progress = ui.lerpDouble(
        from,
        to,
        Curves.easeInOut.transform(_motion.value),
      )!;
      _yaw = ui.lerpDouble(x, yaw ?? x, t)!;
      _pitch = ui.lerpDouble(y, pitch ?? y, t)!;
      _zoom = ui.lerpDouble(s, zoom ?? s, t)!;
      if (_motion.value == 1) {
        if (from < 2 && to == 2) _coast(3.3);
        if (to == 0) _spin.value = 0;
        _yaw %= 2 * math.pi;
        if (_yaw > math.pi) _yaw -= 2 * math.pi;
      }
    };
    _motion.duration = Duration(milliseconds: ms);
    _motion.forward(from: 0);
  }

  void _coast(double speed) {
    _spin.animateWith(
      FrictionSimulation(
        .30,
        _spin.value,
        speed.clamp(-19, 19),
        tolerance: const Tolerance(velocity: .04),
      ),
    );
  }

  double _nearest(double target) =>
      _yaw + math.atan2(math.sin(target - _yaw), math.cos(target - _yaw));

  void _stage(double target) {
    _move(
      progress: target,
      yaw: _nearest(target == 2 ? -.13 : -.34),
      pitch: -.15,
      zoom: 1,
      ms: 650,
    );
  }

  void _start(ScaleStartDetails d, _Projection p) {
    _startZoom = _zoom;
    if (_motion.isAnimating) return;
    _startProgress = _progress;
    _pullAxis = p.outward;
    if (d.pointerCount >= 2) {
      _drag = _Drag.zoom;
    } else if (_progress == 0 && p.onStrip(_down)) {
      _drag = _Drag.peel;
    } else if (_progress == 1 && p.onRim(_down)) {
      _drag = _Drag.pull;
    } else if (_progress == 2 &&
        (p.onRecord(_down)?.distance ?? double.infinity) <= _radius) {
      _drag = _canMount && p.onRecord(_down)!.distance > _radius - 39
          ? _Drag.mount
          : _Drag.spin;
      _last = _down;
      _spin.stop();
    } else {
      _drag = _Drag.rotate;
    }
  }

  void _update(ScaleUpdateDetails d, _Projection p) {
    if (_drag == null) return;
    final delta = d.focalPointDelta;
    final pos = d.localFocalPoint;
    _last = pos;
    final extent = _side * p.scale;
    if (d.pointerCount >= 2 && _drag == _Drag.rotate) _drag = _Drag.zoom;
    setState(() {
      switch (_drag!) {
        case _Drag.mount:
          break;
        case _Drag.rotate:
          _yaw += delta.dx * 3.8 / extent;
          _pitch = (_pitch - delta.dy * 3.8 / extent).clamp(-1.48, 1.48);
        case _Drag.zoom:
          _zoom = (_startZoom * d.scale).clamp(.65, 2.2);
        case _Drag.peel:
          _progress = ((pos.dy - _down.dy) / (.83 * extent)).clamp(0, 1);
        case _Drag.pull:
          final offset = pos - _down;
          final distance = offset.dx * _pullAxis.dx + offset.dy * _pullAxis.dy;
          _progress = 1 + (distance / (.40 * extent)).clamp(0, 1);
        case _Drag.spin:
          final a = p.onRecord(pos - delta), b = p.onRecord(pos);
          if (a == null || b == null || a.distance < 16 || b.distance < 16) {
            return;
          }
          _spin.value += math.atan2(
            a.dx * b.dy - a.dy * b.dx,
            a.dx * b.dx + a.dy * b.dy,
          );
      }
    });
  }

  void _end(ScaleEndDetails d, _Projection p) {
    final mode = _drag;
    setState(() => _drag = null);
    final speed = d.velocity.pixelsPerSecond;
    switch (mode) {
      case _Drag.mount:
        if ((_last - _down).distance > 45) _mount(p.front);
      case _Drag.peel:
      case _Drag.pull:
        _stage(
          _progress - _startProgress > .32
              ? _startProgress + 1
              : _startProgress,
        );
      case _Drag.spin:
        final r = _last - p.discCenter;
        if (r.distance > 12) {
          final velocity =
              (r.dx * speed.dy - r.dy * speed.dx) / r.distanceSquared;
          if (velocity.abs() > .05) _coast(velocity * (p.front ? 1 : -1));
        }
      case _Drag.rotate:
        if (speed.distance > 90) {
          _move(
            yaw: _yaw + (speed.dx * .00065).clamp(-1.8, 1.8),
            pitch: (_pitch - speed.dy * .00045).clamp(-1.48, 1.48),
            ms: 510,
          );
        }
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final album = widget.album;
    final l = AppLocalizations.of(context)!;
    return Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.biggest;
          final compact = size.height < 500;
          return AnimatedBuilder(
            animation: widget.entrance,
            child: RepaintBoundary(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Color(0xff101014)),
                  Opacity(
                    opacity: .36,
                    child: ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(
                        sigmaX: 65,
                        sigmaY: 65,
                        tileMode: TileMode.clamp,
                      ),
                      child: FittedBox(
                        fit: BoxFit.cover,
                        clipBehavior: Clip.hardEdge,
                        child: album.artwork,
                      ),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        radius: .84,
                        colors: [Colors.transparent, Color(0xb509090d)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            builder: (context, background) {
              final t = Curves.easeInOutCubic.transform(widget.entrance.value);
              final p = _Projection(
                size: size,
                yaw: _yaw * t,
                pitch: _pitch * t,
                zoom: _zoom,
                progress: _progress * t,
                entrance: t,
                origin: widget.origin,
              );
              final stage = _progress.round();
              final action = [
                l.vinylUnwrap,
                l.vinylExtract,
                l.vinylReturn,
              ][stage];
              final hint = [
                l.vinylSealedHint,
                l.vinylOpenHint,
                l.vinylSpinHint,
              ][stage];
              final busy = _motion.isAnimating || _drag != null;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(opacity: t, child: background),
                  if (_mountedFront != null)
                    Opacity(
                      opacity: t,
                      child: _Turntable(
                        entrance: widget.entrance,
                        album: album,
                        front: _mountedFront!,
                        onEject: (front) {
                          setState(() {
                            _mountedFront = null;
                            _yaw = front ? -.13 : math.pi;
                            _pitch = -.15;
                            _zoom = 1;
                          });
                        },
                      ),
                    )
                  else ...[
                    Listener(
                      onPointerDown: (e) => _down = e.localPosition,
                      onPointerSignal: (e) {
                        if (e is PointerScrollEvent && !busy) {
                          setState(
                            () => _zoom =
                                (_zoom * math.exp(-e.scrollDelta.dy * .0015))
                                    .clamp(.65, 2.2),
                          );
                        }
                      },
                      child: GestureDetector(
                        key: const ValueKey('vinyl-stage'),
                        behavior: HitTestBehavior.opaque,
                        onScaleStart: (d) => _start(d, p),
                        onScaleUpdate: (d) => _update(d, p),
                        onScaleEnd: (d) => _end(d, p),
                        onTapUp: (d) {
                          if (busy) return;
                          if (stage == 0 && p.onStrip(d.localPosition)) {
                            _stage(1);
                          }
                          if (stage == 1 && p.onRim(d.localPosition)) _stage(2);
                          if (stage == 2 &&
                              (p.onRecord(d.localPosition)?.distance ??
                                      double.infinity) <
                                  _radius) {
                            if (_spin.isAnimating) {
                              _spin.stop();
                            } else {
                              _coast(6);
                            }
                          }
                        },
                        child: _VinylScene(
                          p,
                          album,
                          _original,
                          _progress * t,
                          _spin,
                          drag: _drag == _Drag.mount
                              ? _last - _down
                              : Offset.zero,
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: t,
                      child: SafeArea(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: compact ? 4 : 16,
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    tooltip: l.reset,
                                    color: Colors.white,
                                    icon: const Icon(Icons.restart_alt_rounded),
                                    onPressed: busy ? null : () => _stage(0),
                                  ),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Text(
                                          album.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (!compact)
                                          Text(
                                            album.artist,
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l.close,
                                    color: Colors.white,
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () => Navigator.pop(context),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    OutlinedButton.icon(
                                      onPressed: busy
                                          ? null
                                          : () => _move(
                                              yaw: _nearest(
                                                p.front ? math.pi : 0,
                                              ),
                                              pitch: 0,
                                            ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        disabledForegroundColor: Colors.white70,
                                        side: const BorderSide(
                                          color: Colors.white30,
                                        ),
                                        minimumSize: const Size(92, 46),
                                      ),
                                      icon: const Icon(Icons.flip_rounded),
                                      label: Text(l.vinylFlip),
                                    ),
                                    const SizedBox(width: 12),
                                    FilledButton.icon(
                                      key: const ValueKey('vinyl-action'),
                                      onPressed: busy
                                          ? null
                                          : () => _stage(stage == 1 ? 2 : 1),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: _paper,
                                        foregroundColor: _ink,
                                        disabledBackgroundColor: _paper,
                                        disabledForegroundColor: _ink,
                                        minimumSize: const Size(136, 46),
                                      ),
                                      icon: Icon(
                                        [
                                          Icons
                                              .keyboard_double_arrow_down_rounded,
                                          Icons.album_outlined,
                                          Icons.keyboard_return_rounded,
                                        ][stage],
                                      ),
                                      label: Text(action),
                                    ),
                                    if (stage == 2 && _canMount) ...[
                                      const SizedBox(width: 12),
                                      FilledButton.icon(
                                        key: const ValueKey('vinyl-mount'),
                                        onPressed: busy
                                            ? null
                                            : () => _mount(p.front),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: _amber,
                                          foregroundColor: _ink,
                                          minimumSize: const Size(110, 46),
                                        ),
                                        icon: const Icon(Icons.album_rounded),
                                        label: Text(l.vinylMount),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (!compact) ...[
                                const SizedBox(height: 14),
                                Text(
                                  hint,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}
