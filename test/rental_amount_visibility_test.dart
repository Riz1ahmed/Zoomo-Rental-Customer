import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_customer/core/di/dependencies.dart';
import 'package:ebike_customer/domain/entities/rental_message.dart';

import 'dart:async';

import 'package:ebike_customer/domain/entities/client_model.dart';
import 'package:ebike_customer/presentation/dashboard/dashboard_screen.dart';
import 'package:ebike_customer/domain/repositories/customer_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _DashboardFirestore implements CustomerRepository {
  List<RentalMessage> _notifications = [];
  final updates = StreamController<List<RentalMessage>>.broadcast();
  set notifications(List<RentalMessage> value) {
    _notifications = value;
    updates.add(value);
  }

  @override
  Stream<List<RentalMessage>> watchNotifications(String clientId) async* {
    yield _notifications;
    yield* updates.stream;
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
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
  });
  testWidgets(
    'Inactive dashboard keeps history but hides rental and due details',
    (tester) async {
      final service = _DashboardFirestore();
      addTearDown(service.updates.close);
      await tester.pumpWidget(
        testScope(
          MaterialApp(
            home: DashboardScreen(
              client: ClientModel(
                id: 'example',
                username: 'example',
                status: ClientStatus.inactive,
                bikeNumber: 'OLD',
                rentalAmount: '150',
                showRentalAmount: true,
                nextPaymentDate: DateTime(2020),
              ),
            ),
          ),
          repository: service,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('currently inactive'), findsOneWidget);
      expect(find.text('Payment History'), findsOneWidget);
      expect(find.text('Recent Messages'), findsOneWidget);
      expect(find.text('Cycle Active'), findsNothing);
      expect(find.text('Payment due'), findsNothing);
      expect(find.text('Bike Number'), findsNothing);
      expect(find.text('Rental Amount'), findsNothing);
    },
  );

  testWidgets('Rental amount remains hidden until the admin enables it', (
    tester,
  ) async {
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
      await tester.pumpWidget(
        testScope(
          MaterialApp(home: DashboardScreen(client: value)),
          repository: service,
        ),
      );
      await tester.pumpAndSettle();
    }

    await showDashboard(client());
    expect(find.text('Rental Amount'), findsNothing);
    expect(find.text('€150'), findsNothing);

    await showDashboard(client(show: true));
    expect(find.text('Rental Amount'), findsOneWidget);
    expect(find.text('€150'), findsOneWidget);

    await showDashboard(client(show: false));
    expect(find.text('Rental Amount'), findsNothing);
    expect(find.text('€150'), findsNothing);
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

      await tester.pumpWidget(
        testScope(
          MaterialApp(
            home: DashboardScreen(client: client(DateTime(2027, 1, 31))),
          ),
          repository: service,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('31 Jan 2027'), findsOneWidget);

      service.notifications = [
        const RentalMessage(
          id: '',
          title: 'Payment Confirmed',
          message: 'Your rental payment for January 2027 has been confirmed as paid.',
        ),
      ];
      await tester.pumpWidget(
        testScope(
          MaterialApp(
            home: DashboardScreen(client: client(DateTime(2027, 2, 28))),
          ),
          repository: service,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('31 Jan 2027'), findsNothing);
      expect(find.text('28 Feb 2027'), findsOneWidget);
      expect(find.text('Payment Confirmed'), findsOneWidget);
    },
  );
}
