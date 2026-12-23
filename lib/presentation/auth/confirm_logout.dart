import 'package:flutter/material.dart';

import 'login_screen.dart';
import '../common/widgets/rental_dialog.dart';

/// Shared user-initiated logout confirmation. Account-removal handling must
/// not use this dialog: it immediately revokes local access.
Future<void> confirmLogout(
  BuildContext context, {
  required Future<void> Function() logout,
}) async {
  final confirmed = await showRentalConfirmation(
    context,
    title: 'Log out',
    message: 'Are you sure you want to log out?',
    confirmLabel: 'Log out',
  );
  if (!confirmed || !context.mounted) return;
  try {
    await logout();
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't log out. Please try again.")),
      );
    }
    return;
  }
  if (!context.mounted) return;
  Navigator.of(context)
      .pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
}
