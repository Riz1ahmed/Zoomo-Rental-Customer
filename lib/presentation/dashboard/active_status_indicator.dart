import 'package:flutter/material.dart';

import '../common/rental_design.dart';
import '../common/widgets/visible_pulse.dart';

/// Decorative active-state dot. Only its small paint region animates.
class ActiveStatusIndicator extends StatelessWidget {
  const ActiveStatusIndicator({super.key});

  @override
  Widget build(BuildContext context) => VisiblePulse(
    duration: const Duration(milliseconds: 1500),
    builder: (context, pulse, motionEnabled) => ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: 23,
          child: CustomPaint(
            painter: _ActiveStatusPainter(pulse, motionEnabled),
          ),
        ),
      ),
    ),
  );
}

class _ActiveStatusPainter extends CustomPainter {
  final Animation<double> pulse;
  final bool motionEnabled;

  _ActiveStatusPainter(this.pulse, this.motionEnabled) : super(repaint: pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const coreRadius = 6.0;
    const ringWidth = 2.2;
    if (motionEnabled) {
      final progress = Curves.easeOut.transform(pulse.value);
      final maxRadius = (size.shortestSide - ringWidth) / 2;
      canvas.drawCircle(
        center,
        coreRadius + (maxRadius - coreRadius) * progress,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = ringWidth
          ..color = RentalDesign.green.withValues(
            alpha: 0.85 * (1 - pulse.value),
          ),
      );
    }
    canvas.drawCircle(center, coreRadius, Paint()..color = RentalDesign.green);
  }

  @override
  bool shouldRepaint(_ActiveStatusPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.motionEnabled != motionEnabled;
}
