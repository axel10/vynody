import 'dart:async';
import 'dart:io';

import 'package:audio_core/audio_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_taglib/flutter_taglib.dart' as taglib;
import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';

import 'package:vynody/transcode/transcode_models.dart';
import 'cue_parser.dart';

/// Cancellation token for an ongoing CUE split operation.
class CueSplitCancellationToken {
  bool _isCancelled = false;

  bool get isCancelled => _isCancelled;

  void cancel() {
    _isCancelled = true;
  }
}

/// A single track prepared for CUE audio splitting.
@immutable
class CueSplitTrackItem {
  const CueSplitTrackItem({
    required this.trackNumber,
    required this.title,
    required this.artist,
    required this.album,
    required this.sourceAudioPath,
    required this.startMs,
    this.endMs,
    this.albumArtist,
    this.year,
    this.discNumber,
    this.genres = const <String>[],
  });

  final int trackNumber;
  final String title;
  final String artist;
  final String album;
  final String? albumArtist;
  final int? year;
  final int? discNumber;
  final List<String> genres;
  final String sourceAudioPath;
  final int startMs;
  final int? endMs;
}

/// Configuration for splitting tracks from a parsed CUE sheet.
@immutable
class CueSplitOptions {
  const CueSplitOptions({
    required this.draft,
    required this.outputDirectory,
    this.createAlbumSubfolder = true,
    this.copyCoverArt = true,
    this.albumTitle,
  });

  final TranscodeDraft draft;
  final String outputDirectory;
  final bool createAlbumSubfolder;
  final bool copyCoverArt;
  final String? albumTitle;
}

/// Progress snapshot emitted during CUE splitting.
@immutable
class CueSplitProgress {
  const CueSplitProgress({
    required this.completedTracks,
    required this.totalTracks,
    required this.currentTrackTitle,
    this.currentTrackProgress,
    this.statusMessage,
  });

  final int completedTracks;
  final int totalTracks;
  final String currentTrackTitle;
  final double? currentTrackProgress;
  final String? statusMessage;

  double get overallProgress {
    if (totalTracks <= 0) return 0.0;
    final current = (currentTrackProgress ?? 0.0).clamp(0.0, 1.0);
    return ((completedTracks + current) / totalTracks).clamp(0.0, 1.0);
  }
}

/// Final outcome of a CUE split batch.
@immutable
class CueSplitSummary {
  const CueSplitSummary({
    required this.successCount,
    required this.failureCount,
    required this.cancelled,
    required this.outputPaths,
    required this.errors,
    required this.effectiveOutputDirectory,
  });

  final int successCount;
  final int failureCount;
  final bool cancelled;
  final List<String> outputPaths;
  final List<String> errors;
  final String effectiveOutputDirectory;

  String? get firstOutputPath =>
      outputPaths.isNotEmpty ? outputPaths.first : null;
}

typedef CueSplitProgressCallback = void Function(CueSplitProgress progress);

/// Orchestrates CUE track extraction, per-track metadata/artwork tagging, and library refresh.
///
/// Original `.cue` and source audio files remain strictly read-only.
class CueSplitService {
  CueSplitService({
    AudioConverter? converter,
    AudioCoreController? audioCoreController,
  }) : _converter = converter ?? AudioConverter(),
       _audioCoreController = audioCoreController ?? AudioCoreController();

  final AudioConverter _converter;
  final AudioCoreController _audioCoreController;

  static const Set<String> _coverExtensions = <String>{
    'jpg',
    'jpeg',
    'png',
    'webp',
  };

  static const List<String> _preferredCoverStems = <String>[
    'cover',
    'folder',
    'front',
    'album',
    'albumart',
    'artwork',
  ];

  Future<ConverterCapabilities> getCapabilities() {
    return _converter.getCapabilities();
  }

  /// Resolves the actual target directory taking [CueSplitOptions.createAlbumSubfolder] into account.
  static String resolveEffectiveOutputDirectory(CueSplitOptions options) {
    final baseDir = options.outputDirectory.trim();
    if (!options.createAlbumSubfolder) {
      return baseDir;
    }
    final rawAlbum = options.albumTitle?.trim() ?? '';
    final folderName = CueParser.sanitizeFileName(
      rawAlbum.isNotEmpty ? rawAlbum : 'CUE Split',
      fallback: 'CUE Split',
    );
    return p.join(baseDir, folderName);
  }

