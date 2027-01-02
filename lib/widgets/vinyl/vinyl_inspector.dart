import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_service.dart' show VinylTransport;
import 'package:vynody/widgets/artwork_fade.dart' show kArtworkFadeInDuration;
import 'vinyl_side.dart';
import 'vinyl_lyrics.dart';
import 'vinyl_unwrap_store.dart';

part 'vinyl_booklet.dart';
part 'vinyl_booklet_print.dart';
part 'vinyl_booklet_progress.dart';
part 'vinyl_page_curl.dart';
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
    this.artwork,
    this.buildArtwork,
    this.year,
    this.albumKey,
    this.loadOriginal,
    this.readLyrics,
    this.createTransport,
  }) : assert(artwork != null || buildArtwork != null);
  final Widget child;
  final Widget? artwork;
  final Widget Function(ValueChanged<bool> onImageLoaded)? buildArtwork;
  final String title, artist;
  final String? year;
  final String? albumKey;
  final List<MusicFile> tracks;
  final Future<Widget?> Function(ValueChanged<bool> onImageLoaded)? loadOriginal;
  final VinylLyricsReader? readLyrics;
  final VinylTransport Function(List<MusicFile>)? createTransport;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context)!.vinylInspect,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          final box = context.findRenderObject()! as RenderBox;
          final overlay = Navigator.of(
            context,
            rootNavigator: true,
          ).overlay!.context.findRenderObject();
          final origin = MatrixUtils.transformRect(
            box.getTransformTo(overlay),
            Offset.zero & box.size,
          );
          void open(bool initiallyUnwrapped) {
            showGeneralDialog<void>(
              context: context,
              barrierDismissible: true,
              barrierLabel: MaterialLocalizations.of(
                context,
              ).modalBarrierDismissLabel,
              barrierColor: Colors.transparent,
              transitionDuration: const Duration(milliseconds: 440),
              transitionBuilder: (_, _, _, child) => child,
              pageBuilder: (_, animation, _) => _Inspector(
                this,
                origin,
                animation,
                initiallyUnwrapped: initiallyUnwrapped,
              ),
            );
          }

          final key = albumKey;
          if (key != null && key.isNotEmpty) {
            final unwrapped = await VinylUnwrapStore.isUnwrapped(key);
            if (!context.mounted) return;
            open(unwrapped);
          } else {
            open(false);
          }
        },
        child: child,
      ),
    ),
  );
}

enum _Drag { rotate, peel, pull, spin, zoom, mount, booklet }

class _Inspector extends StatefulWidget {
  const _Inspector(
    this.album,
    this.origin,
    this.entrance, {
    this.initiallyUnwrapped = false,
  });
  final VinylCover album;
  final Rect origin;
  final Animation<double> entrance;
  final bool initiallyUnwrapped;
  @override
  State<_Inspector> createState() => _InspectorState();
}

class _InspectorState extends State<_Inspector> with TickerProviderStateMixin {
  late final _motion = AnimationController(vsync: this);
  late final _spin = AnimationController.unbounded(vsync: this);
  late final ValueNotifier<bool> _artworkOpaque =
      ValueNotifier<bool>(widget.album.buildArtwork == null);
  late final ValueNotifier<Widget?> _originalNotifier =
      ValueNotifier<Widget?>(null);
  late final Widget _baseArtwork =
      widget.album.buildArtwork?.call(_onArtworkLoaded) ??
          widget.album.artwork!;
  // Keep Stack mounted permanently so _baseArtwork never remounts when HD arrives.
  late final Widget _liveArtwork = ValueListenableBuilder<Widget?>(
    valueListenable: _originalNotifier,
    builder: (_, original, base) => Stack(
      fit: StackFit.expand,
      children: [
        base!,
        ?original,
      ],
    ),
    child: _baseArtwork,
  );
  // 0 未拆封，1 已拆封且盘沿外露，2 已取出。
  late double _progress = widget.initiallyUnwrapped ? 1 : 0;
  late bool _persistedUnwrapped = widget.initiallyUnwrapped;
  double _yaw = -.34, _pitch = -.15, _zoom = 1;
  double _startZoom = 1;
  _Drag? _drag;
  Offset _down = Offset.zero;
  Offset _last = Offset.zero;
  double _startProgress = 0;
  Offset _pullAxis = Offset.zero;
  void Function()? _frame;
  bool? _mountedFront;
  Rect? _ejectFrom;
  final _artKey = GlobalKey();
  _Booklet? _booklet;
  late bool _artworkLoaded = widget.album.buildArtwork == null;
  bool _sampledInk = false;
  bool _samplingInk = false;
  bool _bookletColorLocked = false;
  Timer? _fadeTimer;
  bool _reading = false;
  double _bookPull = 0;
  bool get _canMount =>
      widget.album.createTransport != null && widget.album.tracks.isNotEmpty;

