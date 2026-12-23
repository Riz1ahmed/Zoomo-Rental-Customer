import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/client_model.dart';
import '../../core/utils/currency_utils.dart';
import '../../domain/usecases/payment_usecases.dart';
import '../common/theme.dart';
import '../common/rental_design.dart';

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
  final List<({String label, bool isMain})> batteryItems;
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
    this.batteryItems,
  );
  factory DashboardState.fromClient(ClientModel client, DateTime now) {
    final (label, icon, color) = switch (client.status) {
      ClientStatus.inactive => (
        'Your rental account is currently inactive. Please contact the admin.',
        null,
        null,
      ),
      ClientStatus.blocked => (
        'Your cycle has been blocked. For details, please contact the admin.',
        Icons.block,
        AppColors.danger,
      ),
      _ => ('Cycle Active', null, AppColors.primary),
    };
    return DashboardState._(
      client,
      'Hi, ${client.fullName.isEmpty ? client.username : client.fullName}',
      client.fullName.isNotEmpty && client.username.isNotEmpty
          ? '@${client.username}'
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
        for (final battery in client.batteries)
          if (battery.id.isNotEmpty)
            (
              label: battery.isMain ? '${battery.id} · Main' : battery.id,
              isMain: battery.isMain,
            ),
      ]),
    );
  }
  bool get showActiveIndicator => client.status == ClientStatus.active;
  bool get showBlockedWarning => client.status == ClientStatus.blocked;
  String? get bikeNumber =>
      client.bikeNumber.isEmpty ? null : client.bikeNumber;
  String? get monthlyRent =>
      client.showRentalAmount ? euroAmountLabel(client.rentalAmount) : null;
  String? get batteryLabel => batteryItems.isEmpty
      ? null
      : batteryItems.length == 1
      ? 'Battery'
      : 'Batteries';
  String? get batteryWarning => client.hasInvalidBatteryData
      ? 'Some battery details need verification. Contact your rental admin.'
      : null;
  Color get statusBackground => switch (client.status) {
    ClientStatus.active => RentalDesign.greenTint,
    ClientStatus.blocked => RentalDesign.dangerTint,
    _ => RentalDesign.surface,
  };
  Color get paymentLabelColor => payment.color == AppColors.primary
      ? const Color(0xFFC6CAC2)
      : payment.color == AppColors.danger
      ? const Color(0xFFFFB4AB)
      : const Color(0xFFFFDA85);
  static PaymentDisplay paymentDisplay(
    DateTime? nextPaymentDate,
    DateTime now,
  ) {
    switch (PaymentUseCases.dueState(nextPaymentDate, now)) {
      case PaymentDueState.overdue:
        return const PaymentDisplay(
          title: 'Payment due',
          color: AppColors.danger,
          icon: Icons.error_outline,
        );
      case PaymentDueState.dueSoon:
        return const PaymentDisplay(
          title: 'Payment due soon',
          color: AppColors.warning,
          icon: Icons.warning_amber_rounded,
        );
      case PaymentDueState.upcoming:
        return const PaymentDisplay(
          title: 'Next Payment Date',
          color: AppColors.primary,
          icon: Icons.event,
        );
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
      (ref, client) => DashboardState.fromClient(client, DateTime.now()),
    );
