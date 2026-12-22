import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/dependencies.dart';

/// Device-local read receipts, isolated by client ID. No Firestore writes.
final messageReadStoreProvider =
    NotifierProvider<MessageReadStore, Map<String, Set<String>>>(
        MessageReadStore.new);

class MessageReadStore extends Notifier<Map<String, Set<String>>> {
  final _loading = <String, Future<void>>{};
  Future<void> _writes = Future.value();

  @override
  Map<String, Set<String>> build() {
    _loading.clear();
    return const {};
  }

  Future<void> load(String clientId) =>
      _loading.putIfAbsent(clientId, () async {
        try {
          final receipts =
              await ref.read(messageReceiptsRepositoryProvider).load(clientId);
          if (ref.mounted) {
            state = {...state, clientId: Set.unmodifiable(receipts)};
          }
        } catch (_) {
          _loading.remove(clientId);
          rethrow;
        }
      });

  bool isRead(String clientId, String messageId) =>
      state[clientId]?.contains(messageId) ?? false;

  Future<void> markRead(String clientId, String messageId) {
    if (messageId.isEmpty) return Future.value();
    final operation = _writes.then((_) async {
      if (!ref.mounted) return;
      await load(clientId);
      if (!ref.mounted || isRead(clientId, messageId)) return;
      final updated = {...?state[clientId], messageId};
      await ref.read(messageReceiptsRepositoryProvider).save(clientId, updated);
      if (ref.mounted) state = {...state, clientId: Set.unmodifiable(updated)};
    });
    _writes = operation.catchError((Object _) {});
    return operation;
  }
}
