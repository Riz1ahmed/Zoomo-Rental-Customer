import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../common/rental_design.dart';
import '../common/widgets/rental_header.dart';
import '../common/widgets/rental_surface.dart';
import '../common/widgets/rental_status_chip.dart';
import 'message_history_notifier.dart';
import 'message_history_view.dart';
import 'notification_tile.dart';

class NotificationHistoryScreen extends ConsumerWidget {
  final String clientId;
  const NotificationHistoryScreen({super.key, required this.clientId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(messageHistoryViewProvider(clientId));
    final history = view.history;
    final notifier = ref.read(messageHistoryProvider(clientId).notifier);
    return Scaffold(
      appBar: RentalHeader(
          title: 'Message History',
          subtitle: 'Updates from your rental admin',
          showBack: true,
          action: RentalIconAction(
              icon: Icons.refresh,
              tooltip: 'Refresh',
              onPressed:
                  history.loading ? null : () => notifier.load(refresh: true))),
      body: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () => notifier.load(refresh: true),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              itemCount: view.rows.length + 2,
              itemBuilder: (_, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: RentalSurface(
                        child: Row(children: [
                      Expanded(
                          child: Text(view.countLabel,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700))),
                      if (view.unreadLabel != null)
                        RentalStatusChip(label: view.unreadLabel!),
                    ])),
                  );
                }
                if (index <= view.rows.length) {
                  final row = view.rows[index - 1];
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (row.heading != null)
                          Padding(
                              padding: const EdgeInsets.only(top: 5, bottom: 5),
                              child: Text(row.heading!,
                                  style: const TextStyle(
                                      color: RentalDesign.muted,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600))),
                        Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: NotificationTile(
                                clientId: clientId, notification: row.message)),
                      ]);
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
            ),
          )),
    );
  }
}
