import 'package:ebike_customer/presentation/auth/push_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Push taps only open a valid message belonging to the signed-in client',
      () {
    final data = {'clientId': 'alice', 'messageId': 'm1'};
    expect(PushService.belongsToSession(data, 'alice'), true);
    expect(PushService.belongsToSession(data, 'bob'), false);
    expect(PushService.belongsToSession(data, null), false);
    expect(
        PushService.belongsToSession(
            {'clientId': 'alice', 'messageId': '../other'}, 'alice'),
        false);
    expect(PushService.belongsToSession({'clientId': 'alice'}, 'alice'), false);
  });
}
