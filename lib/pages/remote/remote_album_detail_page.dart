import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../player/metadata/metadata_database.dart';
import 'package:oktoast/oktoast.dart';
import '../../models/music_file.dart';
import '../../player/audio/audio_riverpod.dart';
import '../../player/audio/audio_service.dart' show VinylSession;
import '../../player/audio/playback_source.dart';
import '../../player/library/album_track_order.dart';
import '../../player/remote/remote_server_models.dart';
import '../../player/remote/remote_server_riverpod.dart';
import '../../player/remote/clients/remote_media_library_client.dart';
import '../../player/remote/proxy/remote_media_resolver.dart';
import '../../widgets/remote_artwork_widget.dart';
import '../../widgets/vinyl/vinyl_inspector.dart';
import '../../widgets/album_detail_widgets.dart';
import '../../widgets/disc_section_header.dart';
import '../../widgets/app_top_nav_bar.dart';
import '../../widgets/playing_equalizer_icon.dart';
import '../../dialogs/remote_playlist_dialog.dart';
import '../../dialogs/remote_track_load_progress_dialog.dart';
import '../../widgets/draggable_song_item.dart';
import '../../l10n/app_localizations.dart';
import '../../player/remote/services/remote_download_service.dart';
import '../../player/remote/remote_library_navigation.dart';
import '../../utils/layout_constants.dart';
import '../../utils/remote_context_menu_utils.dart';
import '../../utils/remote_download_feedback.dart';
import '../../widgets/library_selection_scope.dart';
import '../../widgets/playback_ui_tuning.dart';
import '../../widgets/remote_page_shell.dart';
import 'widgets/remote_library_common_widgets.dart';
import 'widgets/remote_song_selection_panel.dart';

import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/widgets/artwork_reveal_scope.dart';
class RemoteAlbumDetailPage extends ConsumerStatefulWidget {
  final RemoteServer server;
  final String password;
  final String albumId;
  final String albumName;
  final String? artistName;
  final String? coverArtId;
  final String? highlightedSongPath;

  const RemoteAlbumDetailPage({
    super.key,
    required this.server,
    required this.password,
    required this.albumId,
    required this.albumName,
    this.artistName,
    this.coverArtId,
    this.highlightedSongPath,
  });

  @override
  ConsumerState<RemoteAlbumDetailPage> createState() =>
      _RemoteAlbumDetailPageState();
}

