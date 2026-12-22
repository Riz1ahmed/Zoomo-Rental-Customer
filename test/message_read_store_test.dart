import 'package:ebike_customer/presentation/messages/message_read_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
      'Loading does not mark read; opening persists across restart per account',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final store = container.read(messageReadStoreProvider.notifier);
    await store.load('alice');
    expect(store.isRead('alice', 'message-1'), false);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    await store.markRead('alice', 'message-1');
    final restartContainer = ProviderContainer();
    addTearDown(restartContainer.dispose);
    final restarted = restartContainer.read(messageReadStoreProvider.notifier);
    await restarted.load('alice');
    await restarted.load('bob');
    expect(restarted.isRead('alice', 'message-1'), true);
    expect(restarted.isRead('bob', 'message-1'), false);
    expect(restarted.isRead('alice', 'message-2'), false);
  });

  test(
      'Concurrent opens retain all IDs and repeated opens do not duplicate them',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final store = container.read(messageReadStoreProvider.notifier);
    await Future.wait([
      store.markRead('alice', 'a'),
      store.markRead('alice', 'b'),
      store.markRead('alice', 'a')
    ]);
    final restartContainer = ProviderContainer();
    addTearDown(restartContainer.dispose);
    final restarted = restartContainer.read(messageReadStoreProvider.notifier);
    await restarted.load('alice');
    expect(restarted.isRead('alice', 'a'), true);
    expect(restarted.isRead('alice', 'b'), true);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(prefs.getKeys().single)!.length, 2);
  });
}
