import '../entities/push_message.dart';
import '../repositories/push_repository.dart';
import '../repositories/session_repository.dart';

/// Push transport lifecycle is independent of Flutter navigation.
class PushUseCases {
  final PushRepository _repository;
  final SessionRepository _session;
  PushUseCases(this._repository, this._session);

  String? _clientId;
  String? get clientId => _clientId;
  Future<void> _writes = Future.value();

  static bool belongsToSession(Map<String, dynamic> data, String? clientId) =>
      clientId != null &&
      data['clientId'] == clientId &&
      data['messageId'] is String &&
      (data['messageId'] as String).isNotEmpty &&
      !(data['messageId'] as String).contains('/');

  void bind(String clientId) => _clientId = clientId;

  Future<void> register(String clientId) async {
    final granted = await _repository.requestPermission();
    if (_clientId != clientId) return;
    if (granted) {
      final token = await _repository.getToken();
      if (token != null) await saveToken(clientId, token);
    } else {
      await _repository.disableDevice();
    }
  }

  Future<void> saveToken(String clientId, String token) {
    final operation = _writes.then((_) async {
      if (_clientId != clientId || _session.clientId != clientId) return;
      await _repository.saveToken(clientId, token, () => _clientId == clientId);
    });
    _writes = operation.catchError((Object _) {});
    return operation;
  }

  void clearBinding() => _clientId = null;

  Future<void> logout() async {
    clearBinding();
    try {
      await _writes;
      await _repository.disableDevice();
    } catch (_) {}
    try {
      await _repository.clearToken();
    } catch (_) {}
    try {
      await _repository.cancelAll();
    } catch (_) {}
  }

  Future<void> refresh() async {
    final client = _clientId;
    if (client == null) return;
    try {
      final granted = await _repository.isPermissionGranted();
      if (!granted) {
        await _repository.disableDevice();
        return;
      }
      final token = await _repository.getToken();
      if (token != null) await saveToken(client, token);
    } catch (_) {}
  }

  Future<void> showForeground(PushMessage message) async {
    if (!belongsToSession(message.data, _session.clientId)) return;
    await _repository.show(message);
  }
}
