import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:vynody/player/backup/backup_coordinator.dart';
import 'package:vynody/player/backup/backup_target.dart';
import 'package:vynody/player/backup/oauth/baidu_pan_oauth.dart';
import 'package:vynody/player/backup/oauth/cloud_backup_credentials.dart';

/// 百度网盘备份目标（桌面端，OAuth 本机回环回调 + 网盘开放平台接口）。
///
/// 所有备份文件只能存放在应用专属目录 `/apps/<应用名>/` 下，
/// 实际路径为 `/apps/<应用名><remoteDir>/<fileName>`。
/// 上传按「预上传 → 4MB 分片上传 → 创建文件」三步完成。
class BaiduPanBackupTarget implements BackupTarget {
  static const String apiBase = 'https://pan.baidu.com/rest/2.0/xpan/file';
  static const String multimediaBase =
      'https://pan.baidu.com/rest/2.0/xpan/multimedia';
  static const String uploadBase =
      'https://d.pcs.baidu.com/rest/2.0/pcs/superfile2';
  static const String userAgent = 'pan.baidu.com';
  static const int chunkSize = 4 * 1024 * 1024;

  /// 平台频控错误码；遇到时退避重试。
  static const Set<int> _rateLimitCodes = {31034, 31064};
  static const Set<int> _authErrorCodes = {110, 111, 31045};

  @override
  final BackupTargetConfig config;
  final BackupStore store;

