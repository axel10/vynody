import 'dart:io';

import 'package:dio/dio.dart' show CancelToken, DioException, DioExceptionType, Headers, Options, RequestOptions;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'package:vynody/player/ai/custom_ai_protocol.dart';
import 'package:vynody/player/lyrics/lyrics_ai_shared.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/utils/network_client.dart';

class GeminiFileUploadResult {
  final String name;
  final String uri;
  final String? state;

  const GeminiFileUploadResult({
    required this.name,
    required this.uri,
    this.state,
  });
}

class GeminiLyricsApiClient {
  GeminiLyricsApiClient({
    NetworkClient? client,
  }) : _client = client ?? NetworkClient.instance;

  final NetworkClient _client;

  Future<GeminiFileUploadResult?> uploadFile({
    required File file,
    required String apiKey,
    required String mimeType,
    String? baseUrl,
    void Function(double progress)? onUploadProgress,
    CancelToken? cancelToken,
  }) async {
    final fileName = p.basename(file.path);
    final fileBytes = await ScopedFileAccess.readBytes(file.path);
    final fileSize = fileBytes.length;

    final initPayload = {
      'file': {'display_name': fileName},
    };

    LyricsAiLogger.logRequest(
      provider: 'Google AI Studio',
      action: 'upload_init',
      data: initPayload,
      extra: {
        'fileName': fileName,
        'mimeType': mimeType,
        'fileSize': fileSize,
      },
    );

    final initResponse = await _client.post(
      CustomAiEndpoints.googleUploadFilesUrl(baseUrl ?? ''),
      queryParameters: {'key': apiKey},
      options: Options(
        headers: {
          'X-Goog-Upload-Protocol': 'resumable',
          'X-Goog-Upload-Command': 'start',
          'X-Goog-Upload-Header-Content-Length': fileSize,
          'X-Goog-Upload-Header-Content-Type': mimeType,
          'Content-Type': 'application/json',
        },
      ),
      data: initPayload,
      cancelToken: cancelToken,
    );

    debugPrint('[GeminiLyrics] upload init fileName=$fileName');
    debugPrint('[GeminiLyrics] upload init mimeType=$mimeType');
    debugPrint('[GeminiLyrics] upload init fileSize=$fileSize');

    final uploadUrl = initResponse.headers.value('X-Goog-Upload-URL');
    if (uploadUrl == null || uploadUrl.isEmpty) {
      throw Exception('未能获取 Gemini 上传 URL');
    }

    debugPrint('[GeminiLyrics] upload session url=$uploadUrl');

    final uploadResponse = await _client.post(
      uploadUrl,
      options: Options(
        headers: {
          'X-Goog-Upload-Protocol': 'resumable',
          'X-Goog-Upload-Command': 'upload, finalize',
          'X-Goog-Upload-Offset': 0,
          Headers.contentLengthHeader: fileBytes.length,
        },
        contentType: mimeType,
      ),
      data: fileBytes,
      onSendProgress: (sent, total) {
        if (total <= 0) return;
        onUploadProgress?.call(sent / total);
      },
      cancelToken: cancelToken,
    );

    debugPrint(
      '[GeminiLyrics] upload response status=${uploadResponse.statusCode}',
    );
    debugPrint('[GeminiLyrics] upload response data=${uploadResponse.data}');

    final uploadedFile = _parseUploadedFile(uploadResponse.data);
    if (uploadedFile == null) {
      throw Exception('未能从 Gemini 上传响应中解析文件信息');
    }

    return uploadedFile;
  }

  Future<bool> waitForFileActive({
    required String fileName,
    required String apiKey,
    String? initialState,
    String? baseUrl,
    CancelToken? cancelToken,
  }) async {
    final normalizedInitialState = initialState?.trim().toUpperCase();
    if (normalizedInitialState == null || normalizedInitialState.isEmpty) {
      return true;
    }
    if (normalizedInitialState == 'ACTIVE') {
      return true;
    }

    for (var attempt = 0; attempt < 20; attempt++) {
      if (cancelToken?.isCancelled == true) {
        throw DioException(
          requestOptions: RequestOptions(path: ''),
          type: DioExceptionType.cancel,
        );
      }
      await Future<void>.delayed(const Duration(seconds: 1));
      if (cancelToken?.isCancelled == true) {
        throw DioException(
          requestOptions: RequestOptions(path: ''),
          type: DioExceptionType.cancel,
        );
      }

      final info = await fetchFileInfo(
        fileName,
        apiKey,
        baseUrl: baseUrl,
        cancelToken: cancelToken,
      );
      final state = info?.state?.trim().toUpperCase();
      if (state == null || state == 'ACTIVE') {
        return true;
      }
      if (state == 'FAILED') {
        throw Exception('Gemini 文件处理失败: $fileName');
      }
    }

    return false;
  }

  Future<GeminiFileUploadResult?> fetchFileInfo(
    String fileName,
    String apiKey, {
    String? baseUrl,
    CancelToken? cancelToken,
  }) async {
    final response = await _client.get(
      CustomAiEndpoints.googleFileStatusUrl(baseUrl ?? '', fileName),
      queryParameters: {'key': apiKey},
      cancelToken: cancelToken,
    );
    return _parseUploadedFile(response.data);
  }

  GeminiFileUploadResult? _parseUploadedFile(dynamic data) {
    if (data is! Map) return null;

    final root = data['file'];
    final fileMap = root is Map ? root : data;
    final name = fileMap['name']?.toString().trim();
    final uri = fileMap['uri']?.toString().trim();
    if (name == null || name.isEmpty || uri == null || uri.isEmpty) {
      return null;
    }

    final state = fileMap['state']?.toString();
    return GeminiFileUploadResult(name: name, uri: uri, state: state);
  }

  String mimeTypeForFilePath(String filePath) {
    switch (p.extension(filePath).toLowerCase()) {
      case '.mp3':
        return 'audio/mpeg';
      case '.m4a':
      case '.mp4':
      case '.m4b':
        return 'audio/mp4';
      case '.flac':
        return 'audio/flac';
      case '.wav':
        return 'audio/wav';
      case '.aac':
        return 'audio/aac';
      case '.ogg':
        return 'audio/ogg';
      case '.opus':
        return 'audio/opus';
      case '.webm':
        return 'audio/webm';
      case '.wma':
        return 'audio/x-ms-wma';
      default:
        return 'application/octet-stream';
    }
  }
}
