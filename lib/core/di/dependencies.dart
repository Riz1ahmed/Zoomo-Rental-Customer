import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/watch_client.dart';
import '../../domain/usecases/payment_usecases.dart';
import '../../domain/usecases/message_usecases.dart';
import '../../domain/usecases/submit_information.dart';
import '../../domain/repositories/customer_repository.dart';
import '../../domain/repositories/document_repository.dart';
import '../../domain/repositories/message_receipts_repository.dart';
import '../../domain/repositories/push_repository.dart';
import '../../domain/repositories/session_repository.dart';
import '../../data/datasources/local/preferences_store.dart';
import '../../data/datasources/remote/firestore_service.dart';
import '../../data/datasources/remote/firebase_push_service.dart';
import '../../data/repositories/firebase_customer_repository.dart';
import '../../data/repositories/local_message_receipts_repository.dart';
import '../../data/repositories/session.dart';
import '../../data/repositories/storage_repository.dart';

/// Composition root. Each dependency is lazy, scoped, and replaceable in tests.
final preferencesProvider = Provider((ref) => PreferencesStore());
final sessionRepositoryProvider = Provider<SessionRepository>(
    (ref) => Session(ref.watch(preferencesProvider)));
final customerRepositoryProvider = Provider<CustomerRepository>(
    (ref) => FirebaseCustomerRepository(FirestoreService()));
final documentsRepositoryProvider =
    Provider<DocumentRepository>((ref) => StorageRepository());
final messageReceiptsRepositoryProvider = Provider<MessageReceiptsRepository>(
    (ref) => LocalMessageReceiptsRepository(ref.watch(preferencesProvider)));
final pushRepositoryProvider = Provider<PushRepository>(
    (ref) => FirebasePushService(ref.watch(preferencesProvider)));

final authUseCasesProvider = Provider((ref) => AuthUseCases(
    ref.watch(customerRepositoryProvider),
    ref.watch(sessionRepositoryProvider)));
final watchClientUseCaseProvider =
    Provider((ref) => WatchClient(ref.watch(customerRepositoryProvider)));
final paymentUseCasesProvider =
    Provider((ref) => PaymentUseCases(ref.watch(customerRepositoryProvider)));
final messageUseCasesProvider =
    Provider((ref) => MessageUseCases(ref.watch(customerRepositoryProvider)));
final submitInformationProvider = Provider((ref) => SubmitInformation(
    ref.watch(customerRepositoryProvider),
    ref.watch(documentsRepositoryProvider)));
