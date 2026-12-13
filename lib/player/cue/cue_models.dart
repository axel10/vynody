import 'package:flutter/foundation.dart';

/// Supported text encodings for parsing `.cue` files.
enum CueEncodingOption {
  auto,
  utf8,
  gbk,
  shiftJis,
  eucJp,
  eucKr,
  utf16Le,
  utf16Be,
  windows1252,
  latin1;

  String get displayName => switch (this) {
    CueEncodingOption.auto => 'Auto',
    CueEncodingOption.utf8 => 'UTF-8',
    CueEncodingOption.gbk => 'GBK / GB18030',
    CueEncodingOption.shiftJis => 'Shift-JIS',
    CueEncodingOption.eucJp => 'EUC-JP',
    CueEncodingOption.eucKr => 'EUC-KR',
    CueEncodingOption.utf16Le => 'UTF-16 LE',
    CueEncodingOption.utf16Be => 'UTF-16 BE',
    CueEncodingOption.windows1252 => 'Windows-1252',
    CueEncodingOption.latin1 => 'ISO-8859-1 (Latin-1)',
  };
}

/// A single track entry parsed from a CUE sheet.
@immutable
class CueTrack {
  const CueTrack({
    required this.trackNumber,
    required this.title,
    required this.fileName,
    required this.index01Millis,
    this.performer,
    this.index00Millis,
    this.endMillis,
    this.isrc,
    this.remFields = const <String, String>{},
  });

  final int trackNumber;
  final String title;
  final String? performer;
  final String fileName;
  final int? index00Millis;
  final int index01Millis;
  final int? endMillis;
  final String? isrc;
  final Map<String, String> remFields;

  /// Duration in milliseconds when [endMillis] is known.
  int? get durationMillis {
    final end = endMillis;
    if (end == null) return null;
    return end > index01Millis ? end - index01Millis : 0;
  }

  CueTrack copyWith({
    int? trackNumber,
    String? title,
    String? performer,
    String? fileName,
    int? index00Millis,
    int? index01Millis,
    int? endMillis,
    String? isrc,
    Map<String, String>? remFields,
  }) {
    return CueTrack(
      trackNumber: trackNumber ?? this.trackNumber,
      title: title ?? this.title,
      performer: performer ?? this.performer,
      fileName: fileName ?? this.fileName,
      index00Millis: index00Millis ?? this.index00Millis,
      index01Millis: index01Millis ?? this.index01Millis,
      endMillis: endMillis ?? this.endMillis,
      isrc: isrc ?? this.isrc,
      remFields: remFields ?? this.remFields,
    );
  }
}

/// A `FILE` section within a CUE sheet and its tracks.
@immutable
class CueFileSection {
  const CueFileSection({
    required this.fileName,
    this.fileType,
    required this.tracks,
  });

  final String fileName;
  final String? fileType;
  final List<CueTrack> tracks;

  CueFileSection copyWith({
    String? fileName,
    String? fileType,
    List<CueTrack>? tracks,
  }) {
    return CueFileSection(
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      tracks: tracks ?? this.tracks,
    );
  }
}

/// Parsed CUE sheet metadata and track structure.
@immutable
class CueSheet {
  const CueSheet({
    this.cuePath,
    this.title,
    this.performer,
    this.genre,
    this.date,
    this.year,
    this.discNumber,
    this.comment,
    this.remFields = const <String, String>{},
    required this.files,
    required this.detectedEncoding,
    this.warnings = const <String>[],
  });

  final String? cuePath;
  final String? title;
  final String? performer;
  final String? genre;
  final String? date;
  final int? year;
  final int? discNumber;
  final String? comment;
  final Map<String, String> remFields;
  final List<CueFileSection> files;
  final CueEncodingOption detectedEncoding;
  final List<String> warnings;

  List<CueTrack> get tracks => [
    for (final file in files) ...file.tracks,
  ];

  CueSheet copyWith({
    String? cuePath,
    String? title,
    String? performer,
    String? genre,
    String? date,
    int? year,
    int? discNumber,
    String? comment,
    Map<String, String>? remFields,
    List<CueFileSection>? files,
    CueEncodingOption? detectedEncoding,
    List<String>? warnings,
  }) {
    return CueSheet(
      cuePath: cuePath ?? this.cuePath,
      title: title ?? this.title,
      performer: performer ?? this.performer,
      genre: genre ?? this.genre,
      date: date ?? this.date,
      year: year ?? this.year,
      discNumber: discNumber ?? this.discNumber,
      comment: comment ?? this.comment,
      remFields: remFields ?? this.remFields,
      files: files ?? this.files,
      detectedEncoding: detectedEncoding ?? this.detectedEncoding,
      warnings: warnings ?? this.warnings,
    );
  }
}

/// Result of matching a CUE `FILE` entry to a physical audio file.
@immutable
class CueAudioMatch {
  const CueAudioMatch({
    required this.declaredFileName,
    this.resolvedAudioPath,
    this.isFallbackExtensionMatch = false,
    this.durationMillis,
    this.format,
    this.sampleRate,
    this.bitDepth,
    this.channels,
  });

  final String declaredFileName;
  final String? resolvedAudioPath;
  final bool isFallbackExtensionMatch;
  final int? durationMillis;
  final String? format;
  final int? sampleRate;
  final int? bitDepth;
  final int? channels;

  bool get isMatched =>
      resolvedAudioPath != null && resolvedAudioPath!.trim().isNotEmpty;

  CueAudioMatch copyWith({
    String? declaredFileName,
    String? resolvedAudioPath,
    bool? isFallbackExtensionMatch,
    int? durationMillis,
    String? format,
    int? sampleRate,
    int? bitDepth,
    int? channels,
  }) {
    return CueAudioMatch(
      declaredFileName: declaredFileName ?? this.declaredFileName,
      resolvedAudioPath: resolvedAudioPath ?? this.resolvedAudioPath,
      isFallbackExtensionMatch:
          isFallbackExtensionMatch ?? this.isFallbackExtensionMatch,
      durationMillis: durationMillis ?? this.durationMillis,
      format: format ?? this.format,
      sampleRate: sampleRate ?? this.sampleRate,
      bitDepth: bitDepth ?? this.bitDepth,
      channels: channels ?? this.channels,
    );
  }
}
