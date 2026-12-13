import 'dart:convert';
import 'dart:typed_data';

import 'package:charset/charset.dart';

import 'cue_models.dart';

/// Decoded text and the encoding that produced it.
class CueDecodedText {
  const CueDecodedText({
    required this.text,
    required this.encoding,
  });

  final String text;
  final CueEncodingOption encoding;
}

/// Pure Dart parser for `.cue` sheet files.
class CueParser {
  const CueParser._();

  static const int _cdFramesPerSecond = 75;

  /// Decodes raw `.cue` bytes using [encoding] (auto-detecting by default).
  static CueDecodedText decodeBytes(
    Uint8List bytes, {
    CueEncodingOption encoding = CueEncodingOption.auto,
  }) {
    if (bytes.isEmpty) {
      return const CueDecodedText(
        text: '',
        encoding: CueEncodingOption.utf8,
      );
    }

    if (encoding != CueEncodingOption.auto) {
      return CueDecodedText(
        text: _decodeWithExplicitEncoding(bytes, encoding),
        encoding: encoding,
      );
    }

    // 1. Check explicit BOM headers first.
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      return CueDecodedText(
        text: utf8.decode(bytes.sublist(3), allowMalformed: true),
        encoding: CueEncodingOption.utf8,
      );
    }
    if (hasUtf16LeBom(bytes)) {
      return CueDecodedText(
        text: const Utf16Decoder().decodeUtf16Le(bytes, 0, null, true),
        encoding: CueEncodingOption.utf16Le,
      );
    }
    if (hasUtf16BeBom(bytes)) {
      return CueDecodedText(
        text: const Utf16Decoder().decodeUtf16Be(bytes, 0, null, true),
        encoding: CueEncodingOption.utf16Be,
      );
    }

    // 2. Try strict UTF-8.
    try {
      final decoded = utf8.decode(bytes, allowMalformed: false);
      return CueDecodedText(text: decoded, encoding: CueEncodingOption.utf8);
    } catch (_) {
      // Fall through to legacy encodings.
    }

    // 3. Heuristic detection across common CJK / legacy encodings.
    final candidates = <CueEncodingOption>[
      CueEncodingOption.gbk,
      CueEncodingOption.shiftJis,
      CueEncodingOption.eucJp,
      CueEncodingOption.eucKr,
      CueEncodingOption.windows1252,
    ];

    CueDecodedText? bestCandidate;
    var bestScore = -1 << 30;
    for (final candidate in candidates) {
      final decoded = _tryDecodeStrict(bytes, candidate);
      if (decoded == null) continue;
      final score = _scoreDecodedCandidate(bytes, decoded, candidate);
      if (score > bestScore) {
        bestScore = score;
        bestCandidate = CueDecodedText(text: decoded, encoding: candidate);
      }
    }
    if (bestCandidate != null) {
      return bestCandidate;
    }

