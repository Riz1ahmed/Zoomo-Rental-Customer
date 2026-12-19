import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/client_model.dart';

class InfoSubmissionClosedException implements Exception {
  @override
  String toString() => 'Your information has already been approved.';
}

class FirestoreService {
  final _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _clients => _db.collection('clients');

  /// Returns the client's doc id if username/password match, else null.
  /// Admin creates every client doc beforehand, so a match here always
  /// means a real, admin-issued account.
  Future<String?> login(String username, String password) async {
    final query = await _clients
        .where('username', isEqualTo: username.toLowerCase())
        .where('password', isEqualTo: password)
        .limit(1)
        .get();
    if (query.docs.isEmpty) return null;
    return query.docs.first.id;
  }

  Stream<ClientModel> watchClient(String id) {
    return _clients.doc(id).snapshots().map(ClientModel.fromDoc);
  }

  static const _documentFields = ['passportUrl', 'recepisseUrl', 'domicileUrl'];

  /// Submits or updates information only while the account awaits approval.
  /// Returns the URLs of documents that were replaced by this submission.
  Future<List<String>> submitInfo(String id, Map<String, dynamic> fields) async {
    final ref = _clients.doc(id);
    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data();
      if (data == null) throw StateError('Client account no longer exists.');
      final status = statusFromString(data['status']);
      if (status != ClientStatus.pendingInfo &&
          status != ClientStatus.pendingConfirmation) {
        throw InfoSubmissionClosedException();
      }

      final replacedUrls = <String>[];
      final retainedUrls = <String>{};
      for (final field in _documentFields) {
        final oldUrl = data[field] as String? ?? '';
        final newUrl = fields[field] as String? ?? oldUrl;
        if (newUrl.isEmpty) throw StateError('All three documents are required.');
        retainedUrls.add(newUrl);
        if (oldUrl.isNotEmpty && oldUrl != newUrl) replacedUrls.add(oldUrl);
      }

      transaction.update(ref, {
        ...fields,
        'status': 'pendingConfirmation',
        'infoUpdatedAt': FieldValue.serverTimestamp(),
      });
      return replacedUrls.where((url) => !retainedUrls.contains(url)).toSet().toList();
    });
  }

  Future<Set<String>> getDocumentUrls(String id) async {
    final snapshot = await _clients.doc(id).get(const GetOptions(source: Source.server));
    final data = snapshot.data() ?? {};
    return _documentFields.map((field) => data[field]).whereType<String>().toSet();
  }

  Stream<List<Map<String, dynamic>>> watchNotifications(String clientId) {
    return _clients
        .doc(clientId)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => {...d.data(), 'id': d.id}).toList());
  }

  /// Saves this device's push token on the client doc so Cloud Functions
  /// can send a reminder push later. Safe to call every login — it just
  /// overwrites the previous token.
  Future<void> saveFcmToken(String clientId, String token) async {
    await _clients.doc(clientId).update({'fcmToken': token});
  }
}
