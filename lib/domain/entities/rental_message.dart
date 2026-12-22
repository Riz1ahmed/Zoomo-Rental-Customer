/// A message belonging to the current client; timestamps are platform-neutral.
class RentalMessage {
  final String id;
  final String messageId;
  final String title;
  final String message;
  final DateTime? createdAt;

  const RentalMessage({
    required this.id,
    this.messageId = '',
    this.title = '',
    this.message = '',
    this.createdAt,
  });
}

/// Opaque pagination bookmark. Only the data source understands its format.
abstract interface class MessageCursor {}

class NotificationPage {
  final List<RentalMessage> items;
  final MessageCursor? cursor;
  final bool hasMore;

  const NotificationPage({
    required this.items,
    this.cursor,
    this.hasMore = false,
  });
}
