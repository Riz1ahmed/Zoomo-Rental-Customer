import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/dependencies.dart';
import '../../domain/entities/rental_message.dart';
import 'message_read_store.dart';

final recentMessagesProvider =
    StreamProvider.autoDispose.family<List<RentalMessage>, String>(
  (ref, clientId) => ref
      .watch(messageUseCasesProvider)
      .watchRecent(clientId)
      .map((items) => items.take(7).toList()),
  retry: (_, __) => null,
);

final messageDetailProvider = FutureProvider.autoDispose
    .family<RentalMessage?, ({String clientId, String messageId})>(
  (ref, key) async {
    final session = ref.read(sessionRepositoryProvider);
    if (session.clientId != key.clientId) return null;
    final message = await ref
        .watch(messageUseCasesProvider)
        .get(key.clientId, key.messageId);
    if (message != null && ref.mounted && session.clientId == key.clientId) {
      try {
        await ref
            .read(messageReadStoreProvider.notifier)
            .markRead(key.clientId, message.id);
      } catch (_) {}
    }
    return message;
  },
  retry: (_, __) => null,
);
