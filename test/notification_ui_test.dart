import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_customer/core/di/dependencies.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ebike_customer/presentation/messages/message_read_store.dart';
import 'package:ebike_customer/domain/entities/rental_message.dart';
import 'package:ebike_customer/domain/repositories/customer_repository.dart';
import 'package:ebike_customer/presentation/messages/notification_tile.dart';
import 'package:ebike_customer/presentation/messages/recent_notifications.dart';
import 'package:ebike_customer/presentation/messages/notification_history_screen.dart';
import 'package:ebike_customer/presentation/common/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

RentalMessage item(int id) => RentalMessage(
      id: '$id',
      title: 'Message $id',
      message: 'Details $id',
      createdAt: DateTime(2026, 12, 21, 17, 5),
    );

class _Cursor implements MessageCursor {}

class _Service implements CustomerRepository {
  final cursor = _Cursor();
  final calls = <MessageCursor?>[];
  int subscriptions = 0;
  bool fail = false;
  @override
  Stream<List<RentalMessage>> watchNotifications(String clientId) {
    subscriptions++;
    return Stream.value(List.generate(8, item));
  }

  @override
  Future<NotificationPage> loadNotifications(
    String clientId, {
    MessageCursor? after,
  }) async {
    expect(clientId, 'alice');
    calls.add(after);
    if (fail) {
      fail = false;
      throw StateError('offline');
    }
    return after == null
        ? NotificationPage(
            items: [item(0), item(1)], cursor: cursor, hasMore: true)
        : NotificationPage(items: [item(2)], cursor: cursor);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget testScope(Widget child, {CustomerRepository? repository}) =>
    ProviderScope(overrides: [
      if (repository != null)
        customerRepositoryProvider.overrideWithValue(repository),
    ], child: child);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('Compact customer card opens full long message without recipient',
      (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    MessageReadStore reads() =>
        ProviderScope.containerOf(tester.element(find.byType(NotificationTile)))
            .read(messageReadStoreProvider.notifier);
    final message = List.filled(80, 'A long notification message.').join(' ');
    await tester.pumpWidget(testScope(MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
            body: NotificationTile(
                clientId: 'tile-client',
                notification: RentalMessage(
                    id: '0',
                    title: 'Message 0',
                    message: message,
                    createdAt: item(0).createdAt))))));
    await tester.pumpAndSettle();
    expect(reads().isRead('tile-client', '0'), false);
    expect(find.byTooltip('Unread'), findsOneWidget);
    final preview = tester.widget<Text>(find.text(message));
    expect(preview.maxLines, 1);
    expect(preview.overflow, TextOverflow.ellipsis);
    expect(find.text('21/12/26'), findsOneWidget);
    expect(find.text('17:05'), findsOneWidget);
    expect(find.textContaining('To:'), findsNothing);
    expect(tester.getSize(find.byType(Card)).height, lessThan(90));
    await tester.tap(find.byType(Card));
    await tester.pumpAndSettle();
    expect(find.byType(SelectableText), findsOneWidget);
    expect(tester.widget<SelectableText>(find.byType(SelectableText)).data,
        message);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(reads().isRead('tile-client', '0'), true);
    expect(find.byTooltip('Read'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Home shows at most seven, retains listener and opens paginated history',
      (tester) async {
    final service = _Service();
    Widget home() => testScope(
        const MaterialApp(
            home: Scaffold(
                body: SingleChildScrollView(
                    child: RecentNotifications(clientId: 'alice')))),
        repository: service);
    await tester.pumpWidget(home());
    await tester.pumpAndSettle();
    expect(find.byType(NotificationTile), findsNWidgets(7));
    expect(find.text('Message 7'), findsNothing);
    await tester.pumpWidget(home());
    await tester.pumpAndSettle();
    expect(service.subscriptions, 1);
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationHistoryScreen), findsOneWidget);
    await tester.tap(find.text('Message 0'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(
        ProviderScope.containerOf(
                tester.element(find.byType(NotificationHistoryScreen)))
            .read(messageReadStoreProvider.notifier)
            .isRead('alice', '0'),
        true);
    expect(find.text('Message 2'), findsNothing);
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(service.calls, [null, service.cursor]);
    expect(find.text('Message 2'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();
    expect(service.calls.last, isNull);
    expect(find.text('Message 2'), findsNothing);
  });

  testWidgets('History error offers a retry and clears loading',
      (tester) async {
    final service = _Service()..fail = true;
    await tester.pumpWidget(testScope(
        const MaterialApp(home: NotificationHistoryScreen(clientId: 'alice')),
        repository: service));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Message 0'), findsOneWidget);
  });
}
