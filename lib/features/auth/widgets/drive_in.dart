import 'package:flutter/material.dart';

/// Drives its child in from off the right edge and brings it to a stop.
///
/// The van illustration faces left, so travelling right to left is the only
/// direction that reads as driving rather than sliding. The curve is a
/// deceleration rather than a bounce: a van arriving at a stop brakes, it
/// does not spring, and an overshoot here would look like a toy.
///
/// Skipped entirely when the platform asks for reduced motion, where the van
/// simply starts where it lands.
class DriveIn extends StatefulWidget {
  const DriveIn({
    super.key,
    required this.child,
    this.delay = const Duration(milliseconds: 260),
    this.duration = const Duration(milliseconds: 880),
  });

  final Widget child;

  /// Let the heading land first, so the eye is already on the screen when the
  /// van arrives rather than being dragged across by it.
  final Duration delay;

  final Duration duration;

  @override
  State<DriveIn> createState() => _DriveInState();
}

class _DriveInState extends State<DriveIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  /// Built once: a CurvedAnimation made in build() attaches a listener to the
  /// controller on every rebuild and never lets it go.
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  late final Animation<Offset> _slide = Tween<Offset>(
    // Fractions of the child's own width, so this clears the screen edge
    // whatever size the van ends up being.
    begin: const Offset(1.9, 0),
    end: Offset.zero,
  ).animate(_curve);

  /// Fades over the first stretch of the journey only, so the van does not
  /// blink into being at the edge of the screen.
  late final CurvedAnimation _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.35, curve: Curves.easeOut),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.value = 1;
      return;
    }
    Future<void>.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _fade.dispose();
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slide,
      child: FadeTransition(opacity: _fade, child: widget.child),
    );
  }
}
