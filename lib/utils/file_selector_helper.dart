import 'package:flutter/foundation.dart';
import 'package:scoped_file_access/scoped_file_access.dart';

export 'package:scoped_file_access/scoped_file_access.dart'
    show DirectoryPickResult;

/// File category filter used by [FileSelectorHelper] to choose between the
/// system media picker and the generic file picker.
enum FileType { any, media, image, video, audio, custom }

class FileSelectorHelper {
  FileSelectorHelper._();

  static bool _isMediaLibraryType(FileType fileType) =>
      fileType == FileType.image ||
      fileType == FileType.video ||
      fileType == FileType.media;

  /// Picks and authorizes a directory path across all platforms
  /// (Apple security-scoped bookmarks, Android SAF, Linux Flatpak Portal,
  /// and standard desktop pickers).
  static Future<String?> pickDirectory({bool lockParentWindow = true}) async {
    final result = await pickDirectoryDetailed(
      lockParentWindow: lockParentWindow,
    );
    return result.path;
  }

  /// Same as [pickDirectory] but keeps cancellation and system denial distinct.
  static Future<DirectoryPickResult> pickDirectoryDetailed({
    bool lockParentWindow = true,
  }) {
    return ScopedFileAccess.pickDirectory();
  }

  /// Picks and authorizes a single file path.
  static Future<String?> pickFile({
    String? label,
    List<String>? extensions,
    FileType fileType = FileType.any,
  }) async {
    final List<String>? picked;
    if (_isMediaLibraryType(fileType)) {
      picked = await ScopedFileAccess.pickMedia(
        allowMultiple: false,
        includeImages: fileType == FileType.image || fileType == FileType.media,
        includeVideos: fileType == FileType.video || fileType == FileType.media,
      );
    } else {
      picked = await ScopedFileAccess.pickFiles(
        extensions: extensions,
        allowMultiple: false,
      );
    }
    return (picked == null || picked.isEmpty) ? null : picked.first;
  }

  /// Picks and authorizes multiple file paths.
  static Future<List<String>?> pickFiles({
    String? label,
    List<String>? extensions,
    FileType fileType = FileType.any,
  }) async {
    if (_isMediaLibraryType(fileType)) {
      return ScopedFileAccess.pickMedia(
        allowMultiple: true,
        includeImages: fileType == FileType.image || fileType == FileType.media,
        includeVideos: fileType == FileType.video || fileType == FileType.media,
      );
    }

    return ScopedFileAccess.pickFiles(
      extensions: extensions,
      allowMultiple: true,
    );
  }

  /// Saves a file at a selected location with a suggested name.
  static Future<String?> saveFile({
    required String suggestedName,
    String? label,
    List<String>? extensions,
    String? dialogTitle,
    Uint8List? bytes,
  }) {
    return ScopedFileAccess.saveFile(
      suggestedName: suggestedName,
      label: label,
      extensions: extensions,
      dialogTitle: dialogTitle,
      bytes: bytes,
    );
  }
}
