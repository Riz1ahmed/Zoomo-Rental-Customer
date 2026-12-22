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

ClientModel _client({ClientStatus status = ClientStatus.pendingConfirmation}) {
  return ClientModel(
    id: 'testclient',
    username: 'testclient',
    fullName: 'Test Client',
    phone: '12345678',
    address: 'Example address',
    passportUrl: 'passport.jpg',
    recepisseUrl: 'recepisse.jpg',
    domicileUrl: 'domicile.jpg',
    status: status,
  );
}

class _FakeFirestoreService implements CustomerRepository {
  final result = Completer<InfoSubmissionResult>();

  @override
  Future<InfoSubmissionResult> submitInfo(
          String id, Map<String, dynamic> fields,
          {required String? expectedSubmissionId}) =>
      result.future;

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
  }) async =>
      _PickedFile(file);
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
    ProviderScope(overrides: [
      if (repository != null)
        customerRepositoryProvider.overrideWithValue(repository),
    ], child: child);

void main() {
  testWidgets('Submitted information remains editable with saved documents',
      (tester) async {
    await tester.pumpWidget(
        testScope(MaterialApp(home: InfoFormScreen(client: _client()))));
    expect(find.text('Test Client'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Corrected Name');
    expect(find.text('Corrected Name'), findsOneWidget);

    await _scrollTo(tester, find.text('Update'));
    expect(find.text('Update'), findsOneWidget);
    expect(find.text('Uploaded · Tap to replace'), findsWidgets);
    expect(find.text('Submit'), findsNothing);
    expect(
        tester
            .widget<ElevatedButton>(
                find.widgetWithText(ElevatedButton, 'Update'))
            .onPressed,
        isNotNull);
  });

  testWidgets(
      'A confirmed save stops loading without waiting for the client stream',
      (tester) async {
    final service = _FakeFirestoreService();
    await tester.pumpWidget(testScope(
        MaterialApp(
            home: InfoFormScreen(
          client: _client(status: ClientStatus.pendingInfo),
        )),
        repository: service));
    await _scrollTo(tester, find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await tester.pump();
    expect(find.text('Saving information...'), findsOneWidget);

    service.result.complete(const InfoSubmissionResult(
      submissionId: 'submitted',
      documentUrls: {
        'passportUrl': 'new-passport.jpg',
        'recepisseUrl': 'recepisse.jpg',
        'domicileUrl': 'domicile.jpg'
      },
      replacedUrls: [],
    ));
    await tester.pumpAndSettle();
    expect(find.text('Update'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('An unconfirmed save clears loading and allows retry',
      (tester) async {
    final service = _FakeFirestoreService();
    await tester.pumpWidget(testScope(
        MaterialApp(
            home: InfoFormScreen(
          client: _client(),
        )),
        repository: service));
    await _scrollTo(tester, find.text('Update'));
    await tester.tap(find.text('Update'));
    await tester.pump();
    service.result.completeError(InfoSubmissionUnconfirmedException());
    await tester.pumpAndSettle();
    expect(find.text('Update'), findsOneWidget);
    expect(
        find.textContaining('Check your internet connection'), findsOneWidget);
    expect(
        tester
            .widget<ElevatedButton>(
                find.widgetWithText(ElevatedButton, 'Update'))
            .onPressed,
        isNotNull);
  });

  testWidgets('Preview opens the selected local image and supports zoom',
      (tester) async {
    final directory =
        Directory.systemTemp.createTempSync('document_preview_test');
    final file = File('${directory.path}/selected.png');
    file.writeAsBytesSync(img.encodePng(img.Image(width: 20, height: 20)));
    final previous = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _FakeFilePicker(file);
    addTearDown(() {
      FilePickerPlatform.instance = previous;
      directory.deleteSync(recursive: true);
    });

    await tester.pumpWidget(
        testScope(MaterialApp(home: InfoFormScreen(client: _client()))));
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
