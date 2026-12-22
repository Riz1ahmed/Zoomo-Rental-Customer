import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'message_providers.dart';
import 'package:flutter/material.dart';
import 'package:ebike_customer/presentation/messages/notification_history_screen.dart';
import 'package:ebike_customer/presentation/messages/notification_tile.dart';

class RecentNotifications extends ConsumerWidget {
  final String clientId;
  const RecentNotifications({super.key, required this.clientId});
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text('Recent Messages',
                  style: Theme.of(context).textTheme.titleMedium)),
          TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) =>
                      NotificationHistoryScreen(clientId: clientId))),
              child: const Text('View all')),
        ]),
        ref.watch(recentMessagesProvider(clientId)).when(
            skipLoadingOnRefresh: false,
            error: (_, __) => TextButton(
                onPressed: () =>
                    ref.invalidate(recentMessagesProvider(clientId)),
                child: const Text('Unable to load messages. Retry')),
            loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator())),
            data: (items) {
              if (items.isEmpty) {
                return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('No messages yet'));
              }
              return Column(
                  children: items
                      .map((item) => NotificationTile(
                          clientId: clientId, notification: item))
                      .toList());
            }),
      ]);
}
