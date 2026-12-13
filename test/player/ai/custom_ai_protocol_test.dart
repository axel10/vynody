import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/ai/custom_ai_protocol.dart';

void main() {
  group('resolveCustomAiProtocol', () {
    test('identifies Google AI Studio native URLs', () {
      expect(
        resolveCustomAiProtocol('https://generativelanguage.googleapis.com'),
        CustomAiProtocol.googleAiStudio,
      );
      expect(
        resolveCustomAiProtocol(
          'https://generativelanguage.googleapis.com/v1beta',
        ),
        CustomAiProtocol.googleAiStudio,
      );
    });

    test('treats Google OpenAI-compat URL as openAiCompatible', () {
      expect(
        resolveCustomAiProtocol(
          'https://generativelanguage.googleapis.com/v1beta/openai',
        ),
        CustomAiProtocol.openAiCompatible,
      );
    });

    test('identifies OpenRouter URLs', () {
      expect(
        resolveCustomAiProtocol('https://openrouter.ai/api/v1'),
        CustomAiProtocol.openRouter,
      );
    });

    test('identifies Volcengine Ark / Doubao URLs', () {
      expect(
        resolveCustomAiProtocol('https://ark.cn-beijing.volces.com/api/v3'),
        CustomAiProtocol.doubao,
      );
      expect(
        resolveCustomAiProtocol('https://ark.cn-beijing.volces.com'),
        CustomAiProtocol.doubao,
      );
    });

    test('falls back to openAiCompatible for unknown or empty URLs', () {
      expect(
        resolveCustomAiProtocol('https://api.example.com/v1'),
        CustomAiProtocol.openAiCompatible,
      );
      expect(
        resolveCustomAiProtocol(''),
        CustomAiProtocol.openAiCompatible,
      );
    });
  });

  group('CustomAiEndpoints', () {
    test('builds OpenAI chat completions and models URLs', () {
      expect(
        CustomAiEndpoints.openAiChatCompletionsUrl(
          'https://api.example.com/v1/',
        ),
        'https://api.example.com/v1/chat/completions',
      );
      expect(
        CustomAiEndpoints.openAiChatCompletionsUrl(
          'https://api.example.com/v1/chat/completions',
        ),
        'https://api.example.com/v1/chat/completions',
      );
      expect(
        CustomAiEndpoints.openAiModelsUrl(
          'https://api.example.com/v1/chat/completions',
        ),
        'https://api.example.com/v1/models',
      );
    });

    test('builds Google AI Studio URLs cleanly', () {
      expect(
        CustomAiEndpoints.googleModelsUrl(
          'https://generativelanguage.googleapis.com',
        ),
        'https://generativelanguage.googleapis.com/v1beta/models',
      );
      expect(
        CustomAiEndpoints.googleStreamGenerateContentUrl(
          'https://generativelanguage.googleapis.com/v1beta/',
          'gemini-2.5-flash',
        ),
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:streamGenerateContent',
      );
      expect(
        CustomAiEndpoints.googleUploadFilesUrl(
          'https://generativelanguage.googleapis.com/v1beta',
        ),
        'https://generativelanguage.googleapis.com/upload/v1beta/files',
      );
      expect(
        CustomAiEndpoints.googleFileStatusUrl(
          'https://generativelanguage.googleapis.com/v1beta',
          'files/abc123',
        ),
        'https://generativelanguage.googleapis.com/v1beta/files/abc123',
      );
      expect(
        CustomAiEndpoints.googleModelsUrl(
          'https://generativelanguage.googleapis.com/v1beta/interactions?alt=sse',
        ),
        'https://generativelanguage.googleapis.com/v1beta/models',
      );
      expect(
        CustomAiEndpoints.googleStreamGenerateContentUrl(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=123',
          'gemini-2.5-flash',
        ),
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:streamGenerateContent',
      );
      expect(
        CustomAiEndpoints.googleUploadFilesUrl(
          'https://generativelanguage.googleapis.com/upload/v1beta/files?uploadType=resumable',
        ),
        'https://generativelanguage.googleapis.com/upload/v1beta/files',
      );
    });

    test('builds Volcengine Ark / Doubao URLs cleanly', () {
      expect(
        CustomAiEndpoints.doubaoFilesUrl('https://ark.cn-beijing.volces.com'),
        'https://ark.cn-beijing.volces.com/api/v3/files',
      );
      expect(
        CustomAiEndpoints.doubaoResponsesUrl(
          'https://ark.cn-beijing.volces.com/api/v3/',
        ),
        'https://ark.cn-beijing.volces.com/api/v3/responses',
      );
      expect(
        CustomAiEndpoints.doubaoFileStatusUrl(
          'https://ark.cn-beijing.volces.com/api/v3',
          'file-123',
        ),
        'https://ark.cn-beijing.volces.com/api/v3/files/file-123',
      );
    });
  });
}
