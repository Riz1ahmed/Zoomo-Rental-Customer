import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/session_repository.dart';
import '../../core/di/dependencies.dart';
import '../../domain/entities/push_message.dart';
import '../../domain/repositories/push_repository.dart';
import '../../domain/usecases/push_usecases.dart';
import '../messages/message_detail_screen.dart';

final pushServiceProvider = Provider<PushService>((ref) {
  final service = PushService(
    ref.watch(pushRepositoryProvider),
    ref.watch(sessionRepositoryProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

class PushService with WidgetsBindingObserver {
  PushService(this._repository, this._session);
  static final navigatorKey = GlobalKey<NavigatorState>();
  final PushRepository _repository;
  final SessionRepository _session;
  late final _push = PushUseCases(_repository, _session);
  Map<String, dynamic>? _pending;
  Future<void>? _initializing;
  static bool belongsToSession(Map<String, dynamic> data, String? clientId) =>
      PushUseCases.belongsToSession(data, clientId);

  Future<void> initialize() => _initializing ??= _initialize();
  Future<void> _initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await _repository.initialize(
      onMessage: (message) => unawaited(_showForeground(message)),
      onTap: _handleTap,
      onTokenRefresh: (token) {
        final client = _push.clientId;
        if (client != null) {
          unawaited(_push.saveToken(client, token).catchError((Object _) {}));
        }
      },
    );
    final initial = await _repository.initialPayload();
    if (initial != null) _pending = initial;
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> bindClient(String clientId) async {
    _push.bind(clientId);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
    try {
      await initialize();
      if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
      await _push.register(clientId);
    } catch (e) {
      debugPrint('Push registration unavailable: ${e.runtimeType}');
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
  }

  Future<void> logout() async {
    _push.clearBinding();
    _pending = null;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await _push.logout();
  }

  Future<void> _showForeground(PushMessage message) async {
    try {
      await _push.showForeground(message);
    } catch (e) {
      debugPrint('Unable to display push: ${e.runtimeType}');
    }
  }

  void _handleTap(Map<String, dynamic> data) {
    _pending = data;
    _openPending();
  }

  void _openPending() {
    final data = _pending;
    if (data == null || _session.clientId == null) return;
    if (!belongsToSession(data, _session.clientId)) {
      _pending = null;
      return;
    }
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    _pending = null;
    navigator.push(MaterialPageRoute(
        builder: (_) => MessageDetailScreen(
            clientId: _session.clientId!,
            messageId: data['messageId'] as String)));
  }

  void dispose() => WidgetsBinding.instance.removeObserver(this);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _push.clientId != null) {
      unawaited(_push.refresh());
    }
  }
}
