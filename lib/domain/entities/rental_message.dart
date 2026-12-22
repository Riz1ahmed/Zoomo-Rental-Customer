enum RentalMessageType {
  bikeAssignment,
  battery,
  payment,
  account,
  manual,
  unknown,
}

/// A message belonging to the current client; timestamps are platform-neutral.
class RentalMessage {
  /// Stable key used for read receipts, pagination deduplication and display.
  final String id;
  final String title;
  final String message;
  final DateTime? createdAt;
  final RentalMessageType type;

  const RentalMessage({
    required this.id,
    this.title = '',
    this.message = '',
    this.createdAt,
    this.type = RentalMessageType.unknown,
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
