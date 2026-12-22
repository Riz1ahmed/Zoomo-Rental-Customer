import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/dependencies.dart';
import '../../domain/usecases/auth_usecases.dart';

class SessionState {
  final String? clientId;
  final String? lastUsername;
  const SessionState({this.clientId, this.lastUsername});
  bool get isLoggedIn => clientId != null;
}

final sessionProvider =
    NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() {
    final session = ref.watch(sessionRepositoryProvider);
    return SessionState(
        clientId: session.clientId, lastUsername: session.lastUsername);
  }

  void refresh() {
    final session = ref.read(sessionRepositoryProvider);
    state = SessionState(
        clientId: session.clientId, lastUsername: session.lastUsername);
  }

  Future<void> logout({String? username}) async {
    await LogoutSession(ref.read(sessionRepositoryProvider))(
        username: username);
    if (ref.mounted) refresh();
  }
}
