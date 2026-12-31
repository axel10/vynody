import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_core/audio_core.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/audio/audio_service.dart';
import 'package:vynody/player/metadata/artwork_resolver.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/memory_trace.dart';
import 'package:vynody/widgets/playback/playback_cover_flight.dart';
import 'package:vynody/widgets/playback/song_rating_overlay.dart';
import 'package:vynody/widgets/playback/video_cover_view.dart';
import 'package:vynody/widgets/playback_ui_tuning.dart';

import 'package:vynody/utils/app_icons.dart';
class CoverCarousel extends ConsumerStatefulWidget {
  const CoverCarousel({
    super.key,
    required this.playlist,
    required this.currentIndex,
    required this.audioService,
    this.onPageChanged,
    this.onAnimationComplete,
    this.isLandscape = false,
    this.isNext,
    this.displaySize,
    this.cacheWidthSize,
    this.endRect,
    this.enableVideoCover = true,
  });

  final List<MusicFile> playlist;
  final int currentIndex;
  final AudioService audioService;
  final Function(int)? onPageChanged;
  final void Function(Uint8List? artworkBytes, String? sourcePath)?
  onAnimationComplete;
  final bool isLandscape;
  final bool? isNext;
  final double? displaySize;
  final double? cacheWidthSize;
  final Rect? endRect;
  final bool enableVideoCover;

  @override
  ConsumerState<CoverCarousel> createState() => _CoverCarouselState();
}

