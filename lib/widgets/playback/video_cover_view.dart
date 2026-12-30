import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:vynody_video_player_linux/vynody_video_player_linux.dart';

/// Plays a muted, looping local H.264 video cover in the playback page.
///
/// Always displays [fallback] until the first video frame is ready, and
/// silently falls back to [fallback] if initialization or decoding fails.
/// Pauses automatically when the app moves to the background or when
/// [shouldPlay] becomes `false`.
class VideoCoverView extends StatefulWidget {
  const VideoCoverView({
    super.key,
    required this.videoPath,
    required this.fallback,
    this.shouldPlay = true,
    this.fit = BoxFit.cover,
    this.onReadyChanged,
  });

  final String videoPath;
  final Widget fallback;
  final bool shouldPlay;
  final BoxFit fit;

  /// Called when the video transitions between ready and not-ready states.
  final ValueChanged<bool>? onReadyChanged;

  @override
  State<VideoCoverView> createState() => _VideoCoverViewState();
}

class _VideoCoverViewState extends State<VideoCoverView>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  LinuxVideoInfo? _linuxInfo;
  bool _ready = false;
  bool _failed = false;
  bool _lastReportedReady = false;
  bool _appResumed = true;
  bool _tickerEnabled = true;
  int _generation = 0;

  void _reportReady(bool ready) {
    if (_lastReportedReady == ready) return;
    _lastReportedReady = ready;
    widget.onReadyChanged?.call(ready);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initPlayer(widget.videoPath));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    if (_tickerEnabled != tickerEnabled) {
      _tickerEnabled = tickerEnabled;
      unawaited(_syncPlaybackState());
    }
  }

  @override
  void didUpdateWidget(VideoCoverView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoPath != widget.videoPath) {
      unawaited(_initPlayer(widget.videoPath));
    } else if (oldWidget.shouldPlay != widget.shouldPlay) {
      unawaited(_syncPlaybackState());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final isDesktop =
        Platform.isWindows || Platform.isMacOS || Platform.isLinux;
    final resumed =
        state == AppLifecycleState.resumed ||
        (isDesktop && state == AppLifecycleState.inactive);
    if (_appResumed != resumed) {
      _appResumed = resumed;
      unawaited(_syncPlaybackState());
    }
  }

  bool get _effectivePlay => widget.shouldPlay && _appResumed && _tickerEnabled;

  Future<void> _initPlayer(String path) async {
    final gen = ++_generation;
    await _disposePlayer();
    if (!mounted || gen != _generation) return;

    setState(() {
      _ready = false;
      _failed = false;
    });
    _reportReady(false);

    if (path.isEmpty || !File(path).existsSync()) { // scoped_file_access: allow-private-io
      if (mounted && gen == _generation) {
        setState(() => _failed = true);
        _reportReady(false);
      }
      return;
    }

    try {
      if (Platform.isLinux) {
        final info = await VynodyVideoPlayerLinux().create(path, looping: true);
        if (!mounted || gen != _generation) {
          unawaited(VynodyVideoPlayerLinux().dispose(info.textureId));
          return;
        }
        if (_effectivePlay) {
          await VynodyVideoPlayerLinux().play(info.textureId);
          if (!mounted || gen != _generation) {
            unawaited(VynodyVideoPlayerLinux().dispose(info.textureId));
            return;
          }
        }
        _linuxInfo = info;
        setState(() => _ready = true);
        _reportReady(true);
        return;
      }

      final controller = VideoPlayerController.file(
        File(path), // scoped_file_access: allow-private-io
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      var transferred = false;
      try {
        await controller.initialize();
        if (!mounted || gen != _generation) return;
        await controller.setVolume(0);
        if (!mounted || gen != _generation) return;
        await controller.setLooping(true);
        if (!mounted || gen != _generation) return;
        if (_effectivePlay) {
          await controller.play();
          if (!mounted || gen != _generation) return;
        }
        _controller = controller;
        transferred = true;
        setState(() => _ready = true);
        _reportReady(true);
      } finally {
        if (!transferred) {
          try {
            await controller.dispose();
          } catch (_) {}
        }
      }
    } catch (e) {
      debugPrint('[VideoCoverView] failed to init $path: $e');
      if (mounted && gen == _generation) {
        setState(() {
          _ready = false;
          _failed = true;
        });
        _reportReady(false);
      }
    }
  }

  Future<void> _syncPlaybackState() async {
    if (!_ready || _failed) return;
    final play = _effectivePlay;
    try {
      if (Platform.isLinux) {
        final info = _linuxInfo;
        if (info == null) return;
        if (play) {
          await VynodyVideoPlayerLinux().play(info.textureId);
        } else {
          await VynodyVideoPlayerLinux().pause(info.textureId);
        }
        return;
      }
      final controller = _controller;
      if (controller == null) return;
      if (play) {
        await controller.play();
      } else {
        await controller.pause();
      }
    } catch (e) {
      debugPrint('[VideoCoverView] playback toggle failed: $e');
    }
  }

  Future<void> _disposePlayer() async {
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      try {
        await controller.dispose();
      } catch (_) {}
    }

    final info = _linuxInfo;
    _linuxInfo = null;
    if (info != null) {
      try {
        await VynodyVideoPlayerLinux().dispose(info.textureId);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _generation++;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_disposePlayer());
    super.dispose();
  }

  Widget _buildVideoSurface() {
    if (Platform.isLinux) {
      final info = _linuxInfo;
      if (info == null || info.width <= 0 || info.height <= 0) {
        return const SizedBox.shrink();
      }
      return FittedBox(
        fit: widget.fit,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: info.width.toDouble(),
          height: info.height.toDouble(),
          child: Texture(textureId: info.textureId),
        ),
      );
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }
    final size = controller.value.size;
    if (size.width <= 0 || size.height <= 0) {
      return VideoPlayer(controller);
    }
    return FittedBox(
      fit: widget.fit,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: VideoPlayer(controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showVideo = _ready && !_failed;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.fallback,
        if (showVideo)
          AnimatedOpacity(
            opacity: showVideo ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 220),
            child: _buildVideoSurface(),
          ),
      ],
    );
  }
}
