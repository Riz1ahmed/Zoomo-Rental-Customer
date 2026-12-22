import 'package:flutter/material.dart';

import '../common/rental_design.dart';

/// Decorative active-state dot. Only its small paint region animates.
class ActiveStatusIndicator extends StatefulWidget {
  const ActiveStatusIndicator({super.key});

  @override
  State<ActiveStatusIndicator> createState() => _ActiveStatusIndicatorState();
}

class _ActiveStatusIndicatorState extends State<ActiveStatusIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final AppLifecycleListener _lifecycle;
  bool _routeVisible = false;
  bool _motionEnabled = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _updateAnimation());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _routeVisible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    _motionEnabled = !MediaQuery.disableAnimationsOf(context);
    _updateAnimation();
  }

  void _updateAnimation() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final foreground =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;
    if (_routeVisible && _motionEnabled && foreground) {
      if (!_pulse.isAnimating) _pulse.repeat();
    } else {
      _pulse.stop();
      _pulse.reset();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: SizedBox.square(
        dimension: 23,
        child: CustomPaint(
          painter: _ActiveStatusPainter(_pulse, _motionEnabled),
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
    if (motionEnabled) {
      final progress = Curves.easeOut.transform(pulse.value);
      canvas.drawCircle(
        center,
        4.5 + (size.shortestSide / 2 - 4.5) * progress,
        Paint()
          ..color = RentalDesign.green.withValues(alpha: 0.30 * (1 - progress)),
      );
    }
    canvas.drawCircle(center, 4.5, Paint()..color = RentalDesign.green);
  }

  @override
  bool shouldRepaint(_ActiveStatusPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.motionEnabled != motionEnabled;
}