class _CoverCarouselState extends ConsumerState<CoverCarousel>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late int _currentPage;
  bool _isDragging = false;
  final Map<int, int> _indexOverrides = {};
  final Map<String, ({Uint8List? bytes, String? path})> _loadedCoversByPath = {};

  static const double _swipeThreshold = 0.2;
  static const double _resistanceFactor = 0.2;

  void _logCarouselTrace(String message) {
    if (!kDebugMode) return;
    // debugPrint('[CoverCarousel][Trace] $message');
  }

  @override
  void initState() {
    super.initState();
    _currentPage = widget.currentIndex;
    _animationController = AnimationController.unbounded(
      vsync: this,
      duration: const Duration(milliseconds: 400),
      value: widget.currentIndex.toDouble(),
    );
  }

  bool _isPlaylistSame(List<MusicFile> list1, List<MusicFile> list2) {
    if (identical(list1, list2)) return true;
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i].path != list2[i].path) return false;
    }
    return true;
  }

  @override
  void didUpdateWidget(CoverCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _logCarouselTrace(
      'didUpdateWidget currentIndex ${oldWidget.currentIndex} -> ${widget.currentIndex} '
      'currentPage=$_currentPage animValue=${_animationController.value}',
    );

    final bool playlistChanged = !_isPlaylistSame(oldWidget.playlist, widget.playlist);

    if (widget.currentIndex != oldWidget.currentIndex || playlistChanged) {
      final bool tickerEnabled = TickerMode.valuesOf(context).enabled;
      final double flightProgress = ref
          .read(playbackCoverFlightControllerProvider)
          .coverFlightProgressNotifier
          .value;
      if (playlistChanged || !tickerEnabled || flightProgress < 0.95) {
        _animationController.stop();
        _indexOverrides.clear();
        _currentPage = widget.currentIndex;
        _animationController.value = widget.currentIndex.toDouble();
        _notifyAnimationComplete(widget.currentIndex);
      } else if (widget.currentIndex != _currentPage) {
        final oldIndex = _currentPage;
        final newIndex = widget.currentIndex;

        if (_animationController.isAnimating || _indexOverrides.isNotEmpty) {
          _animationController.stop();
          _indexOverrides.clear();
          _animationController.value = oldIndex.toDouble();
        }

        final bool isForward = widget.isNext ?? (newIndex > oldIndex);
        final int step = isForward ? 1 : -1;
        final bool isDirectNeighbor = (newIndex - oldIndex == step);

        if (isDirectNeighbor) {
          _currentPage = newIndex;
          _animateToPage(newIndex);
        } else {
          _currentPage = newIndex;
          _animateVirtualStep(
            fromIndex: oldIndex,
            toIndex: newIndex,
            isForward: isForward,
          );
        }
      }
    }
  }

  void _animateVirtualStep({
    required int fromIndex,
    required int toIndex,
    required bool isForward,
  }) {
    _logCarouselTrace(
      '_animateVirtualStep from=$fromIndex to=$toIndex isForward=$isForward',
    );
    final int step = isForward ? 1 : -1;
    final int baseSlot = fromIndex;
    final int virtualTarget = baseSlot + step;

    _indexOverrides[virtualTarget] = toIndex;
    _animationController.value = baseSlot.toDouble();

    _animationController
        .animateTo(
          virtualTarget.toDouble(),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        )
        .then((_) {
          if (mounted && !_isDragging) {
            _logCarouselTrace(
              '_animateVirtualStep complete -> target=$toIndex '
              'currentVal=${_animationController.value}',
            );
            _animationController.value = toIndex.toDouble();
            _indexOverrides.clear();
            _notifyAnimationComplete(toIndex);
          }
        });
  }

  void _animateToPage(
    int page, {
    double? velocity,
    bool isUserGesture = false,
  }) {
    _logCarouselTrace(
      '_animateToPage page=$page velocity=$velocity '
      'currentVal=${_animationController.value} currentPage=$_currentPage',
    );
    final double currentVal = _animationController.value;
    final int targetPage = page.clamp(0, widget.playlist.length - 1);
    final double diff = targetPage - currentVal;

    if (diff == 0) {
      if (_currentPage != targetPage) {
        setState(() {
          _currentPage = targetPage;
        });
        if (isUserGesture) {
          widget.onPageChanged?.call(targetPage);
        }
      }
      _notifyAnimationComplete(targetPage);
      return;
    }

    if (_currentPage != targetPage) {
      setState(() {
        _currentPage = targetPage;
      });
      if (isUserGesture) {
        widget.onPageChanged?.call(targetPage);
      }
    }

    _animationController
        .animateTo(
          targetPage.toDouble(),
          duration: Duration(
            milliseconds: velocity != null && velocity.abs() > 400
                ? 250
                : 350,
          ),
          curve: Curves.easeOutCubic,
        )
        .then((_) {
          if (mounted && !_isDragging) {
            _logCarouselTrace(
              '_animateToPage complete -> page=$targetPage '
              'currentVal=${_animationController.value}',
            );
            _notifyAnimationComplete(targetPage);
          }
        });
  }

  void _notifyAnimationComplete(int page) {
    if (page < 0 || page >= widget.playlist.length) return;
    final currentSong = widget.playlist[page];
    String safeDecode(String uri) {
      try {
        return Uri.decodeFull(uri);
      } catch (_) {
        return uri;
      }
    }
    final decodedCurrent = safeDecode(currentSong.path);
    final loadedEntry = _loadedCoversByPath[currentSong.path] ??
        _loadedCoversByPath[decodedCurrent] ??
        _loadedCoversByPath.entries
            .firstWhereOrNull((e) => safeDecode(e.key) == decodedCurrent)
            ?.value;
    final loadedBytes = loadedEntry?.bytes ?? currentSong.artworkBytes;
    _logCarouselTrace(
      '_notifyAnimationComplete page=$page song=${currentSong.path} '
      'loadedBytes=${loadedBytes?.length ?? 0} '
      'artBytes=${currentSong.artworkBytes?.length ?? 0} '
      'artPath=${currentSong.artworkPath ?? '-'}',
    );

    if (loadedBytes != null) {
      widget.onAnimationComplete?.call(loadedBytes, currentSong.path);
      return;
    }

    if (currentSong.artworkBytes == null && currentSong.artworkPath == null) {
      widget.onAnimationComplete?.call(null, currentSong.path);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.playlist.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final bool isMiniCover = !widget.isLandscape && width <= 140.0;

        return GestureDetector(
          onHorizontalDragStart: (details) {
            final flightProgress = ref
                .read(playbackCoverFlightControllerProvider)
                .coverFlightProgressNotifier
                .value;
            if (flightProgress < 0.98) return;
            _isDragging = true;
            if (_animationController.isAnimating || _indexOverrides.isNotEmpty) {
              _animationController.stop();
              _animationController.value = _currentPage.toDouble();
              _indexOverrides.clear();
            }
          },
          onHorizontalDragUpdate: (details) {
            if (!_isDragging) return;

            final delta = details.primaryDelta ?? 0;
            double adjustedDelta = delta;

            if (isMiniCover) {
              final minVal = math.max(0, _currentPage - 1).toDouble();
              final maxVal = math.min(
                widget.playlist.length - 1,
                _currentPage + 1,
              ).toDouble();

              if (delta > 0 && _animationController.value <= minVal) {
                adjustedDelta *= _resistanceFactor;
              } else if (delta < 0 && _animationController.value >= maxVal) {
                adjustedDelta *= _resistanceFactor;
              }

              final nextVal = (_animationController.value - adjustedDelta / width)
                  .clamp(minVal - 0.3, maxVal + 0.3);
              _animationController.value = nextVal;
            } else {
              if (delta > 0 && _animationController.value <= 0) {
                adjustedDelta *= _resistanceFactor;
              } else if (delta < 0 &&
                  _animationController.value >= widget.playlist.length - 1) {
                adjustedDelta *= _resistanceFactor;
              }

              _animationController.value -= adjustedDelta / width;
            }
          },
          onHorizontalDragEnd: (details) {
            if (!_isDragging) return;

            final velocity = details.primaryVelocity ?? 0;
            final currentVal = _animationController.value;
            int targetPage;

            if (isMiniCover) {
              if (velocity.abs() > 400) {
                targetPage = velocity < 0 ? _currentPage + 1 : _currentPage - 1;
              } else {
                final diff = currentVal - _currentPage;
                if (diff > _swipeThreshold) {
                  targetPage = _currentPage + 1;
                } else if (diff < -_swipeThreshold) {
                  targetPage = _currentPage - 1;
                } else {
                  targetPage = currentVal.round();
                }
              }
            } else {
              if (velocity.abs() > 400) {
                if (velocity < 0) {
                  targetPage = math.max(_currentPage, currentVal.floor()) + 1;
                } else {
                  targetPage = math.min(_currentPage, currentVal.ceil()) - 1;
                }
              } else {
                final diff = currentVal - _currentPage;
                if (diff > _swipeThreshold) {
                  targetPage = math.max(_currentPage, currentVal.floor()) + 1;
                } else if (diff < -_swipeThreshold) {
                  targetPage = math.min(_currentPage, currentVal.ceil()) - 1;
                } else {
                  targetPage = currentVal.round();
                }
              }
            }

            targetPage = targetPage.clamp(0, widget.playlist.length - 1);

            _isDragging = false;
            _animateToPage(targetPage, velocity: velocity, isUserGesture: true);
          },
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Stack(
                clipBehavior: Clip.none,
                children: [..._buildItems(width)],
              );
            },
          ),
        );
      },
    );
  }

  List<Widget> _buildItems(double width) {
    final double value = _animationController.value;
    final int center = value.round();

    // Prune _loadedCoversByPath to release memory of non-visible/far covers
    if (_loadedCoversByPath.length > 20) {
      final visiblePaths = <String>{};
      for (final idx in [center - 2, center - 1, center, center + 1, center + 2]) {
        final actualIdx = _indexOverrides[idx] ?? idx;
        if (actualIdx >= 0 && actualIdx < widget.playlist.length) {
          visiblePaths.add(widget.playlist[actualIdx].path);
        }
      }
      _loadedCoversByPath.removeWhere((path, _) => !visiblePaths.contains(path));
    }

    final List<int> indices = [];

    indices.add(center);
    indices.add(center - 1);
    indices.add(center + 1);

    final List<int> uniqueIndices = indices.toSet().toList();
    uniqueIndices.sort((a, b) {
      final distA = (a - value).abs();
      final distB = (b - value).abs();
      return distB.compareTo(distA);
    });

    return uniqueIndices
        .where((idx) {
          final actualIdx = _indexOverrides[idx] ?? idx;
          return actualIdx >= 0 && actualIdx < widget.playlist.length;
        })
        .map((index) {
          final actualIndex = _indexOverrides[index] ?? index;
          final musicFile = widget.playlist[actualIndex];
          return _CoverItem(
            key: ValueKey('track_${musicFile.path}_slot_$index'),
            audioService: widget.audioService,
            musicFile: musicFile,
            animation: _animationController,
            itemIndex: index,
            width: width,
            displaySize: widget.displaySize,
            cacheWidthSize: widget.cacheWidthSize,
            endRect: widget.endRect,
            enableVideoCover: widget.enableVideoCover,
            onArtworkLoaded: (bytes, path) {
              if (bytes != null) {
                _loadedCoversByPath[musicFile.path] = (bytes: bytes, path: path);
                widget.audioService.setCachedArtwork(
                  musicFile.path,
                  bytes,
                  thumbnailPath: path,
                );
              }
              _logCarouselTrace(
                'onArtworkLoaded slot=$index actual=$actualIndex '
                'path=${musicFile.path} '
                'bytes=${bytes?.length ?? 0} sourcePath=${path ?? '-'} '
                'currentIndex=${widget.currentIndex}',
              );
              // 如果是当前播放曲目的封面加载完成，且轮播动画已静止，通知背景更新
              // 否则，由 _notifyAnimationComplete 在动画结束时统一通知，以维持背景延迟切换效果
              final isSettled = (_animationController.value - index).abs() < 0.01 &&
                  !_animationController.isAnimating &&
                  !_isDragging;
              final isCurrentIndexValid = widget.currentIndex >= 0 &&
                  widget.currentIndex < widget.playlist.length;
              if (isCurrentIndexValid &&
                  musicFile.path == widget.playlist[widget.currentIndex].path &&
                  bytes != null &&
                  isSettled) {
                widget.onAnimationComplete?.call(
                  bytes,
                  musicFile.path,
                );
              }
            },
          );
        })
        .toList();
  }
}

