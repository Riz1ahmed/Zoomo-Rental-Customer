import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/rental_message.dart';
import '../common/rental_design.dart';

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
  Color? get cardColor => read ? null : RentalDesign.unreadTint;
  String get tooltip => read ? 'Read' : 'Unread';
  IconData get icon => read ? Icons.done_all : Icons.circle;
  double get iconSize => read ? 14 : 7;
  Color get iconColor => read ? RentalDesign.muted : RentalDesign.green;
  FontWeight get titleWeight => read ? FontWeight.normal : FontWeight.bold;
  Color get background => cardColor ?? RentalDesign.surface;
  Color get borderColor =>
      read ? RentalDesign.border : RentalDesign.unreadBorder;
  Color get iconBackground =>
      read ? RentalDesign.background : RentalDesign.lime;
  Color get messageIconColor => read ? RentalDesign.muted : RentalDesign.ink;
  IconData get messageIcon => switch (message.type) {
    RentalMessageType.bikeAssignment => Icons.pedal_bike,
    RentalMessageType.battery => Icons.battery_0_bar_outlined,
    RentalMessageType.payment => Icons.account_balance_wallet_outlined,
    RentalMessageType.account => Icons.person_outline,
    RentalMessageType.manual => Icons.chat_outlined,
    RentalMessageType.unknown => _legacyIcon,
  };

  // Pre-type historical notifications retain their previous recognizable
  // icons. Only exact known account-status titles qualify for a person icon.
  IconData get _legacyIcon {
    final title = message.title.trim().toLowerCase();
    if (const {
      'account approved',
      'account blocked',
      'account unblocked',
      'account inactive',
      'account reactivated',
    }.contains(title)) {
      return Icons.person_outline;
    }
    if (title.contains('payment')) return Icons.account_balance_wallet_outlined;
    if (title.contains('bike') || title.contains('cycle')) {
      return Icons.pedal_bike;
    }
    return Icons.chat_outlined;
  }

  bool get hasBody => message.message.isNotEmpty;
}
