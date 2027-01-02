import 'dart:typed_data';
import 'dart:io';
import 'package:audio_core/audio_core.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../l10n/app_localizations.dart';
import 'package:vynody/player/metadata/acoustid_service.dart';
import 'package:vynody/player/metadata/cover_art_size_probe.dart';
import 'package:vynody/player/metadata/musicbrainz_tag_completion_service.dart';
import 'package:vynody/utils/folder_helpers.dart';
import 'package:vynody/utils/network_client.dart';
import '../widgets/query_condition_chip.dart';

import 'package:vynody/utils/app_icons.dart';
class SongTagScoreBadge extends StatelessWidget {
  const SongTagScoreBadge({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final color = score >= 90
        ? const Color(0xFF46D27A)
        : score >= 75
        ? const Color(0xFFFFC94D)
        : const Color(0xFF6EA8FF);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        '$score',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class SongTagSummaryChip extends StatelessWidget {
  const SongTagSummaryChip({
    super.key,
    required this.label,
    required this.value,
    required this.enabled,
    required this.onTap,
    this.onEdit,
  });

  final String label;
  final String value;
  final bool enabled;
  final VoidCallback onTap;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return QueryConditionChip(
      label: label,
      value: value,
      enabled: enabled,
      onTap: onTap,
      onEdit: onEdit,
      activeBackgroundColor: const Color(0xFF46D27A).withValues(alpha: 0.12),
      inactiveBackgroundColor: isDark
          ? Colors.white.withValues(alpha: 0.04)
          : Colors.black.withValues(alpha: 0.03),
      activeBorderColor: const Color(0xFF46D27A).withValues(alpha: 0.28),
      inactiveBorderColor: isDark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.black.withValues(alpha: 0.06),
      activeTextColor: isDark ? Colors.white.withValues(alpha: 0.88) : theme.colorScheme.onSurface,
      inactiveTextColor: isDark ? Colors.white.withValues(alpha: 0.58) : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
      activeIconColor: const Color(0xFF46D27A),
      inactiveIconColor: isDark ? Colors.white.withValues(alpha: 0.35) : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
      editTooltip: AppLocalizations.of(context)!.editQueryCondition,
    );
  }
}

class SongTagEmptyState extends StatelessWidget {
  const SongTagEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 52,
              color: isDark ? Colors.white.withValues(alpha: 0.35) : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white : theme.colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white.withValues(alpha: 0.6) : theme.colorScheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.tonal(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}

class ProxyNetworkImage extends StatefulWidget {
  const ProxyNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.errorBuilder,
    this.frameDuration = const Duration(milliseconds: 300),
  });

  final String url;
  final BoxFit fit;
  final Widget Function(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  )?
  errorBuilder;
  final Duration frameDuration;

  @override
  State<ProxyNetworkImage> createState() => _ProxyNetworkImageState();
}

class _ProxyNetworkImageState extends State<ProxyNetworkImage> {
  static final Map<String, String> _imageCache = {};
  static final Set<String> _notFoundUrls = {};
  static final Map<String, Future<String?>> _inFlight = {};

  String? _filePath;
  Object? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ProxyNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _filePath = null;
      _error = null;
      _isLoading = true;
      _load();
    }
  }

  Future<void> _load() async {
    final cached = _imageCache[widget.url];
    if (cached != null) {
      if (!mounted) return;
      setState(() {
        _filePath = cached;
        _isLoading = false;
      });
      return;
    }

    if (_notFoundUrls.contains(widget.url)) {
      if (!mounted) return;
      setState(() {
        _filePath = null;
        _isLoading = false;
      });
      return;
    }

    final inFlight = _inFlight[widget.url];
    final future = inFlight ?? _fetchFilePath(widget.url);
    _inFlight[widget.url] = future;

    try {
      final path = await future;
      if (!mounted) return;
      setState(() {
        _filePath = path;
        _isLoading = false;
        if (path != null && path.isNotEmpty) {
          _imageCache[widget.url] = path;
        }
      });
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      if (statusCode == 404 || statusCode == 410) {
        _notFoundUrls.add(widget.url);
      }
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
      });
    } finally {
      if (_inFlight[widget.url] == future) {
        _inFlight.remove(widget.url);
      }
    }
  }

  Future<String?> _fetchFilePath(String url) async {
    final response = await NetworkClient.instance.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data ?? const <int>[];
    if (data.isEmpty) return null;
    final bytes = Uint8List.fromList(data);
    final md5Hex = await calculateMd5(bytes: bytes);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$md5Hex.jpg');
    if (!file.existsSync()) {
      await file.writeAsBytes(bytes);
    }
    return file.path;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return Center(
        child: SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            valueColor: AlwaysStoppedAnimation<Color>(
              isDark ? Colors.white.withValues(alpha: 0.15) : theme.colorScheme.primary.withValues(alpha: 0.3),
            ),
          ),
        ),
      );
    }

    final path = _filePath;
    if (path == null || path.isEmpty) {
      final error = _error ?? StateError('Failed to load image.');
      return widget.errorBuilder?.call(context, error, null) ??
          Icon(AppIcons.pick(AppIcons.imageBroken, Icons.image_not_supported_outlined), color: isDark ? Colors.white24 : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3));
    }

    return AnimatedOpacity(
      opacity: 1,
      duration: widget.frameDuration,
      curve: Curves.easeOut,
      child: Image.file(File(path), fit: widget.fit, gaplessPlayback: true),
    );
  }
}

