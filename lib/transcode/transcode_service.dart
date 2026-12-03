import 'dart:async';
import 'dart:io';

import 'package:audio_core/audio_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_taglib/flutter_taglib.dart' as taglib;
import 'package:scoped_file_access/scoped_file_access.dart';

import 'package:vynody/models/music_file.dart';
import 'transcode_models.dart';

class TranscodeExecutionResult {
  const TranscodeExecutionResult({
    required this.plannedOutputPath,
    required this.result,
  });

  final String plannedOutputPath;
  final ConvertResult result;
}

class TranscodeService {
  TranscodeService({
    AudioConverter? converter,
    AudioCoreController? audioCoreController,
  }) : _converter = converter ?? AudioConverter(),
       _audioCoreController = audioCoreController ?? AudioCoreController();

  final AudioConverter _converter;
  final AudioCoreController _audioCoreController;

  Future<ConverterCapabilities> getCapabilities() {
    return _converter.getCapabilities();
  }

  Future<String?> pickOutputDirectory() {
    return _converter.pickOutputDirectory();
  }

  String buildPreviewOutputPath({
    required String inputPath,
    required AudioFormat outputFormat,
    String? outputDirectory,
  }) {
    return _converter.buildOutputPath(
      inputPath: inputPath,
      outputDirectory: outputDirectory ?? File(inputPath).parent.path,
      outputFormat: outputFormat,
    );
  }

  Future<TranscodeExecutionResult> convertToOutputDirectory({
    required String inputPath,
    required TranscodeDraft draft,
    String? metadataSourcePath,
    bool copyMetadata = true,
    AudioConverterProgressCallback? onProgress,
  }) async {
    final outputDirectory =
        draft.outputDirectory ?? File(inputPath).parent.path;
    final plannedOutputPath = _converter.buildOutputPath(
      inputPath: inputPath,
      outputDirectory: outputDirectory,
      outputFormat: draft.outputFormat,
    );

    final supportsBitRate = draft.outputFormat.supportsBitRateControls;
    final hasAacEncoder =
        supportsBitRate &&
        !draft.useSystemEncoder &&
        !(Platform.isIOS || Platform.isMacOS);

    final conversionResult = await _converter.convertToOutputDirectory(
      inputPath: inputPath,
      outputDirectory: outputDirectory,
      outputFormat: draft.outputFormat,
      sampleRate: draft.sampleRate,
      channels: draft.channels,
      bitRate: supportsBitRate ? draft.bitRate : null,
      bitRateMode: supportsBitRate ? draft.bitRateMode : null,
      useSystemEncoder: draft.useSystemEncoder,
      aacEncoder: hasAacEncoder ? draft.aacEncoder : null,
      onProgress: onProgress,
    );

    if (conversionResult.success && copyMetadata) {
      await _copyMetadataFromSourceToOutput(
        sourcePath: _normalizeOptional(metadataSourcePath) ?? inputPath,
        outputPath: conversionResult.outputPath ?? plannedOutputPath,
      );
      await _logTranscodedFileMetadata(
        conversionResult.outputPath ?? plannedOutputPath,
      );
    }

    return TranscodeExecutionResult(
      plannedOutputPath: plannedOutputPath,
      result: conversionResult,
    );
  }

  Future<List<TranscodeExecutionResult>> convertMultipleToOutputDirectory({
    required List<String> inputPaths,
    required TranscodeDraft draft,
    List<String>? metadataSourcePaths,
    AudioConverterProgressCallback? onProgress,
  }) async {
    final outputDirectory =
        draft.outputDirectory ??
        (inputPaths.isNotEmpty ? File(inputPaths.first).parent.path : '');

    final supportsBitRate = draft.outputFormat.supportsBitRateControls;
    final hasAacEncoder =
        supportsBitRate &&
        !draft.useSystemEncoder &&
        !(Platform.isIOS || Platform.isMacOS);

    final rawResults = await _converter.convertFilesToOutputDirectory(
      inputPaths: inputPaths,
      outputDirectory: outputDirectory,
      outputFormat: draft.outputFormat,
      sampleRate: draft.sampleRate,
      channels: draft.channels,
      bitRate: supportsBitRate ? draft.bitRate : null,
      bitRateMode: supportsBitRate ? draft.bitRateMode : null,
      useSystemEncoder: draft.useSystemEncoder,
      aacEncoder: hasAacEncoder ? draft.aacEncoder : null,
      metadataSourcePaths: metadataSourcePaths,
      onProgress: onProgress,
      copyMetadata: true,
      audioCoreController: _audioCoreController,
    );

    final results = <TranscodeExecutionResult>[];
    for (var index = 0; index < rawResults.length; index++) {
      final rawResult = rawResults[index];
      final inputPath = inputPaths[index];

      final plannedOutputPath = _converter.buildOutputPath(
        inputPath: inputPath,
        outputDirectory: outputDirectory,
        outputFormat: draft.outputFormat,
      );

      results.add(
        TranscodeExecutionResult(
          plannedOutputPath: plannedOutputPath,
          result: rawResult,
        ),
      );

      if (rawResult.success) {
        unawaited(
          _logTranscodedFileMetadata(rawResult.outputPath ?? plannedOutputPath),
        );
      }
    }

    return results;
  }

