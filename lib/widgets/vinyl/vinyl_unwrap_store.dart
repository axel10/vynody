import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists which albums have had their vinyl plastic wrap peeled off.
class VinylUnwrapStore {
  const VinylUnwrapStore._();

  static const String prefsKey = 'vinyl_unwrapped_albums_v1';

  static Future<bool> isUnwrapped(String albumKey) async {
    if (albumKey.isEmpty) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(prefsKey);
      return list?.contains(albumKey) ?? false;
    } catch (error) {
      debugPrint('[Vinyl] Failed to read unwrap state: $error');
      return false;
    }
  }

  static Future<void> setUnwrapped(String albumKey, bool unwrapped) async {
    if (albumKey.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = prefs.getStringList(prefsKey)?.toSet() ?? <String>{};
      final changed = unwrapped
          ? current.add(albumKey)
          : current.remove(albumKey);
      if (!changed) return;
      await prefs.setStringList(prefsKey, current.toList());
    } catch (error) {
      debugPrint('[Vinyl] Failed to save unwrap state: $error');
    }
  }
}
