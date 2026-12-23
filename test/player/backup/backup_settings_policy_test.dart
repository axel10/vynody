import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vynody/player/backup/backup_settings_policy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'theme_mode': 'dark',
      'album_zoom_scale': 1.2,
      'custom_string_list': ['one', 'two'],
      'enable_fade_effect': true,
      // 必须被排除的键
      'root_paths': ['/music'],
      'current_playlist_id': 'default',
      'vynody_remote_servers_v1': '[]',
      'app_sec:vynody_server_pwd_1': 'encrypted',
      'vynody_backup_targets_v1': '[]',
      'vynody_backup_device_id': 'abc',
      'selected_lyric_source_x': 'ai',
      'gemini_api_key': 'secret',
      'acoustid_api_key': 'secret',
      'windows_audio_device_id': 'speaker',
      'regular_window_width': 1200,
      'has_shown_onboarding': true,
      'lan_share_device_id': 'lan-id',
    });
  });

  test('导出设置排除凭据、设备状态与逐曲状态', () async {
    final prefs = await SharedPreferences.getInstance();
    final exported = BackupSettingsPolicy.exportSettings(prefs);

    expect(exported.keys, containsAll(['theme_mode', 'album_zoom_scale']));
    expect(exported['custom_string_list'], ['one', 'two']);
    expect(exported['enable_fade_effect'], true);

    for (final key in [
      'root_paths',
      'current_playlist_id',
      'vynody_remote_servers_v1',
      'app_sec:vynody_server_pwd_1',
      'vynody_backup_targets_v1',
      'vynody_backup_device_id',
      'selected_lyric_source_x',
      'gemini_api_key',
      'acoustid_api_key',
      'windows_audio_device_id',
      'regular_window_width',
      'has_shown_onboarding',
      'lan_share_device_id',
    ]) {
      expect(exported.containsKey(key), isFalse, reason: '不应导出 $key');
    }
  });

  test('导入设置时忽略排除键并写入普通设置', () async {
    final prefs = await SharedPreferences.getInstance();
    final written = BackupSettingsPolicy.applySettings(prefs, {
      'theme_mode': 'light',
      'album_zoom_scale': 1.5,
      'custom_string_list': ['three'],
      'root_paths': ['/evil'],
      'gemini_api_key': 'leaked',
      'selected_lyric_source_x': 'none',
    });

    expect(written, 3);
    expect(prefs.getString('theme_mode'), 'light');
    expect(prefs.getDouble('album_zoom_scale'), 1.5);
    expect(prefs.getStringList('custom_string_list'), ['three']);
    expect(prefs.getStringList('root_paths'), ['/music']);
    expect(prefs.getString('gemini_api_key'), 'secret');
    expect(prefs.getString('selected_lyric_source_x'), 'ai');
  });
}
