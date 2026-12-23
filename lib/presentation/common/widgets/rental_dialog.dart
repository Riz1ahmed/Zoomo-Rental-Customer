import 'package:flutter/material.dart';

import '../rental_design.dart';

enum RentalDialogActionStyle { primary, secondary, destructive }

/// Action descriptors keep button appearance consistent across every modal.
class RentalDialogAction {
  final String label;
  final VoidCallback? onPressed;
  final RentalDialogActionStyle style;

  const RentalDialogAction({
    required this.label,
    required this.onPressed,
    this.style = RentalDialogActionStyle.primary,
  });
}

/// Shared branded modal. Flutter handles safe areas, keyboard insets and
/// scrolling; the common action row remains accessible below long content.
class RentalDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final List<RentalDialogAction> actions;
  const RentalDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(title),
    titleTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: RentalDesign.ink,
      fontSize: 22,
      height: 1.15,
      fontWeight: FontWeight.w800,
    ),
    titlePadding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
    content: content,
    contentTextStyle: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: RentalDesign.muted, fontSize: 14, height: 1.4),
    contentPadding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
    actions: [
      if (actions.isNotEmpty)
        SizedBox(
          width: double.infinity,
          child: Row(
            children: [
              for (var index = 0; index < actions.length; index++) ...[
                if (index > 0) const SizedBox(width: 8),
                Expanded(child: _DialogActionButton(action: actions[index])),
              ],
            ],
          ),
        ),
    ],
    actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
    scrollable: true,
    backgroundColor: RentalDesign.surface,
    surfaceTintColor: Colors.transparent,
    elevation: 6,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(RentalDesign.radius),
      side: const BorderSide(color: RentalDesign.border),
    ),
    insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
  );
}

class _DialogActionButton extends StatelessWidget {
  final RentalDialogAction action;
  const _DialogActionButton({required this.action});

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    const minimumSize = Size(0, 48);
    const padding = EdgeInsets.symmetric(horizontal: 10, vertical: 12);
    final textStyle = Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontSize: 14, fontWeight: FontWeight.w700);
    final label = Text(action.label, textAlign: TextAlign.center);
    if (action.style == RentalDialogActionStyle.secondary) {
      return OutlinedButton(
        onPressed: action.onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: RentalDesign.ink,
          side: const BorderSide(color: RentalDesign.border),
          shape: shape,
          minimumSize: minimumSize,
          padding: padding,
          textStyle: textStyle,
        ),
        child: label,
      );
    }
    final destructive = action.style == RentalDialogActionStyle.destructive;
    return FilledButton(
      onPressed: action.onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: destructive ? RentalDesign.danger : RentalDesign.lime,
        foregroundColor: destructive ? Colors.white : RentalDesign.ink,
        shape: shape,
        minimumSize: minimumSize,
        padding: padding,
        textStyle: textStyle,
      ),
      child: label,
    );
  }
}

/// Shared affirmative/cancel semantics for potentially consequential actions.
/// Dismiss/back are always interpreted as cancellation.
Future<bool> showRentalConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async =>
    (await showDialog<bool>(
      context: context,
      builder: (dialogContext) => RentalDialog(
        title: title,
        content: Text(message),
        actions: [
          RentalDialogAction(
            label: cancelLabel,
            style: RentalDialogActionStyle.secondary,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          RentalDialogAction(
            label: confirmLabel,
            style: destructive
                ? RentalDialogActionStyle.destructive
                : RentalDialogActionStyle.primary,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    )) ==
    true;
