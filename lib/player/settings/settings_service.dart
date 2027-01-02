import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:audio_core/audio_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/utils/secure_storage.dart';

import 'package:vynody/player/ai/custom_ai_protocol.dart';
import 'package:vynody/player/ai/custom_ai_provider_profile.dart';
import 'package:vynody/player/audio/equalizer_presets.dart';
import 'package:vynody/player/audio/spatial_audio_mode.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'package:vynody/player/settings/shortcut_bindings.dart';
import 'package:vynody/transcode/transcode_models.dart';
import 'package:vynody/utils/language_code_utils.dart';

import 'package:vynody/player/scanner/scanner_path_utils.dart';
import 'package:vynody/player/scanner/scanner_sorting.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/player/library/genre_library.dart';
import 'package:vynody/player/library/year_library.dart';
import 'package:vynody/player/lyrics/timeline/lyrics_timeline_repository.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/app_proxy_manager.dart';
import 'package:vynody/utils/device_info_utils.dart';
import 'package:vynody/utils/localized_text.dart';
import 'package:vynody/widgets/folder_layout_utils.dart'
    show
        kFolderZoomTierMinimalList,
        kFolderZoomTierStandardList,
        kFolderZoomTierLargeList,
        kFolderZoomTierMediumGrid,
        kFolderZoomTierLargeGrid,
        kFolderZoomTierValues,
        snapFolderZoomScale;
import 'package:vynody/utils/layout_constants.dart';
import 'package:vynody/widgets/section_type_toggle.dart';

export 'package:flutter/material.dart' show ThemeMode;
export 'package:vynody/utils/app_proxy_manager.dart' show AppProxyMode;

AppLocalizations _l10n() => currentAppL10n;

enum LyricsAiProvider { googleAiStudio, openRouter, doubao, deepseek, custom }

enum LyricsAiModelPurpose { generation, karaoke, translation, palette }

enum LyricsAiModelSlot { primary, fallback }

enum LyricsSaveMethod { original, embedded, lrcFile }

/// 视图片档位（`FolderZoomTier` 那套七档）的记忆域。
///
/// 档位体系共用一份几何与动画实现，但**各页面类别各存一份值**：专辑卡片比
/// 文件夹条目更"重"，用户在专辑页放大卡片不代表他想让目录页也跟着变大。
/// 新增一类视图时在这里加一项，并在 [SettingsService.zoomScaleFor] /
/// [SettingsService.setZoomScale] 补一条分支即可。
enum LibraryZoomScope {
  /// 目录页（文件夹 + 曲目共用一档）。
  folder,

  /// 专辑页的专辑卡片。
  album,

  /// 艺术家页卡片（主要用于竖屏）。
  artist,

  /// 播放队列页（限制在列表4档）。
  queue,

  /// 歌曲列表视图。
  song,

  /// 洞察页专辑列表视图（与专辑页、单曲列表分开记忆）。
  insightAlbum,

  /// 流派页卡片（与其它视图分开记忆）。
  genre,

  /// 年份页卡片（与其它视图分开记忆）。
  year,

  /// 远程目录页（WebDAV 目录浏览器与搜索）。
  remoteFolder,

  /// 远程媒体库：专辑页。
  remoteAlbum,

  /// 远程媒体库：艺术家页。
  remoteArtist,

  /// 远程媒体库：歌曲页。
  remoteSong,

  /// 远程媒体库：流派页。
  remoteGenre,

  /// 远程媒体库：歌单列表页。
  remotePlaylist,

  /// 远程媒体库：歌单详情页。
  remotePlaylistDetail,
}

/// 各记忆域**允许**的档位区间。
///
/// 有些视图只有一种合理形态：播放队列是纯列表（意义是一眼扫过很多行）。
/// 这类约束必须单一来源地表达——档位值会在三处被改写：设置项读写、档位弹窗的
/// 滑杆与预设按钮、Ctrl+滚轮 / 捏合手势。任何一处漏掉夹取，就会出现
/// 「滑杆拉不过去，但捏合能捏过去」的裂缝。
///
/// 所以**锁定某个视图只用改 [zoomTierRange] 一行**，下游一律从它派生：
/// - 设置项读写 → [clampZoomScale]
/// - 弹窗滑杆区间、刻度数、预设按钮 → 由 [allowedZoomTiers] 生成
/// - 滚轮步进 / 捏合跟手 → [minZoomTier] / [maxZoomTier]
extension LibraryZoomScopeRange on LibraryZoomScope {
  /// 本域允许的档位区间。整七档就用默认分支，锁定某个形态就加一行。
  ({double min, double max}) get zoomTierRange => switch (this) {
        // 队列只有列表：放大成网格没有意义。
        LibraryZoomScope.queue => (
            min: kFolderZoomTierMinimalList,
            max: kFolderZoomTierLargeList,
          ),
        _ => (min: kFolderZoomTierMinimalList, max: kFolderZoomTierLargeGrid),
      };

  /// 本域可用的最低 / 最高档位。
  double get minZoomTier => zoomTierRange.min;
  double get maxZoomTier => zoomTierRange.max;

  /// 本域在宽屏/横屏下是否支持主从分栏视图。
  bool get supportsMasterDetail =>
      this == LibraryZoomScope.artist ||
      this == LibraryZoomScope.genre ||
      this == LibraryZoomScope.year ||
      this == LibraryZoomScope.remoteArtist ||
      this == LibraryZoomScope.remoteGenre;

  /// 本域可用的档位，从低到高。弹窗只为这些档位画滑杆刻度与预设按钮。
  List<double> get allowedZoomTiers => [
        for (final tier in kFolderZoomTierValues)
          if (tier >= minZoomTier - _kZoomTierEpsilon &&
              tier <= maxZoomTier + _kZoomTierEpsilon)
            tier,
      ];

  /// 把任意档位夹到本域范围内：先吸附到离散档，再夹。
  double clampZoomScale(double value) {
    final snapped = snapFolderZoomScale(value).clamp(minZoomTier, maxZoomTier);
    // 夹取后可能落在两个离散档之间（例如范围下界是 4/6 而输入是 0.5），
    // 再吸附一次保证结果是合法档位。
    return snapFolderZoomScale(snapped);
  }
}

const double _kZoomTierEpsilon = 1e-9;

enum VisualizerStyle {
  bars,
  smoothWave,
  floatingBars,
  radial,
  matrix,
  mirroredWave,
}

extension VisualizerStyleX on VisualizerStyle {
  String get storageValue => name;
  static VisualizerStyle fromStorageValue(
    String? value,
    VisualizerStyle defaultValue,
  ) {
    if (value == null) return defaultValue;
    return VisualizerStyle.values.firstWhere(
      (e) => e.name == value,
      orElse: () => defaultValue,
    );
  }

  double get defaultOpacity => switch (this) {
    VisualizerStyle.bars => 0.20,
    VisualizerStyle.smoothWave => 0.06,
    VisualizerStyle.floatingBars => 0.20,
    VisualizerStyle.radial => 0.20,
    VisualizerStyle.matrix => 0.25,
    VisualizerStyle.mirroredWave => 0.06,
  };

  String get defaultAutoSpeed => switch (this) {
    VisualizerStyle.radial => 'fast',
    _ => 'medium',
  };
}

@Deprecated('Traditional lyrics style has been removed. Only apple style is supported.')
enum LyricsStyle { apple }

final class LyricsAiModelSelection {
  const LyricsAiModelSelection({
    required this.provider,
    required this.modelId,
    this.customProviderId,
  });

  final LyricsAiProvider provider;
  final String modelId;
  final String? customProviderId;

  bool get isEmpty => modelId.trim().isEmpty;

  LyricsAiModelSelection copyWith({
    LyricsAiProvider? provider,
    String? modelId,
    String? customProviderId,
    bool clearCustomProviderId = false,
  }) {
    return LyricsAiModelSelection(
      provider: provider ?? this.provider,
      modelId: modelId ?? this.modelId,
      customProviderId: clearCustomProviderId
          ? null
          : (customProviderId ?? this.customProviderId),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LyricsAiModelSelection &&
            other.provider == provider &&
            other.modelId == modelId &&
            other.customProviderId == customProviderId;
  }

  @override
  int get hashCode => Object.hash(provider, modelId, customProviderId);
}

enum SmallWindowBottomPanelMode { collapsed, queue, lyrics }

enum CloseWindowAction { ask, minimize, exit }

extension CloseWindowActionX on CloseWindowAction {
  String get storageValue => name;
  static CloseWindowAction fromStorageValue(String? value) {
    if (value == 'minimize') return CloseWindowAction.minimize;
    if (value == 'exit') return CloseWindowAction.exit;
    return CloseWindowAction.ask;
  }
}

enum PlaybackStatusBarMode { landscapeOnly, alwaysHide, alwaysShow }

extension PlaybackStatusBarModeX on PlaybackStatusBarMode {
  String get storageValue => switch (this) {
    PlaybackStatusBarMode.landscapeOnly => 'landscape_only',
    PlaybackStatusBarMode.alwaysHide => 'always_hide',
    PlaybackStatusBarMode.alwaysShow => 'always_show',
  };

  static PlaybackStatusBarMode fromStorageValue(String? value) {
    return switch (value) {
      'always_hide' => PlaybackStatusBarMode.alwaysHide,
      'always_show' => PlaybackStatusBarMode.alwaysShow,
      _ => PlaybackStatusBarMode.landscapeOnly,
    };
  }
}

enum FolderViewMode { list, hybrid, grid }

extension FolderViewModeX on FolderViewMode {
  String get storageValue => switch (this) {
    FolderViewMode.list => 'list',
    FolderViewMode.hybrid => 'grid',
    FolderViewMode.grid => 'grid_all',
  };

  static FolderViewMode fromStorageValue(
    String? value,
    FolderViewMode defaultValue,
  ) {
    switch (value?.trim().toLowerCase()) {
      case 'grid':
        return FolderViewMode.hybrid;
      case 'grid_all':
        return FolderViewMode.grid;
      case 'list':
        return FolderViewMode.list;
      default:
        return defaultValue;
    }
  }
}

enum AlbumSortField { artist, title, trackCount, duration, recentAdded }

extension AlbumSortFieldX on AlbumSortField {
  String get storageValue => name;
  static AlbumSortField fromStorageValue(
    String? value,
    AlbumSortField defaultValue,
  ) {
    if (value == null) return defaultValue;
    return AlbumSortField.values.firstWhere(
      (e) => e.name == value,
      orElse: () => defaultValue,
    );
  }
}

enum ArtistSortField { artist, songCount }

extension ArtistSortFieldX on ArtistSortField {
  String get storageValue => name;
  static ArtistSortField fromStorageValue(
    String? value,
    ArtistSortField defaultValue,
  ) {
    if (value == null) return defaultValue;
    return ArtistSortField.values.firstWhere(
      (e) => e.name == value,
      orElse: () => defaultValue,
    );
  }
}

enum RatedSongSortField { rating, recentAdded, title, artist }

extension RatedSongSortFieldX on RatedSongSortField {
  String get storageValue => name;
  static RatedSongSortField fromStorageValue(
    String? value,
    RatedSongSortField defaultValue,
  ) {
    if (value == null) return defaultValue;
    return RatedSongSortField.values.firstWhere(
      (e) => e.name == value,
      orElse: () => defaultValue,
    );
  }
}

enum ProgressBarStyle { standard, fullWaveform, scrollingWaveform }

enum PlaybackCoverDisplayMode { contain, cover }

extension PlaybackCoverDisplayModeX on PlaybackCoverDisplayMode {
  String get storageValue => name;

  BoxFit get boxFit => switch (this) {
    PlaybackCoverDisplayMode.contain => BoxFit.contain,
    PlaybackCoverDisplayMode.cover => BoxFit.cover,
  };

  static PlaybackCoverDisplayMode fromStorageValue(
    String? value, {
    PlaybackCoverDisplayMode defaultValue = PlaybackCoverDisplayMode.contain,
  }) {
    if (value == null) return defaultValue;
    return PlaybackCoverDisplayMode.values.firstWhere(
      (e) => e.name == value,
      orElse: () => defaultValue,
    );
  }
}

extension ProgressBarStyleX on ProgressBarStyle {
  String get storageValue => name;

  static ProgressBarStyle defaultForPlatform() {
    return (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)
        ? ProgressBarStyle.scrollingWaveform
        : ProgressBarStyle.fullWaveform;
  }

  static ProgressBarStyle fromStorageValue(
    String? value, {
    bool? oldWaveformEnabled,
    ProgressBarStyle? defaultValue,
  }) {
    final def = defaultValue ?? defaultForPlatform();
    if (value != null) {
      return ProgressBarStyle.values.firstWhere(
        (e) => e.name == value,
        orElse: () => def,
      );
    }
    if (oldWaveformEnabled != null) {
      return oldWaveformEnabled
          ? def
          : ProgressBarStyle.standard;
    }
    return def;
  }
}

enum AppIconStyle { desktop, mobile }

extension AppIconStyleX on AppIconStyle {
  String get storageValue => name;

  static AppIconStyle defaultForPlatform() {
    return (!kIsWeb &&
            (Platform.isWindows || Platform.isLinux || Platform.isMacOS))
        ? AppIconStyle.desktop
        : AppIconStyle.mobile;
  }

  static AppIconStyle fromStorageValue(
    String? value, [
    AppIconStyle? defaultValue,
  ]) {
    final def = defaultValue ?? defaultForPlatform();
    switch (value?.trim().toLowerCase()) {
      case 'desktop':
        return AppIconStyle.desktop;
      case 'mobile':
        return AppIconStyle.mobile;
      default:
        return def;
    }
  }
}

extension ThemeModeX on ThemeMode {
  String get storageValue => switch (this) {
    ThemeMode.system => 'system',
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
  };

  static ThemeMode defaultForPlatform() {
    return (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)
        ? ThemeMode.dark
        : ThemeMode.system;
  }

  static ThemeMode fromStorageValue(
    String? value, [
    ThemeMode? defaultValue,
  ]) {
    final def = defaultValue ?? defaultForPlatform();
    switch (value?.trim().toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return def;
    }
  }
}

extension LyricsAiProviderX on LyricsAiProvider {
  String get storageValue => switch (this) {
    LyricsAiProvider.googleAiStudio => 'google_ai_studio',
    LyricsAiProvider.openRouter => 'openrouter',
    LyricsAiProvider.doubao => 'doubao',
    LyricsAiProvider.deepseek => 'deepseek',
    LyricsAiProvider.custom => 'custom',
  };

  String get displayName {
    if (this == LyricsAiProvider.custom) {
      return SettingsService._lastKnownCustomProviderName.trim().isEmpty
          ? _l10n().custom
          : SettingsService._lastKnownCustomProviderName.trim();
    }
    return switch (this) {
      LyricsAiProvider.googleAiStudio => 'Google AI Studio',
      LyricsAiProvider.openRouter => 'OpenRouter',
      LyricsAiProvider.doubao => _l10n().doubao,
      LyricsAiProvider.deepseek => 'DeepSeek',
      LyricsAiProvider.custom => '',
    };
  }

  static LyricsAiProvider fromStorageValue(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'openrouter':
        return LyricsAiProvider.openRouter;
      case 'doubao':
        return LyricsAiProvider.doubao;
      case 'deepseek':
        return LyricsAiProvider.deepseek;
      case 'custom':
        return LyricsAiProvider.custom;
      case 'google_ai_studio':
      case 'google':
      case 'gemini':
      default:
        return LyricsAiProvider.googleAiStudio;
    }
  }
}

/// 单条配置项的唯一载体，封装「读盘 / 写盘 / 默认值 / 变更回调」四件事。
///
/// [prefs] 的原生读写通道只覆盖 `bool` / `int` / `double` / `String`。其余类型
/// （枚举、`Color`、`List`…）**必须**成对提供 [customRead] 与 [customWrite]，
/// 否则读会恒为 [defaultValue]、写会被静默丢弃 —— 对外表现为「界面上改了、重启不生效」。
///
/// 这条约定原先只存在于隐含的代码习惯里，漏掉后既不报错也不打日志。现改为构造期断言，
/// 让新增配置项时立刻在 debug 下暴露，而不是留到用户侧变成一条查不到原因的「设置不生效」。
class SettingProperty<T> {
  final String key;
  final T defaultValue;
  final SharedPreferences prefs;
  final VoidCallback? onChanged;
  final T Function(SharedPreferences prefs, String key, T defaultValue)?
  customRead;
  final void Function(SharedPreferences prefs, String key, T value)?
  customWrite;

  T _value;

  SettingProperty({
    required this.key,
    required this.defaultValue,
    required this.prefs,
    this.onChanged,
    this.customRead,
    this.customWrite,
  }) : _value = _read(prefs, key, defaultValue, customRead) {
    assert(
      customRead != null || _hasImplicitCodec(T),
      'SettingProperty<$T>(key: $key) 缺少 customRead：'
          'SharedPreferences 原生读取只支持 bool / int / double / String，'
          '其它类型必须提供 customRead，否则永远只能读到 defaultValue。',
    );
    assert(
      customWrite != null || _hasImplicitCodec(T),
      'SettingProperty<$T>(key: $key) 缺少 customWrite：'
          'SharedPreferences 原生写入只支持 bool / int / double / String，'
          '其它类型必须提供 customWrite，否则赋值会被静默丢弃。',
    );
  }

  /// [type] 是否落在 `SharedPreferences` 原生支持的类型集合内。
  ///
  /// 与 [_read] / [_write] 内部的分支判断共用同一集合；任何一处放宽都要同步另一处。
  static bool _hasImplicitCodec(Type type) =>
      type == bool || type == int || type == double || type == String;

  T get value => _value;

  set value(T newValue) {
    if (_value == newValue) return;
    _value = newValue;
    _write(prefs, key, newValue, customWrite);
    onChanged?.call();
  }

  static T _read<T>(
    SharedPreferences prefs,
    String key,
    T defaultValue,
    T Function(SharedPreferences prefs, String key, T defaultValue)? customRead,
  ) {
    if (customRead != null) {
      return customRead(prefs, key, defaultValue);
    }
    if (T == bool) {
      return (prefs.getBool(key) ?? defaultValue) as T;
    }
    if (T == int) {
      return (prefs.getInt(key) ?? defaultValue) as T;
    }
    if (T == double) {
      return (prefs.getDouble(key) ?? defaultValue) as T;
    }
    if (T == String) {
      return (prefs.getString(key) ?? defaultValue) as T;
    }
    return defaultValue;
  }

  static void _write<T>(
    SharedPreferences prefs,
    String key,
    T value,
    void Function(SharedPreferences prefs, String key, T value)? customWrite,
  ) {
    if (customWrite != null) {
      customWrite(prefs, key, value);
      return;
    }
    if (value is bool) {
      prefs.setBool(key, value);
    } else if (value is int) {
      prefs.setInt(key, value);
    } else if (value is double) {
      prefs.setDouble(key, value);
    } else if (value is String) {
      prefs.setString(key, value);
    }
  }

  void reset() {
    value = defaultValue;
  }
}

class SettingsService extends ChangeNotifier {
  static const String defaultGenerationPrimaryModelId =
      'gemini-3.1-flash-lite';
  static const String defaultGenerationFallbackModelId = '';
  static const String defaultKaraokePrimaryModelId = 'gemini-4-hydrogen';
  static const String defaultKaraokeFallbackModelId = '';
  static const String defaultTranslationPrimaryModelId = 'gemma-4-31b-it';
  static const String defaultTranslationFallbackModelId = '';
  static const String defaultOpenRouterGenerationModelId =
      'google/gemini-3.1-flash-lite';
  static const String defaultOpenRouterKaraokeModelId =
      'google/gemini-4-hydrogen';
  static const String defaultOpenRouterTranslationModelId =
      'google/gemini-3.1-flash-lite';
  static const String defaultDoubaoGenerationModelId =
      'doubao-seed-2-0-lite-260428';
  static const String defaultDoubaoKaraokeModelId =
      'doubao-seed-2-0-lite-260428';
  static const String defaultDoubaoTranslationModelId =
      'doubao-seed-2-0-lite-260428';
  static const String defaultDeepSeekTranslationModelId = 'deepseek-v4-flash';
  static const String defaultPalettePrimaryModelId =
      defaultGenerationPrimaryModelId;
  static const String defaultOpenRouterPaletteModelId =
      defaultOpenRouterGenerationModelId;
  static const String defaultDoubaoPaletteModelId =
      defaultDoubaoGenerationModelId;
  static const Color defaultAppThemeColor = Color(0xFF39C5BB);
  static const String _keyThemeColor = 'custom_theme_color';
  static const List<Color> presetThemeColors = [
    Color(0xFF39C5BB), // 初音绿 (Default Miku Teal)
    Color(0xFF2196F3), // 经典蓝 (Classic Blue)
    Color(0xFF6750A4), // 鸢尾紫 (Material Deep Purple)
    Color(0xFF7E57C2), // 罗兰紫 (Violet)
    Color(0xFFEC407A), // 樱花粉 (Sakura Pink)
    Color(0xFFFF7043), // 珊瑚橙 (Coral Orange)
    Color(0xFFFFA000), // 琥珀黄 (Amber Gold)
    Color(0xFF4CAF50), // 森林绿 (Forest Green)
    Color(0xFF00ACC1), // 极光青 (Cyan)
    Color(0xFFE53935), // 热情红 (Crimson Red)
    Color(0xFF607D8B), // 典雅灰 (Slate Grey)
  ];
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyIconStyle = 'icon_style';
  static const String _keyLocale = 'app_locale';
  static const String _keyEnableFadeEffect = 'enable_fade_effect';
  static const String _keyWindowsAutoRepairShortcut =
      'windows_auto_repair_shortcut';
  static const String _keyEnableSystemTray = 'enable_system_tray';
  static const String _keyCloseToTray = 'close_to_tray';
  static const String _keyCloseWindowAction = 'close_window_action';
  static const String _keyImmersiveTabBar = 'immersive_tab_bar_enabled';
  static const String _keyFloatingDockScrollCollapse =
      'floating_dock_scroll_collapse_enabled';
  static const String _keyWindowsAudioOutputMode = 'windows_audio_output_mode';
  static const String _keyWindowsAudioDeviceId = 'windows_audio_device_id';
  static const String _keyWasapiReleaseOnPause = 'wasapi_release_on_pause';
  static const String _keyWasapiBitPerfect = 'wasapi_bit_perfect';
  static const String _keyHasUsedWasapiExclusive = 'has_used_wasapi_exclusive';
  static const List<String> defaultTopButtonsOrder = [
    'more',
    'favorite',
    'playlist_mode',
    'shuffle',
    'tag_completion',
    'sleep_timer',
    'equalizer',
  ];
  static const List<String> defaultVisibleLibraryTabs = [
    'playlist',
    'recentlyPlayed',
    'mostPlayed',
    'recentlyAdded',
    'albums',
    'artists',
    'ratedSongs',
    'genres',
    'years',
    'search',
  ];
  static const String _keyVisibleLibraryTabs = 'visible_library_sub_tabs';
  static const String defaultMainControlsLeftButton = 'visualizer';
  static const String defaultMainControlsRightButton = 'volume';
  static const String defaultLyricsHeaderRightButton = 'favorite';

  static const String _keyTopButtonsOrder = 'top_buttons_order';
  static const String _keyMainControlsLeftButton = 'main_controls_left_button';
  static const String _keyMainControlsRightButton =
      'main_controls_right_button';
  static const String _keyLyricsHeaderRightButton =
      'lyrics_header_right_button';
  static const String _keyLyricsTimelineMaxHistoryCount =
      'lyrics_timeline_max_history_count';
  static const int defaultLyricsTimelineMaxHistoryCount = 30;
  static const int minLyricsTimelineHistoryCount = 10;
  static const int maxLyricsTimelineHistoryCount = 50;
  static const List<int> lyricsTimelineMaxHistoryCountOptions = [
    10,
    20,
    30,
    40,
    50,
  ];

