import 'package:vynody/player/ai/custom_ai_protocol.dart';

/// Profile for a user-configured custom AI API channel.
///
/// Metadata (all fields except [apiKey]) is persisted as JSON in
/// `SharedPreferences`. The [apiKey] itself is stored separately in
/// `AppSecureStorage` under [apiKeyStorageKeyFor].
final class CustomAiProviderProfile {
  const CustomAiProviderProfile({
    required this.id,
    this.name = '',
    this.baseUrl = '',
    this.apiKey = '',
    this.protocolOverride = CustomAiProtocolOverride.auto,
    this.openAiAudioFormat = CustomOpenAiAudioFormat.file,
    this.geminiAudioUploadMode = CustomGeminiAudioUploadMode.inlineData,
  });

  /// Stable ID used when migrating the legacy single custom provider slot.
  static const String legacyId = 'legacy_custom';

  /// Storage key prefix for per-channel API keys in secure storage.
  static const String apiKeyStorageKeyPrefix = 'custom_provider_api_key_';

  static int _idCounter = 0;

  final String id;
  final String name;
  final String baseUrl;
  final String apiKey;
  final CustomAiProtocolOverride protocolOverride;
  final CustomOpenAiAudioFormat openAiAudioFormat;
  final CustomGeminiAudioUploadMode geminiAudioUploadMode;

  static String generateId() {
    final micros = DateTime.now().microsecondsSinceEpoch;
    _idCounter += 1;
    return 'custom_${micros}_$_idCounter';
  }

  static String apiKeyStorageKeyFor(String id) => '$apiKeyStorageKeyPrefix$id';

  bool get isConfigured => apiKey.trim().isNotEmpty && baseUrl.trim().isNotEmpty;

  /// Resolves the user-facing name for this channel:
  /// 1. Explicit [name] if non-empty.
  /// 2. Host extracted from [baseUrl] (with or without URL scheme).
  /// 3. [fallback].
  String displayName({String fallback = 'Custom'}) {
    final trimmedName = name.trim();
    if (trimmedName.isNotEmpty) {
      return trimmedName;
    }
    final host = extractHost(baseUrl);
    if (host != null && host.isNotEmpty) {
      return host;
    }
    return fallback;
  }

  static String? extractHost(String rawBaseUrl) {
    final raw = rawBaseUrl.trim();
    if (raw.isEmpty) {
      return null;
    }
    var uri = Uri.tryParse(raw);
    if (uri == null || uri.host.trim().isEmpty) {
      uri = Uri.tryParse('https://$raw');
    }
    final host = uri?.host.trim() ?? '';
    return host.isEmpty ? null : host;
  }

  /// Serializes non-secret metadata only. [apiKey] is intentionally excluded.
  Map<String, dynamic> toMetadataJson() {
    return {
      'id': id,
      'name': name.trim(),
      'baseUrl': baseUrl.trim(),
      'protocolOverride': protocolOverride.storageValue,
      'openAiAudioFormat': openAiAudioFormat.storageValue,
      'geminiAudioUploadMode': geminiAudioUploadMode.storageValue,
    };
  }

  factory CustomAiProviderProfile.fromMetadataJson(
    Map<String, dynamic> json, {
    String apiKey = '',
  }) {
    final id = json['id']?.toString().trim() ?? '';
    return CustomAiProviderProfile(
      id: id,
      name: json['name']?.toString().trim() ?? '',
      baseUrl: json['baseUrl']?.toString().trim() ?? '',
      apiKey: apiKey.trim(),
      protocolOverride: CustomAiProtocolOverride.fromStorage(
        json['protocolOverride']?.toString(),
      ),
      openAiAudioFormat: CustomOpenAiAudioFormat.fromStorage(
        json['openAiAudioFormat']?.toString(),
      ),
      geminiAudioUploadMode: CustomGeminiAudioUploadMode.fromStorage(
        json['geminiAudioUploadMode']?.toString(),
      ),
    );
  }

  CustomAiProviderProfile copyWith({
    String? id,
    String? name,
    String? baseUrl,
    String? apiKey,
    CustomAiProtocolOverride? protocolOverride,
    CustomOpenAiAudioFormat? openAiAudioFormat,
    CustomGeminiAudioUploadMode? geminiAudioUploadMode,
  }) {
    return CustomAiProviderProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      protocolOverride: protocolOverride ?? this.protocolOverride,
      openAiAudioFormat: openAiAudioFormat ?? this.openAiAudioFormat,
      geminiAudioUploadMode:
          geminiAudioUploadMode ?? this.geminiAudioUploadMode,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CustomAiProviderProfile &&
            other.id == id &&
            other.name == name &&
            other.baseUrl == baseUrl &&
            other.apiKey == apiKey &&
            other.protocolOverride == protocolOverride &&
            other.openAiAudioFormat == openAiAudioFormat &&
            other.geminiAudioUploadMode == geminiAudioUploadMode;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    baseUrl,
    apiKey,
    protocolOverride,
    openAiAudioFormat,
    geminiAudioUploadMode,
  );
}
