import '../../domain/entities/client_model.dart';
import '../../domain/entities/info_submission.dart';
import '../../domain/entities/payment_record.dart';
import '../../domain/entities/rental_message.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/remote/firestore_service.dart';

class FirebaseCustomerRepository implements CustomerRepository {
  final FirestoreService _source;
  FirebaseCustomerRepository(this._source);

  @override
  Future<String?> login(String username, String password) =>
      _source.login(username, password);

  @override
  Stream<ClientModel?> watchClient(String id) => _source.watchClient(id);

  @override
  Future<InfoSubmissionResult> submitInfo(
          String id, Map<String, dynamic> fields,
          {required String? expectedSubmissionId}) =>
      _source.submitInfo(id, fields,
          expectedSubmissionId: expectedSubmissionId);

  @override
  Stream<List<PaymentRecord>> watchPayments(String clientId) =>
      _source.watchPayments(clientId);

  @override
  Stream<List<RentalMessage>> watchNotifications(String clientId) =>
      _source.watchNotifications(clientId);

  @override
  Future<NotificationPage> loadNotifications(String clientId,
          {MessageCursor? after}) =>
      _source.loadNotifications(clientId, after: after);

  @override
  Future<RentalMessage?> getMessage(String clientId, String messageId) =>
      _source.getMessage(clientId, messageId);
}
