import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:vynody/utils/app_icons.dart';
/// Distinguishes default cover art categories.
enum CoverArtType {
  album,
  folder,
  song,
  systemFolder,
  cloudFolder,
}

/// Whether the current platform is desktop (Windows, macOS, Linux).
/// Purely platform-driven, completely independent of window dimensions.
bool get isDesktopPlatform =>
    !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

/// A unified, platform-aware fallback cover widget for folders, albums, songs, and system items.
///
/// - On Mobile (Android / iOS): Uses a restrained neutral aesthetic (pure grayscale
///   monochrome icon with a subtle neutral surface container free of theme tint) to keep
///   visual noise minimal and ensure OLED true-black backgrounds never look tinted.
/// - On Desktop (Windows / macOS / Linux): Uses a theme-aware harmonious palette/gradient
///   derived from the app's [ColorScheme], keeping items visually cohesive
///   while offering comfortable visual vitality across large displays.
class DefaultCoverArt extends StatelessWidget {
  const DefaultCoverArt({
    super.key,
    required this.type,
    this.iconSize,
    this.borderRadius,
    this.customIcon,
  });

  const DefaultCoverArt.album({
    super.key,
    this.iconSize,
    this.borderRadius,
    this.customIcon,
  }) : type = CoverArtType.album;

  const DefaultCoverArt.folder({
    super.key,
    bool isSystem = false,
    this.iconSize,
    this.borderRadius,
    this.customIcon,
  }) : type = isSystem ? CoverArtType.systemFolder : CoverArtType.folder;

  const DefaultCoverArt.song({
    super.key,
    this.iconSize,
    this.borderRadius,
    this.customIcon,
  }) : type = CoverArtType.song;

  const DefaultCoverArt.systemFolder({
    super.key,
    this.iconSize,
    this.borderRadius,
    this.customIcon,
  }) : type = CoverArtType.systemFolder;

  const DefaultCoverArt.cloudFolder({
    super.key,
    this.iconSize,
    this.borderRadius,
    this.customIcon,
  }) : type = CoverArtType.cloudFolder;

  final CoverArtType type;
  final double? iconSize;
  final BorderRadius? borderRadius;
  final IconData? customIcon;

  IconData _resolveIcon() {
    if (customIcon != null) return customIcon!;
    switch (type) {
      case CoverArtType.album:
        return AppIcons.pick(AppIcons.album, Icons.album_rounded);
      case CoverArtType.folder:
        return AppIcons.pick(AppIcons.folder, Icons.folder_rounded);
      case CoverArtType.song:
        return AppIcons.pick(AppIcons.song, Icons.music_note_rounded);
      case CoverArtType.systemFolder:
        return AppIcons.pick(AppIcons.libraryHomeActive, Icons.library_music_rounded);
      case CoverArtType.cloudFolder:
        return AppIcons.pick(AppIcons.cloud, Icons.cloud_queue_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final iconData = _resolveIcon();

    final BoxDecoration decoration;
    final Color iconColor;

    if (isDesktopPlatform) {
      // Desktop: Unified theme-aware soft harmonious gradient matching the album style
      decoration = BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.tertiaryContainer,
            colorScheme.secondaryContainer.withValues(alpha: 0.85),
          ],
        ),
        borderRadius: borderRadius,
      );
      iconColor = colorScheme.onTertiaryContainer;
    } else {
      // Mobile: Pure neutral aesthetic (completely free of seed color chroma/tint),
      // ensuring OLED true-black backgrounds never exhibit murky colored casts.
      final isDark = theme.brightness == Brightness.dark;
      decoration = BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.05),
        borderRadius: borderRadius,
      );
      iconColor = isDark
          ? Colors.white.withValues(alpha: 0.45)
          : Colors.black.withValues(alpha: 0.45);
    }

    Widget content = Center(
      child: iconSize != null
          ? Icon(
              iconData,
              size: iconSize,
              color: iconColor,
            )
          : FractionallySizedBox(
              widthFactor: 0.45,
              heightFactor: 0.45,
              child: Align(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 56.0,
                    maxHeight: 56.0,
                  ),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: Icon(
                      iconData,
                      size: 56.0,
                      color: iconColor,
                    ),
                  ),
                ),
              ),
            ),
    );

    if (borderRadius != null) {
      content = ClipRRect(
        borderRadius: borderRadius!,
        child: content,
      );
    }

    return Container(
      decoration: decoration,
      child: content,
    );
  }
}