class _CoverItem extends ConsumerStatefulWidget {
  const _CoverItem({
    super.key,
    required this.audioService,
    required this.musicFile,
    required this.animation,
    required this.itemIndex,
    required this.width,
    this.displaySize,
    this.cacheWidthSize,
    this.endRect,
    this.enableVideoCover = true,
    this.onArtworkLoaded,
  });

  final AudioService audioService;
  final MusicFile musicFile;
  final Animation<double> animation;
  final int itemIndex;
  final double width;
  final double? displaySize;
  final double? cacheWidthSize;
  final Rect? endRect;
  final bool enableVideoCover;
  final void Function(Uint8List? bytes, String? path)? onArtworkLoaded;

  @override
  ConsumerState<_CoverItem> createState() => _CoverItemState();
}

class _CoverItemState extends ConsumerState<_CoverItem> {
  Uint8List? _artworkBytes;
  String? _artworkFilePath;
  String? _remoteArtworkUrl;
  bool _isLoaded = false;
  bool _hasLoadedHighRes = false;
  bool _isLoadScheduled = false;
  Timer? _loadTimer;

  bool get _isSettled {
    final double pageOffset = widget.animation.value - widget.itemIndex;
    return pageOffset.abs() < 0.01 && !widget.animation.isAnimating;
  }

