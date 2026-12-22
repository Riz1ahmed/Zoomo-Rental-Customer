import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_customer/presentation/auth/session_actions.dart';
import 'package:ebike_customer/presentation/messages/recent_notifications.dart';
import 'dashboard_state.dart';
import 'package:flutter/material.dart';
import 'package:ebike_customer/domain/entities/client_model.dart';
import 'package:ebike_customer/presentation/common/theme.dart';
import 'package:ebike_customer/presentation/auth/login_screen.dart';
import 'package:ebike_customer/presentation/payments/payment_history_screen.dart';

class DashboardScreen extends ConsumerWidget {
  final ClientModel client;
  const DashboardScreen({super.key, required this.client});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(sessionActionsProvider).logout(username: client.username);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(dashboardViewProvider(client));
    final paymentState = view.payment;

    return Scaffold(
      appBar: AppBar(
        title: Text.rich(
          TextSpan(
            text: view.greeting,
            children: [
              if (view.usernameSuffix != null)
                TextSpan(
                  text: view.usernameSuffix,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
              onPressed: () => _logout(context, ref),
              icon: const Icon(Icons.logout))
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: view.statusColor?.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: view.statusIcon == null
                  ? Text(view.statusLabel)
                  : Row(children: [
                      Icon(view.statusIcon, color: view.statusColor),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(view.statusLabel,
                              style: TextStyle(
                                  color: view.statusColor,
                                  fontWeight: FontWeight.w600))),
                    ]),
            ),
          ),
          const SizedBox(height: 16),
          if (view.showRentalDetails)
            Card(
              color: paymentState.color.withValues(alpha: 0.18),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(paymentState.icon,
                            color: paymentState.color, size: 18),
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
                      view.paymentDate,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: paymentState.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () =>
                          Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => PaymentHistoryScreen(client: client),
                      )),
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: const Text('Payment History'),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (!view.showRentalDetails)
            TextButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => PaymentHistoryScreen(client: client))),
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Payment History')),
          if (view.showRentalDetails)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final row in view.rentalRows)
                      _row(row.label, row.value),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          RecentNotifications(key: ValueKey(client.id), clientId: client.id),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
