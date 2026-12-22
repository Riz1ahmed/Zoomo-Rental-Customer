import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ebike_customer/presentation/auth/session_actions.dart';
import 'package:flutter/material.dart';
import 'package:ebike_customer/presentation/common/theme.dart';

import '../common/widgets/rental_primary_button.dart';

import '../auth/confirm_logout.dart';

class PendingScreen extends ConsumerWidget {
  const PendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.hourglass_top,
                    size: 56,
                    color: AppColors.warning,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Your information has been submitted',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your dashboard will be activated once the admin verifies and confirms your information.',
                    style: TextStyle(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  RentalPrimaryButton(
                    label: 'Logout',
                    onPressed: () => confirmLogout(
                      context,
                      logout: () => ref.read(sessionActionsProvider).logout(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
