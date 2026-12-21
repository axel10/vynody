import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../player/library/library_insights_service.dart';
import '../../player/library/library_overview_providers.dart';
import '../../player/remote/clients/remote_media_library_client.dart';
import '../../player/remote/proxy/remote_media_resolver.dart';
import '../../player/remote/remote_library_navigation.dart';
import '../../player/remote/remote_server_models.dart';
import '../../utils/remote_context_menu_utils.dart';
import '../../utils/remote_library_playback.dart';
import '../../widgets/insight_metric_text.dart';
import '../../widgets/library_action_bar.dart';
import '../../widgets/library_insight_list.dart';
import '../../widgets/library_selection_scope.dart';
import '../../widgets/library_sub_host_layout.dart';
import '../../widgets/library_toolbar_buttons.dart';
import '../../widgets/remote_artwork_widget.dart';
import '../../widgets/section_type_toggle.dart';

import 'package:vynody/utils/app_icons.dart';
/// 远程媒体库洞察页（最近播放 / 最多播放 / 最近添加）。
///
/// 直接复用本地媒体库的 [LibraryInsightList]，保证横竖屏顶栏、缩放网格/列表、
/// 指标样式与本地洞察页完全一致；能力遵循「服务端支持才展示」原则：
/// - 专辑维度（Subsonic / Navidrome / Jellyfin / Emby 均支持）支持分页浏览；
/// - 单曲维度仅在 [RemoteMediaLibraryClient.supportsSongInsights] 为 true
///   （Jellyfin / Emby）时展示「单曲 / 专辑」切换开关；
/// - 服务端接口不支持时间段流水查询，因此不展示时间范围筛选。
class RemoteLibraryInsightPage extends ConsumerStatefulWidget {
  const RemoteLibraryInsightPage({
    super.key,
    required this.server,
    required this.password,
    required this.insightType,
    this.initialType = SectionItemType.albums,
  });

  final RemoteServer server;
  final String password;
  final RemoteInsightType insightType;
  final SectionItemType initialType;

  @override
  ConsumerState<RemoteLibraryInsightPage> createState() =>
      _RemoteLibraryInsightPageState();
}

