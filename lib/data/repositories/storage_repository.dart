import 'dart:typed_data';
import '../../domain/repositories/document_repository.dart';
import '../datasources/remote/storage_service.dart';

class StorageRepository implements DocumentRepository {
  StorageService? _source;
  StorageService get _storage => _source ??= StorageService();

  @override
  Future<String> uploadDocument({
    required String clientId,
    required String docType,
    required Uint8List bytes,
  }) =>
      _storage.uploadDocument(
          clientId: clientId, docType: docType, bytes: bytes);

  @override
  Future<void> deleteDocument(String clientId, String url) =>
      _storage.deleteDocument(clientId, url);
}
