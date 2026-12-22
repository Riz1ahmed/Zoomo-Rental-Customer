import 'dart:typed_data';

import 'package:ebike_customer/domain/entities/info_submission.dart';
import 'package:ebike_customer/domain/repositories/customer_repository.dart';
import 'package:ebike_customer/domain/repositories/document_repository.dart';
import 'package:ebike_customer/domain/usecases/submit_information.dart';
import 'package:flutter_test/flutter_test.dart';

class _Clients implements ClientRepository {
  Object? error;
  Map<String, dynamic>? fields;
  String? expectedId;
  @override
  Future<InfoSubmissionResult> submitInfo(
    String id,
    Map<String, dynamic> fields, {
    required String? expectedSubmissionId,
  }) async {
    this.fields = fields;
    expectedId = expectedSubmissionId;
    if (error != null) throw error!;
    return const InfoSubmissionResult(
      submissionId: 'new-id',
      documentUrls: {'passportUrl': 'new-passport'},
      replacedUrls: ['old-passport'],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Documents implements DocumentRepository {
  final deleted = <String>[];

  @override
  Future<String> uploadDocument({
    required String clientId,
    required String docType,
    required Uint8List bytes,
  }) async => 'new-$docType';

  @override
  Future<void> deleteDocument(String clientId, String url) async {
    deleted.add(url);
  }
}

void main() {
  late _Clients clients;
  late _Documents documents;
  late List<String> progress;
  Future<InfoSubmissionResult> submit() =>
      SubmitInformation(clients, documents)(
        clientId: 'client',
        fields: {'fullName': 'Test Client'},
        expectedSubmissionId: 'old-id',
        replacements: {'passport': () async => Uint8List(3)},
        isOpen: () => true,
        onProgress: progress.add,
      );

  setUp(() {
    clients = _Clients();
    documents = _Documents();
    progress = [];
  });

  test('invalid phone is rejected before upload or repository write', () async {
    var prepared = false;
    await expectLater(
      SubmitInformation(clients, documents)(
        clientId: 'client',
        fields: {'phone': '1234567890123456'},
        expectedSubmissionId: 'old-id',
        replacements: {
          'passport': () async {
            prepared = true;
            return Uint8List(3);
          },
        },
        isOpen: () => true,
        onProgress: progress.add,
      ),
      throwsFormatException,
    );
    expect(prepared, false);
    expect(clients.fields, isNull);
    expect(progress, isEmpty);
  });
  test('optional invalid referrer is rejected and legitimate international phone preserved', () async {
    Future<InfoSubmissionResult> save(Map<String, dynamic> fields) =>
        SubmitInformation(clients, documents)(
          clientId: 'client',
          fields: fields,
          expectedSubmissionId: 'old-id',
          replacements: {},
          isOpen: () => true,
          onProgress: progress.add,
        );
    await expectLater(
      save({'phone': '+123456789', 'referrerPhone': 'abc'}),
      throwsFormatException,
    );
    expect(clients.fields, isNull);
    await save({'phone': '+123456789', 'referrerPhone': ''});
    expect(clients.fields, {'phone': '+123456789', 'referrerPhone': ''});
  });

  test(
    'confirmed replacement updates fields and cleans old document',
    () async {
      final result = await submit();
      expect(result.submissionId, 'new-id');
      expect(clients.expectedId, 'old-id');
      expect(clients.fields, {
        'fullName': 'Test Client',
        'passportUrl': 'new-passport',
      });
      expect(progress, [
        'Preparing document 1/1...',
        'Uploading document 1/1...',
        'Saving information...',
      ]);
      expect(documents.deleted, ['old-passport']);
    },
  );

  test('definite rejection deletes staged replacement only', () async {
    clients.error = InfoSubmissionConflictException();
    await expectLater(
      submit(),
      throwsA(isA<InfoSubmissionConflictException>()),
    );
    expect(documents.deleted, ['new-passport']);
  });

  test('uncertain server commit preserves staged replacement', () async {
    clients.error = InfoSubmissionUnconfirmedException();
    await expectLater(
      submit(),
      throwsA(isA<InfoSubmissionUnconfirmedException>()),
    );
    expect(documents.deleted, isEmpty);
  });
}