  static const String _keyCollapseButtonsInLandscapeLyrics =
      'collapse_buttons_in_landscape_lyrics';
  static const String _keyExpandPortraitLyricsControlsOnScroll =
      'expand_portrait_lyrics_controls_on_scroll';
  static const String _keyOpenPlaybackOnDirectorySongTap =
      'open_playback_on_directory_song_tap';
  static const String _keyDefaultToLyricsModeOnPlaybackOpen =
      'default_to_lyrics_mode_on_playback_open';
  static const String _keyRewindToStartOnPrevious =
      'rewind_to_start_on_previous';
  static const String _keySampleStride = 'sample_stride';
  static const String _keyWaveformChunks = 'waveform_chunks';
  static const String geminiApiKeyStorageKey = 'gemini_api_key';
  static const String openRouterApiKeyStorageKey = 'openrouter_api_key';
  static const String doubaoApiKeyStorageKey = 'doubao_api_key';
  static const String deepseekApiKeyStorageKey = 'deepseek_api_key';
  static const String customProvidersStorageKey = 'custom_ai_providers_v1';
  static const String customProviderApiKeyStoragePrefix =
      CustomAiProviderProfile.apiKeyStorageKeyPrefix;
  static const String customProviderApiKeyStorageKey =
      'custom_provider_api_key';
  static const List<String> _apiKeyStorageKeys = [
    geminiApiKeyStorageKey,
    openRouterApiKeyStorageKey,
    doubaoApiKeyStorageKey,
    deepseekApiKeyStorageKey,
    customProviderApiKeyStorageKey,
  ];
  static const String customProviderBaseUrlStorageKey =
      'custom_provider_base_url';
  static const String customProviderNameStorageKey = 'custom_provider_name';
  static const String customProviderProtocolStorageKey =
      'custom_provider_protocol';
  static const String customProviderOpenAiAudioFormatStorageKey =
      'custom_provider_openai_audio_format';
  static const String customProviderGeminiAudioUploadModeStorageKey =
      'custom_provider_gemini_audio_upload_mode';
  static const String _keyLastFmScrobblingEnabled =
      'lastfm_scrobbling_enabled';
  static const String _keyLastFmScrobbleRemote = 'lastfm_scrobble_remote';
  static String _lastKnownCustomProviderName = '';
  static Map<String, CustomAiProviderProfile> _lastKnownCustomProviders = {};
  static const String _keyLyricsTranslationTargetLanguage =
      'lyrics_translation_target_language';
  static const String _keyShowLyricsTranslation = 'show_lyrics_translation';
  static const String _keyShowLyricsWordByWord = 'show_lyrics_word_by_word';
  static const String _keyLyricsSaveMethod = 'lyrics_save_method';
  static const String _keyLyricsStyle = 'lyrics_style';
  static const String _keyLyricsFontFamily = 'lyrics_font_family';
  static const String _keyLyricsLatinFontFamily = 'lyrics_latin_font_family';
  static const String _keyLyricsCjkFontFamily = 'lyrics_cjk_font_family';
  static const String _keyLyricsFontScale = 'lyrics_font_scale';
  static const String _keyLyricsFontScaleTraditional =
      'lyrics_font_scale_traditional';
  static const String _keyLyricsFontScaleApple = 'lyrics_font_scale_apple';
  static const String _keyLyricsFontScaleBaselineMigrated =
      'lyrics_font_scale_baseline_90_migrated';
  static const String _keyGenerationPrimaryProvider =
      'lyrics_generation_primary_provider';
  static const String _keyGenerationPrimaryModelId =
      'lyrics_generation_primary_model_id';
  static const String _keyGenerationPrimaryCustomProviderId =
      'lyrics_generation_primary_custom_provider_id';
  static const String _keyGenerationFallbackProvider =
      'lyrics_generation_fallback_provider';
  static const String _keyGenerationFallbackModelId =
      'lyrics_generation_fallback_model_id';
  static const String _keyGenerationFallbackCustomProviderId =
      'lyrics_generation_fallback_custom_provider_id';
  static const String _keyKaraokePrimaryProvider =
      'lyrics_karaoke_primary_provider';
  static const String _keyKaraokePrimaryModelId =
      'lyrics_karaoke_primary_model_id';
  static const String _keyKaraokePrimaryCustomProviderId =
      'lyrics_karaoke_primary_custom_provider_id';
  static const String _keyKaraokeFallbackProvider =
      'lyrics_karaoke_fallback_provider';
  static const String _keyKaraokeFallbackModelId =
      'lyrics_karaoke_fallback_model_id';
  static const String _keyKaraokeFallbackCustomProviderId =
      'lyrics_karaoke_fallback_custom_provider_id';
  static const String _keyTranslationPrimaryProvider =
      'lyrics_translation_primary_provider';
  static const String _keyTranslationPrimaryModelId =
      'lyrics_translation_primary_model_id';
  static const String _keyTranslationPrimaryCustomProviderId =
      'lyrics_translation_primary_custom_provider_id';
  static const String _keyTranslationFallbackProvider =
      'lyrics_translation_fallback_provider';
  static const String _keyTranslationFallbackModelId =
      'lyrics_translation_fallback_model_id';
  static const String _keyTranslationFallbackCustomProviderId =
      'lyrics_translation_fallback_custom_provider_id';
  static const String _keyPalettePrimaryProvider = 'palette_primary_provider';
  static const String _keyPalettePrimaryModelId = 'palette_primary_model_id';
  static const String _keyPalettePrimaryCustomProviderId =
      'palette_primary_custom_provider_id';
  static const String _keyAiPaletteEnabled = 'ai_palette_enabled';
  static const String _keyIgnoreNonRecommendedLyricsModelWarning =
      'ignore_non_recommended_lyrics_model_warning';
  static const String _legacyKeyLyricsAiProvider = 'lyrics_ai_provider';
  static const String _legacyKeyGeminiPrimaryModelId =
      'gemini_primary_model_id';
  static const String _legacyKeyGeminiFallbackModelId =
      'gemini_fallback_model_id';
  static const String _legacyKeyGeminiTranslationModelId =
      'gemini_translation_model_id';
  static const String acoustidApiKeyStorageKey = 'acoustid_api_key';
  static const String _keyShortcutBindings = 'shortcut_bindings';
  static const String _builtInAcoustidApiKey = 'raGXgwxqws';
  static const int defaultSampleStride = 1;
  static const double defaultLyricsFontScale = 1.0;
  static const double minLyricsFontScale = 0.5;
  static const double maxLyricsFontScale = 1.5;
  static const double lyricsFontScaleStep = 0.1;
  /// 歌词面板字号基准倍率（将原 90% 视为新的 100%，最小/最大值同步等比调整）。
  static const double lyricsFontScaleBaseMultiplier = 0.9;

  static const double defaultPlaybackBackgroundNormalOpacity = 0.20;
  static const double defaultPlaybackBackgroundLyricsOpacity = 0.30;
  static const double defaultPlaybackMeshBackgroundSpeed = 0.4;
  /// 「动态流变」（mesh_gradient 实现）的流速默认值。
  ///
  /// 与 [defaultPlaybackMeshBackgroundSpeed] 保持一致（都是 0.4）：两套实现的
  /// `speed` 语义不同（mesh_gradient 走 shader 的 totalSpeed，同数值下观感更
  /// 快），但对外只暴露一个「流速」概念，默认观感差异由实现内部消化。
  static const double defaultPlaybackMeshGradientSpeed = 0.4;
  /// 「动态流变 v2」（mesh_flow 实现）的暗色层不透明度默认值。默认不加暗色层，
  /// 网格本身已经有足够的明暗层次。
  static const double defaultPlaybackMeshBackgroundNormalOpacity = 0.0;
  /// 「动态流变」（mesh_gradient 实现）的暗色层不透明度默认值。
  ///
  /// v1 是纯色块流体渐变，本身偏亮且缺少明暗层次，默认压一层 0.15 的暗色层
  /// 托住前景文字；v2 用网格地形自带明暗，默认不压（0.0）。
  static const double defaultPlaybackMeshGradientNormalOpacity = 0.15;
  /// 「动态流变 v2」（mesh_flow 实现）的歌词模式暗色层不透明度默认值。
  static const double defaultPlaybackMeshBackgroundLyricsOpacity = 0.1;
  /// 「动态流变」（mesh_gradient 实现）的歌词模式暗色层不透明度默认值。
  static const double defaultPlaybackMeshGradientLyricsOpacity = 0.25;
  static const bool defaultPlaybackMeshBackgroundAutoDarkLayer = false;
  static const double defaultPlaybackBlurredArtworkBlurSigma = 30.0;
  static const double defaultPlaybackCustomImageBlurSigma = 0.0;

  // Ambient motion keys
  static const String _keyPlayingIndicatorAnimation =
      'playing_indicator_animation';
  static const String _keyMiniPlayerSpectrum = 'mini_player_spectrum';
  static const String _keyBlurEffectEnabled = 'blur_effect_enabled';
  static const String _keyLyricsBlurEffectEnabled =
      'lyrics_blur_effect_enabled';

