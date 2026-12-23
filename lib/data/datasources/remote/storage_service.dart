import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import '../../converters/document_storage_identity.dart';

class StorageService {
  final _storage = FirebaseStorage.instance;

  StorageService() {
    _storage.setMaxUploadRetryTime(const Duration(seconds: 45));
    _storage.setMaxOperationRetryTime(const Duration(seconds: 15));
  }

  /// Uploads a new JPEG version without overwriting the currently approved
  /// or submitted document. The previous version is deleted after the
  /// Firestore update succeeds.
  Future<String> uploadDocument({
    required String clientId,
    required String docType,
    required Uint8List bytes,
  }) async {
    final version =
        '${DateTime.now().microsecondsSinceEpoch}-'
        '${Random.secure().nextInt(1 << 32).toRadixString(16)}';
    final ref = _storage.ref('clients/$clientId/$docType-$version.jpg');
    final task = ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    try {
      await task.timeout(const Duration(seconds: 45));
      return await ref.getDownloadURL().timeout(const Duration(seconds: 15));
    } catch (error) {
      unawaited(_cancelAndCleanUp(task, ref));
      if (error is TimeoutException) {
        throw TimeoutException(
          'Document upload timed out. Check your internet connection and try again.',
        );
      }
      rethrow;
    }
  }

  Future<void> _cancelAndCleanUp(UploadTask task, Reference ref) async {
    try {
      await task.cancel().timeout(const Duration(seconds: 5));
    } catch (_) {
      // The upload may have already finished or been cancelled.
    }
    await _deleteIfPossible(ref);
  }

  Future<void> deleteDocument(String clientId, String url) async {
    try {
      final identity = documentStorageIdentity(url);
      if (identity != null &&
          isOwnedDocumentObject(identity, clientId, _storage.bucket)) {
        await _deleteIfPossible(_storage.ref(identity.path));
      }
    } catch (_) {
      // A legacy URL may not reference a file in this Firebase Storage bucket.
    }
  }

  Future<void> _deleteIfPossible(Reference ref) async {
    try {
      await ref.delete().timeout(const Duration(seconds: 15));
    } catch (_) {
      // Cleanup can fail if the object is already gone or the device is offline.
    }
  }
}
