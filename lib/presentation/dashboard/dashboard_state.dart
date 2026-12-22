import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/client_model.dart';
import '../../domain/usecases/payment_usecases.dart';
import '../common/theme.dart';

class DashboardState {
  final ClientModel client;
  final String greeting;
  final String? usernameSuffix;
  final String statusLabel;
  final IconData? statusIcon;
  final Color? statusColor;
  final bool showRentalDetails;
  final PaymentDisplay payment;
  final String paymentDate;
  final List<({String label, String value})> rentalRows;
  DashboardState._(
      this.client,
      this.greeting,
      this.usernameSuffix,
      this.statusLabel,
      this.statusIcon,
      this.statusColor,
      this.showRentalDetails,
      this.payment,
      this.paymentDate,
      this.rentalRows);
  factory DashboardState.fromClient(ClientModel client, DateTime now) {
    final (label, icon, color) = switch (client.status) {
      ClientStatus.inactive => (
          'Your rental account is currently inactive. Please contact the admin.',
          null,
          null
        ),
      ClientStatus.blocked => (
          'Your cycle has been blocked. For details, please contact the admin.',
          Icons.block,
          AppColors.danger
        ),
      _ => ('Cycle Active', Icons.check_circle, AppColors.primary),
    };
    return DashboardState._(
        client,
        'Hi, ${client.fullName.isEmpty ? client.username : client.fullName}',
        client.fullName.isNotEmpty && client.username.isNotEmpty
            ? ' (${client.username})'
            : null,
        label,
        icon,
        color,
        client.rentalDetailsVisible,
        paymentDisplay(client.nextPaymentDate, now),
        client.nextPaymentDate == null
            ? 'Will be notified later'
            : DateFormat('dd MMM yyyy').format(client.nextPaymentDate!),
        List.unmodifiable([
          (label: 'Bike Number', value: client.bikeNumber),
          (label: 'Battery No. 1', value: client.battery1),
          (label: 'Battery No. 2', value: client.battery2),
          if (client.showRentalAmount)
            (label: 'Rental Amount', value: client.rentalAmount),
        ].where((row) => row.value.isNotEmpty)));
  }
  static PaymentDisplay paymentDisplay(
      DateTime? nextPaymentDate, DateTime now) {
    switch (PaymentUseCases.dueState(nextPaymentDate, now)) {
      case PaymentDueState.overdue:
        return const PaymentDisplay(
            title: 'Payment due',
            color: AppColors.danger,
            icon: Icons.error_outline);
      case PaymentDueState.dueSoon:
        return const PaymentDisplay(
            title: 'Payment due soon',
            color: AppColors.warning,
            icon: Icons.warning_amber_rounded);
      case PaymentDueState.upcoming:
        return const PaymentDisplay(
            title: 'Next Payment Date',
            color: AppColors.primary,
            icon: Icons.event);
    }
  }
}

class PaymentDisplay {
  final String title;
  final Color color;
  final IconData icon;

  const PaymentDisplay({
    required this.title,
    required this.color,
    required this.icon,
  });
}

final dashboardViewProvider = Provider.autoDispose
    .family<DashboardState, ClientModel>(
        (ref, client) => DashboardState.fromClient(client, DateTime.now()));
