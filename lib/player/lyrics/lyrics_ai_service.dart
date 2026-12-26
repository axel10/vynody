import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart'
    show
        CancelToken,
        DioException,
        DioExceptionType,
        Headers,
        Options,
        RequestOptions,
        ResponseType;
import 'package:flutter/foundation.dart';

import 'package:vynody/utils/lrc_utils.dart';
import 'package:vynody/utils/localized_text.dart';
import 'package:vynody/utils/network_client.dart';
import 'package:vynody/player/ai/custom_ai_protocol.dart';
import 'package:vynody/player/ai/custom_ai_provider_profile.dart';
import 'package:vynody/player/lyrics/lyrics_ai_api_client.dart';
import 'package:vynody/player/lyrics/lyrics_ai_doubao.dart';
import 'package:vynody/player/lyrics/lyrics_ai_openrouter.dart';
import 'package:vynody/player/lyrics/lyrics_ai_shared.dart';
import 'package:vynody/player/lyrics/lyrics_ai_stream_parser.dart';
import 'package:vynody/player/lyrics/lyrics_ai_temp_files.dart';
import 'package:vynody/player/lyrics/lyrics_generation_result.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:audio_core/audio_core.dart';
import 'package:path/path.dart' as p;
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:flutter_taglib/flutter_taglib.dart' as taglib;
import 'package:vynody/models/music_file.dart';
import 'package:vynody/player/remote/proxy/remote_media_resolver.dart';
import 'package:vynody/transcode/transcode_models.dart';
import 'package:vynody/transcode/transcode_service.dart';

final class LyricsAiRuntimeConfig {
  const LyricsAiRuntimeConfig({
    required this.generationPrimaryModel,
    required this.generationFallbackModel,
    this.karaokePrimaryModel = const LyricsAiModelSelection(
      provider: LyricsAiProvider.googleAiStudio,
      modelId: '',
    ),
    this.karaokeFallbackModel = const LyricsAiModelSelection(
      provider: LyricsAiProvider.googleAiStudio,
      modelId: '',
    ),
    required this.translationPrimaryModel,
    required this.translationFallbackModel,
    required this.geminiApiKey,
    required this.openRouterApiKey,
    required this.doubaoApiKey,
    required this.deepseekApiKey,
    this.customProviderApiKey = '',
    this.customProviderBaseUrl = '',
    this.customProviderName = '',
    this.customProviderProtocol = CustomAiProtocolOverride.auto,
    this.customProviderOpenAiAudioFormat = CustomOpenAiAudioFormat.file,
    this.customProviderGeminiAudioUploadMode =
        CustomGeminiAudioUploadMode.inlineData,
    this.customProviders = const [],
  });

  final LyricsAiModelSelection generationPrimaryModel;
  final LyricsAiModelSelection generationFallbackModel;
  final LyricsAiModelSelection karaokePrimaryModel;
  final LyricsAiModelSelection karaokeFallbackModel;
  final LyricsAiModelSelection translationPrimaryModel;
  final LyricsAiModelSelection translationFallbackModel;
  final String geminiApiKey;
  final String openRouterApiKey;
  final String doubaoApiKey;
  final String deepseekApiKey;
  final String customProviderApiKey;
  final String customProviderBaseUrl;
  final String customProviderName;
  final CustomAiProtocolOverride customProviderProtocol;
  final CustomOpenAiAudioFormat customProviderOpenAiAudioFormat;
  final CustomGeminiAudioUploadMode customProviderGeminiAudioUploadMode;
  final List<CustomAiProviderProfile> customProviders;

  CustomAiProviderProfile? resolveCustomProvider(String? customProviderId) {
    final normalizedId = customProviderId?.trim() ?? '';
    if (normalizedId.isNotEmpty) {
      for (final profile in customProviders) {
        if (profile.id == normalizedId) {
          return profile;
        }
      }
    }
    if (customProviders.isNotEmpty) {
      return customProviders.first;
    }
    if (customProviderApiKey.trim().isNotEmpty ||
        customProviderBaseUrl.trim().isNotEmpty ||
        customProviderName.trim().isNotEmpty) {
      return CustomAiProviderProfile(
        id: CustomAiProviderProfile.legacyId,
        name: customProviderName,
        baseUrl: customProviderBaseUrl,
        apiKey: customProviderApiKey,
        protocolOverride: customProviderProtocol,
        openAiAudioFormat: customProviderOpenAiAudioFormat,
        geminiAudioUploadMode: customProviderGeminiAudioUploadMode,
      );
    }
    return null;
  }

  String apiKeyForSelection(LyricsAiModelSelection selection) {
    if (selection.provider == LyricsAiProvider.custom) {
      return resolveCustomProvider(selection.customProviderId)?.apiKey ?? '';
    }
    return apiKeyForProvider(selection.provider);
  }

  String apiKeyForProvider(LyricsAiProvider provider) {
    return switch (provider) {
      LyricsAiProvider.googleAiStudio => geminiApiKey,
      LyricsAiProvider.openRouter => openRouterApiKey,
      LyricsAiProvider.doubao => doubaoApiKey,
      LyricsAiProvider.deepseek => deepseekApiKey,
      LyricsAiProvider.custom =>
        resolveCustomProvider(null)?.apiKey ?? customProviderApiKey,
    };
  }

  String get activeGenerationProviderTag =>
      generationPrimaryModel.provider.storageValue;
}

class _LyricsGenerationOutcome {
  const _LyricsGenerationOutcome({required this.result});

  final LyricsGenerationResult result;
}

class _LocalFileNotFoundException implements Exception {}

class LyricsAiService {
  LyricsAiService({
    NetworkClient? client,
    required LyricsAiRuntimeConfig Function() readConfig,
    TranscodeService? transcodeService,
    Future<RemoteMediaResolver> Function()? remoteMediaResolver,
  }) : _client = client ?? NetworkClient.instance,
       _readConfig = readConfig,
       _geminiApiClient = GeminiLyricsApiClient(client: client),
       _doubaoClient = LyricsAiDoubaoClient(
         client: client,
         streamParser: LyricsAiStreamTextParser(),
         transcodeService: transcodeService,
       ),
       _openRouterClient = LyricsAiOpenRouterClient(
         client: client,
         streamParser: LyricsAiStreamTextParser(),
       ),
       _transcodeService = transcodeService ?? TranscodeService(),
       _remoteMediaResolver = remoteMediaResolver;

  final NetworkClient _client;
  final LyricsAiRuntimeConfig Function() _readConfig;
  final GeminiLyricsApiClient _geminiApiClient;
  final LyricsAiDoubaoClient _doubaoClient;
  final LyricsAiOpenRouterClient _openRouterClient;
  final LyricsAiStreamTextParser _streamParser = LyricsAiStreamTextParser();
  final TranscodeService _transcodeService;
  final Future<RemoteMediaResolver> Function()? _remoteMediaResolver;
  static const int maxGenerationRetries = 2;
  static const int maxGenerationAttempts = maxGenerationRetries + 1;

  LyricsAiModelSelection get _generationPrimaryModel =>
      _readConfig().generationPrimaryModel;
  LyricsAiModelSelection get _generationFallbackModel =>
      _readConfig().generationFallbackModel;
  LyricsAiModelSelection get _karaokePrimaryModel =>
      _readConfig().karaokePrimaryModel;
  LyricsAiModelSelection get _karaokeFallbackModel =>
      _readConfig().karaokeFallbackModel;
  LyricsAiModelSelection get _translationPrimaryModel =>
      _readConfig().translationPrimaryModel;
  LyricsAiModelSelection get _translationFallbackModel =>
      _readConfig().translationFallbackModel;

  LyricsAiRuntimeConfig get _config => _readConfig();

  String get currentGenerationModelLabel {
    return _modelLabel(_generationPrimaryModel);
  }

  String get currentKaraokeModelLabel {
    final effectiveModel = _karaokePrimaryModel.modelId.trim().isNotEmpty
        ? _karaokePrimaryModel
        : _generationPrimaryModel;
    return _modelLabel(effectiveModel);
  }

  String get currentTranslationModelLabel {
    final effectiveModel = _translationPrimaryModel.modelId.trim().isNotEmpty
        ? _translationPrimaryModel
        : _generationPrimaryModel;
    return _modelLabel(effectiveModel);
  }

  String get currentGenerationProviderTag =>
      _config.activeGenerationProviderTag;

  String _googleModelLabel(String modelId) {
    return 'Google AI Studio · ${SettingsService.lyricsModelDisplayName(modelId)}';
  }

  String _doubaoModelLabel(String modelId) {
    return '豆包 · ${SettingsService.lyricsModelDisplayName(modelId)}';
  }

  String _openRouterModelLabel(String modelId) {
    return 'OpenRouter · ${SettingsService.lyricsModelDisplayName(modelId)}';
  }

  String _deepSeekModelLabel(String modelId) {
    return 'DeepSeek · ${SettingsService.lyricsModelDisplayName(modelId)}';
  }

  String _modelLabel(LyricsAiModelSelection selection) {
    return switch (selection.provider) {
      LyricsAiProvider.googleAiStudio => _googleModelLabel(selection.modelId),
      LyricsAiProvider.doubao => _doubaoModelLabel(selection.modelId),
      LyricsAiProvider.openRouter => _openRouterModelLabel(selection.modelId),
      LyricsAiProvider.deepseek => _deepSeekModelLabel(selection.modelId),
      LyricsAiProvider.custom => _customModelLabel(selection),
    };
  }

  String get customProviderNameDisplay {
    final profile = _config.resolveCustomProvider(null);
    if (profile != null) {
      return profile.displayName(fallback: _l10n().custom);
    }
    return _l10n().custom;
  }

