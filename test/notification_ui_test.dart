import 'package:shared_preferences/shared_preferences.dart';
import 'package:ebike_customer/services/message_read_store.dart';
// ignore_for_file: subtype_of_sealed_class
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_customer/services/firestore_service.dart';
import 'package:ebike_customer/widgets/notification_tile.dart';
import 'package:ebike_customer/widgets/recent_notifications.dart';
import 'package:ebike_customer/screens/notification_history_screen.dart';
import 'package:ebike_customer/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> item(int id) => {
      'id': '$id',
      'title': 'Message $id',
      'message': 'Details $id',
      'createdAt': Timestamp.fromDate(DateTime(2026, 12, 21, 17, 5))
    };

class _Cursor implements DocumentSnapshot<Map<String, dynamic>> {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Service implements FirestoreService {
  final cursor = _Cursor();
  final calls = <DocumentSnapshot<Map<String, dynamic>>?>[];
  int subscriptions = 0;
  bool fail = false;
  @override
  Stream<List<Map<String, dynamic>>> watchNotifications(String clientId) {
    subscriptions++;
    return Stream.value(List.generate(8, item));
  }

  @override
  Future<NotificationPage> loadNotifications(
    String clientId, {
    DocumentSnapshot<Map<String, dynamic>>? after,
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

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('Compact customer card opens full long message without recipient',
      (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final reads = MessageReadStore();
    final message = List.filled(80, 'A long notification message.').join(' ');
    await tester.pumpWidget(MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
            body: NotificationTile(
                clientId: 'tile-client',
                readStore: reads,
                notification: {...item(0), 'message': message}))));
    await tester.pumpAndSettle();
    expect(reads.isRead('tile-client', '0'), false);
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
    expect(reads.isRead('tile-client', '0'), true);
    expect(find.byTooltip('Read'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Home shows at most seven, retains listener and opens paginated history',
      (tester) async {
    final service = _Service();
    Widget home() => MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child: RecentNotifications(
                    clientId: 'alice', firestore: service))));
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
    expect(MessageReadStore.instance.isRead('alice', '0'), true);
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
    await tester.pumpWidget(MaterialApp(
        home:
            NotificationHistoryScreen(clientId: 'alice', firestore: service)));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Message 0'), findsOneWidget);
  });
}
