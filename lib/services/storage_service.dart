import 'dart:math';
import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final _storage = FirebaseStorage.instance;

  /// Uploads a new JPEG version without overwriting the currently approved
  /// or submitted document. The previous version is deleted after the
  /// Firestore update succeeds.
  Future<String> uploadDocument({
    required String clientId,
    required String docType,
    required Uint8List bytes,
  }) async {
    final version = '${DateTime.now().microsecondsSinceEpoch}-'
        '${Random.secure().nextInt(1 << 32).toRadixString(16)}';
    final ref = _storage.ref('clients/$clientId/$docType-$version.jpg');
    try {
      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      return await ref.getDownloadURL();
    } catch (_) {
      await _deleteIfPossible(ref);
      rethrow;
    }
  }

  Future<void> deleteDocument(String clientId, String url) async {
    try {
      final ref = _storage.refFromURL(url);
      if (ref.bucket == _storage.bucket &&
          ref.fullPath.startsWith('clients/$clientId/')) {
        await _deleteIfPossible(ref);
      }
    } catch (_) {
      // A legacy URL may not reference a file in this Firebase Storage bucket.
    }
  }

  Future<void> _deleteIfPossible(Reference ref) async {
    try {
      await ref.delete();
    } catch (_) {
      // Cleanup can fail if the object is already gone or the device is offline.
    }
  }
}
