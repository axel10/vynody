import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/secure_storage.dart';
import '../metadata/metadata_database.dart';
import 'remote_server_models.dart';

class RemoteServerStorage {
  static const String _serversPrefKey = 'vynody_remote_servers_v1';
  static const String _securePasswordPrefix = 'vynody_server_pwd_';

  final SharedPreferences _prefs;
  final AppSecureStorage _secureStorage;
  final Map<String, String> _passwordCache = {};

  RemoteServerStorage({
    required SharedPreferences prefs,
    AppSecureStorage? secureStorage,
  })  : _prefs = prefs,
        _secureStorage = secureStorage ?? AppSecureStorage(prefs);

  /// Loads all saved remote servers.
  List<RemoteServer> loadServers() {
    final raw = _prefs.getString(_serversPrefKey) ?? '';
    return RemoteServer.decodeList(raw);
  }

  /// Saves the updated list of remote servers.
  Future<void> saveServers(List<RemoteServer> servers) async {
    final raw = RemoteServer.encodeList(servers);
    await _prefs.setString(_serversPrefKey, raw);
  }

  /// Retrieves the stored password / token synchronously if cached.
  String? getPasswordSync(String serverId) {
    return _passwordCache[serverId];
  }

  /// Retrieves the stored password / token for the specified server id.
  Future<String?> getPassword(String serverId) async {
    if (_passwordCache.containsKey(serverId)) {
      return _passwordCache[serverId];
    }
    try {
      final pwd = await _secureStorage.read(key: '$_securePasswordPrefix$serverId');
      if (pwd != null) {
        _passwordCache[serverId] = pwd;
      }
      return pwd;
    } catch (e) {
      debugPrint('[RemoteServerStorage] Failed to read password for $serverId: $e');
      return null;
    }
  }

  /// Saves or updates the password / token for the specified server id.
  Future<void> savePassword(String serverId, String password) async {
    try {
      await _secureStorage.write(
        key: '$_securePasswordPrefix$serverId',
        value: password,
      );
      // 持久化成功后再更新内存缓存，避免写失败时当次会话假成功。
      _passwordCache[serverId] = password;
    } catch (e) {
      debugPrint('[RemoteServerStorage] Failed to save password for $serverId: $e');
      rethrow;
    }
  }

  /// Invalidates cached password(s) so subsequent reads reload from secure storage.
  void invalidatePasswordCache([String? serverId]) {
    if (serverId != null) {
      _passwordCache.remove(serverId);
    } else {
      _passwordCache.clear();
    }
  }

  /// Deletes a server and its associated credentials.
  Future<void> deleteServer(String serverId) async {
    _passwordCache.remove(serverId);
    final list = loadServers();
    final updated = list.where((s) => s.id != serverId).toList();
    await saveServers(updated);
    try {
      await _secureStorage.delete(key: '$_securePasswordPrefix$serverId');
    } catch (e) {
      debugPrint('[RemoteServerStorage] Failed to delete password for $serverId: $e');
    }
    try {
      await MetadataDatabase().deleteRemoteSongsByServerId(serverId);
    } catch (e) {
      debugPrint('[RemoteServerStorage] Failed to delete songs for $serverId: $e');
    }
    try {
      await MetadataDatabase().clearRemoteLibraryCache(serverId: serverId);
    } catch (e) {
      debugPrint('[RemoteServerStorage] Failed to clear cache for $serverId: $e');
    }
  }
}

