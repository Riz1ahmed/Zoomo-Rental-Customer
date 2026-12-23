import 'dart:io';

import 'package:ebike_customer/domain/entities/client_model.dart';
import 'package:ebike_customer/domain/entities/battery.dart';
import 'package:ebike_customer/domain/entities/payment_record.dart';
import 'package:ebike_customer/domain/entities/rental_message.dart';
import 'package:ebike_customer/presentation/common/theme.dart';
import 'package:ebike_customer/presentation/dashboard/dashboard_state.dart';
import 'package:ebike_customer/presentation/payments/payment_display.dart';
import 'package:ebike_customer/presentation/onboarding/info_form_notifier.dart';
import 'package:ebike_customer/presentation/onboarding/info_form_view.dart';
import 'package:ebike_customer/presentation/messages/message_display.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'dashboard derives account display and filters unavailable rental rows',
    () {
      final active = DashboardState.fromClient(
        ClientModel(
          id: '1',
          username: 'u',
          fullName: 'Alex',
          status: ClientStatus.active,
          bikeNumber: 'bike',
          rentalAmount: '100',
          nextPaymentDate: DateTime(2026, 12, 20),
        ),
        DateTime(2026, 12, 22),
      );
      expect(active.greeting, 'Hi, Alex');
      expect(active.usernameSuffix, '@u');
      expect(active.payment.title, 'Payment due');
      expect(active.payment.color, AppColors.danger);
      expect(active.bikeNumber, 'bike');
      expect(active.monthlyRent, isNull);
      expect(active.batteryLabel, isNull);
      final inactive = DashboardState.fromClient(
        ClientModel(id: '2', username: 'u', status: ClientStatus.inactive),
        DateTime(2026),
      );
      expect(inactive.showRentalDetails, false);
      expect(inactive.statusIcon, isNull);
      expect(ClientModel(id: '3', username: 'u').requiresOnboarding, true);
    },
  );
  test('dashboard battery rows are list-driven beyond legacy two slots', () {
    final client = ClientModel(
      id: '1',
      username: 'u',
      batteries: const [
        Battery(id: 'B-1', isMain: true),
        Battery(id: 'B-2'),
        Battery(id: 'B-3', isMain: true),
      ],
    );
    final view = DashboardState.fromClient(client, DateTime(2026));
    expect(view.batteryLabel, 'Batteries');
    expect(view.batteryItems.map((row) => row.label), [
      'B-1 · Main',
      'B-2',
      'B-3 · Main',
    ]);
    expect(view.batteryItems.map((row) => row.isMain), [true, false, true]);
    final legacy = DashboardState.fromClient(
      ClientModel(
        id: '2',
        username: 'u',
        batteries: const [Battery(id: 'B-2')],
      ),
      DateTime(2026),
    );
    expect(legacy.batteryLabel, 'Battery');
    expect(legacy.batteryItems.single.label, 'B-2');
  });
  test('payment view applies year filter and hides confidential amount', () {
    final records = [
      const PaymentRecord(id: '1', billingMonth: '2027-01', amount: '120'),
      PaymentRecord(
        id: '2',
        billingMonth: '2026-12',
        amount: '100',
        dueDate: DateTime(2026, 12, 20),
      ),
    ];
    final view = PaymentHistoryView.fromRecords(records, '2026', false);
    expect(view.years, ['2027', '2026']);
    expect(view.rows.single.amount, isNull);
    expect(view.rows.single.subtitle, 'Confirmed: Confirmation pending');
    expect(
      PaymentHistoryView.fromRecords(records, '2025', true).rows.length,
      2,
    );
  });
  test('onboarding derives submit/update and document display', () {
    final client = ClientModel(
      id: '1',
      username: 'u',
      status: ClientStatus.pendingConfirmation,
      passportUrl: 'old',
      domicileUrl: 'old',
    );
    final view = InfoFormView.from(
      client,
      InfoFormState(selected: {'recepisse': File('/tmp/new.jpg')}),
    );
    expect(view.submitLabel, 'Update');
    expect(view.heading, 'Waiting for approval');
    expect(
      view.description,
      'You can update your information and documents until they are approved.',
    );
    expect(view.allDocumentsPresent, true);
    expect(view.documents[1].subtitle, 'new.jpg');
    expect(view.documents[1].canPreview, true);
    expect(
      InfoFormView.from(
        ClientModel(id: '2', username: 'u'),
        const InfoFormState(),
      ).submitLabel,
      'Submit',
    );
  });
  test('message display preserves read and timestamp semantics', () {
    final message = RentalMessage(
      id: '1',
      createdAt: DateTime(2026, 12, 22, 15, 10),
      message: 'Hello',
    );
    final view = MessageDisplay(message, false);
    expect(view.date, '22/12/26');
    expect(view.time, '15:10');
    expect(view.semantics, 'Unread message');
    expect(MessageDisplay(message, true).cardColor, isNull);
  });
}
