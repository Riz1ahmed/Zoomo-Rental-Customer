import '../repositories/customer_repository.dart';
import '../repositories/session_repository.dart';

class AuthUseCases {
  final AuthRepository repository;
  final SessionRepository session;
  const AuthUseCases(this.repository, this.session);

  Future<String?> login(String username, String password) async {
    // All newly created usernames are lowercase. Keep the existing primary
    // case-insensitive lookup, but also accept an exact legacy mixed-case
    // username when no lowercase credential match exists.
    final normalized = username.toLowerCase();
    final clientId = await repository.login(normalized, password);
    if (clientId != null || normalized == username) return clientId;
    return repository.login(username, password);
  }

  Future<void> rememberSession(String clientId, String username) =>
      session.login(clientId, username: username);
}

/// Clearing local credentials is separate from remote authentication.
class LogoutSession {
  final SessionRepository session;
  const LogoutSession(this.session);
  Future<void> call({String? username}) => session.logout(username: username);
}