  /// Builds a safe output base file name (without extension) for a track.
  static String buildTrackBaseFileName(CueSplitTrackItem item) {
    final prefix = item.trackNumber.toString().padLeft(2, '0');
    final safeTitle = CueParser.sanitizeFileName(
      item.title,
      fallback: 'Track $prefix',
    );
    return '$prefix - $safeTitle';
  }

  /// Splits [tracks] sequentially while reporting progress and honoring cancellation.
  Future<CueSplitSummary> splitTracks({
    required List<CueSplitTrackItem> tracks,
    required CueSplitOptions options,
    CueSplitCancellationToken? cancellationToken,
    CueSplitProgressCallback? onProgress,
    Future<void> Function(String outputDirectory)? onDirectoryUpdated,
  }) async {
    final effectiveOutputDir = resolveEffectiveOutputDirectory(options);
    if (tracks.isEmpty) {
      return CueSplitSummary(
        successCount: 0,
        failureCount: 0,
        cancelled: false,
        outputPaths: const <String>[],
        errors: const <String>[],
        effectiveOutputDirectory: effectiveOutputDir,
      );
    }

    final coverCache = <String, TrackMetadataPicture?>{};
    final outputPaths = <String>[];
    final errors = <String>[];
    var successCount = 0;
    var failureCount = 0;
    var cancelled = false;

    final draft = options.draft;
    final supportsBitRate = draft.outputFormat.supportsBitRateControls;
    final hasAacEncoder =
        supportsBitRate &&
        !draft.useSystemEncoder &&
        !(Platform.isIOS || Platform.isMacOS);

    for (var i = 0; i < tracks.length; i++) {
      if (cancellationToken?.isCancelled ?? false) {
        cancelled = true;
        break;
      }

      final item = tracks[i];
      onProgress?.call(
        CueSplitProgress(
          completedTracks: i,
          totalTracks: tracks.length,
          currentTrackTitle: item.title,
          currentTrackProgress: 0.0,
        ),
      );

      if (item.endMs != null && item.endMs! <= item.startMs) {
        failureCount++;
        errors.add(
          '${item.title}: invalid track interval (${item.startMs}ms..${item.endMs}ms)',
        );
        continue;
      }

      TrackMetadataPicture? coverPicture;
      if (options.copyCoverArt) {
        if (!coverCache.containsKey(item.sourceAudioPath)) {
          coverCache[item.sourceAudioPath] = await _resolveCoverPicture(
            item.sourceAudioPath,
          );
        }
        coverPicture = coverCache[item.sourceAudioPath];
      }

      final baseFileName = buildTrackBaseFileName(item);
      final convertResult = await _converter.convertToOutputDirectory(
        inputPath: item.sourceAudioPath,
        outputDirectory: effectiveOutputDir,
        outputFormat: draft.outputFormat,
        sampleRate: draft.sampleRate,
        channels: draft.channels,
        bitRate: supportsBitRate ? draft.bitRate : null,
        bitRateMode: supportsBitRate ? draft.bitRateMode : null,
        aacEncoder: hasAacEncoder ? draft.aacEncoder : null,
        useSystemEncoder: draft.useSystemEncoder,
        startMs: item.startMs,
        endMs: item.endMs,
        outputFileName: baseFileName,
        onProgress: (progress) {
          onProgress?.call(
            CueSplitProgress(
              completedTracks: i,
              totalTracks: tracks.length,
              currentTrackTitle: item.title,
              currentTrackProgress: progress.currentFileProgress,
              statusMessage: progress.message,
            ),
          );
        },
      );

      final outPath = convertResult.outputPath;
      if (!convertResult.success || outPath == null || outPath.trim().isEmpty) {
        failureCount++;
        final msg =
            convertResult.errorMessage ?? 'Audio conversion failed';
        errors.add('${item.title}: $msg');
        continue;
      }

      await _writeTrackMetadata(
        outputPath: outPath,
        item: item,
        totalTracks: tracks.length,
        coverPicture: coverPicture,
      );

      successCount++;
      outputPaths.add(outPath);
    }

    if (outputPaths.isNotEmpty && onDirectoryUpdated != null) {
      try {
        await onDirectoryUpdated(effectiveOutputDir);
      } catch (e) {
        debugPrint('[CueSplitService] Failed to refresh $effectiveOutputDir: $e');
      }
    }

    return CueSplitSummary(
      successCount: successCount,
      failureCount: failureCount,
      cancelled: cancelled,
      outputPaths: List<String>.unmodifiable(outputPaths),
      errors: List<String>.unmodifiable(errors),
      effectiveOutputDirectory: effectiveOutputDir,
    );
  }