class _RemoteAlbumDetailPageState
    extends ConsumerState<RemoteAlbumDetailPage>
    with
        SelectionStateMixin<RemoteAlbumDetailPage, String>,
        SongSelectionMixin<RemoteAlbumDetailPage> {
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _albumData;
  List<MusicFile> _tracks = [];
  final Map<String, String> _artistIdBySongPath = {};
  bool _isStarred = false;
  bool _isTogglingStar = false;
  late final ScrollController _scrollController;
  final ValueNotifier<bool> _isCoverVisible = ValueNotifier<bool>(true);
  final ValueNotifier<double> _scrollProgress = ValueNotifier<double>(0.0);
  String? _highlightedSongPath;
  Timer? _highlightTimer;

  bool _isRevalidating = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    if (widget.highlightedSongPath != null) {
      _highlightedSongPath = widget.highlightedSongPath;
    }
    _loadAlbumDetails();
  }

  @override
  void didUpdateWidget(RemoteAlbumDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.albumId != widget.albumId ||
        oldWidget.server.id != widget.server.id) {
      cancelSongSelection();
      setState(() {
        _albumData = null;
        _tracks = [];
        _artistIdBySongPath.clear();
        _isStarred = false;
        _isTogglingStar = false;
        _isLoading = true;
        _error = null;
        _highlightedSongPath = widget.highlightedSongPath;
      });
      _loadAlbumDetails();
      return;
    }
    if (widget.highlightedSongPath != null &&
        widget.highlightedSongPath != oldWidget.highlightedSongPath) {
      _scrollToTrack(widget.highlightedSongPath!);
    }
  }

  void _onScroll() {
    final offset = _scrollController.offset;
    final isVisible = offset < 220.0;
    final progress = (offset / 140.0).clamp(0.0, 1.0);
    _scrollProgress.value = progress;
    if (isVisible != _isCoverVisible.value) {
      _isCoverVisible.value = isVisible;
    }
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _isCoverVisible.dispose();
    _scrollProgress.dispose();
    super.dispose();
  }

  void _scrollToTrack(String songPath) {
    if (!mounted || _tracks.isEmpty) return;
    final index = _tracks.indexWhere((t) => t.path == songPath);
    if (index == -1) return;

    setState(() {
      _highlightedSongPath = songPath;
    });
    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _highlightedSongPath = null;
        });
      }
    });

    if (_scrollController.hasClients) {
      final double headerEstimatedHeight = 280.0;
      final double trackHeight = 52.0;
      var discHeaderCountBefore = 0;
      final discSections = buildAlbumDiscSections(_tracks);
      if (discSections.length > 1) {
        for (final section in discSections) {
          if (section.indices.isNotEmpty && section.indices.first < index) {
            discHeaderCountBefore++;
          }
        }
      }
      final double itemOffset = headerEstimatedHeight +
          discHeaderCountBefore * 56.0 +
          index * trackHeight;
      final double viewportHeight = _scrollController.position.viewportDimension;
      double targetOffset = itemOffset - (viewportHeight / 2) + (trackHeight / 2);
      final maxScroll = _scrollController.position.maxScrollExtent;
      targetOffset = targetOffset.clamp(0.0, maxScroll);
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _loadAlbumDetails({bool forceRefresh = false}) async {
    // 1. Try reading from SQLite cache first for instant UI (SWR)
    if (!forceRefresh && _tracks.isEmpty) {
      try {
        final cache = await MetadataDatabase().getRemoteLibraryCache(
          serverId: widget.server.id,
          category: 'album_detail_${widget.albumId}',
        );
        if (cache != null && mounted) {
          final data = jsonDecode(cache.dataJson) as Map<String, dynamic>;
          final album = data['album'] as Map<String, dynamic>?;
          final songList = (data['songs'] as List?)
                  ?.whereType<Map<String, dynamic>>()
                  .toList() ??
              [];
          final client = RemoteMediaLibraryClient.create(
            server: widget.server,
            password: widget.password,
          );
          final parsedTracks = <MusicFile>[];
          final artistIds = <String, String>{};
          for (final item in songList) {
            final track = client.buildMusicFile(item);
            parsedTracks.add(track);
            final artistId = (item['artistId'] as String? ?? '').trim();
            if (artistId.isNotEmpty) {
              artistIds[track.path] = artistId;
            }
          }
          final isStarred = data['isStarred'] == true;

          if (parsedTracks.isNotEmpty || album != null) {
            setState(() {
              _albumData = album;
              _tracks = sortAlbumTracks(parsedTracks);
              _artistIdBySongPath
                ..clear()
                ..addAll(artistIds);
              _isStarred = isStarred;
              _isLoading = false;
              _error = null;
            });

            if (_highlightedSongPath != null) {
              final targetPath = _highlightedSongPath!;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scrollToTrack(targetPath);
              });
            }

            _revalidateAlbumDetails();
            return;
          }
        }
      } catch (_) {}
    }

    if (!forceRefresh && _tracks.isNotEmpty) {
      _revalidateAlbumDetails();
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    await _fetchAndApplyAlbumDetails(isBackground: false);
  }

  Future<void> _revalidateAlbumDetails() async {
    if (_isRevalidating || !mounted) return;
    _isRevalidating = true;
    try {
      await _fetchAndApplyAlbumDetails(isBackground: true);
    } finally {
      _isRevalidating = false;
    }
  }

  Future<void> _fetchAndApplyAlbumDetails({required bool isBackground}) async {
    try {
      final client = RemoteMediaLibraryClient.create(
        server: widget.server,
        password: widget.password,
      );
      final album = await client.getAlbum(widget.albumId);
      if (album == null) {
        if (!mounted || isBackground) return;
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _error = l10n.albumNotFound;
          _isLoading = false;
        });
        return;
      }

      final songList = album['song'] as List?;
      final List<MusicFile> parsedTracks = [];
      final List<Map<String, dynamic>> rawSongs = [];
      final artistIds = <String, String>{};
      if (songList != null) {
        for (final item in songList) {
          if (item is Map<String, dynamic>) {
            rawSongs.add(item);
            final track = client.buildMusicFile(item);
            parsedTracks.add(track);
            final artistId = (item['artistId'] as String? ?? '').trim();
            if (artistId.isNotEmpty) {
              artistIds[track.path] = artistId;
            }
          }
        }
      }

      final isStarred = album['starred'] != null;
      if (!mounted) return;

      final orderedTracks = sortAlbumTracks(parsedTracks);
      bool hasChanged = true;
      if (isBackground && _tracks.isNotEmpty) {
        if (_tracks.length == orderedTracks.length && _isStarred == isStarred) {
          hasChanged = false;
          for (int i = 0; i < _tracks.length; i++) {
            if (_tracks[i].path != orderedTracks[i].path ||
                _tracks[i].title != orderedTracks[i].title) {
              hasChanged = true;
              break;
            }
          }
        }
      }

      if (!isBackground || hasChanged) {
        setState(() {
          _albumData = album;
          _tracks = orderedTracks;
          _artistIdBySongPath
            ..clear()
            ..addAll(artistIds);
          _isStarred = isStarred;
          _isLoading = false;
          _error = null;
        });
      }

      if (_highlightedSongPath != null && !isBackground) {
        final targetPath = _highlightedSongPath!;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToTrack(targetPath);
        });
      }

      final cachePayload = {
        'album': album,
        'isStarred': isStarred,
        'songs': rawSongs,
      };
      unawaited(MetadataDatabase().saveRemoteLibraryCache(
        serverId: widget.server.id,
        category: 'album_detail_${widget.albumId}',
        dataJson: jsonEncode(cachePayload),
        count: parsedTracks.length,
      ));
    } catch (e) {
      if (!mounted || isBackground) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleStarAlbum(AppLocalizations l10n) async {
    final albumId = widget.albumId;
    if (albumId.isEmpty || _isTogglingStar) return;

    final serverId = widget.server.id;
    final previousStarred = _isStarred;
    final nextStarred = !previousStarred;

    _isTogglingStar = true;
    setState(() => _isStarred = nextStarred);

    final client = RemoteMediaLibraryClient.create(
      server: widget.server,
      password: widget.password,
    );

    var ok = false;
    try {
      ok = previousStarred
          ? await client.unstar(albumId: albumId)
          : await client.star(albumId: albumId);
    } catch (_) {
      ok = false;
    }

    final isSameAlbum =
        mounted && widget.server.id == serverId && widget.albumId == albumId;
    if (!isSameAlbum) return;

    _isTogglingStar = false;
    if (!ok) {
      setState(() => _isStarred = previousStarred);
      showToast(l10n.starFailed);
      return;
    }
    showToast(nextStarred ? l10n.starredSuccess : l10n.unstarredSuccess);
  }

  Future<void> _playAll({bool shuffle = false}) async {
    if (_tracks.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final audioService = ref.read(audioServiceProvider);
    final playlist = List<MusicFile>.from(_tracks);
    if (shuffle) {
      playlist.shuffle();
    }
    await audioService.playPlaylist(
      playlist,
      source: PlaybackSource(
        type: PlaybackSourceType.album,
        id: 'remote-${widget.server.id}-${widget.albumId}',
        name: widget.albumName,
      ),
    );
    showToast(l10n.playingTracksCount(_tracks.length));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;
    // 只订阅当前曲目路径；播放状态在 build 顶部订阅一次，不再让
    // itemBuilder 为每个可见行重复 watch 同一个 provider。
    final currentPath = ref.watch(
      audioCurrentMusicProvider.select((music) => music?.path),
    );
    final isAudioPlaying = ref.watch(audioIsPlayingProvider);
    final coverId = widget.coverArtId ?? _albumData?['coverArt'] as String?;
    final artist = RemoteMediaResolver.extractAlbumDisplayArtist(_albumData) ??
        widget.artistName ??
        l10n.unknownArtist;
    final year = _albumData?['year'] as int?;
    final genre = _albumData?['genre'] as String?;

    final bottomOffset = MiniPlayerUiTuning.getListBottomPadding(
      context,
      hasPlayingMusic: currentPath != null,
      isSelectionMode: isSelectionMode,
      selectionPanelHeight: 220.0,
    );
    final selectedSongs = getSelectedSongs(_tracks);

    final albumTitle = (widget.albumName.isNotEmpty && widget.albumName != 'Untitled')
        ? widget.albumName
        : (_albumData?['name'] as String? ??
            _albumData?['title'] as String? ??
            widget.albumName);

    final double barHeight = AppTopNavBar.getBarHeight(context);

    final metadataWidget = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        _InfoChip(
          label: l10n.songCount(_tracks.length),
        ),
        if (year != null && year > 0)
          _InfoChip(
            label: '$year',
          ),
        if (genre != null && genre.isNotEmpty)
          _InfoChip(
            label: genre,
          ),
      ],
    );

    final outlinedStyle = !isPortrait
        ? OutlinedButton.styleFrom(
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          )
        : null;

    final actionButtons = [
      FilledButton.icon(
        onPressed: _tracks.isNotEmpty ? () => _playAll(shuffle: false) : null,
        icon: Icon(AppIcons.pick(AppIcons.play, Icons.play_arrow_rounded), size: 20),
        label: Text(l10n.playAll),
        style: !isPortrait
            ? FilledButton.styleFrom(
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              )
            : null,
      ),
      OutlinedButton.icon(
        onPressed: _tracks.isNotEmpty ? () => _playAll(shuffle: true) : null,
        icon: Icon(AppIcons.pick(AppIcons.shuffle, Icons.shuffle_rounded), size: 18),
        label: Text(l10n.shufflePlay),
        style: outlinedStyle,
      ),
      OutlinedButton.icon(
        onPressed: _tracks.isNotEmpty
            ? () => RemoteAddToPlaylistDialog.show(
                  context,
                  ref: ref,
                  server: widget.server,
                  password: widget.password,
                  songs: _tracks,
                )
            : null,
        icon: Icon(AppIcons.pick(AppIcons.playlistAdd, Icons.playlist_add_rounded), size: 18),
        label: Text(l10n.addToPlaylist),
        style: outlinedStyle,
      ),
      OutlinedButton.icon(
        onPressed: _tracks.isNotEmpty
            ? () async {
                // 返回 null 表示用户在进度浮层里点了取消，这时不该再报「已加入」。
                final queued = await runWithRemoteTrackLoadProgress<bool>(
                  context: context,
                  immediate: true,
                  task: () async {
                    await ref.read(remoteDownloadTasksProvider.notifier).enqueue(
                          RemoteDownloadRequest(
                            server: widget.server,
                            password: widget.password,
                            songs: _tracks,
                          ),
                        );
                    return true;
                  },
                );
                if (queued != true) return;
                showRemoteDownloadQueuedFeedback(context, ref, _tracks.length);
              }
            : null,
        icon: Icon(AppIcons.pick(AppIcons.download, Icons.download_rounded), size: 18),
        label: Text(l10n.download),
        style: outlinedStyle,
      ),
      OutlinedButton.icon(
        onPressed: () => _toggleStarAlbum(AppLocalizations.of(context)!),
        icon: Icon(
          _isStarred ? AppIcons.pick(AppIcons.favoriteActive, Icons.favorite_rounded) : AppIcons.pick(AppIcons.favorite, Icons.favorite_border_rounded),
          size: 18,
          color: _isStarred ? theme.colorScheme.primary : null,
        ),
        label: Text(
          l10n.btnFavorite,
          style: TextStyle(
            color: _isStarred ? theme.colorScheme.primary : null,
          ),
        ),
        style: outlinedStyle,
      ),
    ];

    final discSections = buildAlbumDiscSections(_tracks);
    final hasMultipleDiscs = discSections.length > 1;
    final discLocalTrackNumbers = hasMultipleDiscs
        ? buildDiscLocalTrackNumbers(discSections)
        : const <int, int>{};

    Widget buildTrackItem(BuildContext context, int index) {
                              final song = _tracks[index];
                              final isPlaying = currentPath == song.path;
                              final isHighlighted = _highlightedSongPath == song.path;
                              final isSelected = isSongSelected(song.path);
                              final trackNum = song.trackNumber ??
                                  (hasMultipleDiscs
                                      ? (discLocalTrackNumbers[index] ?? 1)
                                      : index + 1);
                              final trackLabel = '$trackNum'.padLeft(2, '0');
                              final durationLabel = song.durationMillis != null &&
                                      song.durationMillis! > 0
                                  ? _formatDuration(song.durationMillis!)
                                  : null;

                              return DraggableSongItem(
                                song: song,
                                enabled: true,
                                isSelected: isSelected,
                                isSelectionMode: isSelectionMode,
                                selectedPaths: selectedSongPaths,
                                child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onSecondaryTapDown: (details) {
                                  if (!isSelectionMode) {
                                    showRemoteSongContextMenu(
                                      context: context,
                                      globalPosition: details.globalPosition,
                                      ref: ref,
                                      server: widget.server,
                                      password: widget.password,
                                      song: song,
                                      playlist: _tracks,
                                      onMultiSelect: () => enterSongSelectionMode(song.path),
                                      onViewArtist: () {
                                        if (song.artist != null && song.artist!.isNotEmpty) {
                                          RemoteLibraryNavUtils.openArtist(
                                            context,
                                            server: widget.server,
                                            password: widget.password,
                                            artistId: _artistIdBySongPath[song.path] ??
                                                (_albumData?['artistId'] as String? ?? ''),
                                            artistName: song.artist!,
                                          );
                                        }
                                      },
                                    );
                                  }
                                },
                                onLongPressStart: (details) {
                                  lastAnchorIndex = index;
                                  if (!isSelectionMode) {
                                    enterSongSelectionMode(song.path);
                                  } else {
                                    toggleSongSelection(song.path);
                                  }
                                },
                                child: Align(
                                  alignment: Alignment.center,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: kSingleColumnContentMaxWidth,
                                    ),
                                    child: Container(
                                      decoration: (!isPortrait)
                                          ? BoxDecoration(
                                              border: Border(
                                                bottom: BorderSide(
                                                  color: theme
                                                      .colorScheme.outlineVariant
                                                      .withValues(
                                                    alpha: isDark ? 0.5 : 0.4,
                                                  ),
                                                  width: 0.8,
                                                ),
                                              ),
                                            )
                                          : null,
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                        decoration: BoxDecoration(
                                          color: isSelectionMode && isSelected
                                              ? theme.colorScheme.primaryContainer
                                                  .withValues(alpha: 0.35)
                                              : (isHighlighted
                                                  ? theme.colorScheme.primaryContainer
                                                      .withValues(alpha: 0.6)
                                                  : (isPlaying
                                                      ? theme.colorScheme.primaryContainer
                                                          .withValues(alpha: 0.35)
                                                      : Colors.transparent)),
                                          borderRadius: !isPortrait
                                              ? BorderRadius.circular(8)
                                              : BorderRadius.zero,
                                        ),
                                        child: Material(
                                          color: Colors.transparent,
                                          borderRadius: !isPortrait
                                              ? BorderRadius.circular(8)
                                              : BorderRadius.zero,
                                          child: InkWell(
                                            borderRadius: !isPortrait
                                                ? BorderRadius.circular(8)
                                                : BorderRadius.zero,
                                            onTap: () {
                                              handleSongTap(
                                                index: index,
                                                songPath: song.path,
                                                allSongs: _tracks,
                                                onNormalTap: () async {
                                                  final audioService =
                                                      ref.read(audioServiceProvider);
                                                  await audioService.playPlaylist(
                                                    _tracks,
                                                    initialIndex: index,
                                                    source: PlaybackSource(
                                                      type: PlaybackSourceType.album,
                                                      id: 'remote-${widget.server.id}-${widget.albumId}',
                                                      name: widget.albumName,
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 6,
                                              ),
                                              child: Row(
                                              children: [
                                                SizedBox(
                                                  width: _tracks.length >= 100 ? 40 : 32,
                                                  child: Center(
                                                    child: isSelectionMode
                                                        ? Checkbox(
                                                            value: isSelected,
                                                            onChanged: (_) =>
                                                                toggleSongSelection(
                                                              song.path,
                                                            ),
                                                          )
                                                        : (isPlaying
                                                            ? PlayingEqualizerIcon(
                                                                color:
                                                                    theme.colorScheme.primary,
                                                                size: 16,
                                                                isPlaying: isAudioPlaying,
                                                              )
                                                            : FittedBox(
                                                                fit: BoxFit.scaleDown,
                                                                child: Text(
                                                                  trackLabel,
                                                                  textAlign: TextAlign.center,
                                                                  style: theme
                                                                      .textTheme.bodyMedium
                                                                      ?.copyWith(
                                                                    color: isHighlighted
                                                                        ? theme.colorScheme.primary
                                                                        : theme.colorScheme
                                                                            .onSurfaceVariant,
                                                                    fontWeight:
                                                                        FontWeight.w600,
                                                                  ),
                                                                ),
                                                              )),
                                                  ),
                                                ),
                                                const SizedBox(width: 16),
                                                Expanded(
                                                  child: Text(
                                                    song.displayName,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: theme.textTheme.bodyLarge
                                                        ?.copyWith(
                                                      color: (isPlaying || isHighlighted)
                                                          ? theme.colorScheme.primary
                                                          : null,
                                                      fontWeight: (isPlaying || isHighlighted)
                                                          ? FontWeight.w700
                                                          : null,
                                                    ),
                                                  ),
                                                ),
                                                if (durationLabel != null) ...[
                                                  const SizedBox(width: 12),
                                                  Text(
                                                    durationLabel,
                                                  style: theme.textTheme.bodyMedium
                                                      ?.copyWith(
                                                    color: theme
                                                        .colorScheme.onSurfaceVariant,
                                                  ),
                                                ),
                                              ],
                                              if (!isSelectionMode) ...[
                                                const SizedBox(width: 4),
                                                Builder(
                                                  builder: (btnContext) => IconButton(
                                                    icon: Icon(AppIcons.pick(AppIcons.moreVertical, Icons.more_vert_rounded), size: 18),
                                                    visualDensity: VisualDensity.compact,
                                                    padding: EdgeInsets.zero,
                                                    splashRadius: 18,
                                                    onPressed: () {
                                                      final renderBox = btnContext
                                                          .findRenderObject() as RenderBox?;
                                                      if (renderBox != null) {
                                                        final position = renderBox
                                                            .localToGlobal(Offset.zero);
                                                        final size = renderBox.size;
                                                        showRemoteSongContextMenu(
                                                          context: context,
                                                          globalPosition: position +
                                                              Offset(
                                                                size.width / 2,
                                                                size.height,
                                                              ),
                                                          ref: ref,
                                                          server: widget.server,
                                                          password: widget.password,
                                                          song: song,
                                                          playlist: _tracks,
                                                          onMultiSelect: () => enterSongSelectionMode(song.path),
                                                          onViewArtist: () {
                                                            if (song.artist != null &&
                                                                song.artist!.isNotEmpty) {
                                                              RemoteLibraryNavUtils.openArtist(
                                                                context,
                                                                server: widget.server,
                                                                password: widget.password,
                                                                artistId: _artistIdBySongPath[song.path] ??
                                                                    (_albumData?['artistId'] as String? ?? ''),
                                                                artistName: song.artist!,
                                                              );
                                                            }
                                                          },
                                                        );
                                                      }
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
    }

    Widget cover(double radius) {
      final child = RemoteArtworkWidget(
        server: widget.server,
        password: widget.password,
        coverArtId: coverId,
        size: 220,
        borderRadius: BorderRadius.circular(radius),
      );
      if (isSelectionMode) return child;
      return VinylCover(
        albumKey: 'remote-${widget.server.id}-${widget.albumId}',
        readLyrics: (keys) => MetadataDatabase().getLyricsCachesByKeys(keys),
        createTransport: (tracks) => VinylSession(
          ref.read(audioServiceProvider),
          tracks,
          PlaybackSource(
            type: PlaybackSourceType.album,
            id: 'remote-${widget.server.id}-${widget.albumId}',
            name: widget.albumName,
          ),
        ),
        title: albumTitle,
        artist: artist,
        tracks: _tracks,
        year: year != null && year > 0 ? '$year' : null,
        buildArtwork: (onImageLoaded) => RemoteArtworkWidget(
          server: widget.server,
          password: widget.password,
          coverArtId: coverId,
          size: 600,
          cacheSize: 220, // Matches detail page 320px tier for zero-flash cache hit.
          borderRadius: BorderRadius.zero,
          fallbackWidget: const SizedBox.shrink(),
          onImageLoaded: onImageLoaded,
        ),
        loadOriginal: (coverId == null || coverId.isEmpty)
            ? null
            : (onImageLoaded) async => RemoteArtworkWidget(
                server: widget.server,
                password: widget.password,
                coverArtId: coverId,
                size: 600, // 512px HD overlay.
                borderRadius: BorderRadius.zero,
                fallbackWidget: const SizedBox.shrink(),
                onImageLoaded: onImageLoaded,
              ),
        child: child,
      );
    }

    final Widget scrollBody = RefreshIndicator(
      onRefresh: () => _loadAlbumDetails(forceRefresh: true),
      child: ArtworkRevealScope(
child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          if (!isPortrait)
            SliverToBoxAdapter(
              child: SizedBox(height: barHeight),
            ),
          SliverToBoxAdapter(
            child: isPortrait
                ? AlbumPortraitHeaderBanner(
                    title: albumTitle,
                    subtitle: artist,
                    tagLabel: l10n.albumLabel.toUpperCase(),
                    metadata: metadataWidget,
                    actionButtons: actionButtons,
                    coverWidget: cover(16),
                    barHeight: barHeight,
                  )
                : AlbumLandscapeHeaderBanner(
                    title: albumTitle,
                    subtitle: artist,
                    tagLabel: l10n.albumLabel.toUpperCase(),
                    metadata: metadataWidget,
                    actionButtons: actionButtons,
                    alignActionsToBottom: true,
                    coverWidget: cover(12),
                  ),
          ),
          if (isPortrait) const SliverToBoxAdapter(child: SizedBox(height: 8)),
          // Track List
          if (!hasMultipleDiscs)
            SliverFixedExtentList.builder(
              itemExtent: 52.0,
              itemCount: _tracks.length,
              itemBuilder: buildTrackItem,
            )
          else
            SliverMainAxisGroup(
              slivers: [
                for (var s = 0; s < discSections.length; s++) ...[
                  SliverToBoxAdapter(
                    child: DiscSectionHeader(
                      discNumber: discSections[s].discNumber,
                      discTotal: discSections[s].discTotal,
                      isFirst: s == 0,
                    ),
                  ),
                  SliverFixedExtentList.builder(
                    itemExtent: 52.0,
                    itemCount: discSections[s].indices.length,
                    itemBuilder: (context, localIndex) => buildTrackItem(
                      context,
                      discSections[s].indices[localIndex],
                    ),
                  ),
                ],
              ],
            ),
                          SliverToBoxAdapter(child: SizedBox(height: bottomOffset)),
                        ],
                      ),
),
                    );

    Widget buildBody() {
      if (_isLoading) {
        return const Center(
          child: SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        );
      }
      if (_error != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppIcons.pick(AppIcons.warning, Icons.error_outline_rounded),
                  size: 48,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 12),
                Text(l10n.errorWithMessage(_error!), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _loadAlbumDetails,
                  icon: Icon(AppIcons.pick(AppIcons.refresh, Icons.refresh_rounded)),
                  label: Text(l10n.retry),
                ),
              ],
            ),
          ),
        );
      }
      return scrollBody;
    }

    return RemotePageShell(
      // 远程库已是一级 tab，外层不再 `Padding(left: railWidth)`：
      // 横屏时让位必须落在页面内部，否则整页被 Rail 压住左边缘。
      avoidRail: true,
      forceHeaderVisible: isSelectionMode,
      enableFloatingCapsule: true,
      popScopeCanPop: !isSelectionMode,
      onPopBlocked: cancelSongSelection,
      contentBuilder: (context) => buildBody(),
      navBarBuilder: (context, isHeaderVisible, isPastTop) => AppTopNavBar(
        title: albumTitle,
        parentTitle: l10n.albums,
        titleKey: const ValueKey('remote_album_title'),
        isFloatingCapsule: isPastTop,
        contentMaxWidth: kSingleColumnContentMaxWidth,
        onBack: _handleBack,
        actions: !isPortrait
            ? [
                RemoteTopNavRefreshButton(
                  isLoading: _isLoading,
                  onRefresh: () => _loadAlbumDetails(forceRefresh: true),
                ),
              ]
            : null,
      ),
      selectionPanel: (!_isLoading && _error == null)
          ? AnimatedSelectionPanel(
              isVisible: isSelectionMode,
              child: RemoteSongSelectionPanel(
                panelKey: const ValueKey('remote-album-selection-panel'),
                server: widget.server,
                password: widget.password,
                selectedSongs: selectedSongs,
                allSongs: _tracks,
                onToggleSelectAll: () => toggleSelectAllSongs(_tracks),
                onFetchSongs: () async => selectedSongs,
                onClearSelection: cancelSongSelection,
                onStarredChanged: (starredIds) {
                  ref
                      .read(activeRemoteSessionProvider.notifier)
                      .updateNavidromeSongs(
                        starredSongIds: {
                          ...?ref
                              .read(activeRemoteSessionProvider)
                              ?.navidromeStarredSongIds,
                          ...starredIds,
                        },
                      );
                },
                onDownload: () async {
                  final sel = List<MusicFile>.from(selectedSongs);
                  if (sel.isEmpty) return;
                  final queued = await runWithRemoteTrackLoadProgress<bool>(
                    context: context,
                    immediate: true,
                    task: () async {
                      await ref
                          .read(remoteDownloadTasksProvider.notifier)
                          .enqueue(
                            RemoteDownloadRequest(
                              server: widget.server,
                              password: widget.password,
                              songs: sel,
                            ),
                          );
                      return true;
                    },
                  );
                  // 取消时保留选中状态，方便用户直接重试。
                  if (queued != true) return;
                  cancelSongSelection();
                  showRemoteDownloadQueuedFeedback(context, ref, sel.length);
                },
              ),
            )
          : null,
    );
  }

  void _handleBack() {
    if (isSelectionMode) {
      cancelSongSelection();
      return;
    }
    Navigator.of(context).maybePop();
  }

  String _formatDuration(int millis) {
    final dur = Duration(milliseconds: millis);
    final m = dur.inMinutes;
    final s = dur.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

typedef NavidromeAlbumDetailPage = RemoteAlbumDetailPage;
