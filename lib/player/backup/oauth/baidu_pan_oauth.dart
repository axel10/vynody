import 'dart:convert';

import 'package:dio/dio.dart';

import 'package:vynody/player/backup/backup_target.dart';
import 'package:vynody/player/backup/oauth/cloud_backup_credentials.dart';
import 'package:vynody/player/backup/oauth/loopback_oauth.dart';

/// 百度网盘 OAuth 令牌（持久化到安全存储）。
class BaiduPanToken {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  const BaiduPanToken({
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

  static BaiduPanToken? fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final accessToken = decoded['accessToken'] as String? ?? '';
      final refreshToken = decoded['refreshToken'] as String? ?? '';
      final expiresAtMillis = decoded['expiresAtMillis'];
      if (accessToken.isEmpty || expiresAtMillis is! int) return null;
      return BaiduPanToken(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(expiresAtMillis),
      );
    } catch (_) {
      return null;
    }
  }
}

/// 百度网盘开放平台 OAuth（桌面端本机回环回调，固定端口需与登记地址一致）。
class BaiduPanOAuth {
  const BaiduPanOAuth._();

  static const String _authorizeEndpoint =
      'https://openapi.baidu.com/oauth/2.0/authorize';
  static const String _tokenEndpoint =
      'https://openapi.baidu.com/oauth/2.0/token';
  static const String _scope = 'basic,netdisk';

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ),
  );

  /// 拉起系统浏览器完成授权，返回可用的令牌。
  static Future<BaiduPanToken> authorize() async {
    final appKey = CloudBackupCredentials.baiduAppKey;
    final secretKey = CloudBackupCredentials.baiduSecretKey;
    if (appKey.isEmpty || secretKey.isEmpty) {
      throw const BackupTargetException(
        '未配置百度网盘开放平台凭据：请通过 --dart-define-from-file 注入 '
        'BAIDU_PAN_APP_KEY / BAIDU_PAN_SECRET_KEY',
      );
    }
    final state = LoopbackOAuthSession.randomUrlSafeString(16);
    late String redirectUri;
    final String code;
    try {
      code = await LoopbackOAuthSession.authorizeCode(
        preferredPort: CloudBackupCredentials.baiduOAuthPort,
        callbackPath: '/callback',
        state: state,
        buildAuthUrl: (uri) {
          redirectUri = uri;
          return Uri.parse(_authorizeEndpoint).replace(
            queryParameters: {
              'client_id': appKey,
              'response_type': 'code',
              'redirect_uri': uri,
              'scope': _scope,
              'state': state,
              'display': 'page',
            },
          ).toString();
        },
      );
    } on BackupTargetException catch (e) {
      if (e.message.contains('无法监听本机回调端口')) {
        throw BackupTargetException(
          '${e.message}。请确认开放平台登记的回调地址为 '
          'http://127.0.0.1:${CloudBackupCredentials.baiduOAuthPort}/callback，'
          '且端口未被其他程序占用',
        );
      }
      rethrow;
    }
    return _exchangeCode(
      code: code,
      redirectUri: redirectUri,
      appKey: appKey,
      secretKey: secretKey,
    );
  }

  /// 刷新访问令牌；百度会轮换 refresh_token，调用方必须持久化返回值。
  static Future<BaiduPanToken> refresh(BaiduPanToken current) async {
    final appKey = CloudBackupCredentials.baiduAppKey;
    final secretKey = CloudBackupCredentials.baiduSecretKey;
    if (appKey.isEmpty || secretKey.isEmpty) {
      throw const BackupTargetException(
        '未配置百度网盘开放平台凭据：请通过 --dart-define-from-file 注入 '
        'BAIDU_PAN_APP_KEY / BAIDU_PAN_SECRET_KEY',
      );
    }
    if (current.refreshToken.isEmpty) {
      throw const BackupTargetException('缺少百度网盘刷新令牌，请重新授权');
    }
    final data = await _postToken({
      'grant_type': 'refresh_token',
      'refresh_token': current.refreshToken,
      'client_id': appKey,
      'client_secret': secretKey,
    });
    return _parseTokenResponse(data, fallbackRefreshToken: current.refreshToken);
  }

  static Future<BaiduPanToken> _exchangeCode({
    required String code,
    required String redirectUri,
    required String appKey,
    required String secretKey,
  }) async {
    final data = await _postToken({
      'grant_type': 'authorization_code',
      'code': code,
      'client_id': appKey,
      'client_secret': secretKey,
      'redirect_uri': redirectUri,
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
      throw BackupTargetException('百度网盘授权失败: ${_describeDioError(e)}');
    }
  }

  static BaiduPanToken _parseTokenResponse(
    Map<String, dynamic> data, {
    String fallbackRefreshToken = '',
  }) {
    final accessToken = data['access_token'] as String? ?? '';
    if (accessToken.isEmpty) {
      final error =
          data['error_description'] as String? ??
          data['error_msg'] as String? ??
          data['error'] as String? ??
          '响应缺少 access_token';
      throw BackupTargetException('百度网盘授权失败: $error');
    }
    final expiresRaw = data['expires_in'];
    final expiresIn = expiresRaw is num
        ? expiresRaw.toInt()
        : int.tryParse('$expiresRaw') ?? 2592000;
    final refreshRaw = data['refresh_token'];
    final refreshToken = refreshRaw is String && refreshRaw.isNotEmpty
        ? refreshRaw
        : fallbackRefreshToken;
    return BaiduPanToken(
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
      final description =
          data['error_description'] ?? data['error_msg'] ?? data['error'];
      if (description is String && description.isNotEmpty) return description;
    }
    if (data is String && data.trim().isNotEmpty) return data;
    return e.message ?? e.type.name;
  }
}
