import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'message_history_notifier.dart';
import 'package:flutter/material.dart';
import 'package:ebike_customer/presentation/messages/notification_tile.dart';

class NotificationHistoryScreen extends ConsumerWidget {
  final String clientId;
  const NotificationHistoryScreen({super.key, required this.clientId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(messageHistoryProvider(clientId));
    final notifier = ref.read(messageHistoryProvider(clientId).notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Message History'), actions: [
        IconButton(
            tooltip: 'Refresh',
            onPressed:
                history.loading ? null : () => notifier.load(refresh: true),
            icon: const Icon(Icons.refresh)),
      ]),
      body: RefreshIndicator(
          onRefresh: () => notifier.load(refresh: true),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: history.items.length + 1,
            itemBuilder: (context, index) {
              if (index < history.items.length) {
                return NotificationTile(
                    clientId: clientId, notification: history.items[index]);
              }
              if (history.loading) {
                return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()));
              }
              if (history.error != null) {
                return Column(children: [
                  Text(history.error!),
                  TextButton(
                      onPressed: notifier.retry, child: const Text('Retry'))
                ]);
              }
              if (history.items.isEmpty) {
                return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No messages yet')));
              }
              if (history.hasMore) {
                return TextButton(
                    onPressed: notifier.load, child: const Text('Load more'));
              }
              return const SizedBox(height: 16);
            },
          )),
    );
  }
}
