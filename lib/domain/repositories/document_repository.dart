import 'dart:typed_data';

abstract interface class DocumentRepository {
  Future<String> uploadDocument({
    required String clientId,
    required String docType,
    required Uint8List bytes,
  });
  Future<void> deleteDocument(String clientId, String url);
}
