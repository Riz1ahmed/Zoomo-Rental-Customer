import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_customer/core/di/dependencies.dart';
import 'package:ebike_customer/domain/entities/info_submission.dart';

import 'dart:async';
import 'dart:io';

import 'package:ebike_customer/domain/entities/client_model.dart';
import 'package:ebike_customer/presentation/onboarding/info_form_screen.dart';
import 'package:ebike_customer/domain/repositories/customer_repository.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

ClientModel _client({
  ClientStatus status = ClientStatus.pendingConfirmation,
  String phone = '1234567890',
  String referrerPhone = '',
}) {
  return ClientModel(
    id: 'testclient',
    username: 'testclient',
    fullName: 'Test Client',
    phone: phone,
    referrerPhone: referrerPhone,
    address: 'Example address',
    passportUrl: 'passport.jpg',
    recepisseUrl: 'recepisse.jpg',
    domicileUrl: 'domicile.jpg',
    status: status,
  );
}

class _FakeFirestoreService implements CustomerRepository {
  final result = Completer<InfoSubmissionResult>();
  Map<String, dynamic>? actualFields;

  @override
  Future<InfoSubmissionResult> submitInfo(
    String id,
    Map<String, dynamic> fields, {
    required String? expectedSubmissionId,
  }) {
    actualFields = fields;
    return result.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _PickedFile extends PlatformFile {
  final File file;
  _PickedFile(this.file);

  @override
  Uri get uri => file.uri;
  @override
  String get name => file.path.split('/').last;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFilePicker extends FilePickerPlatform {
  final File file;
  _FakeFilePicker(this.file);

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => _PickedFile(file);
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
}

Widget testScope(Widget child, {CustomerRepository? repository}) =>
    ProviderScope(
      overrides: [
        if (repository != null)
          customerRepositoryProvider.overrideWithValue(repository),
      ],
      child: child,
    );

void main() {
  testWidgets(
    'phone fields reject invalid pasted edits and validate sign-only value on submit',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final service = _FakeFirestoreService();
      await tester.pumpWidget(
        testScope(
          MaterialApp(home: InfoFormScreen(client: _client())),
          repository: service,
        ),
      );
      final phone = find.byType(TextFormField).at(1);
      await tester.enterText(phone, '+1234567890123456');
      await tester.pumpAndSettle();
      expect(find.text('1234567890'), findsOneWidget);
      expect(find.text('+1234567890123456'), findsNothing);
      await tester.enterText(phone, '+123456789');
      await tester.pumpAndSettle();
      expect(find.text('+123456789'), findsOneWidget);
      expect(
        find.text('Phone number must have at least 10 digits'),
        findsOneWidget,
      );
      await tester.enterText(phone, '+1234567890');
      await tester.pumpAndSettle();
      expect(
        find.text('Phone number must have at least 10 digits'),
        findsNothing,
      );
      await tester.enterText(phone, '+123456789012345');
      await tester.pumpAndSettle();
      expect(find.text('+123456789012345'), findsOneWidget);
      final referrer = find.byType(TextFormField).at(4);
      await tester.ensureVisible(referrer);
      await tester.pumpAndSettle();
      await tester.enterText(referrer, 'Not a number');
      await tester.pumpAndSettle();
      expect(find.text('Not a number'), findsNothing);
      await tester.enterText(referrer, '123456789');
      await tester.pumpAndSettle();
      expect(
        find.text('Phone number must have at least 10 digits'),
        findsOneWidget,
      );
      await tester.enterText(referrer, '');
      await tester.pumpAndSettle();
      expect(
        find.text('Phone number must have at least 10 digits'),
        findsNothing,
      );
      await tester.enterText(referrer, '+');
      await tester.pumpAndSettle();
      expect(
        find.text('Use digits only, optionally starting with +'),
        findsOneWidget,
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.text('Update'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(service.actualFields, isNull);
    },
  );
  testWidgets(
    'editing pending legacy client does not rewrite untouched invalid phones',
    (tester) async {
      final service = _FakeFirestoreService();
      await tester.pumpWidget(
        testScope(
          MaterialApp(
            home: InfoFormScreen(
              client: _client(phone: 'legacy-ext', referrerPhone: 'legacy-ref'),
            ),
          ),
          repository: service,
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'Changed name');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.text('Update'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update'));
      await tester.pump();
      expect(service.actualFields?['fullName'], 'Changed name');
      expect(service.actualFields?.containsKey('phone'), false);
      expect(service.actualFields?.containsKey('referrerPhone'), false);
      service.result.complete(
        const InfoSubmissionResult(
          submissionId: 'saved',
          documentUrls: {
            'passportUrl': 'passport.jpg',
            'recepisseUrl': 'recepisse.jpg',
            'domicileUrl': 'domicile.jpg',
          },
          replacedUrls: [],
        ),
      );
      await tester.pumpAndSettle();
    },
  );

  testWidgets('unchanged legacy short numeric phone is omitted on correction', (
    tester,
  ) async {
    final service = _FakeFirestoreService();
    await tester.pumpWidget(
      testScope(
        MaterialApp(
          home: InfoFormScreen(
            client: _client(phone: '123456789', referrerPhone: '+123456789'),
          ),
        ),
        repository: service,
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, 'Corrected name');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Update'));
    await tester.tap(find.text('Update'));
    await tester.pump();
    expect(service.actualFields?['fullName'], 'Corrected name');
    expect(service.actualFields?.containsKey('phone'), false);
    expect(service.actualFields?.containsKey('referrerPhone'), false);
    service.result.complete(
      const InfoSubmissionResult(
        submissionId: 'updated',
        documentUrls: {},
        replacedUrls: [],
      ),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('Submitted information remains editable with saved documents', (
    tester,
  ) async {
    await tester.pumpWidget(
      testScope(MaterialApp(home: InfoFormScreen(client: _client()))),
    );
    expect(find.text('Test Client'), findsOneWidget);
    final heading = tester.widget<Text>(find.text('Waiting for approval'));
    final hint = tester.widget<Text>(
      find.text(
        'You can update your information and documents until they are approved.',
      ),
    );
    expect(heading.style?.fontWeight, FontWeight.w800);
    expect(heading.style!.fontSize!, greaterThan(hint.style!.fontSize!));
    await tester.enterText(find.byType(TextFormField).first, 'Corrected Name');
    expect(find.text('Corrected Name'), findsOneWidget);

    await _scrollTo(tester, find.text('Update'));
    expect(find.text('Update'), findsOneWidget);
    expect(find.text('Uploaded · Tap to replace'), findsWidgets);
    expect(find.text('Submit'), findsNothing);
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Update'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'A confirmed save stops loading without waiting for the client stream',
    (tester) async {
      final service = _FakeFirestoreService();
      await tester.pumpWidget(
        testScope(
          MaterialApp(
            home: InfoFormScreen(
              client: _client(status: ClientStatus.pendingInfo),
            ),
          ),
          repository: service,
        ),
      );
      await _scrollTo(tester, find.text('Submit'));
      await tester.tap(find.text('Submit'));
      await tester.pump();
      expect(find.text('Saving information...'), findsOneWidget);

      service.result.complete(
        const InfoSubmissionResult(
          submissionId: 'submitted',
          documentUrls: {
            'passportUrl': 'new-passport.jpg',
            'recepisseUrl': 'recepisse.jpg',
            'domicileUrl': 'domicile.jpg',
          },
          replacedUrls: [],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Update'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, 1000));
      await tester.pumpAndSettle();
      expect(find.text('Waiting for approval'), findsOneWidget);
      expect(
        find.text(
          'You can update your information and documents until they are approved.',
        ),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );

  for (final message in [
    'Could not read the selected image. Please select a valid photo.',
    'Could not open the selected image. Please select it again.',
    'Please upload a clear, smaller photo of your document and try again.',
  ]) {
    testWidgets('Document preparation error: $message', (tester) async {
      final service = _FakeFirestoreService();
      await tester.pumpWidget(
        testScope(
          MaterialApp(home: InfoFormScreen(client: _client())),
          repository: service,
        ),
      );
      await _scrollTo(tester, find.text('Update'));
      await tester.tap(find.text('Update'));
      await tester.pump();
      service.result.completeError(FormatException(message));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      for (final technical in [
        'FormatException',
        '200 KB',
        '500 KB',
        'compression',
      ]) {
        expect(find.textContaining(technical), findsNothing);
      }
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Update'),
            )
            .onPressed,
        isNotNull,
      );
    });
  }
  for (final (error, message) in [
    (
      StateError('FirebaseException: permission-denied storage/internal'),
      "Couldn't save your information. Please try again.",
    ),
    (
      const FormatException('Decoder compression KB technical string'),
      "Couldn't save your information. Please try again.",
    ),
    (
      TimeoutException('Database operation timed out internally'),
      'This is taking longer than expected. Check your internet connection and try again.',
    ),
    (
      InfoSubmissionClosedException(),
      'Your information has already been approved.',
    ),
    (
      InfoSubmissionConflictException(),
      'Your saved information has changed. Review it and try again.',
    ),
  ]) {
    testWidgets('Submission failure maps safely: $message', (tester) async {
      final service = _FakeFirestoreService();
      await tester.pumpWidget(
        testScope(
          MaterialApp(home: InfoFormScreen(client: _client())),
          repository: service,
        ),
      );
      await _scrollTo(tester, find.text('Update'));
      await tester.tap(find.text('Update'));
      await tester.pump();
      service.result.completeError(error);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      for (final technical in [
        'FirebaseException',
        'FormatException',
        'permission-denied',
        'storage/internal',
        'compression KB',
        'Database operation',
      ]) {
        expect(find.textContaining(technical), findsNothing);
      }
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Update'),
            )
            .onPressed,
        isNotNull,
      );
    });
  }

  testWidgets('An unconfirmed save clears loading and allows retry', (
    tester,
  ) async {
    final service = _FakeFirestoreService();
    await tester.pumpWidget(
      testScope(
        MaterialApp(home: InfoFormScreen(client: _client())),
        repository: service,
      ),
    );
    await _scrollTo(tester, find.text('Update'));
    await tester.tap(find.text('Update'));
    await tester.pump();
    service.result.completeError(InfoSubmissionUnconfirmedException());
    await tester.pumpAndSettle();
    expect(find.text('Update'), findsOneWidget);
    expect(
      find.textContaining('Check your internet connection'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Update'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('Preview opens the selected local image and supports zoom', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync(
      'document_preview_test',
    );
    final file = File('${directory.path}/selected.png');
    file.writeAsBytesSync(img.encodePng(img.Image(width: 20, height: 20)));
    final previous = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _FakeFilePicker(file);
    addTearDown(() {
      FilePickerPlatform.instance = previous;
      directory.deleteSync(recursive: true);
    });

    await tester.pumpWidget(
      testScope(MaterialApp(home: InfoFormScreen(client: _client()))),
    );
    await _scrollTo(tester, find.text('Passport Copy'));
    await tester.tap(find.text('Passport Copy'));
    await tester.pumpAndSettle();
    expect(find.text('selected.png'), findsOneWidget);
    await tester.tap(find.byTooltip('Preview Passport Copy'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    final provider = image.image as ResizeImage;
    expect((provider.imageProvider as FileImage).file.path, file.path);
  });
}
