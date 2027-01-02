import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/audio/equalizer_presets.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/device_info_utils.dart';
import 'package:vynody/utils/secure_storage.dart';
import 'package:vynody/widgets/folder_layout_utils.dart'
    show
        kFolderZoomTierLargeGrid,
        kFolderZoomTierMediumGrid,
        kFolderZoomTierMinimalList,
        kFolderZoomTierStandardList;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsService - API Key Cleared Cleanup', () {
    late SettingsService settingsService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'gemini_api_key': 'test-gemini-key',
        'openrouter_api_key': 'test-openrouter-key',
        'lyrics_generation_primary_provider': 'google_ai_studio',
        'lyrics_generation_primary_model_id': 'gemini-1.5-flash',
        'lyrics_generation_fallback_provider': 'openrouter',
        'lyrics_generation_fallback_model_id': 'google/gemini-2.5-flash',
      });
      final prefs = await SharedPreferences.getInstance();
      settingsService = SettingsService(prefs);
    });

    test('clearing geminiApiKey resets matching generationPrimaryModel to empty model ID and fallback provider', () {
      expect(settingsService.generationPrimaryModel.provider, LyricsAiProvider.googleAiStudio);
      expect(settingsService.generationPrimaryModel.modelId, 'gemini-1.5-flash');

      // Clear geminiApiKey
      settingsService.geminiApiKey = '';

      // The provider should fallback to the remaining valid provider (openRouter)
      // and model ID should be cleared to empty string.
      expect(settingsService.generationPrimaryModel.provider, LyricsAiProvider.openRouter);
      expect(settingsService.generationPrimaryModel.modelId, '');
    });

    test('clearing openRouterApiKey resets matching generationFallbackModel to empty model ID and fallback provider', () {
      expect(settingsService.generationFallbackModel.provider, LyricsAiProvider.openRouter);
      expect(settingsService.generationFallbackModel.modelId, 'google/gemini-2.5-flash');

      // Clear openRouterApiKey
      settingsService.openRouterApiKey = '';

      // Since the only remaining valid provider is googleAiStudio (gemini), it should fallback to googleAiStudio.
      expect(settingsService.generationFallbackModel.provider, LyricsAiProvider.googleAiStudio);
      expect(settingsService.generationFallbackModel.modelId, '');
    });
  });

  group('SettingsService - Auto Set Default Models on Adding API Keys', () {
    late SettingsService settingsService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'lyrics_generation_primary_model_id': '',
        'lyrics_translation_primary_model_id': '',
      });
      final prefs = await SharedPreferences.getInstance();
      settingsService = SettingsService(prefs);
    });

    test('setting non-empty geminiApiKey sets missing primary models to gemini defaults', () {
      expect(settingsService.hasApiKeyForProvider(settingsService.generationPrimaryModel.provider), false);
      expect(settingsService.hasApiKeyForProvider(settingsService.translationPrimaryModel.provider), false);

      settingsService.geminiApiKey = 'new-gemini-key';

      expect(settingsService.generationPrimaryModel.provider, LyricsAiProvider.googleAiStudio);
      expect(settingsService.generationPrimaryModel.modelId, SettingsService.defaultGenerationPrimaryModelId);
      expect(settingsService.translationPrimaryModel.provider, LyricsAiProvider.googleAiStudio);
      expect(settingsService.translationPrimaryModel.modelId, SettingsService.defaultTranslationPrimaryModelId);
    });

    test('setting non-empty openRouterApiKey sets missing primary models to openrouter defaults', () {
      expect(settingsService.hasApiKeyForProvider(settingsService.generationPrimaryModel.provider), false);
      expect(settingsService.hasApiKeyForProvider(settingsService.translationPrimaryModel.provider), false);

      settingsService.openRouterApiKey = 'new-openrouter-key';

      expect(settingsService.generationPrimaryModel.provider, LyricsAiProvider.openRouter);
      expect(settingsService.generationPrimaryModel.modelId, SettingsService.defaultOpenRouterGenerationModelId);
      expect(settingsService.translationPrimaryModel.provider, LyricsAiProvider.openRouter);
      expect(settingsService.translationPrimaryModel.modelId, SettingsService.defaultOpenRouterTranslationModelId);
    });

    test('setting non-empty API key does not overwrite already set primary models', () {
      // Start with openRouter key
      settingsService.openRouterApiKey = 'new-openrouter-key';
      expect(settingsService.generationPrimaryModel.provider, LyricsAiProvider.openRouter);
      expect(settingsService.translationPrimaryModel.provider, LyricsAiProvider.openRouter);

      // Now set gemini API key. It should NOT overwrite the openRouter models since they are already set.
      settingsService.geminiApiKey = 'new-gemini-key';

      expect(settingsService.generationPrimaryModel.provider, LyricsAiProvider.openRouter);
      expect(settingsService.translationPrimaryModel.provider, LyricsAiProvider.openRouter);
    });

    test('default Google AI Studio generation model is gemini-3.1-flash-lite', () {
      expect(SettingsService.defaultGenerationPrimaryModelId, 'gemini-3.1-flash-lite');
    });

    test('default karaoke models are gemini-4-hydrogen', () {
      expect(SettingsService.defaultKaraokePrimaryModelId, 'gemini-4-hydrogen');
      expect(SettingsService.defaultOpenRouterKaraokeModelId, 'google/gemini-4-hydrogen');
    });

    test('ignoreNonRecommendedLyricsModelWarning defaults to false and can be toggled', () {
      expect(settingsService.ignoreNonRecommendedLyricsModelWarning, false);
      settingsService.ignoreNonRecommendedLyricsModelWarning = true;
      expect(settingsService.ignoreNonRecommendedLyricsModelWarning, true);
    });

    test('aiPaletteEnabled defaults to false, toggles, and persists across reload', () async {
      expect(settingsService.aiPaletteEnabled, isFalse);

      settingsService.aiPaletteEnabled = true;
      expect(settingsService.aiPaletteEnabled, isTrue);

      final reloadedPrefs = await SharedPreferences.getInstance();
      final reloadedService = SettingsService(reloadedPrefs);
      expect(reloadedService.aiPaletteEnabled, isTrue);

      reloadedService.aiPaletteEnabled = false;
      expect(reloadedService.aiPaletteEnabled, isFalse);

      final finalPrefs = await SharedPreferences.getInstance();
      final finalService = SettingsService(finalPrefs);
      expect(finalService.aiPaletteEnabled, isFalse);
    });
  });

  group('SettingsService - LAN sharing directory state', () {
    test('reports whether a receive directory has been selected', () async {
      SharedPreferences.setMockInitialValues({
        'lan_sharing_folder_path': '   ',
      });
      final prefs = await SharedPreferences.getInstance();
      final settingsService = SettingsService(prefs);

      expect(settingsService.lanSharingFolderPath, '   ');
      expect(settingsService.hasLanSharingFolderPath, isFalse);

      settingsService.lanSharingFolderPath = '/tmp/vynody-share';

      expect(settingsService.hasLanSharingFolderPath, isTrue);
    });
  });

  group('SettingsService - Regular Window Size Persistence', () {
    test('default value is 1280x720', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settingsService = SettingsService(prefs);

      expect(settingsService.savedRegularWindowSize.width, 1280.0);
      expect(settingsService.savedRegularWindowSize.height, 720.0);
    });

    test('saves and restores size with clamping', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settingsService = SettingsService(prefs);

      settingsService.savedRegularWindowSize = const Size(1024, 768);
      expect(settingsService.savedRegularWindowSize.width, 1024.0);
      expect(settingsService.savedRegularWindowSize.height, 768.0);

      // Verify clamping limits (minimum width 400, height 650)
      settingsService.savedRegularWindowSize = const Size(300, 500);
      expect(settingsService.savedRegularWindowSize.width, 400.0);
      expect(settingsService.savedRegularWindowSize.height, 650.0);
    });
  });

  group('SettingsService - Button Layout Settings', () {
    late SettingsService settingsService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      settingsService = SettingsService(prefs);
    });

    test('default button layout settings are correctly initialized', () {
      expect(settingsService.topButtonsOrder, SettingsService.defaultTopButtonsOrder);
      expect(settingsService.mainControlsLeftButton, SettingsService.defaultMainControlsLeftButton);
      expect(settingsService.mainControlsRightButton, SettingsService.defaultMainControlsRightButton);
      expect(settingsService.lyricsHeaderRightButton, SettingsService.defaultLyricsHeaderRightButton);
    });

    test('updating and resetting button layout settings works as expected', () {
      final customOrder = ['equalizer', 'sleep_timer', 'tag_completion', 'shuffle', 'playlist_mode', 'favorite', 'more'];
      settingsService.topButtonsOrder = customOrder;
      settingsService.mainControlsLeftButton = 'equalizer';
      settingsService.mainControlsRightButton = 'shuffle';
      settingsService.lyricsHeaderRightButton = 'more';

      expect(settingsService.topButtonsOrder, customOrder);
      expect(settingsService.mainControlsLeftButton, 'equalizer');
      expect(settingsService.mainControlsRightButton, 'shuffle');
      expect(settingsService.lyricsHeaderRightButton, 'more');

      settingsService.resetPlaybackButtonsToDefault();

      expect(settingsService.topButtonsOrder, SettingsService.defaultTopButtonsOrder);
      expect(settingsService.mainControlsLeftButton, SettingsService.defaultMainControlsLeftButton);
      expect(settingsService.mainControlsRightButton, SettingsService.defaultMainControlsRightButton);
      expect(settingsService.lyricsHeaderRightButton, SettingsService.defaultLyricsHeaderRightButton);
    });
  });

  group('SettingsService - Immersive Tab Bar Default Setting', () {
    test('defaults to false on Android and iOS', () async {
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        debugDefaultTargetPlatformOverride = platform;
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settings = SettingsService(prefs);
        expect(settings.isImmersiveTabBarEnabled, isFalse,
            reason: 'Should default to false on $platform');
      }
      debugDefaultTargetPlatformOverride = null;
    });

    test('defaults to true on Desktop (macOS, Windows, Linux)', () async {
      for (final platform in [TargetPlatform.macOS, TargetPlatform.windows, TargetPlatform.linux]) {
        debugDefaultTargetPlatformOverride = platform;
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settings = SettingsService(prefs);
        expect(settings.isImmersiveTabBarEnabled, isTrue,
            reason: 'Should default to true on $platform');
      }
      debugDefaultTargetPlatformOverride = null;
    });

    test('expandPortraitLyricsControlsOnScroll defaults to true and can be toggled', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.expandPortraitLyricsControlsOnScroll, isTrue);

      settings.expandPortraitLyricsControlsOnScroll = false;
      expect(settings.expandPortraitLyricsControlsOnScroll, isFalse);

      final restored = SettingsService(prefs);
      expect(restored.expandPortraitLyricsControlsOnScroll, isFalse);
    });
  });

  group('SettingsService - Secure API Key Storage & Migration', () {
    test('reads legacy plaintext SharedPreferences API keys on init', () async {
      SharedPreferences.setMockInitialValues({
        'gemini_api_key': 'legacy-gemini-key',
        'openrouter_api_key': 'legacy-openrouter-key',
      });

      final settings = await SettingsService.init();

      expect(settings.geminiApiKey, 'legacy-gemini-key');
      expect(settings.openRouterApiKey, 'legacy-openrouter-key');
      expect(settings.hasCustomGoogleAiStudioApiKey, isTrue);
      expect(settings.hasCustomOpenRouterApiKey, isTrue);

      // Verify secure storage contains the values
      final secureStorage = AppSecureStorage(settings.prefs);
      expect(await secureStorage.read(key: 'gemini_api_key'), 'legacy-gemini-key');
      expect(await secureStorage.read(key: 'openrouter_api_key'), 'legacy-openrouter-key');
    });

    test('updating and clearing API keys updates secure storage', () async {
      SharedPreferences.setMockInitialValues({});

      final settings = await SettingsService.init();

      expect(settings.doubaoApiKey, '');
      expect(settings.hasCustomDoubaoApiKey, isFalse);

      settings.doubaoApiKey = 'new-doubao-key';
      expect(settings.doubaoApiKey, 'new-doubao-key');
      expect(settings.hasCustomDoubaoApiKey, isTrue);

      final secureStorage = AppSecureStorage(settings.prefs);
      expect(await secureStorage.read(key: 'doubao_api_key'), 'new-doubao-key');

      settings.doubaoApiKey = '';
      expect(settings.doubaoApiKey, '');
      expect(settings.hasCustomDoubaoApiKey, isFalse);
      expect(await secureStorage.read(key: 'doubao_api_key'), isNull);
    });

    test('openPlaybackOnDirectorySongTap defaults to false', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);
      expect(settings.openPlaybackOnDirectorySongTap, isFalse);
    });

    test('themeColor defaults to defaultAppThemeColor and updates correctly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.themeColor, SettingsService.defaultAppThemeColor);

      var notified = false;
      settings.addListener(() {
        notified = true;
      });

      const newColor = Color(0xFF2196F3);
      settings.themeColor = newColor;
      expect(settings.themeColor, newColor);
      expect(notified, isTrue);

      // Verify loaded from stored preferences
      final restoredSettings = SettingsService(prefs);
      expect(restoredSettings.themeColor, newColor);
    });

    test('themeMode defaults to dark on Android and iOS', () async {
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        debugDefaultTargetPlatformOverride = platform;
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settings = SettingsService(prefs);
        expect(settings.themeMode, ThemeMode.dark,
            reason: 'Should default to ThemeMode.dark on $platform');
      }
      debugDefaultTargetPlatformOverride = null;
    });

    test('themeMode defaults to system on Desktop platforms', () async {
      for (final platform in [TargetPlatform.macOS, TargetPlatform.windows, TargetPlatform.linux]) {
        debugDefaultTargetPlatformOverride = platform;
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settings = SettingsService(prefs);
        expect(settings.themeMode, ThemeMode.system,
            reason: 'Should default to ThemeMode.system on $platform');
      }
      debugDefaultTargetPlatformOverride = null;
    });

    test('themeMode persists manual changes across restarts', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      var notified = false;
      settings.addListener(() {
        notified = true;
      });

      settings.themeMode = ThemeMode.light;
      expect(settings.themeMode, ThemeMode.light);
      expect(notified, isTrue);

      final reloaded = SettingsService(prefs);
      expect(reloaded.themeMode, ThemeMode.light);

      settings.themeMode = ThemeMode.system;
      final reloadedSystem = SettingsService(prefs);
      expect(reloadedSystem.themeMode, ThemeMode.system);
    });

    test('customEqPresets persists, saves, and deletes correctly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.customEqPresets, isEmpty);

      final preset1 = EqualizerPresets.createCustomPreset(
        name: 'Preset 1',
        currentGains: [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0],
        targetFreqs: EqualizerPresets.standard10Frequencies,
        bassBoost: 20,
        preamp: 2.5,
      );

      final preset2 = EqualizerPresets.createCustomPreset(
        name: 'Preset 2',
        currentGains: [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
        targetFreqs: EqualizerPresets.standard10Frequencies,
      );

      settings.saveCustomEqPreset(preset1);
      settings.saveCustomEqPreset(preset2);

      expect(settings.customEqPresets.length, 2);
      expect(settings.customEqPresets.first.customName, 'Preset 2');
      expect(settings.customEqPresets.last.customName, 'Preset 1');

      // Verify restored from prefs
      final restoredSettings = SettingsService(prefs);
      expect(restoredSettings.customEqPresets.length, 2);
      expect(restoredSettings.customEqPresets.last.bassBoost, 20);
      expect(restoredSettings.customEqPresets.last.preamp, 2.5);

      // Delete preset
      restoredSettings.deleteCustomEqPreset(preset1.id);
      expect(restoredSettings.customEqPresets.length, 1);
      expect(restoredSettings.customEqPresets.first.id, preset2.id);
    });

    test('equalizer state (enabled, gains, preamp, bassBoost) persists correctly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      // Default values
      expect(settings.equalizerEnabled, isFalse);
      expect(settings.equalizerGains, isEmpty);
      expect(settings.equalizerPreamp, 0.0);
      expect(settings.equalizerBassBoost, 0.0);

      // Modify values
      settings.equalizerEnabled = true;
      settings.equalizerGains = [1.5, -2.0, 3.2, 0.0, 4.0];
      settings.equalizerPreamp = -3.0;
      settings.equalizerBassBoost = 5.0;

      expect(settings.equalizerEnabled, isTrue);
      expect(settings.equalizerGains, [1.5, -2.0, 3.2, 0.0, 4.0]);
      expect(settings.equalizerPreamp, -3.0);
      expect(settings.equalizerBassBoost, 5.0);

      // Verify restored from prefs
      final restoredSettings = SettingsService(prefs);
      expect(restoredSettings.equalizerEnabled, isTrue);
      expect(restoredSettings.equalizerGains, [1.5, -2.0, 3.2, 0.0, 4.0]);
      expect(restoredSettings.equalizerPreamp, -3.0);
      expect(restoredSettings.equalizerBassBoost, 5.0);
    });

    test('remotePrefetchCount defaults to 2 and persists value', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.remotePrefetchCount, 2);

      settings.remotePrefetchCount = 5;
      expect(settings.remotePrefetchCount, 5);

      final restored = SettingsService(prefs);
      expect(restored.remotePrefetchCount, 5);
    });

    test('album, artist, navidrome and remote playlist sort settings default and persist correctly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      // Verify default values
      expect(settings.albumSortField, AlbumSortField.artist);
      expect(settings.albumSortAscending, isTrue);
      expect(settings.artistSortField, ArtistSortField.artist);
      expect(settings.artistSortAscending, isTrue);
      expect(settings.navidromeAlbumSortType, 'alphabeticalByName');
      expect(settings.navidromeArtistSortField, 'name');
      expect(settings.navidromeArtistSortAscending, isTrue);
      expect(settings.remotePlaylistSortField, 'serverOrder');
      expect(settings.remotePlaylistSortAscending, isTrue);

      // Update values
      settings.albumSortField = AlbumSortField.recentAdded;
      settings.albumSortAscending = false;
      settings.artistSortField = ArtistSortField.songCount;
      settings.artistSortAscending = false;
      settings.navidromeAlbumSortType = 'recent';
      settings.navidromeArtistSortField = 'albumCount';
      settings.navidromeArtistSortAscending = false;
      settings.remotePlaylistSortField = 'duration';
      settings.remotePlaylistSortAscending = false;

      expect(settings.albumSortField, AlbumSortField.recentAdded);
      expect(settings.albumSortAscending, isFalse);
      expect(settings.artistSortField, ArtistSortField.songCount);
      expect(settings.artistSortAscending, isFalse);
      expect(settings.navidromeAlbumSortType, 'recent');
      expect(settings.navidromeArtistSortField, 'albumCount');
      expect(settings.navidromeArtistSortAscending, isFalse);
      expect(settings.remotePlaylistSortField, 'duration');
      expect(settings.remotePlaylistSortAscending, isFalse);

      // Verify persistence across restart
      final restored = SettingsService(prefs);
      expect(restored.albumSortField, AlbumSortField.recentAdded);
      expect(restored.albumSortAscending, isFalse);
      expect(restored.artistSortField, ArtistSortField.songCount);
      expect(restored.artistSortAscending, isFalse);
      expect(restored.navidromeAlbumSortType, 'recent');
      expect(restored.navidromeArtistSortField, 'albumCount');
      expect(restored.navidromeArtistSortAscending, isFalse);
      expect(restored.remotePlaylistSortField, 'duration');
      expect(restored.remotePlaylistSortAscending, isFalse);
    });
  });

  group('SettingsService - Progress Bar Style & Migration', () {
    test('defaults to platform default when unconfigured', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(
        settings.progressBarStyle,
        ProgressBarStyleX.defaultForPlatform(),
      );
      expect(settings.isWaveformProgressBarEnabled, isTrue);
    });

    test('migrates legacy isWaveformProgressBarEnabled boolean setting', () async {
      // Legacy case 1: disabled
      SharedPreferences.setMockInitialValues({
        'waveform_progress_bar_enabled': false,
      });
      var prefs = await SharedPreferences.getInstance();
      var settings = SettingsService(prefs);
      expect(settings.progressBarStyle, ProgressBarStyle.standard);
      expect(settings.isWaveformProgressBarEnabled, isFalse);

      // Legacy case 2: enabled
      SharedPreferences.setMockInitialValues({
        'waveform_progress_bar_enabled': true,
      });
      prefs = await SharedPreferences.getInstance();
      settings = SettingsService(prefs);
      expect(settings.progressBarStyle, ProgressBarStyle.scrollingWaveform);
      expect(settings.isWaveformProgressBarEnabled, isTrue);
    });

    test('updates and persists progressBarStyle across styles', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      // Switch to standard
      settings.progressBarStyle = ProgressBarStyle.standard;
      expect(settings.progressBarStyle, ProgressBarStyle.standard);
      expect(settings.isWaveformProgressBarEnabled, isFalse);

      // Switch to scrolling waveform
      settings.progressBarStyle = ProgressBarStyle.scrollingWaveform;
      expect(settings.progressBarStyle, ProgressBarStyle.scrollingWaveform);
      expect(settings.isWaveformProgressBarEnabled, isTrue);

      // Switch to full waveform
      settings.progressBarStyle = ProgressBarStyle.fullWaveform;
      expect(settings.progressBarStyle, ProgressBarStyle.fullWaveform);
      expect(settings.isWaveformProgressBarEnabled, isTrue);

      // Verify persistence
      final restored = SettingsService(prefs);
      expect(restored.progressBarStyle, ProgressBarStyle.fullWaveform);
      expect(restored.isWaveformProgressBarEnabled, isTrue);
    });
  });

  group('SettingsService - Lyrics Fonts', () {
    test('defaults to empty string (system default) and persists custom values', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.lyricsFontFamily, '');
      expect(settings.lyricsLatinFontFamily, '');
      expect(settings.lyricsCjkFontFamily, '');

      settings.lyricsFontFamily = 'LXGW WenKai';
      settings.lyricsLatinFontFamily = 'Inter';
      settings.lyricsCjkFontFamily = 'LXGW WenKai';

      expect(settings.lyricsFontFamily, 'LXGW WenKai');
      expect(settings.lyricsLatinFontFamily, 'Inter');
      expect(settings.lyricsCjkFontFamily, 'LXGW WenKai');

      // Check persistence
      final restored = SettingsService(prefs);
      expect(restored.lyricsFontFamily, 'LXGW WenKai');
      expect(restored.lyricsLatinFontFamily, 'Inter');
      expect(restored.lyricsCjkFontFamily, 'LXGW WenKai');

      // Reset
      settings.resetLyricsFonts();
      expect(settings.lyricsFontFamily, '');
      expect(settings.lyricsLatinFontFamily, '');
      expect(settings.lyricsCjkFontFamily, '');
    });

    test('migrates from legacy lyricsCjkFontFamily if lyricsFontFamily is unset', () async {
      SharedPreferences.setMockInitialValues({
        'lyrics_cjk_font_family': 'LXGW WenKai',
      });
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.lyricsFontFamily, 'LXGW WenKai');
    });

    test('isVisualizerEnabled defaults to false on mobile and true on desktop, and persists changes', () async {
      final initialPlatform = debugDefaultTargetPlatformOverride;
      try {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        SharedPreferences.setMockInitialValues({});
        var prefs = await SharedPreferences.getInstance();
        var settings = SettingsService(prefs);
        expect(settings.isVisualizerEnabled, isFalse);

        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        SharedPreferences.setMockInitialValues({});
        prefs = await SharedPreferences.getInstance();
        settings = SettingsService(prefs);
        expect(settings.isVisualizerEnabled, isFalse);

        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        SharedPreferences.setMockInitialValues({});
        prefs = await SharedPreferences.getInstance();
        settings = SettingsService(prefs);
        expect(settings.isVisualizerEnabled, isTrue);

        settings.isVisualizerEnabled = false;
        expect(settings.isVisualizerEnabled, isFalse);
        expect(prefs.getBool('visualizer_enabled'), isFalse);

        final reloadedSettings = SettingsService(prefs);
        expect(reloadedSettings.isVisualizerEnabled, isFalse);
      } finally {
        debugDefaultTargetPlatformOverride = initialPlatform;
      }
    });

    test('visibleLibraryTabs defaults to all 7 tabs and can be toggled', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.visibleLibraryTabs.length, SettingsService.defaultVisibleLibraryTabs.length);
      expect(settings.isLibraryTabVisible('playlist'), isTrue);

      settings.toggleLibraryTabVisibility('playlist');
      expect(settings.isLibraryTabVisible('playlist'), isFalse);
      expect(settings.visibleLibraryTabs.contains('playlist'), isFalse);

      final reloaded = SettingsService(prefs);
      expect(reloaded.isLibraryTabVisible('playlist'), isFalse);

      reloaded.toggleLibraryTabVisibility('playlist');
      expect(reloaded.isLibraryTabVisible('playlist'), isTrue);
    });

    test('rewindToStartOnPrevious defaults to false and can be toggled', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.rewindToStartOnPrevious, isFalse);

      settings.rewindToStartOnPrevious = true;
      expect(settings.rewindToStartOnPrevious, isTrue);
      expect(prefs.getBool('rewind_to_start_on_previous'), isTrue);

      final reloaded = SettingsService(prefs);
      expect(reloaded.rewindToStartOnPrevious, isTrue);

      reloaded.rewindToStartOnPrevious = false;
      expect(reloaded.rewindToStartOnPrevious, isFalse);
      expect(prefs.getBool('rewind_to_start_on_previous'), isFalse);
    });

    test('showPlaybackTopDragHandle defaults to true, persists, and resets', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.showPlaybackTopDragHandle, isTrue);

      settings.showPlaybackTopDragHandle = false;
      expect(settings.showPlaybackTopDragHandle, isFalse);
      expect(prefs.getBool('show_playback_top_drag_handle'), isFalse);

      final reloaded = SettingsService(prefs);
      expect(reloaded.showPlaybackTopDragHandle, isFalse);

      settings.resetVisualizerAppearance();
      expect(settings.showPlaybackTopDragHandle, isTrue);
    });
  });

  group('SettingsService - ambient motion defaults', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('both ambient motion switches default to enabled on every platform', () async {
      for (final platform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = platform;
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settings = SettingsService(prefs);

        expect(settings.isPlayingIndicatorAnimationEnabled, isTrue,
            reason: '$platform: playing indicator animation should be on by default');
        expect(settings.isMiniPlayerSpectrumEnabled, isTrue,
            reason: '$platform: mini player spectrum should be on by default');
      }
    });

    test('blurEffectEnabled defaults to true only on Apple platforms, false elsewhere', () async {
      for (final platform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = platform;
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settings = SettingsService(prefs);

        final expected = platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
        expect(
          settings.isBlurEffectEnabled,
          expected,
          reason: '$platform: blur effect expected to be $expected by default',
        );
      }
    });

    test('explicit opt-out persists, and resetMotionEffects restores the default', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      settings.isPlayingIndicatorAnimationEnabled = false;
      settings.isMiniPlayerSpectrumEnabled = false;
      settings.isBlurEffectEnabled = true;

      final reloaded = SettingsService(prefs);
      expect(reloaded.isPlayingIndicatorAnimationEnabled, isFalse);
      expect(reloaded.isMiniPlayerSpectrumEnabled, isFalse);
      expect(reloaded.isBlurEffectEnabled, isTrue);

      reloaded.resetMotionEffects();
      expect(reloaded.isPlayingIndicatorAnimationEnabled, isTrue);
      expect(reloaded.isMiniPlayerSpectrumEnabled, isTrue);
      expect(reloaded.isBlurEffectEnabled, isFalse); // Android default is false

      final afterReset = SettingsService(prefs);
      expect(afterReset.isPlayingIndicatorAnimationEnabled, isTrue);
      expect(afterReset.isMiniPlayerSpectrumEnabled, isTrue);
      expect(afterReset.isBlurEffectEnabled, isFalse);
    });

    test('isLyricsBlurEffectEnabled defaults based on platform and device performance tier', () async {
      // 1. Android low-to-mid end device -> default false
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      DevicePerformanceHelper.setLowMidEndCacheForTesting(true);
      SharedPreferences.setMockInitialValues({});
      var prefs = await SharedPreferences.getInstance();
      var settings = SettingsService(prefs);
      expect(settings.isLyricsBlurEffectEnabled, isFalse);

      // 2. Android high-end device -> default true
      DevicePerformanceHelper.setLowMidEndCacheForTesting(false);
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      settings = SettingsService(prefs);
      expect(settings.isLyricsBlurEffectEnabled, isTrue);

      // 3. Non-Android platform (e.g. iOS / macOS / Windows) -> default true
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      DevicePerformanceHelper.setLowMidEndCacheForTesting(true); // even if cache says true, platform is not android
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      settings = SettingsService(prefs);
      expect(settings.isLyricsBlurEffectEnabled, isTrue);

      // 4. Persistence and reset
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      DevicePerformanceHelper.setLowMidEndCacheForTesting(true);
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      settings = SettingsService(prefs);
      expect(settings.isLyricsBlurEffectEnabled, isFalse);
      settings.isLyricsBlurEffectEnabled = true; // explicitly enable
      var reloaded = SettingsService(prefs);
      expect(reloaded.isLyricsBlurEffectEnabled, isTrue);

      reloaded.resetVisualizerAppearance();
      expect(reloaded.isLyricsBlurEffectEnabled, isFalse); // reset to low-end default (false)

      // Clean up testing cache and override
      DevicePerformanceHelper.setLowMidEndCacheForTesting(null);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('SettingsService - Library Zoom & Master-Detail Isolation', () {
    test('master-detail defaults to true and zoom defaults match platform expectations', () async {
      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        debugDefaultTargetPlatformOverride = platform;
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settings = SettingsService(prefs);

        expect(settings.artistMasterDetail, isTrue);
        expect(settings.genreMasterDetail, isTrue);
        expect(settings.yearMasterDetail, isTrue);
        expect(settings.remoteArtistMasterDetail, isTrue);
        expect(settings.remoteGenreMasterDetail, isTrue);

        expect(settings.artistZoomScale, kFolderZoomTierMediumGrid,
            reason: 'Should default to mediumGrid on $platform');
        expect(settings.remoteArtistZoomScale, kFolderZoomTierMediumGrid,
            reason: 'Should default to mediumGrid on $platform');
        expect(settings.genreZoomScale, kFolderZoomTierMinimalList);
        expect(settings.yearZoomScale, kFolderZoomTierMinimalList);
        expect(settings.remoteGenreZoomScale, kFolderZoomTierMinimalList);
      }

      for (final platform in [
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settings = SettingsService(prefs);

        expect(settings.artistZoomScale, kFolderZoomTierLargeGrid,
            reason: 'Should default to largeGrid on $platform');
        expect(settings.remoteArtistZoomScale, kFolderZoomTierLargeGrid,
            reason: 'Should default to largeGrid on $platform');
      }

      debugDefaultTargetPlatformOverride = null;
    });

    test('local and remote master-detail toggles are isolated per page', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      settings.setMasterDetailFor(LibraryZoomScope.artist, false);
      expect(settings.artistMasterDetail, isFalse);
      expect(settings.remoteArtistMasterDetail, isTrue);
      expect(settings.genreMasterDetail, isTrue);
      expect(settings.yearMasterDetail, isTrue);

      settings.setMasterDetailFor(LibraryZoomScope.remoteGenre, false);
      expect(settings.remoteGenreMasterDetail, isFalse);
      expect(settings.genreMasterDetail, isTrue);

      final reloaded = SettingsService(prefs);
      expect(reloaded.artistMasterDetail, isFalse);
      expect(reloaded.remoteArtistMasterDetail, isTrue);
      expect(reloaded.remoteGenreMasterDetail, isFalse);
      expect(reloaded.genreMasterDetail, isTrue);
    });

    test('local and remote zoom scales are isolated per page', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      settings.setZoomScale(LibraryZoomScope.artist, kFolderZoomTierMinimalList);
      expect(settings.artistZoomScale, kFolderZoomTierMinimalList);
      expect(settings.remoteArtistZoomScale, kFolderZoomTierLargeGrid);

      settings.setZoomScale(LibraryZoomScope.remoteAlbum, kFolderZoomTierStandardList);
      expect(settings.remoteAlbumZoomScale, kFolderZoomTierStandardList);
      expect(settings.albumZoomScale, kFolderZoomTierLargeGrid);

      settings.setZoomScale(LibraryZoomScope.remoteFolder, kFolderZoomTierMinimalList);
      expect(settings.remoteFolderZoomScale, kFolderZoomTierMinimalList);
      expect(settings.folderZoomScale, kFolderZoomTierLargeGrid);

      settings.setZoomScale(LibraryZoomScope.remotePlaylist, kFolderZoomTierStandardList);
      settings.setZoomScale(LibraryZoomScope.remotePlaylistDetail, kFolderZoomTierMinimalList);
      expect(settings.remotePlaylistZoomScale, kFolderZoomTierStandardList);
      expect(settings.remotePlaylistDetailZoomScale, kFolderZoomTierMinimalList);
      expect(settings.folderZoomScale, kFolderZoomTierLargeGrid);

      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('SettingsService - IconStyle', () {
    tearDown(() {
      AppIcons.setUseDesktopIcons(null);
    });

    test('defaults to platform icon style and syncs AppIcons', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      final expectedDefault = AppIconStyleX.defaultForPlatform();
      expect(settings.iconStyle, expectedDefault);
      expect(
        AppIcons.isDesktopPlatform,
        expectedDefault == AppIconStyle.desktop,
      );
    });

    test('persists iconStyle and updates AppIcons.pick immediately', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      settings.iconStyle = AppIconStyle.mobile;
      expect(settings.iconStyle, AppIconStyle.mobile);
      expect(AppIcons.isDesktopPlatform, isFalse);
      expect(
        AppIcons.pick(AppIcons.settings, Icons.settings),
        Icons.settings,
      );

      final reloaded = SettingsService(prefs);
      expect(reloaded.iconStyle, AppIconStyle.mobile);
      expect(AppIcons.isDesktopPlatform, isFalse);

      reloaded.iconStyle = AppIconStyle.desktop;
      expect(reloaded.iconStyle, AppIconStyle.desktop);
      expect(AppIcons.isDesktopPlatform, isTrue);
      expect(
        AppIcons.pick(AppIcons.settings, Icons.settings),
        AppIcons.settings,
      );
    });

    test('falls back to platform default on invalid stored value', () {
      expect(
        AppIconStyleX.fromStorageValue('unknown_style'),
        AppIconStyleX.defaultForPlatform(),
      );
      expect(AppIconStyleX.fromStorageValue('desktop'), AppIconStyle.desktop);
      expect(AppIconStyleX.fromStorageValue('mobile'), AppIconStyle.mobile);
    });
  });

  group('SettingsService - Lyrics font scale baseline migration', () {
    test('keeps unset scale at new default 1.0', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.lyricsFontScale, 1.0);
      expect(prefs.getBool('lyrics_font_scale_baseline_90_migrated'), isTrue);
    });

    test('keeps stored default 1.0 at new default 1.0', () async {
      SharedPreferences.setMockInitialValues({
        'lyrics_font_scale_apple': 1.0,
      });
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      expect(settings.lyricsFontScale, 1.0);
    });

    test('converts manually adjusted apple scale to new 90% baseline once', () async {
      SharedPreferences.setMockInitialValues({
        'lyrics_font_scale_apple': 0.9,
      });
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);

      // 0.9 / 0.9 = 1.0
      expect(settings.lyricsFontScale, 1.0);

      // Changing scale and reloading should not re-migrate
      settings.lyricsFontScale = 1.2;
      final reloaded = SettingsService(prefs);
      expect(reloaded.lyricsFontScale, 1.2);
    });

    test('converts legacy lyrics_font_scale key and clamps to max', () async {
      SharedPreferences.setMockInitialValues({
        'lyrics_font_scale': 1.2,
      });
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsService(prefs);
      // 1.2 / 0.9 = 1.333 -> 1.3
      expect(settings.lyricsFontScale, 1.3);

      SharedPreferences.setMockInitialValues({
        'lyrics_font_scale_apple': 1.5,
      });
      final prefs2 = await SharedPreferences.getInstance();
      final settings2 = SettingsService(prefs2);
      // 1.5 / 0.9 = 1.667 -> clamped to 1.5
      expect(settings2.lyricsFontScale, 1.5);
    });
  });
}

