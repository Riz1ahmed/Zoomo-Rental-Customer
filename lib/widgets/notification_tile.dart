import 'dart:async';
import '../services/message_read_store.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme.dart';

class NotificationTile extends StatefulWidget {
  final Map<String, dynamic> notification;
  final String clientId;
  final MessageReadStore? readStore;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.clientId,
    this.readStore,
  });

  @override
  State<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<NotificationTile> {
  Map<String, dynamic> get notification => widget.notification;
  MessageReadStore get _store => widget.readStore ?? MessageReadStore.instance;
  String get _id => notification['id'] as String? ?? '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    unawaited(_store.load(widget.clientId).catchError((Object _) {}));
  }

  @override
  void didUpdateWidget(covariant NotificationTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clientId != widget.clientId ||
        oldWidget.readStore != widget.readStore) {
      _load();
    }
  }

  void _markRead() {
    unawaited(_store.markRead(widget.clientId, _id).catchError((Object _) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Message opened, but its read status could not be saved on this device.')));
      }
    }));
  }

  void _showDetails(BuildContext context, DateTime? timestamp) {
    final sentAt = timestamp == null
        ? 'Time unavailable'
        : DateFormat('dd MMM yyyy, HH:mm').format(timestamp);

    _markRead();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text((notification['title'] as String? ?? '')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sentAt,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
            if ((notification['message'] as String? ?? '').isNotEmpty) ...[
              const SizedBox(height: 16),
              SelectableText((notification['message'] as String? ?? '')),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _store,
        builder: (context, _) => _buildCard(context),
      );

  Widget _buildCard(BuildContext context) {
    final read = _store.isRead(widget.clientId, _id);
    final value = notification['createdAt'];
    final timestamp = value is Timestamp
        ? value.toDate()
        : value is DateTime
            ? value
            : null;
    final date = timestamp == null
        ? 'No date'
        : DateFormat('dd/MM/yy').format(timestamp);
    final time =
        timestamp == null ? null : DateFormat('HH:mm').format(timestamp);

    return Semantics(
        label: read ? 'Read message' : 'Unread message',
        child: Card(
          color: read ? null : AppColors.primary.withValues(alpha: 0.1),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showDetails(context, timestamp),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(date,
                              maxLines: 1,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        ),
                        if (time != null) ...[
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(time,
                                maxLines: 1,
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary)),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Tooltip(
                      message: read ? 'Read' : 'Unread',
                      child: Icon(read ? Icons.done_all : Icons.circle,
                          size: read ? 14 : 7,
                          color: read
                              ? AppColors.textSecondary
                              : AppColors.primary)),
                  const SizedBox(width: 8),
                  Container(width: 1, height: 36, color: AppColors.border),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text((notification['title'] as String? ?? ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                    fontWeight: read
                                        ? FontWeight.normal
                                        : FontWeight.bold)),
                        if ((notification['message'] as String? ?? '')
                            .isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text((notification['message'] as String? ?? ''),
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ));
  }
}