class _RemoteLibraryInsightPageState
    extends ConsumerState<RemoteLibraryInsightPage> {
  static const int _pageSize = 60;

  late final RemoteMediaLibraryClient _client;
  late SectionItemType _itemType;

  // Albums state
  bool _albumsInitialized = false;
  bool _isLoadingAlbums = false;
  bool _isLoadingMoreAlbums = false;
  bool _hasMoreAlbums = true;
  int _albumOffset = 0;
  List<TimeMachineAlbumEntry> _albums = [];
  final Map<String, Map<String, dynamic>> _albumRawByKey = {};
  String? _albumsError;

  // Songs state (Jellyfin / Emby only)
  bool _songsInitialized = false;
  bool _isLoadingSongs = false;
  bool _isLoadingMoreSongs = false;
  bool _hasMoreSongs = true;
  int _songOffset = 0;
  List<LibraryInsightSongEntry> _songs = [];
  final Map<String, Map<String, dynamic>> _songRawByKey = {};
  String? _songsError;

  bool get _supportsSongInsights => _client.supportsSongInsights;

  String get _albumListType => switch (widget.insightType) {
    RemoteInsightType.recentlyPlayed => 'recent',
    RemoteInsightType.mostPlayed => 'frequent',
    RemoteInsightType.recentlyAdded => 'newest',
  };

  LibrarySelectionScope get _selectionScope => switch (widget.insightType) {
    RemoteInsightType.recentlyPlayed => LibrarySelectionScope.recentlyPlayed,
    RemoteInsightType.mostPlayed => LibrarySelectionScope.mostPlayed,
    RemoteInsightType.recentlyAdded => LibrarySelectionScope.recentlyAdded,
  };

  @override
  void initState() {
    super.initState();
    _client = RemoteMediaLibraryClient.create(
      server: widget.server,
      password: widget.password,
    );
    _itemType = _supportsSongInsights
        ? widget.initialType
        : SectionItemType.albums;
    unawaited(_ensureCurrentTypeLoaded());
  }

  Future<void> _ensureCurrentTypeLoaded({bool forceRefresh = false}) {
    if (_itemType == SectionItemType.songs && _supportsSongInsights) {
      return _loadSongs(forceRefresh: forceRefresh);
    }
    return _loadAlbums(forceRefresh: forceRefresh);
  }

  void _loadMoreCurrent() {
    if (_itemType == SectionItemType.songs && _supportsSongInsights) {
      unawaited(_loadMoreSongs());
    } else {
      unawaited(_loadMoreAlbums());
    }
  }

  Future<void> _loadAlbums({bool forceRefresh = false}) async {
    if (_isLoadingAlbums) return;
    if (_albumsInitialized && !forceRefresh) return;

    setState(() {
      _isLoadingAlbums = true;
      _albumsError = null;
      if (forceRefresh) {
        _albumOffset = 0;
        _hasMoreAlbums = true;
      }
    });

    try {
      final list = await _client.getAlbumList(
        type: _albumListType,
        size: _pageSize,
        offset: 0,
      );
      if (!mounted) return;
      _albumRawByKey.clear();
      final entries = list.map(_mapAlbumEntry).toList();
      setState(() {
        _albums = entries;
        _albumOffset = list.length;
        _hasMoreAlbums = list.length >= _pageSize;
        _albumsInitialized = true;
        _isLoadingAlbums = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _albumsError = e.toString();
        _isLoadingAlbums = false;
      });
    }
  }

  Future<void> _loadMoreAlbums() async {
    if (_isLoadingAlbums || _isLoadingMoreAlbums || !_hasMoreAlbums) return;
    setState(() => _isLoadingMoreAlbums = true);
    try {
      final more = await _client.getAlbumList(
        type: _albumListType,
        size: _pageSize,
        offset: _albumOffset,
      );
      if (!mounted) return;
      final existingIds = _albumRawByKey.values
          .map((a) => a['id']?.toString())
          .toSet();
      final appended = more
          .where((a) => !existingIds.contains(a['id']?.toString()))
          .map(_mapAlbumEntry)
          .toList();
      setState(() {
        _albums = [..._albums, ...appended];
        _albumOffset += more.length;
        _hasMoreAlbums = more.length >= _pageSize && appended.isNotEmpty;
        _isLoadingMoreAlbums = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMoreAlbums = false);
    }
  }

  Future<void> _loadSongs({bool forceRefresh = false}) async {
    if (!_supportsSongInsights || _isLoadingSongs) return;
    if (_songsInitialized && !forceRefresh) return;

    setState(() {
      _isLoadingSongs = true;
      _songsError = null;
      if (forceRefresh) {
        _songOffset = 0;
        _hasMoreSongs = true;
      }
    });

    try {
      final rawList = await _client.getInsightSongs(
        type: widget.insightType,
        size: _pageSize,
        offset: 0,
      );
      if (!mounted) return;
      _songRawByKey.clear();
      final mapped = rawList.map(_mapSongEntry).toList();
      setState(() {
        _songs = mapped;
        _songOffset = rawList.length;
        _hasMoreSongs = rawList.length >= _pageSize;
        _songsInitialized = true;
        _isLoadingSongs = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _songsError = e.toString();
        _isLoadingSongs = false;
      });
    }
  }

  Future<void> _loadMoreSongs() async {
    if (!_supportsSongInsights ||
        _isLoadingSongs ||
        _isLoadingMoreSongs ||
        !_hasMoreSongs) {
      return;
    }
    setState(() => _isLoadingMoreSongs = true);
    try {
      final rawMore = await _client.getInsightSongs(
        type: widget.insightType,
        size: _pageSize,
        offset: _songOffset,
      );
      if (!mounted) return;
      final existingPaths = _songs.map((s) => s.song.path).toSet();
      final appended = rawMore
          .map(_mapSongEntry)
          .where((item) => !existingPaths.contains(item.song.path))
          .toList();
      setState(() {
        _songs = [..._songs, ...appended];
        _songOffset += rawMore.length;
        _hasMoreSongs = rawMore.length >= _pageSize && appended.isNotEmpty;
        _isLoadingMoreSongs = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMoreSongs = false);
    }
  }

  TimeMachineAlbumEntry _mapAlbumEntry(Map<String, dynamic> raw) {
    final rawGenres = raw['genres'];
    final genres = rawGenres is List
        ? rawGenres.whereType<String>().toList()
        : null;
    final entry = TimeMachineAlbumEntry(
      album: raw['title'] as String? ?? raw['name'] as String? ?? '',
      artist: raw['artist'] as String? ?? '',
      songs: const [],
      songCount: (raw['songCount'] as num?)?.toInt(),
      genres: (genres != null && genres.isNotEmpty) ? genres : null,
      year: (raw['year'] as num?)?.toInt(),
      totalPlayCount: (raw['playCount'] as num?)?.toInt() ?? 0,
      lastPlayedAt: _parseIsoMillis(
        raw['played'] as String? ?? raw['lastPlayed'] as String?,
      ),
      latestAddedAt: _parseIsoMillis(raw['created'] as String?),
    );
    _albumRawByKey[entry.stableId] = raw;
    return entry;
  }

  LibraryInsightSongEntry _mapSongEntry(Map<String, dynamic> raw) {
    final song = _client.buildMusicFile(raw);
    _songRawByKey[song.path] = raw;
    return LibraryInsightSongEntry(
      song: song,
      playCount: (raw['playCount'] as num?)?.toInt() ?? 0,
      lastPlayedAt: _parseIsoMillis(raw['lastPlayed'] as String?),
      createdAt: _parseIsoMillis(raw['created'] as String?),
    );
  }

  static int? _parseIsoMillis(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw)?.millisecondsSinceEpoch;
  }

  String _pageTitle(AppLocalizations l10n) => switch (widget.insightType) {
    RemoteInsightType.recentlyPlayed => l10n.recentlyPlayed,
    RemoteInsightType.mostPlayed => l10n.mostPlayed,
    RemoteInsightType.recentlyAdded => l10n.recentlyAdded,
  };

  String _emptyMessage(AppLocalizations l10n) => switch (widget.insightType) {
    RemoteInsightType.recentlyPlayed => l10n.noRecentlyPlayedSongs,
    RemoteInsightType.mostPlayed => l10n.noPlayHistory,
    RemoteInsightType.recentlyAdded => l10n.noRecentlyAddedSongs,
  };

  void _onTypeChanged(SectionItemType next) {
    if (!_supportsSongInsights || next == _itemType) return;
    setState(() => _itemType = next);
    unawaited(_ensureCurrentTypeLoaded());
  }

  void _openRemoteAlbum(TimeMachineAlbumEntry entry) {
    final raw = _albumRawByKey[entry.stableId];
    if (raw == null) return;
    final albumId = raw['id'] as String? ?? '';
    if (albumId.isEmpty) return;
    final albumTitle =
        raw['title'] as String? ?? raw['name'] as String? ?? entry.album;
    RemoteLibraryNavUtils.openAlbum(
      context,
      server: widget.server,
      password: widget.password,
      albumId: albumId,
      albumName: albumTitle,
      artistName: raw['artist'] as String?,
      coverArtId: raw['coverArt'] as String?,
    );
  }

  Future<void> _playVisibleAlbums(
    List<TimeMachineAlbumEntry> visibleAlbums, {
    required bool shuffle,
  }) async {
    final entities = <Map<String, dynamic>>[
      for (final entry in visibleAlbums) ?_albumRawByKey[entry.stableId],
    ];
    if (entities.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;
    final suffix = switch (widget.insightType) {
      RemoteInsightType.recentlyPlayed => 'insight-recently-played-albums',
      RemoteInsightType.mostPlayed => 'insight-most-played-albums',
      RemoteInsightType.recentlyAdded => 'insight-recently-added-albums',
    };
    await playRemoteLibraryEntities(
      context: context,
      ref: ref,
      server: widget.server,
      password: widget.password,
      kind: RemoteLibraryEntityKind.album,
      entities: entities,
      sourceId: 'remote-${widget.server.id}-$suffix',
      sourceName: _pageTitle(l10n),
      shuffle: shuffle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;
    final insets = LibrarySubHostInsets.of(context, ref);

    final isAlbums = _itemType == SectionItemType.albums || !_supportsSongInsights;
    final isLoading = isAlbums
        ? (_isLoadingAlbums && _albums.isEmpty)
        : (_isLoadingSongs && _songs.isEmpty);
    final loadError = isAlbums
        ? (_albums.isEmpty ? _albumsError : null)
        : (_songs.isEmpty ? _songsError : null);
    final isLoadingMore = isAlbums ? _isLoadingMoreAlbums : _isLoadingMoreSongs;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: LibraryInsightList(
        type: isAlbums ? SectionItemType.albums : SectionItemType.songs,
        title: _pageTitle(l10n),
        emptyText: _emptyMessage(l10n),
        selectionScope: _selectionScope,
        songs: isAlbums ? const <LibraryInsightSongEntry>[] : _songs,
        albums: isAlbums ? _albums : const <TimeMachineAlbumEntry>[],
        isLoading: isLoading,
        loadError: loadError,
        showRankIndex: false,
        hideTrailingOnPhone: true,
        enableSelection: false,
        showRemoteBadge: false,
        contentTopPadding: insets.topPadding,
        contentLeftPadding: insets.railWidth,
        onBack: () => Navigator.of(context).pop(),
        onRefresh: () => _ensureCurrentTypeLoaded(forceRefresh: true),
        onLoadMore: _loadMoreCurrent,
        isLoadingMore: isLoadingMore,
        onPlayAllOverride: isAlbums
            ? (_, visibleAlbums) =>
                  _playVisibleAlbums(visibleAlbums, shuffle: false)
            : null,
        onShufflePlayOverride: isAlbums
            ? (_, visibleAlbums) =>
                  _playVisibleAlbums(visibleAlbums, shuffle: true)
            : null,
        centerAction: _supportsSongInsights
            ? SectionTypeToggle(
                selected: _itemType,
                onChanged: _onTypeChanged,
                songsLabel: l10n.songs,
                albumsLabel: l10n.albums,
                fullWidth: isPortrait,
              )
            : null,
        headerAction: libraryToolbarIconButton(
          icon: AppIcons.pick(AppIcons.refresh, Icons.refresh_rounded),
          tooltip: l10n.refresh,
          onPressed: () => _ensureCurrentTypeLoaded(forceRefresh: true),
        ),
        extraActions: [
          LibraryToolbarAction(
            icon: AppIcons.pick(AppIcons.refresh, Icons.refresh_rounded),
            label: l10n.refresh,
            onPressed: () => _ensureCurrentTypeLoaded(forceRefresh: true),
          ),
        ],
        songCoverBuilder: (context, entry) {
          final coverId = RemoteMediaResolver.extractCoverArtId(entry.song);
          return RemoteArtworkWidget(
            server: widget.server,
            password: widget.password,
            coverArtId: coverId,
            size: 160,
            width: double.infinity,
            height: double.infinity,
            borderRadius: BorderRadius.zero,
          );
        },
        albumCoverBuilder: (context, entry) {
          final raw = _albumRawByKey[entry.stableId];
          final coverId = raw?['coverArt'] as String?;
          return RemoteArtworkWidget(
            server: widget.server,
            password: widget.password,
            coverArtId: coverId,
            size: 250,
            width: double.infinity,
            height: double.infinity,
            borderRadius: BorderRadius.zero,
          );
        },
        albumSubtitleBuilder: (context, entry) {
          final raw = _albumRawByKey[entry.stableId];
          final songCount = (raw?['songCount'] as num?)?.toInt();
          final artist = entry.artist.isNotEmpty
              ? entry.artist
              : l10n.unknownArtist;
          if (songCount != null && songCount > 0) {
            return '$artist • ${l10n.songCount(songCount)}';
          }
          return artist;
        },
        songTrailing: (context, entry) => switch (widget.insightType) {
          RemoteInsightType.recentlyPlayed => InsightMetricText(
            primary: entry.lastPlayedAt != null
                ? formatRelativeInsightDate(context, entry.lastPlayedAt)
                : '-',
            secondary: entry.playCount > 0
                ? l10n.playCountLabel(entry.playCount)
                : null,
          ),
          RemoteInsightType.mostPlayed => InsightMetricText(
            primary: l10n.playCountLabel(entry.playCount),
            secondary: entry.lastPlayedAt != null
                ? formatInsightDate(context, entry.lastPlayedAt)
                : null,
          ),
          RemoteInsightType.recentlyAdded => InsightMetricText(
            primary: entry.createdAt != null
                ? formatInsightDate(context, entry.createdAt)
                : '-',
            secondary: l10n.addedOn,
          ),
        },
        albumTrailing: (context, entry) => switch (widget.insightType) {
          RemoteInsightType.recentlyPlayed => entry.lastPlayedAt != null
              ? InsightMetricText(
                  primary: formatRelativeInsightDate(
                    context,
                    entry.lastPlayedAt,
                  ),
                  secondary: entry.totalPlayCount > 0
                      ? l10n.playCountLabel(entry.totalPlayCount)
                      : null,
                )
              : const SizedBox.shrink(),
          RemoteInsightType.mostPlayed => entry.totalPlayCount > 0
              ? InsightMetricText(
                  primary: l10n.playCountLabel(entry.totalPlayCount),
                )
              : const SizedBox.shrink(),
          RemoteInsightType.recentlyAdded => entry.latestAddedAt != null
              ? InsightMetricText(
                  primary: formatInsightDate(context, entry.latestAddedAt),
                  secondary: l10n.addedOn,
                )
              : const SizedBox.shrink(),
        },
        onAlbumTap: _openRemoteAlbum,
        onSongContextMenu: (ctx, globalPos, entry) {
          showRemoteSongContextMenu(
            context: ctx,
            globalPosition: globalPos,
            ref: ref,
            server: widget.server,
            password: widget.password,
            song: entry.song,
            playlist: _songs.map((e) => e.song).toList(),
            onViewArtist: () {
              final artist = entry.song.artist;
              if (artist != null && artist.isNotEmpty) {
                final raw = _songRawByKey[entry.song.path];
                RemoteLibraryNavUtils.openArtist(
                  ctx,
                  server: widget.server,
                  password: widget.password,
                  artistId: raw?['artistId'] as String? ?? '',
                  artistName: artist,
                );
              }
            },
          );
        },
        onAlbumContextMenu: (ctx, globalPos, entry) {
          final raw = _albumRawByKey[entry.stableId];
          final albumId = raw?['id'] as String? ?? '';
          if (albumId.isEmpty) return;
          final albumTitle =
              raw?['title'] as String? ?? raw?['name'] as String? ?? entry.album;
          showRemoteAlbumContextMenu(
            context: ctx,
            globalPosition: globalPos,
            ref: ref,
            server: widget.server,
            password: widget.password,
            albumId: albumId,
            albumTitle: albumTitle,
            artistName: raw?['artist'] as String? ?? entry.artist,
            coverArtId: raw?['coverArt'] as String?,
            onViewDetails: () => _openRemoteAlbum(entry),
            onViewArtist: () {
              final artistName = raw?['artist'] as String? ?? entry.artist;
              if (artistName.isNotEmpty) {
                RemoteLibraryNavUtils.openArtist(
                  ctx,
                  server: widget.server,
                  password: widget.password,
                  artistId: raw?['artistId'] as String? ?? '',
                  artistName: artistName,
                );
              }
            },
          );
        },
      ),
    );
  }
}
