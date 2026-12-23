import '../../converters/document_storage_identity.dart';

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/entities/client_model.dart';
import '../../../domain/entities/payment_record.dart';
import '../../../domain/entities/info_submission.dart';
import '../../../domain/entities/rental_message.dart';
import '../../models/client_data_model.dart';
import '../../models/client_submission_data_model.dart';
import '../../models/payment_data_model.dart';
import '../../models/message_data_model.dart';

class _FirestoreCursor implements MessageCursor {
  final DocumentSnapshot<Map<String, dynamic>> snapshot;
  const _FirestoreCursor(this.snapshot);
}

class FirestoreService {
  final _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _clients =>
      _db.collection('clients');

  /// Returns the client's doc id if username/password match, else null.
  /// Admin creates every client doc beforehand, so a match here always
  /// means a real, admin-issued account.
  Future<String?> login(String username, String password) async {
    final query = await _clients
        .where('username', isEqualTo: username)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();
    if (query.docs.isEmpty) return null;
    return query.docs.first.id;
  }

  Stream<ClientModel?> watchClient(String id) {
    return _clients
        .doc(id)
        .snapshots(includeMetadataChanges: true)
        .where((doc) => doc.exists || !doc.metadata.isFromCache)
        .map(
          (doc) => doc.exists
              ? ClientDataModel.fromJson(doc.data() ?? {})
                    .copyWith(id: doc.id)
                    .toEntity()
              : null,
        );
  }

  Stream<List<PaymentRecord>> watchPayments(String clientId) {
    return _db
        .collection('payments')
        .where('clientId', isEqualTo: clientId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map(
                    (doc) =>
                        PaymentDataModel.fromJson(doc.data())
                            .copyWith(id: doc.id)
                            .toEntity(),
                  )
                  .toList()
                ..sort(PaymentRecord.newestFirst),
        );
  }

  static const _documentFields = ['passportUrl', 'recepisseUrl', 'domicileUrl'];

  /// Submits or updates information only while the account awaits approval.
  /// Confirms the save through either the transaction response or a server
  /// snapshot, so a delayed transaction callback cannot leave the UI waiting.
  Future<InfoSubmissionResult> submitInfo(
    String id,
    Map<String, dynamic> fields, {
    required String? expectedSubmissionId,
  }) async {
    final ref = _clients.doc(id);
    final submissionId = _clients.doc().id;
    InfoSubmissionResult? submitted;
    final confirmation = Completer<InfoSubmissionResult>();
    final subscription = ref
        .snapshots(includeMetadataChanges: true)
        .listen(
          (snapshot) {
            if (!snapshot.metadata.isFromCache &&
                !snapshot.metadata.hasPendingWrites &&
                snapshot.data()?['infoSubmissionId'] == submissionId &&
                submitted != null &&
                !confirmation.isCompleted) {
              confirmation.complete(submitted!);
            }
          },
          onError: (Object _) {
            // The transaction response remains available if the listener fails.
          },
        );

    final transactionFuture = _db.runTransaction(
      (transaction) async {
        final snapshot = await transaction.get(ref);
        final data = snapshot.data();
        if (data == null) throw StateError('Your account no longer exists.');
        // If the server already committed this exact attempt, a retry is
        // successful even if the original acknowledgement was lost.
        if (data['infoSubmissionId'] == submissionId && submitted != null) {
          return submitted!;
        }
        final current = ClientSubmissionDataModel.fromJson(data);
        final status = ClientDataModel.statusFromString(current.status);
        if (status != ClientStatus.pendingInfo &&
            status != ClientStatus.pendingConfirmation) {
          throw InfoSubmissionClosedException();
        }
        if (current.infoSubmissionId != expectedSubmissionId) {
          throw InfoSubmissionConflictException();
        }

        final replacedUrls = <String>[];
        final retainedUrls = <String, String>{};
        for (final field in _documentFields) {
          final oldUrl = current.documentUrls[field] ?? '';
          final newUrl = fields[field] as String? ?? oldUrl;
          if (newUrl.isEmpty) {
            throw StateError('All three documents are required.');
          }
          retainedUrls[field] = newUrl;
          if (oldUrl.isNotEmpty && oldUrl != newUrl) replacedUrls.add(oldUrl);
        }

        transaction.update(
          ref,
          ClientSubmissionDataModel.submissionPatch(fields, submissionId),
        );
        final result = InfoSubmissionResult(
          submissionId: submissionId,
          documentUrls: retainedUrls,
          replacedUrls: unreferencedDocumentUrls(
            replacedUrls,
            retainedUrls.values,
          ),
        );
        submitted = result;
        return result;
      },
      timeout: const Duration(seconds: 15),
      maxAttempts: 3,
    );

    try {
      return await Future.any([transactionFuture, confirmation.future])
          .timeout(const Duration(seconds: 40));
    } catch (error) {
      final definiteRejection =
          error is InfoSubmissionClosedException ||
          error is InfoSubmissionConflictException ||
          error is StateError ||
          (error is FirebaseException && error.code == 'permission-denied');
      if (submitted == null && definiteRejection) rethrow;
      // A disconnect may occur after the server commits the write. Verify
      // this specific submission before telling the client it did not save.
      try {
        final snapshot = await ref
            .get(const GetOptions(source: Source.server))
            .timeout(const Duration(seconds: 8));
        if (snapshot.data()?['infoSubmissionId'] == submissionId &&
            submitted != null) {
          return submitted!;
        }
      } catch (_) {
        // The outcome is still uncertain while the server is unreachable.
      }
      throw InfoSubmissionUnconfirmedException();
    } finally {
      unawaited(subscription.cancel());
    }
  }

  Stream<List<RentalMessage>> watchNotifications(String clientId) {
    return _db
        .collection('messages')
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (doc) =>
                    MessageDataModel.fromJson(doc.data())
                        .copyWith(id: doc.id)
                        .toEntity(),
              )
              .toList(),
        );
  }

  Future<NotificationPage> loadNotifications(
    String clientId, {
    MessageCursor? after,
  }) async {
    Query<Map<String, dynamic>> query = _db
        .collection('messages')
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true);
    if (after != null) {
      query = query.startAfterDocument((after as _FirestoreCursor).snapshot);
    }
    final snapshot = await query
        .limit(25)
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    return NotificationPage(
      items: snapshot.docs
          .map(
            (doc) =>
                MessageDataModel.fromJson(doc.data())
                    .copyWith(id: doc.id)
                    .toEntity(),
          )
          .toList(),
      cursor: snapshot.docs.isEmpty
          ? after
          : _FirestoreCursor(snapshot.docs.last),
      hasMore: snapshot.docs.length == 25,
    );
  }

  Future<RentalMessage?> getMessage(String clientId, String messageId) async {
    final doc = await _db
        .collection('messages')
        .doc(messageId)
        .get()
        .timeout(const Duration(seconds: 15));
    final data = doc.data();
    if (data == null || data['clientId'] != clientId) return null;
    return MessageDataModel.fromJson(data).copyWith(id: doc.id).toEntity();
  }

  /// Saves this device's push token on the client doc so Cloud Functions
  /// can send a reminder push later. Safe to call every login — it just
  /// overwrites the previous token.
  Future<void> saveFcmToken(String clientId, String token) async {
    await _clients
        .doc(clientId)
        .update(ClientDataModel.legacyTokenPatch(token));
  }
}
