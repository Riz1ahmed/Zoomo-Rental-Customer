import 'dart:async';
import 'package:ebike_customer/models/client_model.dart';
import 'package:ebike_customer/screens/dashboard_screen.dart';
import 'package:ebike_customer/services/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _DashboardFirestore implements FirestoreService {
  List<Map<String, dynamic>> _notifications = [];
  final updates = StreamController<List<Map<String, dynamic>>>.broadcast();
  set notifications(List<Map<String, dynamic>> value) {
    _notifications = value;
    updates.add(value);
  }

  @override
  Stream<List<Map<String, dynamic>>> watchNotifications(
      String clientId) async* {
    yield _notifications;
    yield* updates.stream;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('Inactive dashboard keeps history but hides rental and due details', (tester) async {
    final service = _DashboardFirestore();
    addTearDown(service.updates.close);
    await tester.pumpWidget(MaterialApp(home: DashboardScreen(
      client: ClientModel(id: 'example', username: 'example', status: ClientStatus.inactive,
        bikeNumber: 'OLD', rentalAmount: '150', showRentalAmount: true, nextPaymentDate: DateTime(2020)),
      firestore: service)));
    await tester.pumpAndSettle();
    expect(find.textContaining('currently inactive'), findsOneWidget);
    expect(find.text('Payment History'), findsOneWidget);
    expect(find.text('Recent Messages'), findsOneWidget);
    expect(find.text('Cycle Active'), findsNothing);
    expect(find.text('Payment due'), findsNothing);
    expect(find.text('Bike Number'), findsNothing);
    expect(find.text('Rental Amount'), findsNothing);
  });

  testWidgets('Rental amount remains hidden until the admin enables it',
      (tester) async {
    final service = _DashboardFirestore();
    addTearDown(service.updates.close);
    ClientModel client({bool? show}) => ClientModel(
          id: 'example',
          username: 'example',
          status: ClientStatus.active,
          rentalAmount: '150',
          showRentalAmount: show ?? false,
          nextPaymentDate: DateTime(2027, 1, 31),
        );

    Future<void> showDashboard(ClientModel value) async {
      await tester.pumpWidget(MaterialApp(
          home: DashboardScreen(client: value, firestore: service)));
      await tester.pumpAndSettle();
    }

    await showDashboard(client());
    expect(find.text('Rental Amount'), findsNothing);
    expect(find.text('150'), findsNothing);

    await showDashboard(client(show: true));
    expect(find.text('Rental Amount'), findsOneWidget);
    expect(find.text('150'), findsOneWidget);

    await showDashboard(client(show: false));
    expect(find.text('Rental Amount'), findsNothing);
    expect(find.text('150'), findsNothing);
  });

  testWidgets(
      'Customer dashboard reflects the advanced date and payment notification',
      (tester) async {
    final service = _DashboardFirestore();
    addTearDown(service.updates.close);
    ClientModel client(DateTime date) => ClientModel(
          id: 'example',
          username: 'example',
          status: ClientStatus.active,
          nextPaymentDate: date,
        );

    await tester.pumpWidget(MaterialApp(
        home: DashboardScreen(
      client: client(DateTime(2027, 1, 31)),
      firestore: service,
    )));
    await tester.pumpAndSettle();
    expect(find.text('31 Jan 2027'), findsOneWidget);

    service.notifications = [
      {
        'title': 'Payment Confirmed',
        'message':
            'Your rental payment for January 2027 has been confirmed as paid.'
      },
    ];
    await tester.pumpWidget(MaterialApp(
        home: DashboardScreen(
      client: client(DateTime(2027, 2, 28)),
      firestore: service,
    )));
    await tester.pumpAndSettle();
    expect(find.text('31 Jan 2027'), findsNothing);
    expect(find.text('28 Feb 2027'), findsOneWidget);
    expect(find.text('Payment Confirmed'), findsOneWidget);
  });
}
