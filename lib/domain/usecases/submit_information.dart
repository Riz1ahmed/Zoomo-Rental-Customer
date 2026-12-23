import 'dart:async';
import 'dart:typed_data';

import '../entities/info_submission.dart';
import '../../core/utils/phone_number_utils.dart';
import '../repositories/customer_repository.dart';
import '../repositories/document_repository.dart';

/// Coordinates upload, conditional commit and safe replacement cleanup.
class SubmitInformation {
  final ClientRepository clients;
  final DocumentRepository documents;
  const SubmitInformation(this.clients, this.documents);

  Future<InfoSubmissionResult> call({
    required String clientId,
    required Map<String, dynamic> fields,
    required String? expectedSubmissionId,
    required Map<String, Future<Uint8List> Function()> replacements,
    required bool Function() isOpen,
    required void Function(String) onProgress,
  }) async {
    for (final (key, requiredPhone, label) in [
      ('phone', true, 'Phone number'),
      ('referrerPhone', false, 'Referrer phone number'),
    ]) {
      // Partial updates intentionally omit untouched invalid legacy numbers.
      if (!fields.containsKey(key)) continue;
      final value = fields[key];
      final error = value is! String
          ? 'Use digits only, optionally starting with +'
          : phoneNumberError(value, isRequired: requiredPhone);
      if (error != null) throw FormatException('$label: $error');
    }
    final uploadedUrls = <String, String>{};
    bool writeAttempted = false;
    final files = replacements.entries.toList();
    try {
      for (var index = 0; index < files.length; index++) {
        if (!isOpen()) throw InfoSubmissionClosedException();
        final entry = files[index];
        final progress = '${index + 1}/${files.length}';
        onProgress('Preparing document $progress...');
        final bytes = await entry.value().timeout(
          const Duration(seconds: 45),
          onTimeout: () {
            throw TimeoutException(
              'Preparing the document took too long. Please try again.',
            );
          },
        );
        if (!isOpen()) throw InfoSubmissionClosedException();
        onProgress('Uploading document $progress...');
        uploadedUrls['${entry.key}Url'] = await documents.uploadDocument(
          clientId: clientId,
          docType: entry.key,
          bytes: bytes,
        );
      }
      if (!isOpen()) throw InfoSubmissionClosedException();
      onProgress('Saving information...');
      writeAttempted = true;
      final result = await clients.submitInfo(clientId, {
        ...fields,
        ...uploadedUrls,
      }, expectedSubmissionId: expectedSubmissionId);
      unawaited(_deleteDocuments(clientId, result.replacedUrls));
      return result;
    } catch (error) {
      // Do not delete staged objects after a possibly committed transaction.
      if (!writeAttempted || error is! InfoSubmissionUnconfirmedException) {
        unawaited(_deleteDocuments(clientId, uploadedUrls.values));
      }
      rethrow;
    }
  }

  Future<void> _deleteDocuments(String clientId, Iterable<String> urls) async {
    for (final url in urls) {
      try {
        await documents.deleteDocument(clientId, url);
      } catch (_) {
        // Cleanup is best effort. A failure must not undo the committed
        // document or prevent cleanup of any other replaced object.
      }
    }
  }
}