  void _handleAnimationUpdate() {
    if (!mounted) return;
    if (_isSettled && !_hasLoadedHighRes) {
      _loadHighResArtwork();
    }
  }

  @override
  void initState() {
    super.initState();
    widget.animation.addListener(_handleAnimationUpdate);
    _loadArtwork();
  }

  @override
  void didUpdateWidget(_CoverItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeListener(_handleAnimationUpdate);
      widget.animation.addListener(_handleAnimationUpdate);
    }
    // If the path changed, we must reset everything
    //
    // 换封面 / 清封面时 `artworkPath`、`thumbnailPath` 也一定会变：磁盘上的封面
    // 文件按内容 md5 命名（见 Rust `generate_track_artwork`），换图必然换文件名。
    // 这里必须跟着重置本地状态 —— 否则 `_hasLoadedHighRes` 会拦住重新解析，
    // `_artworkBytes` 里那张旧图就再也换不掉了（播放页表现为「换完封面还是旧图」）。
    // 只认路径类字段的变化，不认 `artworkBytes`：同一张图会有缩略图/原图两种规格，
    // 播放预热写入原图不该触发重置，否则每次起播封面都闪一下。
    final bool artworkIdentityChanged =
        widget.musicFile.artworkPath != oldWidget.musicFile.artworkPath ||
        widget.musicFile.thumbnailPath != oldWidget.musicFile.thumbnailPath;

