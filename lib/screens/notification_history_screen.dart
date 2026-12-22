import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../widgets/notification_tile.dart';

class NotificationHistoryScreen extends StatefulWidget {
  final String clientId;
  final FirestoreService firestore;
  const NotificationHistoryScreen(
      {super.key, required this.clientId, required this.firestore});
  @override
  State<NotificationHistoryScreen> createState() =>
      _NotificationHistoryScreenState();
}

class _NotificationHistoryScreenState extends State<NotificationHistoryScreen> {
  final _items = <Map<String, dynamic>>[];
  DocumentSnapshot<Map<String, dynamic>>? _cursor;
  bool _loading = false;
  bool _hasMore = true;
  String? _error;
  bool _retryRefresh = false;

  @override
  void initState() {
    super.initState();
    _load(refresh: true);
  }

  Future<void> _load({bool refresh = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _retryRefresh = refresh;
    });
    try {
      final page = await widget.firestore
          .loadNotifications(widget.clientId, after: refresh ? null : _cursor);
      if (!mounted) return;
      setState(() {
        if (refresh) _items.clear();
        final ids = _items.map((item) => item['id']).toSet();
        _items.addAll(page.items.where((item) => ids.add(item['id'])));
        _cursor = page.cursor;
        _hasMore = page.hasMore;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to load messages. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Message History'), actions: [
          IconButton(
              tooltip: 'Refresh',
              onPressed: _loading ? null : () => _load(refresh: true),
              icon: const Icon(Icons.refresh)),
        ]),
        body: RefreshIndicator(
            onRefresh: () => _load(refresh: true),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _items.length + 1,
              itemBuilder: (context, index) {
                if (index < _items.length) {
                  return NotificationTile(
                      clientId: widget.clientId, notification: _items[index]);
                }
                if (_loading) {
                  return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()));
                }
                if (_error != null) {
                  return Column(children: [
                    Text(_error!),
                    TextButton(
                        onPressed: () => _load(refresh: _retryRefresh),
                        child: const Text('Retry'))
                  ]);
                }
                if (_items.isEmpty) {
                  return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('No messages yet')));
                }
                if (_hasMore) {
                  return TextButton(
                      onPressed: _load, child: const Text('Load more'));
                }
                return const SizedBox(height: 16);
              },
            )),
      );
}
