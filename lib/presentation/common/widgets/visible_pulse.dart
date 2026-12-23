import 'package:flutter/material.dart';

/// Provides a repeating decorative animation, only while its route is
/// visible and the app is in the foreground. Painters can listen directly
/// without rebuilding their surrounding layout.
class VisiblePulse extends StatefulWidget {
  final Duration duration;
  final bool reverse;
  final Widget Function(BuildContext, Animation<double>, bool) builder;

  const VisiblePulse({
    super.key,
    required this.duration,
    this.reverse = false,
    required this.builder,
  });

  @override
  State<VisiblePulse> createState() => _VisiblePulseState();
}

class _VisiblePulseState extends State<VisiblePulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: widget.duration,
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

  @override
  void didUpdateWidget(VisiblePulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration ||
        oldWidget.reverse != widget.reverse) {
      _pulse.stop();
      _pulse.duration = widget.duration;
      _updateAnimation();
    }
  }

  void _updateAnimation() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final foreground =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;
    if (_routeVisible && _motionEnabled && foreground) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: widget.reverse);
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
  Widget build(BuildContext context) =>
      widget.builder(context, _pulse, _motionEnabled);
}
