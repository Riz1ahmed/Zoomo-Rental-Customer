import 'package:ebike_customer/services/session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Session.instance.init();
  });

  test('Logout keeps only remembered username and restart stays logged out',
      () async {
    await Session.instance.login("random-document-id", username: "alice");
    await Session.instance.logout();
    await Session.instance.init();
    expect(Session.instance.isLoggedIn, false);
    expect(Session.instance.lastUsername, 'alice');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'last_login_username'});
    await Session.instance.login("another-id", username: "bob");
    await Session.instance.logout();
    expect(Session.instance.lastUsername, 'bob');
  });
  test(
      'Existing customer session remembers actual username, not random document ID',
      () async {
    SharedPreferences.setMockInitialValues(
        {'session_client_id': 'random-old-id'});
    await Session.instance.init();
    await Session.instance.logout(username: 'legacy-customer');
    await Session.instance.init();
    expect(Session.instance.lastUsername, 'legacy-customer');
    expect(Session.instance.isLoggedIn, false);
  });
}
