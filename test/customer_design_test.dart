import 'package:ebike_customer/presentation/common/widgets/rental_brand_mark.dart';
import 'package:ebike_customer/presentation/dashboard/blocked_warning_banner.dart';
import 'package:ebike_customer/presentation/dashboard/active_status_indicator.dart';
import 'package:ebike_customer/core/di/dependencies.dart';
import 'package:ebike_customer/domain/entities/client_model.dart';
import 'package:ebike_customer/domain/entities/battery.dart';
import 'package:ebike_customer/domain/entities/payment_record.dart';
import 'package:ebike_customer/domain/entities/rental_message.dart';
import 'package:ebike_customer/domain/repositories/customer_repository.dart';
import 'package:ebike_customer/presentation/common/theme.dart';
import 'package:ebike_customer/presentation/dashboard/dashboard_screen.dart';
import 'package:ebike_customer/presentation/messages/notification_history_screen.dart';
import 'package:ebike_customer/presentation/messages/message_history_view.dart';
import 'package:ebike_customer/presentation/messages/message_summary.dart';
import 'package:ebike_customer/presentation/messages/message_history_notifier.dart';
import 'package:ebike_customer/presentation/onboarding/info_form_screen.dart';
import 'package:ebike_customer/presentation/payments/payment_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sampleCustomer = ClientModel(
  id: 'sample',
  username: 'alex01',
  fullName: 'Alex Weber',
  status: ClientStatus.active,
  bikeNumber: 'ZM-102',
  rentalAmount: '€150.00',
  showRentalAmount: true,
  nextPaymentDate: DateTime(2027, 1, 21),
);
final sampleMessages = [
  RentalMessage(
    id: '1',
    title: 'Hello',
    message: 'A message from your rental admin.',
    createdAt: DateTime(2026, 12, 22, 14, 23),
  ),
  RentalMessage(
    id: '2',
    title: 'Bike assigned',
    message: 'Bike ZM-102 has been assigned to you.',
    createdAt: DateTime(2026, 12, 20, 12, 47),
  ),
  RentalMessage(
    id: '3',
    title: 'Payment confirmed',
    message: 'Your December payment was confirmed.',
    createdAt: DateTime(2026, 12, 20, 3, 19),
  ),
  RentalMessage(
    id: '4',
    title: 'Payment confirmed',
    message: 'Your November payment was confirmed.',
    createdAt: DateTime(2026, 12, 20, 2, 58),
  ),
  RentalMessage(
    id: '5',
    title: 'Address update',
    message: 'Please update your current address.',
    createdAt: DateTime(2026, 12, 19, 13, 9),
  ),
];

