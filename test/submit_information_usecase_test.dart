import 'dart:async';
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
  Completer<InfoSubmissionResult>? pending;
  InfoSubmissionResult result = const InfoSubmissionResult(
    submissionId: 'new-id',
    documentUrls: {'passportUrl': 'new-passport'},
    replacedUrls: ['old-passport'],
  );
  @override
  Future<InfoSubmissionResult> submitInfo(
    String id,
    Map<String, dynamic> fields, {
    required String? expectedSubmissionId,
  }) async {
    this.fields = fields;
    expectedId = expectedSubmissionId;
    if (error != null) throw error!;
    return pending?.future ?? result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Documents implements DocumentRepository {
  final deleted = <String>[];
  String? deleteFailure;

  @override
  Future<String> uploadDocument({
    required String clientId,
    required String docType,
    required Uint8List bytes,
  }) async => 'new-$docType';

  @override
  Future<void> deleteDocument(String clientId, String url) async {
    deleted.add(url);
    if (url == deleteFailure) throw StateError('synthetic cleanup failure');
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
      save({'phone': '+123456789', 'referrerPhone': ''}),
      throwsFormatException,
    );
    await expectLater(
      save({'phone': '+1234567890', 'referrerPhone': '123456789'}),
      throwsFormatException,
    );
    await expectLater(
      save({'phone': '+1234567890', 'referrerPhone': 'abc'}),
      throwsFormatException,
    );
    expect(clients.fields, isNull);
    await save({'phone': '+1234567890', 'referrerPhone': ''});
    expect(clients.fields, {'phone': '+1234567890', 'referrerPhone': ''});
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

  test('old object cleanup waits for confirmed Firestore write', () async {
    clients.pending = Completer<InfoSubmissionResult>();
    final submitted = submit();
    await Future<void>.delayed(Duration.zero);
    expect(clients.fields?['passportUrl'], 'new-passport');
    expect(documents.deleted, isEmpty);
    clients.pending!.complete(clients.result);
    await submitted;
    expect(documents.deleted, ['old-passport']);
  });

  test('unchanged document refs have no cleanup and a cleanup failure does not invalidate save', () async {
    clients.result = const InfoSubmissionResult(
      submissionId: 'unchanged',
      documentUrls: {'passportUrl': 'kept'},
      replacedUrls: [],
    );
    final noReplacement = await SubmitInformation(clients, documents)(
      clientId: 'client',
      fields: {'fullName': 'Changed'},
      expectedSubmissionId: 'old-id',
      replacements: {},
      isOpen: () => true,
      onProgress: progress.add,
    );
    expect(noReplacement.submissionId, 'unchanged');
    expect(documents.deleted, isEmpty);
    clients.result = const InfoSubmissionResult(
      submissionId: 'new-id',
      documentUrls: {'passportUrl': 'new-passport'},
      replacedUrls: ['old-passport', 'old-domicile'],
    );
    documents.deleteFailure = 'old-passport';
    expect((await submit()).submissionId, 'new-id');
    await Future<void>.delayed(Duration.zero);
    expect(documents.deleted, ['old-passport', 'old-domicile']);
  });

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