class SongTagMatchCoverImage extends StatefulWidget {
  const SongTagMatchCoverImage({
    super.key,
    required this.match,
    required this.service,
  });

  final MusicBrainzTrackMatch match;
  final MusicBrainzTagCompletionService service;

  @override
  State<SongTagMatchCoverImage> createState() => _SongTagMatchCoverImageState();
}

class _SongTagMatchCoverImageState extends State<SongTagMatchCoverImage> {
  bool _isResolving = false;
  bool _hasResolved = false;
  ResolvedCover? _resolvedCover;

  @override
  void initState() {
    super.initState();
    _resolvedCover = widget.match.resolvedCover;
    if (_resolvedCover == null) {
      _resolve();
    } else {
      _hasResolved = true;
    }
  }

  Future<void> _resolve() async {
    if (_isResolving || !mounted) return;
    setState(() => _isResolving = true);
    try {
      _resolvedCover = await widget.service.resolveCover(widget.match);
    } catch (_) {
      // Keep the fallback icon behavior if cover resolution fails.
    }
    if (!mounted) return;
    setState(() {
      _isResolving = false;
      _hasResolved = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (!_hasResolved) {
      return Center(
        child: SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            valueColor: AlwaysStoppedAnimation<Color>(
              isDark ? Colors.white.withValues(alpha: 0.15) : theme.colorScheme.primary.withValues(alpha: 0.3),
            ),
          ),
        ),
      );
    }

    final resolvedCover = _resolvedCover;
    if (resolvedCover != null && resolvedCover.thumbnailUrl != null) {
      final url = resolvedCover.thumbnailUrl!;
      return ProxyNetworkImage(
        url: url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Icon(
          AppIcons.pick(AppIcons.song, Icons.music_note_rounded),
          color: isDark ? Colors.white24 : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
          size: 24,
        ),
      );
    }

    return Icon(
      AppIcons.pick(AppIcons.song, Icons.music_note_rounded),
      color: isDark ? Colors.white24 : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
      size: 24,
    );
  }
}

class SongTagAcoustIDCoverImage extends StatelessWidget {
  const SongTagAcoustIDCoverImage({super.key, required this.result});

  final AcoustIDResult result;

  @override
  Widget build(BuildContext context) {
    final url = result.thumbnailUrl;
    if (url == null) {
      return Center(
        child: Icon(
          AppIcons.pick(AppIcons.fingerprint, Icons.fingerprint_rounded),
          color: Color(0xFF46D27A),
          size: 28,
        ),
      );
    }

    return Center(
      child: ProxyNetworkImage(
        url: url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Icon(
          AppIcons.pick(AppIcons.fingerprint, Icons.fingerprint_rounded),
          color: Color(0xFF46D27A),
          size: 28,
        ),
      ),
    );
  }
}

/// 异步探测并展示封面原图文件体积的小徽章。
///
/// 通过 [CoverArtSizeProbe] 发起 HTTP HEAD 请求获取 `Content-Length`；
/// 当 URL 为空、目标无封面或尚未获取到体积时不占位。
class SongTagCoverSizeBadge extends StatefulWidget {
  const SongTagCoverSizeBadge({
    super.key,
    required this.url,
    this.probe,
    this.compact = false,
  });

  final String? url;
  final CoverArtSizeProbe? probe;
  final bool compact;

  @override
  State<SongTagCoverSizeBadge> createState() => _SongTagCoverSizeBadgeState();
}

class _SongTagCoverSizeBadgeState extends State<SongTagCoverSizeBadge> {
  CancelToken? _cancelToken;
  int? _sizeBytes;

  CoverArtSizeProbe get _probe => widget.probe ?? CoverArtSizeProbe.instance;

  @override
  void initState() {
    super.initState();
    _startProbe();
  }

  @override
  void didUpdateWidget(covariant SongTagCoverSizeBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url || oldWidget.probe != widget.probe) {
      _cancelPending();
      _sizeBytes = null;
      _startProbe();
    }
  }

  @override
  void dispose() {
    _cancelPending();
    super.dispose();
  }

  void _cancelPending() {
    final token = _cancelToken;
    _cancelToken = null;
    if (token != null && !token.isCancelled) {
      token.cancel('SongTagCoverSizeBadge disposed');
    }
  }

  void _startProbe() {
    final url = widget.url?.trim();
    if (url == null || url.isEmpty) return;

    if (_probe.hasCached(url)) {
      _sizeBytes = _probe.getCached(url);
      return;
    }

    final token = CancelToken();
    _cancelToken = token;
    _probe.probe(url, cancelToken: token).then((bytes) {
      if (!mounted || token.isCancelled) return;
      if (bytes != null && bytes > 0) {
        setState(() {
          _sizeBytes = bytes;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _sizeBytes;
    if (bytes == null || bytes <= 0) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final foregroundColor = isDark
        ? Colors.white.withValues(alpha: 0.65)
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.85);
    final backgroundColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.05);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 5 : 6,
        vertical: widget.compact ? 1 : 1.5,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            AppIcons.pick(AppIcons.image, Icons.image_outlined),
            size: widget.compact ? 10 : 11,
            color: foregroundColor,
          ),
          const SizedBox(width: 3),
          Text(
            formatFileSize(bytes),
            style: TextStyle(
              color: foregroundColor,
              fontSize: widget.compact ? 10 : 10.5,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
