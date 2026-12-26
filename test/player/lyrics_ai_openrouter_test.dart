import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/lyrics/lyrics_ai_openrouter.dart';
import 'package:vynody/player/lyrics/lyrics_ai_shared.dart';
import 'package:vynody/utils/localized_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LyricsAiOpenRouterClient 403 handling', () {
    test('isOpenRouter403Forbidden detects 403 status code', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: 'https://openrouter.ai/api/v1/chat/completions'),
        response: Response(
          requestOptions: RequestOptions(path: 'https://openrouter.ai/api/v1/chat/completions'),
          statusCode: 403,
          data: {
            'error': {
              'message': 'User location is not supported for the provider using this model',
              'code': 403,
            }
          },
        ),
        type: DioExceptionType.badResponse,
      );

      expect(LyricsAiOpenRouterClient.isOpenRouter403Forbidden(dioError), isTrue);
    });

    test('isOpenRouter403Forbidden detects error body with 403', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: 'https://openrouter.ai/api/v1/chat/completions'),
        response: Response(
          requestOptions: RequestOptions(path: 'https://openrouter.ai/api/v1/chat/completions'),
          data: {
            'error': {
              'message': 'Forbidden',
              'code': 403,
            }
          },
        ),
      );

      expect(LyricsAiOpenRouterClient.isOpenRouter403Forbidden(dioError), isTrue);
    });

    test('isOpenRouter403Forbidden detects 403 in error string', () {
      expect(LyricsAiOpenRouterClient.isOpenRouter403Forbidden('HTTP status 403 Forbidden'), isTrue);
      expect(LyricsAiOpenRouterClient.isOpenRouter403Forbidden('Some other error 500'), isFalse);
      expect(LyricsAiOpenRouterClient.isOpenRouter403Forbidden('Request failed id=14032'), isFalse);
      expect(LyricsAiOpenRouterClient.isOpenRouter403Forbidden('Socket port 4030 unreachable'), isFalse);
    });
  });

  group('LyricsAiOpenRouterClient 401 handling', () {
    test('isOpenRouter401Unauthorized detects 401 status code', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: 'https://openrouter.ai/api/v1/chat/completions'),
        response: Response(
          requestOptions: RequestOptions(path: 'https://openrouter.ai/api/v1/chat/completions'),
          statusCode: 401,
          data: {
            'error': {
              'message': 'User key not found',
              'code': 401,
            }
          },
        ),
        type: DioExceptionType.badResponse,
      );

      expect(LyricsAiOpenRouterClient.isOpenRouter401Unauthorized(dioError), isTrue);
    });

    test('isOpenRouter401Unauthorized detects error body with 401', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: 'https://openrouter.ai/api/v1/chat/completions'),
        response: Response(
          requestOptions: RequestOptions(path: 'https://openrouter.ai/api/v1/chat/completions'),
          data: {
            'error': {
              'message': 'Unauthorized',
              'code': 401,
            }
          },
        ),
      );

      expect(LyricsAiOpenRouterClient.isOpenRouter401Unauthorized(dioError), isTrue);
    });

    test('isOpenRouter401Unauthorized detects 401 in error string', () {
      expect(LyricsAiOpenRouterClient.isOpenRouter401Unauthorized('HTTP status 401 Unauthorized'), isTrue);
      expect(LyricsAiOpenRouterClient.isOpenRouter401Unauthorized('Some other error 500'), isFalse);
      expect(LyricsAiOpenRouterClient.isOpenRouter401Unauthorized('Request failed id=94015'), isFalse);
      expect(LyricsAiOpenRouterClient.isOpenRouter401Unauthorized('Timeout after 4010ms'), isFalse);
    });
  });

  group('LyricsAiErrorFormatter', () {
    DioException dioWithStatus(int? statusCode, {dynamic data, DioExceptionType type = DioExceptionType.badResponse}) {
      return DioException(
        requestOptions: RequestOptions(path: 'https://example.com/chat/completions'),
        response: Response(
          requestOptions: RequestOptions(path: 'https://example.com/chat/completions'),
          statusCode: statusCode,
          data: data,
        ),
        type: type,
      );
    }

    test('maps 400, 401, 403, 404, 429, and 5xx to localized messages', () {
      final l10n = currentAppL10n;
      expect(LyricsAiErrorFormatter.format(dioWithStatus(400)), l10n.aiBadRequestError);
      expect(LyricsAiErrorFormatter.format(dioWithStatus(401)), l10n.apiKeyInvalidCheckKey);
      expect(LyricsAiErrorFormatter.format(dioWithStatus(403)), l10n.aiAccessForbiddenError);
      expect(
        LyricsAiErrorFormatter.format(
          dioWithStatus(403),
          modelDisplayName: 'Gemini 2.5 Flash',
          preferLocationNotSupportedFor403: true,
        ),
        l10n.locationNotSupportedForModel('Gemini 2.5 Flash'),
      );
      expect(LyricsAiErrorFormatter.format(dioWithStatus(404)), l10n.aiNotFoundError);
      expect(LyricsAiErrorFormatter.format(dioWithStatus(429)), l10n.aiRateLimitError);
      expect(LyricsAiErrorFormatter.format(dioWithStatus(503)), l10n.aiServerError(503));
    });

    test('extracts status code from response body when HTTP statusCode is null', () {
      final l10n = currentAppL10n;
      final error = dioWithStatus(
        null,
        data: {
          'error': {'code': 429, 'message': 'Too many requests'},
        },
      );
      expect(LyricsAiErrorFormatter.format(error), l10n.aiRateLimitError);
    });

    test('maps connection errors to localized network message', () {
      final l10n = currentAppL10n;
      final error = DioException(
        requestOptions: RequestOptions(path: 'https://example.com/chat/completions'),
        type: DioExceptionType.connectionError,
      );
      expect(LyricsAiErrorFormatter.format(error), l10n.networkRequestFailedCheckProxy);
    });
  });
}
