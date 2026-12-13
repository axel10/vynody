import 'dart:io';
import 'package:flutter/foundation.dart';

/// Represents the distribution channel of the application.
enum AppDistributionChannel {
  /// GitHub release / Sideloading (Full-featured version, unlocked by default).
  github,

  /// App Store / Microsoft Store (Managed trial and StoreKit/Store IAP).
  store,
}

/// Global helper to access the application's distribution channel at runtime.
class AppChannel {
  AppChannel._();

  /// Read the channel configured at compile time via `--dart-define=CHANNEL=...`.
  /// Defaults to `github` so standard builds have full access.
  static const String _rawChannel = String.fromEnvironment(
    'CHANNEL',
    defaultValue: 'github',
  );

  /// Backward compatibility with legacy build flags
  static const bool _isStoreBuildLegacy = bool.fromEnvironment(
    'STORE_BUILD',
    defaultValue: false,
  );
  static const bool _isAppStoreBuildLegacy = bool.fromEnvironment(
    'APP_STORE_BUILD',
    defaultValue: false,
  );

  /// Current active distribution channel.
  static AppDistributionChannel get current {
    // iOS is exclusively distributed via App Store, so all iOS builds (including local debug) default to store.
    if (!kIsWeb && Platform.isIOS) {
      return AppDistributionChannel.store;
    }
    if (_isStoreBuildLegacy || _isAppStoreBuildLegacy) {
      return AppDistributionChannel.store;
    }
    final normalized = _rawChannel.trim().toLowerCase();
    if (normalized == 'store' || normalized == 'appstore' || normalized == 'msstore') {
      return AppDistributionChannel.store;
    }
    return AppDistributionChannel.github;
  }

  /// Whether the app is running in GitHub / Community full-featured mode.
  static bool get isGitHubRelease => current == AppDistributionChannel.github;

  /// Whether the app is running in Store mode with trial/pro gates enabled.
  static bool get isStoreRelease => current == AppDistributionChannel.store;
}

/// Compile-time feature flags configured via `--dart-define`.
class AppFeatures {
  AppFeatures._();

  /// Whether AI-powered features (lyrics generation, karaoke conversion,
  /// timeline alignment, and lyric translation) are enabled in this build.
  ///
  /// Defaults to `true`. Xcode archive builds inject `ENABLE_AI=false`.
  static const bool enableAi = bool.fromEnvironment(
    'ENABLE_AI',
    defaultValue: true,
  );

  /// Whether AI features should hide built-in provider brands/preset models
  /// and expose only a single generic custom API configuration.
  static const bool aiCustomProviderOnly = bool.fromEnvironment(
    'AI_CUSTOM_PROVIDER_ONLY',
    defaultValue: false,
  );
}

/// Global configuration for Pro tier and trial periods.
class ProConfig {
  ProConfig._();

  /// Default trial duration in days.
  /// Can also be overridden at compile time via `--dart-define=TRIAL_DAYS=...`.
  static const int trialDays = int.fromEnvironment(
    'TRIAL_DAYS',
    defaultValue: 15,
  );

  /// Microsoft Store Product ID for the main application (used for store review, etc.).
  static const String msStoreProductId = String.fromEnvironment(
    'MS_STORE_PRODUCT_ID',
    defaultValue: '9NMZRZZ6RSD3',
  );

  /// Microsoft Store Add-on (IAP) Store ID for Pro Lifetime (15-day trial & lifetime purchase).
  static const String msStoreAddOnId = String.fromEnvironment(
    'MS_STORE_ADDON_ID',
    defaultValue: '9NS00LQ3KGZN',
  );

  /// In-App Offer Token configured in Partner Center for this add-on.
  static const String msStoreInAppOfferToken = 'pro_lifetime';
}


