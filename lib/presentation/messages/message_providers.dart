import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/dependencies.dart';
import '../../domain/entities/rental_message.dart';
import 'message_read_store.dart';

/// One client-scoped stream shared between Home preview and authoritative counts.
final allMessagesProvider =
    StreamProvider.autoDispose.family<List<RentalMessage>, String>(
  (ref, clientId) => ref.watch(messageUseCasesProvider).watchAll(clientId),
  retry: (_, __) => null,
);

final recentMessagesProvider =
    Provider.autoDispose.family<AsyncValue<List<RentalMessage>>, String>(
  (ref, clientId) => ref
      .watch(allMessagesProvider(clientId))
      .whenData((items) => items.take(7).toList()),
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
