import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/metadata/acoustid_service.dart';
import 'package:vynody/player/metadata/metadata_helper.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/metadata/musicbrainz_tag_completion_service.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/player/remote/remote_service_providers.dart';
import 'package:vynody/utils/localized_text.dart';

export 'package:vynody/dialogs/directory_cover_scope.dart';

AppLocalizations _l10n() => currentAppL10n;

final songTagCompletionControllerProvider = ChangeNotifierProvider.autoDispose
    .family<SongTagCompletionController, String>((ref, songPath) {
      return SongTagCompletionController(
        songPath: songPath,
        acoustidService: ref.read(acoustidServiceProvider),
        remoteResolverFuture: ref.read(remoteMediaResolverProvider.future),
      );
    });

class SongTagCompletionController extends ChangeNotifier {
  SongTagCompletionController({
    required this.songPath,
    required this.acoustidService,
    this.remoteResolverFuture,
    MusicBrainzTagCompletionService? service,
  }) : service = service ?? MusicBrainzTagCompletionService();

  final String songPath;
  final AcoustIDService acoustidService;
  final Future<RemoteMediaResolver>? remoteResolverFuture;
  final MusicBrainzTagCompletionService service;

  List<MusicBrainzTrackMatch> musicBrainzMatches = const [];
  List<AcoustIDResult> acoustidResults = const [];
  bool isMusicBrainzLoading = true;
  bool isAcoustIDLoading = true;
  bool isApplying = false;
  String? musicBrainzErrorMessage;
  String? errorMessage;
  String? acoustidClientErrorMessage;

  int _musicBrainzQueryRevision = 0;
  CancelToken? _musicBrainzCancelToken;
  CancelToken? _applyCancelToken;
  bool _disposed = false;

  void _emit() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void cancelPendingApply() {
    _applyCancelToken?.cancel('cancelled');
    _applyCancelToken = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _musicBrainzCancelToken?.cancel('disposed');
    _musicBrainzCancelToken = null;
    _applyCancelToken?.cancel('disposed');
    _applyCancelToken = null;
    super.dispose();
  }

  Future<void> loadMusicBrainzMatches({
    required String? title,
    required String? artist,
    required String? album,
    required int? durationMillis,
    required bool enableTitleQuery,
    required bool enableArtistQuery,
    required bool enableAlbumQuery,
    required bool enableDurationQuery,
  }) async {
    if (_disposed) return;

    _musicBrainzCancelToken?.cancel('superseded');
    final cancelToken = CancelToken();
    _musicBrainzCancelToken = cancelToken;

    final revision = ++_musicBrainzQueryRevision;
    isMusicBrainzLoading = true;
    musicBrainzErrorMessage = null;
    errorMessage = null;
    _emit();

    try {
      final results = await service.searchMatches(
        songPath: songPath,
        title: title,
        artist: artist,
        album: album,
        durationMillis: durationMillis,
        enableTitleQuery: enableTitleQuery,
        enableArtistQuery: enableArtistQuery,
        enableAlbumQuery: enableAlbumQuery,
        enableDurationQuery: enableDurationQuery,
        cancelToken: cancelToken,
      );

      if (_disposed || revision != _musicBrainzQueryRevision) return;
      musicBrainzMatches = results;
      isMusicBrainzLoading = false;
      musicBrainzErrorMessage = null;
      _emit();
    } catch (e) {
      if (e is DioException && e.type == DioExceptionType.cancel) {
        return;
      }
      if (_disposed || revision != _musicBrainzQueryRevision) return;
      musicBrainzErrorMessage = _l10n().musicBrainzNetworkErrorHint;
      isMusicBrainzLoading = false;
      _emit();
    }
  }

  Future<void> loadAcoustIDResult({required int? durationMillis}) async {
    if (_disposed) return;

    isAcoustIDLoading = true;
    acoustidClientErrorMessage = null;
    acoustidResults = const [];
    _emit();

    try {
      String effectivePath = songPath;
      if (RemoteMediaResolver.isRemoteUri(songPath)) {
        if (remoteResolverFuture != null) {
          final resolver = await remoteResolverFuture!;
          if (_disposed) return;
          effectivePath = await resolver.resolvePlayableLocalPath(songPath);
          if (_disposed) return;
        } else {
          isAcoustIDLoading = false;
          _emit();
          return;
        }
      }

      final durationSec = (durationMillis ?? 0) ~/ 1000;
      final results = await acoustidService.lookupByFingerprint(
        filePath: effectivePath,
        durationSeconds: durationSec,
      );

      if (_disposed) return;
      acoustidResults = results;
      isAcoustIDLoading = false;
      _emit();
    } on AcoustIDClientException catch (e) {
      debugPrint('AcoustID: client error ${e.statusCode}: ${e.message}');
      if (_disposed) return;
      acoustidClientErrorMessage = _l10n().acoustidRequestReturnedStatus(e.statusCode);
      isAcoustIDLoading = false;
      _emit();
    } catch (e) {
      debugPrint('AcoustID: Failed to load result: $e');
      if (_disposed) return;
      isAcoustIDLoading = false;
      _emit();
    }
  }

