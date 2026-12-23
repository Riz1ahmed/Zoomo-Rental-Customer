import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/client_model.dart';
import '../auth/session_actions.dart';
import '../auth/confirm_logout.dart';
import '../common/rental_design.dart';
import '../common/widgets/rental_header.dart';
import '../common/widgets/rental_brand_mark.dart';
import '../common/widgets/rental_primary_button.dart';
import '../common/widgets/rental_surface.dart';
import '../common/widgets/rental_status_chip.dart';
import '../messages/recent_notifications.dart';
import '../payments/payment_history_screen.dart';
import 'dashboard_state.dart';
import 'active_status_indicator.dart';
import 'blocked_warning_banner.dart';

class DashboardScreen extends ConsumerWidget {
  final ClientModel client;
  const DashboardScreen({super.key, required this.client});

  Future<void> _logout(BuildContext context, WidgetRef ref) => confirmLogout(
    context,
    logout: () =>
        ref.read(sessionActionsProvider).logout(username: client.username),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(dashboardViewProvider(client));
    void history() => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PaymentHistoryScreen(client: client)),
    );
    return Scaffold(
      appBar: RentalHeader(
        title: view.greeting,
        subtitle: view.usernameSuffix,
        italicSubtitle: true,
        leading: const RentalBrandMark(size: 48),
        action: RentalIconAction(
          icon: Icons.logout,
          tooltip: 'Logout',
          onPressed: () => _logout(context, ref),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          children: [
            if (view.showRentalDetails) ...[
              RentalSurface(
                color: RentalDesign.ink,
                radius: 24,
                padding: const EdgeInsets.fromLTRB(18, 15, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      view.payment.title,
                      style: TextStyle(
                        color: view.paymentLabelColor,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      view.paymentDate,
                      style: const TextStyle(
                        fontSize: 32,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    RentalPrimaryButton(
                      label: 'Payment History',
                      onPressed: history,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            _AccountStatusBanner(view: view),
            const SizedBox(height: 10),
            if (view.showRentalDetails) ...[
              RentalSurface(
                radius: 22,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.pedal_bike,
                          size: 36,
                          color: RentalDesign.ink,
                        ),
                        const SizedBox(width: 10),
                        if (view.bikeNumber != null)
                          Expanded(
                            child: _RentalValue(
                              label: 'Bike Number',
                              value: view.bikeNumber!,
                            ),
                          ),
                        if (view.monthlyRent != null)
                          Expanded(
                            child: _RentalValue(
                              label: 'Rental Amount',
                              value: view.monthlyRent!,
                              end: true,
                            ),
                          ),
                      ],
                    ),
                    if (view.batteryLabel != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        view.batteryLabel!,
                        style: const TextStyle(
                          color: RentalDesign.muted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final item in view.batteryItems)
                            RentalStatusChip(
                              label: item.label,
                              color: item.isMain
                                  ? RentalDesign.green
                                  : RentalDesign.ink,
                              background: item.isMain
                                  ? RentalDesign.greenTint
                                  : RentalDesign.background,
                            ),
                        ],
                      ),
                    ],
                    if (view.batteryWarning != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        view.batteryWarning!,
                        style: const TextStyle(
                          color: RentalDesign.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ] else
              RentalPrimaryButton(label: 'Payment History', onPressed: history),
            const SizedBox(height: 14),
            RecentNotifications(key: ValueKey(client.id), clientId: client.id),
          ],
        ),
      ),
    );
  }
}

class _AccountStatusBanner extends StatelessWidget {
  final DashboardState view;
  const _AccountStatusBanner({required this.view});

  @override
  Widget build(BuildContext context) {
    final content = Row(
      children: [
        if (view.showActiveIndicator) ...[
          const ActiveStatusIndicator(),
          const SizedBox(width: 8),
        ] else if (view.statusIcon != null) ...[
          Icon(view.statusIcon, color: view.statusColor, size: 23),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            view.statusLabel,
            style: TextStyle(
              color: view.statusColor ?? RentalDesign.ink,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
    return view.showBlockedWarning
        ? BlockedWarningBanner(child: content)
        : RentalSurface(
            color: view.statusBackground,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: content,
          );
  }
}

class _RentalValue extends StatelessWidget {
  final String label, value;
  final bool end;
  const _RentalValue({
    required this.label,
    required this.value,
    this.end = false,
  });
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(color: RentalDesign.muted, fontSize: 12),
      ),
      Text(
        value,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: RentalDesign.ink,
        ),
        overflow: TextOverflow.ellipsis,
        maxLines: 2,
      ),
    ],
  );
}
