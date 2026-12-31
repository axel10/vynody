/// Internal protocol classification inferred from a user-provided custom Base URL.
///
/// This is used strictly for routing network requests to the matching wire
/// format and should not surface vendor names in custom-only UI.
enum CustomAiProtocol {
  googleAiStudio,
  openRouter,
  doubao,
  openAiCompatible,
}

/// User-configurable wire protocol override for a custom API provider.
enum CustomAiProtocolOverride {
  auto('auto'),
  openAiCompatible('openai'),
  googleAiStudio('gemini');

  const CustomAiProtocolOverride(this.storageValue);

  final String storageValue;

  static CustomAiProtocolOverride fromStorage(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'openai' => CustomAiProtocolOverride.openAiCompatible,
      'gemini' => CustomAiProtocolOverride.googleAiStudio,
      _ => CustomAiProtocolOverride.auto,
    };
  }
}

/// How audio bytes are attached when calling an OpenAI-compatible chat endpoint.
enum CustomOpenAiAudioFormat {
  file('file'),
  inputAudio('input_audio');

  const CustomOpenAiAudioFormat(this.storageValue);

  final String storageValue;

  static CustomOpenAiAudioFormat fromStorage(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'input_audio' => CustomOpenAiAudioFormat.inputAudio,
      _ => CustomOpenAiAudioFormat.file,
    };
  }
}

/// How audio bytes are sent when calling a Gemini-compatible native endpoint.
enum CustomGeminiAudioUploadMode {
  inlineData('inline_data'),
  filesApi('files_api');

  const CustomGeminiAudioUploadMode(this.storageValue);

  final String storageValue;

  static CustomGeminiAudioUploadMode fromStorage(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'files_api' => CustomGeminiAudioUploadMode.filesApi,
      _ => CustomGeminiAudioUploadMode.inlineData,
    };
  }
}

/// Resolves the underlying wire protocol from a custom API [baseUrl] and
/// optional user [protocolOverride].
CustomAiProtocol resolveCustomAiProtocol(
  String baseUrl, {
  CustomAiProtocolOverride protocolOverride = CustomAiProtocolOverride.auto,
}) {
  switch (protocolOverride) {
    case CustomAiProtocolOverride.openAiCompatible:
      return CustomAiProtocol.openAiCompatible;
    case CustomAiProtocolOverride.googleAiStudio:
      return CustomAiProtocol.googleAiStudio;
    case CustomAiProtocolOverride.auto:
      break;
  }

  final trimmed = baseUrl.trim();
  if (trimmed.isEmpty) {
    return CustomAiProtocol.openAiCompatible;
  }

  final lower = trimmed.toLowerCase();
  final uri = Uri.tryParse(trimmed);
  final host = uri?.host.toLowerCase() ?? '';
  final path = uri?.path.toLowerCase() ?? lower;

  if (host.contains('generativelanguage.googleapis.com') ||
      lower.contains('generativelanguage.googleapis.com')) {
    if (path.contains('/openai')) {
      return CustomAiProtocol.openAiCompatible;
    }
    return CustomAiProtocol.googleAiStudio;
  }

  if (host.contains('openrouter.ai') || lower.contains('openrouter.ai')) {
    return CustomAiProtocol.openRouter;
  }

  if (host.contains('volces.com') ||
      host.contains('volcengine.com') ||
      lower.contains('volces.com') ||
      lower.contains('volcengine.com')) {
    return CustomAiProtocol.doubao;
  }

  return CustomAiProtocol.openAiCompatible;
}

/// URL builder helpers for custom-configured AI endpoints.
class CustomAiEndpoints {
  CustomAiEndpoints._();

