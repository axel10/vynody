import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter_taglib/flutter_taglib.dart' as taglib;
import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';

import 'package:vynody/player/library/music_file_utils.dart';
import 'cue_models.dart';

/// Audio stream summary probed for a matched physical file.
@immutable
class CueProbedAudioInfo {
  const CueProbedAudioInfo({
    this.durationMillis,
    this.format,
    this.sampleRate,
    this.bitDepth,
    this.channels,
  });

  final int? durationMillis;
  final String? format;
  final int? sampleRate;
  final int? bitDepth;
  final int? channels;
}

/// Combined result of resolving all `FILE` references in a [CueSheet].
@immutable
class CueMatchedSheet {
  const CueMatchedSheet({
    required this.sheet,
    required this.matchesByFileName,
  });

  final CueSheet sheet;
  final Map<String, CueAudioMatch> matchesByFileName;
}

/// Resolves CUE `FILE` references against sibling audio files via [ScopedFileAccess].
class CueAudioMatcher {
  const CueAudioMatcher._();

  static const List<String> _fallbackExtensionPriority = <String>[
    'flac',
    'wav',
    'ape',
    'alac',
    'aiff',
    'aif',
    'm4a',
    'mp3',
    'ogg',
    'opus',
    'caf',
    'dff',
    'dsf',
  ];

  /// Resolves audio files in the same directory as [cuePath] and fills in
  /// missing end timestamps for each `FILE` section's final track.
  static Future<CueMatchedSheet> match({
    required String cuePath,
    required CueSheet sheet,
    List<String>? siblingPathsOverride,
    Future<CueProbedAudioInfo?> Function(String audioPath)? probeAudioOverride,
  }) async {
    final directoryPath = p.dirname(cuePath);
    final siblingPaths = siblingPathsOverride ?? await _listSiblingFiles(directoryPath);
    final matchesByFileName = <String, CueAudioMatch>{};

    final updatedSections = <CueFileSection>[];
    for (final section in sheet.files) {
      var match = matchesByFileName[section.fileName];
      if (match == null) {
        match = await _resolveSectionFile(
          declaredFileName: section.fileName,
          siblingPaths: siblingPaths,
          probeAudio: probeAudioOverride ?? _defaultProbeAudioInfo,
        );
        matchesByFileName[section.fileName] = match;
      }

      updatedSections.add(
        _applyEndDurationToLastTrack(section, match.durationMillis),
      );
    }

    return CueMatchedSheet(
      sheet: sheet.copyWith(files: List<CueFileSection>.unmodifiable(updatedSections)),
      matchesByFileName: Map<String, CueAudioMatch>.unmodifiable(matchesByFileName),
    );
  }

  /// Probes metadata for a user-picked audio file and applies its duration to [section].
  static Future<CueAudioMatch> buildManualMatch({
    required String declaredFileName,
    required String audioPath,
    Future<CueProbedAudioInfo?> Function(String audioPath)? probeAudioOverride,
  }) async {
    final info = await (probeAudioOverride ?? _defaultProbeAudioInfo)(audioPath);
    return CueAudioMatch(
      declaredFileName: declaredFileName,
      resolvedAudioPath: audioPath,
      isFallbackExtensionMatch: false,
      durationMillis: info?.durationMillis,
      format: info?.format ?? _extensionLabel(audioPath),
      sampleRate: info?.sampleRate,
      bitDepth: info?.bitDepth,
      channels: info?.channels,
    );
  }

  /// Applies [matchesByFileName] durations to the final track of each [CueFileSection].
  static CueSheet applyMatchesToSheet(
    CueSheet sheet,
    Map<String, CueAudioMatch> matchesByFileName,
  ) {
    final updatedSections = <CueFileSection>[
      for (final section in sheet.files)
        _applyEndDurationToLastTrack(
          section,
          matchesByFileName[section.fileName]?.durationMillis,
        ),
    ];
    return sheet.copyWith(files: List<CueFileSection>.unmodifiable(updatedSections));
  }

  static CueFileSection _applyEndDurationToLastTrack(
    CueFileSection section,
    int? totalDurationMillis,
  ) {
    if (section.tracks.isEmpty ||
        totalDurationMillis == null ||
        totalDurationMillis <= 0) {
      return section;
    }

    final tracks = List<CueTrack>.from(section.tracks);
    final last = tracks.last;
    if (last.endMillis == null && totalDurationMillis > last.index01Millis) {
      tracks[tracks.length - 1] = last.copyWith(endMillis: totalDurationMillis);
    }
    return section.copyWith(tracks: List<CueTrack>.unmodifiable(tracks));
  }

