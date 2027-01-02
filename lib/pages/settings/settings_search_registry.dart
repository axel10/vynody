import 'dart:io';
import 'package:flutter/material.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/pro/app_channel.dart';
import 'settings_section.dart';

import 'package:vynody/utils/app_icons.dart';
class SettingSearchItem {
  final String id;
  final SettingsSection section;
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n)? description;
  final IconData? icon;

  const SettingSearchItem({
    required this.id,
    required this.section,
    required this.title,
    this.description,
    this.icon,
  });

  bool matches(String query, AppLocalizations l10n, BuildContext context) {
    final cleanQuery = query.trim().toLowerCase();
    if (cleanQuery.isEmpty) return false;

    final titleText = title(l10n).toLowerCase();
    if (titleText.contains(cleanQuery)) return true;

    final descText = description?.call(l10n).toLowerCase() ?? '';
    if (descText.contains(cleanQuery)) return true;

    final sectionText = section.title(context).toLowerCase();
    if (sectionText.contains(cleanQuery)) return true;

    return false;
  }
}

final List<SettingSearchItem> settingsSearchRegistry = [
  // --- 常规设置 (General) ---
  SettingSearchItem(
    id: 'general.theme_mode',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.circleHalf, Icons.brightness_6_rounded),
    title: (l10n) => l10n.themeMode,
  ),
  SettingSearchItem(
    id: 'general.icon_style',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.genre, Icons.style_outlined),
    title: (l10n) => l10n.iconStyle,
  ),
  SettingSearchItem(
    id: 'general.theme_color',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.palette, Icons.palette_outlined),
    title: (l10n) => l10n.themeColor,
  ),
  SettingSearchItem(
    id: 'general.language',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.globe, Icons.language_rounded),
    title: (l10n) => l10n.interfaceLanguage,
    description: (l10n) => l10n.interfaceLanguageDescription,
  ),
  SettingSearchItem(
    id: 'general.ui_scale',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.fullscreen, Icons.aspect_ratio_rounded),
    title: (l10n) => l10n.uiDisplayScale,
    description: (l10n) => l10n.uiDisplayScaleDescription,
  ),
  SettingSearchItem(
    id: 'general.collapse_lyrics_buttons',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.rows, Icons.view_sidebar_rounded),
    title: (l10n) => l10n.collapseButtonsInLandscapeLyrics,
    description: (l10n) => l10n.collapseButtonsInLandscapeLyricsDescription,
  ),
  SettingSearchItem(
    id: 'general.expand_portrait_lyrics_controls_on_scroll',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.arrowsOut, Icons.unfold_more_rounded),
    title: (l10n) => l10n.expandPortraitLyricsControlsOnScroll,
    description: (l10n) => l10n.expandPortraitLyricsControlsOnScrollDescription,
  ),
  SettingSearchItem(
    id: 'general.floating_dock_scroll_collapse',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.arrowsIn, Icons.unfold_less_rounded),
    title: (l10n) => l10n.floatingDockScrollCollapse,
    description: (l10n) => l10n.floatingDockScrollCollapseDescription,
  ),
  SettingSearchItem(
    id: 'general.playback_button_layout',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.sliders, Icons.tune_rounded),
    title: (l10n) => l10n.playbackButtonLayoutTitle,
    description: (l10n) => l10n.playbackButtonLayoutDescription,
  ),
  if (AppFeatures.enableAi)
    SettingSearchItem(
      id: 'general.ai_palette',
      section: SettingsSection.general,
      icon: AppIcons.pick(AppIcons.palette, Icons.palette_outlined),
      title: (l10n) => l10n.aiPaletteSettingsGroup,
      description: (l10n) => l10n.aiPaletteVisionModelHint,
    ),
  SettingSearchItem(
    id: 'general.developer_options',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.code, Icons.developer_mode_rounded),
    title: (l10n) => l10n.showDeveloperOptions,
    description: (l10n) => l10n.showDeveloperOptionsDescription,
  ),
  SettingSearchItem(
    id: 'general.immersive_tab_bar',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.stack, Icons.tab_rounded),
    title: (l10n) => l10n.immersiveTabBar,
    description: (l10n) => l10n.immersiveTabBarDescription,
  ),
  if (Platform.isAndroid || Platform.isIOS)
    SettingSearchItem(
      id: 'general.playback_status_bar_mode',
      section: SettingsSection.general,
      icon: AppIcons.pick(AppIcons.fullscreen, Icons.fullscreen_rounded),
      title: (l10n) => l10n.playbackStatusBarMode,
      description: (l10n) => l10n.playbackStatusBarModeDescription,
    ),
  SettingSearchItem(
    id: 'general.open_playback_on_tap',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.playCircle, Icons.play_circle_outline_rounded),
    title: (l10n) => l10n.openPlaybackOnDirectorySongTap,
    description: (l10n) => l10n.openPlaybackOnDirectorySongTapDescription,
  ),
  SettingSearchItem(
    id: 'general.default_lyrics_mode',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.lyrics, Icons.lyrics_rounded),
    title: (l10n) => l10n.defaultToLyricsModeOnPlaybackOpen,
    description: (l10n) => l10n.defaultToLyricsModeOnPlaybackOpenDescription,
  ),
  SettingSearchItem(
    id: 'general.rewind_to_start_on_previous',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.skipPrevious, Icons.skip_previous_rounded),
    title: (l10n) => l10n.rewindToStartOnPrevious,
    description: (l10n) => l10n.rewindToStartOnPreviousDescription,
  ),
  SettingSearchItem(
    id: 'general.waveform_progress_bar',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.waveform, Icons.graphic_eq_rounded),
    title: (l10n) => l10n.progressBarStyle,
    description: (l10n) => l10n.progressBarStyleDescription,
  ),
  SettingSearchItem(
    id: 'general.waveform_long_press_seek',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.fastForward, Icons.fast_forward_rounded),
    title: (l10n) => l10n.enableWaveformLongPressSeek,
    description: (l10n) => l10n.enableWaveformLongPressSeekDescription,
  ),
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) ...[
    SettingSearchItem(
      id: 'general.system_tray',
      section: SettingsSection.general,
      icon: AppIcons.pick(AppIcons.download, Icons.system_update_alt_rounded),
      title: (l10n) => l10n.enableSystemTray,
      description: (l10n) => l10n.enableSystemTrayDescription,
    ),
    SettingSearchItem(
      id: 'general.close_window_action',
      section: SettingsSection.general,
      icon: AppIcons.pick(AppIcons.close, Icons.close_rounded),
      title: (l10n) => l10n.closeWindowActionTitle,
      description: (l10n) => l10n.closeWindowActionDescription,
    ),
  ],
  SettingSearchItem(
    id: 'general.reset_onboarding',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.question, Icons.help_outline_rounded),
    title: (l10n) => l10n.resetOnboarding,
    description: (l10n) => l10n.resetOnboardingDesc,
  ),

  // --- 音频设置 (Audio) ---
  if (Platform.isWindows) ...[
    SettingSearchItem(
      id: 'audio.windows_output',
      section: SettingsSection.audio,
      icon: AppIcons.pick(AppIcons.headphones, Icons.speaker_group_rounded),
      title: (l10n) => l10n.windowsAudioOutputTitle,
      description: (l10n) => l10n.windowsAudioOutputDescription,
    ),
    SettingSearchItem(
      id: 'audio.wasapi_shortcut',
      section: SettingsSection.audio,
      icon: AppIcons.pick(AppIcons.keyboard, Icons.keyboard_rounded),
      title: (l10n) => l10n.wasapiExclusiveShortcutTitle,
      description: (l10n) => l10n.wasapiExclusiveShortcutDescription,
    ),
    SettingSearchItem(
      id: 'audio.device',
      section: SettingsSection.audio,
      icon: AppIcons.pick(AppIcons.volumeHigh, Icons.speaker_rounded),
      title: (l10n) => l10n.audioOutputDeviceTitle,
    ),
    SettingSearchItem(
      id: 'audio.bit_perfect',
      section: SettingsSection.audio,
      icon: AppIcons.pick(AppIcons.magicWand, Icons.auto_fix_high_rounded),
      title: (l10n) => l10n.wasapiBitPerfectTitle,
      description: (l10n) => l10n.wasapiBitPerfectDescription,
    ),
    SettingSearchItem(
      id: 'audio.release_on_pause',
      section: SettingsSection.audio,
      icon: AppIcons.pick(AppIcons.pauseCircle, Icons.pause_circle_outline_rounded),
      title: (l10n) => l10n.wasapiReleaseOnPauseTitle,
      description: (l10n) => l10n.wasapiReleaseOnPauseDescription,
    ),
  ],
  if (Platform.isAndroid) ...[
    SettingSearchItem(
      id: 'audio.android_usb_exclusive',
      section: SettingsSection.audio,
      icon: AppIcons.pick(AppIcons.usb, Icons.usb_rounded),
      title: (l10n) => l10n.androidUsbExclusiveModeTitle,
      description: (l10n) => l10n.androidUsbAudioDescription,
    ),
    SettingSearchItem(
      id: 'audio.android_usb_device',
      section: SettingsSection.audio,
      icon: AppIcons.pick(AppIcons.headphones, Icons.headphones_rounded),
      title: (l10n) => l10n.androidUsbDeviceTitle,
    ),
  ],
  SettingSearchItem(
    id: 'audio.equalizer_bands',
    section: SettingsSection.audio,
    icon: AppIcons.pick(AppIcons.equalizer, Icons.equalizer_rounded),
    title: (l10n) => l10n.equalizerBandCount,
    description: (l10n) => l10n.equalizerBandCountDescription,
  ),
  SettingSearchItem(
    id: 'audio.fade_effect',
    section: SettingsSection.audio,
    icon: AppIcons.pick(AppIcons.waveform, Icons.graphic_eq_rounded),
    title: (l10n) => l10n.enableFadeEffect,
    description: (l10n) => l10n.enableFadeEffectDescription,
  ),
  SettingSearchItem(
    id: 'audio.loudness_normalization',
    section: SettingsSection.audio,
    icon: AppIcons.pick(AppIcons.volumeHigh, Icons.volume_up_rounded),
    title: (l10n) => l10n.loudnessNormalizationTitle,
    description: (l10n) => l10n.loudnessNormalizationDescription,
  ),
  SettingSearchItem(
    id: 'audio.loudness_clipping_protection',
    section: SettingsSection.audio,
    icon: AppIcons.pick(AppIcons.shieldCheck, Icons.shield_outlined),
    title: (l10n) => l10n.loudnessClippingProtectionTitle,
    description: (l10n) => l10n.loudnessClippingProtectionDescription,
  ),
  SettingSearchItem(
    id: 'audio.loudness_multithreaded_analysis',
    section: SettingsSection.audio,
    icon: AppIcons.pick(AppIcons.cpu, Icons.memory_rounded),
    title: (l10n) => l10n.loudnessMultithreadedAnalysisTitle,
    description: (l10n) => l10n.loudnessMultithreadedAnalysisDescription,
  ),
  SettingSearchItem(
    id: 'audio.loudness_backfill',
    section: SettingsSection.audio,
    icon: AppIcons.pick(AppIcons.visualizer, Icons.analytics_outlined),
    title: (l10n) => l10n.loudnessBackfillButton,
  ),

  // --- 网络代理设置 (Proxy) ---
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) ...[
    SettingSearchItem(
      id: 'proxy.mode',
      section: SettingsSection.proxy,
      icon: AppIcons.pick(AppIcons.shieldCheck, Icons.vpn_lock_rounded),
      title: (l10n) => l10n.proxySettingsTitle,
      description: (l10n) => l10n.proxySettingsDescription,
    ),
  ],

  // --- 扫描设置 (Scanning) ---
  SettingSearchItem(
    id: 'scanning.skip_short',
    section: SettingsSection.scanning,
    icon: AppIcons.pick(AppIcons.filter, Icons.filter_list_rounded),
    title: (l10n) => l10n.skipShortAudioDuringScan,
    description: (l10n) => l10n.skipShortAudioDuringScanDescription,
  ),
  SettingSearchItem(
    id: 'scanning.short_threshold',
    section: SettingsSection.scanning,
    icon: AppIcons.pick(AppIcons.timer, Icons.timer_outlined),
    title: (l10n) => l10n.shortAudioScanThreshold,
    description: (l10n) => l10n.shortAudioScanThresholdDescription,
  ),
  SettingSearchItem(
    id: 'scanning.rebuild_index',
    section: SettingsSection.scanning,
    icon: AppIcons.pick(AppIcons.refresh, Icons.restart_alt_rounded),
    title: (l10n) => l10n.rebuildIndex,
    description: (l10n) => l10n.rebuildIndexDescription,
  ),
  SettingSearchItem(
    id: 'scanning.remote_media_folders',
    section: SettingsSection.scanning,
    icon: AppIcons.pick(AppIcons.cloud, Icons.cloud_sync_rounded),
    title: (l10n) => l10n.remoteMediaFolders,
    description: (l10n) => l10n.noIndexedRemoteFoldersDesc,
  ),

  // --- 标签设置 (Tags) ---
  SettingSearchItem(
    id: 'tags.auto_save',
    section: SettingsSection.tags,
    icon: AppIcons.pick(AppIcons.save, Icons.save_rounded),
    title: (l10n) => l10n.autoSaveToSourceFile,
    description: (l10n) => l10n.autoSaveToSourceFileDescription,
  ),

  // --- 转码设置 (Transcode) ---
  SettingSearchItem(
    id: 'transcode.default_format',
    section: SettingsSection.transcode,
    icon: AppIcons.pick(AppIcons.swap, Icons.swap_horiz_rounded),
    title: (l10n) => l10n.transcodeDefaultFormat,
    description: (l10n) => l10n.transcodeSectionDescription,
  ),
  SettingSearchItem(
    id: 'transcode.default_quality',
    section: SettingsSection.transcode,
    icon: AppIcons.pick(AppIcons.waveform, Icons.high_quality_rounded),
    title: (l10n) => l10n.transcodeDefaultQuality,
  ),

  // --- 歌词设置 (Lyrics) ---
  if (AppFeatures.enableAi)
    SettingSearchItem(
      id: 'lyrics.translation_language',
      section: SettingsSection.lyrics,
      icon: AppIcons.pick(AppIcons.translate, Icons.translate_rounded),
      title: (l10n) => l10n.lyricsTranslationTargetLanguageLabel,
      description: (l10n) => l10n.lyricsTranslationTargetLanguageDescription,
    ),
  SettingSearchItem(
    id: 'lyrics.save_method',
    section: SettingsSection.lyrics,
    icon: AppIcons.pick(AppIcons.download, Icons.save_alt_rounded),
    title: (l10n) => l10n.lyricsSaveMethodLabel,
    description: (l10n) => l10n.lyricsSaveMethodDescription,
  ),
  SettingSearchItem(
    id: 'lyrics.timeline_max_history',
    section: SettingsSection.lyrics,
    icon: AppIcons.pick(AppIcons.recentlyPlayed, Icons.history_rounded),
    title: (l10n) => l10n.lyricsTimelineMaxHistoryLabel,
    description: (l10n) => l10n.lyricsTimelineMaxHistoryDescription,
  ),
  SettingSearchItem(
    id: 'lyrics.font',
    section: SettingsSection.lyrics,
    icon: AppIcons.pick(AppIcons.textAa, Icons.font_download_outlined),
    title: (l10n) => l10n.selectLyricsFont,
  ),
  if (Platform.isWindows || Platform.isMacOS) ...[
    SettingSearchItem(
      id: 'lyrics.desktop_lyrics',
      section: SettingsSection.lyrics,
      icon: AppIcons.pick(AppIcons.desktopLyrics, Icons.subtitles_rounded),
      title: (l10n) => l10n.enableDesktopLyrics,
      description: (l10n) => l10n.enableDesktopLyricsDescription,
    ),
    SettingSearchItem(
      id: 'lyrics.desktop_lyrics_lock',
      section: SettingsSection.lyrics,
      icon: AppIcons.pick(AppIcons.lock, Icons.lock_outline_rounded),
      title: (l10n) => l10n.lockDesktopLyrics,
      description: (l10n) => l10n.lockDesktopLyricsDescription,
    ),
    SettingSearchItem(
      id: 'lyrics.desktop_lyrics_translation',
      section: SettingsSection.lyrics,
      icon: AppIcons.pick(AppIcons.translate, Icons.translate_rounded),
      title: (l10n) => l10n.desktopLyricsShowTranslation,
      description: (l10n) => l10n.desktopLyricsShowTranslationDescription,
    ),
    SettingSearchItem(
      id: 'lyrics.desktop_lyrics_background',
      section: SettingsSection.lyrics,
      icon: AppIcons.pick(AppIcons.palette, Icons.contrast_rounded),
      title: (l10n) => l10n.desktopLyricsShowBackground,
      description: (l10n) => l10n.desktopLyricsShowBackgroundDescription,
    ),
  ],
  SettingSearchItem(
    id: 'lyrics.import',
    section: SettingsSection.lyrics,
    icon: AppIcons.pick(AppIcons.download, Icons.download_rounded),
    title: (l10n) => l10n.importLyricsLabel,
    description: (l10n) => l10n.importLyricsDescription,
  ),
  SettingSearchItem(
    id: 'lyrics.export',
    section: SettingsSection.lyrics,
    icon: AppIcons.pick(AppIcons.upload, Icons.upload_rounded),
    title: (l10n) => l10n.exportLyricsLabel,
    description: (l10n) => l10n.exportLyricsDescription,
  ),
  if (AppFeatures.enableAi) ...[
    if (!AppFeatures.aiCustomProviderOnly) ...[
      SettingSearchItem(
        id: 'lyrics.google_ai_key',
        section: SettingsSection.lyrics,
        icon: AppIcons.pick(AppIcons.brain, Icons.psychology_outlined),
        title: (l10n) => l10n.googleAiStudioApiKey,
      ),
      SettingSearchItem(
        id: 'lyrics.openrouter_key',
        section: SettingsSection.lyrics,
        icon: AppIcons.pick(AppIcons.robot, Icons.smart_toy_outlined),
        title: (l10n) => l10n.openRouterApiKey,
      ),
      SettingSearchItem(
        id: 'lyrics.doubao_key',
        section: SettingsSection.lyrics,
        icon: AppIcons.pick(AppIcons.chatText, Icons.chat_bubble_outline_rounded),
        title: (l10n) => l10n.doubaoApiKey,
      ),
      SettingSearchItem(
        id: 'lyrics.deepseek_key',
        section: SettingsSection.lyrics,
        icon: AppIcons.pick(AppIcons.sparkle, Icons.auto_awesome_rounded),
        title: (l10n) => l10n.deepseekApiKey,
      ),
    ],
    SettingSearchItem(
      id: 'lyrics.custom_provider',
      section: SettingsSection.lyrics,
      icon: AppIcons.pick(AppIcons.code, Icons.api_rounded),
      title: (l10n) => l10n.customApiProvider,
    ),
    SettingSearchItem(
      id: 'lyrics.models',
      section: SettingsSection.lyrics,
      icon: AppIcons.pick(AppIcons.cpu, Icons.model_training_rounded),
      title: (l10n) => l10n.geminiModelsSectionTitle,
    ),
  ],

  // --- 声学指纹 (AcoustID) ---
  SettingSearchItem(
    id: 'acoustid.api_key',
    section: SettingsSection.acoustid,
    icon: AppIcons.pick(AppIcons.broadcast, Icons.radar_rounded),
    title: (l10n) => l10n.acoustidApiKeyTitle,
    description: (l10n) => l10n.acoustidApiKeyHelp,
  ),

  // --- Last.fm ---
  SettingSearchItem(
    id: 'lastfm.scrobbling',
    section: SettingsSection.lastFm,
    icon: AppIcons.pick(AppIcons.song, Icons.music_note_rounded),
    title: (l10n) => l10n.lastFmScrobblingEnabledTitle,
    description: (l10n) => l10n.lastFmScrobblingEnabledDescription,
  ),
  SettingSearchItem(
    id: 'lastfm.remote',
    section: SettingsSection.lastFm,
    icon: AppIcons.pick(AppIcons.cloud, Icons.cloud_outlined),
    title: (l10n) => l10n.lastFmScrobbleRemoteTitle,
    description: (l10n) => l10n.lastFmScrobbleRemoteDescription,
  ),
  SettingSearchItem(
    id: 'lastfm.account',
    section: SettingsSection.lastFm,
    icon: AppIcons.pick(AppIcons.artist, Icons.person_outline_rounded),
    title: (l10n) => l10n.lastFmAccountTitle,
    description: (l10n) => l10n.lastFmConnect,
  ),

  // --- 存储与缓存 (Storage) ---
  SettingSearchItem(
    id: 'storage.remote_cache',
    section: SettingsSection.storage,
    icon: AppIcons.pick(AppIcons.cloudDownload, Icons.cloud_download_outlined),
    title: (l10n) => l10n.remoteAudioCache,
    description: (l10n) => l10n.remoteAudioCacheDescription,
  ),
  SettingSearchItem(
    id: 'storage.remote_cache_limit',
    section: SettingsSection.storage,
    icon: AppIcons.pick(AppIcons.database, Icons.storage_rounded),
    title: (l10n) => l10n.remoteCacheLimit,
  ),
  SettingSearchItem(
    id: 'storage.remote_prefetch_count',
    section: SettingsSection.storage,
    icon: AppIcons.pick(AppIcons.swap, Icons.sync_alt_rounded),
    title: (l10n) => l10n.remotePrefetchCount,
    description: (l10n) => l10n.remotePrefetchCountDescription,
  ),
  SettingSearchItem(
    id: 'storage.clear_waveform_cache',
    section: SettingsSection.storage,
    icon: AppIcons.pick(AppIcons.waveform, Icons.graphic_eq_rounded),
    title: (l10n) => l10n.clearWaveformCache,
    description: (l10n) => l10n.clearWaveformCacheDescription,
  ),

  // --- 快捷键 (Shortcuts) ---
  SettingSearchItem(
    id: 'shortcuts.settings',
    section: SettingsSection.shortcuts,
    icon: AppIcons.pick(AppIcons.keyboard, Icons.keyboard_rounded),
    title: (l10n) => l10n.shortcutSettingsTitle,
    description: (l10n) => l10n.shortcutSettingsDescription,
  ),

  // --- Windows (Windows) ---
  if (Platform.isWindows) ...[
    SettingSearchItem(
      id: 'windows.file_association',
      section: SettingsSection.windows,
      icon: AppIcons.pick(AppIcons.export, Icons.open_in_new_rounded),
      title: (l10n) => l10n.fileAssociationTitle,
      description: (l10n) => l10n.fileAssociationDescription,
    ),
    SettingSearchItem(
      id: 'windows.auto_repair_shortcut',
      section: SettingsSection.windows,
      icon: AppIcons.pick(AppIcons.wrench, Icons.build_outlined),
      title: (l10n) => l10n.windowsAutoRepairShortcut,
      description: (l10n) => l10n.windowsAutoRepairShortcutDescription,
    ),
  ],

  // --- 关于 (About) ---
  SettingSearchItem(
    id: 'about.check_updates',
    section: SettingsSection.about,
    icon: AppIcons.pick(AppIcons.download, Icons.system_update_alt_rounded),
    title: (l10n) => l10n.checkForUpdates,
  ),
  if (AppChannel.isGitHubRelease) ...[
    SettingSearchItem(
      id: 'about.auto_check_updates',
      section: SettingsSection.about,
      icon: AppIcons.pick(AppIcons.refresh, Icons.autorenew_rounded),
      title: (l10n) => l10n.autoCheckUpdatesTitle,
      description: (l10n) => l10n.autoCheckUpdatesDescription,
    ),
    SettingSearchItem(
      id: 'about.include_prerelease_updates',
      section: SettingsSection.about,
      icon: Icons.science_outlined,
      title: (l10n) => l10n.includePrereleaseUpdatesTitle,
      description: (l10n) => l10n.includePrereleaseUpdatesDescription,
    ),
  ],
  SettingSearchItem(
    id: 'about.export_logs',
    section: SettingsSection.about,
    icon: AppIcons.pick(AppIcons.fileText, Icons.description_outlined),
    title: (l10n) => l10n.exportLogs,
  ),

  // --- 界面与行为 / 动画与特效 (Animations & effects) ---
  SettingSearchItem(
    id: 'general.playing_indicator_animation',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.waveform, Icons.graphic_eq_rounded),
    title: (l10n) => l10n.playingIndicatorAnimation,
    description: (l10n) => l10n.playingIndicatorAnimationDescription,
  ),
  SettingSearchItem(
    id: 'general.mini_player_spectrum',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.sparkle, Icons.animation),
    title: (l10n) => l10n.miniPlayerSpectrum,
    description: (l10n) => l10n.miniPlayerSpectrumDescription,
  ),
  SettingSearchItem(
    id: 'general.blur_effect',
    section: SettingsSection.general,
    icon: AppIcons.pick(AppIcons.visualizer, Icons.blur_on_rounded),
    title: (l10n) => l10n.blurEffect,
    description: (l10n) => l10n.blurEffectDescription,
  ),
];