  static String _stripQueryAndTrailingSlash(String url) {
    var result = url.trim();
    final hashIdx = result.indexOf('#');
    if (hashIdx >= 0) {
      result = result.substring(0, hashIdx);
    }
    final queryIdx = result.indexOf('?');
    if (queryIdx >= 0) {
      result = result.substring(0, queryIdx);
    }
    result = result.trim();
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  static String openAiChatCompletionsUrl(String baseUrl) {
    final base = _stripQueryAndTrailingSlash(baseUrl);
    if (base.isEmpty) {
      return 'https://openrouter.ai/api/v1/chat/completions';
    }
    if (base.toLowerCase().endsWith('/chat/completions')) {
      return base;
    }
    return '$base/chat/completions';
  }

  static String openAiModelsUrl(String baseUrl) {
    final base = _stripQueryAndTrailingSlash(baseUrl);
    if (base.isEmpty) {
      return 'https://openrouter.ai/api/v1/models';
    }
    final lower = base.toLowerCase();
    if (lower.endsWith('/models')) {
      return base;
    }
    if (lower.endsWith('/chat/completions')) {
      return '${base.substring(0, base.length - '/chat/completions'.length)}/models';
    }
    return '$base/models';
  }

  static String googleVersionedBaseUrl(String baseUrl) {
    final base = _stripQueryAndTrailingSlash(baseUrl);
    if (base.isEmpty) {
      return 'https://generativelanguage.googleapis.com/v1beta';
    }
    final normalized = base.replaceFirstMapped(
      RegExp(r'/upload/(v1beta|v1)(?=/|$)', caseSensitive: false),
      (m) => '/${m.group(1)}',
    );
    final match = RegExp(
      r'^(.*?/(?:v1beta|v1))(?:/.*)?$',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (match != null) {
      return match.group(1)!;
    }
    return '$normalized/v1beta';
  }

  static String googleModelsUrl(String baseUrl) {
    return '${googleVersionedBaseUrl(baseUrl)}/models';
  }

  static String googleStreamGenerateContentUrl(
    String baseUrl,
    String modelId,
  ) {
    return '${googleVersionedBaseUrl(baseUrl)}/models/$modelId:streamGenerateContent';
  }

  static String googleGenerateContentUrl(
    String baseUrl,
    String modelId,
  ) {
    return '${googleVersionedBaseUrl(baseUrl)}/models/$modelId:generateContent';
  }

  static String googleUploadFilesUrl(String baseUrl) {
    final versioned = googleVersionedBaseUrl(baseUrl);
    final lower = versioned.toLowerCase();
    if (lower.contains('/upload/')) {
      return '$versioned/files';
    }
    final v1betaIdx = lower.lastIndexOf('/v1beta');
    if (v1betaIdx >= 0) {
      return '${versioned.substring(0, v1betaIdx)}/upload${versioned.substring(v1betaIdx)}/files';
    }
    final v1Idx = lower.lastIndexOf('/v1');
    if (v1Idx >= 0) {
      return '${versioned.substring(0, v1Idx)}/upload${versioned.substring(v1Idx)}/files';
    }
    return '$versioned/upload/v1beta/files';
  }

  static String googleFileStatusUrl(String baseUrl, String fileName) {
    final normalizedName = fileName.startsWith('/')
        ? fileName.substring(1)
        : fileName;
    return '${googleVersionedBaseUrl(baseUrl)}/$normalizedName';
  }

  static String _doubaoApiV3BaseUrl(String baseUrl) {
    final base = _stripQueryAndTrailingSlash(baseUrl);
    if (base.isEmpty) {
      return 'https://ark.cn-beijing.volces.com/api/v3';
    }
    final match = RegExp(
      r'^(.*?/(?:api/v3|v3))(?:/.*)?$',
      caseSensitive: false,
    ).firstMatch(base);
    if (match != null) {
      return match.group(1)!;
    }
    return '$base/api/v3';
  }

  static String doubaoFilesUrl(String baseUrl) {
    return '${_doubaoApiV3BaseUrl(baseUrl)}/files';
  }

  static String doubaoFileStatusUrl(String baseUrl, String fileId) {
    return '${doubaoFilesUrl(baseUrl)}/$fileId';
  }

  static String doubaoResponsesUrl(String baseUrl) {
    return '${_doubaoApiV3BaseUrl(baseUrl)}/responses';
  }
}
