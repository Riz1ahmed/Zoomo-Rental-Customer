import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'push_service.dart';
import 'session_notifier.dart';

final sessionActionsProvider = Provider<SessionActions>((ref) => SessionActions(
    ref.watch(pushServiceProvider), ref.read(sessionProvider.notifier)));

/// Authentication and push cleanup shared by all customer routes.
class SessionActions {
  final PushService _push;
  final SessionNotifier _session;
  const SessionActions(this._push, this._session);

  Future<void> logout({String? username}) async {
    await _push.logout();
    await _session.logout(username: username);
  }

  Future<void> accountRemoved() async {
    final revoke = _push.logout();
    await _session.logout();
    // Remote token cleanup continues; local account access is already revoked.
    unawaited(revoke);
  }
}