  BaiduPanBackupTarget({required this.config, required this.store});

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 120),
      sendTimeout: const Duration(seconds: 120),
      headers: {'User-Agent': userAgent},
    ),
  );

  BaiduPanToken? _token;

  // ---------------------------------------------------------------------------
  // 令牌管理
  // ---------------------------------------------------------------------------

  Future<BaiduPanToken> _ensureToken() async {
    if (!CloudBackupCredentials.isDesktop) {
      throw const BackupTargetException('百度网盘备份目前仅支持桌面端');
    }
    final existing =
        _token ?? BaiduPanToken.fromJsonString(await store.readToken(config.id));
    if (existing == null) {
      _log('令牌不存在，重新授权');
      return _authorizeAndSave();
    }
    if (existing.isExpired) {
      _log('令牌已过期，尝试刷新');
      return _refreshOrAuthorize(existing);
    }
    _token = existing;
    return existing;
  }

  Future<BaiduPanToken> _authorizeAndSave() async {
    final fresh = await BaiduPanOAuth.authorize();
    _token = fresh;
    await store.saveToken(config.id, fresh.toJsonString());
    _log('授权完成，令牌已保存');
    return fresh;
  }

  Future<BaiduPanToken> _refreshOrAuthorize(BaiduPanToken current) async {
    if (current.refreshToken.isEmpty) {
      return _authorizeAndSave();
    }
    try {
      // 百度刷新令牌会轮换：必须保存接口返回的新令牌。
      final refreshed = await BaiduPanOAuth.refresh(current);
      _token = refreshed;
      await store.saveToken(config.id, refreshed.toJsonString());
      return refreshed;
    } on BackupTargetException catch (e) {
      if (e.message.contains('invalid_grant') ||
          e.message.contains('expired') ||
          e.message.contains('重新授权')) {
        return _authorizeAndSave();
      }
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // 路径
  // ---------------------------------------------------------------------------

  static String normalizeDir(String dir) {
    var clean = dir.trim().replaceAll(r'\', '/');
    if (clean.isEmpty) return '/';
    if (!clean.startsWith('/')) clean = '/$clean';
    while (clean.length > 1 && clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    return clean;
  }

  static String _appRoot() {
    final appName = CloudBackupCredentials.baiduAppName;
    if (appName.isEmpty) {
      throw const BackupTargetException(
        '未配置百度网盘应用名：请通过 --dart-define-from-file 注入 '
        'BAIDU_PAN_APP_NAME（与开放平台应用名一致）',
      );
    }
    return '/apps/$appName';
  }

  String _fullDir(String directory) {
    final root = _appRoot();
    final dir = normalizeDir(directory);
    return dir == '/' ? root : '$root$dir';
  }

  // ---------------------------------------------------------------------------
  // 请求封装
  // ---------------------------------------------------------------------------

  static int? _intOf(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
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

  /// 截断并脱敏后的响应体，仅用于日志排查。
  static String _snippet(dynamic data, {int max = 600}) {
    if (data == null) return 'null';
    final text = data is String ? data : '$data';
    final scrubbed = text.replaceAll(
      RegExp(r'access_token=[^&\s"]+'),
      'access_token=***',
    );
    return scrubbed.length <= max
        ? scrubbed
        : '${scrubbed.substring(0, max)}…(${scrubbed.length}B)';
  }

  static void _log(String message) {
    debugPrint('[BaiduBackup] $message');
  }

  static String _describeDioError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final message = data['error_msg'] ?? data['error_description'];
      if (message is String && message.isNotEmpty) return message;
    }
    if (data is String) {
      final decoded = _asMap(data);
      final message = decoded['error_msg'] ?? decoded['error_description'];
      if (message is String && message.isNotEmpty) return message;
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return '网络超时';
    }
    return e.message ?? e.type.name;
  }

  BackupTargetException _dioError(DioException e, String action) {
    final status = e.response?.statusCode;
    if (status == 401) {
      return BackupTargetException(
        '百度网盘$action失败：授权已失效，请重新测试连接完成授权',
      );
    }
    if (status != null) {
      return BackupTargetException(
        '百度网盘$action失败（HTTP $status）：${_describeDioError(e)}',
      );
    }
    return BackupTargetException('百度网盘$action失败：${_describeDioError(e)}');
  }

  /// 统一处理令牌失效刷新、频控退避与业务错误码。
  Future<Map<String, dynamic>> _perform(
    Future<Response<dynamic>> Function(String accessToken) send, {
    required String action,
  }) async {
    var token = await _ensureToken();
    var refreshed = false;
    var rateRetries = 0;
    while (true) {
      Response<dynamic> response;
      try {
        response = await send(token.accessToken);
      } on DioException catch (e) {
        _log(
          '$action HTTP 异常: type=${e.type.name} '
          'status=${e.response?.statusCode} '
          'uri=${_snippet(e.requestOptions.uri, max: 300)} '
          'body=${_snippet(e.response?.data)}',
        );
        if (e.response?.statusCode == 401 && !refreshed) {
          token = await _refreshOrAuthorize(token);
          refreshed = true;
          continue;
        }
        throw _dioError(e, action);
      }
      final data = _asMap(response.data);
      final errorCode = _intOf(data['error_code']);
      final errno = _intOf(data['errno']);
      final code = (errorCode != null && errorCode != 0)
          ? errorCode
          : (errno != null && errno != 0 ? errno : null);
      if (code == null) {
        _log(
          '$action 成功: status=${response.statusCode} '
          'body=${_snippet(response.data, max: 200)}',
        );
        return data;
      }
      _log(
        '$action 返回错误: status=${response.statusCode} '
        'errno=$errno error_code=$errorCode '
        'request_id=${data['request_id']} '
        'body=${_snippet(response.data)}',
      );
      final message =
          data['error_msg'] as String? ??
          data['errmsg'] as String? ??
          '未知错误';
      if (_authErrorCodes.contains(code) && !refreshed) {
        token = await _refreshOrAuthorize(token);
        refreshed = true;
        continue;
      }
      if (_rateLimitCodes.contains(code) && rateRetries < 3) {
        rateRetries++;
        await Future<void>.delayed(Duration(seconds: 1 << (rateRetries - 1)));
        continue;
      }
      throw BackupTargetException('百度网盘$action失败：$message（错误码 $code）');
    }
  }

  Future<Map<String, dynamic>> _apiGet(
    String method,
    Map<String, String> params, {
    String base = apiBase,
    required String action,
  }) {
    _log('GET $method params=${_snippet(params, max: 300)}');
    return _perform(
      (accessToken) => _dio.get<dynamic>(
        base,
        queryParameters: {
          'method': method,
          'access_token': accessToken,
          ...params,
        },
        options: Options(responseType: ResponseType.plain),
      ),
      action: action,
    );
  }

  Future<Map<String, dynamic>> _apiPost(
    String method,
    Map<String, String> form, {
    Map<String, String>? query,
    required String action,
  }) {
    _log(
      'POST $method query=${_snippet(query, max: 300)} '
      'form=${_snippet(form, max: 300)}',
    );
    return _perform(
      (accessToken) => _dio.post<dynamic>(
        apiBase,
        queryParameters: {
          'method': method,
          'access_token': accessToken,
          ...?query,
        },
        data: form,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          responseType: ResponseType.plain,
        ),
      ),
      action: action,
    );
  }

  // ---------------------------------------------------------------------------
  // 目录与列表
  // ---------------------------------------------------------------------------

  Future<List<Map<String, dynamic>>> _listRaw(String fullDir) async {
    _log('list dir=$fullDir');
    final data = await _apiGet('list', {
      'dir': fullDir,
      'order': 'time',
      'start': '0',
      'limit': '1000',
    }, action: '列出目录');
    final list = data['list'];
    if (list is! List) return const [];
    return [
      for (final item in list)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  /// 逐级确保目录存在。`/apps/<应用名>` 由平台预先创建，不尝试创建。
  Future<void> _ensureDirectory(String fullDir) async {
    final root = _appRoot();
    if (fullDir == root || fullDir == '/' || fullDir == '/apps') return;
    final parts = fullDir.split('/').where((s) => s.isNotEmpty).toList();
    var current = '';
    for (var i = 0; i < parts.length; i++) {
      current = '$current/${parts[i]}';
      // parts[0] == 'apps'，parts[1] == 应用名：属于平台侧目录
      if (i <= 1) continue;
      final parent = current.substring(0, current.lastIndexOf('/'));
      final entries = await _listRaw(parent);
      final name = parts[i];
      if (_containsDir(entries, name)) continue;
      _log('create dir=$current');
      String? createError;
      try {
        await _apiPost('create', {
          'path': current,
          'isdir': '1',
          'size': '0',
          'rtype': '1',
        }, action: '创建目录');
      } on BackupTargetException catch (e) {
        createError = e.message;
        _log('create dir=$current 失败: ${e.message}');
      }
      // 并发创建或已存在时创建接口可能报错，以列表复核为准。
      final verify = await _listRaw(parent);
      if (!_containsDir(verify, name)) {
        throw BackupTargetException(
          createError == null
              ? '百度网盘创建目录失败：$current'
              : '百度网盘创建目录失败：$current（$createError）',
        );
      }
    }
  }

  static bool _containsDir(List<Map<String, dynamic>> entries, String name) {
    for (final entry in entries) {
      if (entry['server_filename'] == name && _intOf(entry['isdir']) == 1) {
        return true;
      }
    }
    return false;
  }

  static Map<String, dynamic>? _findFile(
    List<Map<String, dynamic>> entries,
    String fileName,
  ) {
    for (final entry in entries) {
      if (entry['server_filename'] == fileName &&
          _intOf(entry['isdir']) != 1) {
        return entry;
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // BackupTarget
  // ---------------------------------------------------------------------------

  @override
  Future<void> testConnection() async {
    await _ensureToken();
    await _ensureDirectory(
      _fullDir(BackupCoordinator.directoryFor(config)),
    );
  }

  @override
  Future<void> uploadBackup({
    required String directory,
    required String fileName,
    required String content,
  }) async {
    final fullDir = _fullDir(directory);
    _log('upload 开始: dir=$fullDir file=$fileName size=${content.length}');
    await _ensureDirectory(fullDir);
    final fullPath = '$fullDir/$fileName';
    final bytes = Uint8List.fromList(utf8.encode(content));
    final chunks = <Uint8List>[];
    for (var offset = 0; offset < bytes.length; offset += chunkSize) {
      final end = offset + chunkSize < bytes.length
          ? offset + chunkSize
          : bytes.length;
      chunks.add(Uint8List.sublistView(bytes, offset, end));
    }
    if (chunks.isEmpty) chunks.add(Uint8List(0));
    final blockList = [for (final chunk in chunks) md5.convert(chunk).toString()];

    final precreate = await _apiPost('precreate', {
      'path': fullPath,
      'size': '${bytes.length}',
      'isdir': '0',
      'autoinit': '1',
      'rtype': '1',
      'block_list': jsonEncode(blockList),
    }, action: '预上传');
    final uploadId = precreate['uploadid'] as String? ?? '';
    if (uploadId.isEmpty) {
      throw const BackupTargetException('百度网盘预上传失败：响应缺少 uploadid');
    }

    for (var i = 0; i < chunks.length; i++) {
      final chunk = chunks[i];
      await _perform(
        (accessToken) {
          final form = FormData.fromMap({
            'file': MultipartFile.fromBytes(chunk, filename: 'chunk_$i'),
          });
          return _dio.post<dynamic>(
            uploadBase,
            queryParameters: {
              'method': 'upload',
              'access_token': accessToken,
              'type': 'tmpfile',
              'path': fullPath,
              'uploadid': uploadId,
              'partseq': '$i',
            },
            data: form,
            options: Options(responseType: ResponseType.plain),
          );
        },
        action: '上传分片 ${i + 1}/${chunks.length}',
      );
    }

    await _apiPost('create', {
      'path': fullPath,
      'size': '${bytes.length}',
      'isdir': '0',
      'rtype': '1',
      'uploadid': uploadId,
      'block_list': jsonEncode(blockList),
    }, action: '创建文件');
  }

  @override
  Future<String?> downloadBackup({
    required String directory,
    required String fileName,
  }) async {
    final fullDir = _fullDir(directory);
    await _ensureDirectory(fullDir);
    final entries = await _listRaw(fullDir);
    final entry = _findFile(entries, fileName);
    if (entry == null) return null;
    final fsId = _intOf(entry['fs_id']);
    if (fsId == null) return null;

    final meta = await _apiGet('filemetas', {
      'fsids': jsonEncode([fsId]),
      'dlink': '1',
    }, base: multimediaBase, action: '获取下载链接');
    final info = meta['info'];
    if (info is! List || info.isEmpty || info.first is! Map) {
      throw const BackupTargetException('百度网盘获取下载链接失败：响应缺少文件信息');
    }
    final dlink = (info.first as Map)['dlink'] as String? ?? '';
    if (dlink.isEmpty) {
      throw const BackupTargetException('百度网盘获取下载链接失败：响应缺少 dlink');
    }
    return _downloadDlink(dlink);
  }

  Future<String?> _downloadDlink(String dlink) async {
    var token = await _ensureToken();
    var refreshed = false;
    var rateRetried = false;
    while (true) {
      final uri = Uri.parse(dlink);
      final downloadUri = uri.replace(
        queryParameters: {
          ...uri.queryParameters,
          'access_token': token.accessToken,
        },
      );
      try {
        final response = await _dio.get<dynamic>(
          downloadUri.toString(),
          options: Options(responseType: ResponseType.plain),
        );
        final body = response.data;
        final text = body is String ? body : (body == null ? '' : '$body');
        final decoded = _asMap(text);
        final errorCode = _intOf(decoded['error_code']);
        final errno = _intOf(decoded['errno']);
        final code = (errorCode != null && errorCode != 0)
            ? errorCode
            : (errno != null && errno != 0 ? errno : null);
        if (code == null) return text;
        final message =
            decoded['error_msg'] as String? ?? decoded['errmsg'] as String? ?? '未知错误';
        if (_authErrorCodes.contains(code) && !refreshed) {
          token = await _refreshOrAuthorize(token);
          refreshed = true;
          continue;
        }
        if (_rateLimitCodes.contains(code) && !rateRetried) {
          rateRetried = true;
          await Future<void>.delayed(const Duration(seconds: 2));
          continue;
        }
        throw BackupTargetException('百度网盘下载失败：$message（错误码 $code）');
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) return null;
        throw _dioError(e, '下载');
      }
    }
  }

  @override
  Future<List<RemoteBackupFile>> listBackups({
    required String directory,
    required String prefix,
  }) async {
    final fullDir = _fullDir(directory);
    await _ensureDirectory(fullDir);
    final entries = await _listRaw(fullDir);
    final files = <RemoteBackupFile>[];
    for (final entry in entries) {
      if (_intOf(entry['isdir']) == 1) continue;
      final name = entry['server_filename'] as String? ?? '';
      if (!name.startsWith(prefix)) continue;
      final size = _intOf(entry['size']) ?? 0;
      final modifiedSeconds = _intOf(entry['server_mtime']);
      files.add(
        RemoteBackupFile(
          fileName: name,
          size: size,
          modifiedAt: modifiedSeconds == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(
                  modifiedSeconds * 1000,
                ).toLocal(),
        ),
      );
    }
    return files;
  }

  @override
  Future<void> deleteBackup({
    required String directory,
    required String fileName,
  }) async {
    final fullDir = _fullDir(directory);
    await _ensureDirectory(fullDir);
    final entries = await _listRaw(fullDir);
    final entry = _findFile(entries, fileName);
    if (entry == null) return;
    final path = entry['path'] as String? ?? '$fullDir/$fileName';
    await _apiPost(
      'filemanager',
      {
        'async': '0',
        'filelist': jsonEncode([path]),
      },
      query: const {'opera': 'delete'},
      action: '删除备份',
    );
  }
}
