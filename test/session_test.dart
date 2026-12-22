import 'package:ebike_customer/core/di/dependencies.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_customer/domain/repositories/session_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SessionRepository session;
  setUp(() async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    session = container.read(sessionRepositoryProvider);
    SharedPreferences.setMockInitialValues({});
    await session.init();
  });

  test('Logout keeps only remembered username and restart stays logged out',
      () async {
    await session.login("random-document-id", username: "alice");
    await session.logout();
    await session.init();
    expect(session.isLoggedIn, false);
    expect(session.lastUsername, 'alice');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'last_login_username'});
    await session.login("another-id", username: "bob");
    await session.logout();
    expect(session.lastUsername, 'bob');
  });
  test(
      'Existing customer session remembers actual username, not random document ID',
      () async {
    SharedPreferences.setMockInitialValues(
        {'session_client_id': 'random-old-id'});
    await session.init();
    await session.logout(username: 'legacy-customer');
    await session.init();
    expect(session.lastUsername, 'legacy-customer');
    expect(session.isLoggedIn, false);
  });
}
