import 'dart:async';

import 'package:ebike_customer/core/di/dependencies.dart';
import 'package:ebike_customer/domain/repositories/customer_repository.dart';
import 'package:ebike_customer/domain/repositories/session_repository.dart';
import 'package:ebike_customer/presentation/auth/login_notifier.dart';
import 'package:ebike_customer/presentation/auth/session_notifier.dart';
import 'package:ebike_customer/presentation/payments/payment_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _AuthFake implements CustomerRepository {
  Completer<String?> result = Completer<String?>();
  int calls = 0;
  @override
  Future<String?> login(String username, String password) {
    calls++;
    return result.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SessionFake implements SessionRepository {
  @override
  String? clientId;
  @override
  String? lastUsername;
  @override
  bool get isLoggedIn => clientId != null;
  @override
  Future<void> init() async {}
  @override
  Future<void> login(String id, {String? username}) async {
    lastUsername = username;
    clientId = id;
  }

  @override
  Future<void> logout({String? username}) async {
    if (username != null) lastUsername = username;
    clientId = null;
  }

  @override
  Future<void> rememberUsername(String username) async {
    lastUsername = username;
  }
}

void main() {
  test('Riverpod login state validates, handles failure, retries and updates session', () async {
    final repository = _AuthFake();
    final session = _SessionFake();
    final container = ProviderContainer(
      overrides: [
        customerRepositoryProvider.overrideWithValue(repository),
        sessionRepositoryProvider.overrideWithValue(session),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(loginProvider, (_, __) {});
    addTearDown(subscription.close);
    final notifier = container.read(loginProvider.notifier);

    expect(await notifier.login('', ''), false);
    expect(
      container.read(loginProvider).error,
      'Please enter username and password',
    );
    expect(repository.calls, 0);
    final first = notifier.login('alice', 'wrong');
    expect(container.read(loginProvider).loading, true);
    expect(await notifier.login('alice', 'duplicate'), false);
    repository.result.complete(null);
    expect(await first, false);
    expect(
      container.read(loginProvider).error,
      'Incorrect username or password',
    );

    repository.result = Completer<String?>();
    final failed = notifier.login('alice', 'correct');
    repository.result.completeError(
      StateError('FirebaseException: permission-denied clients/internal'),
    );
    expect(await failed, false);
    expect(
      container.read(loginProvider).error,
      "Couldn't log in. Check your internet connection and try again.",
    );
    expect(container.read(loginProvider).loading, false);

    notifier.togglePasswordVisibility();
    expect(container.read(loginProvider).obscurePassword, false);
    repository.result = Completer<String?>();
    final retry = notifier.login('alice', 'correct');
    repository.result.complete('client-id');
    expect(await retry, true);
    expect(container.read(loginProvider).loading, false);
    expect(container.read(loginProvider).error, isNull);
    expect(container.read(sessionProvider).clientId, 'client-id');
    expect(container.read(sessionProvider).lastUsername, 'alice');
    await container.read(sessionProvider.notifier).logout();
    expect(container.read(sessionProvider).isLoggedIn, false);
    expect(container.read(sessionProvider).lastUsername, 'alice');
    expect(repository.calls, 3);
  });

  test('Payment year selection is isolated by client and scoped container', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final first = container.listen(selectedYearProvider('alice'), (_, __) {});
    final second = container.listen(selectedYearProvider('bob'), (_, __) {});
    addTearDown(first.close);
    addTearDown(second.close);
    container.read(selectedYearProvider('alice').notifier).select('2026');
    expect(container.read(selectedYearProvider('alice')), '2026');
    expect(container.read(selectedYearProvider('bob')), isNull);
    final restarted = ProviderContainer();
    addTearDown(restarted.dispose);
    expect(restarted.read(selectedYearProvider('alice')), isNull);
  });
}
