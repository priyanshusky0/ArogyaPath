import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';

/// Fades and lifts its child into place after [delay].
///
/// Used to stagger a screen's content so it arrives in reading order instead
/// of all at once. Skipped entirely when the platform asks for reduced motion.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 18,
    this.duration = AppMotion.slow,
  });

  final Widget child;
  final Duration delay;
  final double offsetY;
  final Duration duration;

  /// Builds a staggered list, each item [step] behind the one before it.
  static List<Widget> stagger(
    List<Widget> children, {
    Duration start = Duration.zero,
    Duration step = const Duration(milliseconds: 70),
    double offsetY = 18,
  }) {
    return [
      for (var i = 0; i < children.length; i++)
        Entrance(
          delay: start + step * i,
          offsetY: offsetY,
          child: children[i],
        ),
    ];
  }

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  /// Built once, not per build.
  ///
  /// A CurvedAnimation created inside build() attaches a fresh listener to the
  /// controller on every rebuild and never releases it, so the cost of running
  /// this animation grows the longer the screen stays alive.
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.emphasised,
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
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // FadeTransition fades in the layer rather than rebuilding the subtree,
    // which matters here because each of these wraps a whole section of the
    // page. The builder below is left with only a Transform to rebuild, and
    // the section itself is passed as `child` so it is never rebuilt at all.
    return FadeTransition(
      opacity: _curved,
      child: AnimatedBuilder(
        animation: _curved,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, widget.offsetY * (1 - _curved.value)),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
