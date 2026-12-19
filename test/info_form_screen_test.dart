import 'package:ebike_customer/models/client_model.dart';
import 'package:ebike_customer/screens/info_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Submitted information remains editable with saved documents',
      (tester) async {
    final client = ClientModel(
      id: 'testclient',
      username: 'testclient',
      fullName: 'Test Client',
      phone: '12345678',
      address: 'Example address',
      passportUrl: 'passport.jpg',
      recepisseUrl: 'recepisse.jpg',
      domicileUrl: 'domicile.jpg',
      status: ClientStatus.pendingConfirmation,
    );

    await tester.pumpWidget(MaterialApp(home: InfoFormScreen(client: client)));
    expect(find.text('Test Client'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Corrected Name');
    expect(find.text('Corrected Name'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Update'),
      300,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text('Update'), findsOneWidget);
    expect(find.text('Uploaded · Tap to replace'), findsWidgets);
    expect(find.text('Submit'), findsNothing);
    expect(tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Update')).onPressed,
        isNotNull);
  });
}
