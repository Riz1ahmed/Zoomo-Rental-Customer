import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_customer/core/di/dependencies.dart';

import 'dart:async';

import 'package:ebike_customer/domain/entities/client_model.dart';
import 'package:ebike_customer/domain/entities/payment_record.dart';
import 'package:ebike_customer/presentation/payments/payment_history_screen.dart';
import 'package:ebike_customer/domain/repositories/customer_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _HistoryFirestore implements CustomerRepository {
  final clientUpdates = StreamController<ClientModel>();
  String? requestedClientId;

  @override
  Stream<ClientModel> watchClient(String id) => clientUpdates.stream;

  @override
  Stream<List<PaymentRecord>> watchPayments(String clientId) {
    requestedClientId = clientId;
    return Stream.value([
      PaymentRecord(
        id: 'a',
        billingMonth: '2027-01',
        amount: '145',
        dueDate: DateTime(2027, 1, 20),
        confirmedAt: DateTime(2026, 12, 20, 3, 19),
      ),
      PaymentRecord(
        id: 'b',
        billingMonth: '2026-12',
        amount: '125',
        dueDate: DateTime(2026, 12, 20),
        confirmedAt: DateTime(2026, 12, 22, 12, 30),
      ),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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
    'Customer sees only own monthly history and visibility-controlled amounts',
    (tester) async {
      final service = _HistoryFirestore();
      addTearDown(service.clientUpdates.close);
      ClientModel client(bool showAmount) => ClientModel(
        id: 'alice',
        username: 'alice',
        showRentalAmount: showAmount,
      );
      await tester.pumpWidget(
        testScope(
          MaterialApp(home: PaymentHistoryScreen(client: client(false))),
          repository: service,
        ),
      );
      await tester.pumpAndSettle();
      expect(service.requestedClientId, 'alice');
      expect(find.text('January 2027'), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.textContaining('Due:'), findsNothing);
      expect(find.text('Confirmed: 20/12/26, 03:19'), findsOneWidget);
      expect(find.text('Confirmed: 22/12/26, 12:30'), findsOneWidget);
      expect(find.text('€145'), findsNothing);
      expect(find.text('€125'), findsNothing);

      service.clientUpdates.add(client(true));
      await tester.pumpAndSettle();
      expect(find.text('€145'), findsOneWidget);
      expect(find.text('€125'), findsOneWidget);

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2026').last);
      await tester.pumpAndSettle();
      expect(find.text('January 2027'), findsNothing);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('Confirmed: 20/12/26, 03:19'), findsNothing);
      expect(find.text('Confirmed: 22/12/26, 12:30'), findsOneWidget);

      service.clientUpdates.add(client(false));
      await tester.pumpAndSettle();
      expect(find.text('€125'), findsNothing);
    },
  );
}