    if (oldWidget.musicFile.path != widget.musicFile.path ||
        artworkIdentityChanged) {
      _artworkBytes = null;
      _artworkFilePath = null;
      _remoteArtworkUrl = null;
      _isLoaded = false;
      _hasLoadedHighRes = false;
      _loadArtwork();
    }
    // If the path is the same but artwork appeared or hasn't been loaded yet, try loading again
    else if (widget.musicFile.artworkBytes != oldWidget.musicFile.artworkBytes ||
        (!_isLoaded &&
            _artworkBytes == null &&
            _artworkFilePath == null &&
            _remoteArtworkUrl == null)) {
      _loadArtwork();
    }
  }

  @override
  void dispose() {
    widget.animation.removeListener(_handleAnimationUpdate);
    _loadTimer?.cancel();
    // 轮播项自己缓存的封面原图字节，Item 销毁时必须放掉，
    // 否则它比页面活得久（Overlay/动画期）且没有任何回收入口。
    _artworkBytes = null;
    _artworkFilePath = null;
    _remoteArtworkUrl = null;
    super.dispose();
  }

  void _loadArtwork() {
    _loadTimer?.cancel();

    // Check if we can load instantly (already in cache or available or nearby)
    final cachedBytes = widget.audioService.getCachedArtwork(
      widget.musicFile.path,
    );
    final hasPriorityBytes = widget.audioService.currentMusic?.path == widget.musicFile.path &&
        widget.audioService.currentMusic?.artworkBytes != null;
    final isNearby = (widget.animation.value - widget.itemIndex).abs() <= 1.05;

    if (cachedBytes != null || hasPriorityBytes || isNearby) {
      _scheduleArtworkLoad();
    } else {
      _loadTimer = Timer(const Duration(milliseconds: 150), () {
        if (!mounted) return;
        _loadArtworkAsync();
      });
    }
  }

  /// 把「立即加载」推到帧后再跑。
  ///
  /// [_loadArtwork] 的调用点是 `initState` / `didUpdateWidget`，都处在构建期；
  /// 而 [_loadArtworkAsync] 命中缓存时没有 await，会同步走完 `setState` 并回调
  /// `onArtworkLoaded` —— 后者最终进到 `AudioService.setCachedArtwork`，
  /// 在队列里 `replaceTrack` 触发 AudioService 的 `notifyListeners()`。
  /// 构建期改 provider 会被 Riverpod 拒绝，AudioService 只能把这次更新推到帧后，
  /// 表现为一整批 `notifyListeners queued in persistentCallbacks phase` 日志。
  /// 这里提前挪到帧后，源头就不再踩线。
  void _scheduleArtworkLoad() {
    if (_isLoadScheduled) return;
    _isLoadScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isLoadScheduled = false;
      if (!mounted) return;
      _loadArtworkAsync();
    });
  }

  Future<void> _loadArtworkAsync() async {
    _isLoaded = true;
    MemoryTrace.snapshot(
      'coverCarousel:loadArtwork:start',
      details: <String, Object?>{
        'path': widget.musicFile.path,
        'slot': widget.itemIndex,
      },
    );

    // 1. If we have original HD bytes in cache, use them.
    final resolvedSongPath =
        ScannerPathUtils.resolveIosSandboxPath(widget.musicFile.path);
    final cachedBytes =
        widget.audioService.getCachedArtwork(widget.musicFile.path) ??
        widget.audioService.getCachedArtwork(resolvedSongPath);
    if (cachedBytes != null) {
      if (!mounted) return;
      setState(() {
        _artworkBytes = cachedBytes;
        _hasLoadedHighRes = true;
      });
      widget.onArtworkLoaded?.call(cachedBytes, null);
      return;
    }

    // 2. If currentMusic has artworkBytes, use them.
    final currentMusicPath = widget.audioService.currentMusic?.path;
    final isCurrentPlaying = currentMusicPath == widget.musicFile.path ||
        (currentMusicPath != null &&
            ScannerPathUtils.resolveIosSandboxPath(currentMusicPath) ==
                resolvedSongPath);
    if (isCurrentPlaying &&
        widget.audioService.currentMusic?.artworkBytes != null) {
      if (!mounted) return;
      final bytes = widget.audioService.currentMusic!.artworkBytes!;
      setState(() {
        _artworkBytes = bytes;
        _hasLoadedHighRes = true;
      });
      widget.onArtworkLoaded?.call(bytes, null);
      return;
    }

    final bool isLowMidEnd = ref.read(isLowMidEndDeviceProvider);

    // 3. Try thumbnailPath next ONLY on Android low/mid-end devices to smooth Hero transitions
    if (isLowMidEnd) {
      final scanner = ref.read(scannerServiceProvider);
      final rawThumbPath = widget.musicFile.thumbnailPath ??
          scanner.metadataMap[widget.musicFile.path]?.thumbnailPath;
      final thumbPath = rawThumbPath != null
          ? ScannerPathUtils.resolveIosSandboxPath(rawThumbPath)
          : null;
      if (thumbPath != null && File(thumbPath).existsSync()) {
        try {
          final bytes = await File(thumbPath).readAsBytes();
          if (!mounted) return;
          setState(() {
            _artworkBytes = bytes;
          });
          widget.onArtworkLoaded?.call(bytes, null);

          if (_isSettled) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _isSettled && !_hasLoadedHighRes) {
                _loadHighResArtwork();
              }
            });
          }
          return;
        } catch (e) {
          debugPrint('Error loading thumbnail from $thumbPath: $e');
        }
      }
    }

    // 4. Trigger high-res load via ArtworkResolver
    _loadHighResArtwork();
  }

  Future<void> _loadHighResArtwork() async {
    if (_hasLoadedHighRes && (_artworkBytes != null || _artworkFilePath != null)) return;
    _hasLoadedHighRes = true;

    final scanner = ref.read(scannerServiceProvider);
    AudioCoreController? audioController;
    try {
      audioController = widget.audioService.player;
    } catch (_) {}

    final raw = await ArtworkResolver.resolveForCarousel(
      path: widget.musicFile.path,
      id: widget.musicFile.id,
      artworkPath: widget.musicFile.artworkPath,
      thumbnailPath: widget.musicFile.thumbnailPath ??
          scanner.metadataMap[widget.musicFile.path]?.thumbnailPath,
      audioController: audioController,
    );

    if (!mounted) return;

    if (raw != null && raw.isNotEmpty) {
      if (raw.bytes != null && raw.bytes!.isNotEmpty) {
        setState(() {
          _artworkBytes = raw.bytes;
          _artworkFilePath = raw.filePath;
          _remoteArtworkUrl = raw.remoteUrl;
        });
        widget.onArtworkLoaded?.call(raw.bytes, raw.filePath);
      } else if (raw.filePath != null && raw.filePath!.isNotEmpty) {
        setState(() {
          _artworkFilePath = raw.filePath;
          _remoteArtworkUrl = raw.remoteUrl;
        });
        widget.onArtworkLoaded?.call(null, raw.filePath);
      } else if (raw.remoteUrl != null && raw.remoteUrl!.isNotEmpty) {
        setState(() {
          _remoteArtworkUrl = raw.remoteUrl;
        });
      }
    } else {
      _hasLoadedHighRes = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final flightController = ref.watch(playbackCoverFlightControllerProvider);
    final scanner = ref.read(scannerServiceProvider);
    final meta = scanner.metadataMap[widget.musicFile.path];
    final int? effectiveArtW =
        widget.musicFile.artworkWidth ?? meta?.artworkWidth;
    final int? effectiveArtH =
        widget.musicFile.artworkHeight ?? meta?.artworkHeight;
    final coverDisplayMode = ref.watch(
      settingsServiceProvider.select((s) => s.playbackCoverDisplayMode),
    );
    final coverImage = _buildCoverImage(coverDisplayMode.boxFit);
    final bool showRating =
        (widget.displaySize == null || widget.displaySize! >= 180) &&
        ref.watch(settingsServiceProvider.select((s) => s.showSongRating));

    final rawVideoCoverPath =
        widget.musicFile.videoCoverPath ??
        ref.read(scannerServiceProvider).metadataMap[widget.musicFile.path]?.videoCoverPath;
    final videoCoverPath = rawVideoCoverPath != null && rawVideoCoverPath.isNotEmpty
        ? ScannerPathUtils.resolveIosSandboxPath(rawVideoCoverPath)
        : null;

    final cardContent = Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([
            flightController.coverFlightProgressNotifier,
            flightController.originNotifier,
          ]),
          child: coverImage,
          builder: (context, imgChild) {
            final double fp = flightController.coverFlightProgressNotifier.value;
            final origin = flightController.originNotifier.value;
            if (origin == null ||
                fp >= 0.9999 ||
                coverDisplayMode == PlaybackCoverDisplayMode.cover) {
              return imgChild!;
            }
            final double fitScale =
                PlaybackCoverFlightGeometry.computeBoxFitCoverToContainScale(
                  artworkWidth: effectiveArtW,
                  artworkHeight: effectiveArtH,
                  progress: fp,
                );
            if ((fitScale - 1.0).abs() <= 0.001) return imgChild!;
            return Transform.scale(scale: fitScale, child: imgChild);
          },
        ),
        if (widget.enableVideoCover && videoCoverPath != null)
          AnimatedBuilder(
            animation: widget.animation,
            builder: (context, _) {
              final double pageOffset =
                  widget.itemIndex - widget.animation.value;
              final bool isCenteredNow = pageOffset.abs() < 0.01;
              if (!isCenteredNow) {
                return const SizedBox.shrink();
              }
              return VideoCoverView(
                videoPath: videoCoverPath,
                fallback: const SizedBox.shrink(),
                shouldPlay: true,
                fit: coverDisplayMode == PlaybackCoverDisplayMode.contain
                    ? BoxFit.contain
                    : BoxFit.cover,
              );
            },
          ),
        if (showRating)
          AnimatedBuilder(
            animation: Listenable.merge([
              flightController.coverFlightProgressNotifier,
              flightController.originNotifier,
            ]),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: SongRatingOverlay(
                  songPath: widget.musicFile.path,
                ),
              ),
            ),
            builder: (context, ratingChild) {
              final double fp =
                  flightController.coverFlightProgressNotifier.value;
              final origin = flightController.originNotifier.value;
              if (origin == null || fp >= 0.9999) return ratingChild!;
              final double ratingOpacity = ((fp - 0.65) / 0.35).clamp(0.0, 1.0);
              if (ratingOpacity <= 0.001) return const SizedBox.shrink();
              return IgnorePointer(
                ignoring: fp < 0.98,
                child: Opacity(opacity: ratingOpacity, child: ratingChild),
              );
            },
          ),
      ],
    );

    return AnimatedBuilder(
      animation: Listenable.merge([
        widget.animation,
        flightController.coverFlightProgressNotifier,
        flightController.originNotifier,
      ]),
      child: cardContent,
      builder: (context, child) {
        final double pageOffset = widget.animation.value - widget.itemIndex;
        final bool isCentered = pageOffset.abs() < 0.001;
        final double flightProgress =
            flightController.coverFlightProgressNotifier.value;
        final origin = flightController.originNotifier.value;
        final bool isFlyingWithOrigin =
            origin != null && flightProgress < 0.9999;

        if (isFlyingWithOrigin && !isCentered) {
          return const SizedBox.shrink();
        }

        final double opacity = (1 - pageOffset.abs() * 1.2).clamp(0.0, 1.0);
        final double scale = (1 - (pageOffset.abs() * 0.3)).clamp(0.8, 1.0);
        final double rotationY = pageOffset * -0.3;

        // Round translation to nearest physical pixel to avoid blurriness
        final double rawTranslateX = pageOffset * -widget.width;
        final double translateX =
            (rawTranslateX * devicePixelRatio).round() / devicePixelRatio;

        // Snapping scale to 1.0 and rotation to 0.0 when very close to 0 to ensure pixel-perfect rendering
        final double effectiveScale = isCentered ? 1.0 : scale;
        final double effectiveRotationY = isCentered ? 0.0 : rotationY;

        // Only apply perspective if there is actual rotation
        final double perspective = effectiveRotationY != 0 ? 0.001 : 0.0;
        final bool isAnimating = widget.animation.isAnimating || !isCentered;

        final double baseEndRadius = widget.displaySize != null
            ? math.min(24.0, widget.displaySize! * 0.2)
            : 24.0;
        BorderRadius effectiveBorderRadius = BorderRadius.circular(
          baseEndRadius,
        );
        double shadowAlphaScale = 1.0;
        double cardBgAlpha = 0.26;

        if (isFlyingWithOrigin) {
          final Rect targetEndRect =
              widget.endRect ??
              Rect.fromLTWH(0.0, 0.0, widget.width, widget.width);
          final flight =
              PlaybackCoverFlightGeometry.computeCoverFlightTransform(
                startRect: origin.rect,
                startBorderRadius: origin.borderRadius,
                endRect: targetEndRect,
                endBorderRadius: baseEndRadius,
                progress: flightProgress,
              );
          effectiveBorderRadius = BorderRadius.circular(
            flight.localBorderRadius,
          );
          shadowAlphaScale = ((flightProgress - 0.15) / 0.85).clamp(0.0, 1.0);
          cardBgAlpha = 0.26 * flightProgress.clamp(0.0, 1.0);
        }

        return RepaintBoundary(
          child: Opacity(
            opacity: opacity,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, perspective)
                ..translateByDouble(translateX, 0, 0, 1.0)
                ..rotateY(effectiveRotationY)
                ..scaleByDouble(
                  effectiveScale,
                  effectiveScale,
                  effectiveScale,
                  1.0,
                ),
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: effectiveBorderRadius,
                      color: Colors.black.withValues(alpha: cardBgAlpha),
                      boxShadow: shadowAlphaScale <= 0.001
                          ? const []
                          : (isAnimating
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.38 * shadowAlphaScale,
                                      ),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [
                                    // Deep soft ambient shadow
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha:
                                            (0.07 +
                                                0.12 *
                                                    (1 - pageOffset.abs())) *
                                            shadowAlphaScale,
                                      ),
                                      blurRadius: 3 * scale,
                                      spreadRadius: 2 * scale,
                                      offset: Offset(0, 2 * scale),
                                    ),
                                    // Crisp contact shadow
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha:
                                            (0.10 +
                                                0.08 *
                                                    (1 - pageOffset.abs())) *
                                            shadowAlphaScale,
                                      ),
                                      blurRadius: 16 * scale,
                                      spreadRadius: -4 * scale,
                                      offset: Offset(0, 8 * scale),
                                    ),
                                  ]),
                    ),
                    clipBehavior: (isAnimating && !isFlyingWithOrigin)
                        ? Clip.hardEdge
                        : Clip.antiAlias,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCoverImage(BoxFit fit) {
    final bool isLowMidEnd = ref.read(isLowMidEndDeviceProvider);
    final int finalCacheWidth = PlaybackArtworkTuning.calculateCoverCacheWidth(
      context,
      logicalSize: widget.cacheWidthSize,
      isLowMidEnd: isLowMidEnd,
    );

    final resolvedSongPath =
        ScannerPathUtils.resolveIosSandboxPath(widget.musicFile.path);

    final cachedBytes =
        widget.audioService.getCachedArtwork(widget.musicFile.path) ??
        widget.audioService.getCachedArtwork(resolvedSongPath);
    if (cachedBytes != null) {
      return Image.memory(
        cachedBytes,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        cacheWidth: finalCacheWidth,
        filterQuality: FilterQuality.low,
      );
    }

    final currentMusicPath = widget.audioService.currentMusic?.path;
    final isCurrentPlaying = currentMusicPath == widget.musicFile.path ||
        (currentMusicPath != null &&
            ScannerPathUtils.resolveIosSandboxPath(currentMusicPath) ==
                resolvedSongPath);
    if (isCurrentPlaying &&
        widget.audioService.currentMusic?.artworkBytes != null) {
      return Image.memory(
        widget.audioService.currentMusic!.artworkBytes!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        cacheWidth: finalCacheWidth,
        filterQuality: FilterQuality.low,
      );
    }

    if (_artworkBytes != null) {
      return Image.memory(
        _artworkBytes!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        cacheWidth: finalCacheWidth,
        filterQuality: FilterQuality.low,
      );
    } else {
      final scanner = ref.read(scannerServiceProvider);
      final meta = scanner.metadataMap[widget.musicFile.path];
      final rawImagePath =
          _artworkFilePath ??
          widget.musicFile.artworkPath ??
          meta?.artworkPath;
      final imagePath = rawImagePath != null
          ? ScannerPathUtils.resolveIosSandboxPath(rawImagePath)
          : null;
      if (imagePath != null) {
        final file = File(imagePath);
        if (MetadataHelper.isFileReadable(imagePath)) {
          return Image.file(
            file,
            fit: fit,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
            cacheWidth: finalCacheWidth,
            filterQuality: FilterQuality.low,
            // 路径存在但沙盒拒绝时不要露出红叉，回落默认图标。
            errorBuilder: (_, _, _) => _buildFallbackNote(),
          );
        }
      }

      final rawThumbPath =
          widget.musicFile.thumbnailPath ??
          meta?.thumbnailPath ??
          ArtworkResolver.peekCachedThumbnail(
            path: widget.musicFile.path,
            thumbnailPath: meta?.thumbnailPath,
          );
      final thumbPath = rawThumbPath != null
          ? ScannerPathUtils.resolveIosSandboxPath(rawThumbPath)
          : null;
      if (thumbPath != null) {
        final file = File(thumbPath);
        if (MetadataHelper.isFileReadable(thumbPath)) {
          return Image.file(
            file,
            fit: fit,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
            cacheWidth: finalCacheWidth,
            filterQuality: FilterQuality.low,
            errorBuilder: (_, _, _) => _buildFallbackNote(),
          );
        }
      }

      if (_remoteArtworkUrl != null && _remoteArtworkUrl!.isNotEmpty) {
        return Image.network(
          _remoteArtworkUrl!,
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
          cacheWidth: finalCacheWidth,
          filterQuality: FilterQuality.low,
          errorBuilder: (_, _, _) => _buildFallbackNote(),
        );
      }
    }

    if (!_isLoaded) {
      return const Center(
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white24),
      );
    }

    return _buildFallbackNote();
  }

  BorderRadius get _cardBorderRadius => BorderRadius.circular(
    widget.displaySize != null
        ? math.min(24.0, widget.displaySize! * 0.2)
        : 24.0,
  );

  Widget _buildFallbackNote() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        borderRadius: _cardBorderRadius,
        color: Colors.white.withValues(alpha: 0.06),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
          width: 1,
        ),
      ),
      child: Center(
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.1),
          ),
          child: Icon(AppIcons.pick(AppIcons.song, Icons.music_note), size: 40, color: Colors.white54),
        ),
      ),
    );
  }
}
