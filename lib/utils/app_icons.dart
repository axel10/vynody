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
/// 图标在桌面端高分屏下的厚重感，并保证激活态与未激活态的线条一致性。
abstract final class AppIcons {
  static bool get _nativeDesktopPlatform =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  /// 由设置项控制的图标风格覆盖；为 `null` 时回退到当前运行平台默认风格。
  static bool? _useDesktopIconsOverride;

  /// 同步图标风格偏好到全局静态入口，供各处 [pick] 与图标尺寸判断读取。
  static void setUseDesktopIcons(bool? useDesktop) {
    _useDesktopIconsOverride = useDesktop;
  }

  /// 当前是否应使用桌面端（Phosphor）图标风格与尺寸。
  static bool get isDesktopPlatform =>
      _useDesktopIconsOverride ?? _nativeDesktopPlatform;

  /// 根据当前图标风格选择图标：桌面风格返回 [desktop]，移动端风格返回 [mobile]。
  static IconData pick(IconData desktop, IconData mobile) =>
      isDesktopPlatform ? desktop : mobile;

  static const String _kRegularFont = 'PhosphorRegular';
  static const String _kFillFont = 'PhosphorFill';

  // ── 窗口标题栏与桌面控制 ──────────────────────────────────────────────────
  static const IconData miniMode = IconData(0xe64c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData restoreWindow = IconData(0xe0a6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData desktopLyrics = IconData(0xe1a8, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData desktopLyricsActive = IconData(0xe1a8, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData queue = IconData(0xe6ac, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData queueActive = IconData(0xe6ac, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData pin = IconData(0xe3e2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData pinActive = IconData(0xe3e2, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData lyrics = IconData(0xe660, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData fullscreen = IconData(0xe1d0, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData fullscreenExit = IconData(0xe1ce, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData windowMinimize = IconData(0xe32a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData windowMaximize = IconData(0xe45e, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData windowRestore = IconData(0xe0f6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData windowClose = IconData(0xe4f6, fontFamily: _kRegularFont, matchTextDirection: true);

  // ── 侧边栏主导航（Regular / Fill 成对）────────────────────────────────────
  static const IconData folder = IconData(0xe24a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData folderActive = IconData(0xe24a, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData folderOpen = IconData(0xe256, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData folderPlus = IconData(0xe258, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData cloud = IconData(0xe1aa, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData cloudActive = IconData(0xe1aa, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData libraryHome = IconData(0xe340, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData libraryHomeActive = IconData(0xe340, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData share = IconData(0xe408, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData shareActive = IconData(0xe408, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData settings = IconData(0xe272, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData settingsActive = IconData(0xe272, fontFamily: _kFillFont, matchTextDirection: true);

  // ── 媒体库分类导航 ────────────────────────────────────────────────────────
  static const IconData album = IconData(0xecac, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData albumActive = IconData(0xecac, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData artist = IconData(0xe75c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData artistActive = IconData(0xe75c, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData genre = IconData(0xe478, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData genreActive = IconData(0xe478, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData song = IconData(0xe33c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData songActive = IconData(0xe33c, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData playlist = IconData(0xe6aa, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData playlistActive = IconData(0xe6aa, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData search = IconData(0xe30c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData searchActive = IconData(0xe30c, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData recentlyPlayed = IconData(0xe1a0, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData recentlyPlayedActive = IconData(0xe1a0, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData mostPlayed = IconData(0xe242, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData mostPlayedActive = IconData(0xe242, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData recentlyAdded = IconData(0xe6a2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData recentlyAddedActive = IconData(0xe6a2, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData ratedSongs = IconData(0xe46a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData ratedSongsActive = IconData(0xe46a, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData years = IconData(0xe108, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData yearsActive = IconData(0xe108, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData favorite = IconData(0xe2a8, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData favoriteActive = IconData(0xe2a8, fontFamily: _kFillFont, matchTextDirection: true);

  // ── 通用导航与辅助操作 ────────────────────────────────────────────────────
  static const IconData back = IconData(0xe138, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData chevronLeft = IconData(0xe138, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData chevronRight = IconData(0xe13a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData chevronUp = IconData(0xe13c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData chevronDown = IconData(0xe136, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData arrowLeft = IconData(0xe058, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData arrowRight = IconData(0xe06c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData arrowUp = IconData(0xe08e, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData arrowDown = IconData(0xe03e, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData check = IconData(0xe182, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData checkCircle = IconData(0xe184, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData close = IconData(0xe4f6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData closeCircle = IconData(0xe4f8, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData plus = IconData(0xe3d4, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData plusCircle = IconData(0xe3d6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData minus = IconData(0xe32a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData delete = IconData(0xe4a6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData edit = IconData(0xe3b4, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData copy = IconData(0xe1cc, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData save = IconData(0xe248, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData refresh = IconData(0xe094, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData filter = IconData(0xe266, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData sort = IconData(0xe098, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData sortAsc = IconData(0xe444, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData sortDesc = IconData(0xe446, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData grid = IconData(0xe464, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData gridDense = IconData(0xe296, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData list = IconData(0xe2f2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData listDashes = IconData(0xe2f4, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData playlistAdd = IconData(0xe2f8, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData rows = IconData(0xe5a2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData stack = IconData(0xe466, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData zoomIn = IconData(0xe310, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData zoomOut = IconData(0xe30e, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData locate = IconData(0xe1d6, fontFamily: _kRegularFont, matchTextDirection: true);
  /// 原始 Phosphor 横向三点字形（圆点偏细小，界面统一推荐使用 [AppMoreHorizIcon]）。
  static const IconData moreHorizontal = IconData(0xe1fe, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData moreVertical = IconData(0xe208, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData swap = IconData(0xe83c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData dragHandle = IconData(0xeae2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData image = IconData(0xe2ca, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData imageBroken = IconData(0xe7a8, fontFamily: _kRegularFont, matchTextDirection: true);

  // ── 播控与音频 ────────────────────────────────────────────────────────────
  static const IconData play = IconData(0xe3d0, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData playRegular = IconData(0xe3d0, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData playCircle = IconData(0xe3d2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData pause = IconData(0xe39e, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData pauseCircle = IconData(0xe3a0, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData stop = IconData(0xe46c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData skipPrevious = IconData(0xe5a4, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData skipNext = IconData(0xe5a6, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData shuffle = IconData(0xe422, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData repeat = IconData(0xe3f6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData repeatOne = IconData(0xe3f8, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData numberCircleOne = IconData(0xe36a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData infinity = IconData(0xe634, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData volumeMute = IconData(0xe45a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData volumeNone = IconData(0xe44e, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData volumeLow = IconData(0xe44c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData volumeHigh = IconData(0xe44a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData waveform = IconData(0xe802, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData visualizer = IconData(0xe150, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData visualizerActive = IconData(0xe150, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData moon = IconData(0xe330, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData moonActive = IconData(0xe330, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData microphone = IconData(0xe326, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData microphoneActive = IconData(0xe326, fontFamily: _kFillFont, matchTextDirection: true);
  static const IconData sliders = IconData(0xe434, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData faders = IconData(0xe228, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData equalizer = IconData(0xebbc, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData fastForward = IconData(0xe6a6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData rewind = IconData(0xe6a8, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData headphones = IconData(0xe2a6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData fileAudio = IconData(0xea20, fontFamily: _kRegularFont, matchTextDirection: true);

  // ── 设备、网络、传输与设置 ────────────────────────────────────────────────
  static const IconData download = IconData(0xe20c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData upload = IconData(0xe4c0, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData export = IconData(0xeaf0, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData cloudDownload = IconData(0xe1ac, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData cloudUpload = IconData(0xe1ae, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData cloudSlash = IconData(0xe1b6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData link = IconData(0xe2e2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData qrCode = IconData(0xe3e6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData desktop = IconData(0xe560, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData mobile = IconData(0xe1e0, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData devices = IconData(0xeba4, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData usb = IconData(0xe956, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData appleLogo = IconData(0xe516, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData windowsLogo = IconData(0xe692, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData androidLogo = IconData(0xe008, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData server = IconData(0xe2a0, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData database = IconData(0xe1de, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData network = IconData(0xedde, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData wifi = IconData(0xe4ea, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData wifiSlash = IconData(0xe4f2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData globe = IconData(0xe288, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData translate = IconData(0xe4a2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData palette = IconData(0xe6c8, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData eyedropper = IconData(0xe568, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData textAa = IconData(0xe6ee, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData sun = IconData(0xe472, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData circleHalf = IconData(0xe18c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData keyboard = IconData(0xe2d8, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData mouse = IconData(0xe33a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData handTap = IconData(0xec90, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData info = IconData(0xe2ce, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData question = IconData(0xe3e8, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData warning = IconData(0xe4e0, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData prohibit = IconData(0xe3de, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData lock = IconData(0xe2fa, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData lockOpen = IconData(0xe306, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData key = IconData(0xe2d6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData fingerprint = IconData(0xe23e, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData eye = IconData(0xe220, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData eyeSlash = IconData(0xe224, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData broom = IconData(0xec54, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData magicWand = IconData(0xe6b6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData sparkle = IconData(0xe6a2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData crown = IconData(0xe614, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData gift = IconData(0xe276, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData broadcast = IconData(0xe0f2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData plug = IconData(0xe946, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData power = IconData(0xe3da, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData lightning = IconData(0xe2de, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData gauge = IconData(0xe628, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData timer = IconData(0xe492, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData clockCountdown = IconData(0xed2c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData bell = IconData(0xe0ce, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData chatText = IconData(0xe17a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData paperPlane = IconData(0xe398, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData shieldCheck = IconData(0xe40c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData sealCheck = IconData(0xe606, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData bug = IconData(0xe5f4, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData wrench = IconData(0xe5d4, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData terminal = IconData(0xeae8, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData code = IconData(0xe1bc, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData cpu = IconData(0xe610, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData robot = IconData(0xe762, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData brain = IconData(0xe74e, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData compass = IconData(0xe1c8, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData archive = IconData(0xe00c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData bookmark = IconData(0xe0ea, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData file = IconData(0xe230, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData fileText = IconData(0xe23a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData folderLock = IconData(0xea3c, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData scissors = IconData(0xeae0, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData undo = IconData(0xe038, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData circle = IconData(0xe18a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData checks = IconData(0xe53a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData listChecks = IconData(0xeadc, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData selectionSlash = IconData(0xe69e, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData arrowsOut = IconData(0xe0a2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData arrowsIn = IconData(0xe09a, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData flag = IconData(0xe244, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData users = IconData(0xe4d6, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData hash = IconData(0xe2a2, fontFamily: _kRegularFont, matchTextDirection: true);
  static const IconData tray = IconData(0xe4aa, fontFamily: _kRegularFont, matchTextDirection: true);
}

/// 统一的横向三点「更多」图标。
///
/// 桌面图标风格下通过 [CustomPaint] 自绘三个实心圆点，解决 Phosphor 原生
/// `dots-three` 过小、Material `more_horiz_rounded` 偏粗的问题；移动端风格下
/// 保持原生 Material 图标。后续调整圆点粗细或间距只需修改此处常量即可全局生效。
class AppMoreHorizIcon extends StatelessWidget {
  const AppMoreHorizIcon({
    super.key,
    this.size,
    this.color,
    this.mobileIcon = Icons.more_horiz_rounded,
    this.semanticLabel,
  });

  /// 单个圆点直径占图标边长的比例（Phosphor 约 0.094，Material 约 0.167）。
  static const double dotDiameterFactor = 0.132;

  /// 相邻圆点圆心间距占图标边长的比例。
  static const double dotSpacingFactor = 0.27;

  final double? size;
  final Color? color;
  final IconData mobileIcon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (!AppIcons.isDesktopPlatform) {
      return Icon(
        mobileIcon,
        size: size,
        color: color,
        semanticLabel: semanticLabel,
      );
    }

    final iconTheme = IconTheme.of(context);
    final effectiveSize = size ?? iconTheme.size ?? 24.0;
    Color effectiveColor = color ?? iconTheme.color ?? const Color(0xFF000000);
    final iconOpacity = iconTheme.opacity;
    if (iconOpacity != null && iconOpacity != 1.0) {
      effectiveColor = effectiveColor.withValues(
        alpha: effectiveColor.a * iconOpacity,
      );
    }

    return Semantics(
      label: semanticLabel,
      child: SizedBox.square(
        dimension: effectiveSize,
        child: CustomPaint(
          painter: _MoreHorizDotsPainter(color: effectiveColor),
        ),
      ),
    );
  }
}

class _MoreHorizDotsPainter extends CustomPainter {
  const _MoreHorizDotsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final radius = side * AppMoreHorizIcon.dotDiameterFactor / 2;
    final spacing = side * AppMoreHorizIcon.dotSpacingFactor;
    final cx = size.width / 2;
    final cy = size.height / 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(Offset(cx - spacing, cy), radius, paint);
    canvas.drawCircle(Offset(cx, cy), radius, paint);
    canvas.drawCircle(Offset(cx + spacing, cy), radius, paint);
  }

  @override
  bool shouldRepaint(covariant _MoreHorizDotsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
