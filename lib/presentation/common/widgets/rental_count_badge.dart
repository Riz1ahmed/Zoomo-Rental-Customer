import 'package:flutter/material.dart';
import '../rental_design.dart';

/// Circular for single digits, stretches into a pill for larger counts.
class RentalCountBadge extends StatelessWidget {
  final String label, semantics;
  const RentalCountBadge(
      {super.key, required this.label, required this.semantics});
  @override
  Widget build(BuildContext context) => Semantics(
        label: semantics,
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
              color: RentalDesign.greenTint,
              borderRadius: BorderRadius.circular(99)),
          child: Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: RentalDesign.green,
                  fontSize: 12,
                  fontWeight: FontWeight.w800)),
        ),
      );
}
