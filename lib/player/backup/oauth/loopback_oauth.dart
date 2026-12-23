import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:url_launcher/url_launcher.dart';

import 'package:vynody/player/backup/backup_target.dart';

/// 桌面端本机回环 OAuth 回调：拉起系统浏览器，等待 `redirect_uri` 回调。
///
/// - `preferredPort == 0` 由系统分配端口（Google 桌面客户端允许任意回环端口）；
/// - 百度等要求回调地址与开放平台登记一致的场景传固定端口。
class LoopbackOAuthSession {
  const LoopbackOAuthSession._();

  static Future<String> authorizeCode({
    required int preferredPort,
    required String callbackPath,
    required String state,
    required String Function(String redirectUri) buildAuthUrl,
    Duration timeout = const Duration(minutes: 5),
  }) async {
    final path = callbackPath.startsWith('/') ? callbackPath : '/$callbackPath';
    HttpServer? server;
    try {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, preferredPort);
    } catch (e) {
      throw BackupTargetException('无法监听本机回调端口 $preferredPort: $e');
    }

    final redirectUri =
        'http://127.0.0.1:${server.port}$path';
    final url = buildAuthUrl(redirectUri);
    final completer = Completer<String>();

    final subscription = server.listen((request) async {
      if (request.uri.path != path) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }
      final params = request.uri.queryParameters;
      final receivedState = params['state'];
      final error = params['error'];
      final code = params['code'];

      Future<void> respond(String title, String message) async {
        request.response.headers.contentType = ContentType.html;
        request.response.write(
          '<!doctype html><html><head><meta charset="utf-8">'
          '<title>$title</title></head><body style="font-family:sans-serif;'
          'padding:40px;text-align:center;"><h2>$title</h2>'
          '<p>$message</p></body></html>',
        );
        await request.response.close();
      }

      if (error != null && error.isNotEmpty) {
        await respond('授权失败', '返回错误：$error，可关闭此页面返回应用。');
        if (!completer.isCompleted) {
          completer.completeError(
            BackupTargetException('授权被拒绝或失败：$error'),
          );
        }
        return;
      }
      if (receivedState != state) {
        await respond('授权校验失败', 'state 不匹配，请返回应用重试。');
        if (!completer.isCompleted) {
          completer.completeError(
            const BackupTargetException('授权回调 state 校验失败'),
          );
        }
        return;
      }
      if (code == null || code.isEmpty) {
        await respond('授权失败', '未收到授权码，请返回应用重试。');
        if (!completer.isCompleted) {
          completer.completeError(
            const BackupTargetException('授权回调未包含 code'),
          );
        }
        return;
      }
      await respond('授权完成', '已完成授权，可关闭此页面返回 Vynody。');
      if (!completer.isCompleted) completer.complete(code);
    });

    bool opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      await subscription.cancel();
      await server.close(force: true);
      throw const BackupTargetException('无法打开系统浏览器完成授权');
    }

    try {
      return await completer.future.timeout(timeout);
    } on TimeoutException {
      throw const BackupTargetException('等待浏览器授权超时，请重试');
    } finally {
      await subscription.cancel();
      await server.close(force: true);
    }
  }

  /// 生成随机 URL 安全字符串（state / PKCE verifier）。
  static String randomUrlSafeString(int byteLength) {
    final random = Random.secure();
    final bytes = List<int>.generate(byteLength, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }
}