  void _mount(bool front) {
    _spin.stop();
    if (_booklet != null) _bookletColorLocked = true;
    setState(() => _mountedFront = front || widget.album.tracks.length == 1);
  }

  void _eject(bool front, double angle, RenderBox record) {
    // 以实际布局为起点，包含唱机的缩放、安全区和横竖屏偏移。
    _ejectFrom = MatrixUtils.transformRect(
      record.getTransformTo(context.findRenderObject()),
      Offset.zero & record.size,
    );
    _spin.value = front ? angle : -angle;
    _zoom = 1;
    _frame = () {
      final t = Curves.easeInOut.transform(_motion.value);
      _yaw = front ? -.13 * t : math.pi;
      _pitch = -.15 * t;
      if (_motion.value == 1) {
        _mountedFront = null;
        _ejectFrom = null;
      }
    };
    _motion.duration = const Duration(milliseconds: 720);
    _motion.forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    _motion.addListener(() => setState(() => _frame?.call()));
    final load = widget.album.loadOriginal;
    if (load != null) {
      unawaited(
        load(_onArtworkLoaded)
            .then((resolved) {
              if (mounted && resolved != null) {
                _originalNotifier.value = resolved;
              }
            })
            .catchError((_) {}),
      );
    }
    final read = widget.album.readLyrics;
    if (read != null) unawaited(_checkLyrics(read));
  }