  Future<MusicBrainzTagSelectionResult?> applyAcoustIDSelection({
    required AcoustIDResult trackResult,
    required AcoustIDRecording recording,
    required String albumTitle,
    required String sourceLabel,
    required String fallbackTitle,
    required int? fallbackDurationMillis,
    String? releaseId,
    String? releaseGroupId,
    String? coverLargeUrl,
    String? coverThumbnailUrl,
    Map<String, dynamic>? raw,
    String? country,
    String? releaseDate,
    SongMetadata? existingMetadata,
    bool writeToFile = false,
  }) async {
    if (_disposed || isApplying) return null;

    final cancelToken = CancelToken();
    _applyCancelToken = cancelToken;

    isApplying = true;
    errorMessage = null;
    _emit();

    try {
      final coverArtBytes = await acoustidService.downloadCoverBytes(
        candidateUrls: [coverLargeUrl, coverThumbnailUrl],
        cancelToken: cancelToken,
      );
      if (_disposed || cancelToken.isCancelled) {
        if (!_disposed) {
          isApplying = false;
          _emit();
        }
        return null;
      }
      final durationMillis = recording.durationMillis ?? fallbackDurationMillis;
      final saved = await MetadataHelper.saveSelectedSongMetadata(
        filePath: songPath,
        title: recording.title.isNotEmpty ? recording.title : fallbackTitle,
        artist: recording.artist.isNotEmpty
            ? recording.artist
            : _l10n().unknownArtist,
        album: albumTitle,
        duration: durationMillis,
        artworkBytes: coverArtBytes,
        artworkSource: ArtworkSource.coverCompletion,
        existingMetadata: existingMetadata,
        writeToFile: writeToFile,
      );

      if (saved == null) {
        throw StateError(_l10n().writeTagDatabaseFailed);
      }

      final updated = saved.metadata;
      final resolvedCover = coverLargeUrl != null || coverThumbnailUrl != null
          ? ResolvedCover(
              endpoint: releaseId != null ? 'release' : 'release-group',
              id: releaseId ?? releaseGroupId ?? '',
              largeUrl: coverLargeUrl,
              thumbnailUrl: coverThumbnailUrl ?? coverLargeUrl,
            )
          : null;

      final result = MusicBrainzTagSelectionResult(
        metadata: updated,
        artworkBytes: coverArtBytes,
        match: _buildAcoustIDSelectionMatch(
          trackResult: trackResult,
          recording: recording,
          albumTitle: albumTitle,
          releaseId: releaseId,
          releaseGroupId: releaseGroupId,
          releaseDate: releaseDate,
          country: country,
          raw: raw,
          resolvedCover: resolvedCover,
          sourceLabel: sourceLabel,
          fallbackTitle: fallbackTitle,
          fallbackDurationMillis: fallbackDurationMillis,
        ),
      );

      if (_disposed) return null;
      isApplying = false;
      _emit();
      return result;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        if (!_disposed) {
          isApplying = false;
          _emit();
        }
        return null;
      }
      if (_disposed) return null;
      isApplying = false;
      errorMessage = _l10n().saveFailed;
      _emit();
      return null;
    } catch (e) {
      if (_disposed) return null;
      isApplying = false;
      errorMessage = _l10n().saveFailed;
      _emit();
      return null;
    } finally {
      if (identical(_applyCancelToken, cancelToken)) {
        _applyCancelToken = null;
      }
    }
  }

  Future<MusicBrainzTagSelectionResult?> applyMusicBrainzRelease({
    required MusicBrainzTrackMatch match,
    required MusicBrainzReleaseMatch release,
    required int? fallbackDurationMillis,
    SongMetadata? existingMetadata,
    bool writeToFile = false,
  }) async {
    if (_disposed || isApplying) return null;

    final cancelToken = CancelToken();
    _applyCancelToken = cancelToken;

    isApplying = true;
    errorMessage = null;
    _emit();

    try {
      final result = await service.applySelection(
        songPath: songPath,
        match: match,
        selectedRelease: release,
        fallbackDurationMillis: fallbackDurationMillis,
        existingMetadata: existingMetadata,
        writeToFile: writeToFile,
        cancelToken: cancelToken,
      );

      if (_disposed) return null;
      isApplying = false;
      _emit();
      return result;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        if (!_disposed) {
          isApplying = false;
          _emit();
        }
        return null;
      }
      if (_disposed) return null;
      isApplying = false;
      errorMessage = _l10n().saveFailed;
      _emit();
      return null;
    } catch (e) {
      if (_disposed) return null;
      isApplying = false;
      errorMessage = _l10n().saveFailed;
      _emit();
      return null;
    } finally {
      if (identical(_applyCancelToken, cancelToken)) {
        _applyCancelToken = null;
      }
    }
  }

  /// Applies only the cover (and derived artwork paths/palette) from
  /// [sourceMetadata] + [artworkBytes] to [siblingSongs] in the same folder,
  /// preserving all other metadata fields on each sibling track.
  Future<List<SongMetadata>> applyCoverToSiblingSongs({
    required List<SongMetadata> siblingSongs,
    required SongMetadata sourceMetadata,
    required Uint8List artworkBytes,
    required bool writeToFile,
  }) async {
    if (_disposed || siblingSongs.isEmpty || artworkBytes.isEmpty) {
      return const [];
    }

    final cancelToken = CancelToken();
    _applyCancelToken = cancelToken;

    isApplying = true;
    _emit();

    try {
      Map<String, String?>? batchWritePermissions;
      if (writeToFile && Platform.isAndroid) {
        final batchTargets = <({String filePath, String? fallbackMediaUri})>[
          for (final sibling in siblingSongs)
            if (!RemoteMediaResolver.isRemoteUri(sibling.path) &&
                isMetadataWritable(sibling.path))
              (filePath: sibling.path, fallbackMediaUri: null),
        ];
        if (batchTargets.isNotEmpty) {
          batchWritePermissions =
              await MetadataHelper.requestBatchWritePermissions(batchTargets);
        }
      }

      final updatedSiblings = <SongMetadata>[];
      for (final sibling in siblingSongs) {
        if (_disposed || cancelToken.isCancelled) break;
        final isWritable = writeToFile && isMetadataWritable(sibling.path);
        var canWriteThisFile = isWritable;
        String? effectiveMediaUri;

        if (canWriteThisFile &&
            batchWritePermissions != null &&
            batchWritePermissions.isNotEmpty) {
          final grantedUri = batchWritePermissions[sibling.path];
          if (grantedUri != null) {
            effectiveMediaUri = grantedUri;
          } else if (batchWritePermissions.containsKey(sibling.path)) {
            canWriteThisFile = false;
          }
        }

        final saved = await MetadataHelper.saveSelectedSongMetadata(
          filePath: sibling.path,
          title: sibling.title,
          artist: sibling.artist,
          album: sibling.album,
          albumArtist: sibling.albumArtist,
          duration: sibling.duration,
          trackNumber: sibling.trackNumber,
          genres: sibling.genres,
          year: sibling.year,
          artworkBytes: artworkBytes,
          artworkPath: sourceMetadata.artworkPath,
          thumbnailPath: sourceMetadata.thumbnailPath,
          artworkWidth: sourceMetadata.artworkWidth,
          artworkHeight: sourceMetadata.artworkHeight,
          artworkThemeColors: sourceMetadata.themeColorsBlob,
          artworkSource: sourceMetadata.artworkSource == ArtworkSource.coverCompletion
              ? ArtworkSource.coverCompletion
              : ArtworkSource.userCustom,
          existingMetadata: sibling,
          writeToFile: canWriteThisFile,
          fallbackToAppOnWriteFailure: true,
          fallbackMediaUri: effectiveMediaUri,
        );

        if (saved != null) {
          updatedSiblings.add(saved.metadata);
        }
      }

      if (!_disposed) {
        isApplying = false;
        _emit();
      }
      return updatedSiblings;
    } catch (e) {
      debugPrint('Failed to apply cover to sibling songs: $e');
      if (!_disposed) {
        isApplying = false;
        _emit();
      }
      return const [];
    } finally {
      if (identical(_applyCancelToken, cancelToken)) {
        _applyCancelToken = null;
      }
    }
  }
}

MusicBrainzTrackMatch _buildAcoustIDSelectionMatch({
  required AcoustIDResult trackResult,
  required AcoustIDRecording recording,
  required String albumTitle,
  required String sourceLabel,
  required String fallbackTitle,
  required int? fallbackDurationMillis,
  String? releaseId,
  String? releaseGroupId,
  String? releaseDate,
  String? country,
  Map<String, dynamic>? raw,
  ResolvedCover? resolvedCover,
}) {
  return MusicBrainzTrackMatch(
    recordingId: recording.id.isNotEmpty ? recording.id : trackResult.id,
    title: recording.title.isNotEmpty ? recording.title : fallbackTitle,
    artist: recording.artist.isNotEmpty
        ? recording.artist
        : _l10n().unknownArtist,
    album: albumTitle,
    releaseId: releaseId,
    releaseGroupId: releaseGroupId,
    releaseDate: releaseDate,
    country: country,
    durationMillis: recording.durationMillis ?? fallbackDurationMillis,
    trackNumber: null,
    score: (trackResult.score * 100).round().clamp(0, 100),
    disambiguation: sourceLabel,
    releases: const [],
    raw: raw ?? {'track': trackResult.raw, 'recording': recording.raw},
    resolvedCover: resolvedCover,
  );
}