  Future<void> _logTranscodedFileMetadata(String outputPath) async {
    final normalizedPath = outputPath.trim();
    if (normalizedPath.isEmpty) {
      return;
    }

    try {
      await ScopedFileAccess.withReadAccess(normalizedPath, (
        readablePath,
      ) async {
        if (!await ScopedFileAccess.exists(normalizedPath)) {
          debugPrint(
            '[Transcode] Metadata probe skipped because output file is missing: '
            '$normalizedPath',
          );
          return;
        }

        if (taglib.TagLibFile.isSupported) {
          final tagFile = taglib.TagLibFile.open(readablePath);
          if (tagFile != null) {
            try {
              debugPrint(
                '[Transcode] Output metadata path=$normalizedPath '
                'title="${tagFile.title}" '
                'artist="${tagFile.artist}" '
                'album="${tagFile.album}" '
                'durationMs=${tagFile.duration.inMilliseconds} '
                'trackNumber=${tagFile.track} '
                'hasArtwork=${tagFile.hasCover}',
              );
            } finally {
              tagFile.close();
            }
          } else {
            debugPrint(
              '[Transcode] Failed to open file via TagLib for metadata probe: '
              '$normalizedPath',
            );
          }
        } else {
          debugPrint(
            '[Transcode] TagLib is not supported, skipping metadata probe.',
          );
        }
      });
    } catch (error) {
      debugPrint(
        '[Transcode] Failed to read output metadata for $normalizedPath: '
        '$error',
      );
    }
  }

  Future<void> _copyMetadataFromSourceToOutput({
    required String sourcePath,
    required String outputPath,
  }) async {
    if (sourcePath.trim().isEmpty || outputPath.trim().isEmpty) {
      return;
    }

    try {
      await ScopedFileAccess.withWriteAccess(<String>[outputPath], () async {
        await ScopedFileAccess.withReadAccess(sourcePath, (
          readableSource,
        ) async {
          if (!await ScopedFileAccess.exists(outputPath)) {
            debugPrint(
              '[Transcode] Skipping metadata copy because output file is missing: '
              '$outputPath',
            );
            return;
          }

          if (!_audioCoreController.isInitialized) {
            await _audioCoreController.initialize();
          }

          final targetUri = Platform.isAndroid
              ? await ScopedFileAccess.resolveReadableUri(outputPath)
              : outputPath;
          final copied = await _audioCoreController.copyMetadataPairs(
            [AudioTrack(id: sourcePath, uri: readableSource)],
            [AudioTrack(id: outputPath, uri: targetUri)],
          );
          if (copied.isEmpty || !copied.first) {
            debugPrint(
              '[Transcode] Metadata copy failed: $sourcePath -> $outputPath',
            );
          }
        });
      });
    } catch (e) {
      debugPrint(
        '[Transcode] Failed to copy metadata from $sourcePath to '
        '$outputPath: $e',
      );
    }
  }

  String? _normalizeOptional(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    return normalized;
  }

  static String resolveMetadataSourcePath(MusicFile song) {
    if (Platform.isAndroid || Platform.isIOS) {
      final mediaUri = song.mediaUri?.trim();
      if (mediaUri != null && mediaUri.isNotEmpty) {
        return mediaUri;
      }
    }
    return song.path;
  }
}
