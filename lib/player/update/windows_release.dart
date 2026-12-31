enum WindowsInstallKind { portable, setup }

typedef WindowsUpdateAsset = ({
  WindowsInstallKind kind,
  Uri url,
  String sha256,
  int size,
});

// Record equality also detects republished packages with a different digest.
typedef WindowsRelease = ({
  String zh,
  String en,
  WindowsUpdateAsset? portable,
  WindowsUpdateAsset? setup,
});

WindowsRelease? parseWindowsRelease(
  Map<String, dynamic> entry,
  String version,
  String releaseUrl,
) {
  const repo = 'https://github.com/axel10/vynody/releases';
  final tag = releaseUrl.split('/').last;
  final match = RegExp(
    r'^[vV]?(\d+\.\d+\.\d+(?:-[0-9a-zA-Z.-]+)?)(?:\+[0-9a-zA-Z.-]+)?$',
  ).firstMatch(tag);
  if (releaseUrl != '$repo/tag/$tag' || match?.group(1) != version) return null;

  final assets = entry['assets'];
  final notes = entry['releaseNotes'];
  if (assets is! Map && notes is! Map) return null;

  WindowsUpdateAsset? read(WindowsInstallKind kind) {
    final file = assets is Map ? assets[kind.name] : null;
    if (file is! Map) return null;
    final size = file['size'];
    final digest = file['sha256'];
    if (size is! int ||
        size <= 0 ||
        size > 512 * 1024 * 1024 ||
        digest is! String ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(digest)) {
      return null;
    }
    // A manifest may supply integrity data, never an arbitrary download URL.
    final suffix = kind == WindowsInstallKind.setup ? '-setup.exe' : '.zip';
    final name = 'vynody-windows-$version$suffix';
    return (
      kind: kind,
      url: Uri.parse('$repo/download/$tag/$name'),
      sha256: digest,
      size: size,
    );
  }

  String note(String lang) =>
      notes is Map && notes[lang] is String ? notes[lang].trim() : '';

  final zh = note('zh');
  final en = note('en');
  return (
    zh: zh.isEmpty ? en : zh,
    en: en.isEmpty ? zh : en,
    portable: read(WindowsInstallKind.portable),
    setup: read(WindowsInstallKind.setup),
  );
}
