import 'package:flutter/material.dart';

import '../common/rental_design.dart';
import '../common/widgets/visible_pulse.dart';

/// A softly pulsing warning background. The text and icon above it never fade.
class BlockedWarningBanner extends StatelessWidget {
  final Widget child;
  const BlockedWarningBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) => VisiblePulse(
    duration: const Duration(milliseconds: 1200),
    reverse: true,
    builder: (context, pulse, motionEnabled) => Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _BlockedBackgroundPainter(pulse, motionEnabled),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: child,
        ),
      ],
    ),
  );
}

class _BlockedBackgroundPainter extends CustomPainter {
  final Animation<double> pulse;
  final bool motionEnabled;
  _BlockedBackgroundPainter(this.pulse, this.motionEnabled)
    : super(repaint: pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final progress = motionEnabled
        ? Curves.easeInOut.transform(pulse.value)
        : 0.0;
    final rounded = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    canvas.drawRRect(
      rounded,
      Paint()
        ..color = Color.lerp(
          RentalDesign.dangerTint,
          RentalDesign.dangerPulseTint,
          progress,
        )!,
    );
    if (progress > 0) {
      canvas.drawRRect(
        rounded.deflate(0.75),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = RentalDesign.danger.withValues(alpha: 0.45 * progress),
      );
    }
  }

  @override
  bool shouldRepaint(_BlockedBackgroundPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.motionEnabled != motionEnabled;
}
