import '../entities/rental_message.dart';
import '../repositories/customer_repository.dart';

class MessageUseCases {
  final MessagesRepository repository;
  const MessageUseCases(this.repository);
  Stream<List<RentalMessage>> watchRecent(String clientId) =>
      repository.watchNotifications(clientId);
  Future<NotificationPage> load(String clientId, {MessageCursor? after}) =>
      repository.loadNotifications(clientId, after: after);
  Future<RentalMessage?> get(String clientId, String messageId) =>
      repository.getMessage(clientId, messageId);
}