  /// 毛玻璃与模糊效果默认值：仅在 Apple 平台（iOS / macOS）默认开启，其余平台默认关闭以保证流畅度。
  static bool get _defaultBlurEffectEnabled =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  /// 歌词面板非焦点行毛玻璃默认值：
  /// 在 Android 平台中，中低端机型默认关闭以减轻离屏 ImageFiltered 压力；其他机型默认开启。
  /// 在非 Android 平台上默认开启。
  static bool get _defaultLyricsBlurEffectEnabled {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return !DevicePerformanceHelper.isLowMidEndCached;
    }
    return true;
  }

  /// 常驻动效（正在播放图标动画 / 迷你播放器频谱）统一默认开启，不再按平台分档。
  /// 与 [_visualizerEnabledProperty] 按「移动端 / 桌面端」分档的默认口径彼此独立，
  /// 勿顺手把两处统一成同一组平台。
  /// 两个开关共用这一个默认值；用户显式关闭后会写入 prefs，重启仍保持关闭。
  static const bool _defaultAmbientMotionEnabled = true;

  // Visualizer styling keys
  static const String _keyVisualizerEnabled = 'visualizer_enabled';
  static const String _keyVisualizerStyle = 'visualizer_style';
  static const String _keyVisColor = 'visualizer_color';
  static const String _keyVisOpacity = 'visualizer_opacity';
  static const String _keyVisCapDropSpeed = 'visualizer_cap_drop_speed';
  static const String _keyVisGradient = 'visualizer_gradient_enabled';
  static const String _keyVisStartColor = 'visualizer_start_color';
  static const String _keyVisEndColor = 'visualizer_end_color';
  static const String _keyVisGradientStop1 = 'visualizer_gradient_stop_1';
  static const String _keyVisGradientStop2 = 'visualizer_gradient_stop_2';
  static const String _keyVisGradientTileMode = 'visualizer_gradient_tile_mode';
  static const String _keyVisualizerDynamicColor = 'visualizer_dynamic_color';
  static const String _keyVisualizerDynamicStartColor =
      'visualizer_dynamic_start_color';
  static const String _keyVisualizerDynamicEndColor =
      'visualizer_dynamic_end_color';
  static const String _keyPlaybackBackgroundType = 'playback_background_type';
  static const String _keyPlaybackRadialGradientEnabled =
      'playback_radial_gradient_enabled';
  static const String _keyPlaybackBackgroundColor = 'playback_background_color';
  static const String _keyPlaybackBackgroundCustomImagePath =
      'playback_background_custom_image_path';
  static const String _keyPlaybackBackgroundNormalOpacity =
      'playback_background_normal_opacity';
  static const String _keyPlaybackBackgroundLyricsOpacity =
      'playback_background_lyrics_opacity';
  static const String _keyPlaybackBlurredArtworkBlurSigma =
      'playback_blurred_artwork_blur_sigma';
  static const String _keyPlaybackCustomImageBlurSigma =
      'playback_custom_image_blur_sigma';
  static const String _keyPlaybackMeshBackgroundSpeed =
      'playback_mesh_background_speed';
  static const String _keyPlaybackMeshGradientSpeed =
      'playback_mesh_gradient_speed';
  static const String _keyPlaybackMeshBackgroundEdgeStyle =
      'playback_mesh_background_edge_style';
  static const String _keyPlaybackMeshBackgroundNormalOpacity =
      'playback_mesh_background_normal_opacity';
  static const String _keyPlaybackMeshGradientNormalOpacity =
      'playback_mesh_gradient_normal_opacity';
  static const String _keyPlaybackMeshBackgroundLyricsOpacity =
      'playback_mesh_background_lyrics_opacity';
  static const String _keyPlaybackMeshGradientLyricsOpacity =
      'playback_mesh_gradient_lyrics_opacity';
  static const String _keyPlaybackMeshBackgroundAutoDarkLayer =
      'playback_mesh_background_auto_dark_layer';
  static const String _keyPortraitFrequencyGroups =
      'visualizer_portrait_frequency_groups';
  static const String _keyLandscapeFrequencyGroups =
      'visualizer_landscape_frequency_groups';
  static const String _keyPortraitGap = 'visualizer_portrait_gap';
  static const String _keyLandscapeGap = 'visualizer_landscape_gap';
  static const String _keyProgressBarStyle = 'progress_bar_style';
  static const String _keyShowPlaybackAudioInfo = 'show_playback_audio_info';
  static const String _keyShowSongRating = 'show_song_rating';
  static const String _keyPlaybackCoverDisplayMode =
      'playback_cover_display_mode';
  static const String _keyShowPlaybackTopDragHandle =
      'show_playback_top_drag_handle';
  static const String _keyPlaybackStatusBarMode = 'playback_status_bar_mode';
  static const String _keyProxyMode = 'proxy_mode';
  static const String _keyProxyCustomHost = 'proxy_custom_host';
  static const String _keyProxyCustomPort = 'proxy_custom_port';
  static const String _keyProxyCustomBypass = 'proxy_custom_bypass';
  static const String defaultProxyCustomHost = '127.0.0.1';
  static const int defaultProxyCustomPort = 7890;
  static const String defaultProxyCustomBypass = 'localhost, 127.0.0.1, <local>';
  static const String _keyIsWaveformProgressBarEnabled =
      'waveform_progress_bar_enabled';
  static const String _keyWaveformLongPressSeekSpeed =
      'waveform_long_press_seek_speed';
  static const String _keyEnableWaveformLongPressSeek =
      'enable_waveform_long_press_seek';
  static const double defaultWaveformLongPressSeekSpeed = 2.0;
  static const double minWaveformLongPressSeekSpeed = 1.1;
  static const double maxWaveformLongPressSeekSpeed = 5.0;
  static const String _keyPlaybackSpeedLimit5x = 'playback_speed_limit_5x';
  static const String _keyEqualizerBandCount = 'equalizer_band_count';
  static const String _keyEqualizerEnabled = 'equalizer_enabled';
  static const String _keyEqualizerGains = 'equalizer_gains';
  static const String _keyEqualizerPreamp = 'equalizer_preamp';
  static const String _keyLoudnessNormEnabled = 'loudness_normalization_enabled';
  static const String _keyLoudnessNormMode = 'loudness_normalization_mode';
  static const String _keyLoudnessTargetLufs = 'loudness_target_lufs';
  static const String _keyLoudnessClippingProtection =
      'loudness_clipping_protection';
  static const String _keyLoudnessFallbackGainDb = 'loudness_fallback_gain_db';
  static const String _keyLoudnessMultithreadedAnalysis =
      'loudness_multithreaded_analysis';
  static const String _keyEqualizerBassBoost = 'equalizer_bass_boost';
  static const String _keySpatialAudioMode = 'spatial_audio_mode';
  static const String _keyCustomEqPresets = 'custom_eq_presets';
  static const String _keyShowDeveloperOptions = 'show_developer_options';
  static const String skipShortAudioScanEnabledStorageKey =
      'scan_skip_short_audio_enabled';
  static const String skipShortAudioScanMinimumDurationSecondsStorageKey =
      'scan_skip_short_audio_min_duration_seconds';
  static const int defaultSkipShortAudioScanMinimumDurationSeconds = 30;
  static const String _keyRandomRange = 'random_range';
  static const String _keyRandomMethod = 'random_method';
  static const String _keyTranscodeDefaultFormat =
      'transcode_default_output_format';
  static const String _keyTranscodeDefaultQualityTier =
      'transcode_default_quality_tier';

  static const String _keyRegularWindowWidth = 'regular_window_width';
  static const String _keyRegularWindowHeight = 'regular_window_height';
  static const String _keyRegularWindowMaximized = 'regular_window_maximized';
  static const String _keyRightQueueDrawerOpen = 'right_queue_drawer_open';
  static const String _keyRightQueueDrawerWidth = 'right_queue_drawer_width';
  static const String _keySidebarRailCustomWidth = 'sidebar_rail_custom_width';
  static const String _keySmallWindowWidth = 'small_window_width';
  static const String _keySmallWindowHeight = 'small_window_height';
  static const String _keySmallWindowBottomPanelMode =
      'small_window_bottom_panel_mode';
  static const String _keySmallWindowAlwaysOnTop = 'small_window_always_on_top';
  static const String _keyStandaloneQueueAlwaysOnTop =
      'standalone_queue_always_on_top';
  static const String _keySmallWindowQueueWidth = 'small_window_queue_width';
  static const String _keySmallWindowQueueHeight = 'small_window_queue_height';
  static const String _keyEnableDesktopLyrics = 'enable_desktop_lyrics';
  static const String _keyDesktopLyricsLocked = 'desktop_lyrics_locked';
  static const String _keyDesktopLyricsFontSize = 'desktop_lyrics_font_size';
  static const String _keyDesktopLyricsShowTranslation = 'desktop_lyrics_show_translation';
  static const String _keyDesktopLyricsShowBackground = 'desktop_lyrics_show_background';
  static const String _keyDesktopLyricsWindowX = 'desktop_lyrics_window_x';
  static const String _keyDesktopLyricsWindowY = 'desktop_lyrics_window_y';
  static const String _keyHasShownOnboarding = 'has_shown_onboarding';
  static const String _keyHasShownCoverTapLyricTip =
      'has_shown_cover_tap_lyric_tip';
  static const String _keyHasShownLyricsMenuTip = 'has_shown_lyrics_menu_tip';
  static const String _keyTagCompletionSaveToSourceFile =
      'tag_completion_save_to_source_file';
  static const String _keyLanSharingEnabled = 'lan_sharing_enabled';
  static const String _keyLanSharingFolderPath = 'lan_sharing_folder_path';
  static const String _keyAllowRemoteControl = 'allow_remote_control';
  static const String _keyOnlyAllowTrustedRemoteControl =
      'only_allow_trusted_remote_control';
  /// 旧版三档视图开关。仅用于 `folder_zoom_scale` 首次读取时的一次性迁移，
  /// 不再有写入方，也不要再引入读取方。
  static const String _keyFolderViewMode = 'folder_view_mode';
  static const String _keyFolderZoomScale = 'folder_zoom_scale';
  static const String _keyFolderHybridView = 'folder_hybrid_view';
  static const String _keyFolderHybridItemZoomScale =
      'folder_hybrid_item_zoom_scale';
  static const String _keyFolderHybridSongZoomScale =
      'folder_hybrid_song_zoom_scale';

  /// 目录页（含复用该记忆域的歌单页）的档位，默认落在最大档 `largeGrid`。
  ///
  /// 老版本落到 `mediumGrid`（每行多一列、封面偏小），实测大封面更好认。
  static const double defaultFolderZoomScale = kFolderZoomTierLargeGrid;

  /// 专辑页卡片的档位，与 `folder_zoom_scale` 分开记忆。
  ///
  /// 默认落在 `largeGrid`：横屏 6 列、竖屏 2 列，与改造前按宽度分档的观感最接近。
  static const String _keyAlbumZoomScale = 'album_zoom_scale';
  static const double defaultAlbumZoomScale = kFolderZoomTierLargeGrid;

  /// 艺术家页卡片的默认档位（关闭主从视图或竖屏时），与其它视图分开记忆。
  ///
  /// Android / iOS 默认落在 `mediumGrid`（网格视图·中）；桌面端默认落在 `largeGrid`（网格视图·大）。
  static const String _keyArtistZoomScale = 'artist_zoom_scale';
  static double get defaultArtistZoomScale =>
      (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)
          ? kFolderZoomTierMediumGrid
          : kFolderZoomTierLargeGrid;

  /// 播放队列页条目的档位，限制在列表4档。
  ///
  /// 默认落在 `standardList`：经典标准曲目列表高度。
  static const String _keyQueueZoomScale = 'queue_zoom_scale';
  static const double defaultQueueZoomScale = kFolderZoomTierStandardList;

  /// 歌曲列表视图的档位，与其它视图分开记忆。
  ///
  /// 默认落在 `standardList`：经典标准曲目列表高度。
  static const String _keySongZoomScale = 'song_zoom_scale';
  static const double defaultSongZoomScale = kFolderZoomTierStandardList;

  /// 洞察页专辑视图的档位，与专辑页、单曲列表分开记忆。
  static const String _keyInsightAlbumZoomScale = 'insight_album_zoom_scale';
  static const double defaultInsightAlbumZoomScale =
      kFolderZoomTierStandardList;

  /// 流派页卡片的档位，与其它视图分开记忆（默认无缩略图列表）。
  static const String _keyGenreZoomScale = 'genre_zoom_scale';
  static const double defaultGenreZoomScale = kFolderZoomTierMinimalList;

  /// 年份页卡片的档位，与其它视图分开记忆（默认无缩略图列表）。
  static const String _keyYearZoomScale = 'year_zoom_scale';
  static const double defaultYearZoomScale = kFolderZoomTierMinimalList;

  /// 宽屏/横屏下各分类页是否启用主从分栏视图（各自独立记忆，默认开启）。
  static const String _keyArtistMasterDetail = 'artist_master_detail';
  static const String _keyGenreMasterDetail = 'genre_master_detail';
  static const String _keyYearMasterDetail = 'year_master_detail';

  /// 远程媒体库各页面独立的缩放档位与主从视图开关。
  static const String _keyRemoteFolderZoomScale = 'remote_folder_zoom_scale';
  static const double defaultRemoteFolderZoomScale = kFolderZoomTierLargeGrid;

  static const String _keyRemoteAlbumZoomScale = 'remote_album_zoom_scale';
  static const double defaultRemoteAlbumZoomScale = kFolderZoomTierLargeGrid;

  static const String _keyRemoteArtistZoomScale = 'remote_artist_zoom_scale';
  static double get defaultRemoteArtistZoomScale => defaultArtistZoomScale;

  static const String _keyRemoteSongZoomScale = 'remote_song_zoom_scale';
  static const double defaultRemoteSongZoomScale = kFolderZoomTierStandardList;

  static const String _keyRemoteGenreZoomScale = 'remote_genre_zoom_scale';
  static const double defaultRemoteGenreZoomScale = kFolderZoomTierMinimalList;

  static const String _keyRemotePlaylistZoomScale = 'remote_playlist_zoom_scale';
  static const double defaultRemotePlaylistZoomScale = kFolderZoomTierLargeGrid;

  static const String _keyRemotePlaylistDetailZoomScale =
      'remote_playlist_detail_zoom_scale';
  static const double defaultRemotePlaylistDetailZoomScale =
      kFolderZoomTierLargeGrid;

  static const String _keyRemoteArtistMasterDetail =
      'remote_artist_master_detail';
  static const String _keyRemoteGenreMasterDetail =
      'remote_genre_master_detail';

  static const String _keyRemoteCacheMaxSizeBytes = 'remote_cache_max_size_bytes';
  static const int defaultRemoteCacheMaxSizeBytes = 2 * 1024 * 1024 * 1024; // 2 GB (0 = unlimited)
  static const String _keyRemotePrefetchCount = 'remote_prefetch_count';
  static const int defaultRemotePrefetchCount = 2;
  static const String _keyUiScale = 'ui_scale';
  static const double defaultUiScale = 1.0;
  static const double minUiScale = 0.8;
  static const double maxUiScale = 1.5;

  static const String _keyAlbumSortField = 'album_sort_field';
  static const String _keyAlbumSortAscending = 'album_sort_ascending';
  static const String _keyArtistSortField = 'artist_sort_field';
  static const String _keyArtistSortAscending = 'artist_sort_ascending';
  static const String _keyGenreSortField = 'genre_sort_field';
  static const String _keyGenreSortAscending = 'genre_sort_ascending';
  static const String _keyYearSortField = 'year_sort_field';
  static const String _keyYearSortAscending = 'year_sort_ascending';
  static const String _keyPlaylistSortField = 'playlist_sort_field';
  static const String _keyPlaylistSortAscending = 'playlist_sort_ascending';
  static const String _keyNavidromeAlbumSortType = 'navidrome_album_sort_type';
  static const String _keyNavidromeArtistSortField =
      'navidrome_artist_sort_field';
  static const String _keyNavidromeArtistSortAscending =
      'navidrome_artist_sort_ascending';
  static const String _keyNavidromeSongSortField = 'navidrome_song_sort_field';
  static const String _keyNavidromeSongSortAscending =
      'navidrome_song_sort_ascending';
  static const String _keyRemotePlaylistSortField =
      'remote_playlist_sort_field';
  static const String _keyRemotePlaylistSortAscending =
      'remote_playlist_sort_ascending';
  static const String _keyWebDavSortCriteria = 'webdav_sort_criteria';
  static const String _keyWebDavSortOrder = 'webdav_sort_order';
  static const String _keyRatedSongSortField = 'rated_song_sort_field';
  static const String _keyRatedSongSortAscending = 'rated_song_sort_ascending';
  static const String _keyMostPlayedItemType = 'most_played_item_type';
  static const String _keyRecentlyPlayedItemType = 'recently_played_item_type';
  static const String _keyRecentlyAddedItemType = 'recently_added_item_type';

  final SharedPreferences _prefs;
  bool _isUserInactive = false;
  Timer? _inactivityTimer;
  Map<String, ShortcutBinding> _shortcutBindings;

  // SettingProperty definitions for all configuration options
  late final _regularWindowWidthProperty = SettingProperty<double>(
    key: _keyRegularWindowWidth,
    defaultValue: 1280.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _regularWindowHeightProperty = SettingProperty<double>(
    key: _keyRegularWindowHeight,
    defaultValue: 720.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _regularWindowMaximizedProperty = SettingProperty<bool>(
    key: _keyRegularWindowMaximized,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _isRightQueueDrawerOpenProperty = SettingProperty<bool>(
    key: _keyRightQueueDrawerOpen,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _rightQueueDrawerWidthProperty = SettingProperty<double>(
    key: _keyRightQueueDrawerWidth,
    defaultValue: kDefaultRightQueueDrawerWidth,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _sidebarRailCustomWidthProperty = SettingProperty<double>(
    key: _keySidebarRailCustomWidth,
    defaultValue: kDefaultSidebarRailWidthExtended,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _hasShownOnboardingProperty = SettingProperty<bool>(
    key: _keyHasShownOnboarding,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _hasShownCoverTapLyricTipProperty = SettingProperty<bool>(
    key: _keyHasShownCoverTapLyricTip,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _hasShownLyricsMenuTipProperty = SettingProperty<bool>(
    key: _keyHasShownLyricsMenuTip,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _tagCompletionSaveToSourceFileProperty = SettingProperty<bool>(
    key: _keyTagCompletionSaveToSourceFile,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lanSharingEnabledProperty = SettingProperty<bool>(
    key: _keyLanSharingEnabled,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lanSharingFolderPathProperty = SettingProperty<String>(
    key: _keyLanSharingFolderPath,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _allowRemoteControlProperty = SettingProperty<bool>(
    key: _keyAllowRemoteControl,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _onlyAllowTrustedRemoteControlProperty = SettingProperty<bool>(
    key: _keyOnlyAllowTrustedRemoteControl,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _remoteCacheMaxSizeBytesProperty = SettingProperty<int>(
    key: _keyRemoteCacheMaxSizeBytes,
    defaultValue: defaultRemoteCacheMaxSizeBytes,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _remotePrefetchCountProperty = SettingProperty<int>(
    key: _keyRemotePrefetchCount,
    defaultValue: defaultRemotePrefetchCount,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _proxyModeProperty = SettingProperty<AppProxyMode>(
    key: _keyProxyMode,
    defaultValue: AppProxyMode.system,
    prefs: _prefs,
    onChanged: _syncProxyToManager,
    customRead: (prefs, key, def) =>
        AppProxyMode.fromString(prefs.getString(key)),
    customWrite: (prefs, key, val) => prefs.setString(key, val.id),
  );

  late final _proxyCustomHostProperty = SettingProperty<String>(
    key: _keyProxyCustomHost,
    defaultValue: defaultProxyCustomHost,
    prefs: _prefs,
    onChanged: _syncProxyToManager,
  );

  late final _proxyCustomPortProperty = SettingProperty<int>(
    key: _keyProxyCustomPort,
    defaultValue: defaultProxyCustomPort,
    prefs: _prefs,
    onChanged: _syncProxyToManager,
  );

  late final _proxyCustomBypassProperty = SettingProperty<String>(
    key: _keyProxyCustomBypass,
    defaultValue: defaultProxyCustomBypass,
    prefs: _prefs,
    onChanged: _syncProxyToManager,
  );

  void _syncProxyToManager() {
    AppProxyManager.instance.updateSettings(
      mode: proxyMode,
      customHost: proxyCustomHost,
      customPort: proxyCustomPort,
      customBypass: proxyCustomBypass,
    );
    notifyListeners();
  }

  late final _folderZoomScaleProperty = SettingProperty<double>(
    key: _keyFolderZoomScale,
    defaultValue: defaultFolderZoomScale,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) {
      final stored = prefs.getDouble(key);
      if (stored != null) {
        return snapFolderZoomScale(stored);
      }
      final legacyMode = FolderViewModeX.fromStorageValue(
        prefs.getString(_keyFolderViewMode),
        FolderViewMode.grid,
      );
      return switch (legacyMode) {
        FolderViewMode.list => kFolderZoomTierStandardList,
        FolderViewMode.hybrid || FolderViewMode.grid => defaultFolderZoomScale,
      };
    },
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, snapFolderZoomScale(val)),
  );

  late final _folderHybridViewProperty = SettingProperty<bool>(
    key: _keyFolderHybridView,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _folderHybridItemZoomScaleProperty = SettingProperty<double>(
    key: _keyFolderHybridItemZoomScale,
    defaultValue: kFolderZoomTierLargeGrid,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        snapFolderZoomScale(prefs.getDouble(key) ?? def),
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, snapFolderZoomScale(val)),
  );

  late final _folderHybridSongZoomScaleProperty = SettingProperty<double>(
    key: _keyFolderHybridSongZoomScale,
    defaultValue: kFolderZoomTierStandardList,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        snapFolderZoomScale(prefs.getDouble(key) ?? def),
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, snapFolderZoomScale(val)),
  );

  late final _albumZoomScaleProperty = SettingProperty<double>(
    key: _keyAlbumZoomScale,
    defaultValue: defaultAlbumZoomScale,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        LibraryZoomScope.album.clampZoomScale(prefs.getDouble(key) ?? def),
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, LibraryZoomScope.album.clampZoomScale(val)),
  );

  late final _artistZoomScaleProperty = SettingProperty<double>(
    key: _keyArtistZoomScale,
    defaultValue: defaultArtistZoomScale,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        snapFolderZoomScale(prefs.getDouble(key) ?? def),
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, snapFolderZoomScale(val)),
  );

  late final _queueZoomScaleProperty = SettingProperty<double>(
    key: _keyQueueZoomScale,
    defaultValue: defaultQueueZoomScale,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        LibraryZoomScope.queue.clampZoomScale(prefs.getDouble(key) ?? def),
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, LibraryZoomScope.queue.clampZoomScale(val)),
  );

  late final _songZoomScaleProperty = SettingProperty<double>(
    key: _keySongZoomScale,
    defaultValue: defaultSongZoomScale,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        snapFolderZoomScale(prefs.getDouble(key) ?? def),
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, snapFolderZoomScale(val)),
  );

  late final _insightAlbumZoomScaleProperty = SettingProperty<double>(
    key: _keyInsightAlbumZoomScale,
    defaultValue: defaultInsightAlbumZoomScale,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        LibraryZoomScope.insightAlbum.clampZoomScale(
          prefs.getDouble(key) ?? def,
        ),
    customWrite: (prefs, key, val) => prefs.setDouble(
      key,
      LibraryZoomScope.insightAlbum.clampZoomScale(val),
    ),
  );

  late final _genreZoomScaleProperty = SettingProperty<double>(
    key: _keyGenreZoomScale,
    defaultValue: defaultGenreZoomScale,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        snapFolderZoomScale(prefs.getDouble(key) ?? def),
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, snapFolderZoomScale(val)),
  );

  late final _yearZoomScaleProperty = SettingProperty<double>(
    key: _keyYearZoomScale,
    defaultValue: defaultYearZoomScale,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        snapFolderZoomScale(prefs.getDouble(key) ?? def),
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, snapFolderZoomScale(val)),
  );

  late final _artistMasterDetailProperty = SettingProperty<bool>(
    key: _keyArtistMasterDetail,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _genreMasterDetailProperty = SettingProperty<bool>(
    key: _keyGenreMasterDetail,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _yearMasterDetailProperty = SettingProperty<bool>(
    key: _keyYearMasterDetail,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _remoteFolderZoomScaleProperty = _createSnappedZoomScaleProperty(
    _keyRemoteFolderZoomScale,
    defaultRemoteFolderZoomScale,
  );

  late final _remoteAlbumZoomScaleProperty = _createSnappedZoomScaleProperty(
    _keyRemoteAlbumZoomScale,
    defaultRemoteAlbumZoomScale,
  );

  late final _remoteArtistZoomScaleProperty = _createSnappedZoomScaleProperty(
    _keyRemoteArtistZoomScale,
    defaultRemoteArtistZoomScale,
  );

  late final _remoteSongZoomScaleProperty = _createSnappedZoomScaleProperty(
    _keyRemoteSongZoomScale,
    defaultRemoteSongZoomScale,
  );

  late final _remoteGenreZoomScaleProperty = _createSnappedZoomScaleProperty(
    _keyRemoteGenreZoomScale,
    defaultRemoteGenreZoomScale,
  );

  late final _remotePlaylistZoomScaleProperty = _createSnappedZoomScaleProperty(
    _keyRemotePlaylistZoomScale,
    defaultRemotePlaylistZoomScale,
  );

  late final _remotePlaylistDetailZoomScaleProperty =
      _createSnappedZoomScaleProperty(
    _keyRemotePlaylistDetailZoomScale,
    defaultRemotePlaylistDetailZoomScale,
  );

  late final _remoteArtistMasterDetailProperty = SettingProperty<bool>(
    key: _keyRemoteArtistMasterDetail,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _remoteGenreMasterDetailProperty = SettingProperty<bool>(
    key: _keyRemoteGenreMasterDetail,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  SettingProperty<double> _createSnappedZoomScaleProperty(
    String key,
    double defaultValue,
  ) =>
      SettingProperty<double>(
        key: key,
        defaultValue: defaultValue,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, k, def) =>
            snapFolderZoomScale(prefs.getDouble(k) ?? def),
        customWrite: (prefs, k, val) =>
            prefs.setDouble(k, snapFolderZoomScale(val)),
      );

  late final _albumSortFieldProperty = SettingProperty<AlbumSortField>(
    key: _keyAlbumSortField,
    defaultValue: AlbumSortField.artist,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        AlbumSortFieldX.fromStorageValue(prefs.getString(key), def),
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  SettingProperty<SectionItemType> _createSectionItemTypeProperty(String key) =>
      SettingProperty<SectionItemType>(
        key: key,
        defaultValue: SectionItemType.songs,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, k, def) =>
            SectionItemType.values.asNameMap()[prefs.getString(k)] ?? def,
        customWrite: (prefs, k, val) => prefs.setString(k, val.name),
      );

  late final _mostPlayedItemTypeProperty =
      _createSectionItemTypeProperty(_keyMostPlayedItemType);
  late final _recentlyPlayedItemTypeProperty =
      _createSectionItemTypeProperty(_keyRecentlyPlayedItemType);
  late final _recentlyAddedItemTypeProperty =
      _createSectionItemTypeProperty(_keyRecentlyAddedItemType);

  late final _albumSortAscendingProperty = SettingProperty<bool>(
    key: _keyAlbumSortAscending,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _artistSortFieldProperty = SettingProperty<ArtistSortField>(
    key: _keyArtistSortField,
    defaultValue: ArtistSortField.artist,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        ArtistSortFieldX.fromStorageValue(prefs.getString(key), def),
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  late final _artistSortAscendingProperty = SettingProperty<bool>(
    key: _keyArtistSortAscending,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _genreSortFieldProperty = SettingProperty<GenreSortField>(
    key: _keyGenreSortField,
    defaultValue: GenreSortField.genre,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        GenreSortFieldX.fromStorageValue(prefs.getString(key), def),
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  late final _genreSortAscendingProperty = SettingProperty<bool>(
    key: _keyGenreSortAscending,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _yearSortFieldProperty = SettingProperty<YearSortField>(
    key: _keyYearSortField,
    defaultValue: YearSortField.year,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        YearSortFieldX.fromStorageValue(prefs.getString(key), def),
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  late final _yearSortAscendingProperty = SettingProperty<bool>(
    key: _keyYearSortAscending,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playlistSortFieldProperty = SettingProperty<PlaylistSortField>(
    key: _keyPlaylistSortField,
    defaultValue: PlaylistSortField.custom,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        PlaylistSortFieldX.fromStorageValue(prefs.getString(key), def),
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  late final _playlistSortAscendingProperty = SettingProperty<bool>(
    key: _keyPlaylistSortAscending,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _navidromeAlbumSortTypeProperty = SettingProperty<String>(
    key: _keyNavidromeAlbumSortType,
    defaultValue: 'alphabeticalByName',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _navidromeArtistSortFieldProperty = SettingProperty<String>(
    key: _keyNavidromeArtistSortField,
    defaultValue: 'name',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _navidromeArtistSortAscendingProperty = SettingProperty<bool>(
    key: _keyNavidromeArtistSortAscending,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  // 远程歌单列表页的排序偏好：只记「按哪个字段 + 升降序」，不记歌单顺序本身。
  // 服务端没有可写入的「歌单之间顺序」字段，所以这里不做影子顺序。
  late final _remotePlaylistSortFieldProperty = SettingProperty<String>(
    key: _keyRemotePlaylistSortField,
    defaultValue: 'serverOrder',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _remotePlaylistSortAscendingProperty = SettingProperty<bool>(
    key: _keyRemotePlaylistSortAscending,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _navidromeSongSortFieldProperty = SettingProperty<String>(
    key: _keyNavidromeSongSortField,
    defaultValue: 'title',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _navidromeSongSortAscendingProperty = SettingProperty<bool>(
    key: _keyNavidromeSongSortAscending,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _webDavSortCriteriaProperty = SettingProperty<SortCriteria>(
    key: _keyWebDavSortCriteria,
    defaultValue: SortCriteria.filename,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        SortCriteriaX.fromStorageValue(prefs.getString(key)),
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  late final _webDavSortOrderProperty = SettingProperty<SortOrder>(
    key: _keyWebDavSortOrder,
    defaultValue: SortOrder.ascending,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        SortOrderX.fromStorageValue(prefs.getString(key)),
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  late final _ratedSongSortFieldProperty = SettingProperty<RatedSongSortField>(
    key: _keyRatedSongSortField,
    defaultValue: RatedSongSortField.rating,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        RatedSongSortFieldX.fromStorageValue(prefs.getString(key), def),
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  late final _ratedSongSortAscendingProperty = SettingProperty<bool>(
    key: _keyRatedSongSortAscending,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _uiScaleProperty = SettingProperty<double>(
    key: _keyUiScale,
    defaultValue: defaultUiScale,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        (prefs.getDouble(key) ?? def).clamp(minUiScale, maxUiScale),
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, val.clamp(minUiScale, maxUiScale)),
  );

  late final _themeModeProperty = SettingProperty<ThemeMode>(
    key: _keyThemeMode,
    defaultValue: ThemeModeX.defaultForPlatform(),
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        ThemeModeX.fromStorageValue(prefs.getString(key), def),
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  late final SettingProperty<AppIconStyle> _iconStyleProperty =
      SettingProperty<AppIconStyle>(
    key: _keyIconStyle,
    defaultValue: AppIconStyleX.defaultForPlatform(),
    prefs: _prefs,
    onChanged: () {
      AppIcons.setUseDesktopIcons(_iconStyleProperty.value == AppIconStyle.desktop);
      notifyListeners();
    },
    customRead: (prefs, key, def) =>
        AppIconStyleX.fromStorageValue(prefs.getString(key), def),
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  late final _themeColorProperty = SettingProperty<Color>(
    key: _keyThemeColor,
    defaultValue: defaultAppThemeColor,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        Color(prefs.getInt(key) ?? def.toARGB32()),
    customWrite: (prefs, key, val) => prefs.setInt(key, val.toARGB32()),
  );

  late final SettingProperty<String> _localeProperty = SettingProperty<String>(
    key: _keyLocale,
    defaultValue: 'system',
    prefs: _prefs,
    onChanged: () {
      LocalizedText.overrideLanguageCode = _localeProperty.value;
      notifyListeners();
    },
  );

  late final _isImmersiveTabBarEnabledProperty = SettingProperty<bool>(
    key: _keyImmersiveTabBar,
    defaultValue:
        !(defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS),
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _collapseButtonsInLandscapeLyricsProperty = SettingProperty<bool>(
    key: _keyCollapseButtonsInLandscapeLyrics,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _expandPortraitLyricsControlsOnScrollProperty =
      SettingProperty<bool>(
    key: _keyExpandPortraitLyricsControlsOnScroll,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  /// 底部悬浮栏是否随列表滚动自动收起；关闭后悬浮栏始终完整展开
  late final _enableFloatingDockScrollCollapseProperty = SettingProperty<bool>(
    key: _keyFloatingDockScrollCollapse,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _topButtonsOrderProperty = SettingProperty<List<String>>(
    key: _keyTopButtonsOrder,
    defaultValue: defaultTopButtonsOrder,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) {
      final raw = prefs.getString(key);
      if (raw == null || raw.trim().isEmpty) return def;
      try {
        final List<dynamic> list = jsonDecode(raw);
        final result = list.map((e) => e.toString()).toList();
        if (result.length == 7) return result;
      } catch (e) {
        debugPrint('Failed to parse top_buttons_order: $e');
      }
      return def;
    },
    customWrite: (prefs, key, value) {
      prefs.setString(key, jsonEncode(value));
    },
  );

  late final _visibleLibraryTabsProperty = SettingProperty<List<String>>(
    key: _keyVisibleLibraryTabs,
    defaultValue: defaultVisibleLibraryTabs,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) {
      final list = prefs.getStringList(key);
      if (list != null) {
        final merged = List<String>.from(list);
        if (!merged.contains('genres')) {
          merged.add('genres');
        }
        if (!merged.contains('years')) {
          merged.add('years');
        }
        if (!merged.contains('search')) {
          merged.add('search');
        }
        return merged;
      }
      return def;
    },
    customWrite: (prefs, key, val) => prefs.setStringList(key, val),
  );

  late final _mainControlsLeftButtonProperty = SettingProperty<String>(
    key: _keyMainControlsLeftButton,
    defaultValue: defaultMainControlsLeftButton,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _mainControlsRightButtonProperty = SettingProperty<String>(
    key: _keyMainControlsRightButton,
    defaultValue: defaultMainControlsRightButton,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lyricsHeaderRightButtonProperty = SettingProperty<String>(
    key: _keyLyricsHeaderRightButton,
    defaultValue: defaultLyricsHeaderRightButton,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _openPlaybackOnDirectorySongTapProperty = SettingProperty<bool>(
    key: _keyOpenPlaybackOnDirectorySongTap,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _defaultToLyricsModeOnPlaybackOpenProperty = SettingProperty<bool>(
    key: _keyDefaultToLyricsModeOnPlaybackOpen,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _rewindToStartOnPreviousProperty = SettingProperty<bool>(
    key: _keyRewindToStartOnPrevious,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _windowsAutoRepairShortcutProperty = SettingProperty<bool>(
    key: _keyWindowsAutoRepairShortcut,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _enableSystemTrayProperty = SettingProperty<bool>(
    key: _keyEnableSystemTray,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _windowsAudioOutputModeProperty = SettingProperty<String>(
    key: _keyWindowsAudioOutputMode,
    defaultValue: 'shared',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _windowsAudioDeviceIdProperty = SettingProperty<String>(
    key: _keyWindowsAudioDeviceId,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _wasapiReleaseOnPauseProperty = SettingProperty<bool>(
    key: _keyWasapiReleaseOnPause,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _wasapiBitPerfectProperty = SettingProperty<bool>(
    key: _keyWasapiBitPerfect,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _hasUsedWasapiExclusiveProperty = SettingProperty<bool>(
    key: _keyHasUsedWasapiExclusive,
    defaultValue: false,
    prefs: _prefs,
  );

  late final _closeToTrayProperty = SettingProperty<bool>(
    key: _keyCloseToTray,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _closeWindowActionProperty = SettingProperty<CloseWindowAction>(
    key: _keyCloseWindowAction,
    defaultValue: CloseWindowAction.ask,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) {
      final val = prefs.getString(key);
      if (val != null) {
        return CloseWindowActionX.fromStorageValue(val);
      }
      if (prefs.containsKey(_keyCloseToTray)) {
        final legacyCloseToTray = prefs.getBool(_keyCloseToTray);
        if (legacyCloseToTray == false) {
          return CloseWindowAction.exit;
        }
      }
      return def;
    },
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  late final _waveformChunksProperty = SettingProperty<int>(
    key: _keyWaveformChunks,
    defaultValue: 100,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _sampleStrideProperty = SettingProperty<int>(
    key: _keySampleStride,
    defaultValue: defaultSampleStride,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lyricsTranslationTargetLanguageProperty = SettingProperty<String>(
    key: _keyLyricsTranslationTargetLanguage,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) {
      final value = LanguageCodeUtils.normalizeLanguageCode(
        prefs.getString(key),
      );
      return value.isEmpty ? def : value;
    },
    customWrite: (prefs, key, val) {
      final normalized = LanguageCodeUtils.normalizeLanguageCode(val);
      if (normalized.isEmpty) {
        prefs.remove(key);
      } else {
        prefs.setString(key, normalized);
      }
    },
  );

  late final _lyricsSaveMethodProperty = SettingProperty<String>(
    key: _keyLyricsSaveMethod,
    defaultValue: LyricsSaveMethod.original.name,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lyricsTimelineMaxHistoryCountProperty = SettingProperty<int>(
    key: _keyLyricsTimelineMaxHistoryCount,
    defaultValue: defaultLyricsTimelineMaxHistoryCount,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lyricsStyleProperty = SettingProperty<String>(
    key: _keyLyricsStyle,
    defaultValue: LyricsStyle.apple.name,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lyricsFontFamilyProperty = SettingProperty<String>(
    key: _keyLyricsFontFamily,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) {
      final value = prefs.getString(key);
      if (value != null && value.isNotEmpty) return value;
      final legacyCjk = prefs.getString(_keyLyricsCjkFontFamily);
      if (legacyCjk != null && legacyCjk.isNotEmpty) return legacyCjk;
      return def;
    },
  );

  late final _lyricsLatinFontFamilyProperty = SettingProperty<String>(
    key: _keyLyricsLatinFontFamily,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lyricsCjkFontFamilyProperty = SettingProperty<String>(
    key: _keyLyricsCjkFontFamily,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lyricsFontScaleTraditionalProperty = SettingProperty<double>(
    key: _keyLyricsFontScaleTraditional,
    defaultValue: defaultLyricsFontScale,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) {
      if (!prefs.containsKey(key) && prefs.containsKey(_keyLyricsFontScale)) {
        return _normalizeLyricsFontScale(
          prefs.getDouble(_keyLyricsFontScale) ?? def,
        );
      }
      return _normalizeLyricsFontScale(prefs.getDouble(key) ?? def);
    },
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, _normalizeLyricsFontScale(val)),
  );

  late final _lyricsFontScaleAppleProperty = SettingProperty<double>(
    key: _keyLyricsFontScaleApple,
    defaultValue: defaultLyricsFontScale,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) {
      if (!prefs.containsKey(key) && prefs.containsKey(_keyLyricsFontScale)) {
        return _normalizeLyricsFontScale(
          prefs.getDouble(_keyLyricsFontScale) ?? def,
        );
      }
      return _normalizeLyricsFontScale(prefs.getDouble(key) ?? def);
    },
    customWrite: (prefs, key, val) =>
        prefs.setDouble(key, _normalizeLyricsFontScale(val)),
  );

  late final _generationPrimaryProviderProperty =
      SettingProperty<LyricsAiProvider>(
        key: _keyGenerationPrimaryProvider,
        defaultValue: LyricsAiProvider.googleAiStudio,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, key, def) => _initialLyricsProvider(
          prefs,
          key: key,
          legacyKey: _legacyKeyLyricsAiProvider,
          defaultValue: def,
        ),
        customWrite: (prefs, key, val) =>
            prefs.setString(key, val.storageValue),
      );

  late final _generationPrimaryModelIdProperty = SettingProperty<String>(
    key: _keyGenerationPrimaryModelId,
    defaultValue: defaultGenerationPrimaryModelId,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => _initialModelId(
      prefs,
      key: key,
      legacyKey: _legacyKeyGeminiPrimaryModelId,
      defaultValue: def,
    ),
  );

  late final _generationFallbackProviderProperty =
      SettingProperty<LyricsAiProvider>(
        key: _keyGenerationFallbackProvider,
        defaultValue: LyricsAiProvider.googleAiStudio,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, key, def) => _initialLyricsProvider(
          prefs,
          key: key,
          legacyKey: _legacyKeyLyricsAiProvider,
          defaultValue: def,
        ),
        customWrite: (prefs, key, val) =>
            prefs.setString(key, val.storageValue),
      );

  late final _generationFallbackModelIdProperty = SettingProperty<String>(
    key: _keyGenerationFallbackModelId,
    defaultValue: defaultGenerationFallbackModelId,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => _initialModelId(
      prefs,
      key: key,
      legacyKey: _legacyKeyGeminiFallbackModelId,
      defaultValue: def,
    ),
  );

  late final _karaokePrimaryProviderProperty =
      SettingProperty<LyricsAiProvider>(
        key: _keyKaraokePrimaryProvider,
        defaultValue: LyricsAiProvider.googleAiStudio,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, key, def) => _initialLyricsProvider(
          prefs,
          key: key,
          legacyKey: _keyGenerationPrimaryProvider,
          defaultValue: def,
        ),
        customWrite: (prefs, key, val) =>
            prefs.setString(key, val.storageValue),
      );

  late final _karaokePrimaryModelIdProperty = SettingProperty<String>(
    key: _keyKaraokePrimaryModelId,
    defaultValue: defaultKaraokePrimaryModelId,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => _initialModelId(
      prefs,
      key: key,
      legacyKey: '',
      defaultValue: def,
    ),
  );

  late final _karaokeFallbackProviderProperty =
      SettingProperty<LyricsAiProvider>(
        key: _keyKaraokeFallbackProvider,
        defaultValue: LyricsAiProvider.googleAiStudio,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, key, def) => _initialLyricsProvider(
          prefs,
          key: key,
          legacyKey: _keyGenerationFallbackProvider,
          defaultValue: def,
        ),
        customWrite: (prefs, key, val) =>
            prefs.setString(key, val.storageValue),
      );

  late final _karaokeFallbackModelIdProperty = SettingProperty<String>(
    key: _keyKaraokeFallbackModelId,
    defaultValue: defaultKaraokeFallbackModelId,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => _initialModelId(
      prefs,
      key: key,
      legacyKey: '',
      defaultValue: def,
    ),
  );

  late final _translationPrimaryProviderProperty =
      SettingProperty<LyricsAiProvider>(
        key: _keyTranslationPrimaryProvider,
        defaultValue: LyricsAiProvider.googleAiStudio,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, key, def) => _initialLyricsProvider(
          prefs,
          key: key,
          legacyKey: _legacyKeyLyricsAiProvider,
          defaultValue: def,
        ),
        customWrite: (prefs, key, val) =>
            prefs.setString(key, val.storageValue),
      );

  late final _translationPrimaryModelIdProperty = SettingProperty<String>(
    key: _keyTranslationPrimaryModelId,
    defaultValue: defaultTranslationPrimaryModelId,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => _initialModelId(
      prefs,
      key: key,
      legacyKey: _legacyKeyGeminiTranslationModelId,
      defaultValue: def,
    ),
  );

  late final _translationFallbackProviderProperty =
      SettingProperty<LyricsAiProvider>(
        key: _keyTranslationFallbackProvider,
        defaultValue: LyricsAiProvider.googleAiStudio,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, key, def) => _initialLyricsProvider(
          prefs,
          key: key,
          legacyKey: _legacyKeyLyricsAiProvider,
          defaultValue: def,
        ),
        customWrite: (prefs, key, val) =>
            prefs.setString(key, val.storageValue),
      );

  late final _translationFallbackModelIdProperty = SettingProperty<String>(
    key: _keyTranslationFallbackModelId,
    defaultValue: defaultTranslationFallbackModelId,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => _initialModelId(
      prefs,
      key: key,
      legacyKey: _legacyKeyGeminiTranslationModelId,
      defaultValue: def,
      emptyUsesDefault: false,
    ),
  );

  late final _generationPrimaryCustomProviderIdProperty =
      SettingProperty<String>(
        key: _keyGenerationPrimaryCustomProviderId,
        defaultValue: '',
        prefs: _prefs,
        onChanged: notifyListeners,
      );

  late final _generationFallbackCustomProviderIdProperty =
      SettingProperty<String>(
        key: _keyGenerationFallbackCustomProviderId,
        defaultValue: '',
        prefs: _prefs,
        onChanged: notifyListeners,
      );

  late final _karaokePrimaryCustomProviderIdProperty = SettingProperty<String>(
    key: _keyKaraokePrimaryCustomProviderId,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _karaokeFallbackCustomProviderIdProperty = SettingProperty<String>(
    key: _keyKaraokeFallbackCustomProviderId,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _translationPrimaryCustomProviderIdProperty =
      SettingProperty<String>(
        key: _keyTranslationPrimaryCustomProviderId,
        defaultValue: '',
        prefs: _prefs,
        onChanged: notifyListeners,
      );

  late final _translationFallbackCustomProviderIdProperty =
      SettingProperty<String>(
        key: _keyTranslationFallbackCustomProviderId,
        defaultValue: '',
        prefs: _prefs,
        onChanged: notifyListeners,
      );

  late final _palettePrimaryProviderProperty =
      SettingProperty<LyricsAiProvider>(
        key: _keyPalettePrimaryProvider,
        defaultValue: LyricsAiProvider.googleAiStudio,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, key, def) => _initialLyricsProvider(
          prefs,
          key: key,
          legacyKey: _keyGenerationPrimaryProvider,
          defaultValue: def,
        ),
        customWrite: (prefs, key, val) =>
            prefs.setString(key, val.storageValue),
      );

  late final _palettePrimaryModelIdProperty = SettingProperty<String>(
    key: _keyPalettePrimaryModelId,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _palettePrimaryCustomProviderIdProperty =
      SettingProperty<String>(
        key: _keyPalettePrimaryCustomProviderId,
        defaultValue: '',
        prefs: _prefs,
        onChanged: notifyListeners,
      );

  late final _aiPaletteEnabledProperty = SettingProperty<bool>(
    key: _keyAiPaletteEnabled,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _ignoreNonRecommendedLyricsModelWarningProperty =
      SettingProperty<bool>(
    key: _keyIgnoreNonRecommendedLyricsModelWarning,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lastFmScrobblingEnabledProperty = SettingProperty<bool>(
    key: _keyLastFmScrobblingEnabled,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lastFmScrobbleRemoteProperty = SettingProperty<bool>(
    key: _keyLastFmScrobbleRemote,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _geminiApiKeyProperty = SettingProperty<String>(
    key: geminiApiKeyStorageKey,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => _readSecureApiKey(prefs, key, def),
    customWrite: _writeSecureApiKey,
  );

  late final _openRouterApiKeyProperty = SettingProperty<String>(
    key: openRouterApiKeyStorageKey,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => _readSecureApiKey(prefs, key, def),
    customWrite: _writeSecureApiKey,
  );

  late final _doubaoApiKeyProperty = SettingProperty<String>(
    key: doubaoApiKeyStorageKey,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => _readSecureApiKey(prefs, key, def),
    customWrite: _writeSecureApiKey,
  );

  late final _deepseekApiKeyProperty = SettingProperty<String>(
    key: deepseekApiKeyStorageKey,
    defaultValue: '',
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => _readSecureApiKey(prefs, key, def),
    customWrite: _writeSecureApiKey,
  );

  late final _playingIndicatorAnimationProperty = SettingProperty<bool>(
    key: _keyPlayingIndicatorAnimation,
    defaultValue: _defaultAmbientMotionEnabled,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _miniPlayerSpectrumProperty = SettingProperty<bool>(
    key: _keyMiniPlayerSpectrum,
    defaultValue: _defaultAmbientMotionEnabled,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _blurEffectEnabledProperty = SettingProperty<bool>(
    key: _keyBlurEffectEnabled,
    defaultValue: _defaultBlurEffectEnabled,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _lyricsBlurEffectEnabledProperty = SettingProperty<bool>(
    key: _keyLyricsBlurEffectEnabled,
    defaultValue: _defaultLyricsBlurEffectEnabled,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _visualizerEnabledProperty = SettingProperty<bool>(
    key: _keyVisualizerEnabled,
    defaultValue:
        !(defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS),
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _visualizerStyleProperty = SettingProperty<VisualizerStyle>(
    key: _keyVisualizerStyle,
    defaultValue: VisualizerStyle.bars,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        VisualizerStyleX.fromStorageValue(prefs.getString(key), def),
    customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
  );

  late final _visualizerColorProperty = SettingProperty<Color>(
    key: _keyVisColor,
    defaultValue: Colors.white,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => Color(prefs.getInt(key) ?? def.toARGB32()),
    customWrite: (prefs, key, val) => prefs.setInt(key, val.toARGB32()),
  );

  late final _visualizerOpacityProperty = SettingProperty<double>(
    key: _keyVisOpacity,
    defaultValue: 0.2,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _visualizerCapDropSpeedProperty = SettingProperty<double>(
    key: _keyVisCapDropSpeed,
    defaultValue: 0.20,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _isVisualizerGradientEnabledProperty = SettingProperty<bool>(
    key: _keyVisGradient,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _visualizerStartColorProperty = SettingProperty<Color>(
    key: _keyVisStartColor,
    defaultValue: Colors.blue,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => Color(prefs.getInt(key) ?? def.toARGB32()),
    customWrite: (prefs, key, val) => prefs.setInt(key, val.toARGB32()),
  );

  late final _visualizerEndColorProperty = SettingProperty<Color>(
    key: _keyVisEndColor,
    defaultValue: Colors.purple,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) => Color(prefs.getInt(key) ?? def.toARGB32()),
    customWrite: (prefs, key, val) => prefs.setInt(key, val.toARGB32()),
  );

  late final _visualizerGradientStop1Property = SettingProperty<double>(
    key: _keyVisGradientStop1,
    defaultValue: 0.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _visualizerGradientStop2Property = SettingProperty<double>(
    key: _keyVisGradientStop2,
    defaultValue: 1.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _visualizerGradientTileModeProperty = SettingProperty<int>(
    key: _keyVisGradientTileMode,
    defaultValue: TileMode.clamp.index,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _isVisualizerDynamicColorProperty = SettingProperty<bool>(
    key: _keyVisualizerDynamicColor,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _isVisualizerDynamicStartColorProperty = SettingProperty<bool>(
    key: _keyVisualizerDynamicStartColor,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _isVisualizerDynamicEndColorProperty = SettingProperty<bool>(
    key: _keyVisualizerDynamicEndColor,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackBackgroundTypeProperty = SettingProperty<int>(
    key: _keyPlaybackBackgroundType,
    defaultValue: 0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackRadialGradientEnabledProperty = SettingProperty<bool>(
    key: _keyPlaybackRadialGradientEnabled,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackBackgroundColorProperty = SettingProperty<int>(
    key: _keyPlaybackBackgroundColor,
    defaultValue: 0xFF1A1F2C,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackBackgroundCustomImagePathProperty =
      SettingProperty<String>(
        key: _keyPlaybackBackgroundCustomImagePath,
        defaultValue: '',
        prefs: _prefs,
        onChanged: notifyListeners,
      );

  late final _playbackBackgroundNormalOpacityProperty = SettingProperty<double>(
    key: _keyPlaybackBackgroundNormalOpacity,
    defaultValue: defaultPlaybackBackgroundNormalOpacity,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackBackgroundLyricsOpacityProperty = SettingProperty<double>(
    key: _keyPlaybackBackgroundLyricsOpacity,
    defaultValue: defaultPlaybackBackgroundLyricsOpacity,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackBlurredArtworkBlurSigmaProperty = SettingProperty<double>(
    key: _keyPlaybackBlurredArtworkBlurSigma,
    defaultValue: defaultPlaybackBlurredArtworkBlurSigma,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackCustomImageBlurSigmaProperty = SettingProperty<double>(
    key: _keyPlaybackCustomImageBlurSigma,
    defaultValue: defaultPlaybackCustomImageBlurSigma,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackMeshBackgroundSpeedProperty = SettingProperty<double>(
    key: _keyPlaybackMeshBackgroundSpeed,
    defaultValue: defaultPlaybackMeshBackgroundSpeed,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackMeshGradientSpeedProperty = SettingProperty<double>(
    key: _keyPlaybackMeshGradientSpeed,
    defaultValue: defaultPlaybackMeshGradientSpeed,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackMeshBackgroundEdgeStyleProperty = SettingProperty<int>(
    key: _keyPlaybackMeshBackgroundEdgeStyle,
    defaultValue: 0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackMeshBackgroundNormalOpacityProperty =
      SettingProperty<double>(
        key: _keyPlaybackMeshBackgroundNormalOpacity,
        defaultValue: defaultPlaybackMeshBackgroundNormalOpacity,
        prefs: _prefs,
        onChanged: notifyListeners,
      );

  late final _playbackMeshGradientNormalOpacityProperty =
      SettingProperty<double>(
        key: _keyPlaybackMeshGradientNormalOpacity,
        defaultValue: defaultPlaybackMeshGradientNormalOpacity,
        prefs: _prefs,
        onChanged: notifyListeners,
      );

  late final _playbackMeshBackgroundLyricsOpacityProperty =
      SettingProperty<double>(
        key: _keyPlaybackMeshBackgroundLyricsOpacity,
        defaultValue: defaultPlaybackMeshBackgroundLyricsOpacity,
        prefs: _prefs,
        onChanged: notifyListeners,
      );

  late final _playbackMeshGradientLyricsOpacityProperty =
      SettingProperty<double>(
        key: _keyPlaybackMeshGradientLyricsOpacity,
        defaultValue: defaultPlaybackMeshGradientLyricsOpacity,
        prefs: _prefs,
        onChanged: notifyListeners,
      );

  late final _playbackMeshBackgroundAutoDarkLayerProperty =
      SettingProperty<bool>(
        key: _keyPlaybackMeshBackgroundAutoDarkLayer,
        defaultValue: defaultPlaybackMeshBackgroundAutoDarkLayer,
        prefs: _prefs,
        onChanged: notifyListeners,
      );

  late final _portraitFrequencyGroupsProperty = SettingProperty<int>(
    key: _keyPortraitFrequencyGroups,
    defaultValue: 100,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _landscapeFrequencyGroupsProperty = SettingProperty<int>(
    key: _keyLandscapeFrequencyGroups,
    defaultValue: 172,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _portraitGapProperty = SettingProperty<double>(
    key: _keyPortraitGap,
    defaultValue: 1.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _landscapeGapProperty = SettingProperty<double>(
    key: _keyLandscapeGap,
    defaultValue: 2.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _progressBarStyleProperty = SettingProperty<ProgressBarStyle>(
    key: _keyProgressBarStyle,
    defaultValue: ProgressBarStyleX.defaultForPlatform(),
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) {
      final str = prefs.getString(key);
      final oldBool = prefs.getBool(_keyIsWaveformProgressBarEnabled);
      return ProgressBarStyleX.fromStorageValue(
        str,
        oldWaveformEnabled: oldBool,
        defaultValue: def,
      );
    },
    customWrite: (prefs, key, val) {
      prefs.setString(key, val.storageValue);
      prefs.setBool(
        _keyIsWaveformProgressBarEnabled,
        val != ProgressBarStyle.standard,
      );
    },
  );

  late final _showPlaybackAudioInfoProperty = SettingProperty<bool>(
    key: _keyShowPlaybackAudioInfo,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _showPlaybackTopDragHandleProperty = SettingProperty<bool>(
    key: _keyShowPlaybackTopDragHandle,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackStatusBarModeProperty =
      SettingProperty<PlaybackStatusBarMode>(
        key: _keyPlaybackStatusBarMode,
        defaultValue: PlaybackStatusBarMode.landscapeOnly,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, key, def) =>
            PlaybackStatusBarModeX.fromStorageValue(prefs.getString(key)),
        customWrite: (prefs, key, val) => prefs.setString(key, val.storageValue),
      );

  late final _showSongRatingProperty = SettingProperty<bool>(
    key: _keyShowSongRating,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackCoverDisplayModeProperty =
      SettingProperty<PlaybackCoverDisplayMode>(
        key: _keyPlaybackCoverDisplayMode,
        defaultValue: PlaybackCoverDisplayMode.contain,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, key, def) =>
            PlaybackCoverDisplayModeX.fromStorageValue(
              prefs.getString(key),
              defaultValue: def,
            ),
        customWrite: (prefs, key, val) {
          prefs.setString(key, val.storageValue);
        },
      );

  late final _isWaveformProgressBarEnabledProperty = SettingProperty<bool>(
    key: _keyIsWaveformProgressBarEnabled,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _waveformLongPressSeekSpeedProperty = SettingProperty<double>(
    key: _keyWaveformLongPressSeekSpeed,
    defaultValue: defaultWaveformLongPressSeekSpeed,
    prefs: _prefs,
    onChanged: notifyListeners,
    customWrite: (prefs, key, val) {
      prefs.setDouble(
        key,
        val.clamp(minWaveformLongPressSeekSpeed, maxWaveformLongPressSeekSpeed),
      );
    },
  );

  late final _enableWaveformLongPressSeekProperty = SettingProperty<bool>(
    key: _keyEnableWaveformLongPressSeek,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _playbackSpeedLimit5xProperty = SettingProperty<bool>(
    key: _keyPlaybackSpeedLimit5x,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _enableFadeEffectProperty = SettingProperty<bool>(
    key: _keyEnableFadeEffect,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _equalizerBandCountProperty = SettingProperty<int>(
    key: _keyEqualizerBandCount,
    defaultValue: 10,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _equalizerEnabledProperty = SettingProperty<bool>(
    key: _keyEqualizerEnabled,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _equalizerGainsProperty = SettingProperty<List<double>>(
    key: _keyEqualizerGains,
    defaultValue: const <double>[],
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) {
      final raw = prefs.getString(key);
      if (raw == null || raw.trim().isEmpty) return def;
      try {
        final List<dynamic> list = jsonDecode(raw);
        return list.map((e) => (e as num).toDouble()).toList();
      } catch (e) {
        debugPrint('Failed to parse equalizer_gains: $e');
      }
      return def;
    },
    customWrite: (prefs, key, value) {
      prefs.setString(key, jsonEncode(value));
    },
  );

  late final _equalizerPreampProperty = SettingProperty<double>(
    key: _keyEqualizerPreamp,
    defaultValue: 0.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _loudnessNormEnabledProperty = SettingProperty<bool>(
    key: _keyLoudnessNormEnabled,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _loudnessNormModeProperty = SettingProperty<String>(
    key: _keyLoudnessNormMode,
    defaultValue: 'track',
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _loudnessTargetLufsProperty = SettingProperty<double>(
    key: _keyLoudnessTargetLufs,
    defaultValue: -18.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _loudnessClippingProtectionProperty = SettingProperty<bool>(
    key: _keyLoudnessClippingProtection,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _loudnessFallbackGainDbProperty = SettingProperty<double>(
    key: _keyLoudnessFallbackGainDb,
    defaultValue: 0.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _loudnessMultithreadedAnalysisProperty = SettingProperty<bool>(
    key: _keyLoudnessMultithreadedAnalysis,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _equalizerBassBoostProperty = SettingProperty<double>(
    key: _keyEqualizerBassBoost,
    defaultValue: 0.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _spatialAudioModeProperty = SettingProperty<SpatialAudioMode>(
    key: _keySpatialAudioMode,
    defaultValue: SpatialAudioMode.off,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        SpatialAudioMode.fromStorage(prefs.getString(key)),
    customWrite: (prefs, key, value) =>
        prefs.setString(key, value.storageValue),
  );

  late final _customEqPresetsProperty = SettingProperty<List<EqPreset>>(
    key: _keyCustomEqPresets,
    defaultValue: const <EqPreset>[],
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) {
      final raw = prefs.getString(key);
      if (raw == null || raw.trim().isEmpty) return def;
      try {
        final List<dynamic> list = jsonDecode(raw);
        return list
            .map((e) => EqPreset.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (e) {
        debugPrint('Failed to parse custom_eq_presets: $e');
      }
      return def;
    },
    customWrite: (prefs, key, value) {
      final jsonList = value.map((e) => e.toJson()).toList();
      prefs.setString(key, jsonEncode(jsonList));
    },
  );

  late final _showDeveloperOptionsProperty = SettingProperty<bool>(
    key: _keyShowDeveloperOptions,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _skipShortAudioScanEnabledProperty = SettingProperty<bool>(
    key: skipShortAudioScanEnabledStorageKey,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _skipShortAudioScanMinimumDurationSecondsProperty =
      SettingProperty<int>(
        key: skipShortAudioScanMinimumDurationSecondsStorageKey,
        defaultValue: defaultSkipShortAudioScanMinimumDurationSeconds,
        prefs: _prefs,
        onChanged: notifyListeners,
        customWrite: (prefs, key, val) {
          prefs.setInt(key, val.clamp(1, 3600).toInt());
        },
      );

  late final _randomRangeProperty = SettingProperty<int>(
    key: _keyRandomRange,
    defaultValue: 0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _randomMethodProperty = SettingProperty<int>(
    key: _keyRandomMethod,
    defaultValue: 1, // Default to shuffle
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _transcodeDefaultFormatProperty = SettingProperty<AudioFormat>(
    key: _keyTranscodeDefaultFormat,
    defaultValue: AudioFormat.m4a,
    prefs: _prefs,
    onChanged: notifyListeners,
    customRead: (prefs, key, def) =>
        _audioFormatFromStorageValue(prefs.getString(key)),
    customWrite: (prefs, key, val) => prefs.setString(key, val.value),
  );

  late final _transcodeDefaultQualityTierProperty =
      SettingProperty<TranscodeQualityTier>(
        key: _keyTranscodeDefaultQualityTier,
        defaultValue: TranscodeQualityTier.medium,
        prefs: _prefs,
        onChanged: notifyListeners,
        customRead: (prefs, key, def) =>
            TranscodeQualityTierX.fromStorageValue(prefs.getString(key)),
        customWrite: (prefs, key, val) =>
            prefs.setString(key, val.storageValue),
      );

  late final _smallWindowWidthProperty = SettingProperty<double>(
    key: _keySmallWindowWidth,
    defaultValue: 360.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _smallWindowHeightProperty = SettingProperty<double>(
    key: _keySmallWindowHeight,
    defaultValue: 360.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _smallWindowBottomPanelModeProperty = SettingProperty<String>(
    key: _keySmallWindowBottomPanelMode,
    defaultValue: SmallWindowBottomPanelMode.collapsed.name,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _smallWindowAlwaysOnTopProperty = SettingProperty<bool>(
    key: _keySmallWindowAlwaysOnTop,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _standaloneQueueAlwaysOnTopProperty = SettingProperty<bool>(
    key: _keyStandaloneQueueAlwaysOnTop,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _smallWindowQueueWidthProperty = SettingProperty<double>(
    key: _keySmallWindowQueueWidth,
    defaultValue: 360.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _smallWindowQueueHeightProperty = SettingProperty<double>(
    key: _keySmallWindowQueueHeight,
    defaultValue: 600.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _enableDesktopLyricsProperty = SettingProperty<bool>(
    key: _keyEnableDesktopLyrics,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _desktopLyricsLockedProperty = SettingProperty<bool>(
    key: _keyDesktopLyricsLocked,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _desktopLyricsFontSizeProperty = SettingProperty<double>(
    key: _keyDesktopLyricsFontSize,
    defaultValue: 28.0,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _desktopLyricsShowTranslationProperty = SettingProperty<bool>(
    key: _keyDesktopLyricsShowTranslation,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _showLyricsTranslationProperty = SettingProperty<bool>(
    key: _keyShowLyricsTranslation,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _showLyricsWordByWordProperty = SettingProperty<bool>(
    key: _keyShowLyricsWordByWord,
    defaultValue: true,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  late final _desktopLyricsShowBackgroundProperty = SettingProperty<bool>(
    key: _keyDesktopLyricsShowBackground,
    defaultValue: false,
    prefs: _prefs,
    onChanged: notifyListeners,
  );

  static LyricsAiProvider _initialLyricsProvider(
    SharedPreferences prefs, {
    required String key,
    required String legacyKey,
    required LyricsAiProvider defaultValue,
  }) {
    final stored = prefs.getString(key);
    if (stored != null && stored.trim().isNotEmpty) {
      return LyricsAiProviderX.fromStorageValue(stored);
    }
    return LyricsAiProviderX.fromStorageValue(prefs.getString(legacyKey));
  }

  static String _initialModelId(
    SharedPreferences prefs, {
    required String key,
    required String legacyKey,
    required String defaultValue,
    bool emptyUsesDefault = true,
  }) {
    final normalized = prefs.getString(key)?.trim();
    if (normalized != null) {
      if (normalized.isEmpty && !emptyUsesDefault) {
        return '';
      }
      if (normalized.isNotEmpty) {
        return normalized;
      }
    }

    final legacy = prefs.getString(legacyKey)?.trim();
    if (legacy != null && legacy.isNotEmpty) {
      return legacy;
    }

    return emptyUsesDefault ? defaultValue : '';
  }

  String _readSecureApiKey(
    SharedPreferences prefs,
    String key,
    String defaultValue,
  ) {
    return _secureApiKeys[key] ??
        _secureStorage?.readSync(key: key) ??
        AppSecureStorage(prefs).readSync(key: key) ??
        defaultValue;
  }

  void _writeSecureApiKey(SharedPreferences prefs, String key, String value) {
    final normalized = value.trim();
    final storage = _secureStorage ?? AppSecureStorage(prefs);

    if (normalized.isEmpty) {
      _secureApiKeys.remove(key);
      unawaited(storage.delete(key: key).catchError((_) {}));
    } else {
      _secureApiKeys[key] = normalized;
      unawaited(
        storage.write(key: key, value: normalized).catchError((_) {}),
      );
    }
  }

  SettingsService(
    this._prefs, {
    AppSecureStorage? secureStorage,
    Map<String, String> secureApiKeys = const <String, String>{},
  }) : _secureStorage = secureStorage ?? AppSecureStorage(_prefs),
       _secureApiKeys = Map<String, String>.from(secureApiKeys),
       _shortcutBindings = _loadShortcutBindings(_prefs) {
    _customProviders = _loadAndMigrateCustomProviders();
    _syncLastKnownCustomProviders();
    _migrateLyricsFontScaleBaseline();
    LocalizedText.overrideLanguageCode =
        _prefs.getString(_keyLocale) ?? 'system';
    AppIcons.setUseDesktopIcons(iconStyle == AppIconStyle.desktop);
    _syncProxyToManager();
    LyricsTimelineRepository.globalMaxCountProvider =
        () => lyricsTimelineMaxHistoryCount;
  }

  final AppSecureStorage? _secureStorage;
  final Map<String, String> _secureApiKeys;
  late List<CustomAiProviderProfile> _customProviders;

  static List<Map<String, dynamic>> _decodeCustomProvidersMetadata(
    SharedPreferences prefs,
  ) {
    final raw = prefs.getString(customProvidersStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  void _syncLastKnownCustomProviders() {
    _lastKnownCustomProviders = {
      for (final profile in _customProviders) profile.id: profile,
    };
    _lastKnownCustomProviderName = _customProviders.isNotEmpty
        ? _customProviders.first.displayName(fallback: '')
        : '';
  }

  void _persistCustomProvidersMetadata() {
    final encoded = jsonEncode(
      _customProviders.map((p) => p.toMetadataJson()).toList(growable: false),
    );
    _prefs.setString(customProvidersStorageKey, encoded);
  }

  List<CustomAiProviderProfile> _loadAndMigrateCustomProviders() {
    final hasStoredList = _prefs.containsKey(customProvidersStorageKey);
    if (hasStoredList) {
      final list = <CustomAiProviderProfile>[];
      for (final json in _decodeCustomProvidersMetadata(_prefs)) {
        final id = json['id']?.toString().trim() ?? '';
        if (id.isEmpty) {
          continue;
        }
        final apiKey = _readSecureApiKey(
          _prefs,
          CustomAiProviderProfile.apiKeyStorageKeyFor(id),
          '',
        );
        list.add(
          CustomAiProviderProfile.fromMetadataJson(json, apiKey: apiKey),
        );
      }
      return list;
    }

    // Legacy single custom provider migration
    final legacyApiKey = _readSecureApiKey(
      _prefs,
      customProviderApiKeyStorageKey,
      '',
    ).trim();
    final legacyBaseUrl =
        _prefs.getString(customProviderBaseUrlStorageKey)?.trim() ?? '';
    final legacyName =
        _prefs.getString(customProviderNameStorageKey)?.trim() ?? '';
    final hasLegacy = legacyApiKey.isNotEmpty ||
        legacyBaseUrl.isNotEmpty ||
        legacyName.isNotEmpty;
    if (!hasLegacy) {
      return <CustomAiProviderProfile>[];
    }

    final migrated = CustomAiProviderProfile(
      id: CustomAiProviderProfile.legacyId,
      name: legacyName,
      baseUrl: legacyBaseUrl,
      apiKey: legacyApiKey,
      protocolOverride: CustomAiProtocolOverride.fromStorage(
        _prefs.getString(customProviderProtocolStorageKey),
      ),
      openAiAudioFormat: CustomOpenAiAudioFormat.fromStorage(
        _prefs.getString(customProviderOpenAiAudioFormatStorageKey),
      ),
      geminiAudioUploadMode: CustomGeminiAudioUploadMode.fromStorage(
        _prefs.getString(customProviderGeminiAudioUploadModeStorageKey),
      ),
    );

    final encoded = jsonEncode([migrated.toMetadataJson()]);
    _prefs.setString(customProvidersStorageKey, encoded);
    if (legacyApiKey.isNotEmpty) {
      _writeSecureApiKey(
        _prefs,
        CustomAiProviderProfile.apiKeyStorageKeyFor(migrated.id),
        legacyApiKey,
      );
    }

    // Bind any existing model slots pointing to custom provider without an ID.
    _bindLegacyCustomProviderId(
      _generationPrimaryProviderProperty,
      _keyGenerationPrimaryCustomProviderId,
    );
    _bindLegacyCustomProviderId(
      _generationFallbackProviderProperty,
      _keyGenerationFallbackCustomProviderId,
    );
    _bindLegacyCustomProviderId(
      _karaokePrimaryProviderProperty,
      _keyKaraokePrimaryCustomProviderId,
    );
    _bindLegacyCustomProviderId(
      _karaokeFallbackProviderProperty,
      _keyKaraokeFallbackCustomProviderId,
    );
    _bindLegacyCustomProviderId(
      _translationPrimaryProviderProperty,
      _keyTranslationPrimaryCustomProviderId,
    );
    _bindLegacyCustomProviderId(
      _translationFallbackProviderProperty,
      _keyTranslationFallbackCustomProviderId,
    );

    return <CustomAiProviderProfile>[migrated];
  }

  void _bindLegacyCustomProviderId(
    SettingProperty<LyricsAiProvider> providerProperty,
    String customProviderIdKey,
  ) {
    if (providerProperty.value == LyricsAiProvider.custom) {
      final existing = _prefs.getString(customProviderIdKey)?.trim() ?? '';
      if (existing.isEmpty) {
        _prefs.setString(customProviderIdKey, CustomAiProviderProfile.legacyId);
      }
    }
  }

  AppProxyMode get proxyMode => _proxyModeProperty.value;
  set proxyMode(AppProxyMode value) => _proxyModeProperty.value = value;

  String get proxyCustomHost => _proxyCustomHostProperty.value;
  set proxyCustomHost(String value) =>
      _proxyCustomHostProperty.value = value.trim();

  int get proxyCustomPort => _proxyCustomPortProperty.value;
  set proxyCustomPort(int value) => _proxyCustomPortProperty.value = value;

  String get proxyCustomBypass => _proxyCustomBypassProperty.value;
  set proxyCustomBypass(String value) =>
      _proxyCustomBypassProperty.value = value.trim();

  bool get hasShownOnboarding => _hasShownOnboardingProperty.value;
  set hasShownOnboarding(bool value) =>
      _hasShownOnboardingProperty.value = value;

  bool get hasShownCoverTapLyricTip => _hasShownCoverTapLyricTipProperty.value;
  set hasShownCoverTapLyricTip(bool value) =>
      _hasShownCoverTapLyricTipProperty.value = value;

  bool get hasShownLyricsMenuTip => _hasShownLyricsMenuTipProperty.value;
  set hasShownLyricsMenuTip(bool value) =>
      _hasShownLyricsMenuTipProperty.value = value;

  bool get tagCompletionSaveToSourceFile =>
      _tagCompletionSaveToSourceFileProperty.value;
  set tagCompletionSaveToSourceFile(bool value) =>
      _tagCompletionSaveToSourceFileProperty.value = value;

  bool get lanSharingEnabled => _lanSharingEnabledProperty.value;
  set lanSharingEnabled(bool value) => _lanSharingEnabledProperty.value = value;

  String get lanSharingFolderPath => _lanSharingFolderPathProperty.value;
  set lanSharingFolderPath(String value) =>
      _lanSharingFolderPathProperty.value = value;

  bool get hasLanSharingFolderPath => lanSharingFolderPath.trim().isNotEmpty;

  bool get allowRemoteControl => _allowRemoteControlProperty.value;
  set allowRemoteControl(bool value) =>
      _allowRemoteControlProperty.value = value;

  bool get onlyAllowTrustedRemoteControl =>
      _onlyAllowTrustedRemoteControlProperty.value;
  set onlyAllowTrustedRemoteControl(bool value) =>
      _onlyAllowTrustedRemoteControlProperty.value = value;

  int get remoteCacheMaxSizeBytes => _remoteCacheMaxSizeBytesProperty.value;
  set remoteCacheMaxSizeBytes(int value) =>
      _remoteCacheMaxSizeBytesProperty.value = value;

  int get remotePrefetchCount => _remotePrefetchCountProperty.value;
  set remotePrefetchCount(int value) =>
      _remotePrefetchCountProperty.value = value;

  ThemeMode get themeMode => _themeModeProperty.value;
  set themeMode(ThemeMode value) => _themeModeProperty.value = value;

  AppIconStyle get iconStyle => _iconStyleProperty.value;
  set iconStyle(AppIconStyle value) => _iconStyleProperty.value = value;

  Color get themeColor => _themeColorProperty.value;
  set themeColor(Color value) => _themeColorProperty.value = value;

  double get uiScale => _uiScaleProperty.value;
  set uiScale(double value) =>
      _uiScaleProperty.value = value.clamp(minUiScale, maxUiScale);

  String get appLocale => _localeProperty.value;
  set appLocale(String value) => _localeProperty.value = value;

  Locale? get effectiveLocale {
    final stored = appLocale;
    if (stored == 'system' || stored.isEmpty) {
      return null;
    }
    if (stored == 'zh_Hant') {
      return const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
    }
    return Locale(stored);
  }

  bool get isImmersiveTabBarEnabled => _isImmersiveTabBarEnabledProperty.value;
  set isImmersiveTabBarEnabled(bool value) =>
      _isImmersiveTabBarEnabledProperty.value = value;

  bool get collapseButtonsInLandscapeLyrics =>
      _collapseButtonsInLandscapeLyricsProperty.value;
  set collapseButtonsInLandscapeLyrics(bool value) =>
      _collapseButtonsInLandscapeLyricsProperty.value = value;

  bool get expandPortraitLyricsControlsOnScroll =>
      _expandPortraitLyricsControlsOnScrollProperty.value;
  set expandPortraitLyricsControlsOnScroll(bool value) =>
      _expandPortraitLyricsControlsOnScrollProperty.value = value;

  bool get enableFloatingDockScrollCollapse =>
      _enableFloatingDockScrollCollapseProperty.value;
  set enableFloatingDockScrollCollapse(bool value) =>
      _enableFloatingDockScrollCollapseProperty.value = value;

  List<String> get topButtonsOrder => _topButtonsOrderProperty.value;
  set topButtonsOrder(List<String> value) {
    _topButtonsOrderProperty.value = value;
  }

  List<String> get visibleLibraryTabs => _visibleLibraryTabsProperty.value;
  set visibleLibraryTabs(List<String> value) {
    _visibleLibraryTabsProperty.value = value;
  }

  bool isLibraryTabVisible(String id) => visibleLibraryTabs.contains(id);

  void toggleLibraryTabVisibility(String id) {
    final current = List<String>.from(visibleLibraryTabs);
    if (current.contains(id)) {
      current.remove(id);
    } else {
      current.add(id);
    }
    visibleLibraryTabs = current;
  }

  String get mainControlsLeftButton => _mainControlsLeftButtonProperty.value;
  set mainControlsLeftButton(String value) {
    _mainControlsLeftButtonProperty.value = value;
  }

  String get mainControlsRightButton => _mainControlsRightButtonProperty.value;
  set mainControlsRightButton(String value) {
    _mainControlsRightButtonProperty.value = value;
  }

  String get lyricsHeaderRightButton => _lyricsHeaderRightButtonProperty.value;
  set lyricsHeaderRightButton(String value) {
    _lyricsHeaderRightButtonProperty.value = value;
  }

  void resetPlaybackButtonsToDefault() {
    topButtonsOrder = List<String>.from(defaultTopButtonsOrder);
    mainControlsLeftButton = defaultMainControlsLeftButton;
    mainControlsRightButton = defaultMainControlsRightButton;
    lyricsHeaderRightButton = defaultLyricsHeaderRightButton;
  }

  bool get openPlaybackOnDirectorySongTap =>
      _openPlaybackOnDirectorySongTapProperty.value;
  set openPlaybackOnDirectorySongTap(bool value) =>
      _openPlaybackOnDirectorySongTapProperty.value = value;

  bool get defaultToLyricsModeOnPlaybackOpen =>
      _defaultToLyricsModeOnPlaybackOpenProperty.value;
  set defaultToLyricsModeOnPlaybackOpen(bool value) =>
      _defaultToLyricsModeOnPlaybackOpenProperty.value = value;

  bool get rewindToStartOnPrevious =>
      _rewindToStartOnPreviousProperty.value;
  set rewindToStartOnPrevious(bool value) =>
      _rewindToStartOnPreviousProperty.value = value;

  bool get windowsAutoRepairShortcut =>
      _windowsAutoRepairShortcutProperty.value;
  set windowsAutoRepairShortcut(bool value) =>
      _windowsAutoRepairShortcutProperty.value = value;

  bool get enableSystemTray => _enableSystemTrayProperty.value;
  set enableSystemTray(bool value) => _enableSystemTrayProperty.value = value;

  CloseWindowAction get closeWindowAction => _closeWindowActionProperty.value;
  set closeWindowAction(CloseWindowAction value) {
    _closeWindowActionProperty.value = value;
    _closeToTrayProperty.value = (value == CloseWindowAction.minimize);
  }

  bool get closeToTray => closeWindowAction == CloseWindowAction.minimize;
  set closeToTray(bool value) {
    closeWindowAction = value
        ? CloseWindowAction.minimize
        : CloseWindowAction.exit;
  }

  int get sampleStride => _sampleStrideProperty.value;
  set sampleStride(int value) => _sampleStrideProperty.value = value;

  int get waveformChunks => _waveformChunksProperty.value;
  set waveformChunks(int value) => _waveformChunksProperty.value = value;

  bool get isUserInactive => _isUserInactive;
  set isUserInactive(bool value) {
    if (_isUserInactive != value) {
      _isUserInactive = value;
      notifyListeners();
    }
    if (!value) {
      startInactivityTimer();
    }
  }

  String get lyricsTranslationTargetLanguageCode =>
      _lyricsTranslationTargetLanguageProperty.value;
  set lyricsTranslationTargetLanguageCode(String value) =>
      _lyricsTranslationTargetLanguageProperty.value = value;

  String get effectiveLyricsTranslationTargetLanguageCode {
    final stored = lyricsTranslationTargetLanguageCode.trim();
    if (stored.isNotEmpty) {
      return stored;
    }
    return LanguageCodeUtils.currentAppLanguageCode();
  }

  LyricsSaveMethod get lyricsSaveMethod {
    return LyricsSaveMethod.values.firstWhere(
      (method) => method.name == _lyricsSaveMethodProperty.value,
      orElse: () => LyricsSaveMethod.original,
    );
  }

  set lyricsSaveMethod(LyricsSaveMethod value) {
    _lyricsSaveMethodProperty.value = value.name;
  }

  int get lyricsTimelineMaxHistoryCount =>
      _lyricsTimelineMaxHistoryCountProperty.value.clamp(
        minLyricsTimelineHistoryCount,
        maxLyricsTimelineHistoryCount,
      );

  set lyricsTimelineMaxHistoryCount(int value) {
    _lyricsTimelineMaxHistoryCountProperty.value = value.clamp(
      minLyricsTimelineHistoryCount,
      maxLyricsTimelineHistoryCount,
    );
  }

  @Deprecated('Traditional lyrics style has been removed. Only apple style is supported.')
  LyricsStyle get lyricsStyle => LyricsStyle.apple;

  @Deprecated('Traditional lyrics style has been removed. Only apple style is supported.')
  set lyricsStyle(LyricsStyle value) {}

  String get lyricsFontFamily => _lyricsFontFamilyProperty.value;
  set lyricsFontFamily(String value) {
    final trimmed = value.trim();
    _lyricsFontFamilyProperty.value = trimmed;
    _lyricsLatinFontFamilyProperty.value = '';
    _lyricsCjkFontFamilyProperty.value = '';
  }

  String get lyricsLatinFontFamily => _lyricsLatinFontFamilyProperty.value;
  set lyricsLatinFontFamily(String value) {
    _lyricsLatinFontFamilyProperty.value = value.trim();
  }

  String get lyricsCjkFontFamily => _lyricsCjkFontFamilyProperty.value;
  set lyricsCjkFontFamily(String value) {
    _lyricsCjkFontFamilyProperty.value = value.trim();
  }

  double get lyricsFontScale => _lyricsFontScaleAppleProperty.value;
  set lyricsFontScale(double value) =>
      _lyricsFontScaleAppleProperty.value = value;

  double get lyricsFontScaleApple => lyricsFontScale;
  set lyricsFontScaleApple(double value) => lyricsFontScale = value;

  @Deprecated('Traditional lyrics style has been removed.')
  double get lyricsFontScaleTraditional => lyricsFontScale;
  @Deprecated('Traditional lyrics style has been removed.')
  set lyricsFontScaleTraditional(double value) => lyricsFontScale = value;

  LyricsAiProvider get lyricsAiProvider => generationPrimaryModel.provider;
  set lyricsAiProvider(LyricsAiProvider value) {
    generationPrimaryModel = generationPrimaryModel.copyWith(provider: value);
  }

  bool get isLyricsAiAutoSwitchEnabled => false;
  set isLyricsAiAutoSwitchEnabled(bool value) {}

  LyricsAiModelSelection _effectiveModelSelection(
    LyricsAiProvider provider,
    String modelId,
    String customProviderId,
  ) {
    final normalizedCustomId = customProviderId.trim();
    if (AppFeatures.aiCustomProviderOnly &&
        provider != LyricsAiProvider.custom) {
      return LyricsAiModelSelection(
        provider: LyricsAiProvider.custom,
        modelId: '',
        customProviderId:
            normalizedCustomId.isEmpty ? null : normalizedCustomId,
      );
    }
    return LyricsAiModelSelection(
      provider: provider,
      modelId: modelId,
      customProviderId: provider == LyricsAiProvider.custom &&
              normalizedCustomId.isNotEmpty
          ? normalizedCustomId
          : null,
    );
  }

  String _customIdForWrite(LyricsAiModelSelection value) {
    return value.provider == LyricsAiProvider.custom
        ? (value.customProviderId?.trim() ?? '')
        : '';
  }

  LyricsAiModelSelection get generationPrimaryModel => _effectiveModelSelection(
    _generationPrimaryProviderProperty.value,
    _generationPrimaryModelIdProperty.value,
    _generationPrimaryCustomProviderIdProperty.value,
  );
  set generationPrimaryModel(LyricsAiModelSelection value) {
    _generationPrimaryProviderProperty.value = value.provider;
    _generationPrimaryModelIdProperty.value = value.modelId.trim();
    _generationPrimaryCustomProviderIdProperty.value = _customIdForWrite(value);
  }

  LyricsAiModelSelection get generationFallbackModel => _effectiveModelSelection(
    _generationFallbackProviderProperty.value,
    _generationFallbackModelIdProperty.value,
    _generationFallbackCustomProviderIdProperty.value,
  );
  set generationFallbackModel(LyricsAiModelSelection value) {
    _generationFallbackProviderProperty.value = value.provider;
    _generationFallbackModelIdProperty.value = value.modelId.trim();
    _generationFallbackCustomProviderIdProperty.value = _customIdForWrite(value);
  }

  LyricsAiModelSelection get karaokePrimaryModel => _effectiveModelSelection(
    _karaokePrimaryProviderProperty.value,
    _karaokePrimaryModelIdProperty.value,
    _karaokePrimaryCustomProviderIdProperty.value,
  );
  set karaokePrimaryModel(LyricsAiModelSelection value) {
    _karaokePrimaryProviderProperty.value = value.provider;
    _karaokePrimaryModelIdProperty.value = value.modelId.trim();
    _karaokePrimaryCustomProviderIdProperty.value = _customIdForWrite(value);
  }

  LyricsAiModelSelection get karaokeFallbackModel => _effectiveModelSelection(
    _karaokeFallbackProviderProperty.value,
    _karaokeFallbackModelIdProperty.value,
    _karaokeFallbackCustomProviderIdProperty.value,
  );
  set karaokeFallbackModel(LyricsAiModelSelection value) {
    _karaokeFallbackProviderProperty.value = value.provider;
    _karaokeFallbackModelIdProperty.value = value.modelId.trim();
    _karaokeFallbackCustomProviderIdProperty.value = _customIdForWrite(value);
  }

  LyricsAiModelSelection get translationPrimaryModel => _effectiveModelSelection(
    _translationPrimaryProviderProperty.value,
    _translationPrimaryModelIdProperty.value,
    _translationPrimaryCustomProviderIdProperty.value,
  );
  set translationPrimaryModel(LyricsAiModelSelection value) {
    _translationPrimaryProviderProperty.value = value.provider;
    _translationPrimaryModelIdProperty.value = value.modelId.trim();
    _translationPrimaryCustomProviderIdProperty.value = _customIdForWrite(value);
  }

  LyricsAiModelSelection get translationFallbackModel => _effectiveModelSelection(
    _translationFallbackProviderProperty.value,
    _translationFallbackModelIdProperty.value,
    _translationFallbackCustomProviderIdProperty.value,
  );
  set translationFallbackModel(LyricsAiModelSelection value) {
    _translationFallbackProviderProperty.value = value.provider;
    _translationFallbackModelIdProperty.value = value.modelId.trim();
    _translationFallbackCustomProviderIdProperty.value = _customIdForWrite(value);
  }

  LyricsAiModelSelection get palettePrimaryModel => _effectiveModelSelection(
    _palettePrimaryProviderProperty.value,
    _palettePrimaryModelIdProperty.value,
    _palettePrimaryCustomProviderIdProperty.value,
  );
  set palettePrimaryModel(LyricsAiModelSelection value) {
    _palettePrimaryProviderProperty.value = value.provider;
    _palettePrimaryModelIdProperty.value = value.modelId.trim();
    _palettePrimaryCustomProviderIdProperty.value = _customIdForWrite(value);
  }

  bool get hasPaletteAiConfigured =>
      palettePrimaryModel.modelId.trim().isNotEmpty &&
      hasApiKeyForSelection(palettePrimaryModel);

  bool get aiPaletteEnabled => _aiPaletteEnabledProperty.value;
  set aiPaletteEnabled(bool value) {
    _aiPaletteEnabledProperty.value = value;
  }

  bool get ignoreNonRecommendedLyricsModelWarning =>
      _ignoreNonRecommendedLyricsModelWarningProperty.value;
  set ignoreNonRecommendedLyricsModelWarning(bool value) {
    _ignoreNonRecommendedLyricsModelWarningProperty.value = value;
  }

  bool get lastFmScrobblingEnabled => _lastFmScrobblingEnabledProperty.value;
  set lastFmScrobblingEnabled(bool value) {
    _lastFmScrobblingEnabledProperty.value = value;
  }

  /// 远程媒体库（Subsonic / Jellyfin / WebDAV / SMB）的曲目是否也上报。
  /// 若服务器端自己已经接了 Last.fm，同时开启会产生重复记录。
  bool get lastFmScrobbleRemote => _lastFmScrobbleRemoteProperty.value;
  set lastFmScrobbleRemote(bool value) {
    _lastFmScrobbleRemoteProperty.value = value;
  }

  String get geminiApiKey => _geminiApiKeyProperty.value;
  set geminiApiKey(String value) {
    _geminiApiKeyProperty.value = value;
    if (value.trim().isEmpty) {
      _cleanupModelSelectionsForProvider(LyricsAiProvider.googleAiStudio);
    } else {
      _setDefaultModelIfMissing(LyricsAiProvider.googleAiStudio);
    }
  }

  String get openRouterApiKey => _openRouterApiKeyProperty.value;
  set openRouterApiKey(String value) {
    _openRouterApiKeyProperty.value = value;
    if (value.trim().isEmpty) {
      _cleanupModelSelectionsForProvider(LyricsAiProvider.openRouter);
    } else {
      _setDefaultModelIfMissing(LyricsAiProvider.openRouter);
    }
  }

  String get doubaoApiKey => _doubaoApiKeyProperty.value;
  set doubaoApiKey(String value) {
    _doubaoApiKeyProperty.value = value;
    if (value.trim().isEmpty) {
      _cleanupModelSelectionsForProvider(LyricsAiProvider.doubao);
    } else {
      _setDefaultModelIfMissing(LyricsAiProvider.doubao);
    }
  }

  String get deepseekApiKey => _deepseekApiKeyProperty.value;
  set deepseekApiKey(String value) {
    _deepseekApiKeyProperty.value = value;
    if (value.trim().isEmpty) {
      _cleanupModelSelectionsForProvider(LyricsAiProvider.deepseek);
    } else {
      _setDefaultModelIfMissing(LyricsAiProvider.deepseek);
    }
  }

  List<CustomAiProviderProfile> get customProviders =>
      List<CustomAiProviderProfile>.unmodifiable(_customProviders);

  List<CustomAiProviderProfile> get configuredCustomProviders =>
      _customProviders.where((p) => p.isConfigured).toList(growable: false);

  CustomAiProviderProfile? customProviderById(String? id) {
    final normalized = id?.trim() ?? '';
    if (normalized.isEmpty) {
      return null;
    }
    for (final profile in _customProviders) {
      if (profile.id == normalized) {
        return profile;
      }
    }
    return null;
  }

  CustomAiProviderProfile? resolveCustomProvider(String? id) {
    final exact = customProviderById(id);
    if (exact != null) {
      return exact;
    }
    final configured = configuredCustomProviders;
    if (configured.isNotEmpty) {
      return configured.first;
    }
    return _customProviders.isNotEmpty ? _customProviders.first : null;
  }

  CustomAiProviderProfile upsertCustomProvider(CustomAiProviderProfile profile) {
    final normalizedId = profile.id.trim().isEmpty
        ? CustomAiProviderProfile.generateId()
        : profile.id.trim();
    final normalizedProfile = profile.copyWith(
      id: normalizedId,
      name: profile.name.trim(),
      baseUrl: profile.baseUrl.trim(),
      apiKey: profile.apiKey.trim(),
    );

    final index = _customProviders.indexWhere((p) => p.id == normalizedId);
    if (index >= 0) {
      _customProviders = [
        for (int i = 0; i < _customProviders.length; i++)
          i == index ? normalizedProfile : _customProviders[i],
      ];
    } else {
      _customProviders = [..._customProviders, normalizedProfile];
    }

    _persistCustomProvidersMetadata();
    _writeSecureApiKey(
      _prefs,
      CustomAiProviderProfile.apiKeyStorageKeyFor(normalizedId),
      normalizedProfile.apiKey,
    );
    _syncLastKnownCustomProviders();

    if (!normalizedProfile.isConfigured) {
      _cleanupModelSelectionsForCustomProvider(normalizedId);
    }
    notifyListeners();
    return normalizedProfile;
  }

  void removeCustomProvider(String id) {
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      return;
    }
    final before = _customProviders.length;
    _customProviders = _customProviders
        .where((p) => p.id != normalizedId)
        .toList(growable: true);
    if (_customProviders.length == before) {
      return;
    }

    _persistCustomProvidersMetadata();
    _writeSecureApiKey(
      _prefs,
      CustomAiProviderProfile.apiKeyStorageKeyFor(normalizedId),
      '',
    );
    _syncLastKnownCustomProviders();
    _cleanupModelSelectionsForCustomProvider(normalizedId);
    notifyListeners();
  }

  void _updateFirstCustomProvider(
    CustomAiProviderProfile Function(CustomAiProviderProfile current) update,
  ) {
    final current = _customProviders.isNotEmpty
        ? _customProviders.first
        : const CustomAiProviderProfile(
            id: CustomAiProviderProfile.legacyId,
          );
    final updated = update(current);
    if (updated.apiKey.trim().isEmpty &&
        updated.baseUrl.trim().isEmpty &&
        updated.name.trim().isEmpty) {
      if (_customProviders.isNotEmpty) {
        removeCustomProvider(current.id);
      }
      return;
    }
    upsertCustomProvider(updated);
  }

  String get customProviderApiKey =>
      _customProviders.isNotEmpty ? _customProviders.first.apiKey : '';
  set customProviderApiKey(String value) {
    _updateFirstCustomProvider((current) => current.copyWith(apiKey: value));
  }

  String get customProviderBaseUrl =>
      _customProviders.isNotEmpty ? _customProviders.first.baseUrl : '';
  set customProviderBaseUrl(String value) {
    _updateFirstCustomProvider((current) => current.copyWith(baseUrl: value));
  }

  String get customProviderName =>
      _customProviders.isNotEmpty ? _customProviders.first.name : '';
  set customProviderName(String value) {
    _updateFirstCustomProvider((current) => current.copyWith(name: value));
  }

  CustomAiProtocolOverride get customProviderProtocol =>
      _customProviders.isNotEmpty
          ? _customProviders.first.protocolOverride
          : CustomAiProtocolOverride.auto;
  set customProviderProtocol(CustomAiProtocolOverride value) {
    _updateFirstCustomProvider(
      (current) => current.copyWith(protocolOverride: value),
    );
  }

  CustomOpenAiAudioFormat get customProviderOpenAiAudioFormat =>
      _customProviders.isNotEmpty
          ? _customProviders.first.openAiAudioFormat
          : CustomOpenAiAudioFormat.file;
  set customProviderOpenAiAudioFormat(CustomOpenAiAudioFormat value) {
    _updateFirstCustomProvider(
      (current) => current.copyWith(openAiAudioFormat: value),
    );
  }

  CustomGeminiAudioUploadMode get customProviderGeminiAudioUploadMode =>
      _customProviders.isNotEmpty
          ? _customProviders.first.geminiAudioUploadMode
          : CustomGeminiAudioUploadMode.inlineData;
  set customProviderGeminiAudioUploadMode(CustomGeminiAudioUploadMode value) {
    _updateFirstCustomProvider(
      (current) => current.copyWith(geminiAudioUploadMode: value),
    );
  }

  bool _isModelSelectionNotSet(LyricsAiModelSelection selection) {
    return selection.modelId.trim().isEmpty ||
        !hasApiKeyForSelection(selection);
  }

  void _setDefaultModelIfMissing(LyricsAiProvider provider) {
    if (_isModelSelectionNotSet(generationPrimaryModel)) {
      final defaultModelId = switch (provider) {
        LyricsAiProvider.googleAiStudio => defaultGenerationPrimaryModelId,
        LyricsAiProvider.openRouter => defaultOpenRouterGenerationModelId,
        LyricsAiProvider.doubao => defaultDoubaoGenerationModelId,
        LyricsAiProvider.deepseek => '',
        LyricsAiProvider.custom => '',
      };
      if (defaultModelId.isNotEmpty) {
        generationPrimaryModel = LyricsAiModelSelection(
          provider: provider,
          modelId: defaultModelId,
        );
      }
    }

    if (_isModelSelectionNotSet(karaokePrimaryModel)) {
      final defaultModelId = switch (provider) {
        LyricsAiProvider.googleAiStudio => defaultKaraokePrimaryModelId,
        LyricsAiProvider.openRouter => defaultOpenRouterKaraokeModelId,
        LyricsAiProvider.doubao => defaultDoubaoKaraokeModelId,
        LyricsAiProvider.deepseek => '',
        LyricsAiProvider.custom => '',
      };
      if (defaultModelId.isNotEmpty) {
        karaokePrimaryModel = LyricsAiModelSelection(
          provider: provider,
          modelId: defaultModelId,
        );
      }
    }

    if (_isModelSelectionNotSet(translationPrimaryModel)) {
      final defaultModelId = switch (provider) {
        LyricsAiProvider.googleAiStudio => defaultTranslationPrimaryModelId,
        LyricsAiProvider.openRouter => defaultOpenRouterTranslationModelId,
        LyricsAiProvider.doubao => defaultDoubaoTranslationModelId,
        LyricsAiProvider.deepseek => defaultDeepSeekTranslationModelId,
        LyricsAiProvider.custom => '',
      };
      if (defaultModelId.isNotEmpty) {
        translationPrimaryModel = LyricsAiModelSelection(
          provider: provider,
          modelId: defaultModelId,
        );
      }
    }

    if (_isModelSelectionNotSet(palettePrimaryModel)) {
      final defaultModelId = switch (provider) {
        LyricsAiProvider.googleAiStudio => defaultPalettePrimaryModelId,
        LyricsAiProvider.openRouter => defaultOpenRouterPaletteModelId,
        LyricsAiProvider.doubao => defaultDoubaoPaletteModelId,
        LyricsAiProvider.deepseek => '',
        LyricsAiProvider.custom => '',
      };
      if (defaultModelId.isNotEmpty) {
        palettePrimaryModel = LyricsAiModelSelection(
          provider: provider,
          modelId: defaultModelId,
        );
      }
    }
  }

  void _cleanupModelSelectionsForCustomProvider(String customProviderId) {
    final fallbackSelection = _fallbackSelectionAfterRemoval(
      excludeCustomProviderId: customProviderId,
    );

    bool matches(LyricsAiModelSelection sel) =>
        sel.provider == LyricsAiProvider.custom &&
        sel.customProviderId == customProviderId;

    if (matches(generationPrimaryModel)) {
      generationPrimaryModel = fallbackSelection;
    }
    if (matches(generationFallbackModel)) {
      generationFallbackModel = fallbackSelection;
    }
    if (matches(karaokePrimaryModel)) {
      karaokePrimaryModel = fallbackSelection;
    }
    if (matches(karaokeFallbackModel)) {
      karaokeFallbackModel = fallbackSelection;
    }
    if (matches(translationPrimaryModel)) {
      translationPrimaryModel = fallbackSelection;
    }
    if (matches(translationFallbackModel)) {
      translationFallbackModel = fallbackSelection;
    }
    if (matches(palettePrimaryModel)) {
      palettePrimaryModel = fallbackSelection;
    }
  }

  LyricsAiModelSelection _fallbackSelectionAfterRemoval({
    LyricsAiProvider? excludeProvider,
    String? excludeCustomProviderId,
  }) {
    if (!AppFeatures.aiCustomProviderOnly) {
      for (final p in LyricsAiProvider.values) {
        if (p == LyricsAiProvider.custom || p == excludeProvider) continue;
        if (hasApiKeyForProvider(p)) {
          return LyricsAiModelSelection(provider: p, modelId: '');
        }
      }
    }
    for (final custom in configuredCustomProviders) {
      if (excludeProvider == LyricsAiProvider.custom) break;
      if (custom.id == excludeCustomProviderId) continue;
      return LyricsAiModelSelection(
        provider: LyricsAiProvider.custom,
        modelId: '',
        customProviderId: custom.id,
      );
    }
    return LyricsAiModelSelection(
      provider: AppFeatures.aiCustomProviderOnly
          ? LyricsAiProvider.custom
          : LyricsAiProvider.googleAiStudio,
      modelId: '',
    );
  }

  void _cleanupModelSelectionsForProvider(LyricsAiProvider provider) {
    final fallback = _fallbackSelectionAfterRemoval(excludeProvider: provider);

    if (generationPrimaryModel.provider == provider) {
      generationPrimaryModel = fallback;
    }
    if (generationFallbackModel.provider == provider) {
      generationFallbackModel = fallback;
    }
    if (karaokePrimaryModel.provider == provider) {
      karaokePrimaryModel = fallback;
    }
    if (karaokeFallbackModel.provider == provider) {
      karaokeFallbackModel = fallback;
    }
    if (translationPrimaryModel.provider == provider) {
      translationPrimaryModel = fallback;
    }
    if (translationFallbackModel.provider == provider) {
      translationFallbackModel = fallback;
    }
    if (palettePrimaryModel.provider == provider) {
      palettePrimaryModel = fallback;
    }
  }

  bool get hasCustomGoogleAiStudioApiKey => geminiApiKey.trim().isNotEmpty;
  bool get hasCustomOpenRouterApiKey => openRouterApiKey.trim().isNotEmpty;
  bool get hasCustomDoubaoApiKey => doubaoApiKey.trim().isNotEmpty;
  bool get hasCustomDeepSeekApiKey => deepseekApiKey.trim().isNotEmpty;
  bool get hasCustomProviderConfigured => configuredCustomProviders.isNotEmpty;
  bool get hasBothLyricsGenerationApiKeys =>
      geminiApiKey.trim().isNotEmpty &&
      openRouterApiKey.trim().isNotEmpty &&
      doubaoApiKey.trim().isNotEmpty;
  bool get canAutoSwitchLyricsProvider => false;
  bool get shouldAutoSwitchLyricsProvider => false;
  String get activeLyricsGenerationApiKey =>
      apiKeyForSelection(generationPrimaryModel);
  String get activeLyricsApiKey => activeLyricsGenerationApiKey;
  bool get hasActiveLyricsGenerationApiKey =>
      activeLyricsGenerationApiKey.trim().isNotEmpty;
  bool get hasActiveLyricsApiKey => hasActiveLyricsGenerationApiKey;
  String get activeGeminiTranslationApiKey => geminiApiKey;
  bool get hasGeminiTranslationApiKey => geminiApiKey.trim().isNotEmpty;

  String get geminiPrimaryModelId => generationPrimaryModel.modelId;
  set geminiPrimaryModelId(String value) {
    generationPrimaryModel = generationPrimaryModel.copyWith(modelId: value);
  }

  String get geminiFallbackModelId => generationFallbackModel.modelId;
  set geminiFallbackModelId(String value) {
    generationFallbackModel = generationFallbackModel.copyWith(modelId: value);
  }

  String get geminiTranslationModelId => translationPrimaryModel.modelId;
  set geminiTranslationModelId(String value) {
    translationPrimaryModel = translationPrimaryModel.copyWith(modelId: value);
  }

  String apiKeyForSelection(LyricsAiModelSelection selection) {
    if (selection.provider == LyricsAiProvider.custom) {
      final profile = resolveCustomProvider(selection.customProviderId);
      if (profile == null || !profile.isConfigured) {
        return '';
      }
      return profile.apiKey;
    }
    return apiKeyForProvider(selection.provider);
  }

  bool hasApiKeyForSelection(LyricsAiModelSelection selection) {
    return apiKeyForSelection(selection).trim().isNotEmpty;
  }

  String apiKeyForProvider(LyricsAiProvider provider) {
    return switch (provider) {
      LyricsAiProvider.googleAiStudio => geminiApiKey,
      LyricsAiProvider.openRouter => openRouterApiKey,
      LyricsAiProvider.doubao => doubaoApiKey,
      LyricsAiProvider.deepseek => deepseekApiKey,
      LyricsAiProvider.custom =>
        configuredCustomProviders.isNotEmpty
            ? configuredCustomProviders.first.apiKey
            : '',
    };
  }

  bool hasApiKeyForProvider(LyricsAiProvider provider) {
    if (provider == LyricsAiProvider.custom) {
      return configuredCustomProviders.isNotEmpty;
    }
    return apiKeyForProvider(provider).trim().isNotEmpty;
  }

  List<LyricsAiProvider> get availableLyricsModelProviders {
    final providers = AppFeatures.aiCustomProviderOnly
        ? const [LyricsAiProvider.custom]
        : LyricsAiProvider.values;
    return providers
        .where(hasApiKeyForProvider)
        .toList(growable: false);
  }

  bool get hasAnyLyricsModelProvider =>
      availableLyricsModelProviders.isNotEmpty;

  bool get hasCustomAcoustidApiKey =>
      _prefs.containsKey(acoustidApiKeyStorageKey);
  ShortcutBinding shortcutBinding(AppShortcutAction action) {
    return _shortcutBindings[action.storageKey] ?? action.defaultBinding;
  }

  Map<AppShortcutAction, ShortcutBinding> get shortcutBindings {
    return {
      for (final action in AppShortcutAction.values)
        action: shortcutBinding(action),
    };
  }

  static String lyricsModelDisplayName(String modelId) {
    final trimmed = modelId.trim();
    if (trimmed.isEmpty) {
      return _l10n().noModelSelected;
    }

    final normalized = trimmed.startsWith('google/')
        ? trimmed.substring('google/'.length)
        : trimmed;
    return normalized
        .split('-')
        .map((word) {
          if (word.isEmpty) return '';
          return word[0].toUpperCase() + word.substring(1);
        })
        .join(' ');
  }

  static String lyricsModelSelectionLabel(LyricsAiModelSelection selection) {
    final modelName = lyricsModelDisplayName(selection.modelId);
    if (selection.modelId.trim().isEmpty) {
      return modelName;
    }
    final String providerName;
    if (selection.provider == LyricsAiProvider.custom) {
      final customId = selection.customProviderId?.trim() ?? '';
      final profile = customId.isNotEmpty
          ? _lastKnownCustomProviders[customId]
          : (_lastKnownCustomProviders.values.isNotEmpty
                ? _lastKnownCustomProviders.values.first
                : null);
      providerName = profile != null
          ? profile.displayName(fallback: _l10n().custom)
          : selection.provider.displayName;
    } else {
      providerName = selection.provider.displayName;
    }
    return '$providerName · $modelName';
  }

  String get acoustidApiKey {
    final stored = _prefs.getString(acoustidApiKeyStorageKey)?.trim();
    if (stored != null && stored.isNotEmpty) {
      return stored;
    }
    return _builtInAcoustidApiKey;
  }

  /// 列表 / 队列里的「正在播放」图标是否随 FFT 跳动。
  /// 关闭后显示静态播放状态图标，且不订阅 FFT 流、不启动兜底 Ticker。
  bool get isPlayingIndicatorAnimationEnabled =>
      _playingIndicatorAnimationProperty.value;
  set isPlayingIndicatorAnimationEnabled(bool value) =>
      _playingIndicatorAnimationProperty.value = value;

  /// 底部 dock 迷你播放器背景频谱是否出帧。
  /// 关闭后 dock 不构建频谱层；播放页内的 MiniPlayerCard 不受此项影响。
  bool get isMiniPlayerSpectrumEnabled => _miniPlayerSpectrumProperty.value;
  set isMiniPlayerSpectrumEnabled(bool value) =>
      _miniPlayerSpectrumProperty.value = value;

  /// 全局毛玻璃与模糊效果是否开启。
  /// 除 Apple 平台（iOS / macOS）默认开启外，其余平台默认关闭以降低 GPU saveLayer 开销。
  bool get isBlurEffectEnabled => _blurEffectEnabledProperty.value;
  set isBlurEffectEnabled(bool value) =>
      _blurEffectEnabledProperty.value = value;

  /// 歌词面板非焦点行毛玻璃模糊效果是否开启。
  /// 在 Android 上中低端机型默认关闭，其余机型默认开启。
  bool get isLyricsBlurEffectEnabled => _lyricsBlurEffectEnabledProperty.value;
  set isLyricsBlurEffectEnabled(bool value) =>
      _lyricsBlurEffectEnabledProperty.value = value;

  bool get isVisualizerEnabled => _visualizerEnabledProperty.value;
  set isVisualizerEnabled(bool value) =>
      _visualizerEnabledProperty.value = value;

  VisualizerStyle get visualizerStyle => _visualizerStyleProperty.value;
  set visualizerStyle(VisualizerStyle value) =>
      _visualizerStyleProperty.value = value;

  Color get visualizerColor => _visualizerColorProperty.value;
  set visualizerColor(Color value) => _visualizerColorProperty.value = value;

  double getVisualizerOpacityForStyle(VisualizerStyle style) {
    final key = 'visualizer_opacity_${style.name}';
    final stored = _prefs.getDouble(key);
    if (stored != null) return stored;
    return style.defaultOpacity;
  }

  void setVisualizerOpacityForStyle(VisualizerStyle style, double value) {
    final key = 'visualizer_opacity_${style.name}';
    _prefs.setDouble(key, value);
    notifyListeners();
  }

  double get visualizerOpacity => getVisualizerOpacityForStyle(visualizerStyle);
  set visualizerOpacity(double value) =>
      setVisualizerOpacityForStyle(visualizerStyle, value);

  double get visualizerCapDropSpeed => _visualizerCapDropSpeedProperty.value;
  set visualizerCapDropSpeed(double value) =>
      _visualizerCapDropSpeedProperty.value = value;

  bool get isVisualizerGradientEnabled =>
      _isVisualizerGradientEnabledProperty.value;
  set isVisualizerGradientEnabled(bool value) =>
      _isVisualizerGradientEnabledProperty.value = value;

  Color get visualizerStartColor => _visualizerStartColorProperty.value;
  set visualizerStartColor(Color value) =>
      _visualizerStartColorProperty.value = value;

  Color get visualizerEndColor => _visualizerEndColorProperty.value;
  set visualizerEndColor(Color value) =>
      _visualizerEndColorProperty.value = value;

  double get visualizerGradientStop1 => _visualizerGradientStop1Property.value;
  set visualizerGradientStop1(double value) =>
      _visualizerGradientStop1Property.value = value;

  double get visualizerGradientStop2 => _visualizerGradientStop2Property.value;
  set visualizerGradientStop2(double value) =>
      _visualizerGradientStop2Property.value = value;

  int get visualizerGradientTileMode =>
      _visualizerGradientTileModeProperty.value;
  set visualizerGradientTileMode(int value) =>
      _visualizerGradientTileModeProperty.value = value;

  bool get isVisualizerDynamicColor => _isVisualizerDynamicColorProperty.value;
  set isVisualizerDynamicColor(bool value) =>
      _isVisualizerDynamicColorProperty.value = value;

  bool get isVisualizerDynamicStartColor =>
      _isVisualizerDynamicStartColorProperty.value;
  set isVisualizerDynamicStartColor(bool value) =>
      _isVisualizerDynamicStartColorProperty.value = value;

  bool get isVisualizerDynamicEndColor =>
      _isVisualizerDynamicEndColorProperty.value;
  set isVisualizerDynamicEndColor(bool value) =>
      _isVisualizerDynamicEndColorProperty.value = value;

  int get playbackBackgroundType => _playbackBackgroundTypeProperty.value;
  set playbackBackgroundType(int value) =>
      _playbackBackgroundTypeProperty.value = value;

  bool get playbackRadialGradientEnabled =>
      _playbackRadialGradientEnabledProperty.value;
  set playbackRadialGradientEnabled(bool value) =>
      _playbackRadialGradientEnabledProperty.value = value;

  int get playbackBackgroundColor => _playbackBackgroundColorProperty.value;
  set playbackBackgroundColor(int value) =>
      _playbackBackgroundColorProperty.value = value;

  String get playbackBackgroundCustomImagePath {
    final raw = _playbackBackgroundCustomImagePathProperty.value;
    if (raw.isNotEmpty && (Platform.isIOS || Platform.isMacOS)) {
      return ScannerPathUtils.resolveIosSandboxPath(raw);
    }
    return raw;
  }
  set playbackBackgroundCustomImagePath(String value) =>
      _playbackBackgroundCustomImagePathProperty.value = value;

  double get playbackBackgroundNormalOpacity =>
      _playbackBackgroundNormalOpacityProperty.value;
  set playbackBackgroundNormalOpacity(double value) =>
      _playbackBackgroundNormalOpacityProperty.value = value;

  double get playbackBackgroundLyricsOpacity =>
      _playbackBackgroundLyricsOpacityProperty.value;
  set playbackBackgroundLyricsOpacity(double value) =>
      _playbackBackgroundLyricsOpacityProperty.value = value;

  double get playbackBlurredArtworkBlurSigma =>
      _playbackBlurredArtworkBlurSigmaProperty.value;
  set playbackBlurredArtworkBlurSigma(double value) =>
      _playbackBlurredArtworkBlurSigmaProperty.value = value;

  double get playbackCustomImageBlurSigma =>
      _playbackCustomImageBlurSigmaProperty.value;
  set playbackCustomImageBlurSigma(double value) =>
      _playbackCustomImageBlurSigmaProperty.value = value;

  double get playbackMeshBackgroundSpeed =>
      _playbackMeshBackgroundSpeedProperty.value;
  set playbackMeshBackgroundSpeed(double value) =>
      _playbackMeshBackgroundSpeedProperty.value = value;

  int get playbackMeshBackgroundEdgeStyle =>
      _playbackMeshBackgroundEdgeStyleProperty.value;
  set playbackMeshBackgroundEdgeStyle(int value) =>
      _playbackMeshBackgroundEdgeStyleProperty.value = value;

  /// 「动态流变」（mesh_gradient 实现）的流速。
  double get playbackMeshGradientSpeed =>
      _playbackMeshGradientSpeedProperty.value;
  set playbackMeshGradientSpeed(double value) =>
      _playbackMeshGradientSpeedProperty.value = value;

  double get playbackMeshBackgroundNormalOpacity =>
      _playbackMeshBackgroundNormalOpacityProperty.value;
  set playbackMeshBackgroundNormalOpacity(double value) =>
      _playbackMeshBackgroundNormalOpacityProperty.value = value;

  /// 「动态流变」（mesh_gradient 实现）的暗色层不透明度。
  double get playbackMeshGradientNormalOpacity =>
      _playbackMeshGradientNormalOpacityProperty.value;
  set playbackMeshGradientNormalOpacity(double value) =>
      _playbackMeshGradientNormalOpacityProperty.value = value;

  /// 「动态流变 v2」（mesh_flow 实现）的歌词模式暗色层不透明度。
  double get playbackMeshBackgroundLyricsOpacity =>
      _playbackMeshBackgroundLyricsOpacityProperty.value;
  set playbackMeshBackgroundLyricsOpacity(double value) =>
      _playbackMeshBackgroundLyricsOpacityProperty.value = value;

  /// 「动态流变」（mesh_gradient 实现）的歌词模式暗色层不透明度。
  double get playbackMeshGradientLyricsOpacity =>
      _playbackMeshGradientLyricsOpacityProperty.value;
  set playbackMeshGradientLyricsOpacity(double value) =>
      _playbackMeshGradientLyricsOpacityProperty.value = value;

  bool get playbackMeshBackgroundAutoDarkLayer =>
      _playbackMeshBackgroundAutoDarkLayerProperty.value;
  set playbackMeshBackgroundAutoDarkLayer(bool value) =>
      _playbackMeshBackgroundAutoDarkLayerProperty.value = value;

  bool getIsAutoModeForStyle(VisualizerStyle style) {
    final key = 'visualizer_auto_mode_${style.name}';
    final stored = _prefs.getBool(key);
    if (stored != null) return stored;
    return true; // Defaults to auto mode
  }

  void setIsAutoModeForStyle(VisualizerStyle style, bool value) {
    final key = 'visualizer_auto_mode_${style.name}';
    _prefs.setBool(key, value);
    notifyListeners();
  }

  bool get isAutoMode => getIsAutoModeForStyle(visualizerStyle);
  set isAutoMode(bool value) => setIsAutoModeForStyle(visualizerStyle, value);

  String getAutoSpectrumQuantityForStyle(VisualizerStyle style) {
    final key = 'visualizer_auto_quantity_${style.name}';
    final stored = _prefs.getString(key);
    if (stored != null) return stored;
    return 'high';
  }

  void setAutoSpectrumQuantityForStyle(VisualizerStyle style, String value) {
    final key = 'visualizer_auto_quantity_${style.name}';
    _prefs.setString(key, value);
    notifyListeners();
  }

  String get autoSpectrumQuantity =>
      getAutoSpectrumQuantityForStyle(visualizerStyle);
  set autoSpectrumQuantity(String value) =>
      setAutoSpectrumQuantityForStyle(visualizerStyle, value);

  String getAutoSpeedForStyle(VisualizerStyle style) {
    final key = 'visualizer_auto_speed_${style.name}';
    final stored = _prefs.getString(key);
    if (stored != null) return stored;
    return style.defaultAutoSpeed;
  }

  void setAutoSpeedForStyle(VisualizerStyle style, String value) {
    final key = 'visualizer_auto_speed_${style.name}';
    _prefs.setString(key, value);
    notifyListeners();
  }

  String get autoSpeed => getAutoSpeedForStyle(visualizerStyle);
  set autoSpeed(String value) => setAutoSpeedForStyle(visualizerStyle, value);

  int get portraitFrequencyGroups => _portraitFrequencyGroupsProperty.value;
  set portraitFrequencyGroups(int value) =>
      _portraitFrequencyGroupsProperty.value = value;

  int get landscapeFrequencyGroups => _landscapeFrequencyGroupsProperty.value;
  set landscapeFrequencyGroups(int value) =>
      _landscapeFrequencyGroupsProperty.value = value;

  double get portraitGap => _portraitGapProperty.value;
  set portraitGap(double value) => _portraitGapProperty.value = value;

  double get landscapeGap => _landscapeGapProperty.value;
  set landscapeGap(double value) => _landscapeGapProperty.value = value;

  ProgressBarStyle get progressBarStyle => _progressBarStyleProperty.value;
  set progressBarStyle(ProgressBarStyle value) {
    _progressBarStyleProperty.value = value;
    _isWaveformProgressBarEnabledProperty.value =
        value != ProgressBarStyle.standard;
  }

  bool get showPlaybackAudioInfo => _showPlaybackAudioInfoProperty.value;
  set showPlaybackAudioInfo(bool value) =>
      _showPlaybackAudioInfoProperty.value = value;

  bool get showPlaybackTopDragHandle =>
      _showPlaybackTopDragHandleProperty.value;
  set showPlaybackTopDragHandle(bool value) =>
      _showPlaybackTopDragHandleProperty.value = value;

  PlaybackStatusBarMode get playbackStatusBarMode =>
      _playbackStatusBarModeProperty.value;
  set playbackStatusBarMode(PlaybackStatusBarMode value) =>
      _playbackStatusBarModeProperty.value = value;

  bool get showSongRating => _showSongRatingProperty.value;
  set showSongRating(bool value) => _showSongRatingProperty.value = value;

  PlaybackCoverDisplayMode get playbackCoverDisplayMode =>
      _playbackCoverDisplayModeProperty.value;
  set playbackCoverDisplayMode(PlaybackCoverDisplayMode value) =>
      _playbackCoverDisplayModeProperty.value = value;

  bool get isWaveformProgressBarEnabled =>
      progressBarStyle != ProgressBarStyle.standard;
  set isWaveformProgressBarEnabled(bool value) {
    if (value) {
      if (progressBarStyle == ProgressBarStyle.standard) {
        progressBarStyle = ProgressBarStyleX.defaultForPlatform();
      }
    } else {
      progressBarStyle = ProgressBarStyle.standard;
    }
  }

  double get waveformLongPressSeekSpeed =>
      _waveformLongPressSeekSpeedProperty.value;
  set waveformLongPressSeekSpeed(double value) =>
      _waveformLongPressSeekSpeedProperty.value = value;

  bool get enableWaveformLongPressSeek =>
      _enableWaveformLongPressSeekProperty.value;
  set enableWaveformLongPressSeek(bool value) =>
      _enableWaveformLongPressSeekProperty.value = value;

  bool get playbackSpeedLimit5x => _playbackSpeedLimit5xProperty.value;
  set playbackSpeedLimit5x(bool value) =>
      _playbackSpeedLimit5xProperty.value = value;

  bool get enableFadeEffect => _enableFadeEffectProperty.value;
  set enableFadeEffect(bool value) => _enableFadeEffectProperty.value = value;

  int get equalizerBandCount => _equalizerBandCountProperty.value;
  set equalizerBandCount(int value) =>
      _equalizerBandCountProperty.value = value;

  bool get equalizerEnabled => _equalizerEnabledProperty.value;
  set equalizerEnabled(bool value) => _equalizerEnabledProperty.value = value;

  List<double> get equalizerGains => _equalizerGainsProperty.value;
  set equalizerGains(List<double> value) =>
      _equalizerGainsProperty.value = value;

  double get equalizerPreamp => _equalizerPreampProperty.value;
  set equalizerPreamp(double value) => _equalizerPreampProperty.value = value;

  bool get loudnessNormalizationEnabled => _loudnessNormEnabledProperty.value;
  set loudnessNormalizationEnabled(bool value) =>
      _loudnessNormEnabledProperty.value = value;

  String get loudnessNormalizationMode => _loudnessNormModeProperty.value;
  set loudnessNormalizationMode(String value) =>
      _loudnessNormModeProperty.value = value;

  double get loudnessTargetLufs =>
      _loudnessTargetLufsProperty.value.clamp(-24.0, -10.0);
  set loudnessTargetLufs(double value) =>
      _loudnessTargetLufsProperty.value = value.clamp(-24.0, -10.0);

  bool get loudnessClippingProtection =>
      _loudnessClippingProtectionProperty.value;
  set loudnessClippingProtection(bool value) =>
      _loudnessClippingProtectionProperty.value = value;

  double get loudnessFallbackGainDb =>
      _loudnessFallbackGainDbProperty.value.clamp(-12.0, 6.0);
  set loudnessFallbackGainDb(double value) =>
      _loudnessFallbackGainDbProperty.value = value.clamp(-12.0, 6.0);

  bool get loudnessMultithreadedAnalysis =>
      _loudnessMultithreadedAnalysisProperty.value;
  set loudnessMultithreadedAnalysis(bool value) =>
      _loudnessMultithreadedAnalysisProperty.value = value;

  double get equalizerBassBoost => _equalizerBassBoostProperty.value.clamp(0.0, 12.0);
  set equalizerBassBoost(double value) =>
      _equalizerBassBoostProperty.value = value.clamp(0.0, 12.0);

  SpatialAudioMode get spatialAudioMode => _spatialAudioModeProperty.value;
  set spatialAudioMode(SpatialAudioMode value) =>
      _spatialAudioModeProperty.value = value;

  List<EqPreset> get customEqPresets => _customEqPresetsProperty.value;

  void saveCustomEqPreset(EqPreset preset) {
    final current = List<EqPreset>.from(_customEqPresetsProperty.value);
    final existingIndex = current.indexWhere((p) => p.id == preset.id);
    if (existingIndex >= 0) {
      current[existingIndex] = preset;
    } else {
      current.insert(0, preset);
    }
    _customEqPresetsProperty.value = current;
  }

  void deleteCustomEqPreset(String id) {
    final current = List<EqPreset>.from(_customEqPresetsProperty.value);
    current.removeWhere((p) => p.id == id);
    _customEqPresetsProperty.value = current;
  }

  void renameCustomEqPreset(String id, String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final current = List<EqPreset>.from(_customEqPresetsProperty.value);
    final existingIndex = current.indexWhere((p) => p.id == id);
    if (existingIndex >= 0) {
      current[existingIndex] = current[existingIndex].copyWith(
        customName: trimmed,
      );
      _customEqPresetsProperty.value = current;
    }
  }

  bool get showDeveloperOptions => _showDeveloperOptionsProperty.value;
  set showDeveloperOptions(bool value) =>
      _showDeveloperOptionsProperty.value = value;

  bool get skipShortAudioScanEnabled =>
      _skipShortAudioScanEnabledProperty.value;
  set skipShortAudioScanEnabled(bool value) =>
      _skipShortAudioScanEnabledProperty.value = value;

  int get skipShortAudioScanMinimumDurationSeconds =>
      _skipShortAudioScanMinimumDurationSecondsProperty.value;
  set skipShortAudioScanMinimumDurationSeconds(int value) =>
      _skipShortAudioScanMinimumDurationSecondsProperty.value = value;

  int get randomRange => _randomRangeProperty.value;
  set randomRange(int value) => _randomRangeProperty.value = value;

  int get randomMethod => _randomMethodProperty.value;
  set randomMethod(int value) => _randomMethodProperty.value = value;

  AudioFormat get transcodeDefaultFormat =>
      _transcodeDefaultFormatProperty.value;
  set transcodeDefaultFormat(AudioFormat value) =>
      _transcodeDefaultFormatProperty.value = value;

  TranscodeQualityTier get transcodeDefaultQualityTier =>
      _transcodeDefaultQualityTierProperty.value;
  set transcodeDefaultQualityTier(TranscodeQualityTier value) =>
      _transcodeDefaultQualityTierProperty.value = value;

  double get smallWindowWidth => _smallWindowWidthProperty.value;
  set smallWindowWidth(double value) => _smallWindowWidthProperty.value = value;

  double get smallWindowHeight => _smallWindowHeightProperty.value;
  set smallWindowHeight(double value) =>
      _smallWindowHeightProperty.value = value;

  double get smallWindowQueueWidth => _smallWindowQueueWidthProperty.value;
  set smallWindowQueueWidth(double value) =>
      _smallWindowQueueWidthProperty.value = value;

  double get smallWindowQueueHeight => _smallWindowQueueHeightProperty.value;
  set smallWindowQueueHeight(double value) =>
      _smallWindowQueueHeightProperty.value = value;

  Size get savedSmallWindowSize => Size(smallWindowWidth, smallWindowHeight);
  set savedSmallWindowSize(Size size) {
    smallWindowWidth = size.width;
    smallWindowHeight = size.height;
  }

  Size get savedSmallWindowQueueSize =>
      Size(smallWindowQueueWidth, smallWindowQueueHeight);
  set savedSmallWindowQueueSize(Size size) {
    smallWindowQueueWidth = size.width;
    smallWindowQueueHeight = size.height;
  }

  double get folderZoomScale => _folderZoomScaleProperty.value;
  set folderZoomScale(double value) =>
      _folderZoomScaleProperty.value = snapFolderZoomScale(value);

  /// 目录页是否开启混合视图（文件夹与歌曲分别按各自配置档位渲染，且禁用手势/快捷键换挡）。
  bool get folderHybridView => _folderHybridViewProperty.value;
  set folderHybridView(bool value) => _folderHybridViewProperty.value = value;

  /// 混合视图下目录条目（文件夹及云服务器卡片）的视图档位。
  double get folderHybridItemZoomScale =>
      _folderHybridItemZoomScaleProperty.value;
  set folderHybridItemZoomScale(double value) =>
      _folderHybridItemZoomScaleProperty.value = snapFolderZoomScale(value);

  /// 混合视图下歌曲条目的视图档位。
  double get folderHybridSongZoomScale =>
      _folderHybridSongZoomScaleProperty.value;
  set folderHybridSongZoomScale(double value) =>
      _folderHybridSongZoomScaleProperty.value = snapFolderZoomScale(value);

  /// 目录页文件夹（及云服务器卡片）实际生效的视图档位。
  double get effectiveFolderItemZoomScale =>
      folderHybridView ? folderHybridItemZoomScale : folderZoomScale;

  /// 目录页歌曲实际生效的视图档位。
  double get effectiveFolderSongZoomScale =>
      folderHybridView ? folderHybridSongZoomScale : folderZoomScale;

  /// 指定记忆域当前是否处于混合视图（仅 [LibraryZoomScope.folder] 支持）。
  bool isHybridViewFor(LibraryZoomScope scope) =>
      scope == LibraryZoomScope.folder && folderHybridView;

  /// 切换指定记忆域的混合视图状态（仅 [LibraryZoomScope.folder] 生效）。
  void setHybridViewFor(LibraryZoomScope scope, bool enabled) {
    if (scope == LibraryZoomScope.folder) {
      folderHybridView = enabled;
    }
  }

  double get albumZoomScale => _albumZoomScaleProperty.value;
  set albumZoomScale(double value) =>
      _albumZoomScaleProperty.value =
          LibraryZoomScope.album.clampZoomScale(value);

  double get artistZoomScale => _artistZoomScaleProperty.value;
  set artistZoomScale(double value) =>
      _artistZoomScaleProperty.value = snapFolderZoomScale(value);

  double get queueZoomScale => _queueZoomScaleProperty.value;
  set queueZoomScale(double value) =>
      _queueZoomScaleProperty.value =
          LibraryZoomScope.queue.clampZoomScale(value);

  double get songZoomScale => _songZoomScaleProperty.value;
  set songZoomScale(double value) =>
      _songZoomScaleProperty.value = snapFolderZoomScale(value);

  double get insightAlbumZoomScale => _insightAlbumZoomScaleProperty.value;
  set insightAlbumZoomScale(double value) =>
      _insightAlbumZoomScaleProperty.value =
          LibraryZoomScope.insightAlbum.clampZoomScale(value);

  double get genreZoomScale => _genreZoomScaleProperty.value;
  set genreZoomScale(double value) =>
      _genreZoomScaleProperty.value = snapFolderZoomScale(value);

  double get yearZoomScale => _yearZoomScaleProperty.value;
  set yearZoomScale(double value) =>
      _yearZoomScaleProperty.value = snapFolderZoomScale(value);

  bool get artistMasterDetail => _artistMasterDetailProperty.value;
  set artistMasterDetail(bool value) =>
      _artistMasterDetailProperty.value = value;

  bool get genreMasterDetail => _genreMasterDetailProperty.value;
  set genreMasterDetail(bool value) =>
      _genreMasterDetailProperty.value = value;

  bool get yearMasterDetail => _yearMasterDetailProperty.value;
  set yearMasterDetail(bool value) =>
      _yearMasterDetailProperty.value = value;

  double get remoteFolderZoomScale => _remoteFolderZoomScaleProperty.value;
  set remoteFolderZoomScale(double value) =>
      _remoteFolderZoomScaleProperty.value = snapFolderZoomScale(value);

  double get remoteAlbumZoomScale => _remoteAlbumZoomScaleProperty.value;
  set remoteAlbumZoomScale(double value) =>
      _remoteAlbumZoomScaleProperty.value = snapFolderZoomScale(value);

  double get remoteArtistZoomScale => _remoteArtistZoomScaleProperty.value;
  set remoteArtistZoomScale(double value) =>
      _remoteArtistZoomScaleProperty.value = snapFolderZoomScale(value);

  double get remoteSongZoomScale => _remoteSongZoomScaleProperty.value;
  set remoteSongZoomScale(double value) =>
      _remoteSongZoomScaleProperty.value = snapFolderZoomScale(value);

  double get remoteGenreZoomScale => _remoteGenreZoomScaleProperty.value;
  set remoteGenreZoomScale(double value) =>
      _remoteGenreZoomScaleProperty.value = snapFolderZoomScale(value);

  double get remotePlaylistZoomScale => _remotePlaylistZoomScaleProperty.value;
  set remotePlaylistZoomScale(double value) =>
      _remotePlaylistZoomScaleProperty.value = snapFolderZoomScale(value);

  double get remotePlaylistDetailZoomScale =>
      _remotePlaylistDetailZoomScaleProperty.value;
  set remotePlaylistDetailZoomScale(double value) =>
      _remotePlaylistDetailZoomScaleProperty.value = snapFolderZoomScale(value);

  bool get remoteArtistMasterDetail => _remoteArtistMasterDetailProperty.value;
  set remoteArtistMasterDetail(bool value) =>
      _remoteArtistMasterDetailProperty.value = value;

  bool get remoteGenreMasterDetail => _remoteGenreMasterDetailProperty.value;
  set remoteGenreMasterDetail(bool value) =>
      _remoteGenreMasterDetailProperty.value = value;

  /// 指定记忆域在宽屏下是否启用主从分栏视图。
  bool isMasterDetailFor(LibraryZoomScope scope) => switch (scope) {
        LibraryZoomScope.artist => artistMasterDetail,
        LibraryZoomScope.genre => genreMasterDetail,
        LibraryZoomScope.year => yearMasterDetail,
        LibraryZoomScope.remoteArtist => remoteArtistMasterDetail,
        LibraryZoomScope.remoteGenre => remoteGenreMasterDetail,
        _ => false,
      };

  /// 切换指定记忆域在宽屏下的主从分栏视图状态。
  void setMasterDetailFor(LibraryZoomScope scope, bool enabled) {
    switch (scope) {
      case LibraryZoomScope.artist:
        artistMasterDetail = enabled;
      case LibraryZoomScope.genre:
        genreMasterDetail = enabled;
      case LibraryZoomScope.year:
        yearMasterDetail = enabled;
      case LibraryZoomScope.remoteArtist:
        remoteArtistMasterDetail = enabled;
      case LibraryZoomScope.remoteGenre:
        remoteGenreMasterDetail = enabled;
      default:
        break;
    }
  }

  /// 按记忆域读取档位。共享的缩放弹窗与手势层只认 [scope]，不认具体字段。
  double zoomScaleFor(LibraryZoomScope scope) => switch (scope) {
        LibraryZoomScope.folder => folderZoomScale,
        LibraryZoomScope.album => albumZoomScale,
        LibraryZoomScope.artist => artistZoomScale,
        LibraryZoomScope.queue => queueZoomScale,
        LibraryZoomScope.song => songZoomScale,
        LibraryZoomScope.insightAlbum => insightAlbumZoomScale,
        LibraryZoomScope.genre => genreZoomScale,
        LibraryZoomScope.year => yearZoomScale,
        LibraryZoomScope.remoteFolder => remoteFolderZoomScale,
        LibraryZoomScope.remoteAlbum => remoteAlbumZoomScale,
        LibraryZoomScope.remoteArtist => remoteArtistZoomScale,
        LibraryZoomScope.remoteSong => remoteSongZoomScale,
        LibraryZoomScope.remoteGenre => remoteGenreZoomScale,
        LibraryZoomScope.remotePlaylist => remotePlaylistZoomScale,
        LibraryZoomScope.remotePlaylistDetail => remotePlaylistDetailZoomScale,
      };

  /// 按记忆域写入档位（内部已夹到最近的离散档）。
  void setZoomScale(LibraryZoomScope scope, double value) {
    switch (scope) {
      case LibraryZoomScope.folder:
        folderZoomScale = value;
      case LibraryZoomScope.album:
        albumZoomScale = value;
      case LibraryZoomScope.artist:
        artistZoomScale = value;
      case LibraryZoomScope.queue:
        queueZoomScale = value;
      case LibraryZoomScope.song:
        songZoomScale = value;
      case LibraryZoomScope.insightAlbum:
        insightAlbumZoomScale = value;
      case LibraryZoomScope.genre:
        genreZoomScale = value;
      case LibraryZoomScope.year:
        yearZoomScale = value;
      case LibraryZoomScope.remoteFolder:
        remoteFolderZoomScale = value;
      case LibraryZoomScope.remoteAlbum:
        remoteAlbumZoomScale = value;
      case LibraryZoomScope.remoteArtist:
        remoteArtistZoomScale = value;
      case LibraryZoomScope.remoteSong:
        remoteSongZoomScale = value;
      case LibraryZoomScope.remoteGenre:
        remoteGenreZoomScale = value;
      case LibraryZoomScope.remotePlaylist:
        remotePlaylistZoomScale = value;
      case LibraryZoomScope.remotePlaylistDetail:
        remotePlaylistDetailZoomScale = value;
    }
  }

  String get windowsAudioOutputMode => _windowsAudioOutputModeProperty.value;
  set windowsAudioOutputMode(String value) {
    if (value == 'wasapi_exclusive') {
      _hasUsedWasapiExclusiveProperty.value = true;
    }
    _windowsAudioOutputModeProperty.value = value;
  }

  bool get hasUsedWasapiExclusive =>
      _hasUsedWasapiExclusiveProperty.value ||
      _windowsAudioOutputModeProperty.value == 'wasapi_exclusive';
  set hasUsedWasapiExclusive(bool value) =>
      _hasUsedWasapiExclusiveProperty.value = value;

  String get windowsAudioDeviceId => _windowsAudioDeviceIdProperty.value;
  set windowsAudioDeviceId(String value) =>
      _windowsAudioDeviceIdProperty.value = value;

  bool get wasapiReleaseOnPause => _wasapiReleaseOnPauseProperty.value;
  set wasapiReleaseOnPause(bool value) =>
      _wasapiReleaseOnPauseProperty.value = value;

  bool get wasapiBitPerfect => _wasapiBitPerfectProperty.value;
  set wasapiBitPerfect(bool value) =>
      _wasapiBitPerfectProperty.value = value;

  AlbumSortField get albumSortField => _albumSortFieldProperty.value;
  set albumSortField(AlbumSortField value) =>
      _albumSortFieldProperty.value = value;

  bool get albumSortAscending => _albumSortAscendingProperty.value;
  set albumSortAscending(bool value) =>
      _albumSortAscendingProperty.value = value;

  ArtistSortField get artistSortField => _artistSortFieldProperty.value;
  set artistSortField(ArtistSortField value) =>
      _artistSortFieldProperty.value = value;

  bool get artistSortAscending => _artistSortAscendingProperty.value;
  set artistSortAscending(bool value) =>
      _artistSortAscendingProperty.value = value;

  GenreSortField get genreSortField => _genreSortFieldProperty.value;
  set genreSortField(GenreSortField value) =>
      _genreSortFieldProperty.value = value;

  bool get genreSortAscending => _genreSortAscendingProperty.value;
  set genreSortAscending(bool value) =>
      _genreSortAscendingProperty.value = value;

  YearSortField get yearSortField => _yearSortFieldProperty.value;
  set yearSortField(YearSortField value) =>
      _yearSortFieldProperty.value = value;

  bool get yearSortAscending => _yearSortAscendingProperty.value;
  set yearSortAscending(bool value) =>
      _yearSortAscendingProperty.value = value;

  PlaylistSortField get playlistSortField => _playlistSortFieldProperty.value;
  set playlistSortField(PlaylistSortField value) =>
      _playlistSortFieldProperty.value = value;

  bool get playlistSortAscending => _playlistSortAscendingProperty.value;
  set playlistSortAscending(bool value) =>
      _playlistSortAscendingProperty.value = value;

  String get navidromeAlbumSortType => _navidromeAlbumSortTypeProperty.value;
  set navidromeAlbumSortType(String value) =>
      _navidromeAlbumSortTypeProperty.value = value;

  String get navidromeArtistSortField =>
      _navidromeArtistSortFieldProperty.value;
  set navidromeArtistSortField(String value) =>
      _navidromeArtistSortFieldProperty.value = value;

  bool get navidromeArtistSortAscending =>
      _navidromeArtistSortAscendingProperty.value;
  set navidromeArtistSortAscending(bool value) =>
      _navidromeArtistSortAscendingProperty.value = value;

  String get remotePlaylistSortField =>
      _remotePlaylistSortFieldProperty.value;
  set remotePlaylistSortField(String value) =>
      _remotePlaylistSortFieldProperty.value = value;

  bool get remotePlaylistSortAscending =>
      _remotePlaylistSortAscendingProperty.value;
  set remotePlaylistSortAscending(bool value) =>
      _remotePlaylistSortAscendingProperty.value = value;

  String get navidromeSongSortField => _navidromeSongSortFieldProperty.value;
  set navidromeSongSortField(String value) =>
      _navidromeSongSortFieldProperty.value = value;

  bool get navidromeSongSortAscending =>
      _navidromeSongSortAscendingProperty.value;
  set navidromeSongSortAscending(bool value) =>
      _navidromeSongSortAscendingProperty.value = value;

  SortCriteria get webDavSortCriteria => _webDavSortCriteriaProperty.value;
  set webDavSortCriteria(SortCriteria value) =>
      _webDavSortCriteriaProperty.value = value;

  SortOrder get webDavSortOrder => _webDavSortOrderProperty.value;
  set webDavSortOrder(SortOrder value) =>
      _webDavSortOrderProperty.value = value;

  RatedSongSortField get ratedSongSortField =>
      _ratedSongSortFieldProperty.value;
  set ratedSongSortField(RatedSongSortField value) =>
      _ratedSongSortFieldProperty.value = value;

  bool get ratedSongSortAscending =>
      _ratedSongSortAscendingProperty.value;
  set ratedSongSortAscending(bool value) =>
      _ratedSongSortAscendingProperty.value = value;

  SectionItemType get mostPlayedItemType => _mostPlayedItemTypeProperty.value;
  set mostPlayedItemType(SectionItemType value) =>
      _mostPlayedItemTypeProperty.value = value;

  SectionItemType get recentlyPlayedItemType =>
      _recentlyPlayedItemTypeProperty.value;
  set recentlyPlayedItemType(SectionItemType value) =>
      _recentlyPlayedItemTypeProperty.value = value;

  SectionItemType get recentlyAddedItemType =>
      _recentlyAddedItemTypeProperty.value;
  set recentlyAddedItemType(SectionItemType value) =>
      _recentlyAddedItemTypeProperty.value = value;

  SharedPreferences get prefs => _prefs;

  static AudioFormat _audioFormatFromStorageValue(String? value) {
    final normalized = value?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) {
      return AudioFormat.m4a;
    }
    try {
      return audioFormatFromValue(normalized);
    } catch (_) {
      return AudioFormat.m4a;
    }
  }

  static Map<String, ShortcutBinding> _loadShortcutBindings(
    SharedPreferences prefs,
  ) {
    final raw = prefs.getString(_keyShortcutBindings);
    if (raw == null || raw.trim().isEmpty) {
      return <String, ShortcutBinding>{};
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return <String, ShortcutBinding>{};
      }

      final result = <String, ShortcutBinding>{};
      for (final entry in decoded.entries) {
        if (entry.key is! String) {
          continue;
        }
        final binding = ShortcutBinding.fromJson(entry.value);
        if (binding == null) {
          continue;
        }
        result[entry.key as String] = binding;
      }
      return result;
    } catch (_) {
      return <String, ShortcutBinding>{};
    }
  }

  Future<void> _saveShortcutBindings() async {
    if (_shortcutBindings.isEmpty) {
      await _prefs.remove(_keyShortcutBindings);
      return;
    }

    final encoded = jsonEncode({
      for (final entry in _shortcutBindings.entries)
        entry.key: entry.value.toJson(),
    });
    await _prefs.setString(_keyShortcutBindings, encoded);
  }

  void resetMotionEffects() {
    _playingIndicatorAnimationProperty.reset();
    _miniPlayerSpectrumProperty.reset();
    _blurEffectEnabledProperty.reset();
  }

  void resetVisualizerAppearance() {
    _lyricsBlurEffectEnabledProperty.reset();
    _visualizerStyleProperty.reset();
    _visualizerOpacityProperty.reset();
    for (final s in VisualizerStyle.values) {
      _prefs.remove('visualizer_opacity_${s.name}');
      _prefs.remove('visualizer_auto_mode_${s.name}');
      _prefs.remove('visualizer_auto_quantity_${s.name}');
      _prefs.remove('visualizer_auto_speed_${s.name}');
    }
    _visualizerCapDropSpeedProperty.reset();
    _visualizerColorProperty.reset();
    _isVisualizerGradientEnabledProperty.reset();
    _visualizerStartColorProperty.reset();
    _visualizerEndColorProperty.reset();
    _visualizerGradientStop1Property.reset();
    _visualizerGradientStop2Property.reset();
    _visualizerGradientTileModeProperty.reset();
    _isVisualizerDynamicColorProperty.reset();
    _isVisualizerDynamicStartColorProperty.reset();
    _isVisualizerDynamicEndColorProperty.reset();
    _playbackMeshBackgroundSpeedProperty.reset();
    _playbackMeshGradientSpeedProperty.reset();
    _playbackMeshBackgroundEdgeStyleProperty.reset();
    _playbackMeshBackgroundNormalOpacityProperty.reset();
    _playbackMeshGradientNormalOpacityProperty.reset();
    _playbackMeshBackgroundLyricsOpacityProperty.reset();
    _playbackMeshGradientLyricsOpacityProperty.reset();
    _playbackMeshBackgroundAutoDarkLayerProperty.reset();
    _playbackBackgroundColorProperty.reset();
    _playbackRadialGradientEnabledProperty.reset();
    _playbackBackgroundCustomImagePathProperty.reset();
    _playbackBackgroundNormalOpacityProperty.reset();
    _playbackBackgroundLyricsOpacityProperty.reset();
    _playbackBlurredArtworkBlurSigmaProperty.reset();
    _playbackCustomImageBlurSigmaProperty.reset();
    _portraitFrequencyGroupsProperty.reset();
    _landscapeFrequencyGroupsProperty.reset();
    _portraitGapProperty.reset();
    _landscapeGapProperty.reset();
    _progressBarStyleProperty.reset();
    _showPlaybackAudioInfoProperty.reset();
    _showPlaybackTopDragHandleProperty.reset();
    _playbackStatusBarModeProperty.reset();
    _showSongRatingProperty.reset();
    _playbackCoverDisplayModeProperty.reset();
    _isWaveformProgressBarEnabledProperty.reset();
    _showDeveloperOptionsProperty.reset();
    _randomRangeProperty.reset();
    _randomMethodProperty.reset();
  }

  void increaseLyricsFontScale() {
    lyricsFontScale = lyricsFontScale + lyricsFontScaleStep;
  }

  void decreaseLyricsFontScale() {
    lyricsFontScale = lyricsFontScale - lyricsFontScaleStep;
  }

  void resetLyricsFontScale() {
    _lyricsFontScaleAppleProperty.reset();
  }

  void resetLyricsFontScaleApple() {
    resetLyricsFontScale();
  }

  @Deprecated('Traditional lyrics style has been removed.')
  void resetLyricsFontScaleTraditional() {
    resetLyricsFontScale();
  }

  void resetLyricsFonts() {
    _lyricsFontFamilyProperty.reset();
    _lyricsLatinFontFamilyProperty.reset();
    _lyricsCjkFontFamilyProperty.reset();
  }

  void resetLastFmSettings() {
    _lastFmScrobblingEnabledProperty.reset();
    _lastFmScrobbleRemoteProperty.reset();
  }

  void resetLyricsAiModels() {
    generationPrimaryModel = const LyricsAiModelSelection(
      provider: LyricsAiProvider.googleAiStudio,
      modelId: defaultGenerationPrimaryModelId,
    );
    generationFallbackModel = const LyricsAiModelSelection(
      provider: LyricsAiProvider.googleAiStudio,
      modelId: defaultGenerationFallbackModelId,
    );
    karaokePrimaryModel = const LyricsAiModelSelection(
      provider: LyricsAiProvider.googleAiStudio,
      modelId: defaultKaraokePrimaryModelId,
    );
    karaokeFallbackModel = const LyricsAiModelSelection(
      provider: LyricsAiProvider.googleAiStudio,
      modelId: defaultKaraokeFallbackModelId,
    );
    translationPrimaryModel = const LyricsAiModelSelection(
      provider: LyricsAiProvider.googleAiStudio,
      modelId: defaultTranslationPrimaryModelId,
    );
    translationFallbackModel = const LyricsAiModelSelection(
      provider: LyricsAiProvider.googleAiStudio,
      modelId: defaultTranslationFallbackModelId,
    );
  }

  void applyProviderDefaults(LyricsAiProvider provider) {
    switch (provider) {
      case LyricsAiProvider.googleAiStudio:
        resetLyricsAiModels();
        break;
      case LyricsAiProvider.openRouter:
        generationPrimaryModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.openRouter,
          modelId: defaultOpenRouterGenerationModelId,
        );
        generationFallbackModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.openRouter,
          modelId: '',
        );
        karaokePrimaryModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.openRouter,
          modelId: defaultOpenRouterKaraokeModelId,
        );
        karaokeFallbackModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.openRouter,
          modelId: '',
        );
        translationPrimaryModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.openRouter,
          modelId: defaultOpenRouterTranslationModelId,
        );
        translationFallbackModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.openRouter,
          modelId: '',
        );
        break;
      case LyricsAiProvider.doubao:
        generationPrimaryModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.doubao,
          modelId: defaultDoubaoGenerationModelId,
        );
        generationFallbackModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.doubao,
          modelId: '',
        );
        karaokePrimaryModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.doubao,
          modelId: defaultDoubaoKaraokeModelId,
        );
        karaokeFallbackModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.doubao,
          modelId: '',
        );
        translationPrimaryModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.doubao,
          modelId: defaultDoubaoTranslationModelId,
        );
        translationFallbackModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.doubao,
          modelId: '',
        );
        break;
      case LyricsAiProvider.deepseek:
        translationPrimaryModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.deepseek,
          modelId: defaultDeepSeekTranslationModelId,
        );
        translationFallbackModel = const LyricsAiModelSelection(
          provider: LyricsAiProvider.deepseek,
          modelId: '',
        );
        break;
      case LyricsAiProvider.custom:
        break;
    }
  }

  void resetLyricsTranslationTargetLanguage() {
    _lyricsTranslationTargetLanguageProperty.reset();
  }

  void setShortcutBinding(AppShortcutAction action, ShortcutBinding binding) {
    _shortcutBindings[action.storageKey] = binding;
    unawaited(_saveShortcutBindings());
    notifyListeners();
  }

  void setShortcutBindings(Map<AppShortcutAction, ShortcutBinding> bindings) {
    _shortcutBindings = {
      for (final entry in bindings.entries) entry.key.storageKey: entry.value,
    };
    unawaited(_saveShortcutBindings());
    notifyListeners();
  }

  void resetShortcutBindings() {
    _shortcutBindings = <String, ShortcutBinding>{};
    unawaited(_saveShortcutBindings());
    notifyListeners();
  }

  set acoustidApiKey(String value) {
    final normalized = value.trim();
    if (acoustidApiKey == normalized) {
      return;
    }

    if (normalized.isEmpty) {
      _prefs.remove(acoustidApiKeyStorageKey);
    } else {
      _prefs.setString(acoustidApiKeyStorageKey, normalized);
    }
    notifyListeners();
  }

  void startInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(seconds: 3), () {
      if (!_isUserInactive) {
        _isUserInactive = true;
        notifyListeners();
      }
    });
  }

  void resetInactivity() {
    if (_isUserInactive) {
      _isUserInactive = false;
      notifyListeners();
    }
    startInactivityTimer();
  }

  static Future<SettingsService> init() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      await DevicePerformanceHelper.isLowMidEndDevice();
    } catch (_) {}
    final secureStorage = AppSecureStorage(prefs);
    final secureApiKeys = <String, String>{};
    final keysToPreload = <String>[
      ..._apiKeyStorageKeys,
      for (final json in _decodeCustomProvidersMetadata(prefs))
        if ((json['id']?.toString().trim() ?? '').isNotEmpty)
          CustomAiProviderProfile.apiKeyStorageKeyFor(
            json['id'].toString().trim(),
          ),
    ];
    for (final key in keysToPreload) {
      try {
        final secureValue = (await secureStorage.read(key: key))?.trim();
        if (secureValue != null && secureValue.isNotEmpty) {
          secureApiKeys[key] = secureValue;
        }
      } catch (_) {}
    }
    return SettingsService(
      prefs,
      secureStorage: secureStorage,
      secureApiKeys: secureApiKeys,
    );
  }

  /// 将旧基准下用户手动调整过的歌词字号（非 1.0）转换为新 90% 基准下的等效值。
  void _migrateLyricsFontScaleBaseline() {
    if (_prefs.getBool(_keyLyricsFontScaleBaselineMigrated) ?? false) {
      return;
    }

    final double? storedScale = _prefs.containsKey(_keyLyricsFontScaleApple)
        ? _prefs.getDouble(_keyLyricsFontScaleApple)
        : (_prefs.containsKey(_keyLyricsFontScale)
              ? _prefs.getDouble(_keyLyricsFontScale)
              : null);

    if (storedScale != null) {
      final normalizedOld = _normalizeLyricsFontScale(storedScale);
      if ((normalizedOld - defaultLyricsFontScale).abs() > 0.001) {
        final converted = _normalizeLyricsFontScale(
          normalizedOld / lyricsFontScaleBaseMultiplier,
        );
        _prefs.setDouble(_keyLyricsFontScaleApple, converted);
      }
    }

    _prefs.setBool(_keyLyricsFontScaleBaselineMigrated, true);
  }

  static double _normalizeLyricsFontScale(double value) {
    final clamped = value.clamp(minLyricsFontScale, maxLyricsFontScale);
    return (clamped * 10).roundToDouble() / 10.0;
  }

  bool _isSmallWindowMode = false;
  bool get isSmallWindowMode => _isSmallWindowMode;
  set isSmallWindowMode(bool value) {
    if (_isSmallWindowMode != value) {
      _isSmallWindowMode = value;
      notifyListeners();
    }
  }

  bool get isSmallWindowAlwaysOnTop => _smallWindowAlwaysOnTopProperty.value;
  set isSmallWindowAlwaysOnTop(bool value) {
    _smallWindowAlwaysOnTopProperty.value = value;
  }

  bool get isStandaloneQueueAlwaysOnTop =>
      _standaloneQueueAlwaysOnTopProperty.value;
  set isStandaloneQueueAlwaysOnTop(bool value) {
    _standaloneQueueAlwaysOnTopProperty.value = value;
  }

  SmallWindowBottomPanelMode get smallWindowBottomPanelMode {
    return SmallWindowBottomPanelMode.values.firstWhere(
      (mode) => mode.name == _smallWindowBottomPanelModeProperty.value,
      orElse: () => SmallWindowBottomPanelMode.collapsed,
    );
  }

  set smallWindowBottomPanelMode(SmallWindowBottomPanelMode value) {
    _smallWindowBottomPanelModeProperty.value = value.name;
  }

  void toggleSmallWindowBottomPanelMode(SmallWindowBottomPanelMode mode) {
    smallWindowBottomPanelMode = smallWindowBottomPanelMode == mode
        ? SmallWindowBottomPanelMode.collapsed
        : mode;
  }

  bool get isSmallWindowQueueExpanded =>
      smallWindowBottomPanelMode == SmallWindowBottomPanelMode.queue;
  set isSmallWindowQueueExpanded(bool value) {
    if (value) {
      smallWindowBottomPanelMode = SmallWindowBottomPanelMode.queue;
    } else if (smallWindowBottomPanelMode == SmallWindowBottomPanelMode.queue) {
      smallWindowBottomPanelMode = SmallWindowBottomPanelMode.collapsed;
    }
  }

  bool get isSmallWindowLyricsExpanded =>
      smallWindowBottomPanelMode == SmallWindowBottomPanelMode.lyrics;
  set isSmallWindowLyricsExpanded(bool value) {
    if (value) {
      smallWindowBottomPanelMode = SmallWindowBottomPanelMode.lyrics;
    } else if (smallWindowBottomPanelMode ==
        SmallWindowBottomPanelMode.lyrics) {
      smallWindowBottomPanelMode = SmallWindowBottomPanelMode.collapsed;
    }
  }

  bool get isSmallWindowBottomPanelExpanded =>
      smallWindowBottomPanelMode != SmallWindowBottomPanelMode.collapsed;

  Size get savedRegularWindowSize => Size(
    _regularWindowWidthProperty.value.clamp(400.0, 99999.0),
    _regularWindowHeightProperty.value.clamp(650.0, 99999.0),
  );

  set savedRegularWindowSize(Size size) {
    _regularWindowWidthProperty.value = size.width.clamp(400.0, 99999.0);
    _regularWindowHeightProperty.value = size.height.clamp(650.0, 99999.0);
  }

  bool get isRegularWindowMaximized => _regularWindowMaximizedProperty.value;

  set isRegularWindowMaximized(bool value) {
    _regularWindowMaximizedProperty.value = value;
  }

  bool get isRightQueueDrawerOpen => _isRightQueueDrawerOpenProperty.value;

  set isRightQueueDrawerOpen(bool value) {
    _isRightQueueDrawerOpenProperty.value = value;
  }

  double get rightQueueDrawerWidth => _rightQueueDrawerWidthProperty.value.clamp(
        kMinRightQueueDrawerWidth,
        kMaxRightQueueDrawerWidth,
      );

  set rightQueueDrawerWidth(double value) {
    _rightQueueDrawerWidthProperty.value = value.clamp(
      kMinRightQueueDrawerWidth,
      kMaxRightQueueDrawerWidth,
    );
  }

  double get sidebarRailCustomWidth => _sidebarRailCustomWidthProperty.value.clamp(
        kMinSidebarRailWidthExtended,
        kMaxSidebarRailWidthExtended,
      );

  set sidebarRailCustomWidth(double value) {
    _sidebarRailCustomWidthProperty.value = value.clamp(
      kMinSidebarRailWidthExtended,
      kMaxSidebarRailWidthExtended,
    );
  }

  bool get enableDesktopLyrics =>
      defaultTargetPlatform == TargetPlatform.linux
          ? false
          : _enableDesktopLyricsProperty.value;
  set enableDesktopLyrics(bool value) {
    if (defaultTargetPlatform == TargetPlatform.linux) {
      return;
    }
    _enableDesktopLyricsProperty.value = value;
  }

  bool get desktopLyricsLocked => _desktopLyricsLockedProperty.value;
  set desktopLyricsLocked(bool value) {
    _desktopLyricsLockedProperty.value = value;
  }

  double get desktopLyricsFontSize => _desktopLyricsFontSizeProperty.value;
  set desktopLyricsFontSize(double value) {
    _desktopLyricsFontSizeProperty.value = value;
  }

  bool get desktopLyricsShowTranslation => _desktopLyricsShowTranslationProperty.value;
  set desktopLyricsShowTranslation(bool value) {
    _desktopLyricsShowTranslationProperty.value = value;
  }

  bool get showLyricsTranslation => _showLyricsTranslationProperty.value;
  set showLyricsTranslation(bool value) {
    _showLyricsTranslationProperty.value = value;
  }

  bool get showLyricsWordByWord => _showLyricsWordByWordProperty.value;
  set showLyricsWordByWord(bool value) {
    _showLyricsWordByWordProperty.value = value;
  }

  bool get desktopLyricsShowBackground => _desktopLyricsShowBackgroundProperty.value;
  set desktopLyricsShowBackground(bool value) {
    _desktopLyricsShowBackgroundProperty.value = value;
  }

  double? get desktopLyricsWindowX =>
      _prefs.containsKey(_keyDesktopLyricsWindowX)
          ? _prefs.getDouble(_keyDesktopLyricsWindowX)
          : null;

  set desktopLyricsWindowX(double? value) {
    if (value != null) {
      _prefs.setDouble(_keyDesktopLyricsWindowX, value);
    } else {
      _prefs.remove(_keyDesktopLyricsWindowX);
    }
  }

  double? get desktopLyricsWindowY =>
      _prefs.containsKey(_keyDesktopLyricsWindowY)
          ? _prefs.getDouble(_keyDesktopLyricsWindowY)
          : null;

  set desktopLyricsWindowY(double? value) {
    if (value != null) {
      _prefs.setDouble(_keyDesktopLyricsWindowY, value);
    } else {
      _prefs.remove(_keyDesktopLyricsWindowY);
    }
  }
}

abstract final class LyricsModelRecommendation {
  static bool isGoogleRecommended(String modelId) {
    final lowerId = modelId.toLowerCase();
    var baseId = lowerId;
    if (baseId.contains(':')) {
      baseId = baseId.split(':').first;
    }

    if (baseId.contains('image') || baseId.contains('tts')) {
      return false;
    }

    if (baseId == 'gemini-flash-latest' ||
        baseId == 'gemini-flash-lite-latest') {
      return true;
    }

    if (baseId.startsWith('gemma-')) {
      final match = RegExp(r'^gemma-(\d+(?:\.\d+)?)-').firstMatch(baseId);
      if (match != null) {
        final ver = double.tryParse(match.group(1) ?? '');
        return ver != null && ver >= 4.0;
      }
    }

    if (baseId.startsWith('gemini-')) {
      final match = RegExp(
        r'^gemini-(\d+(?:\.\d+)?)(?:-|$)',
      ).firstMatch(baseId);
      if (match != null) {
        final ver = double.tryParse(match.group(1) ?? '');
        if (ver != null && ver >= 4.0) {
          return true;
        }
      }
    }

    if (baseId.contains('-flash-lite')) {
      final match = RegExp(
        r'gemini-(\d+(?:\.\d+)?)-flash-lite',
      ).firstMatch(baseId);
      if (match != null) {
        final ver = double.tryParse(match.group(1) ?? '');
        return ver != null && ver >= 3.1;
      }
    } else if (baseId.contains('-flash')) {
      final match = RegExp(r'gemini-(\d+(?:\.\d+)?)-flash').firstMatch(baseId);
      if (match != null) {
        final ver = double.tryParse(match.group(1) ?? '');
        return ver != null && ver >= 2.5;
      }
    }

    return false;
  }

  static bool isOpenRouterRecommended(String modelId) {
    var id = modelId.toLowerCase();
    if (id.startsWith('google/')) {
      id = id.substring('google/'.length);
    } else if (id.startsWith('~google/')) {
      id = id.substring('~google/'.length);
    } else {
      return false;
    }
    return isGoogleRecommended(id);
  }

  static bool isDoubaoRecommended(String modelId) {
    final lowerId = modelId.toLowerCase();
    final regExp = RegExp(
      r'^doubao-seed-([0-9]+[\.-][0-9]+)-(lite|mini|pro)(?:-.*)?$',
    );
    final match = regExp.firstMatch(lowerId);
    if (match == null) {
      return false;
    }

    final versionStr = match.group(1)!.replaceAll('-', '.');
    final version = double.tryParse(versionStr);
    if (version == null) {
      return false;
    }

    return version >= 2.0;
  }

  static bool isRecommended(String modelId, LyricsAiProvider provider) {
    return switch (provider) {
      LyricsAiProvider.googleAiStudio => isGoogleRecommended(modelId),
      LyricsAiProvider.openRouter => isOpenRouterRecommended(modelId),
      LyricsAiProvider.doubao => isDoubaoRecommended(modelId),
      LyricsAiProvider.deepseek => true,
      LyricsAiProvider.custom => true,
    };
  }
}
