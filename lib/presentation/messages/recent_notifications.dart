import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'message_providers.dart';
import 'message_summary.dart';
import '../common/widgets/rental_count_badge.dart';
import 'package:flutter/material.dart';
import 'package:ebike_customer/presentation/messages/notification_history_screen.dart';
import 'package:ebike_customer/presentation/messages/notification_tile.dart';

class RecentNotifications extends ConsumerWidget {
  final String clientId;
  const RecentNotifications({super.key, required this.clientId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(messageSummaryProvider(clientId));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
            child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
              const Text('Recent Messages',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              if (summary?.badgeLabel != null)
                RentalCountBadge(
                    label: summary!.badgeLabel!,
                    semantics: summary.badgeSemantics),
            ])),
        TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => NotificationHistoryScreen(clientId: clientId))),
            child: const Text('View all',
                style: TextStyle(fontWeight: FontWeight.w700))),
      ]),
      ref.watch(recentMessagesProvider(clientId)).when(
          skipLoadingOnRefresh: false,
          error: (_, __) => TextButton(
              onPressed: () => ref.invalidate(allMessagesProvider(clientId)),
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
            return Column(children: [
              for (final item in items)
                Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: NotificationTile(
                        clientId: clientId, notification: item)),
            ]);
          }),
    ]);
  }
}
