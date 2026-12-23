import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/dependencies.dart';
import 'session_notifier.dart';

enum _LoginFailure { missingDetails, incorrectDetails, unavailable }

const _loginUnavailable =
    "Couldn't log in. Check your internet connection and try again.";

class LoginState {
  final AsyncValue<void> request;
  bool get loading => request.isLoading;
  String? get error => !request.hasError
      ? null
      : switch (request.error) {
          _LoginFailure.missingDetails => 'Please enter username and password',
          _LoginFailure.incorrectDetails => 'Incorrect username or password',
          _ => _loginUnavailable,
        };
  final bool obscurePassword;
  const LoginState({
    this.request = const AsyncData(null),
    this.obscurePassword = true,
  });
}

final loginProvider = NotifierProvider.autoDispose<LoginNotifier, LoginState>(
  LoginNotifier.new,
);

class LoginNotifier extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  void togglePasswordVisibility() {
    state = LoginState(
      request: state.request,
      obscurePassword: !state.obscurePassword,
    );
  }

  Future<bool> login(String username, String password) async {
    if (state.loading) return false;
    username = username.trim();
    password = password.trim();
    if (username.isEmpty || password.isEmpty) {
      state = LoginState(
        request: AsyncError(_LoginFailure.missingDetails, StackTrace.current),
        obscurePassword: state.obscurePassword,
      );
      return false;
    }
    state = LoginState(
      request: const AsyncLoading(),
      obscurePassword: state.obscurePassword,
    );
    _LoginFailure? error;
    try {
      final auth = ref.read(authUseCasesProvider);
      final clientId = await auth.login(username, password);
      if (!ref.mounted) return false;
      if (clientId == null) {
        error = _LoginFailure.incorrectDetails;
        return false;
      }
      await auth.rememberSession(clientId, username);
      if (!ref.mounted) return false;
      ref.read(sessionProvider.notifier).refresh();
      return true;
    } catch (_) {
      error = _LoginFailure.unavailable;
      return false;
    } finally {
      if (ref.mounted) {
        state = LoginState(
          request: error == null
              ? const AsyncData(null)
              : AsyncError(error, StackTrace.current),
          obscurePassword: state.obscurePassword,
        );
      }
    }
  }
}
