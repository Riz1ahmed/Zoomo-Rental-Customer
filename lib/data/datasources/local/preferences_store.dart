import 'package:shared_preferences/shared_preferences.dart';

/// Adapter for the app's existing device-local preference keys.
class PreferencesStore {
  Future<String?> getString(String key) async =>
      (await SharedPreferences.getInstance()).getString(key);
  Future<List<String>?> getStringList(String key) async =>
      (await SharedPreferences.getInstance()).getStringList(key);
  Future<bool> setString(String key, String value) async =>
      (await SharedPreferences.getInstance()).setString(key, value);
  Future<bool> setStringList(String key, List<String> value) async =>
      (await SharedPreferences.getInstance()).setStringList(key, value);
  Future<bool> remove(String key) async =>
      (await SharedPreferences.getInstance()).remove(key);
}
