import '../../domain/repositories/session_repository.dart';
import '../datasources/local/preferences_store.dart';

/// Holds the logged-in client's doc id and persists it locally across app
/// restarts so the user stays signed in on this device.
class Session implements SessionRepository {
  final PreferencesStore _preferences;
  Session(this._preferences);

  static const _clientIdKey = 'session_client_id';

  static const _lastUsernameKey = 'last_login_username';
  @override
  String? lastUsername;

  @override
  String? clientId;

  @override
  Future<void> init() async {
    clientId = await _preferences.getString(_clientIdKey);
    lastUsername = await _preferences.getString(_lastUsernameKey);
  }

  @override
  Future<void> login(String id, {String? username}) async {
    if (username != null) await rememberUsername(username);
    clientId = id;
    await _preferences.setString(_clientIdKey, id);
  }

  @override
  Future<void> logout({String? username}) async {
    if (username != null) await rememberUsername(username);
    clientId = null;
    await _preferences.remove(_clientIdKey);
  }

  @override
  Future<void> rememberUsername(String username) async {
    lastUsername = username.trim();
    await _preferences.setString(_lastUsernameKey, lastUsername!);
  }

  @override
  bool get isLoggedIn => clientId != null;
}
