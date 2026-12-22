import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/rental_message.dart';
import '../common/theme.dart';

class MessageDisplay {
  final RentalMessage message;
  final bool read;
  MessageDisplay(this.message, this.read);
  String get date => message.createdAt == null
      ? 'No date'
      : DateFormat('dd/MM/yy').format(message.createdAt!);
  String? get time => message.createdAt == null
      ? null
      : DateFormat('HH:mm').format(message.createdAt!);
  String get sentAt => message.createdAt == null
      ? 'Time unavailable'
      : DateFormat('dd MMM yyyy, HH:mm').format(message.createdAt!);
  String get semantics => read ? 'Read message' : 'Unread message';
  Color? get cardColor =>
      read ? null : AppColors.primary.withValues(alpha: 0.1);
  String get tooltip => read ? 'Read' : 'Unread';
  IconData get icon => read ? Icons.done_all : Icons.circle;
  double get iconSize => read ? 14 : 7;
  Color get iconColor => read ? AppColors.textSecondary : AppColors.primary;
  FontWeight get titleWeight => read ? FontWeight.normal : FontWeight.bold;
  bool get hasBody => message.message.isNotEmpty;
}
