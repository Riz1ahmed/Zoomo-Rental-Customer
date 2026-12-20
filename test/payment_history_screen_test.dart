import 'dart:async';

import 'package:ebike_customer/models/client_model.dart';
import 'package:ebike_customer/models/payment_record.dart';
import 'package:ebike_customer/screens/payment_history_screen.dart';
import 'package:ebike_customer/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _HistoryFirestore implements FirestoreService {
  final clientUpdates = StreamController<ClientModel>();
  String? requestedClientId;

  @override
  Stream<ClientModel> watchClient(String id) => clientUpdates.stream;

  @override
  Stream<List<PaymentRecord>> watchPayments(String clientId) {
    requestedClientId = clientId;
    return Stream.value(const [
      PaymentRecord(
          id: 'a',
          clientId: 'alice',
          username: 'alice',
          billingMonth: '2027-01',
          amount: '145'),
      PaymentRecord(
          id: 'b',
          clientId: 'alice',
          username: 'alice',
          billingMonth: '2026-12',
          amount: '125'),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
      'Customer sees only own monthly history and visibility-controlled amounts',
      (tester) async {
    final service = _HistoryFirestore();
    addTearDown(service.clientUpdates.close);
    ClientModel client(bool showAmount) => ClientModel(
        id: 'alice', username: 'alice', showRentalAmount: showAmount);
    await tester.pumpWidget(MaterialApp(
        home: PaymentHistoryScreen(client: client(false), firestore: service)));
    await tester.pumpAndSettle();
    expect(service.requestedClientId, 'alice');
    expect(find.text('January 2027'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('145'), findsNothing);
    expect(find.text('125'), findsNothing);

    service.clientUpdates.add(client(true));
    await tester.pumpAndSettle();
    expect(find.text('145'), findsOneWidget);
    expect(find.text('125'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2026').last);
    await tester.pumpAndSettle();
    expect(find.text('January 2027'), findsNothing);
    expect(find.text('December 2026'), findsOneWidget);

    service.clientUpdates.add(client(false));
    await tester.pumpAndSettle();
    expect(find.text('125'), findsNothing);
  });
}
