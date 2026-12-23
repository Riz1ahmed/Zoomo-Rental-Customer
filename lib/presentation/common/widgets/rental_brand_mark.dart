import 'package:flutter/material.dart';

/// The same decorative brand mark used in the launcher and splash.
class RentalBrandMark extends StatelessWidget {
  final double size;
  const RentalBrandMark({super.key, required this.size});

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/image/rental_launcher_logo.png',
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
}
