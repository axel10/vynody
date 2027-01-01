import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/artwork_export_helper.dart';
import '../utils/file_selector_helper.dart';

import '../l10n/app_localizations.dart';
import '../utils/blur_constants.dart';
import '../widgets/app_bottom_sheet.dart';
import '../widgets/settled_view_insets_builder.dart';
import 'package:oktoast/oktoast.dart';
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/metadata/video_cover_service.dart';
import 'package:vynody/utils/app_log.dart' as app_log;
import 'package:vynody/utils/app_snack_bar.dart';
import 'package:audio_core/audio_core.dart';
import 'package:path_provider/path_provider.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';

import 'package:vynody/utils/app_icons.dart';
const String keepTagPlaceholder = '<keep>';

class SongTagEditResult {
  const SongTagEditResult({
    required this.metadata,
    this.artworkBytes,
    this.allUpdatedMetadata = const [],
    this.writtenToFileCount = 0,
    this.appOnlyCount = 0,
    this.fallback = TagWriteFallback.none,
  });

  final SongMetadata metadata;
  final Uint8List? artworkBytes;
  final List<(SongMetadata, Uint8List?)> allUpdatedMetadata;

  /// 真正写回源文件的条数。
  final int writtenToFileCount;

  /// 只保存到 App 的条数：格式不支持、文件被占用、或写回失败后降级。
  final int appOnlyCount;

  /// 降级原因，只记第一条，用于提示文案。
  final TagWriteFallback fallback;

  int get totalCount => writtenToFileCount + appOnlyCount;

  /// 全部写回成功。批量里混着不可写的格式时为 false，不能再报「已保存到源文件」。
  bool get savedToSourceFile => appOnlyCount == 0;
}

/// 保存结果 → 提示文案。
///
/// 播放页、右键菜单、批量编辑共用这一处：以前三处各自拿
/// 「我请求了写文件」当结论，批量里混着 `.mid`/`.aac` 这种写不了的格式时
/// 会一律提示「已保存到源文件和 App」，与实际不符。
String songTagEditResultMessage(
  AppLocalizations l10n,
  SongTagEditResult result,
) {
  final int written = result.writtenToFileCount;
  final int appOnly = result.appOnlyCount;
  final int total = result.totalCount;

  final String base;
  if (appOnly == 0) {
    return total > 1
        ? l10n.batchSongTagsSavedToSourceFileAndApp(total)
        : l10n.songTagsSavedToSourceFileAndApp;
  }
  if (written == 0) {
    base = total > 1
        ? l10n.batchSongTagsSavedToApp(total)
        : l10n.songTagsSavedToApp;
  } else {
    base = l10n.tagSavePartiallyWritten(written, appOnly);
  }

  final String? reason = switch (result.fallback) {
    TagWriteFallback.none => null,
    TagWriteFallback.unsupportedFormat => l10n.currentFileFormatCannotWriteBack,
    TagWriteFallback.fileOccupied => l10n.fileOccupiedByOtherApp,
    TagWriteFallback.writeFailed => l10n.saveToSourceFileFailed,
  };
  return reason == null ? base : '$base\n$reason';
}

Future<SongTagEditResult?> showSongTagEditSheet(
  BuildContext context, {
  MusicFile? song,
  List<MusicFile>? songs,
}) {
  final targetSongs = songs ?? (song != null ? [song] : <MusicFile>[]);
  if (targetSongs.isEmpty) return Future.value(null);

  return showAppAdaptiveModal<SongTagEditResult>(
    context: context,
    useRootNavigator: true,
    builder: (context) => SongTagEditSheet(songs: targetSongs),
  );
}

/// Helper method to apply tag edit result across AudioService, ScannerService, and PlaylistService
Future<void> applySongTagEditResult(
  BuildContext context,
  WidgetRef ref,
  SongTagEditResult result,
) async {
  final scanner = ref.read(scannerServiceProvider);
  final audio = ref.read(audioServiceProvider);
  final playlistService = ref.read(playlistServiceProvider);
  final l10n = AppLocalizations.of(context)!;

  final items = result.allUpdatedMetadata.isNotEmpty
      ? result.allUpdatedMetadata
      : [(result.metadata, result.artworkBytes)];

  for (final (metadata, artworkBytes) in items) {
    await audio.applyUpdatedSongMetadata(
      metadata,
      artworkBytes: artworkBytes,
    );
    scanner.updateMetadataForPath(
      metadata,
      artworkBytes: artworkBytes,
    );
    await playlistService.updateSongMetadataByPath(
      metadata,
      artworkBytes: artworkBytes,
    );
  }

  final message = songTagEditResultMessage(l10n, result);
  if (!context.mounted) return;
  AppSnackBar.show(context, ref, SnackBar(content: Text(message)));
}

class SongTagEditSheet extends StatefulWidget {
  const SongTagEditSheet({
    super.key,
    this.song,
    this.songs = const [],
  });

