import 'package:shared_preferences/shared_preferences.dart';

/// 设置项备份边界：只带走可跨设备携带的偏好，不带走凭据、设备状态与本地路径。
///
/// 默认采用「纳入常规设置、显式排除」策略，避免每次新增一个界面偏好都要
/// 手动加白名单；但**任何承载凭据、本机路径或设备硬件状态的键都必须集中
/// 列在这里**，并由单测钉住（见 `test/player/backup/backup_settings_policy_test.dart`）。
class BackupSettingsPolicy {
  const BackupSettingsPolicy._();

  /// 精确排除的设置键。
  static const Set<String> excludedKeys = {
    // 本机路径 / 曲库与播放会话状态
    'root_paths',
    'current_playlist_id',
    'playlists',
    'playback_session_v1',
    'remote_scan_roots_list',
    'linux_root_path_uuids',
    'last_vynody_sandbox_uuid',
    'last_known_sandbox_path',
    'known_vynody_sandbox_uuids',
    'lan_sharing_folder_path',
    'playback_background_custom_image_path',

    // 远程服务器与配对设备
    'vynody_remote_servers_v1',
    'lan_share_device_id',
    'remote_trusted_devices',

    // 凭据（正常走 AppSecureStorage 的键也会被 `app_sec:` 前缀排除；
    // 这里列出可能出现在 SharedPreferences 里的键作双保险）
    'acoustid_api_key',
    'gemini_api_key',
    'openrouter_api_key',
    'doubao_api_key',
    'deepseek_api_key',
    'custom_provider_api_key',
  };

  /// 按前缀排除的键。
  static const List<String> excludedPrefixes = [
    // AppSecureStorage 的落盘前缀（AI Key、Last.fm session、服务器口令等）
    'app_sec:',
    // 多自定义渠道 API Key 前缀（双保险）
    'custom_provider_api_key_',
    // 备份模块自身的配置与历史
    'vynody_backup_',
    // 逐曲歌词源选择（本地播放状态，不随设置迁移）
    'selected_lyric_source_',
    // 局域网共享 / 设备身份
    'lan_share_',
    'vynody_server_pwd_',
    // 窗口几何与桌面歌词窗口位置（每台设备分辨率不同）
    'regular_window_',
    'small_window_',
    'desktop_lyrics_window_',
    // 音频硬件设备
    'windows_audio_',
    // 引导与提示标记（新设备应重新走一遍引导）
    'has_shown_',
  ];

  static bool isExcluded(String key) {
    if (excludedKeys.contains(key)) return true;
    for (final prefix in excludedPrefixes) {
      if (key.startsWith(prefix)) return true;
    }
    return false;
  }

  /// 读取可迁移的设置项（保持原始值类型）。
  static Map<String, Object?> exportSettings(SharedPreferences prefs) {
    final result = <String, Object?>{};
    for (final key in prefs.getKeys()) {
      if (isExcluded(key)) continue;
      final value = prefs.get(key);
      if (value == null) continue;
      if (value is bool ||
          value is int ||
          value is double ||
          value is String) {
        result[key] = value;
      } else if (value is List) {
        result[key] = value.map((item) => item.toString()).toList();
      }
    }
    return result;
  }

  /// 将备份里的设置写回 SharedPreferences，返回实际写入的键数量。
  ///
  /// 排除键即使出现在备份包里也不会写入，防止旧包或异常包把凭据/路径覆盖到
  /// 当前设备。`SettingsService` 在构造时缓存了值，写入后需重启应用生效。
  static int applySettings(
    SharedPreferences prefs,
    Map<String, Object?> values,
  ) {
    var written = 0;
    for (final entry in values.entries) {
      final key = entry.key;
      if (isExcluded(key)) continue;
      final value = entry.value;
      if (value is bool) {
        prefs.setBool(key, value);
        written++;
      } else if (value is int) {
        prefs.setInt(key, value);
        written++;
      } else if (value is double) {
        prefs.setDouble(key, value);
        written++;
      } else if (value is String) {
        prefs.setString(key, value);
        written++;
      } else if (value is List) {
        prefs.setStringList(
          key,
          value.map((item) => item.toString()).toList(growable: false),
        );
        written++;
      }
    }
    return written;
  }
}
