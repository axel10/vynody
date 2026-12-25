import 'package:flutter/material.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/pro/app_channel.dart';

import 'package:vynody/utils/app_icons.dart';
/// Features restricted to Pro tier in Store distribution.
enum ProFeature {
  /// Real-time FFT Audio Spectrum Visualizer
  fftVisualizer,

  /// Dynamic audio waveform progress bar
  waveformBar,

  /// Professional Multi-band Audio Equalizer
  equalizer,

  /// Full-spectrum custom theme colors & color picker
  customThemeColor,

  /// AI word-by-word karaoke lyrics generation, timeline alignment, and translation
  aiLyrics,

  /// AI lyrics real-time translation
  aiTranslation,

  /// Cross-device playlist/lyrics sync & LAN music file sharing
  lanSharing,

  /// Multi-device remote control
  remoteControl,

  /// Audio batch format transcode & export
  transcoder,

  /// Automatic song metadata & tag completion via MusicBrainz
  tagCompletion,

  /// Fluid dynamic mesh animated playback background
  dynamicMeshBackground,

  /// Custom photo and wallpaper playback background
  customImageBackground,

  /// Full-bleed blended artwork playback background for wide maximized/fullscreen displays
  blendedArtworkBackground,

  /// Windows WASAPI Exclusive Mode & Bit-Perfect audio output
  wasapiExclusive,

  /// Android USB DAC Exclusive Mode & Bit-Perfect audio output
  usbAudioExclusive,

  /// Cloud & remote media server streaming & mounting (WebDAV, Navidrome, Jellyfin, SMB)
  cloudLibrary;

  String getTitle(AppLocalizations l10n) {
    switch (this) {
      case ProFeature.fftVisualizer:
        return l10n.proFeatureFftVisualizerTitle;
      case ProFeature.waveformBar:
        return l10n.proFeatureWaveformBarTitle;
      case ProFeature.equalizer:
        return l10n.proFeatureEqualizerTitle;
      case ProFeature.customThemeColor:
        return l10n.proFeatureCustomThemeColorTitle;
      case ProFeature.aiLyrics:
      case ProFeature.aiTranslation:
        return l10n.proFeatureAiLyricsTitle;
      case ProFeature.lanSharing:
        return l10n.proFeatureLanSharingTitle;
      case ProFeature.remoteControl:
        return l10n.proFeatureRemoteControlTitle;
      case ProFeature.transcoder:
        return l10n.proFeatureTranscoderTitle;
      case ProFeature.cloudLibrary:
        return l10n.proFeatureCloudLibraryTitle;
      case ProFeature.tagCompletion:
        return l10n.proFeatureTagCompletionTitle;
      case ProFeature.dynamicMeshBackground:
        return l10n.proFeatureDynamicMeshBackgroundTitle;
      case ProFeature.customImageBackground:
        return l10n.proFeatureCustomImageBackgroundTitle;
      case ProFeature.blendedArtworkBackground:
        return l10n.proFeatureBlendedArtworkBackgroundTitle;
      case ProFeature.wasapiExclusive:
        return l10n.proFeatureWasapiExclusiveTitle;
      case ProFeature.usbAudioExclusive:
        return l10n.proFeatureUsbAudioExclusiveTitle;
    }
  }

  String getDescription(AppLocalizations l10n) {
    switch (this) {
      case ProFeature.fftVisualizer:
        return l10n.proFeatureFftVisualizerDesc;
      case ProFeature.waveformBar:
        return l10n.proFeatureWaveformBarDesc;
      case ProFeature.equalizer:
        return l10n.proFeatureEqualizerDesc;
      case ProFeature.customThemeColor:
        return l10n.proFeatureCustomThemeColorDesc;
      case ProFeature.aiLyrics:
      case ProFeature.aiTranslation:
        return l10n.proFeatureAiLyricsDesc;
      case ProFeature.lanSharing:
        return l10n.proFeatureLanSharingDesc;
      case ProFeature.remoteControl:
        return l10n.proFeatureRemoteControlDesc;
      case ProFeature.transcoder:
        return l10n.proFeatureTranscoderDesc;
      case ProFeature.cloudLibrary:
        return l10n.proFeatureCloudLibraryDesc;
      case ProFeature.tagCompletion:
        return l10n.proFeatureTagCompletionDesc;
      case ProFeature.dynamicMeshBackground:
        return l10n.proFeatureDynamicMeshBackgroundDesc;
      case ProFeature.customImageBackground:
        return l10n.proFeatureCustomImageBackgroundDesc;
      case ProFeature.blendedArtworkBackground:
        return l10n.proFeatureBlendedArtworkBackgroundDesc;
      case ProFeature.wasapiExclusive:
        return l10n.proFeatureWasapiExclusiveDesc;
      case ProFeature.usbAudioExclusive:
        return l10n.proFeatureUsbAudioExclusiveDesc;
    }
  }

