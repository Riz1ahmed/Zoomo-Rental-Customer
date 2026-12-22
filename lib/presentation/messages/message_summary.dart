import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/rental_message.dart';
import 'message_providers.dart';
import 'message_read_store.dart';

class MessageSummary {
  final int total, unread;
  const MessageSummary(this.total, this.unread);

  factory MessageSummary.from(List<RentalMessage> messages, Set<String> read) {
    final ids = messages.map((item) => item.id).toSet();
    return MessageSummary(ids.length, ids.difference(read).length);
  }
  String get countLabel => '$total ${total == 1 ? 'message' : 'messages'}';
  String get unreadLabel => '$unread unread';
  String? get badgeLabel => unread == 0 ? null : '$unread';
  String get badgeSemantics =>
      '$unread unread ${unread == 1 ? 'message' : 'messages'}';
}

/// Counts remain unknown until local read receipts and the entire live message
/// stream are available. This prevents falsely showing zero or all-unread.
final messageReceiptsReadyProvider =
    FutureProvider.autoDispose.family<void, String>((ref, clientId) async {
  await ref.read(messageReadStoreProvider.notifier).load(clientId);
}, retry: (_, __) => null);

final messageSummaryProvider =
    Provider.autoDispose.family<MessageSummary?, String>((ref, clientId) {
  final receipts = ref.watch(messageReceiptsReadyProvider(clientId));
  final messages = ref.watch(allMessagesProvider(clientId));
  final read =
      ref.watch(messageReadStoreProvider.select((state) => state[clientId]));
  if (!receipts.hasValue ||
      receipts.hasError ||
      messages.hasError ||
      messages.value == null ||
      read == null) {
    return null;
  }
  return MessageSummary.from(messages.value!, read);
});
