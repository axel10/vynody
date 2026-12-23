import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:vynody/utils/secure_storage.dart';

/// 备份目标的类型。
enum BackupTargetType { webdav, smb, gdrive, baidu }

extension BackupTargetTypeX on BackupTargetType {
  static BackupTargetType fromStorageValue(Object? value) {
    if (value is! String) return BackupTargetType.webdav;
    for (final type in BackupTargetType.values) {
      if (type.name == value) return type;
    }
    return BackupTargetType.webdav;
  }
}

class BackupTargetConfig {
  final String id;
  final String name;
  final BackupTargetType type;
  final String url;
  final String username;
  final String share;
  final String remoteDir;
  final String domain;
  final bool ignoreSsl;
  final String accountLabel;

  const BackupTargetConfig({
    required this.id,
    required this.name,
    required this.type,
    this.url = '',
    this.username = '',
    this.share = '',
    this.remoteDir = '',
    this.domain = '',
    this.ignoreSsl = false,
    this.accountLabel = '',
  });

  BackupTargetConfig copyWith({
    String? id,
    String? name,
    BackupTargetType? type,
    String? url,
    String? username,
    String? share,
    String? remoteDir,
    String? domain,
    bool? ignoreSsl,
    String? accountLabel,
  }) {
    return BackupTargetConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      url: url ?? this.url,
      username: username ?? this.username,
      share: share ?? this.share,
      remoteDir: remoteDir ?? this.remoteDir,
      domain: domain ?? this.domain,
      ignoreSsl: ignoreSsl ?? this.ignoreSsl,
      accountLabel: accountLabel ?? this.accountLabel,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'url': url,
    'username': username,
    'share': share,
    'remoteDir': remoteDir,
    'domain': domain,
    'ignoreSsl': ignoreSsl,
    'accountLabel': accountLabel,
  };

  factory BackupTargetConfig.fromJson(Map<String, dynamic> json) {
    return BackupTargetConfig(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: BackupTargetTypeX.fromStorageValue(json['type']),
      url: json['url'] as String? ?? '',
      username: json['username'] as String? ?? '',
      share: json['share'] as String? ?? '',
      remoteDir: json['remoteDir'] as String? ?? '',
      domain: json['domain'] as String? ?? '',
      ignoreSsl: json['ignoreSsl'] as bool? ?? false,
      accountLabel: json['accountLabel'] as String? ?? '',
    );
  }
}

class RemoteBackupFile {
  final String fileName;
  final int size;
  final DateTime? modifiedAt;

  const RemoteBackupFile({
    required this.fileName,
    required this.size,
    this.modifiedAt,
  });
}

class BackupTargetException implements Exception {
  final String message;

  const BackupTargetException(this.message);

  @override
  String toString() => message;
}

/// 远端备份文件读写抽象。
abstract class BackupTarget {
  BackupTargetConfig get config;

  Future<void> testConnection();

  /// 上传备份文件（目录不存在时自动创建）。
  Future<void> uploadBackup({
    required String directory,
    required String fileName,
    required String content,
  });

  /// 下载备份文件；不存在时返回 null。
  Future<String?> downloadBackup({
    required String directory,
    required String fileName,
  });

  /// 列出目录下以 [prefix] 开头的备份文件。
  Future<List<RemoteBackupFile>> listBackups({
    required String directory,
    required String prefix,
  });

  Future<void> deleteBackup({
    required String directory,
    required String fileName,
  });
}

/// 备份相关的本地配置、凭据与设备身份。
class BackupStore {
  static const String targetsKey = 'vynody_backup_targets_v1';
  static const String activeTargetKey = 'vynody_backup_active_target';
  static const String deviceIdKey = 'vynody_backup_device_id';
  static const String retentionKey = 'vynody_backup_retention';
  static const String lastRecordKey = 'vynody_backup_last_record_v1';
  static const String scopeSettingsKey = 'vynody_backup_scope_settings';
  static const String scopeLyricsKey = 'vynody_backup_scope_lyrics';
  static const String scopePlaylistsKey = 'vynody_backup_scope_playlists';

  static String _secretKey(String targetId) =>
      'vynody_backup_secret_$targetId';
  static String _tokenKey(String targetId) => 'vynody_backup_token_$targetId';
  static String _accountKey(String targetId) =>
      'vynody_backup_account_$targetId';

