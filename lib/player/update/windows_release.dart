import 'dart:convert';

import 'package:vynody/player/update/app_update_service.dart';

enum WindowsInstallKind { portable, setup }

/// Only the release matching the platform manifest may supply a binary.
/// Platform-specific releases can carry older assets for other platforms.
class WindowsRelease {
  const WindowsRelease({required this.notes, required this.asset});

  final String notes;
  final WindowsUpdateAsset? asset;

  static const _repo = 'axel10/vynody';
  static final _tagPattern = RegExp(
    r'^[vV]?\d+\.\d+\.\d+(?:-[0-9a-zA-Z.-]+)?(?:\+[0-9a-zA-Z.-]+)?$',
  );

  static String tagOf(AppUpdateInfo update) {
    final tag = Uri.parse(update.releaseUrl).pathSegments.lastOrNull;
    if (tag == null ||
        !_tagPattern.hasMatch(tag) ||
        update.releaseUrl != 'https://github.com/$_repo/releases/tag/$tag' ||
        AppUpdateService.normalizeVersion(tag) != update.version) {
      throw const FormatException('Unexpected release URL or version');
    }
    return tag;
  }

  static Uri apiUri(AppUpdateInfo update) => Uri.https(
    'api.github.com',
    '/repos/$_repo/releases/tags/${tagOf(update)}',
  );

  static WindowsRelease parse(
    String json,
    AppUpdateInfo update,
    WindowsInstallKind? kind,
  ) {
    final tag = tagOf(update);
    final release = jsonDecode(json);
    if (release is! Map<String, dynamic> ||
        release['tag_name'] != tag ||
        release['draft'] != false ||
        (!update.isPrerelease && release['prerelease'] != false)) {
      throw const FormatException('Unexpected GitHub release');
    }
    final notes = (release['body'] as String? ?? '')
        .split(RegExp(r'^##\s+(?:📦\s*)?Downloads\b', multiLine: true))
        .first
        .trim();
    final suffix = kind == WindowsInstallKind.setup ? '-setup.exe' : '.zip';
    final name = 'vynody-windows-${update.version}$suffix';
    final url = 'https://github.com/$_repo/releases/download/$tag/$name';
    final assets = (release['assets'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .where((a) => a['name'] == name)
        .toList();
    final asset = assets.singleOrNull;
    final digest = asset?['digest'];
    final size = asset?['size'];
    if (kind == null ||
        asset?['state'] != 'uploaded' ||
        asset?['browser_download_url'] != url ||
        digest is! String ||
        !RegExp(r'^sha256:[0-9a-f]{64}$').hasMatch(digest) ||
        size is! int ||
        size <= 0 ||
        size > 512 * 1024 * 1024) {
      return WindowsRelease(notes: notes, asset: null);
    }
    return WindowsRelease(
      notes: notes,
      asset: WindowsUpdateAsset(
        kind: kind,
        url: Uri.parse(url),
        sha256: digest.substring('sha256:'.length),
        size: size,
      ),
    );
  }

  /// GitHub's release text contains separate English and Chinese sections.
  /// Keep other formats intact and render as plain text, without remote images.
  String displayNotes({required bool chinese}) {
    // Older releases (including 3.12.2) start the translations directly
    // with "#### Fixes:" and "#### 修复：" instead of language headings.
    final boundary = RegExp(
      r'^### 🇨🇳 中文\s*$|^#### +[\u4e00-\u9fff]',
      multiLine: true,
    ).firstMatch(notes);
    String plain(String text) => text
        .replaceAll(
          RegExp(
            r'^#{1,3} .*(?:Release Notes|更新日志|English|🇨🇳 中文).*$',
            multiLine: true,
          ),
          '',
        )
        .replaceAll(RegExp(r'^#{1,6} +', multiLine: true), '')
        .replaceAll(RegExp(r'^- +', multiLine: true), '• ')
        .replaceAll(RegExp(r'\n---\s*$'), '')
        .trim();
    if (boundary == null) return plain(notes);
    final english = plain(notes.substring(0, boundary.start));
    final localized = plain(notes.substring(boundary.start));
    if (english.isEmpty) return localized;
    return chinese && localized.isNotEmpty ? localized : english;
  }
}

class WindowsUpdateAsset {
  const WindowsUpdateAsset({
    required this.kind,
    required this.url,
    required this.sha256,
    required this.size,
  });

  final WindowsInstallKind kind;
  final Uri url;
  final String sha256;
  final int size;
}
