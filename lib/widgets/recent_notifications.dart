import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../screens/notification_history_screen.dart';
import 'notification_tile.dart';

class RecentNotifications extends StatefulWidget {
  final String clientId;
  final FirestoreService firestore;
  const RecentNotifications(
      {super.key, required this.clientId, required this.firestore});
  @override
  State<RecentNotifications> createState() => _RecentNotificationsState();
}

class _RecentNotificationsState extends State<RecentNotifications> {
  late Stream<List<Map<String, dynamic>>> _stream;
  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _subscribe() {
    _stream = widget.firestore.watchNotifications(widget.clientId);
  }

  @override
  void didUpdateWidget(covariant RecentNotifications oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clientId != widget.clientId ||
        oldWidget.firestore != widget.firestore) {
      _subscribe();
    }
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text('Recent Messages',
                  style: Theme.of(context).textTheme.titleMedium)),
          TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => NotificationHistoryScreen(
                      clientId: widget.clientId, firestore: widget.firestore))),
              child: const Text('View all')),
        ]),
        StreamBuilder<List<Map<String, dynamic>>>(
            stream: _stream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return TextButton(
                    onPressed: () => setState(_subscribe),
                    child: const Text('Unable to load messages. Retry'));
              }
              if (!snapshot.hasData) {
                return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()));
              }
              final items = snapshot.data!.take(7).toList();
              if (items.isEmpty) {
                return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('No messages yet'));
              }
              return Column(
                  children: items
                      .map((item) => NotificationTile(
                          clientId: widget.clientId, notification: item))
                      .toList());
            }),
      ]);
}
