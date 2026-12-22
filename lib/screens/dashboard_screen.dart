import '../services/push_service.dart';
import '../widgets/recent_notifications.dart';
import 'package:ebike_customer/helper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/client_model.dart';
import '../services/firestore_service.dart';
import '../services/session.dart';
import '../theme.dart';
import 'login_screen.dart';
import 'payment_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  final ClientModel client;
  final FirestoreService? firestore;
  const DashboardScreen({super.key, required this.client, this.firestore});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  ClientModel get client => widget.client;
  late final _defaultService = FirestoreService();

  Future<void> _logout(BuildContext context) async {
    await PushService.instance.logout();
    await Session.instance.logout(username: client.username);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.firestore ?? _defaultService;
    final isInactive = client.status == ClientStatus.inactive;
    final isBlocked = client.status == ClientStatus.blocked;
    final paymentState = _paymentState(client.nextPaymentDate);

    return Scaffold(
      appBar: AppBar(
        title: Text.rich(
          TextSpan(
            text: 'Hi, ${client.fullName.isEmpty ? client.username : client.fullName}',
            children: [
              if (client.fullName.isNotEmpty && client.username.isNotEmpty)
                TextSpan(
                  text: ' (${client.username})',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [IconButton(onPressed: () => _logout(context), icon: const Icon(Icons.logout))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (isInactive)
            const Card(child: Padding(padding: EdgeInsets.all(16), child: Text(
              'Your rental account is currently inactive. Please contact the admin.')))
          else if (isBlocked)
            Card(
              color: AppColors.danger.withValues(alpha: 0.12),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.block, color: AppColors.danger),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your cycle has been blocked. For details, please contact the admin.',
                        style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              color: AppColors.primary.withValues(alpha: 0.12),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: AppColors.primary),
                    SizedBox(width: 12),
                    Text('Cycle Active', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (!isInactive) Card(
            color: paymentState.color.withValues(alpha: 0.18),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(paymentState.icon, color: paymentState.color, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        paymentState.title,
                        style: TextStyle(
                          color: paymentState.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    client.nextPaymentDate != null
                        ? DateFormat('dd MMM yyyy').format(client.nextPaymentDate!)
                        : 'Will be notified later',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: paymentState.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => PaymentHistoryScreen(client: client, firestore: service),
                    )),
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: const Text('Payment History'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (isInactive) TextButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PaymentHistoryScreen(client: client, firestore: service))),
            icon: const Icon(Icons.receipt_long_outlined), label: const Text('Payment History')),
          if (!isInactive) Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('Bike Number', client.bikeNumber),
                  _row('Battery No. 1', client.battery1),
                  _row('Battery No. 2', client.battery2),
                  if (client.showRentalAmount)
                    _row('Rental Amount', client.rentalAmount),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          RecentNotifications(key: ValueKey(client.id), clientId: client.id, firestore: service),
        ],
      ),
    );
  }

  _PaymentState _paymentState(DateTime? nextPaymentDate) {
    if (nextPaymentDate == null) {
      return const _PaymentState(
        title: 'Next Payment Date',
        color: AppColors.primary,
        icon: Icons.event,
      );
    }

    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final paymentDate = DateTime.utc(nextPaymentDate.year, nextPaymentDate.month, nextPaymentDate.day);
    final daysUntilPayment = paymentDate.difference(today).inDays;

    dPrint('Next payment date: $paymentDate, Today: $today, Days until payment: $daysUntilPayment');

    if (daysUntilPayment < 0) {
      return const _PaymentState(
        title: 'Payment due',
        color: AppColors.danger,
        icon: Icons.error_outline,
      );
    }

    if (daysUntilPayment <= 3) {
      return const _PaymentState(
        title: 'Payment due soon',
        color: AppColors.warning,
        icon: Icons.warning_amber_rounded,
      );
    }

    return const _PaymentState(
      title: 'Next Payment Date',
      color: AppColors.primary,
      icon: Icons.event,
    );
  }

  Widget _row(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _PaymentState {
  final String title;
  final Color color;
  final IconData icon;

  const _PaymentState({
    required this.title,
    required this.color,
    required this.icon,
  });
}