  void _onArtworkLoaded(bool immediate) {
    if (_artworkLoaded &&
        _artworkOpaque.value &&
        (_sampledInk || _bookletColorLocked)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _artworkLoaded = true;
      if (immediate) {
        _fadeTimer?.cancel();
        _fadeTimer = null;
        _artworkOpaque.value = true;
        if (_booklet != null && !_bookletColorLocked && !_sampledInk) {
          unawaited(_sampleInk());
        }
      } else if (!_artworkOpaque.value && _fadeTimer == null) {
        _fadeTimer = Timer(
          kArtworkFadeInDuration + const Duration(milliseconds: 40),
          () {
            _fadeTimer = null;
            if (!mounted) return;
            _artworkOpaque.value = true;
            if (_booklet != null && !_bookletColorLocked && !_sampledInk) {
              unawaited(_sampleInk());
            }
          },
        );
      }
    });
  }

  Future<void> _checkLyrics(VinylLyricsReader read) async {
    try {
      final lyrics = await readVinylLyrics(widget.album.tracks, read);
      if (!mounted || lyrics == null) return;
      setState(
        () => _booklet = _Booklet(
          widget.album,
          lyrics,
          artwork: _liveArtwork,
          artworkOpaque: _artworkOpaque,
        ),
      );
      if (_progress > 1 || _mountedFront != null) {
        _bookletColorLocked = true;
      } else if (_artworkOpaque.value && !_bookletColorLocked) {
        unawaited(_sampleInk());
      }
    } catch (error) {
      debugPrint('[Vinyl] Booklet unavailable: $error');
    }
  }

  // Wait for real opaque artwork so we never sample placeholder cardstock.
  Future<void> _sampleInk() async {
    final book = _booklet;
    if (book == null ||
        _sampledInk ||
        _samplingInk ||
        _bookletColorLocked ||
        !_artworkOpaque.value) {
      return;
    }
    _samplingInk = true;
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || _bookletColorLocked || _sampledInk) return;
      final art = _artKey.currentContext?.findRenderObject();
      if (art is! RenderRepaintBoundary || !art.hasSize || art.size.isEmpty) {
        return;
      }
      final result = await _coverInk(art);
      if (!mounted || _bookletColorLocked || _sampledInk) return;
      if (result.opaque) {
        _sampledInk = true;
        final color = result.color;
        if (color != null && _booklet != null) {
          setState(() => _booklet = _booklet!.withInk(color));
        }
      }
    } catch (error) {
      debugPrint('[Vinyl] Using default booklet ink: $error');
    } finally {
      _samplingInk = false;
    }
  }

  Future<void> _takeBooklet(_Projection p) async {
    _bookletColorLocked = true;
    final origin = p.bookCenter(_bookPull);
    setState(() {
      _reading = true;
      _bookPull = 0;
    });
    await _booklet!.open(context, origin);
    if (mounted) setState(() => _reading = false);
  }

  @override
  void dispose() {
    _fadeTimer?.cancel();
    _artworkOpaque.dispose();
    _originalNotifier.dispose();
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
    final unwrapped = target >= 1;
    if (unwrapped != _persistedUnwrapped) {
      _persistedUnwrapped = unwrapped;
      final key = widget.album.albumKey;
      if (key != null && key.isNotEmpty) {
        unawaited(VinylUnwrapStore.setUnwrapped(key, unwrapped));
      }
    }
    if (target > 1 && _booklet != null) {
      _bookletColorLocked = true;
    } else if (unwrapped) {
      unawaited(_sampleInk());
    }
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
    } else if (_progress == 2 && _booklet != null && p.onBooklet(_down)) {
      _drag = _Drag.booklet;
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
        case _Drag.booklet:
          final offset = pos - _down;
          _bookPull =
              ((offset.dx * _pullAxis.dx + offset.dy * _pullAxis.dy) / p.scale)
                  .clamp(0.0, 265.0);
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
          if (_progress > 1 && _booklet != null) {
            _bookletColorLocked = true;
          }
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
      case _Drag.booklet:
        if (_bookPull * p.scale > 22) {
          _takeBooklet(p);
        } else {
          _bookPull = 0;
        }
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
                        child: RepaintBoundary(
                          key: _artKey,
                          child: SizedBox.square(
                            dimension: _side,
                            child: _liveArtwork,
                          ),
                        ),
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
              final ejecting = _ejectFrom != null;
              // 两组标题和操作栏错开显隐，避免叠字。
              const fadeOut = Interval(.04, .50, curve: Curves.easeInOut);
              const fadeIn = Interval(.42, .94, curve: Curves.easeInOut);
              final fade = ejecting ? fadeOut.transform(_motion.value) : 0.0;
              final reveal = ejecting ? fadeIn.transform(_motion.value) : 1.0;
              final p = _Projection(
                size: size,
                yaw: _yaw * t,
                pitch: _pitch * t,
                zoom: _zoom,
                progress: _progress * t,
                entrance: t,
                origin: widget.origin,
                ejectFrom: _ejectFrom,
                ejectProgress: _motion.value,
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
                      opacity: t * (1 - fade),
                      child: _Turntable(
                        booklet: _booklet,
                        entrance: widget.entrance,
                        album: album,
                        artwork: _liveArtwork,
                        artworkOpaque: _artworkOpaque,
                        front: _mountedFront!,
                        onOpenBooklet: () => _bookletColorLocked = true,
                        onEject: _eject,
                        ejecting: ejecting,
                      ),
                    ),
                  if (_mountedFront == null || ejecting) ...[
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
                              _booklet != null &&
                              p.onBooklet(d.localPosition)) {
                            _takeBooklet(p);
                            return;
                          }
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
                          _liveArtwork,
                          _progress * t,
                          _spin,
                          sleeveOpacity: reveal,
                          artworkOpaque: _artworkOpaque,
                          film: _progress.clamp(0.0, 1.0),
                          booklet: _reading ? null : _booklet,
                          bookPull: _bookPull,
                          drag: _drag == _Drag.mount
                              ? _last - _down
                              : Offset.zero,
                        ),
                      ),
                    ),
                    Opacity(
                      opacity: t * reveal,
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
                                  if (stage == 2 && _booklet != null)
                                    IconButton(
                                      key: const ValueKey('vinyl-booklet'),
                                      tooltip: l.vinylBooklet,
                                      color: _paper,
                                      icon: const Icon(Icons.menu_book_rounded),
                                      onPressed: busy
                                          ? null
                                          : () => _takeBooklet(p),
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
                                          disabledBackgroundColor: ejecting
                                              ? _amber
                                              : null,
                                          disabledForegroundColor: ejecting
                                              ? _ink
                                              : null,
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
                  if (ejecting) const AbsorbPointer(),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
