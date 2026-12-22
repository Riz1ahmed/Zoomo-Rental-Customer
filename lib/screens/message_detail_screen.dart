import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/message_read_store.dart';
import '../services/session.dart';

class MessageDetailScreen extends StatefulWidget {
  final String clientId;
  final String messageId;
  const MessageDetailScreen(
      {super.key, required this.clientId, required this.messageId});
  @override
  State<MessageDetailScreen> createState() => _MessageDetailScreenState();
}

class _MessageDetailScreenState extends State<MessageDetailScreen> {
  late Future<Map<String, dynamic>?> _message = _load();
  Future<Map<String, dynamic>?> _load() async {
    if (Session.instance.clientId != widget.clientId) return null;
    final message =
        await FirestoreService().getMessage(widget.clientId, widget.messageId);
    if (message != null &&
        mounted &&
        Session.instance.clientId == widget.clientId) {
      try {
        await MessageReadStore.instance
            .markRead(widget.clientId, message['id'] as String);
      } catch (_) {}
    }
    return message;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Message')),
      body: FutureBuilder<Map<String, dynamic>?>(
          future: _message,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                  child: TextButton(
                      onPressed: () => setState(() => _message = _load()),
                      child: const Text('Unable to load message. Retry')));
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final message = snapshot.data;
            if (message == null) {
              return const Center(
                  child: Text('This message is unavailable for this account.'));
            }
            return ListView(padding: const EdgeInsets.all(20), children: [
              Text(message['title'] as String? ?? '',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              SelectableText(message['message'] as String? ?? ''),
            ]);
          }));
}
