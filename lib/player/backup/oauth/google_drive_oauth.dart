import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import 'package:vynody/player/backup/backup_target.dart';
import 'package:vynody/player/backup/oauth/cloud_backup_credentials.dart';
import 'package:vynody/player/backup/oauth/loopback_oauth.dart';

/// Google Drive OAuth 令牌（持久化到安全存储）。
class GoogleDriveToken {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  const GoogleDriveToken({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  bool get isExpired =>
      DateTime.now().isAfter(expiresAt.subtract(const Duration(seconds: 60)));

  String toJsonString() => jsonEncode({
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'expiresAtMillis': expiresAt.millisecondsSinceEpoch,
  });

  static GoogleDriveToken? fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final accessToken = decoded['accessToken'] as String? ?? '';
      final refreshToken = decoded['refreshToken'] as String? ?? '';
      final expiresAtMillis = decoded['expiresAtMillis'];
      if (accessToken.isEmpty || expiresAtMillis is! int) return null;
      return GoogleDriveToken(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(expiresAtMillis),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Google Drive 桌面端 OAuth（Authorization Code + PKCE + 本机回环回调）。
class GoogleDriveOAuth {
  const GoogleDriveOAuth._();

  static const String _authEndpoint =
      'https://accounts.google.com/o/oauth2/v2/auth';
  static const String _tokenEndpoint = 'https://oauth2.googleapis.com/token';
  static const String _scope =
      'https://www.googleapis.com/auth/drive.file';

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ),
  );

  /// 拉起系统浏览器完成授权，返回可用的令牌。
  static Future<GoogleDriveToken> authorize() async {
    final clientId = CloudBackupCredentials.googleClientId;
    if (clientId.isEmpty) {
      throw const BackupTargetException(
        '未配置 Google OAuth 客户端：请通过 --dart-define-from-file 注入 '
        'GOOGLE_OAUTH_CLIENT_ID',
      );
    }
    final state = LoopbackOAuthSession.randomUrlSafeString(24);
    final verifier = LoopbackOAuthSession.randomUrlSafeString(48);
    final challenge = base64UrlEncode(
      sha256.convert(utf8.encode(verifier)).bytes,
    ).replaceAll('=', '');
    late String redirectUri;
    final code = await LoopbackOAuthSession.authorizeCode(
      preferredPort: 0,
      callbackPath: '/callback',
      state: state,
      buildAuthUrl: (uri) {
        redirectUri = uri;
        return Uri.parse(_authEndpoint).replace(
          queryParameters: {
            'client_id': clientId,
            'redirect_uri': uri,
            'response_type': 'code',
            'scope': _scope,
            'access_type': 'offline',
            'prompt': 'consent',
            'state': state,
            'code_challenge': challenge,
            'code_challenge_method': 'S256',
          },
        ).toString();
      },
    );
    return _exchangeCode(
      code: code,
      redirectUri: redirectUri,
      codeVerifier: verifier,
    );
  }

  /// 使用刷新令牌换取新的访问令牌；保留原有刷新令牌（Google 通常不轮换）。
  static Future<GoogleDriveToken> refresh(GoogleDriveToken current) async {
    final clientId = CloudBackupCredentials.googleClientId;
    if (clientId.isEmpty) {
      throw const BackupTargetException(
        '未配置 Google OAuth 客户端：请通过 --dart-define-from-file 注入 '
        'GOOGLE_OAUTH_CLIENT_ID',
      );
    }
    if (current.refreshToken.isEmpty) {
      throw const BackupTargetException('缺少 Google 刷新令牌，请重新授权');
    }
    final data = await _postToken({
      'client_id': clientId,
      if (CloudBackupCredentials.googleClientSecret.isNotEmpty)
        'client_secret': CloudBackupCredentials.googleClientSecret,
      'refresh_token': current.refreshToken,
      'grant_type': 'refresh_token',
    });
    return _parseTokenResponse(data, fallbackRefreshToken: current.refreshToken);
  }

  static Future<GoogleDriveToken> _exchangeCode({
    required String code,
    required String redirectUri,
    required String codeVerifier,
  }) async {
    final data = await _postToken({
      'client_id': CloudBackupCredentials.googleClientId,
      if (CloudBackupCredentials.googleClientSecret.isNotEmpty)
        'client_secret': CloudBackupCredentials.googleClientSecret,
      'code': code,
      'redirect_uri': redirectUri,
      'grant_type': 'authorization_code',
      'code_verifier': codeVerifier,
    });
    return _parseTokenResponse(data);
  }

  static Future<Map<String, dynamic>> _postToken(
    Map<String, String> form,
  ) async {
    try {
      final response = await _dio.post<dynamic>(
        _tokenEndpoint,
        data: form,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          responseType: ResponseType.json,
        ),
      );
      return _asMap(response.data);
    } on DioException catch (e) {
      throw BackupTargetException(
        'Google 授权失败: ${_describeDioError(e)}',
      );
    }
  }

  static GoogleDriveToken _parseTokenResponse(
    Map<String, dynamic> data, {
    String fallbackRefreshToken = '',
  }) {
    final accessToken = data['access_token'] as String? ?? '';
    if (accessToken.isEmpty) {
      final error =
          data['error_description'] as String? ??
          data['error'] as String? ??
          '响应缺少 access_token';
      throw BackupTargetException('Google 授权失败: $error');
    }
    final expiresInRaw = data['expires_in'];
    final expiresIn = expiresInRaw is num
        ? expiresInRaw.toInt()
        : int.tryParse('$expiresInRaw') ?? 3600;
    final refreshToken = (data['refresh_token'] as String?)?.isNotEmpty == true
        ? data['refresh_token'] as String
        : fallbackRefreshToken;
    return GoogleDriveToken(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
    );
  }

  static Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return const {};
  }

  static String _describeDioError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final description = data['error_description'];
      if (description is String && description.isNotEmpty) return description;
      final error = data['error'];
      if (error is String && error.isNotEmpty) return error;
      if (error is Map) {
        final message = error['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    }
    if (data is String && data.trim().isNotEmpty) return data;
    return e.message ?? e.type.name;
  }
}