  String _customModelLabel(LyricsAiModelSelection selection) {
    final profile = _config.resolveCustomProvider(selection.customProviderId);
    final name = profile != null
        ? profile.displayName(fallback: _l10n().custom)
        : customProviderNameDisplay;
    return '$name · ${SettingsService.lyricsModelDisplayName(selection.modelId)}';
  }

  String _providerLabel(LyricsAiProvider provider) {
    return provider.displayName;
  }

  String _missingApiKeyMessage(
    LyricsAiProvider provider, {
    required String action,
  }) {
    final providerName = _providerLabel(provider);
    return _l10n().missingApiKeyForAction(action, providerName);
  }

  static String get _googleServerFlakyMessage => _l10n().googleServerFlaky;

  bool _shouldUseGoogleServerFlakyMessage(Object error) {
    if (error is DioException) {
      final message = error.message?.trim();
      return message == null || message.isEmpty;
    }

    return false;
  }

  Future<String?> translateLyricsStream({
    required String lyrics,
    String targetLanguageCode = 'zh',
    void Function(List<String> translatedLines, String translatedText)?
    onProgress,
    void Function(String? modelLabel)? onModelLabelChanged,
    void Function(String stage)? onStageChanged,
    String? modelId,
    CancelToken? cancelToken,
  }) async {
    final preparedLyrics = LyricsAiTranslationTextHelper.prepareSourceLyrics(
      lyrics,
    );
    final sourceLines = preparedLyrics.sourceLines;
    final blankLineIndexes = preparedLyrics.blankLineIndexes;
    final targetLineCount = preparedLyrics.targetLineCount;
    if (targetLineCount == 0) {
      debugPrint('[LyricsAi] no usable lyrics after stripping timestamps.');
      return _l10n().noLyricsAvailableForTranslation;
    }
    final prompt = LyricsAiPromptBuilder.buildTranslateLyricsPrompt(
      lyrics: LyricsAiTranslationTextHelper.normalizeSourceLyrics(lyrics),
      targetLanguageCode: targetLanguageCode,
    );
    _logTranslationRequest(
      providerLabel: 'LyricsAiService',
      modelId: modelId?.trim().isNotEmpty == true
          ? modelId!.trim()
          : _translationPrimaryModel.modelId,
      targetLanguageCode: targetLanguageCode,
      prompt: prompt,
    );
    final candidates = <LyricsAiModelSelection>[
      LyricsAiModelSelection(
        provider: _translationPrimaryModel.provider,
        modelId: modelId?.trim().isNotEmpty == true
            ? modelId!.trim()
            : _translationPrimaryModel.modelId,
        customProviderId: _translationPrimaryModel.customProviderId,
      ),
      if (_translationFallbackModel.modelId.trim().isNotEmpty)
        _translationFallbackModel,
    ];

    String? lastError;
    for (final candidate in candidates) {
      if (cancelToken?.isCancelled == true) {
        return 'cancelled';
      }
      final apiKey = _config.apiKeyForSelection(candidate).trim();
      if (apiKey.isEmpty) {
        lastError = _missingApiKeyMessage(
          candidate.provider,
          action: _l10n().translateLyricsAction,
        );
        continue;
      }
      final customProfile = candidate.provider == LyricsAiProvider.custom
          ? _config.resolveCustomProvider(candidate.customProviderId)
          : null;
      onModelLabelChanged?.call(_modelLabel(candidate));
      onStageChanged?.call('requesting');
      final error = await switch (candidate.provider) {
        LyricsAiProvider.googleAiStudio => _translateWithGoogleAiStudio(
          apiKey: apiKey,
          modelId: candidate.modelId,
          prompt: prompt,
          sourceLines: sourceLines,
          blankLineIndexes: blankLineIndexes,
          targetLineCount: targetLineCount,
          onStageChanged: onStageChanged,
          onProgress: onProgress,
          cancelToken: cancelToken,
        ),
        LyricsAiProvider.openRouter => _translateWithOpenRouter(
          apiKey: apiKey,
          modelId: candidate.modelId,
          prompt: prompt,
          sourceLines: sourceLines,
          blankLineIndexes: blankLineIndexes,
          targetLineCount: targetLineCount,
          onStageChanged: onStageChanged,
          onProgress: onProgress,
          cancelToken: cancelToken,
        ),
        LyricsAiProvider.doubao => _doubaoClient.translateLyricsStream(
          apiKey: apiKey,
          lyrics: lyrics,
          modelId: candidate.modelId,
          targetLanguageCode: targetLanguageCode,
          onStageChanged: onStageChanged,
          onProgress: onProgress,
          cancelToken: cancelToken,
        ),
        LyricsAiProvider.deepseek => _translateWithDeepSeek(
          apiKey: apiKey,
          modelId: candidate.modelId,
          prompt: prompt,
          sourceLines: sourceLines,
          blankLineIndexes: blankLineIndexes,
          targetLineCount: targetLineCount,
          onStageChanged: onStageChanged,
          onProgress: onProgress,
          cancelToken: cancelToken,
        ),
        LyricsAiProvider.custom =>
          customProfile == null || customProfile.baseUrl.trim().isEmpty
              ? Future<String?>.value(_l10n().customProviderNoBaseUrl)
              : resolveCustomAiProtocol(
                      customProfile.baseUrl,
                      protocolOverride: customProfile.protocolOverride,
                    ) ==
                    CustomAiProtocol.googleAiStudio
              ? _translateWithGoogleAiStudio(
                apiKey: apiKey,
                modelId: candidate.modelId,
                baseUrl: customProfile.baseUrl,
                prompt: prompt,
                sourceLines: sourceLines,
                blankLineIndexes: blankLineIndexes,
                targetLineCount: targetLineCount,
                onStageChanged: onStageChanged,
                onProgress: onProgress,
                cancelToken: cancelToken,
              )
              : _translateWithCustomProvider(
                apiKey: apiKey,
                profile: customProfile,
                modelId: candidate.modelId,
                prompt: prompt,
                sourceLines: sourceLines,
                blankLineIndexes: blankLineIndexes,
                targetLineCount: targetLineCount,
                onStageChanged: onStageChanged,
                onProgress: onProgress,
                cancelToken: cancelToken,
              ),
      };
      if (error == null) {
        return null;
      }
      if (error == 'cancelled') {
        return error;
      }
      lastError = error;
    }
    return lastError ??
        _l10n().unknownTranslationError;
  }

  Future<LyricsGenerationResult> generateLyricsFromFile({
    required String filePath,
    String? songTitle,
    String? modelId,
    void Function(String? modelLabel)? onModelLabelChanged,
    void Function(double progress)? onUploadProgress,
    void Function(String stage)? onStageChanged,
    void Function(String partialText, bool isFinal)? onProgress,
    CancelToken? cancelToken,
  }) async {
    _PreparedAudio? preparedAudio;
    try {
      try {
        preparedAudio = await _resolveAndPrepareAudioFile(
          filePath: filePath,
          songTitle: songTitle,
          onStageChanged: onStageChanged,
          onUploadProgress: onUploadProgress,
          cancelToken: cancelToken,
        );
      } on _LocalFileNotFoundException {
        debugPrint('[LyricsAi] file not found for generation: $filePath');
        return LyricsGenerationResult.failure(
          _l10n().localSongFileNotFoundForGeneration,
        );
      }

      final activeFile = preparedAudio.file;
      final activePath = activeFile.path;

      final normalizedTitle = songTitle?.trim();
      final prompt = LyricsAiPromptBuilder.buildGenerateLyricsPrompt(
        songTitle: normalizedTitle,
      );
      final candidates = <LyricsAiModelSelection>[
        LyricsAiModelSelection(
          provider: _generationPrimaryModel.provider,
          modelId: modelId?.trim().isNotEmpty == true
              ? modelId!.trim()
              : _generationPrimaryModel.modelId,
          customProviderId: _generationPrimaryModel.customProviderId,
        ),
        if (_generationFallbackModel.modelId.trim().isNotEmpty)
          _generationFallbackModel,
      ];
      String? lastError;
      for (final candidate in candidates) {
        if (cancelToken?.isCancelled == true) {
          throw DioException(
            requestOptions: RequestOptions(path: filePath),
            type: DioExceptionType.cancel,
          );
        }
        final apiKey = _config.apiKeyForSelection(candidate).trim();
        if (apiKey.isEmpty) {
          lastError = _missingApiKeyMessage(
            candidate.provider,
            action: _l10n().generateLyricsAction,
          );
          continue;
        }
        onModelLabelChanged?.call(_modelLabel(candidate));
        final result = switch (candidate.provider) {
          LyricsAiProvider.googleAiStudio => await _generateWithGoogleAiStudio(
            file: activeFile,
            apiKey: apiKey,
            modelId: candidate.modelId,
            prompt: prompt,
            preserveTimestamps: true,
            onStageChanged: onStageChanged,
            onUploadProgress: onUploadProgress,
            onProgress: onProgress,
            cancelToken: cancelToken,
          ),
          LyricsAiProvider.openRouter =>
            await _openRouterClient.generateLyricsFromFile(
              apiKey: apiKey,
              modelId: candidate.modelId,
              filePath: activePath,
              songTitle: songTitle,
              onUploadProgress: onUploadProgress,
              onStageChanged: onStageChanged,
              onProgress: onProgress,
              cancelToken: cancelToken,
            ),
          LyricsAiProvider.doubao => await _doubaoClient.generateLyricsFromFile(
            apiKey: apiKey,
            modelId: candidate.modelId,
            filePath: activePath,
            songTitle: songTitle,
            onUploadProgress: onUploadProgress,
            onStageChanged: onStageChanged,
            onProgress: onProgress,
            cancelToken: cancelToken,
          ),
          LyricsAiProvider.deepseek => LyricsGenerationResult.failure(
            _l10n().deepseekOnlyTranslation,
          ),
          LyricsAiProvider.custom => await _generateWithCustomProvider(
            apiKey: apiKey,
            profile: _config.resolveCustomProvider(candidate.customProviderId),
            file: activeFile,
            modelId: candidate.modelId,
            prompt: prompt,
            songTitle: songTitle,
            onStageChanged: onStageChanged,
            onUploadProgress: onUploadProgress,
            onProgress: onProgress,
            cancelToken: cancelToken,
          ),
        };
        if (result.isSuccess) {
          return _normalizeGenerationResult(result);
        }
        lastError = result.errorMessage;
      }
      return LyricsGenerationResult.failure(
        lastError ??
            _l10n().unknownGenerationError,
      );
    } finally {
      await preparedAudio?.dispose();
    }
  }

