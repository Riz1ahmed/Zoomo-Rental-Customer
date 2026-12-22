import '../common/widgets/rental_dialog.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:async';

import 'package:ebike_customer/presentation/messages/message_read_store.dart';
import 'package:flutter/material.dart';

import 'message_display.dart';

import '../../domain/entities/rental_message.dart';
import '../common/rental_design.dart';
import '../common/widgets/rental_surface.dart';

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
    unawaited(
      _store.markRead(widget.clientId, _id).catchError((Object _) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Message opened, but its read status could not be saved on this device.',
              ),
            ),
          );
        }
      }),
    );
  }

  void _showDetails(BuildContext context, MessageDisplay view) {
    _markRead();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => RentalDialog(
        title: notification.title,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              view.sentAt,
              style: const TextStyle(color: RentalDesign.muted, fontSize: 12),
            ),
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
    final read = ref.watch(
      messageReadStoreProvider.select(
        (receipts) => receipts[widget.clientId]?.contains(_id) ?? false,
      ),
    );
    return _buildCard(context, MessageDisplay(notification, read));
  }

  Widget _buildCard(BuildContext context, MessageDisplay view) {
    return Semantics(
      label: view.semantics,
      child: RentalSurface(
        color: view.background,
        borderColor: view.borderColor,
        radius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        onTap: () => _showDetails(context, view),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: view.iconBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                view.messageIcon,
                size: 25,
                color: view.messageIconColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    notification.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: RentalDesign.ink,
                    ),
                  ),
                  if (view.hasBody)
                    Text(
                      notification.message,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: RentalDesign.muted,
                      ),
                    ),
                  Wrap(
                    spacing: 5,
                    children: [
                      Text(
                        view.date,
                        style: const TextStyle(
                          fontSize: 11,
                          color: RentalDesign.muted,
                        ),
                      ),
                      if (view.time != null)
                        Text(
                          view.time!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: RentalDesign.muted,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Tooltip(
              message: view.tooltip,
              child: Icon(
                view.icon,
                size: view.iconSize,
                color: view.iconColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