class DesignFixture implements CustomerRepository {
  @override
  Stream<ClientModel?> watchClient(String id) => Stream.value(sampleCustomer);
  @override
  Stream<List<RentalMessage>> watchNotifications(String clientId) =>
      Stream.value(sampleMessages);
  @override
  Future<NotificationPage> loadNotifications(
    String clientId, {
    MessageCursor? after,
  }) async => NotificationPage(items: sampleMessages);
  @override
  Stream<List<PaymentRecord>> watchPayments(String clientId) => Stream.value([
    PaymentRecord(
      id: 'p1',
      billingMonth: '2026-12',
      amount: '€150',
      dueDate: DateTime(2026, 12, 21),
      confirmedAt: DateTime(2026, 12, 20, 3, 19),
    ),
    PaymentRecord(
      id: 'p2',
      billingMonth: '2026-11',
      amount: '€150',
      dueDate: DateTime(2026, 11, 21),
      confirmedAt: DateTime(2026, 11, 20, 2, 58),
    ),
  ]);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget customerDesignFixture(Widget screen) => ProviderScope(
  overrides: [customerRepositoryProvider.overrideWithValue(DesignFixture())],
  child: MaterialApp(theme: buildAppTheme(), home: screen),
);

Map<String, Widget> customerDesignScreens() => {
  'onboarding': InfoFormScreen(
    client: ClientModel(id: 'sample', username: 'alex01'),
  ),
  'home': DashboardScreen(client: sampleCustomer),
  'messages': const NotificationHistoryScreen(clientId: 'sample'),
  'payments': PaymentHistoryScreen(client: sampleCustomer),
};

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
    'Rider Home logo aligns beside greeting and username at narrow width',
    (tester) async {
      tester.view.physicalSize = const Size(320, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final client = ClientModel(
        id: 'sample',
        username: 'alex01',
        fullName: 'Alex Rider',
        status: ClientStatus.active,
      );
      await tester.pumpWidget(
        customerDesignFixture(DashboardScreen(client: client)),
      );
      await tester.pumpAndSettle();
      final mark = find.byType(RentalBrandMark);
      expect(mark, findsOneWidget);
      final logo = tester.getRect(mark);
      final greeting = tester.getRect(find.text('Hi, Alex Rider'));
      final userText = tester.widget<Text>(find.text('@alex01'));
      final nameText = tester.widget<Text>(find.text('Hi, Alex Rider'));
      expect(userText.style?.fontStyle, FontStyle.italic);
      expect(userText.style?.fontWeight, FontWeight.w400);
      expect(nameText.style?.fontStyle, isNot(FontStyle.italic));
      final username = tester.getRect(find.text('@alex01'));
      final logout = tester.getRect(find.byTooltip('Logout'));
      expect(logo.size, const Size(48, 48));
      expect(logo.right, lessThan(greeting.left));
      expect(greeting.right, lessThanOrEqualTo(logout.left));
      expect(logo.center.dy, closeTo((greeting.top + username.bottom) / 2, 1));
      expect(logout.right, lessThanOrEqualTo(320));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Payment card precedes status and rental details at narrow widths',
    (tester) async {
      tester.view.physicalSize = const Size(320, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final status in [
        ClientStatus.active,
        ClientStatus.blocked,
        ClientStatus.inactive,
      ]) {
        final client = ClientModel(
          id: 'sample',
          username: 'alex01',
          status: status,
          bikeNumber: 'ZR-100',
          nextPaymentDate: DateTime(2099, 1, 21),
        );
        await tester.pumpWidget(
          customerDesignFixture(DashboardScreen(client: client)),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(ActiveStatusIndicator),
          status == ClientStatus.active ? findsOneWidget : findsNothing,
        );
        expect(
          find.byIcon(Icons.block),
          status == ClientStatus.blocked ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(BlockedWarningBanner),
          status == ClientStatus.blocked ? findsOneWidget : findsNothing,
        );
        final statusText = switch (status) {
          ClientStatus.active => find.text('Cycle Active'),
          ClientStatus.blocked => find.textContaining(
            'Your cycle has been blocked.',
          ),
          _ => find.textContaining('currently inactive'),
        };
        final paymentButton = find.text('Payment History');
        expect(statusText, findsOneWidget);
        if (status == ClientStatus.inactive) {
          expect(find.text('Next Payment Date'), findsNothing);
          expect(
            tester.getRect(statusText).bottom,
            lessThan(tester.getRect(paymentButton).top),
          );
          expect(find.text('Bike Number'), findsNothing);
        } else {
          expect(find.text('Next Payment Date'), findsOneWidget);
          expect(
            tester.getRect(paymentButton).bottom,
            lessThan(tester.getRect(statusText).top),
          );
          expect(
            tester.getRect(statusText).bottom,
            lessThan(tester.getRect(find.text('Bike Number')).top),
          );
          expect(
            tester.getRect(find.text('Bike Number')).bottom,
            lessThan(tester.getRect(find.text('Recent Messages')).top),
          );
        }
        expect(find.byIcon(Icons.check_circle), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    },
  );
  testWidgets(
    'all assigned batteries display without marker and distinguish main',
    (tester) async {
      tester.view.physicalSize = const Size(320, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final client = ClientModel(
        id: 'sample',
        username: 'alex01',
        status: ClientStatus.active,
        batteries: const [
          Battery(id: 'BAT50', isMain: true),
          Battery(id: 'BAT41'),
          Battery(id: 'BAT18', isMain: true),
          Battery(id: 'BAT22'),
          Battery(id: 'BATTERY-WITH-A-VERY-LONG-ID-FOR-WRAPPING-1234567890'),
        ],
      );
      await tester.pumpWidget(
        customerDesignFixture(DashboardScreen(client: client)),
      );
      await tester.pumpAndSettle();
      expect(find.text('BAT50 · Main'), findsOneWidget);
      expect(find.text('BAT41'), findsOneWidget);
      expect(find.text('BAT18 · Main'), findsOneWidget);
      expect(find.text('BAT22'), findsOneWidget);
      expect(find.text('Batteries'), findsOneWidget);
      expect(find.textContaining('Battery No.'), findsNothing);
      expect(
        find.text('BATTERY-WITH-A-VERY-LONG-ID-FOR-WRAPPING-1234567890'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      // A narrow viewport can wrap chips; a wider standard phone fits
      // the first two side by side, without truncating either.
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('BAT50 · Main')).dy,
        tester.getTopLeft(find.text('BAT41')).dy,
      );
      expect(find.textContaining('#BAT'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final width in [390.0, 320.0]) {
    testWidgets('all remaining customer designs render at ${width.toInt()}dp', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final entry in customerDesignScreens().entries) {
        await tester.pumpWidget(customerDesignFixture(entry.value));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: entry.key);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    });
  }
  test('message view derives date groups and accurate loaded unread count', () {
    final view = MessageHistoryView.from(
      MessageHistoryState(items: sampleMessages),
      MessageSummary.from(sampleMessages, {'1', '4', '5'}),
    );
    expect(view.countLabel, '5 messages');
    expect(view.unreadLabel, '2 unread');
    expect(view.rows.map((row) => row.heading), [
      '22 December',
      '20 December',
      null,
      null,
      '19 December',
    ]);
  });
}
