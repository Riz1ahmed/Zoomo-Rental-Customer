import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/rental_message.dart';

abstract final class MessageMapper {
  static RentalMessage fromData(String documentId, Map<String, dynamic> data) {
    final timestamp = data['createdAt'];
    return RentalMessage(
      id: data['legacyNotificationId'] as String? ?? documentId,
      messageId: documentId,
      title: data['title'] as String? ?? '',
      message: data['message'] as String? ?? '',
      createdAt: timestamp is Timestamp
          ? timestamp.toDate()
          : timestamp is DateTime
              ? timestamp
              : null,
    );
  }
}
