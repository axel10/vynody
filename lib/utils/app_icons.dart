import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// 全局返回图标：一笔画成的圆角左向折角，不带横贯箭身的直杆。
///
/// 折角图形比带杆箭头窄一截，同字号下观感偏轻，因此各处在用它时应把
/// `size` 比原来的 `arrow_back` 抬高一档（导航栏/胶囊 20 → 22，圆钮 18 → 20）。
const IconData kAppBackIcon = Icons.chevron_left_rounded;

/// 桌面端语义化图标注册表（基于 Phosphor Icons TTF 字体直接声明）。
///
/// 直接构造 `const IconData(...)` 而非继承 `IconData`，以兼容 Flutter 3.47+
/// 将 `IconData` 设为 `final class` 并标记 `@RecordUse` 的限制。
/// 统一使用 Regular（细线）与 Fill（实心）成对变体，避免 Material Rounded
/// 图标在桌面端高分屏下的厚重感，并保证侧边栏激活态与未激活态的线条一致性。
abstract final class AppIcons {
  static bool get isDesktopPlatform =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  static const String _kRegularFont = 'PhosphorRegular';
  static const String _kFillFont = 'PhosphorFill';

  // ── 窗口标题栏与桌面控制 ──────────────────────────────────────────────────
  static const IconData miniMode = IconData(
    0xe64c,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData restoreWindow = IconData(
    0xe0a6,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData desktopLyrics = IconData(
    0xe1a8,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData desktopLyricsActive = IconData(
    0xe1a8,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData queue = IconData(
    0xe6ac,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData queueActive = IconData(
    0xe6ac,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData pin = IconData(
    0xe3e2,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData pinActive = IconData(
    0xe3e2,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData lyrics = IconData(
    0xe660,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData fullscreen = IconData(
    0xe1d0,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData fullscreenExit = IconData(
    0xe1ce,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData windowMinimize = IconData(
    0xe32a,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData windowMaximize = IconData(
    0xe45e,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData windowRestore = IconData(
    0xe0f6,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData windowClose = IconData(
    0xe4f6,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );

  // ── 侧边栏主导航（Regular / Fill 成对）────────────────────────────────────
  static const IconData folder = IconData(
    0xe24a,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData folderActive = IconData(
    0xe24a,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData cloud = IconData(
    0xe1aa,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData cloudActive = IconData(
    0xe1aa,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData libraryHome = IconData(
    0xe340,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData libraryHomeActive = IconData(
    0xe340,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData share = IconData(
    0xe408,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData shareActive = IconData(
    0xe408,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData settings = IconData(
    0xe272,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData settingsActive = IconData(
    0xe272,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );

  // ── 媒体库分类导航 ────────────────────────────────────────────────────────
  static const IconData album = IconData(
    0xecac,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData albumActive = IconData(
    0xecac,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData artist = IconData(
    0xe75c,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData artistActive = IconData(
    0xe75c,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData genre = IconData(
    0xe478,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData genreActive = IconData(
    0xe478,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData song = IconData(
    0xe33c,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData songActive = IconData(
    0xe33c,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData playlist = IconData(
    0xe6aa,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData playlistActive = IconData(
    0xe6aa,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData search = IconData(
    0xe30c,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData searchActive = IconData(
    0xe30c,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData recentlyPlayed = IconData(
    0xe1a0,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData recentlyPlayedActive = IconData(
    0xe1a0,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData mostPlayed = IconData(
    0xe242,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData mostPlayedActive = IconData(
    0xe242,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData recentlyAdded = IconData(
    0xe6a2,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData recentlyAddedActive = IconData(
    0xe6a2,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData ratedSongs = IconData(
    0xe46a,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData ratedSongsActive = IconData(
    0xe46a,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData years = IconData(
    0xe108,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData yearsActive = IconData(
    0xe108,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData favorite = IconData(
    0xe2a8,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData favoriteActive = IconData(
    0xe2a8,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );

  // ── 通用辅助图标 ──────────────────────────────────────────────────────────
  static const IconData chevronDown = IconData(
    0xe136,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData chevronRight = IconData(
    0xe13a,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData check = IconData(
    0xe182,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );

  // ── 播控与音量 ────────────────────────────────────────────────────────────
  static const IconData play = IconData(
    0xe3d0,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData pause = IconData(
    0xe39e,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData skipPrevious = IconData(
    0xe5a4,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData skipNext = IconData(
    0xe5a6,
    fontFamily: _kFillFont,
    matchTextDirection: true,
  );
  static const IconData volumeMute = IconData(
    0xe45a,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData volumeNone = IconData(
    0xe44e,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData volumeLow = IconData(
    0xe44c,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
  static const IconData volumeHigh = IconData(
    0xe44a,
    fontFamily: _kRegularFont,
    matchTextDirection: true,
  );
}
