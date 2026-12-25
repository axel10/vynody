import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/ai/custom_ai_protocol.dart';
import 'package:vynody/player/lyrics/lyrics_ai_openrouter.dart';

void main() {
  group('CustomAiProtocolOverride', () {
    test('fromStorage parses known values and defaults to auto', () {
      expect(
        CustomAiProtocolOverride.fromStorage('openai'),
        CustomAiProtocolOverride.openAiCompatible,
      );
      expect(
        CustomAiProtocolOverride.fromStorage('GEMINI'),
        CustomAiProtocolOverride.googleAiStudio,
      );
      expect(
        CustomAiProtocolOverride.fromStorage('auto'),
        CustomAiProtocolOverride.auto,
      );
      expect(
        CustomAiProtocolOverride.fromStorage(''),
        CustomAiProtocolOverride.auto,
      );
      expect(
        CustomAiProtocolOverride.fromStorage(null),
        CustomAiProtocolOverride.auto,
      );
    });
  });

  group('CustomOpenAiAudioFormat', () {
    test('fromStorage defaults to file and parses input_audio', () {
      expect(
        CustomOpenAiAudioFormat.fromStorage(null),
        CustomOpenAiAudioFormat.file,
      );
      expect(
        CustomOpenAiAudioFormat.fromStorage('unknown'),
        CustomOpenAiAudioFormat.file,
      );
      expect(
        CustomOpenAiAudioFormat.fromStorage('file'),
        CustomOpenAiAudioFormat.file,
      );
      expect(
        CustomOpenAiAudioFormat.fromStorage('input_audio'),
        CustomOpenAiAudioFormat.inputAudio,
      );
    });
  });

  group('CustomGeminiAudioUploadMode', () {
    test('fromStorage defaults to inlineData and parses files_api', () {
      expect(
        CustomGeminiAudioUploadMode.fromStorage(null),
        CustomGeminiAudioUploadMode.inlineData,
      );
      expect(
        CustomGeminiAudioUploadMode.fromStorage('unknown'),
        CustomGeminiAudioUploadMode.inlineData,
      );
      expect(
        CustomGeminiAudioUploadMode.fromStorage('inline_data'),
        CustomGeminiAudioUploadMode.inlineData,
      );
      expect(
        CustomGeminiAudioUploadMode.fromStorage('files_api'),
        CustomGeminiAudioUploadMode.filesApi,
      );
    });
  });

  group('resolveCustomAiProtocol', () {
    test('auto mode infers protocol from baseUrl', () {
      expect(
        resolveCustomAiProtocol('https://generativelanguage.googleapis.com'),
        CustomAiProtocol.googleAiStudio,
      );
      expect(
        resolveCustomAiProtocol('https://openrouter.ai/api/v1'),
        CustomAiProtocol.openRouter,
      );
      expect(
        resolveCustomAiProtocol('https://ark.cn-beijing.volces.com/api/v3'),
        CustomAiProtocol.doubao,
      );
      expect(
        resolveCustomAiProtocol('https://proxy.example.com/v1'),
        CustomAiProtocol.openAiCompatible,
      );
    });

    test('explicit override takes precedence over baseUrl host', () {
      expect(
        resolveCustomAiProtocol(
          'https://proxy.example.com/v1',
          protocolOverride: CustomAiProtocolOverride.googleAiStudio,
        ),
        CustomAiProtocol.googleAiStudio,
      );
      expect(
        resolveCustomAiProtocol(
          'https://generativelanguage.googleapis.com/v1beta',
          protocolOverride: CustomAiProtocolOverride.openAiCompatible,
        ),
        CustomAiProtocol.openAiCompatible,
      );
    });
  });

  group('LyricsAiOpenRouterClient.buildAudioRequestData', () {
    test('builds file payload when audioPayloadFormat is file', () {
      final data = LyricsAiOpenRouterClient.buildAudioRequestData(
        modelId: 'gemini-3.5-flash-lite',
        prompt: 'transcribe',
        audioBase64: 'YWJj',
        audioFormat: 'mp3',
        fileName: 'song.mp3',
        stream: true,
        enableReasoning: false,
        audioPayloadFormat: CustomOpenAiAudioFormat.file,
      );

      final messages = data['messages'] as List<dynamic>;
      final content = (messages.first as Map<String, dynamic>)['content'] as List<dynamic>;
      final audioPart = content[1] as Map<String, dynamic>;
      expect(audioPart['type'], 'file');
      expect(audioPart['file'], {
        'filename': 'song.mp3',
        'file_data': 'data:audio/mp3;base64,YWJj',
      });
      expect(data.containsKey('reasoning'), isFalse);
    });

    test('builds input_audio payload when audioPayloadFormat is inputAudio', () {
      final data = LyricsAiOpenRouterClient.buildAudioRequestData(
        modelId: 'google/gemini-3.1-flash-lite',
        prompt: 'transcribe',
        audioBase64: 'YWJj',
        audioFormat: 'flac',
        stream: true,
        enableReasoning: true,
        audioPayloadFormat: CustomOpenAiAudioFormat.inputAudio,
      );

      final messages = data['messages'] as List<dynamic>;
      final content = (messages.first as Map<String, dynamic>)['content'] as List<dynamic>;
      final audioPart = content[1] as Map<String, dynamic>;
      expect(audioPart['type'], 'input_audio');
      expect(audioPart['input_audio'], {
        'data': 'YWJj',
        'format': 'flac',
      });
      expect(data['reasoning'], {'enabled': true});
    });
  });
}