  final MusicFile? song;
  final List<MusicFile> songs;

  List<MusicFile> get effectiveSongs =>
      songs.isNotEmpty ? songs : (song != null ? [song!] : const []);

  @override
  State<SongTagEditSheet> createState() => _SongTagEditSheetState();
}

class _SongTagEditSheetState extends State<SongTagEditSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _artistController;
  late final TextEditingController _albumArtistController;
  late final TextEditingController _albumController;
  late final TextEditingController _trackNumberController;
  late final TextEditingController _genresController;
  late final TextEditingController _yearController;

  /// 初始输入值，用于区分「用户主动清空」与「本来就没有值」。
  late final String _initialGenresText;
  late final String _initialYearText;

  bool _isSaving = false;
  String? _errorMessage;
  Uint8List? _artworkBytes;
  String? _artworkPath;
  String? _videoCoverPath;
  bool _isVideoCoverModified = false;
  bool _isArtworkModified = false;
  bool _isArtworkMixed = false;
  bool _isLoadingArtwork = false;

  bool get isBatch => widget.effectiveSongs.length > 1;

  @override
  void initState() {
    super.initState();
    final songs = widget.effectiveSongs;
    if (songs.length <= 1) {
      final song = songs.isNotEmpty ? songs.first : null;
      _titleController = TextEditingController(
        text: song?.title?.trim().isNotEmpty == true
            ? song!.title!.trim()
            : (song?.displayName ?? ''),
      );
      _artistController = TextEditingController(
        text: song?.artist?.trim() ?? '',
      );
      _albumArtistController = TextEditingController(
        text: song?.albumArtist?.trim() ?? '',
      );
      _albumController = TextEditingController(
        text: song?.album?.trim() ?? '',
      );
      _trackNumberController = TextEditingController(
        text: song?.trackNumber?.toString() ?? '',
      );
      final singleGenresText = _joinGenres(song?.genres);
      _genresController = TextEditingController(text: singleGenresText);
      _initialGenresText = singleGenresText;
      final singleYearText = _formatYear(song?.year);
      _yearController = TextEditingController(text: singleYearText);
      _initialYearText = singleYearText;
    } else {
      final firstTitle = songs.first.title?.trim();
      final allSameTitle = firstTitle != null &&
          firstTitle.isNotEmpty &&
          songs.every((s) => s.title?.trim() == firstTitle);
      _titleController = TextEditingController(
        text: allSameTitle ? firstTitle : keepTagPlaceholder,
      );

      final firstArtist = songs.first.artist?.trim() ?? '';
      final allSameArtist =
          songs.every((s) => (s.artist?.trim() ?? '') == firstArtist);
      _artistController = TextEditingController(
        text: allSameArtist ? firstArtist : keepTagPlaceholder,
      );

      final firstAlbumArtist = songs.first.albumArtist?.trim() ?? '';
      final allSameAlbumArtist =
          songs.every((s) => (s.albumArtist?.trim() ?? '') == firstAlbumArtist);
      _albumArtistController = TextEditingController(
        text: allSameAlbumArtist ? firstAlbumArtist : keepTagPlaceholder,
      );

      final firstAlbum = songs.first.album?.trim() ?? '';
      final allSameAlbum =
          songs.every((s) => (s.album?.trim() ?? '') == firstAlbum);
      _albumController = TextEditingController(
        text: allSameAlbum ? firstAlbum : keepTagPlaceholder,
      );

      final firstTrack = songs.first.trackNumber;
      final allSameTrack = songs.every((s) => s.trackNumber == firstTrack);
      _trackNumberController = TextEditingController(
        text: allSameTrack
            ? (firstTrack?.toString() ?? '')
            : keepTagPlaceholder,
      );

      final firstGenresText = _joinGenres(songs.first.genres);
      final allSameGenres =
          songs.every((s) => _joinGenres(s.genres) == firstGenresText);
      final batchGenresText =
          allSameGenres ? firstGenresText : keepTagPlaceholder;
      _genresController = TextEditingController(text: batchGenresText);
      _initialGenresText = batchGenresText;

      final firstYearText = _formatYear(songs.first.year);
      final allSameYear =
          songs.every((s) => _formatYear(s.year) == firstYearText);
      final batchYearText = allSameYear ? firstYearText : keepTagPlaceholder;
      _yearController = TextEditingController(text: batchYearText);
      _initialYearText = batchYearText;
    }

    _loadArtwork();
  }

  Future<void> _loadArtwork() async {
    if (widget.effectiveSongs.isEmpty) return;
    setState(() {
      _isLoadingArtwork = true;
    });

    if (widget.effectiveSongs.length <= 1) {
      final song = widget.effectiveSongs.first;
      final source = await _resolveArtworkSource(song);
      if (mounted) {
        setState(() {
          _videoCoverPath = song.videoCoverPath;
          _artworkPath = source.path;
          _artworkBytes = source.bytes;
          _isLoadingArtwork = false;
        });
      }
    } else {
      // 批量场景先判断「是不是同一张封面」，再按统一顺序取高清字节。
      // 缩略图文件名由封面内容哈希派生，同一张封面在批量里指向同一路径，
      // 所以比较 artworkPath / thumbnailPath 已足够判同，不必逐首解码内嵌图。
      final first = widget.effectiveSongs.first;
      final firstPath = first.artworkPath ?? first.thumbnailPath;
      final allSameArtwork = firstPath != null &&
          firstPath.isNotEmpty &&
          widget.effectiveSongs.every((s) => (s.artworkPath ?? s.thumbnailPath) == firstPath);

      if (allSameArtwork) {
        final source = await _resolveArtworkSource(first);
        if (mounted) {
          setState(() {
            _artworkPath = source.path;
            _artworkBytes = source.bytes;
            _isArtworkMixed = false;
            _isLoadingArtwork = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isArtworkMixed = true;
            _artworkPath = null;
            _artworkBytes = null;
            _isLoadingArtwork = false;
          });
        }
      }
    }
  }

  /// 按「真值来源」顺序取封面：本地大图 → 音频内嵌封面 → 缩略图。
  ///
  /// 顺序与 `ArtworkResolver.findRawArtwork` 对齐。本地曲目在扫描阶段只落
  /// 500px 缩略图（`artworkPath` 恒为空），若按 `artworkPath ?? thumbnailPath`
  /// 取值，标签编辑的预览与「导出封面」都会拿到缩略图，跟播放页解码内嵌原图
  /// 的结果对不上。缩略图只作为最后兜底的展示缓存。
  Future<({String? path, Uint8List? bytes})> _resolveArtworkSource(
    MusicFile song,
  ) async {
    final largePath = song.artworkPath;
    if (largePath != null && largePath.isNotEmpty) {
      final bytes = await _readArtworkFile(largePath);
      if (bytes != null) return (path: largePath, bytes: bytes);
    }

    final embedded = await MetadataHelper.decodeEmbeddedArtwork(song.path);
    if (embedded != null && embedded.isNotEmpty) {
      return (path: await _stageArtworkBytes(embedded), bytes: embedded);
    }

    final thumbPath = song.thumbnailPath;
    if (thumbPath != null && thumbPath.isNotEmpty) {
      final bytes = await _readArtworkFile(thumbPath);
      if (bytes != null) return (path: thumbPath, bytes: bytes);
    }

    return (path: null, bytes: null);
  }

  static Future<Uint8List?> _readArtworkFile(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      return bytes.isEmpty ? null : bytes;
    } catch (e) {
      debugPrint('Error reading artwork file $path: $e');
      return null;
    }
  }

  /// 把内嵌封面落到临时文件，供 `Image.file` 走路径缓存而不是每次重建解码字节。
  static Future<String?> _stageArtworkBytes(Uint8List bytes) async {
    try {
      final md5Hex = await calculateMd5(bytes: bytes);
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$md5Hex.jpg');
      if (!tempFile.existsSync()) {
        await tempFile.writeAsBytes(bytes, flush: true);
      }
      return tempFile.path;
    } catch (e) {
      debugPrint('Error staging artwork bytes: $e');
      return null;
    }
  }

  Future<void> _pickArtwork({bool fromGallery = false}) async {
    try {
      final path = await FileSelectorHelper.pickFile(
        label: fromGallery ? 'Images' : 'Images / Video',
        extensions: fromGallery
            ? const ['jpg', 'jpeg', 'png', 'webp', 'bmp']
            : const ['jpg', 'jpeg', 'png', 'webp', 'bmp', 'mp4'],
        fileType: fromGallery ? FileType.image : FileType.custom,
      );

      if (path != null) {
        if (VideoCoverService.isVideoCoverPath(path)) {
          setState(() => _isLoadingArtwork = true);
          final frameBytes = await VideoCoverService.extractFirstFrameBytes(path);
          if (!mounted) return;
          setState(() {
            _videoCoverPath = path;
            _isVideoCoverModified = true;
            _artworkPath = null;
            _artworkBytes = frameBytes;
            _isArtworkModified = frameBytes != null && frameBytes.isNotEmpty;
            _isArtworkMixed = false;
            _isLoadingArtwork = false;
          });
        } else {
          final bytes = await ScopedFileAccess.readBytes(path);
          if (!mounted) return;
          setState(() {
            _videoCoverPath = null;
            _isVideoCoverModified = true;
            _artworkPath = path;
            _artworkBytes = bytes;
            _isArtworkModified = true;
            _isArtworkMixed = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking artwork: $e');
      if (mounted) {
        setState(() => _isLoadingArtwork = false);
      }
    }
  }

  bool get _hasArtwork =>
      !_isArtworkMixed &&
      ((_artworkBytes != null && _artworkBytes!.isNotEmpty) ||
          (_artworkPath != null && _artworkPath!.isNotEmpty));

  Future<void> _exportArtwork() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final bytes = await ArtworkExportHelper.resolveCoverBytes(
        bytes: _artworkBytes,
        filePath: _artworkPath,
      );

      if (bytes == null || bytes.isEmpty) {
        showToast(l10n.exportArtworkFailed);
        return;
      }

      String? title;
      String? artist;
      if (widget.effectiveSongs.isNotEmpty) {
        final song = widget.effectiveSongs.first;
        title = _titleController.text.trim().isNotEmpty &&
                _titleController.text.trim() != keepTagPlaceholder
            ? _titleController.text.trim()
            : (song.title?.trim().isNotEmpty == true
                ? song.title!.trim()
                : song.displayName);
        artist = _artistController.text.trim().isNotEmpty &&
                _artistController.text.trim() != keepTagPlaceholder
            ? _artistController.text.trim()
            : (song.artist?.trim() ?? '');
      }

      final savedPath = await ArtworkExportHelper.exportCoverBytes(
        bytes: bytes,
        artist: artist,
        title: title,
      );

      if (savedPath != null && mounted) {
        showToast(l10n.exportArtworkSuccess);
      }
    } catch (e) {
      debugPrint('Error exporting artwork: $e');
      if (mounted) {
        showToast(l10n.exportArtworkFailed);
      }
    }
  }

  Future<void> _showArtworkOptions() async {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isMobile = Platform.isIOS || Platform.isAndroid;

    if (!isMobile &&
        !_isArtworkMixed &&
        (_artworkBytes == null || (_isArtworkModified && _artworkBytes!.isEmpty))) {
      await _pickArtwork();
      return;
    }

    final action = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final hasArtwork = _hasArtwork;
        return AppBackdropFilter(
          filter: AppBlur.mediumFilter,
          child: Container(
            decoration: AppBlur.dialogDecoration(
              context,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              showShadow: false,
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.black12,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isMobile) ...[
                    ListTile(
                      leading: Icon(AppIcons.pick(AppIcons.image, Icons.photo_library_rounded),
                          color: theme.colorScheme.primary),
                      title: Text(l10n.chooseFromPhotos),
                      onTap: () => Navigator.of(context).pop('pick_gallery'),
                    ),
                    ListTile(
                      leading: Icon(AppIcons.pick(AppIcons.folderOpen, Icons.folder_open_rounded),
                          color: theme.colorScheme.primary),
                      title: Text(l10n.chooseFromFiles),
                      onTap: () => Navigator.of(context).pop('pick_file'),
                    ),
                  ] else ...[
                    ListTile(
                      leading: Icon(AppIcons.pick(AppIcons.image, Icons.photo_library_rounded),
                          color: theme.colorScheme.primary),
                      title: Text(l10n.changeArtwork),
                      onTap: () => Navigator.of(context).pop('change'),
                    ),
                  ],
                  if (hasArtwork)
                    ListTile(
                      leading: Icon(AppIcons.pick(AppIcons.download, Icons.file_download_outlined),
                          color: theme.colorScheme.primary),
                      title: Text(l10n.exportArtwork),
                      onTap: () => Navigator.of(context).pop('export'),
                    ),
                  if (hasArtwork)
                    ListTile(
                      leading:
                          Icon(AppIcons.pick(AppIcons.delete, Icons.delete_rounded), color: Colors.redAccent),
                      title: Text(l10n.clearArtwork,
                          style: const TextStyle(color: Colors.redAccent)),
                      onTap: () => Navigator.of(context).pop('clear'),
                    ),
                  ListTile(
                    leading: Icon(AppIcons.pick(AppIcons.close, Icons.close_rounded)),
                    title: Text(l10n.cancel),
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (action == 'pick_gallery') {
      await _pickArtwork(fromGallery: true);
    } else if (action == 'pick_file' || action == 'change') {
      await _pickArtwork(fromGallery: false);
    } else if (action == 'export') {
      await _exportArtwork();
    } else if (action == 'clear') {
      setState(() {
        _artworkBytes = Uint8List(0);
        _artworkPath = null;
        _videoCoverPath = null;
        _isVideoCoverModified = true;
        _isArtworkModified = true;
        _isArtworkMixed = false;
      });
    }
  }

  /// 流派统一用「, 」拼接展示，读取时再按多种分隔符拆回去。
  static String _joinGenres(List<String>? genres) {
    if (genres == null || genres.isEmpty) return '';
    return genres
        .map((genre) => genre.trim())
        .where((genre) => genre.isNotEmpty)
        .join(', ');
  }

  static String _formatYear(int? year) =>
      (year != null && year > 0) ? year.toString() : '';

  static List<String> _parseGenres(String text) {
    if (text.trim().isEmpty) return const <String>[];
    final parsed = <String>[];
    for (final raw in text.split(RegExp(r'[,，;；、/|]'))) {
      final value = raw.trim();
      if (value.isEmpty || parsed.contains(value)) continue;
      parsed.add(value);
    }
    return parsed;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _albumArtistController.dispose();
    _albumController.dispose();
    _trackNumberController.dispose();
    _genresController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  /// 单一保存入口。
  ///
  /// 以前是两个按钮（「保存到 App」/「保存到源文件和 App」），让用户自己判断
  /// 当前格式能不能写。既然 flutter_taglib 已经覆盖绝大多数容器，判断交给
  /// `isMetadataWritable` 就够了：能写就写回，写不了（格式不支持、文件被占用、
  /// 只读挂载）自动降级成「仅保存到 App」，再用提示说清是哪一种。
  Future<void> _save() async {
    if (_isSaving || widget.effectiveSongs.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;

    final trackNumberText = _trackNumberController.text.trim();
    final isTrackKeep = trackNumberText == keepTagPlaceholder;
    final trackNumber = (trackNumberText.isEmpty || isTrackKeep)
        ? null
        : int.tryParse(trackNumberText);
    if (!isTrackKeep && trackNumberText.isNotEmpty && trackNumber == null) {
      setState(() {
        _isSaving = false;
        _errorMessage = l10n.trackNumberMustBeInteger;
      });
      return;
    }

    final yearText = _yearController.text.trim();
    final isYearKeep = yearText == keepTagPlaceholder;
    final year = (yearText.isEmpty || isYearKeep)
        ? null
        : int.tryParse(yearText);
    if (!isYearKeep && yearText.isNotEmpty && year == null) {
      setState(() {
        _isSaving = false;
        _errorMessage = l10n.yearMustBeInteger;
      });
      return;
    }
    // 只有用户把原本有值的年份清掉时才算「清空」，避免未填写的旧数据被误删。
    final clearYear =
        !isYearKeep && yearText.isEmpty && _initialYearText.trim().isNotEmpty;

    final genresText = _genresController.text.trim();
    final isGenresKeep = genresText == keepTagPlaceholder;
    final genres = _parseGenres(genresText);
    final clearGenres = !isGenresKeep &&
        genres.isEmpty &&
        _initialGenresText.trim().isNotEmpty;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final titleText = _titleController.text.trim();
    final isTitleKeep = titleText == keepTagPlaceholder;

    final artistText = _artistController.text.trim();
    final isArtistKeep = artistText == keepTagPlaceholder;

    final albumArtistText = _albumArtistController.text.trim();
    final isAlbumArtistKeep = albumArtistText == keepTagPlaceholder;

    final albumText = _albumController.text.trim();
    final isAlbumKeep = albumText == keepTagPlaceholder;

    final updatedResults = <(SongMetadata, Uint8List?)>[];
    var writtenCount = 0;
    var appOnlyCount = 0;
    var fallback = TagWriteFallback.none;
    String? firstFailureReason;
    bool hasOccupiedError = false;

    Map<String, String?>? batchWritePermissions;
    if (Platform.isAndroid && widget.effectiveSongs.length > 1) {
      final batchTargets = <({String filePath, String? fallbackMediaUri})>[
        for (final song in widget.effectiveSongs)
          if (!RemoteMediaResolver.isRemoteUri(song.path) &&
              isMetadataWritable(song.path))
            (filePath: song.path, fallbackMediaUri: song.mediaUri),
      ];
      if (batchTargets.length > 1) {
        batchWritePermissions =
            await MetadataHelper.requestBatchWritePermissions(batchTargets);
      }
    }

    String? stagedVideoCoverPath;
    Uint8List? preExtractedVideoFrameBytes =
        (_artworkBytes != null && _artworkBytes!.isNotEmpty)
            ? _artworkBytes
            : null;
    if (_isVideoCoverModified &&
        _videoCoverPath != null &&
        _videoCoverPath!.isNotEmpty &&
        widget.effectiveSongs.any((s) => !RemoteMediaResolver.isRemoteUri(s.path))) {
      stagedVideoCoverPath =
          await VideoCoverService.stageVideoCover(_videoCoverPath!);
      preExtractedVideoFrameBytes ??=
          await VideoCoverService.extractFirstFrameBytes(stagedVideoCoverPath);
    }

    for (final song in widget.effectiveSongs) {
      final songIsRemote = RemoteMediaResolver.isRemoteUri(song.path);
      if (songIsRemote) continue;

      final songTrackNumber =
          isTrackKeep ? song.trackNumber : trackNumber;
      final songClearTrackNumber = !isTrackKeep && trackNumberText.isEmpty;

      final resolvedTitle = isTitleKeep
          ? (song.title?.trim().isNotEmpty == true
              ? song.title!.trim()
              : song.displayName)
          : titleText;
      final resolvedArtist =
          isArtistKeep ? (song.artist?.trim() ?? '') : artistText;
      final resolvedAlbumArtist =
          isAlbumArtistKeep ? song.albumArtist : albumArtistText;
      final resolvedAlbum =
          isAlbumKeep ? (song.album?.trim() ?? '') : albumText;

      // 只管「能写就写」：写不进去由 saveSelectedSongMetadata 降级，
      // 这里不需要再分出一个「只保存到 App」的入口。
      final isFormatSupported = isMetadataWritable(song.path);
      var canWriteThisFile = isFormatSupported;
      var effectiveMediaUri = song.mediaUri;
      if (canWriteThisFile &&
          batchWritePermissions != null &&
          batchWritePermissions.isNotEmpty) {
        final grantedUri = batchWritePermissions[song.path] ??
            (song.mediaUri != null
                ? batchWritePermissions[song.mediaUri!]
                : null);
        if (grantedUri != null) {
          effectiveMediaUri = grantedUri;
        } else if (batchWritePermissions.containsKey(song.path) &&
            (song.mediaUri == null ||
                batchWritePermissions.containsKey(song.mediaUri!))) {
          // 批量授权弹窗已被用户拒绝或无写权限，直接降级保存到 App，避免逐首弹窗。
          canWriteThisFile = false;
        }
      }

      final isArtworkCleared =
          _isArtworkModified && _artworkBytes != null && _artworkBytes!.isEmpty;
      if (isArtworkCleared && !canWriteThisFile) {
        firstFailureReason ??= isFormatSupported
            ? l10n.saveToSourceFileFailed
            : l10n.currentFileFormatCannotWriteBack;
        continue;
      }

      final result = await MetadataHelper.saveSelectedSongMetadata(
        filePath: song.path,
        title: resolvedTitle,
        artist: resolvedArtist,
        albumArtist: resolvedAlbumArtist,
        album: resolvedAlbum,
        trackNumber: songTrackNumber,
        clearTrackNumber: songClearTrackNumber,
        genres: isGenresKeep ? null : genres,
        clearGenres: clearGenres && !isGenresKeep,
        year: isYearKeep ? null : year,
        clearYear: clearYear && !isYearKeep,
        artworkBytes: _isArtworkModified ? _artworkBytes : null,
        existingMetadata: null,
        writeToFile: canWriteThisFile,
        fallbackToAppOnWriteFailure: !isArtworkCleared,
        fallbackMediaUri: effectiveMediaUri,
      );

      if (result != null) {
        SongMetadata effectiveMeta = result.metadata;
        Uint8List? effectiveBytes = result.artworkBytes ??
            (_isArtworkModified ? _artworkBytes : song.artworkBytes);
        if (_isVideoCoverModified) {
          if (_videoCoverPath != null && _videoCoverPath!.isNotEmpty) {
            final videoResult = await VideoCoverService.importVideoCoverForSong(
              songPath: song.path,
              sourceVideoPath: _videoCoverPath!,
              stagedVideoPath: stagedVideoCoverPath,
              preExtractedFrameBytes: preExtractedVideoFrameBytes,
            );
            effectiveMeta = effectiveMeta.copyWith(
              videoCoverPath: videoResult.videoCoverPath,
              artworkPath: videoResult.artworkPath ?? effectiveMeta.artworkPath,
              thumbnailPath:
                  videoResult.thumbnailPath ?? effectiveMeta.thumbnailPath,
              hasArtwork: true,
            );
            effectiveBytes = videoResult.firstFrameBytes ?? effectiveBytes;
          } else {
            await VideoCoverService.clearVideoCoverForSong(song.path);
            effectiveMeta = effectiveMeta.copyWith(videoCoverPath: null);
          }
        }
        updatedResults.add((effectiveMeta, effectiveBytes));
        if (result.wroteToFile) {
          writtenCount++;
        } else {
          appOnlyCount++;
          if (fallback == TagWriteFallback.none) {
            fallback = isFormatSupported
                ? (canWriteThisFile
                      ? result.fallback
                      : TagWriteFallback.writeFailed)
                : TagWriteFallback.unsupportedFormat;
          }
          app_log.AppLog.log(
            '[SongTagEdit] appOnly fallback for ${song.path}: '
            'isFormatSupported=$isFormatSupported canWrite=$canWriteThisFile '
            'resultFallback=${result.fallback} lastError=${MetadataHelper.lastWriteError}',
            mirrorToConsole: true,
          );
        }
      } else {
        final reason = MetadataHelper.lastWriteError;
        if (reason == 'file_occupied') {
          hasOccupiedError = true;
        }
        firstFailureReason ??= reason;
      }
    }

    if (updatedResults.isEmpty && widget.effectiveSongs.isNotEmpty) {
      if (hasOccupiedError && mounted) {
        showToast(l10n.fileOccupiedByOtherApp);
      }
      setState(() {
        _isSaving = false;
        // 能走到这里说明连数据库都没写进去（写文件失败已经降级成 App 内保存了）。
        _errorMessage = hasOccupiedError
            ? l10n.fileOccupiedByOtherApp
            : (firstFailureReason != null
                ? '${l10n.saveFailed}\n($firstFailureReason)'
                : l10n.saveFailed);
      });
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pop(
      SongTagEditResult(
        metadata: updatedResults.first.$1,
        artworkBytes: updatedResults.first.$2,
        allUpdatedMetadata: updatedResults,
        writtenToFileCount: writtenCount,
        appOnlyCount: appOnlyCount,
        fallback: fallback,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasRemote =
        widget.effectiveSongs.any((s) => RemoteMediaResolver.isRemoteUri(s.path));
    final canWriteToSourceFile = !hasRemote &&
        widget.effectiveSongs.any((s) => isMetadataWritable(s.path));
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final headerTitle = isBatch
        ? '${l10n.batchEditSongTagsTitle} (${widget.effectiveSongs.length})'
        : l10n.editSongTagsTitle;

    final headerDescription = isBatch
        ? l10n.batchEditSongTagsDescription
        : l10n.editSongTagsDescription;

    return AppAdaptiveSheet(
      title: headerTitle,
      subtitle: headerDescription,
      sheetMaxWidth: 760,
      dialogMaxWidth: 720,
      landscapeMaxWidth: 980,
      expandHeight: true,
      dialogHeight: 700,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned.fill(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 92),
              children: [
                Center(
                          child: GestureDetector(
                            onTap: _isSaving ? null : _showArtworkOptions,
                            child: Stack(
                              children: [
                                Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.06)
                                        : Colors.black.withValues(alpha: 0.04),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.08)
                                          : Colors.black.withValues(alpha: 0.08),
                                      width: 1,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: _isLoadingArtwork
                                        ? const Center(
                                            child: SizedBox(
                                              width: 24,
                                              height: 24,
                                              child:
                                                  CircularProgressIndicator(
                                                      strokeWidth: 2),
                                            ),
                                          )
                                        : _isArtworkModified &&
                                                _artworkBytes != null &&
                                                _artworkBytes!.isEmpty
                                            ? Center(
                                                child: Icon(
                                                  Icons
                                                      .image_not_supported_outlined,
                                                  size: 40,
                                                  color: isDark
                                                      ? Colors.white.withValues(
                                                          alpha: 0.3)
                                                      : Colors.black.withValues(
                                                          alpha: 0.3),
                                                ),
                                              )
                                            : _artworkPath != null &&
                                                    _artworkPath!.isNotEmpty
                                                ? Image.file(
                                                    File(_artworkPath!),
                                                    fit: BoxFit.cover,
                                                  )
                                                : _artworkBytes != null &&
                                                        _artworkBytes!
                                                            .isNotEmpty
                                                    ? Stack(
                                                        fit: StackFit.expand,
                                                        children: [
                                                          Image.memory(
                                                            _artworkBytes!,
                                                            fit: BoxFit.cover,
                                                          ),
                                                          if (_videoCoverPath !=
                                                                  null &&
                                                              _videoCoverPath!
                                                                  .isNotEmpty)
                                                            Positioned(
                                                              right: 6,
                                                              bottom: 6,
                                                              child: Container(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(4),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: Colors
                                                                      .black54,
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              6),
                                                                ),
                                                                child:
                                                                    const Icon(
                                                                  Icons
                                                                      .videocam_rounded,
                                                                  size: 14,
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                              ),
                                                            ),
                                                        ],
                                                      )
                                                    : _isArtworkMixed
                                                        ? Center(
                                                            child: Column(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .center,
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .collections_rounded,
                                                                  size: 34,
                                                                  color: isDark
                                                                      ? Colors
                                                                          .white
                                                                          .withValues(
                                                                              alpha:
                                                                                  0.4)
                                                                      : Colors
                                                                          .black
                                                                          .withValues(
                                                                              alpha:
                                                                                  0.4),
                                                                ),
                                                                const SizedBox(
                                                                    height: 4),
                                                                Padding(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          8.0),
                                                                  child: Text(
                                                                    l10n.multipleArtworkKeep,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize:
                                                                          10,
                                                                      color: isDark
                                                                          ? Colors.white.withValues(alpha: 0.5)
                                                                          : Colors.black.withValues(alpha: 0.5),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          )
                                                        : Icon(
                                                            Icons
                                                                .music_note_rounded,
                                                            size: 48,
                                                            color: isDark
                                                                ? Colors.white
                                                                    .withValues(
                                                                        alpha:
                                                                            0.3)
                                                                : Colors.black
                                                                    .withValues(
                                                                        alpha:
                                                                            0.3),
                                                          ),
                                  ),
                                ),
                                if (!_isSaving && _hasArtwork)
                                  Positioned(
                                    right: 4,
                                    top: 4,
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: _exportArtwork,
                                        borderRadius: BorderRadius.circular(16),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? Colors.black.withValues(alpha: 0.65)
                                                : Colors.white.withValues(alpha: 0.85),
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.2),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              )
                                            ],
                                          ),
                                          child: Tooltip(
                                            message: l10n.exportArtwork,
                                            child: Icon(
                                              AppIcons.pick(AppIcons.download, Icons.file_download_outlined),
                                              size: 14,
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                if (!_isSaving)
                                  Positioned(
                                    right: 4,
                                    bottom: 4,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.25),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          )
                                        ],
                                      ),
                                      child: Icon(
                                        AppIcons.pick(AppIcons.edit, Icons.edit_rounded),
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildField(
                          context: context,
                          controller: _titleController,
                          label: l10n.title,
                          icon: AppIcons.pick(AppIcons.textAa, Icons.title_rounded),
                        ),
                        const SizedBox(height: 12),
                        _buildField(
                          context: context,
                          controller: _artistController,
                          label: l10n.artistLabel,
                          icon: AppIcons.pick(AppIcons.artist, Icons.mic_rounded),
                        ),
                        const SizedBox(height: 12),
                        _buildField(
                          context: context,
                          controller: _albumArtistController,
                          label: l10n.albumArtistLabel,
                          icon: AppIcons.pick(AppIcons.users, Icons.groups_rounded),
                        ),
                        const SizedBox(height: 12),
                        _buildField(
                          context: context,
                          controller: _albumController,
                          label: l10n.albumLabel,
                          icon: AppIcons.pick(AppIcons.album, Icons.album_rounded),
                        ),
                        const SizedBox(height: 12),
                        _buildField(
                          context: context,
                          controller: _genresController,
                          label: l10n.genreLabel,
                          icon: AppIcons.pick(AppIcons.genre, Icons.local_offer_rounded),
                          helperText: l10n.genresSeparatorHint,
                        ),
                        const SizedBox(height: 12),
                        _buildField(
                          context: context,
                          controller: _trackNumberController,
                          label: l10n.trackNumberLabel,
                          icon: AppIcons.pick(AppIcons.hash, Icons.numbers_rounded),
                          keyboardType: TextInputType.number,
                          helperText: l10n.leaveBlankKeepsCurrentValue,
                        ),
                        const SizedBox(height: 12),
                        _buildField(
                          context: context,
                          controller: _yearController,
                          label: l10n.yearLabel,
                          icon: AppIcons.pick(AppIcons.years, Icons.event_rounded),
                          keyboardType: TextInputType.number,
                          helperText: l10n.leaveBlankKeepsCurrentValue,
                        ),
                        const SizedBox(height: 16),
                        _buildReadonlyInfo(
                          context: context,
                          label: l10n.file,
                          value: isBatch
                              ? '${widget.effectiveSongs.length} files selected'
                              : (widget.effectiveSongs.isNotEmpty
                                  ? widget.effectiveSongs.first.path
                                  : ''),
                          icon: AppIcons.pick(AppIcons.folderOpen, Icons.folder_open_rounded),
                        ),
                        const SizedBox(height: 10),
                        if (!canWriteToSourceFile)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              l10n.currentFileFormatCannotWriteBack,
                              style: TextStyle(
                                color: Colors.orangeAccent.withValues(
                                  alpha: 0.9,
                                ),
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ),
                        if (_errorMessage != null) ...[
                          Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Text(
                          isBatch
                              ? l10n.keepFieldHint
                              : l10n.leaveBlankDoesNotClearOriginalValue,
                          style: TextStyle(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.45)
                                : theme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.6),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        SettledViewInsetsBuilder(
                          builder: (context, bottomInset, _) => SizedBox(
                            height: bottomInset,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SettledViewInsetsBuilder(
                      builder: (context, bottomInset, child) => Container(
                        color: AppBlur.dialogSurface(context),
                        padding: EdgeInsets.fromLTRB(20, 8, 20, 18 + bottomInset),
                        child: child,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FilledButton(
                            onPressed: _isSaving || hasRemote ? null : _save,
                            child: _isSaving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(l10n.save),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
  }

  Widget _buildField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? helperText,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return TextField(
      controller: controller,
      enabled: !_isSaving,
      keyboardType: keyboardType,
      style: TextStyle(
          color: isDark ? Colors.white : theme.colorScheme.onSurface),
      cursorColor: theme.colorScheme.primary,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        prefixIcon: Icon(icon,
            color: isDark
                ? Colors.white70
                : theme.colorScheme.onSurfaceVariant),
        labelStyle: TextStyle(
            color: isDark
                ? Colors.white.withValues(alpha: 0.75)
                : theme.colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.75)),
        helperStyle: TextStyle(
            color: isDark
                ? Colors.white.withValues(alpha: 0.4)
                : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.04),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.08),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              BorderSide(color: theme.colorScheme.primary, width: 1.1),
        ),
      ),
    );
  }

  Widget _buildReadonlyInfo({
    required BuildContext context,
    required String label,
    required String value,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.7)
                  : theme.colorScheme.onSurfaceVariant,
              size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.55)
                        : theme.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.86)
                        : theme.colorScheme.onSurface,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
