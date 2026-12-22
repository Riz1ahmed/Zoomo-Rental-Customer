import 'package:flutter/material.dart';

import '../rental_design.dart';

/// Shared compact modal shell for customer dialogs. Flutter owns safe-area
/// and keyboard inset adjustment; scrollable content handles small screens.
class RentalDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final List<Widget> actions;
  const RentalDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(title),
    content: content,
    actions: actions,
    scrollable: true,
    backgroundColor: RentalDesign.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(RentalDesign.radius),
    ),
    insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
  );
}

/// Shared affirmative/cancel semantics for potentially consequential actions.
/// Dismiss/back are always interpreted as cancellation.
Future<bool> showRentalConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
}) async =>
    (await showDialog<bool>(
      context: context,
      builder: (dialogContext) => RentalDialog(
        title: title,
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    )) ==
    true;