  static const int defaultRetention = 5;

  final SharedPreferences prefs;
  final AppSecureStorage secureStorage;

  BackupStore({required this.prefs, AppSecureStorage? secureStorage})
    : secureStorage = secureStorage ?? AppSecureStorage(prefs);

  List<BackupTargetConfig> loadTargets() {
    final raw = prefs.getString(targetsKey);
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                BackupTargetConfig.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((item) => item.id.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveTargets(List<BackupTargetConfig> targets) async {
    await prefs.setString(
      targetsKey,
      jsonEncode(targets.map((t) => t.toJson()).toList(growable: false)),
    );
  }

  String? get activeTargetId => prefs.getString(activeTargetKey);

  Future<void> setActiveTargetId(String? id) async {
    if (id == null || id.isEmpty) {
      await prefs.remove(activeTargetKey);
    } else {
      await prefs.setString(activeTargetKey, id);
    }
  }

  int get retentionCount {
    final value = prefs.getInt(retentionKey);
    if (value == null || value < 1) return defaultRetention;
    return value.clamp(1, 20);
  }

  Future<void> setRetentionCount(int count) {
    return prefs.setInt(retentionKey, count.clamp(1, 20));
  }

  Map<BackupScopeKey, bool> loadScopes() {
    return {
      BackupScopeKey.settings:
          prefs.getBool(scopeSettingsKey) ?? true,
      BackupScopeKey.lyrics: prefs.getBool(scopeLyricsKey) ?? true,
      BackupScopeKey.playlists: prefs.getBool(scopePlaylistsKey) ?? true,
    };
  }

  Future<void> saveScopes(Set<BackupScopeKey> enabled) async {
    await prefs.setBool(scopeSettingsKey, enabled.contains(BackupScopeKey.settings));
    await prefs.setBool(scopeLyricsKey, enabled.contains(BackupScopeKey.lyrics));
    await prefs.setBool(
      scopePlaylistsKey,
      enabled.contains(BackupScopeKey.playlists),
    );
  }

  Future<String> ensureDeviceId() async {
    var id = prefs.getString(deviceIdKey);
    if (id != null && id.isNotEmpty) return id;
    final random = Random.secure();
    final suffix = List.generate(
      6,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
    id = '${DateTime.now().millisecondsSinceEpoch.toRadixString(16)}$suffix';
    await prefs.setString(deviceIdKey, id);
    return id;
  }

  Future<String> readSecret(String targetId) async {
    final value = await secureStorage.read(key: _secretKey(targetId));
    return value ?? '';
  }

  Future<void> saveSecret(String targetId, String secret) {
    return secureStorage.write(key: _secretKey(targetId), value: secret);
  }

  Future<void> deleteSecret(String targetId) {
    return secureStorage.delete(key: _secretKey(targetId));
  }

  Future<String?> readToken(String targetId) {
    return secureStorage.read(key: _tokenKey(targetId));
  }

  Future<void> saveToken(String targetId, String tokenJson) {
    return secureStorage.write(key: _tokenKey(targetId), value: tokenJson);
  }

  Future<void> deleteToken(String targetId) {
    return secureStorage.delete(key: _tokenKey(targetId));
  }

  Future<String?> readAccount(String targetId) {
    return secureStorage.read(key: _accountKey(targetId));
  }

  Future<void> saveAccount(String targetId, String label) {
    return secureStorage.write(key: _accountKey(targetId), value: label);
  }

  Future<void> deleteAccount(String targetId) {
    return secureStorage.delete(key: _accountKey(targetId));
  }

  Future<void> deleteTargetData(String targetId) async {
    await deleteSecret(targetId);
    await deleteToken(targetId);
    await deleteAccount(targetId);
  }

  Map<String, dynamic>? loadLastRecord() {
    final raw = prefs.getString(lastRecordKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastRecord(Map<String, dynamic> record) {
    return prefs.setString(lastRecordKey, jsonEncode(record));
  }
}

/// 与 [BackupScope] 对应的纯存储枚举，避免 Store 依赖备份模型。
enum BackupScopeKey { settings, lyrics, playlists }