  Future<LyricsGenerationResult> generateTimelineFromLyrics({
    required String filePath,
    required String lyrics,
    String? songTitle,
    String? modelId,
    void Function(String? modelLabel)? onModelLabelChanged,
    void Function(double progress)? onUploadProgress,
    void Function(String stage)? onStageChanged,
    void Function(String partialText, bool isFinal)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final normalizedLyrics = lyrics.trim();
    if (normalizedLyrics.isEmpty) {
      debugPrint('[LyricsAi] no usable lyrics for timeline generation.');
      return LyricsGenerationResult.failure(
        _l10n().noLyricsForTimelineGeneration,
      );
    }

    _PreparedAudio? preparedAudio;
    try {
      try {
        preparedAudio = await _resolveAndPrepareAudioFile(
          filePath: filePath,
          songTitle: songTitle,
          onStageChanged: onStageChanged,
          onUploadProgress: onUploadProgress,
          cancelToken: cancelToken,
        );
      } on _LocalFileNotFoundException {
        debugPrint('[LyricsAi] file not found for timeline: $filePath');
        return LyricsGenerationResult.failure(
          _l10n().localSongFileNotFoundForTimeline,
        );
      }

      final activeFile = preparedAudio.file;
      final activePath = activeFile.path;

      final prompt = LyricsAiPromptBuilder.buildGenerateTimelinePrompt(
        lyrics: normalizedLyrics,
      );
      final candidates = <LyricsAiModelSelection>[
        LyricsAiModelSelection(
          provider: _generationPrimaryModel.provider,
          modelId: modelId?.trim().isNotEmpty == true
              ? modelId!.trim()
              : _generationPrimaryModel.modelId,
          customProviderId: _generationPrimaryModel.customProviderId,
        ),
        if (_generationFallbackModel.modelId.trim().isNotEmpty)
          _generationFallbackModel,
      ];

      String? lastError;
      for (final candidate in candidates) {
        if (cancelToken?.isCancelled == true) {
          throw DioException(
            requestOptions: RequestOptions(path: filePath),
            type: DioExceptionType.cancel,
          );
        }
        final apiKey = _config.apiKeyForSelection(candidate).trim();
        if (apiKey.isEmpty) {
          lastError = _missingApiKeyMessage(
            candidate.provider,
            action: _l10n().generateTimelineAction,
          );
          continue;
        }
        onModelLabelChanged?.call(_modelLabel(candidate));
        final result = switch (candidate.provider) {
          LyricsAiProvider.googleAiStudio => await _generateWithGoogleAiStudio(
            file: activeFile,
            apiKey: apiKey,
            modelId: candidate.modelId,
            prompt: prompt,
            preserveTimestamps: true,
            onStageChanged: onStageChanged,
            onUploadProgress: onUploadProgress,
            onProgress: onProgress,
            cancelToken: cancelToken,
          ),
          LyricsAiProvider.openRouter =>
            await _openRouterClient.generateTimelineFromLyrics(
              apiKey: apiKey,
              modelId: candidate.modelId,
              filePath: activePath,
              lyrics: lyrics,
              onUploadProgress: onUploadProgress,
              onStageChanged: onStageChanged,
              onProgress: onProgress,
              cancelToken: cancelToken,
            ),
          LyricsAiProvider.doubao =>
            await _doubaoClient.generateTimelineFromLyrics(
              apiKey: apiKey,
              modelId: candidate.modelId,
              filePath: activePath,
              lyrics: lyrics,
              onUploadProgress: onUploadProgress,
              onStageChanged: onStageChanged,
              onProgress: onProgress,
              cancelToken: cancelToken,
            ),
          LyricsAiProvider.deepseek => LyricsGenerationResult.failure(
            _l10n().deepseekOnlyTranslation,
          ),
          LyricsAiProvider.custom => await _generateTimelineWithCustomProvider(
            apiKey: apiKey,
            profile: _config.resolveCustomProvider(candidate.customProviderId),
            file: activeFile,
            modelId: candidate.modelId,
            lyrics: lyrics,
            prompt: prompt,
            onStageChanged: onStageChanged,
            onUploadProgress: onUploadProgress,
            onProgress: onProgress,
            cancelToken: cancelToken,
          ),
        };
        if (result.isSuccess) {
          return _normalizeGenerationResult(result);
        }
        lastError = result.errorMessage;
      }
      return LyricsGenerationResult.failure(
        lastError ??
            _l10n().unknownTimelineGenerationError,
      );
    } finally {
      await preparedAudio?.dispose();
    }
  }

  Future<LyricsGenerationResult> generateKaraokeLyricsFromLyrics({
    required String filePath,
    required String lyrics,
    String? songTitle,
    String? modelId,
    void Function(String? modelLabel)? onModelLabelChanged,
    void Function(double progress)? onUploadProgress,
    void Function(String stage)? onStageChanged,
    void Function(String partialText, bool isFinal)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final normalizedLyrics = lyrics.trim();
    if (normalizedLyrics.isEmpty) {
      debugPrint('[LyricsAi] no usable lyrics for karaoke generation.');
      return LyricsGenerationResult.failure(
        _l10n().noLyricsForTimelineGeneration,
      );
    }

    _PreparedAudio? preparedAudio;
    try {
      try {
        preparedAudio = await _resolveAndPrepareAudioFile(
          filePath: filePath,
          songTitle: songTitle,
          onStageChanged: onStageChanged,
          onUploadProgress: onUploadProgress,
          cancelToken: cancelToken,
        );
      } on _LocalFileNotFoundException {
        debugPrint('[LyricsAi] file not found for karaoke: $filePath');
        return LyricsGenerationResult.failure(
          _l10n().localSongFileNotFoundForTimeline,
        );
      }

      final activeFile = preparedAudio.file;
      final activePath = activeFile.path;

      final prompt = LyricsAiPromptBuilder.buildConvertToKaraokePrompt(
        lyrics: normalizedLyrics,
      );
      final effectivePrimaryModel =
          _karaokePrimaryModel.modelId.trim().isNotEmpty
              ? _karaokePrimaryModel
              : _generationPrimaryModel;
      final effectiveFallbackModel =
          _karaokeFallbackModel.modelId.trim().isNotEmpty
              ? _karaokeFallbackModel
              : _generationFallbackModel;
      final candidates = <LyricsAiModelSelection>[
        LyricsAiModelSelection(
          provider: effectivePrimaryModel.provider,
          modelId: modelId?.trim().isNotEmpty == true
              ? modelId!.trim()
              : effectivePrimaryModel.modelId,
          customProviderId: effectivePrimaryModel.customProviderId,
        ),
        if (effectiveFallbackModel.modelId.trim().isNotEmpty)
          effectiveFallbackModel,
      ];

      String? lastError;
      for (final candidate in candidates) {
        if (cancelToken?.isCancelled == true) {
          throw DioException(
            requestOptions: RequestOptions(path: filePath),
            type: DioExceptionType.cancel,
          );
        }
        final apiKey = _config.apiKeyForSelection(candidate).trim();
        if (apiKey.isEmpty) {
          lastError = _missingApiKeyMessage(
            candidate.provider,
            action: _l10n().convertToKaraokeAction,
          );
          continue;
        }
        onModelLabelChanged?.call(_modelLabel(candidate));
        final result = switch (candidate.provider) {
          LyricsAiProvider.googleAiStudio => await _generateWithGoogleAiStudio(
            file: activeFile,
            apiKey: apiKey,
            modelId: candidate.modelId,
            prompt: prompt,
            preserveTimestamps: true,
            preserveKaraokeLineStructure: true,
            originalLyrics: normalizedLyrics,
            onStageChanged: onStageChanged,
            onUploadProgress: onUploadProgress,
            onProgress: onProgress,
            cancelToken: cancelToken,
          ),
          LyricsAiProvider.openRouter =>
            await _openRouterClient.generateKaraokeLyricsFromLyrics(
              apiKey: apiKey,
              modelId: candidate.modelId,
              filePath: activePath,
              lyrics: lyrics,
              onUploadProgress: onUploadProgress,
              onStageChanged: onStageChanged,
              onProgress: onProgress,
              cancelToken: cancelToken,
            ),
          LyricsAiProvider.doubao =>
            await _doubaoClient.generateKaraokeLyricsFromLyrics(
              apiKey: apiKey,
              modelId: candidate.modelId,
              filePath: activePath,
              lyrics: lyrics,
              onUploadProgress: onUploadProgress,
              onStageChanged: onStageChanged,
              onProgress: onProgress,
              cancelToken: cancelToken,
            ),
          LyricsAiProvider.deepseek => LyricsGenerationResult.failure(
            _l10n().deepseekOnlyTranslation,
          ),
          LyricsAiProvider.custom => await _generateKaraokeWithCustomProvider(
            apiKey: apiKey,
            profile: _config.resolveCustomProvider(candidate.customProviderId),
            file: activeFile,
            modelId: candidate.modelId,
            lyrics: normalizedLyrics,
            prompt: prompt,
            onStageChanged: onStageChanged,
            onUploadProgress: onUploadProgress,
            onProgress: onProgress,
            cancelToken: cancelToken,
          ),
        };
        if (result.isSuccess) {
          return _normalizeGenerationResult(
            result,
            preserveKaraokeLineStructure: true,
            originalLyrics: normalizedLyrics,
          );
        }
        lastError = result.errorMessage;
      }
      return LyricsGenerationResult.failure(
        lastError ??
            _l10n().unknownTimelineGenerationError,
      );
    } finally {
      await preparedAudio?.dispose();
    }
  }

  Future<LyricsGenerationResult> _generateFromUploadedFile({
    required File file,
    required String apiKey,
    String? baseUrl,
    required String mimeType,
    required String modelId,
    required String primaryModelId,
    required String fallbackModelId,
    required String prompt,
    required bool preserveTimestamps,
    bool preserveKaraokeLineStructure = false,
    bool useInlineData = false,
    String? originalLyrics,
    void Function(String? modelLabel)? onModelLabelChanged,
    Future<LyricsGenerationResult> Function(String apiKey)?
    openRouterFallbackGenerator,
    void Function(double progress)? onUploadProgress,
    void Function(String stage)? onStageChanged,
    void Function(String partialText, bool isFinal)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final filePath = file.path;
    try {
      if (useInlineData) {
        onStageChanged?.call('requesting');
        onUploadProgress?.call(1.0);
        final fileBytes = await ScopedFileAccess.readBytes(filePath);
        final fileName = p.basename(filePath);
        final generationOutcome = await _generateWithUploadedFileUri(
          apiKey: apiKey,
          baseUrl: baseUrl,
          fileUri: '',
          inlineAudioBase64: base64Encode(fileBytes),
          filePath: filePath,
          fileName: fileName,
          mimeType: mimeType,
          modelId: modelId,
          primaryModelId: primaryModelId,
          fallbackModelId: fallbackModelId,
          prompt: prompt,
          preserveTimestamps: preserveTimestamps,
          preserveKaraokeLineStructure: preserveKaraokeLineStructure,
          onModelLabelChanged: onModelLabelChanged,
          onStageChanged: onStageChanged,
          onProgress: onProgress,
          cancelToken: cancelToken,
        );
        return _normalizeGenerationResult(
          generationOutcome.result,
          preserveKaraokeLineStructure: preserveKaraokeLineStructure,
          originalLyrics: originalLyrics,
        );
      }

      onStageChanged?.call('uploading');
      // 先把本地文件上传到 Gemini 文件服务，后续生成请求只引用文件 URI。
      // 这样模型可以直接读取整份输入，而不是只靠 prompt 猜测。
      debugPrint('[LyricsAi] 开始上传文件: $filePath');
      final uploadedFile = await _geminiApiClient.uploadFile(
        file: file,
        apiKey: apiKey,
        baseUrl: baseUrl,
        mimeType: mimeType,
        onUploadProgress: onUploadProgress,
        cancelToken: cancelToken,
      );
      if (uploadedFile == null) {
        debugPrint('[LyricsAi] 文件上传失败: $filePath');
        final fallbackResult = await _maybeFallbackToOpenRouter(
          openRouterFallbackGenerator: openRouterFallbackGenerator,
          fallbackLog: 'upload failed',
        );
        if (fallbackResult != null) {
          return _normalizeGenerationResult(
            fallbackResult,
            preserveKaraokeLineStructure: preserveKaraokeLineStructure,
            originalLyrics: originalLyrics,
          );
        }
        return LyricsGenerationResult.failure(
          _l10n().fileUploadFailed,
        );
      }

      onStageChanged?.call('processing');

      final fileName = uploadedFile.name;
      final fileUri = uploadedFile.uri;
      final isActive = await _geminiApiClient.waitForFileActive(
        fileName: fileName,
        apiKey: apiKey,
        baseUrl: baseUrl,
        initialState: uploadedFile.state,
        cancelToken: cancelToken,
      );
      if (!isActive) {
        debugPrint(
          '[LyricsAi] file never became ACTIVE after upload: '
          'name=$fileName uri=$fileUri',
        );
        final fallbackResult = await _maybeFallbackToOpenRouter(
          openRouterFallbackGenerator: openRouterFallbackGenerator,
          fallbackLog: 'upload never became ACTIVE',
        );
        if (fallbackResult != null) {
          return _normalizeGenerationResult(
            fallbackResult,
            preserveKaraokeLineStructure: preserveKaraokeLineStructure,
            originalLyrics: originalLyrics,
          );
        }
        return LyricsGenerationResult.failure(
          _l10n().uploadedFileNotReady,
        );
      }
      onStageChanged?.call('requesting');
      final generationOutcome = await _generateWithUploadedFileUri(
        apiKey: apiKey,
        baseUrl: baseUrl,
        fileUri: fileUri,
        filePath: filePath,
        fileName: fileName,
        mimeType: mimeType,
        modelId: modelId,
        primaryModelId: primaryModelId,
        fallbackModelId: fallbackModelId,
        prompt: prompt,
        preserveTimestamps: preserveTimestamps,
        preserveKaraokeLineStructure: preserveKaraokeLineStructure,
        onModelLabelChanged: onModelLabelChanged,
        onStageChanged: onStageChanged,
        onProgress: onProgress,
        cancelToken: cancelToken,
      );
      return _normalizeGenerationResult(
        generationOutcome.result,
        preserveKaraokeLineStructure: preserveKaraokeLineStructure,
        originalLyrics: originalLyrics,
      );
    } catch (e) {
      if (e is DioException && CancelToken.isCancel(e)) {
        rethrow;
      }
      if (_shouldUseGoogleServerFlakyMessage(e)) {
        return LyricsGenerationResult.failure(_googleServerFlakyMessage);
      }
      final fallbackResult = await _maybeFallbackToOpenRouter(
        openRouterFallbackGenerator: openRouterFallbackGenerator,
        fallbackLog: 'upload or active wait failed with exception',
      );
      if (fallbackResult != null) {
        return _normalizeGenerationResult(
          fallbackResult,
          preserveKaraokeLineStructure: preserveKaraokeLineStructure,
          originalLyrics: originalLyrics,
        );
      }
      return LyricsGenerationResult.failure(
        _formatGenerationErrorMessage(
          e,
          fallback: _l10n().unknownGenerationError,
        ),
      );
    }
  }

  Future<LyricsGenerationResult> _generateWithGoogleAiStudio({
    required File file,
    required String apiKey,
    String? baseUrl,
    required String modelId,
    required String prompt,
    required bool preserveTimestamps,
    bool preserveKaraokeLineStructure = false,
    bool useInlineData = false,
    String? originalLyrics,
    void Function(double progress)? onUploadProgress,
    void Function(String stage)? onStageChanged,
    void Function(String partialText, bool isFinal)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final mimeType = _geminiApiClient.mimeTypeForFilePath(file.path);
    final result = await _generateFromUploadedFile(
      file: file,
      apiKey: apiKey,
      baseUrl: baseUrl,
      mimeType: mimeType,
      modelId: modelId,
      primaryModelId: modelId,
      fallbackModelId: '',
      prompt: prompt,
      preserveTimestamps: preserveTimestamps,
      preserveKaraokeLineStructure: preserveKaraokeLineStructure,
      useInlineData: useInlineData,
      originalLyrics: originalLyrics,
      openRouterFallbackGenerator: null,
      onUploadProgress: onUploadProgress,
      onStageChanged: onStageChanged,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
    return _normalizeGenerationResult(
      result,
      preserveKaraokeLineStructure: preserveKaraokeLineStructure,
      originalLyrics: originalLyrics,
    );
  }

  Future<LyricsGenerationResult> _generateWithCustomProvider({
    required String apiKey,
    required CustomAiProviderProfile? profile,
    required File file,
    required String modelId,
    required String prompt,
    String? songTitle,
    void Function(double progress)? onUploadProgress,
    void Function(String stage)? onStageChanged,
    void Function(String partialText, bool isFinal)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final baseUrl = profile?.baseUrl.trim() ?? '';
    if (baseUrl.isEmpty) {
      return LyricsGenerationResult.failure(_l10n().customProviderNoBaseUrl);
    }
    final protocol = resolveCustomAiProtocol(
      baseUrl,
      protocolOverride: profile!.protocolOverride,
    );
    final useGeminiInlineData =
        profile.geminiAudioUploadMode ==
        CustomGeminiAudioUploadMode.inlineData;
    return switch (protocol) {
      CustomAiProtocol.googleAiStudio => _generateWithGoogleAiStudio(
        file: file,
        apiKey: apiKey,
        baseUrl: baseUrl,
        modelId: modelId,
        prompt: prompt,
        preserveTimestamps: true,
        useInlineData: useGeminiInlineData,
        onStageChanged: onStageChanged,
        onUploadProgress: onUploadProgress,
        onProgress: onProgress,
        cancelToken: cancelToken,
      ),
      CustomAiProtocol.doubao => _doubaoClient.generateLyricsFromFile(
        apiKey: apiKey,
        baseUrl: baseUrl,
        modelId: modelId,
        filePath: file.path,
        songTitle: songTitle,
        onUploadProgress: onUploadProgress,
        onStageChanged: onStageChanged,
        onProgress: onProgress,
        cancelToken: cancelToken,
      ),
      CustomAiProtocol.openRouter => _openRouterClient.generateLyricsFromFile(
        apiKey: apiKey,
        baseUrl: baseUrl,
        enableReasoning: true,
        audioPayloadFormat: CustomOpenAiAudioFormat.inputAudio,
        modelId: modelId,
        filePath: file.path,
        songTitle: songTitle,
        onUploadProgress: onUploadProgress,
        onStageChanged: onStageChanged,
        onProgress: onProgress,
        cancelToken: cancelToken,
      ),
      CustomAiProtocol.openAiCompatible => _openRouterClient.generateLyricsFromFile(
        apiKey: apiKey,
        baseUrl: baseUrl,
        enableReasoning: false,
        audioPayloadFormat: profile.openAiAudioFormat,
        modelId: modelId,
        filePath: file.path,
        songTitle: songTitle,
        onUploadProgress: onUploadProgress,
        onStageChanged: onStageChanged,
        onProgress: onProgress,
        cancelToken: cancelToken,
      ),
    };
  }

  Future<LyricsGenerationResult> _generateTimelineWithCustomProvider({
    required String apiKey,
    required CustomAiProviderProfile? profile,
    required File file,
    required String modelId,
    required String lyrics,
    required String prompt,
    void Function(double progress)? onUploadProgress,
    void Function(String stage)? onStageChanged,
    void Function(String partialText, bool isFinal)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final baseUrl = profile?.baseUrl.trim() ?? '';
    if (baseUrl.isEmpty) {
      return LyricsGenerationResult.failure(_l10n().customProviderNoBaseUrl);
    }
    final protocol = resolveCustomAiProtocol(
      baseUrl,
      protocolOverride: profile!.protocolOverride,
    );
    final useGeminiInlineData =
        profile.geminiAudioUploadMode ==
        CustomGeminiAudioUploadMode.inlineData;
    return switch (protocol) {
      CustomAiProtocol.googleAiStudio => _generateWithGoogleAiStudio(
        file: file,
        apiKey: apiKey,
        baseUrl: baseUrl,
        modelId: modelId,
        prompt: prompt,
        preserveTimestamps: true,
        useInlineData: useGeminiInlineData,
        onStageChanged: onStageChanged,
        onUploadProgress: onUploadProgress,
        onProgress: onProgress,
        cancelToken: cancelToken,
      ),
      CustomAiProtocol.doubao => _doubaoClient.generateTimelineFromLyrics(
        apiKey: apiKey,
        baseUrl: baseUrl,
        modelId: modelId,
        filePath: file.path,
        lyrics: lyrics,
        onUploadProgress: onUploadProgress,
        onStageChanged: onStageChanged,
        onProgress: onProgress,
        cancelToken: cancelToken,
      ),
      CustomAiProtocol.openRouter => _openRouterClient.generateTimelineFromLyrics(
        apiKey: apiKey,
        baseUrl: baseUrl,
        enableReasoning: true,
        audioPayloadFormat: CustomOpenAiAudioFormat.inputAudio,
        modelId: modelId,
        filePath: file.path,
        lyrics: lyrics,
        onUploadProgress: onUploadProgress,
        onStageChanged: onStageChanged,
        onProgress: onProgress,
        cancelToken: cancelToken,
      ),
      CustomAiProtocol.openAiCompatible =>
        _openRouterClient.generateTimelineFromLyrics(
          apiKey: apiKey,
          baseUrl: baseUrl,
          enableReasoning: false,
          audioPayloadFormat: profile.openAiAudioFormat,
          modelId: modelId,
          filePath: file.path,
          lyrics: lyrics,
          onUploadProgress: onUploadProgress,
          onStageChanged: onStageChanged,
          onProgress: onProgress,
          cancelToken: cancelToken,
        ),
    };
  }

  Future<LyricsGenerationResult> _generateKaraokeWithCustomProvider({
    required String apiKey,
    required CustomAiProviderProfile? profile,
    required File file,
    required String modelId,
    required String lyrics,
    required String prompt,
    void Function(double progress)? onUploadProgress,
    void Function(String stage)? onStageChanged,
    void Function(String partialText, bool isFinal)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final baseUrl = profile?.baseUrl.trim() ?? '';
    if (baseUrl.isEmpty) {
      return LyricsGenerationResult.failure(_l10n().customProviderNoBaseUrl);
    }
    final protocol = resolveCustomAiProtocol(
      baseUrl,
      protocolOverride: profile!.protocolOverride,
    );
    final useGeminiInlineData =
        profile.geminiAudioUploadMode ==
        CustomGeminiAudioUploadMode.inlineData;
    return switch (protocol) {
      CustomAiProtocol.googleAiStudio => _generateWithGoogleAiStudio(
        file: file,
        apiKey: apiKey,
        baseUrl: baseUrl,
        modelId: modelId,
        prompt: prompt,
        preserveTimestamps: true,
        preserveKaraokeLineStructure: true,
        useInlineData: useGeminiInlineData,
        originalLyrics: lyrics,
        onStageChanged: onStageChanged,
        onUploadProgress: onUploadProgress,
        onProgress: onProgress,
        cancelToken: cancelToken,
      ),
      CustomAiProtocol.doubao => _doubaoClient.generateKaraokeLyricsFromLyrics(
        apiKey: apiKey,
        baseUrl: baseUrl,
        modelId: modelId,
        filePath: file.path,
        lyrics: lyrics,
        onUploadProgress: onUploadProgress,
        onStageChanged: onStageChanged,
        onProgress: onProgress,
        cancelToken: cancelToken,
      ),
      CustomAiProtocol.openRouter =>
        _openRouterClient.generateKaraokeLyricsFromLyrics(
          apiKey: apiKey,
          baseUrl: baseUrl,
          enableReasoning: true,
          audioPayloadFormat: CustomOpenAiAudioFormat.inputAudio,
          modelId: modelId,
          filePath: file.path,
          lyrics: lyrics,
          onUploadProgress: onUploadProgress,
          onStageChanged: onStageChanged,
          onProgress: onProgress,
          cancelToken: cancelToken,
        ),
      CustomAiProtocol.openAiCompatible =>
        _openRouterClient.generateKaraokeLyricsFromLyrics(
          apiKey: apiKey,
          baseUrl: baseUrl,
          enableReasoning: false,
          audioPayloadFormat: profile.openAiAudioFormat,
          modelId: modelId,
          filePath: file.path,
          lyrics: lyrics,
          onUploadProgress: onUploadProgress,
          onStageChanged: onStageChanged,
          onProgress: onProgress,
          cancelToken: cancelToken,
        ),
    };
  }

  Future<String?> _translateWithGoogleAiStudio({
    required String apiKey,
    required String modelId,
    String? baseUrl,
    required String prompt,
    required List<String> sourceLines,
    required List<int> blankLineIndexes,
    required int targetLineCount,
    void Function(String stage)? onStageChanged,
    void Function(List<String> translatedLines, String translatedText)?
    onProgress,
    CancelToken? cancelToken,
  }) async {
    final preparation = LyricsAiTranslationPreparation(
      sourceLines: sourceLines,
      blankLineIndexes: blankLineIndexes,
      compactSourceLines: List<String>.filled(targetLineCount, ''),
    );
    final processor = LyricsAiTranslationStreamProcessor(
      preparation: preparation,
      emitPartialLineForStreaming: false,
    );
    final requestData = {
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {
        'thinkingConfig': {'thinkingLevel': 'MINIMAL'},
      },
      'tools': [
        {'googleSearch': {}},
      ],
    };
    final url = CustomAiEndpoints.googleStreamGenerateContentUrl(
      baseUrl ?? '',
      modelId,
    );

    try {
      LyricsAiLogger.logRequest(
        provider: 'Google AI Studio',
        action: 'translation',
        model: modelId,
        data: requestData,
      );
      onStageChanged?.call('requesting');
      final response = await _client.post(
        url,
        data: requestData,
        queryParameters: {'key': apiKey},
        options: Options(
          responseType: ResponseType.stream,
          contentType: Headers.jsonContentType,
        ),
        cancelToken: cancelToken,
      );

      final body = response.data;
      if (body == null || body.stream == null) {
        return _l10n().geminiEmptyStreamingResponse;
      }
      onStageChanged?.call('generating');

      Timer? printTimer;

      void emitProgress({bool force = false}) {
        final snapshot = processor.buildProgressSnapshot(
          force: force,
          dedupeByLength: true,
        );
        if (snapshot == null || onProgress == null) {
          return;
        }
        onProgress(snapshot.visibleLines, snapshot.visibleText);
      }

      printTimer = Timer.periodic(const Duration(seconds: 2), (_) {
        emitProgress();
      });

      final textStream = body.stream.cast<List<int>>().transform(utf8.decoder);
      try {
        await for (final line in textStream.transform(const LineSplitter())) {
          if (cancelToken?.isCancelled == true) {
            throw DioException(
              requestOptions: RequestOptions(path: ''),
              type: DioExceptionType.cancel,
            );
          }
          final trimmed = line.trim();
          if (trimmed.isEmpty) {
            continue;
          }

          final data = trimmed.startsWith('data:')
              ? trimmed.substring(5).trim()
              : trimmed;
          if (data.isEmpty || data == '[DONE]') {
            if (data == '[DONE]') {
              break;
            }
            continue;
          }

          final chunk = _streamParser.extractText(data);
          if (chunk == null || chunk.isEmpty) {
            continue;
          }
          processor.addChunk(chunk);
          emitProgress();
        }
      } finally {
        printTimer.cancel();
      }

      emitProgress(force: true);
      if (!processor.hasReceivedAnyChunk ||
          processor.finalVisibleText.trim().isEmpty) {
        return _l10n().geminiEmptyResponse;
      }
      _logTranslationResult(
        providerLabel: 'GoogleAIStudio',
        translatedText: processor.finalVisibleText,
      );
      return null;
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        return 'cancelled';
      }
      if (_shouldUseGoogleServerFlakyMessage(error)) {
        return _googleServerFlakyMessage;
      }
      return _formatGenerationErrorMessage(
        error,
        fallback: _l10n().unknownTranslationError,
      );
    } catch (error) {
      return _formatGenerationErrorMessage(
        error,
        fallback: _l10n().unknownTranslationError,
      );
    }
  }

  Future<String?> _translateWithOpenRouter({
    required String apiKey,
    required String modelId,
    required String prompt,
    required List<String> sourceLines,
    required List<int> blankLineIndexes,
    required int targetLineCount,
    void Function(String stage)? onStageChanged,
    void Function(List<String> translatedLines, String translatedText)?
    onProgress,
    CancelToken? cancelToken,
  }) async {
    final processor = LyricsAiTranslationStreamProcessor(
      preparation: LyricsAiTranslationPreparation(
        sourceLines: sourceLines,
        blankLineIndexes: blankLineIndexes,
        compactSourceLines: List<String>.filled(targetLineCount, ''),
      ),
    );
    try {
      final requestData = {
        'model': modelId,
        'messages': [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': prompt},
            ],
          },
        ],
        'stream': true,
      };
      LyricsAiLogger.logRequest(
        provider: 'OpenRouter',
        action: 'translation',
        model: modelId,
        data: requestData,
      );
      onStageChanged?.call('requesting');
      final response = await _client.post(
        'https://openrouter.ai/api/v1/chat/completions',
        data: requestData,
        options: Options(
          responseType: ResponseType.stream,
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': Headers.jsonContentType,
          },
        ),
        cancelToken: cancelToken,
      );

      final body = response.data;
      if (body == null || body.stream == null) {
        return _l10n().openRouterEmptyStreamingResponse;
      }
      onStageChanged?.call('generating');

      final textStream = body.stream.cast<List<int>>().transform(utf8.decoder);
      await for (final line in textStream.transform(const LineSplitter())) {
        if (cancelToken?.isCancelled == true) {
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
          );
        }
        final trimmed = line.trim();
        if (!trimmed.startsWith('data:')) {
          continue;
        }
        final data = trimmed.substring(5).trim();
        if (data.isEmpty || data == '[DONE]') {
          if (data == '[DONE]') {
            break;
          }
          continue;
        }
        final chunk = _streamParser.extractText(data);
        if (chunk == null || chunk.isEmpty) {
          continue;
        }
        processor.addChunk(chunk);
        final snapshot = processor.buildProgressSnapshot();
        if (onProgress != null && snapshot != null) {
          onProgress(snapshot.visibleLines, snapshot.visibleText);
        }
      }
      final finalSnapshot = processor.buildProgressSnapshot(force: true);
      if (onProgress != null && finalSnapshot != null) {
        onProgress(finalSnapshot.visibleLines, finalSnapshot.visibleText);
      }
      if (!processor.hasReceivedAnyChunk ||
          processor.finalVisibleText.trim().isEmpty) {
        return _l10n().openRouterEmptyResponse;
      }
      _logTranslationResult(
        providerLabel: 'OpenRouter',
        translatedText: processor.finalVisibleText,
      );
      return null;
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        return 'cancelled';
      }
      if (LyricsAiOpenRouterClient.isOpenRouter401Unauthorized(error)) {
        return _l10n().apiKeyInvalidCheckKey;
      }
      if (LyricsAiOpenRouterClient.isOpenRouter403Forbidden(error)) {
        final modelName = SettingsService.lyricsModelDisplayName(modelId);
        final displayName = modelName.isNotEmpty ? modelName : modelId;
        return _l10n().locationNotSupportedForModel(displayName);
      }
      return _formatGenerationErrorMessage(
        error,
        fallback: _l10n().unknownTranslationError,
      );
    } catch (error) {
      if (LyricsAiOpenRouterClient.isOpenRouter401Unauthorized(error)) {
        return _l10n().apiKeyInvalidCheckKey;
      }
      if (LyricsAiOpenRouterClient.isOpenRouter403Forbidden(error)) {
        final modelName = SettingsService.lyricsModelDisplayName(modelId);
        final displayName = modelName.isNotEmpty ? modelName : modelId;
        return _l10n().locationNotSupportedForModel(displayName);
      }
      return _formatGenerationErrorMessage(
        error,
        fallback: _l10n().unknownTranslationError,
      );
    }
  }

  Future<String?> _translateWithDeepSeek({
    required String apiKey,
    required String modelId,
    required String prompt,
    required List<String> sourceLines,
    required List<int> blankLineIndexes,
    required int targetLineCount,
    void Function(String stage)? onStageChanged,
    void Function(List<String> translatedLines, String translatedText)?
    onProgress,
    CancelToken? cancelToken,
  }) async {
    final processor = LyricsAiTranslationStreamProcessor(
      preparation: LyricsAiTranslationPreparation(
        sourceLines: sourceLines,
        blankLineIndexes: blankLineIndexes,
        compactSourceLines: List<String>.filled(targetLineCount, ''),
      ),
    );
    try {
      final requestData = {
        'model': modelId,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
        'stream': true,
      };
      LyricsAiLogger.logRequest(
        provider: 'DeepSeek',
        action: 'translation',
        model: modelId,
        data: requestData,
      );
      onStageChanged?.call('requesting');
      final response = await _client.post(
        'https://api.deepseek.com/chat/completions',
        data: requestData,
        options: Options(
          responseType: ResponseType.stream,
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': Headers.jsonContentType,
          },
        ),
        cancelToken: cancelToken,
      );

      final body = response.data;
      if (body == null || body.stream == null) {
        return _l10n().deepseekEmptyStreamingResponse;
      }
      onStageChanged?.call('generating');

      final textStream = body.stream.cast<List<int>>().transform(utf8.decoder);
      await for (final line in textStream.transform(const LineSplitter())) {
        if (cancelToken?.isCancelled == true) {
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
          );
        }
        final trimmed = line.trim();
        if (!trimmed.startsWith('data:')) {
          continue;
        }
        final data = trimmed.substring(5).trim();
        if (data.isEmpty || data == '[DONE]') {
          if (data == '[DONE]') {
            break;
          }
          continue;
        }

        final chunk = _streamParser.extractText(data);
        if (chunk == null || chunk.isEmpty) {
          continue;
        }
        processor.addChunk(chunk);
        final snapshot = processor.buildProgressSnapshot();
        if (onProgress != null && snapshot != null) {
          onProgress(snapshot.visibleLines, snapshot.visibleText);
        }
      }
      final finalSnapshot = processor.buildProgressSnapshot(force: true);
      if (onProgress != null && finalSnapshot != null) {
        onProgress(finalSnapshot.visibleLines, finalSnapshot.visibleText);
      }

      if (!processor.hasReceivedAnyChunk ||
          processor.finalVisibleText.trim().isEmpty) {
        return _l10n().deepseekEmptyResponse;
      }
      _logTranslationResult(
        providerLabel: 'DeepSeek',
        translatedText: processor.finalVisibleText,
      );
      return null;
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        return 'cancelled';
      }
      return _formatGenerationErrorMessage(
        error,
        fallback: _l10n().unknownTranslationError,
      );
    } catch (error) {
      return _formatGenerationErrorMessage(
        error,
        fallback: _l10n().unknownTranslationError,
      );
    }
  }

  Future<String?> _translateWithCustomProvider({
    required String apiKey,
    required CustomAiProviderProfile profile,
    required String modelId,
    required String prompt,
    required List<String> sourceLines,
    required List<int> blankLineIndexes,
    required int targetLineCount,
    void Function(String stage)? onStageChanged,
    void Function(List<String> translatedLines, String translatedText)?
    onProgress,
    CancelToken? cancelToken,
  }) async {
    final baseUrl = profile.baseUrl.trim();
    if (baseUrl.isEmpty) {
      return _l10n().customProviderNoBaseUrl;
    }

    final processor = LyricsAiTranslationStreamProcessor(
      preparation: LyricsAiTranslationPreparation(
        sourceLines: sourceLines,
        blankLineIndexes: blankLineIndexes,
        compactSourceLines: List<String>.filled(targetLineCount, ''),
      ),
    );
    try {
      final requestData = {
        'model': modelId,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
        'stream': true,
      };
      final providerName = profile.displayName(fallback: _l10n().custom);
      LyricsAiLogger.logRequest(
        provider: providerName.isNotEmpty ? providerName : 'Custom',
        action: 'translation',
        model: modelId,
        data: requestData,
        extra: {'baseUrl': baseUrl},
      );
      final apiUrl = CustomAiEndpoints.openAiChatCompletionsUrl(baseUrl);
      onStageChanged?.call('requesting');
      final response = await _client.post(
        apiUrl,
        data: requestData,
        options: Options(
          responseType: ResponseType.stream,
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': Headers.jsonContentType,
          },
        ),
        cancelToken: cancelToken,
      );

      final body = response.data;
      if (body == null || body.stream == null) {
        return _l10n().customProviderEmptyStreamingResponse;
      }
      onStageChanged?.call('generating');

      final textStream = body.stream.cast<List<int>>().transform(utf8.decoder);
      await for (final line in textStream.transform(const LineSplitter())) {
        if (cancelToken?.isCancelled == true) {
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
          );
        }
        final trimmed = line.trim();
        if (!trimmed.startsWith('data:')) {
          continue;
        }
        final data = trimmed.substring(5).trim();
        if (data.isEmpty || data == '[DONE]') {
          if (data == '[DONE]') {
            break;
          }
          continue;
        }

        final chunk = _streamParser.extractText(data);
        if (chunk == null || chunk.isEmpty) {
          continue;
        }
        processor.addChunk(chunk);
        final snapshot = processor.buildProgressSnapshot();
        if (onProgress != null && snapshot != null) {
          onProgress(snapshot.visibleLines, snapshot.visibleText);
        }
      }
      final finalSnapshot = processor.buildProgressSnapshot(force: true);
      if (onProgress != null && finalSnapshot != null) {
        onProgress(finalSnapshot.visibleLines, finalSnapshot.visibleText);
      }

      if (!processor.hasReceivedAnyChunk ||
          processor.finalVisibleText.trim().isEmpty) {
        return _l10n().customProviderEmptyResponse;
      }
      _logTranslationResult(
        providerLabel: providerName,
        translatedText: processor.finalVisibleText,
      );
      return null;
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        return 'cancelled';
      }
      return _formatGenerationErrorMessage(
        error,
        fallback: _l10n().unknownTranslationError,
      );
    } catch (error) {
      return _formatGenerationErrorMessage(
        error,
        fallback: _l10n().unknownTranslationError,
      );
    }
  }

  Future<_LyricsGenerationOutcome> _generateWithUploadedFileUri({
    required String apiKey,
    String? baseUrl,
    required String fileUri,
    String? inlineAudioBase64,
    required String filePath,
    required String fileName,
    required String mimeType,
    required String modelId,
    required String primaryModelId,
    required String fallbackModelId,
    required String prompt,
    required bool preserveTimestamps,
    bool preserveKaraokeLineStructure = false,
    void Function(String? modelLabel)? onModelLabelChanged,
    void Function(String stage)? onStageChanged,
    void Function(String partialText, bool isFinal)? onProgress,
    CancelToken? cancelToken,
  }) async {
    String? lastErrorMessage;
    bool lastFailureShouldUseGoogleFlakyMessage = false;
    final modelCandidates = <String>[
      modelId,
      if (modelId == primaryModelId && fallbackModelId.trim().isNotEmpty)
        fallbackModelId.trim(),
    ];

    for (final effectiveModelId in modelCandidates) {
      var shouldTryNextModel = false;

      for (var attempt = 1; attempt <= maxGenerationAttempts; attempt++) {
        if (cancelToken?.isCancelled == true) {
          throw DioException(
            requestOptions: RequestOptions(path: ''),
            type: DioExceptionType.cancel,
          );
        }
        final audioPart = inlineAudioBase64 != null
            ? {
                'inline_data': {
                  'mime_type': mimeType,
                  'data': inlineAudioBase64,
                },
              }
            : {
                'file_data': {'mime_type': mimeType, 'file_uri': fileUri},
              };
        final requestData = {
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': prompt},
                audioPart,
              ],
            },
          ],
        };

        // 这里使用 streamGenerateContent，是为了让结果在模型生成时就能逐步回传给界面。
        LyricsAiLogger.logRequest(
          provider: 'Google AI Studio',
          action: 'generation',
          model: effectiveModelId,
          data: requestData,
          extra: {
            'attempt': attempt,
            'filePath': filePath,
            'fileName': fileName,
            'mimeType': mimeType,
            'fileUri': fileUri,
          },
        );

        try {
          onStageChanged?.call('requesting');
          final response = await _client.post(
            CustomAiEndpoints.googleStreamGenerateContentUrl(
              baseUrl ?? '',
              effectiveModelId,
            ),
            queryParameters: {'key': apiKey},
            data: requestData,
            options: Options(
              responseType: ResponseType.stream,
              contentType: Headers.jsonContentType,
            ),
            cancelToken: cancelToken,
          );

          final body = response.data;
          if (body == null || body.stream == null) {
            lastErrorMessage = _l10n().geminiEmptyStreamingResponse;
            debugPrint('[LyricsAi] Empty streaming body.');
            onStageChanged?.call('retrying');
            if (attempt < maxGenerationAttempts) {
              debugPrint(
                '[LyricsAi] generation retry scheduled attempt=${attempt + 1} '
                'reason=$lastErrorMessage',
              );
              continue;
            }
            break;
          }

          debugPrint('[LyricsAi] generation stream connected');
          onStageChanged?.call('generating');
          final generatedBuffer = StringBuffer();
          String lastEmitted = '';

          void emitProgress({bool force = false}) {
            final current = LrcUtils.cleanGeneratedLyricsText(
              generatedBuffer.toString(),
            );
            if (current.isEmpty) return;
            if (!force && current == lastEmitted) return;
            lastEmitted = current;
            onProgress?.call(current, false);
          }

          final textStream = body.stream.cast<List<int>>().transform(
            utf8.decoder,
          );
          try {
            await for (final line in textStream.transform(
              const LineSplitter(),
            )) {
              if (cancelToken?.isCancelled == true) {
                throw DioException(
                  requestOptions: RequestOptions(path: ''),
                  type: DioExceptionType.cancel,
                );
              }
              final trimmed = line.trim();
              if (trimmed.isEmpty) continue;

              final data = trimmed.startsWith('data:')
                  ? trimmed.substring(5).trim()
                  : trimmed;
              if (data.isEmpty || data == '[DONE]') {
                if (data == '[DONE]') break;
                continue;
              }

              final chunk = _streamParser.extractText(data);
              if (chunk == null || chunk.isEmpty) continue;
              generatedBuffer.write(chunk);
              emitProgress();
            }
          } finally {
            emitProgress(force: true);
          }

          final cleanedText = LrcUtils.cleanGeneratedLyricsText(
            generatedBuffer.toString(),
          );
          final finalText = preserveTimestamps
              ? cleanedText
              : _stripTimestamps(cleanedText);
          final normalizedFinalText = preserveTimestamps
              ? LrcUtils.normalizeGeneratedLyricsText(
                  finalText,
                  preserveKaraokeLineStructure: preserveKaraokeLineStructure,
                )
              : finalText;
          if (normalizedFinalText.isEmpty) {
            lastErrorMessage = _l10n().geminiEmptyResponse;
            debugPrint('[LyricsAi] empty lyrics response.');
            debugPrint(
              '[LyricsAi] raw generate response: ${generatedBuffer.toString()}',
            );
            onStageChanged?.call('retrying');
            if (attempt < maxGenerationAttempts) {
              debugPrint(
                '[LyricsAi] generation retry scheduled attempt=${attempt + 1} '
                'reason=$lastErrorMessage',
              );
              continue;
            }
            break;
          }

          // 最终结果会再做一次清洗，去掉代码块、杂项前缀和非 LRC 内容。
          debugPrint('[LyricsAi] final generated lyrics:');
          debugPrint(normalizedFinalText);
          onProgress?.call(normalizedFinalText, true);
          return _LyricsGenerationOutcome(
            result: LyricsGenerationResult.success(normalizedFinalText),
          );
        } on DioException catch (e) {
          if (CancelToken.isCancel(e)) {
            rethrow;
          }
          lastFailureShouldUseGoogleFlakyMessage =
              _shouldUseGoogleServerFlakyMessage(e);
          lastErrorMessage = lastFailureShouldUseGoogleFlakyMessage
              ? _googleServerFlakyMessage
              : _formatGenerationErrorMessage(e);
          debugPrint(
            '[LyricsAi] generation failed: type=${e.type} '
            'status=${e.response?.statusCode} '
            'uri=${e.requestOptions.uri} '
            'message=${e.message} '
            'error=${e.error}',
          );
          debugPrint('[LyricsAi] generation response: ${e.response?.data}');
          debugPrint(
            '[LyricsAi] generation request path: ${e.requestOptions.path}',
          );
          debugPrint(
            '[LyricsAi] generation request query: ${e.requestOptions.queryParameters}',
          );
          debugPrint(
            '[LyricsAi] generation request headers: ${e.requestOptions.headers}',
          );
          debugPrint(
            '[LyricsAi] generation request data: ${e.requestOptions.data}',
          );
          debugPrint(
            '[LyricsAi] generation response data: ${e.response?.data}',
          );

          final statusCode = e.response?.statusCode;
          if (effectiveModelId == primaryModelId &&
              fallbackModelId.trim().isNotEmpty &&
              _shouldUseFallbackModel(statusCode)) {
            // 这里只切换模型并重试同一个 fileUri，不会重新上传文件。
            shouldTryNextModel = true;
            onStageChanged?.call('retrying');
            onModelLabelChanged?.call(_googleModelLabel(fallbackModelId));
            debugPrint(
              '[LyricsAi] model downgraded to $fallbackModelId '
              'after status=$statusCode, reusing fileUri=$fileUri.',
            );
            break;
          }

          if (fallbackModelId.trim().isNotEmpty &&
              effectiveModelId == fallbackModelId) {
            final specialMessage = _fallbackFailureMessageForStatus(statusCode);
            if (specialMessage != null) {
              return _LyricsGenerationOutcome(
                result: LyricsGenerationResult.failure(specialMessage),
              );
            }
          }
        } catch (e) {
          lastErrorMessage = _formatGenerationErrorMessage(e);
          debugPrint('[LyricsAi] generation error: ${e.runtimeType} $e');
          onStageChanged?.call('retrying');
        }

        if (attempt < maxGenerationAttempts) {
          debugPrint(
            '[LyricsAi] generation retry scheduled attempt=${attempt + 1} '
            'reason=$lastErrorMessage',
          );
          continue;
        }
      }

      if (shouldTryNextModel) {
        continue;
      }
      break;
    }

    if (lastFailureShouldUseGoogleFlakyMessage) {
      return _LyricsGenerationOutcome(
        result: LyricsGenerationResult.failure(_googleServerFlakyMessage),
      );
    }

    return _LyricsGenerationOutcome(
      result: LyricsGenerationResult.failure(
        _l10n().lyricsGenerationFailedWithError(lastErrorMessage ?? _l10n().unknownError),
      ),
    );
  }

  String _formatGenerationErrorMessage(Object error, {String? fallback}) {
    if (error is DioException) {
      if (_isNetworkUnavailableError(error)) {
        return _networkUnavailableMessage;
      }

      final response = error.response;
      final statusCode = response?.statusCode;
      if (statusCode == 401) {
        return _l10n().apiKeyInvalidCheckKey;
      }
      final responseData = response?.data;

      if (responseData is Map) {
        final errorMap = responseData['error'];
        if (errorMap is Map) {
          final message = errorMap['message']?.toString().trim();
          if (message != null && message.isNotEmpty) {
            if (statusCode == null) {
              return message;
            }
            return '($statusCode) $message';
          }
        }
      }

      final message = error.message?.trim();
      if (message != null && message.isNotEmpty) {
        if (statusCode == null) {
          return message;
        }
        return '($statusCode) $message';
      }
    }

    final text = error.toString().trim();
    if (text.isNotEmpty) {
      return text;
    }

    return fallback ?? _l10n().unknownError;
  }

  void _logTranslationRequest({
    required String providerLabel,
    required String modelId,
    required String targetLanguageCode,
    required String prompt,
  }) {
    debugPrint(
      '[LyricsAi] translation request provider=$providerLabel '
      'modelId=$modelId targetLanguageCode=$targetLanguageCode',
    );
    debugPrint('[LyricsAi] translation request prompt:');
    debugPrint(prompt);
  }

  void _logTranslationResult({
    required String providerLabel,
    required String translatedText,
  }) {
    debugPrint('[LyricsAi] translation result provider=$providerLabel:');
    debugPrint(translatedText);
  }

  bool _isNetworkUnavailableError(DioException error) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return true;
    }

    if (error.error is SocketException) {
      return true;
    }

    final text = [
      error.message,
      error.error?.toString(),
    ].whereType<String>().join(' ').toLowerCase();

    return text.contains('connection failed') ||
        text.contains('network is unreachable') ||
        text.contains('failed host lookup') ||
        text.contains('no address associated with hostname') ||
        text.contains('software caused connection abort') ||
        text.contains('connection refused') ||
        text.contains('os error: 101') ||
        text.contains('os error: 113');
  }

  String get _networkUnavailableMessage =>
      _l10n().networkRequestFailedCheckProxy;

  bool _shouldUseFallbackModel(int? statusCode) {
    return statusCode == 429 || _isServerError(statusCode);
  }

  bool _isServerError(int? statusCode) {
    return statusCode != null && statusCode >= 500 && statusCode < 600;
  }

  String? _fallbackFailureMessageForStatus(int? statusCode) {
    if (statusCode == 429) {
      return _l10n().quotaExhaustedToday;
    }
    if (_isServerError(statusCode)) {
      return _l10n().googleAiHeavyLoad;
    }
    return null;
  }

  String _stripTimestamps(String text) {
    return LyricsAiTranslationTextHelper.stripTimestamps(text);
  }

  LyricsGenerationResult _normalizeGenerationResult(
    LyricsGenerationResult result, {
    bool preserveKaraokeLineStructure = false,
    String? originalLyrics,
  }) {
    final text = result.text;
    if (!result.isSuccess || text == null) {
      return result;
    }

    final normalizedText = LrcUtils.normalizeGeneratedLyricsText(
      text,
      preserveKaraokeLineStructure: preserveKaraokeLineStructure,
      originalLyrics: originalLyrics,
    );
    if (normalizedText.trim().isEmpty || normalizedText.trim() == text.trim()) {
      return result;
    }

    return LyricsGenerationResult.success(normalizedText);
  }

  Future<LyricsGenerationResult?> _maybeFallbackToOpenRouter({
    required Future<LyricsGenerationResult> Function(String apiKey)?
    openRouterFallbackGenerator,
    required String fallbackLog,
  }) async {
    if (openRouterFallbackGenerator == null) {
      return null;
    }

    final fallbackApiKey = _config.openRouterApiKey.trim();
    if (fallbackApiKey.isEmpty) {
      return null;
    }

    debugPrint('[LyricsAi] switching to OpenRouter after $fallbackLog.');
    return openRouterFallbackGenerator(fallbackApiKey);
  }

  Future<_PreparedAudio> _resolveAndPrepareAudioFile({
    required String filePath,
    String? songTitle,
    void Function(String stage)? onStageChanged,
    void Function(double progress)? onUploadProgress,
    CancelToken? cancelToken,
  }) async {
    Directory? downloadedTempDirectory;
    String localInputPath = filePath;

    if (RemoteMediaResolver.isRemoteUri(filePath)) {
      if (_remoteMediaResolver == null) {
        throw Exception('RemoteMediaResolver is not available');
      }
      onStageChanged?.call('downloading');
      final resolver = await _remoteMediaResolver();
      final song = MusicFile(
        path: filePath,
        name: songTitle != null && songTitle.isNotEmpty ? songTitle : 'remote_audio',
        title: songTitle,
      );
      final tempFile = await resolver.downloadRemoteTrackToTempFile(
        song,
        onProgress: (received, total) {
          if (total > 0 && onUploadProgress != null) {
            onUploadProgress((received / total).clamp(0.0, 1.0));
          }
        },
        cancelToken: cancelToken,
      );
      downloadedTempDirectory = tempFile.parent;
      localInputPath = tempFile.path;
    } else {
      final exists = await ScopedFileAccess.fileExists(filePath);
      if (!exists) {
        throw _LocalFileNotFoundException();
      }
    }

    if (cancelToken?.isCancelled == true) {
      if (downloadedTempDirectory != null) {
        try {
          if (await downloadedTempDirectory.exists()) {
            await downloadedTempDirectory.delete(recursive: true);
          }
        } catch (_) {}
      }
      throw DioException(
        requestOptions: RequestOptions(path: filePath),
        type: DioExceptionType.cancel,
      );
    }

    final prepared = await _prepareAudioFile(
      localInputPath,
      onStageChanged: onStageChanged,
    );

    return _PreparedAudio(
      file: prepared.file,
      tempFile: prepared.tempFile,
      downloadedTempDirectory: downloadedTempDirectory,
    );
  }

  Future<_PreparedAudio> _prepareAudioFile(
    String filePath, {
    void Function(String stage)? onStageChanged,
  }) async {
    final file = File(filePath);
    bool needsTranscode = true;
    if (filePath.toLowerCase().endsWith('.mp3')) {
      if (taglib.TagLibFile.isSupported) {
        await ScopedFileAccess.withReadAccess(filePath, (readablePath) async {
          final tagFile = await taglib.TagLibFile.openAsync(readablePath);
          if (tagFile != null) {
            try {
              final bitrate = tagFile.bitrate;
              if (bitrate > 0 && bitrate <= 128) {
                needsTranscode = false;
              }
            } catch (e) {
              debugPrint('[LyricsAi] Error reading bitrate: $e');
            } finally {
              tagFile.close();
            }
          }
        });
      }
    }

    if (!needsTranscode) {
      return _PreparedAudio(file: file);
    }

    onStageChanged?.call('transcoding');
    final tempDir = await getLyricsAiTempDirectory();
    final draft = TranscodeDraft(
      outputFormat: AudioFormat.mp3,
      qualityTier: TranscodeQualityTier.medium,
      bitRate: 128000,
      bitRateMode: BitRateMode.cbr,
      channels: 2,
      valueOrigin: TranscodeValueOrigin.customized,
      outputDirectory: tempDir.path,
      useSystemEncoder: false,
      aacEncoder: AacEncoder.ffmpeg,
    );
    final result = await _transcodeService.convertToOutputDirectory(
      inputPath: filePath,
      draft: draft,
      copyMetadata: false,
    );
    if (!result.result.success || result.result.outputPath == null) {
      throw Exception(_l10n().audioTranscodingFailed);
    }

    final outputPath = result.result.outputPath!;
    final outputFile = File(outputPath);

    bool isWithin = p.isWithin(tempDir.path, outputFile.path);
    debugPrint('[LyricsAi] isWithin first check: $isWithin (tempDir: ${tempDir.path}, outputFile: ${outputFile.path})');

    String resolvedOutputPath = outputFile.path;
    String resolvedTempPath = tempDir.path;
    if (!isWithin) {
      try {
        resolvedOutputPath = outputFile.resolveSymbolicLinksSync();
      } catch (e) {
        debugPrint('[LyricsAi] resolveSymbolicLinksSync failed for output: $e');
      }
      try {
        resolvedTempPath = tempDir.resolveSymbolicLinksSync();
      } catch (e) {
        debugPrint('[LyricsAi] resolveSymbolicLinksSync failed for temp: $e');
      }
      isWithin = p.isWithin(resolvedTempPath, resolvedOutputPath);
      debugPrint('[LyricsAi] isWithin second check: $isWithin (resolvedTempDir: $resolvedTempPath, resolvedOutputFile: $resolvedOutputPath)');
    }

    if (!isWithin) {
      debugPrint('[LyricsAi] validation failed: final isWithin = false. '
          'tempDir: ${tempDir.path}, outputFile: ${outputFile.path}, '
          'resolvedTempDir: $resolvedTempPath, resolvedOutputFile: $resolvedOutputPath');
      throw Exception(
        _l10n().tempTranscodeNotInTempDir,
      );
    }
    return _PreparedAudio(file: outputFile, tempFile: outputFile);
  }
}

class _PreparedAudio {
  const _PreparedAudio({
    required this.file,
    this.tempFile,
    this.downloadedTempDirectory,
  });

  final File file;
  final File? tempFile;
  final Directory? downloadedTempDirectory;

  Future<void> dispose() async {
    if (tempFile != null) {
      try {
        if (await tempFile!.exists()) {
          await tempFile!.delete();
        }
      } catch (_) {}
    }
    if (downloadedTempDirectory != null) {
      try {
        if (await downloadedTempDirectory!.exists()) {
          await downloadedTempDirectory!.delete(recursive: true);
        }
      } catch (_) {}
    }
  }
}

AppLocalizations _l10n() => currentAppL10n;