  static Future<List<String>> _listSiblingFiles(String directoryPath) async {
    final paths = <String>[];
    try {
      await for (final entry in ScopedFileAccess.streamEntries(
        directoryPath,
        recursive: false,
        extensions: MusicFileUtils.supportedExtensionsWithoutDot,
      )) {
        if (!MusicFileUtils.isAppleDoubleFilePath(entry.path)) {
          paths.add(entry.path);
        }
      }
    } catch (e) {
      debugPrint('[CueAudioMatcher] Failed to list directory $directoryPath: $e');
    }
    return paths;
  }

  static Future<CueAudioMatch> _resolveSectionFile({
    required String declaredFileName,
    required List<String> siblingPaths,
    required Future<CueProbedAudioInfo?> Function(String audioPath) probeAudio,
  }) async {
    final declaredBase = p.basename(declaredFileName.replaceAll('\\', '/'));
    final declaredBaseLower = declaredBase.toLowerCase();
    final declaredStemLower = p.basenameWithoutExtension(declaredBase).toLowerCase();

    String? exactMatch;
    final stemMatches = SplayTreeMap<int, String>();

    for (final candidate in siblingPaths) {
      final candidateBase = p.basename(candidate).toLowerCase();
      if (candidateBase == declaredBaseLower) {
        exactMatch = candidate;
        break;
      }

      if (!MusicFileUtils.isMusicFilePath(candidate)) {
        continue;
      }
      final candidateStem = p.basenameWithoutExtension(candidate).toLowerCase();
      if (candidateStem == declaredStemLower) {
        final ext = p.extension(candidate).toLowerCase().replaceFirst('.', '');
        final priority = _fallbackExtensionPriority.indexOf(ext);
        final key = priority >= 0 ? priority : _fallbackExtensionPriority.length + stemMatches.length;
        stemMatches.putIfAbsent(key, () => candidate);
      }
    }

    final resolved = exactMatch ?? (stemMatches.isNotEmpty ? stemMatches.values.first : null);
    if (resolved == null) {
      return CueAudioMatch(declaredFileName: declaredFileName);
    }

    final info = await probeAudio(resolved);
    return CueAudioMatch(
      declaredFileName: declaredFileName,
      resolvedAudioPath: resolved,
      isFallbackExtensionMatch: exactMatch == null,
      durationMillis: info?.durationMillis,
      format: info?.format ?? _extensionLabel(resolved),
      sampleRate: info?.sampleRate,
      bitDepth: info?.bitDepth,
      channels: info?.channels,
    );
  }

  static Future<CueProbedAudioInfo?> _defaultProbeAudioInfo(
    String audioPath,
  ) async {
    if (!taglib.TagLibFile.isSupported) {
      return CueProbedAudioInfo(format: _extensionLabel(audioPath));
    }

    try {
      return await ScopedFileAccess.withReadAccess<CueProbedAudioInfo?>(
        audioPath,
        (readablePath) async {
          final tagFile = await taglib.TagLibFile.openAsync(readablePath);
          if (tagFile == null) {
            return CueProbedAudioInfo(format: _extensionLabel(audioPath));
          }
          try {
            final durationMs = tagFile.duration.inMilliseconds;
            final rawFormat = (tagFile.format ?? '').trim();
            return CueProbedAudioInfo(
              durationMillis: durationMs > 0 ? durationMs : null,
              format: rawFormat.isNotEmpty
                  ? rawFormat.toUpperCase()
                  : _extensionLabel(audioPath),
              sampleRate: tagFile.sampleRate > 0 ? tagFile.sampleRate : null,
              bitDepth: tagFile.bitDepth,
              channels: tagFile.channels > 0 ? tagFile.channels : null,
            );
          } finally {
            tagFile.close();
          }
        },
      );
    } catch (e) {
      debugPrint('[CueAudioMatcher] TagLib probe failed for $audioPath: $e');
      return CueProbedAudioInfo(format: _extensionLabel(audioPath));
    }
  }

  static String? _extensionLabel(String path) {
    final ext = p.extension(path).replaceFirst('.', '').trim();
    return ext.isEmpty ? null : ext.toUpperCase();
  }
}
