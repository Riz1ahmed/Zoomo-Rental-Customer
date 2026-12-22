import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/rental_message.dart';
import 'message_history_notifier.dart';
import 'message_summary.dart';

class HistoryMessageRow {
  final RentalMessage message;
  final String? heading;
  const HistoryMessageRow(this.message, this.heading);
}

class MessageHistoryView {
  final List<HistoryMessageRow> rows;
  final String countLabel;
  final String? unreadLabel;
  final MessageHistoryState history;
  MessageHistoryView._(
      this.rows, this.countLabel, this.unreadLabel, this.history);
  factory MessageHistoryView.from(
      MessageHistoryState history, MessageSummary? summary) {
    final rows = <HistoryMessageRow>[];
    String? previousDay;
    for (final item in history.items) {
      final date = item.createdAt;
      final day =
          date == null ? 'No date' : DateFormat('yyyy-MM-dd').format(date);
      final heading = day != previousDay
          ? (date == null ? 'No date' : DateFormat('d MMMM').format(date))
          : null;
      rows.add(HistoryMessageRow(item, heading));
      previousDay = day;
    }
    final count = history.items.length;
    return MessageHistoryView._(
        List.unmodifiable(rows),
        summary?.countLabel ??
            '$count ${count == 1 ? 'message' : 'messages'} loaded',
        summary?.unreadLabel,
        history);
  }
}

final messageHistoryViewProvider =
    Provider.autoDispose.family<MessageHistoryView, String>((ref, clientId) {
  final state = ref.watch(messageHistoryProvider(clientId));
  final summary = ref.watch(messageSummaryProvider(clientId));
  return MessageHistoryView.from(state, summary);
});
