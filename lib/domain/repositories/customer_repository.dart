import '../entities/client_model.dart';
import '../entities/info_submission.dart';
import '../entities/payment_record.dart';
import '../entities/rental_message.dart';

abstract interface class AuthRepository {
  /// Match the exact username and password. Normalization belongs to auth use cases.
  Future<String?> login(String username, String password);
}

abstract interface class ClientRepository {
  Stream<ClientModel?> watchClient(String id);
  Future<InfoSubmissionResult> submitInfo(
    String id,
    Map<String, dynamic> fields, {
    required String? expectedSubmissionId,
  });
}

abstract interface class PaymentsRepository {
  Stream<List<PaymentRecord>> watchPayments(String clientId);
}

abstract interface class MessagesRepository {
  /// All messages for the client, newest first; preview limit is presentation-only.
  Stream<List<RentalMessage>> watchNotifications(String clientId);
  Future<NotificationPage> loadNotifications(
    String clientId, {
    MessageCursor? after,
  });
  Future<RentalMessage?> getMessage(String clientId, String messageId);
}

/// Shared customer backend facade, composed of feature contracts.
abstract interface class CustomerRepository
    implements
        AuthRepository,
        ClientRepository,
        PaymentsRepository,
        MessagesRepository {}
