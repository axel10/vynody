import 'dart:io';

/// 云备份 OAuth 应用凭据。
///
/// 所有密钥都不入库：构建时通过 `--dart-define-from-file=.env`
/// （或 `--dart-define=KEY=...`）注入，本地 `.env` 已被 git 忽略，
/// 模板见仓库根目录 `.env.example`。
///
/// - Google Drive：`GOOGLE_OAUTH_CLIENT_ID` / `GOOGLE_OAUTH_CLIENT_SECRET`
/// - 百度网盘：`BAIDU_PAN_APP_KEY` / `BAIDU_PAN_SECRET_KEY` /
///   `BAIDU_PAN_APP_NAME`（应用名，对应网盘目录 `/apps/<应用名>/`）/
///   `BAIDU_OAUTH_PORT`（回调端口，默认 51800，需与开放平台登记的回调地址一致）
class CloudBackupCredentials {
  const CloudBackupCredentials._();

  static const String _googleClientId = String.fromEnvironment(
    'GOOGLE_OAUTH_CLIENT_ID',
  );
  static const String _googleClientSecret = String.fromEnvironment(
    'GOOGLE_OAUTH_CLIENT_SECRET',
  );
  static const String _baiduAppKey = String.fromEnvironment('BAIDU_PAN_APP_KEY');
  static const String _baiduSecretKey = String.fromEnvironment(
    'BAIDU_PAN_SECRET_KEY',
  );
  static const String _baiduAppName = String.fromEnvironment(
    'BAIDU_PAN_APP_NAME',
  );
  static const int _baiduOAuthPort = int.fromEnvironment(
    'BAIDU_OAUTH_PORT',
    defaultValue: 51800,
  );

  static String get googleClientId => _googleClientId.trim();
  static String get googleClientSecret => _googleClientSecret.trim();
  static String get baiduAppKey => _baiduAppKey.trim();
  static String get baiduSecretKey => _baiduSecretKey.trim();
  static String get baiduAppName => _baiduAppName.trim();
  static int get baiduOAuthPort => _baiduOAuthPort;

  static bool get isGoogleConfigured => googleClientId.isNotEmpty;

  static bool get isBaiduConfigured =>
      baiduAppKey.isNotEmpty &&
      baiduSecretKey.isNotEmpty &&
      baiduAppName.isNotEmpty;

  /// 桌面端才能使用本机回环 OAuth 回调；移动端待后续改为自定义 Scheme。
  static bool get isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;
}