    return CueDecodedText(
      text: latin1.decode(bytes, allowInvalid: true),
      encoding: CueEncodingOption.latin1,
    );
  }

  static int _scoreDecodedCandidate(
    Uint8List bytes,
    String decoded,
    CueEncodingOption option,
  ) {
    var score = 0;

    if (option == CueEncodingOption.gbk) {
      for (var i = 0; i < bytes.length; i++) {
        final b1 = bytes[i];
        if (b1 < 0x80) continue;
        if (i + 1 >= bytes.length) {
          score -= 5;
          break;
        }
        final b2 = bytes[++i];
        if (b1 >= 0xB0 && b1 <= 0xF7 && b2 >= 0xA1 && b2 <= 0xFE) {
          // Standard GB2312 Hanzi/punctuation zone.
          score += 3;
        } else if (b1 >= 0xA1 && b1 <= 0xA9 && b2 >= 0xA1 && b2 <= 0xFE) {
          // GB2312 symbols/kana/cyrillic zone.
          score += 1;
        } else {
          // Extended GBK bytes often collide with Shift-JIS text.
          score -= 3;
        }
      }
      return score;
    }

    for (final rune in decoded.runes) {
      if (rune < 0x80) continue;
      if (option == CueEncodingOption.shiftJis ||
          option == CueEncodingOption.eucJp) {
        if ((rune >= 0x3040 && rune <= 0x30FF) ||
            (rune >= 0x31F0 && rune <= 0x31FF)) {
          score += 4;
        } else if (rune >= 0x4E00 && rune <= 0x9FFF) {
          score += 2;
        } else if (rune >= 0xFF61 && rune <= 0xFF9F) {
          // Half-width katakana often appears when GBK bytes are misread as Shift-JIS.
          score -= 2;
        } else if (rune >= 0x3000 && rune <= 0x303F) {
          score += 2;
        } else {
          score -= 1;
        }
      } else if (option == CueEncodingOption.eucKr) {
        if (rune >= 0xAC00 && rune <= 0xD7AF) {
          score += 4;
        } else if (rune >= 0x4E00 && rune <= 0x9FFF) {
          score += 1;
        } else {
          score -= 2;
        }
      } else if (option == CueEncodingOption.windows1252) {
        // Common Latin-1 / Windows-1252 accented letters and typographic punctuation.
        if ((rune >= 0x00C0 && rune <= 0x00FF) ||
            rune == 0x2018 ||
            rune == 0x2019 ||
            rune == 0x201C ||
            rune == 0x201D ||
            rune == 0x2013 ||
            rune == 0x2014) {
          score += 1;
        } else {
          score -= 3;
        }
      }
    }
    return score;
  }

  static String? _tryDecodeStrict(Uint8List bytes, CueEncodingOption option) {
    try {
      final decoded = switch (option) {
        CueEncodingOption.gbk => const GbkDecoder(allowMalformed: false).convert(bytes),
        CueEncodingOption.shiftJis =>
          const ShiftJISDecoder(allowMalformed: false).convert(bytes),
        CueEncodingOption.eucJp =>
          const EucJPDecoder(true).convert(bytes),
        CueEncodingOption.eucKr => const EucKRDecoder(false).convert(bytes),
        CueEncodingOption.windows1252 => windows1252.decode(bytes),
        _ => null,
      };
      if (decoded == null) return null;
      if (decoded.contains('\uFFFD') ||
          decoded.contains(String.fromCharCode(replacementCharacterUnicode))) {
        return null;
      }
      return decoded;
    } catch (_) {
      return null;
    }
  }

  static String _decodeWithExplicitEncoding(
    Uint8List bytes,
    CueEncodingOption option,
  ) {
    switch (option) {
      case CueEncodingOption.auto:
      case CueEncodingOption.utf8:
        final stripped =
            (bytes.length >= 3 &&
                    bytes[0] == 0xEF &&
                    bytes[1] == 0xBB &&
                    bytes[2] == 0xBF)
                ? bytes.sublist(3)
                : bytes;
        return utf8.decode(stripped, allowMalformed: true);
      case CueEncodingOption.gbk:
        try {
          return const GbkDecoder(allowMalformed: true).convert(bytes);
        } catch (_) {
          return latin1.decode(bytes, allowInvalid: true);
        }
      case CueEncodingOption.shiftJis:
        try {
          return const ShiftJISDecoder(allowMalformed: true).convert(bytes);
        } catch (_) {
          return latin1.decode(bytes, allowInvalid: true);
        }
      case CueEncodingOption.eucJp:
        try {
          return const EucJPDecoder(false).convert(bytes);
        } catch (_) {
          return latin1.decode(bytes, allowInvalid: true);
        }
      case CueEncodingOption.eucKr:
        try {
          return const EucKRDecoder(true).convert(bytes);
        } catch (_) {
          return latin1.decode(bytes, allowInvalid: true);
        }
      case CueEncodingOption.utf16Le:
        return const Utf16Decoder().decodeUtf16Le(bytes, 0, null, true);
      case CueEncodingOption.utf16Be:
        return const Utf16Decoder().decodeUtf16Be(bytes, 0, null, true);
      case CueEncodingOption.windows1252:
        try {
          return windows1252.decode(bytes);
        } catch (_) {
          return latin1.decode(bytes, allowInvalid: true);
        }
      case CueEncodingOption.latin1:
        return latin1.decode(bytes, allowInvalid: true);
    }
  }

  /// Decodes [bytes] and parses the resulting CUE sheet.
  static CueSheet parseBytes(
    Uint8List bytes, {
    String? cuePath,
    CueEncodingOption encoding = CueEncodingOption.auto,
  }) {
    final decoded = decodeBytes(bytes, encoding: encoding);
    return parse(
      decoded.text,
      cuePath: cuePath,
      detectedEncoding: decoded.encoding,
    );
  }

  /// Parses CUE sheet [content] text into a structured [CueSheet].
  static CueSheet parse(
    String content, {
    String? cuePath,
    CueEncodingOption detectedEncoding = CueEncodingOption.utf8,
  }) {
    final normalizedContent = content.startsWith('\uFEFF')
        ? content.substring(1)
        : content;
    final lines = const LineSplitter().convert(normalizedContent);

    String? albumTitle;
    String? albumPerformer;
    String? albumGenre;
    String? albumDate;
    int? albumYear;
    int? albumDiscNumber;
    String? albumComment;
    final albumRem = <String, String>{};
    final warnings = <String>[];

    final sections = <_MutableFileSection>[];
    _MutableFileSection? currentFile;
    _MutableTrack? currentTrack;

    void finalizeCurrentTrack() {
      final track = currentTrack;
      if (track == null) return;
      currentTrack = null;

      if (!track.isAudio) {
        return;
      }
      if (track.index01Millis == null && track.index00Millis == null) {
        warnings.add('Track ${track.trackNumber} has no INDEX 01 timestamp');
        return;
      }

      final file = currentFile;
      if (file == null) {
        warnings.add('Track ${track.trackNumber} appeared before any FILE directive');
        return;
      }

      final effectiveIndex01 = track.index01Millis ?? track.index00Millis!;
      final trackTitle = (track.title?.trim().isNotEmpty ?? false)
          ? track.title!.trim()
          : 'Track ${track.trackNumber.toString().padLeft(2, '0')}';

      file.tracks.add(
        CueTrack(
          trackNumber: track.trackNumber,
          title: trackTitle,
          performer: _nonEmptyOrNull(track.performer) ?? _nonEmptyOrNull(albumPerformer),
          fileName: file.fileName,
          index00Millis: track.index00Millis,
          index01Millis: effectiveIndex01,
          isrc: track.isrc,
          remFields: Map<String, String>.unmodifiable(track.remFields),
        ),
      );
    }

    for (var lineIndex = 0; lineIndex < lines.length; lineIndex++) {
      final rawLine = lines[lineIndex].trim();
      if (rawLine.isEmpty) continue;

      final firstTokenEnd = _findTokenEnd(rawLine);
      final keyword = rawLine.substring(0, firstTokenEnd).toUpperCase();
      final rest = rawLine.substring(firstTokenEnd).trim();

      switch (keyword) {
        case 'REM':
          _handleRem(
            rest,
            currentTrack: currentTrack,
            albumRem: albumRem,
            onGenre: (v) => albumGenre ??= v,
            onDate: (v) {
              albumDate ??= v;
              albumYear ??= _extractYear(v);
            },
            onDiscNumber: (v) => albumDiscNumber ??= int.tryParse(v),
            onComment: (v) => albumComment ??= v,
          );
          break;
        case 'FILE':
          finalizeCurrentTrack();
          final parsedFile = _parseFileDirective(rest);
          if (parsedFile == null) {
            warnings.add('Invalid FILE directive at line ${lineIndex + 1}');
          } else {
            currentFile = _MutableFileSection(
              fileName: parsedFile.$1,
              fileType: parsedFile.$2,
            );
            sections.add(currentFile);
          }
          break;
        case 'TRACK':
          finalizeCurrentTrack();
          final parsedTrack = _parseTrackDirective(rest);
          if (parsedTrack == null) {
            warnings.add('Invalid TRACK directive at line ${lineIndex + 1}');
          } else {
            currentTrack = _MutableTrack(
              trackNumber: parsedTrack.$1,
              isAudio: parsedTrack.$2,
            );
          }
          break;
        case 'TITLE':
          final value = _unquote(rest);
          if (currentTrack != null) {
            currentTrack!.title = value;
          } else {
            albumTitle ??= value;
          }
          break;
        case 'PERFORMER':
          final value = _unquote(rest);
          if (currentTrack != null) {
            currentTrack!.performer = value;
          } else {
            albumPerformer ??= value;
          }
          break;
        case 'SONGWRITER':
          final value = _unquote(rest);
          if (currentTrack != null) {
            currentTrack!.performer ??= value;
          } else {
            albumPerformer ??= value;
          }
          break;
        case 'ISRC':
          if (currentTrack != null) {
            currentTrack!.isrc = _unquote(rest);
          }
          break;
        case 'INDEX':
          if (currentTrack == null) break;
          final parsedIndex = _parseIndexDirective(rest);
          if (parsedIndex == null) {
            warnings.add('Invalid INDEX directive at line ${lineIndex + 1}');
          } else {
            final (indexNumber, millis) = parsedIndex;
            if (indexNumber == 0) {
              currentTrack!.index00Millis ??= millis;
            } else if (indexNumber == 1) {
              currentTrack!.index01Millis = millis;
            }
          }
          break;
        default:
          break;
      }
    }

    finalizeCurrentTrack();

    final finalSections = <CueFileSection>[];
    for (final section in sections) {
      if (section.tracks.isEmpty) continue;
      final updatedTracks = <CueTrack>[];
      for (var i = 0; i < section.tracks.length; i++) {
        final current = section.tracks[i];
        int? endMillis;
        if (i + 1 < section.tracks.length) {
          final next = section.tracks[i + 1];
          // Prefer next track's INDEX 00 pregap if it lies at or after current INDEX 01.
          if (next.index00Millis != null &&
              next.index00Millis! >= current.index01Millis) {
            endMillis = next.index00Millis!;
          } else if (next.index01Millis >= current.index01Millis) {
            endMillis = next.index01Millis;
          }
        }
        updatedTracks.add(current.copyWith(endMillis: endMillis));
      }
      finalSections.add(
        CueFileSection(
          fileName: section.fileName,
          fileType: section.fileType,
          tracks: List<CueTrack>.unmodifiable(updatedTracks),
        ),
      );
    }

    return CueSheet(
      cuePath: cuePath,
      title: _nonEmptyOrNull(albumTitle),
      performer: _nonEmptyOrNull(albumPerformer),
      genre: _nonEmptyOrNull(albumGenre),
      date: _nonEmptyOrNull(albumDate),
      year: albumYear,
      discNumber: albumDiscNumber,
      comment: _nonEmptyOrNull(albumComment),
      remFields: Map<String, String>.unmodifiable(albumRem),
      files: List<CueFileSection>.unmodifiable(finalSections),
      detectedEncoding: detectedEncoding,
      warnings: List<String>.unmodifiable(warnings),
    );
  }

  /// Parses `MM:SS:FF` (75 CD frames per second) into milliseconds.
  static int? parseTimestampMillis(String raw) {
    final match = RegExp(r'^(\d+):(\d{1,2}):(\d{1,2})$').firstMatch(raw.trim());
    if (match == null) return null;
    final minutes = int.tryParse(match.group(1)!);
    final seconds = int.tryParse(match.group(2)!);
    final frames = int.tryParse(match.group(3)!);
    if (minutes == null || seconds == null || frames == null) return null;
    if (seconds >= 60 || frames >= _cdFramesPerSecond) return null;

    final baseMillis = (minutes * 60 + seconds) * 1000;
    final frameMillis = ((frames * 1000) / _cdFramesPerSecond).round();
    return baseMillis + frameMillis;
  }

  /// Formats milliseconds into `MM:SS`.
  static String formatTimestamp(int millis) {
    if (millis < 0) millis = 0;
    final totalSeconds = millis ~/ 1000;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Replaces characters illegal in cross-platform file/folder names.
  static String sanitizeFileName(String raw, {String fallback = 'track'}) {
    var sanitized = raw
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    while (sanitized.endsWith('.') || sanitized.endsWith(' ')) {
      sanitized = sanitized.substring(0, sanitized.length - 1).trim();
    }
    return sanitized.isEmpty ? fallback : sanitized;
  }

  static void _handleRem(
    String rest, {
    required _MutableTrack? currentTrack,
    required Map<String, String> albumRem,
    required void Function(String) onGenre,
    required void Function(String) onDate,
    required void Function(String) onDiscNumber,
    required void Function(String) onComment,
  }) {
    if (rest.isEmpty) return;
    final tokenEnd = _findTokenEnd(rest);
    final key = rest.substring(0, tokenEnd).toUpperCase();
    final value = _unquote(rest.substring(tokenEnd).trim());
    if (value.isEmpty) return;

    if (currentTrack != null) {
      currentTrack.remFields[key] = value;
      return;
    }

    albumRem[key] = value;
    switch (key) {
      case 'GENRE':
        onGenre(value);
        break;
      case 'DATE':
      case 'YEAR':
        onDate(value);
        break;
      case 'DISCNUMBER':
        onDiscNumber(value);
        break;
      case 'COMMENT':
        onComment(value);
        break;
      default:
        break;
    }
  }

  static (String, String?)? _parseFileDirective(String rest) {
    if (rest.isEmpty) return null;
    if (rest.startsWith('"')) {
      final closingQuote = rest.indexOf('"', 1);
      if (closingQuote > 1) {
        final fileName = rest.substring(1, closingQuote).trim();
        final fileType = rest.substring(closingQuote + 1).trim();
        if (fileName.isEmpty) return null;
        return (fileName, fileType.isEmpty ? null : fileType);
      }
    }

    final parts = rest.split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return null;
    if (parts.length == 1) {
      return (parts.first, null);
    }
    const knownTypes = {'WAVE', 'MP3', 'AIFF', 'BINARY', 'MOTOROLA'};
    final lastUpper = parts.last.toUpperCase();
    if (knownTypes.contains(lastUpper)) {
      final fileName = parts.sublist(0, parts.length - 1).join(' ').trim();
      return (fileName, lastUpper);
    }
    return (_unquote(rest), null);
  }

  static (int, bool)? _parseTrackDirective(String rest) {
    final parts = rest.split(RegExp(r'\s+'));
    if (parts.isEmpty) return null;
    final trackNumber = int.tryParse(parts[0]);
    if (trackNumber == null || trackNumber <= 0) return null;
    final mode = parts.length > 1 ? parts[1].toUpperCase() : 'AUDIO';
    return (trackNumber, mode == 'AUDIO');
  }

  static (int, int)? _parseIndexDirective(String rest) {
    final parts = rest.split(RegExp(r'\s+'));
    if (parts.length < 2) return null;
    final indexNumber = int.tryParse(parts[0]);
    final millis = parseTimestampMillis(parts[1]);
    if (indexNumber == null || millis == null) return null;
    return (indexNumber, millis);
  }

  static int _findTokenEnd(String line) {
    for (var i = 0; i < line.length; i++) {
      final code = line.codeUnitAt(i);
      if (code == 0x20 || code == 0x09) {
        return i;
      }
    }
    return line.length;
  }

  static String _unquote(String value) {
    final trimmed = value.trim();
    if (trimmed.length >= 2 &&
        ((trimmed.startsWith('"') && trimmed.endsWith('"')) ||
            (trimmed.startsWith("'") && trimmed.endsWith("'")))) {
      return trimmed.substring(1, trimmed.length - 1).trim();
    }
    return trimmed;
  }

  static int? _extractYear(String value) {
    final match = RegExp(r'\b(19\d{2}|20\d{2})\b').firstMatch(value);
    if (match == null) return null;
    return int.tryParse(match.group(1)!);
  }

  static String? _nonEmptyOrNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}

class _MutableFileSection {
  _MutableFileSection({required this.fileName, this.fileType});

  final String fileName;
  final String? fileType;
  final List<CueTrack> tracks = <CueTrack>[];
}

class _MutableTrack {
  _MutableTrack({required this.trackNumber, required this.isAudio});

  final int trackNumber;
  final bool isAudio;
  String? title;
  String? performer;
  int? index00Millis;
  int? index01Millis;
  String? isrc;
  final Map<String, String> remFields = <String, String>{};
}