  IconData get icon {
    switch (this) {
      case ProFeature.fftVisualizer:
        return AppIcons.pick(AppIcons.waveform, Icons.graphic_eq);
      case ProFeature.waveformBar:
        return AppIcons.pick(AppIcons.visualizer, Icons.waterfall_chart);
      case ProFeature.equalizer:
        return AppIcons.pick(AppIcons.equalizer, Icons.equalizer_rounded);
      case ProFeature.customThemeColor:
        return AppIcons.pick(AppIcons.palette, Icons.palette_rounded);
      case ProFeature.aiLyrics:
      case ProFeature.aiTranslation:
        return AppIcons.pick(AppIcons.sparkle, Icons.auto_awesome);
      case ProFeature.lanSharing:
        return AppIcons.pick(AppIcons.network, Icons.hub);
      case ProFeature.remoteControl:
        return AppIcons.pick(AppIcons.devices, Icons.phonelink);
      case ProFeature.transcoder:
        return AppIcons.pick(AppIcons.swap, Icons.transform);
      case ProFeature.cloudLibrary:
        return AppIcons.pick(AppIcons.cloud, Icons.cloud_outlined);
      case ProFeature.tagCompletion:
        return AppIcons.pick(AppIcons.magicWand, Icons.auto_fix_high_rounded);
      case ProFeature.dynamicMeshBackground:
        return AppIcons.pick(AppIcons.visualizer, Icons.blur_on_rounded);
      case ProFeature.customImageBackground:
        return AppIcons.pick(AppIcons.image, Icons.wallpaper_rounded);
      case ProFeature.blendedArtworkBackground:
        return AppIcons.pick(AppIcons.image, Icons.gradient_rounded);
      case ProFeature.wasapiExclusive:
        return AppIcons.pick(AppIcons.headphones, Icons.speaker_group_rounded);
      case ProFeature.usbAudioExclusive:
        return AppIcons.pick(AppIcons.usb, Icons.usb_rounded);
    }
  }
}

/// Metadata describing a Pro feature for dialog display.
class ProFeatureInfo {
  final ProFeature feature;
  final String title;
  final String description;
  final IconData icon;

  const ProFeatureInfo({
    required this.feature,
    required this.title,
    required this.description,
    required this.icon,
  });

  factory ProFeatureInfo.fromFeature(ProFeature feature, AppLocalizations l10n) {
    return ProFeatureInfo(
      feature: feature,
      title: feature.getTitle(l10n),
      description: feature.getDescription(l10n),
      icon: feature.icon,
    );
  }
}

/// License and trial status for the current installation.
enum LicenseType {
  /// Community full version (GitHub builds, permanent unlimited access)
  unlimitedCommunity,

  /// Active free trial (Store builds)
  activeTrial,

  /// Expired free trial (Store builds, Pro features locked)
  expiredTrial,

  /// Purchased Pro license / subscription (Store builds, permanently unlocked)
  purchasedPro,
}

/// Snapshot of the current license state.
class LicenseState {
  final LicenseType type;
  final int trialTotalDays;
  final int trialDaysRemaining;
  final DateTime? firstLaunchTime;
  final DateTime? trialExpireTime;

  const LicenseState({
    required this.type,
    this.trialTotalDays = ProConfig.trialDays,
    this.trialDaysRemaining = ProConfig.trialDays,
    this.firstLaunchTime,
    this.trialExpireTime,
  });

  /// Whether all Pro features are currently accessible.
  bool get isProUnlocked =>
      type == LicenseType.unlimitedCommunity ||
      type == LicenseType.activeTrial ||
      type == LicenseType.purchasedPro;

  /// Whether the license is permanently unlocked (either community build or paid purchase).
  bool get isPermanentlyUnlocked =>
      type == LicenseType.unlimitedCommunity ||
      type == LicenseType.purchasedPro;

  /// Whether the license is purchased Pro.
  bool get isPurchased => type == LicenseType.purchasedPro;

  /// Whether the app is running in an active trial period.
  bool get isInTrial => type == LicenseType.activeTrial;

  /// Whether the trial has expired without purchase.
  bool get isTrialExpired => type == LicenseType.expiredTrial;

  /// Copy with updated fields.
  LicenseState copyWith({
    LicenseType? type,
    int? trialTotalDays,
    int? trialDaysRemaining,
    DateTime? firstLaunchTime,
    DateTime? trialExpireTime,
  }) {
    return LicenseState(
      type: type ?? this.type,
      trialTotalDays: trialTotalDays ?? this.trialTotalDays,
      trialDaysRemaining: trialDaysRemaining ?? this.trialDaysRemaining,
      firstLaunchTime: firstLaunchTime ?? this.firstLaunchTime,
      trialExpireTime: trialExpireTime ?? this.trialExpireTime,
    );
  }
}
