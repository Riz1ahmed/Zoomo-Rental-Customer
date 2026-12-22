import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:ebike_customer/presentation/messages/message_read_store.dart';
import 'package:flutter/material.dart';
import 'message_display.dart';

import '../../domain/entities/rental_message.dart';
import 'package:ebike_customer/presentation/common/theme.dart';

class NotificationTile extends ConsumerStatefulWidget {
  final RentalMessage notification;
  final String clientId;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.clientId,
  });

  @override
  ConsumerState<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends ConsumerState<NotificationTile> {
  RentalMessage get notification => widget.notification;
  MessageReadStore get _store => ref.read(messageReadStoreProvider.notifier);
  String get _id => notification.id;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final clientId = widget.clientId;
    Future.microtask(() {
      if (mounted) unawaited(_store.load(clientId).catchError((Object _) {}));
    });
  }

  @override
  void didUpdateWidget(covariant NotificationTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clientId != widget.clientId) {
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

  void _showDetails(BuildContext context, MessageDisplay view) {
    _markRead();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(notification.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(view.sentAt,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
            if (view.hasBody) ...[
              const SizedBox(height: 16),
              SelectableText(notification.message),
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
  Widget build(BuildContext context) {
    final read = ref.watch(messageReadStoreProvider.select(
        (receipts) => receipts[widget.clientId]?.contains(_id) ?? false));
    return _buildCard(context, MessageDisplay(notification, read));
  }

  Widget _buildCard(BuildContext context, MessageDisplay view) {
    return Semantics(
        label: view.semantics,
        child: Card(
          color: view.cardColor,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showDetails(context, view),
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
                          child: Text(view.date,
                              maxLines: 1,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        ),
                        if (view.time != null) ...[
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(view.time!,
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
                      message: view.tooltip,
                      child: Icon(view.icon,
                          size: view.iconSize, color: view.iconColor)),
                  const SizedBox(width: 8),
                  Container(width: 1, height: 36, color: AppColors.border),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: view.titleWeight)),
                        if (view.hasBody) ...[
                          const SizedBox(height: 2),
                          Text(notification.message,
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
