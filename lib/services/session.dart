import 'package:shared_preferences/shared_preferences.dart';

/// Holds the logged-in client's doc id and persists it locally across app
/// restarts so the user stays signed in on this device.
class Session {
  Session._();
  static final Session instance = Session._();

  static const _clientIdKey = 'session_client_id';

  static const _lastUsernameKey = 'last_login_username';
  String? lastUsername;

  String? clientId;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    clientId = prefs.getString(_clientIdKey);
    lastUsername = prefs.getString(_lastUsernameKey);
  }

  Future<void> login(String id, {String? username}) async {
    if (username != null) await rememberUsername(username);
    clientId = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_clientIdKey, id);
  }

  Future<void> logout({String? username}) async {
    if (username != null) await rememberUsername(username);
    clientId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_clientIdKey);
  }

  Future<void> rememberUsername(String username) async {
    lastUsername = username.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastUsernameKey, lastUsername!);
  }

  bool get isLoggedIn => clientId != null;
}