  Future<void> _writeTrackMetadata({
    required String outputPath,
    required CueSplitTrackItem item,
    required int totalTracks,
    TrackMetadataPicture? coverPicture,
  }) async {
    try {
      if (!_audioCoreController.isInitialized) {
        await _audioCoreController.initialize();
      }
      final update = TrackMetadataUpdate(
        title: item.title,
        artist: item.artist,
        album: item.album,
        albumArtist: item.albumArtist ?? '',
        trackNumber: item.trackNumber,
        trackTotal: totalTracks,
        discNumber: item.discNumber,
        year: item.year,
        genres: item.genres,
        pictures: coverPicture == null
            ? const <TrackMetadataPicture>[]
            : <TrackMetadataPicture>[coverPicture],
      );

      await ScopedFileAccess.withWriteAccess(<String>[outputPath], () async {
        final results = await _audioCoreController.updateMetadataBatch([
          TrackMetadataWriteRequest(
            path: outputPath,
            metadata: update,
          ),
        ]);
        if (results.isEmpty || !results.first) {
          debugPrint(
            '[CueSplitService] Metadata write returned false for $outputPath',
          );
        }
      });
    } catch (e) {
      debugPrint(
        '[CueSplitService] Failed to write metadata for $outputPath: $e',
      );
    }
  }

  Future<TrackMetadataPicture?> _resolveCoverPicture(
    String sourceAudioPath,
  ) async {
    // 1. Prefer embedded cover art from the source audio file.
    if (taglib.TagLibFile.isSupported) {
      try {
        final embedded = await ScopedFileAccess.withReadAccess<TrackMetadataPicture?>(
          sourceAudioPath,
          (readablePath) async {
            final tagFile = await taglib.TagLibFile.openAsync(readablePath);
            if (tagFile == null) return null;
            try {
              final pictures = tagFile.pictures;
              if (pictures.isEmpty) return null;
              final chosen = pictures.firstWhere(
                (pic) => pic.pictureType.toLowerCase().contains('front'),
                orElse: () => pictures.first,
              );
              if (chosen.bytes.isEmpty) return null;
              return TrackMetadataPicture(
                bytes: chosen.bytes,
                mimeType: chosen.mimeType.trim().isNotEmpty
                    ? chosen.mimeType
                    : 'image/jpeg',
                pictureType: 'Front Cover',
              );
            } finally {
              tagFile.close();
            }
          },
        );
        if (embedded != null) return embedded;
      } catch (e) {
        debugPrint(
          '[CueSplitService] Failed to probe embedded cover from $sourceAudioPath: $e',
        );
      }
    }

    // 2. Fallback to sibling cover image in the same folder.
    try {
      final dir = p.dirname(sourceAudioPath);
      final candidates = <String>[];
      await for (final entry in ScopedFileAccess.streamEntries(
        dir,
        recursive: false,
        extensions: _coverExtensions.toList(growable: false),
      )) {
        candidates.add(entry.path);
      }
      if (candidates.isEmpty) return null;

      String? selected;
      for (final stem in _preferredCoverStems) {
        for (final candidate in candidates) {
          if (p.basenameWithoutExtension(candidate).toLowerCase() == stem) {
            selected = candidate;
            break;
          }
        }
        if (selected != null) break;
      }
      selected ??= candidates.first;

      final bytes = await ScopedFileAccess.readBytes(selected);
      if (bytes.isEmpty) return null;
      final ext = p.extension(selected).toLowerCase().replaceFirst('.', '');
      final mimeType = switch (ext) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'image/jpeg',
      };
      return TrackMetadataPicture(
        bytes: bytes,
        mimeType: mimeType,
        pictureType: 'Front Cover',
      );
    } catch (e) {
      debugPrint(
        '[CueSplitService] Failed to probe folder cover for $sourceAudioPath: $e',
      );
      return null;
    }
  }
}
