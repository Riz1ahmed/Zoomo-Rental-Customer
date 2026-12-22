import 'dart:async';
import 'package:ebike_customer/core/di/dependencies.dart';
import 'package:ebike_customer/domain/entities/rental_message.dart';
import 'package:ebike_customer/domain/repositories/customer_repository.dart';
import 'package:ebike_customer/presentation/common/widgets/rental_count_badge.dart';
import 'package:ebike_customer/presentation/messages/message_read_store.dart';
import 'package:ebike_customer/presentation/messages/message_summary.dart';
import 'package:ebike_customer/presentation/messages/notification_history_screen.dart';
import 'package:ebike_customer/presentation/messages/recent_notifications.dart';
import 'package:ebike_customer/presentation/common/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MessageSource implements CustomerRepository {
  final stream = StreamController<List<RentalMessage>>.broadcast();
  final items =
      List.generate(12, (i) => RentalMessage(id: '$i', title: 'Message $i'));
  int subscriptions = 0;
  @override
  Stream<List<RentalMessage>> watchNotifications(String clientId) async* {
    subscriptions++;
    yield items;
    yield* stream.stream;
  }

  @override
  Future<NotificationPage> loadNotifications(String clientId,
          {MessageCursor? after}) async =>
      NotificationPage(items: items.take(3).toList(), hasMore: true);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
      'count includes older unread messages, ignores obsolete read IDs and hides zero',
      () {
    final messages = List.generate(12, (i) => RentalMessage(id: '$i'));
    final summary = MessageSummary.from(messages, {'0', '1', 'obsolete'});
    expect(summary.total, 12);
    expect(summary.unread, 10);
    expect(summary.badgeLabel, '10');
    expect(
        MessageSummary.from(messages, messages.map((m) => m.id).toSet())
            .badgeLabel,
        isNull);
  });

  testWidgets(
      'Home and history share live unread count; read and arrival update badge',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final source = _MessageSource();

    await tester.pumpWidget(ProviderScope(
        overrides: [customerRepositoryProvider.overrideWithValue(source)],
        child: MaterialApp(
            theme: buildAppTheme(),
            home: const Scaffold(
                body: SingleChildScrollView(
                    child: RecentNotifications(clientId: 'c'))))));
    await tester.pumpAndSettle();
    final badge = find.byType(RentalCountBadge);
    expect(tester.widget<RentalCountBadge>(badge).label, '12');
    final container = ProviderScope.containerOf(tester.element(badge));
    final receipts = container.read(messageReadStoreProvider.notifier);
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationHistoryScreen), findsOneWidget);
    expect(find.text('12 unread'), findsOneWidget);
    expect(find.text('12 messages'), findsOneWidget);
    expect(source.subscriptions, 1);
    await tester.tap(find.text('Message 0'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('11 unread'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.widget<RentalCountBadge>(badge).label, '11');
    for (final item in source.items) {
      await receipts.markRead('c', item.id);
    }
    await tester.pumpAndSettle();
    expect(badge, findsNothing);
    source.stream.add([
      const RentalMessage(id: 'new', title: 'New message'),
      ...source.items
    ]);
    await tester.pumpAndSettle();
    expect(tester.widget<RentalCountBadge>(badge).label, '1');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    unawaited(source.stream.close());
  });
}
