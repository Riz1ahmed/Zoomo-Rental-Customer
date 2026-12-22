import 'package:ebike_customer/data/models/message_data_model.dart';
import 'package:ebike_customer/domain/entities/rental_message.dart';
import 'package:ebike_customer/presentation/messages/message_display.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stored notification type controls customer icon, not title', () {
    final examples = {
      'bikeAssignment': (RentalMessageType.bikeAssignment, Icons.pedal_bike),
      'battery': (RentalMessageType.battery, Icons.battery_0_bar_outlined),
      'payment': (
        RentalMessageType.payment,
        Icons.account_balance_wallet_outlined,
      ),
      'account': (RentalMessageType.account, Icons.person_outline),
      'statusChange': (RentalMessageType.account, Icons.person_outline),
      'manual': (RentalMessageType.manual, Icons.chat_outlined),
    };
    for (final entry in examples.entries) {
      final model = MessageDataModel.fromJson({
        'type': entry.key,
        'title': 'Payment bike account text',
      }).copyWith(id: 'doc').toEntity();
      expect(model.type, entry.value.$1);
      expect(MessageDisplay(model, true).messageIcon, entry.value.$2);
      expect(MessageDisplay(model, false).messageIcon, entry.value.$2);
    }
  });
  test(
    'legacy records retain icon fallback and known account status titles',
    () {
      IconData icon(String title) => MessageDisplay(
        MessageDataModel.fromJson({'title': title})
            .copyWith(id: 'doc')
            .toEntity(),
        false,
      ).messageIcon;
      expect(icon('Account Approved'), Icons.person_outline);
      expect(icon('Account Blocked'), Icons.person_outline);
      expect(icon('Account Unblocked'), Icons.person_outline);
      expect(icon('Account Inactive'), Icons.person_outline);
      expect(icon('Account Reactivated'), Icons.person_outline);
      expect(icon('Bike assigned'), Icons.pedal_bike);
      expect(icon('Payment confirmed'), Icons.account_balance_wallet_outlined);
      expect(icon('Hello'), Icons.chat_outlined);
    },
  );
}
