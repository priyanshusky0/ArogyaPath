import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The quiet backdrop behind the ArogyaPath mark.
///
/// A map pin broadcasting its position is the product in one image, so the
/// welcome screen says exactly that and nothing else: three slow rings
/// leaving the pin, over a barely-there wash of brand colour. No roads, no
/// dashes, no travelling vehicle. At this size restraint reads as confidence.
///
/// The wash and the rings are separate layers on purpose. The wash never
/// changes, so it is a [DecoratedBox] whose gradient Flutter caches; only the
/// rings repaint. Rebuilding a radial shader every frame is the kind of thing
/// that shows up as jank on the low-end phones this app is aimed at.
class PinAura extends StatefulWidget {
  const PinAura({
    super.key,
    this.centre = const Alignment(0, -0.4),
    this.intensity = 1.0,
    this.animate = true,
  });

  /// Where the rings originate, in the surface's own coordinates.
  final Alignment centre;

  /// Scales every opacity. Zero hides the backdrop entirely.
  final double intensity;

  final bool animate;

  @override
  State<PinAura> createState() => _PinAuraState();
}

class _PinAuraState extends State<PinAura>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Built here rather than lazily at first use.
    //
    // A `late final` initialiser only runs when something reads the field,
    // and on a still aura — intensity 0, which is both sign-in screens —
    // nothing ever does: initState skips it, and build returns before
    // reaching it. That left `dispose()` as the first read, so tearing the
    // screen down constructed a controller, and creating a Ticker needs an
    // element that is still mounted. Leaving a screen threw for a widget
    // that had done nothing all along.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    if (widget.animate && widget.intensity > 0) _controller.repeat();
  }

  @override
  void didUpdateWidget(PinAura oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool shouldRun = widget.animate && widget.intensity > 0;
    if (shouldRun && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldRun && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.intensity <= 0) return const SizedBox.shrink();

    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion && _controller.isAnimating) _controller.stop();

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Static wash. Cached by the framework, never repainted.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: widget.centre,
                radius: 0.78,
                colors: [
                  AppColors.teal.withValues(alpha: 0.055 * widget.intensity),
                  AppColors.teal.withValues(alpha: 0.018 * widget.intensity),
                  AppColors.teal.withValues(alpha: 0),
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
          RepaintBoundary(
            child: CustomPaint(
              painter: _RingPainter(
                progress: reduceMotion
                    ? const AlwaysStoppedAnimation<double>(0.5)
                    : _controller,
                centre: widget.centre,
                intensity: widget.intensity,
              ),
              size: Size.infinite,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.centre,
    required this.intensity,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Alignment centre;
  final double intensity;

  /// Three rings, evenly spaced through the cycle.
  static const int _ringCount = 3;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final Offset origin = centre.alongSize(size);
    final double maxRadius = size.shortestSide * 0.78;
    final double t = progress.value;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var i = 0; i < _ringCount; i++) {
      // Each ring is a third of a cycle behind the one before it.
      final double phase = (t + i / _ringCount) % 1.0;

      // Eased so rings slow as they widen, the way a ripple does.
      final double eased = Curves.easeOutSine.transform(phase);
      final double radius = maxRadius * (0.16 + 0.84 * eased);

      // Fade in quickly, then out across the rest of the travel.
      final double opacity = phase < 0.12
          ? phase / 0.12
          : 1 - ((phase - 0.12) / 0.88);

      // A hairline of teal at 0.13 was so close to the white behind it that
      // the ripple read as a smudge rather than rings. The deeper teal at a
      // slightly higher alpha gives the line an edge you can actually follow
      // outwards, while still sitting well under the wordmark it surrounds.
      paint.color = AppColors.tealDeep.withValues(
        alpha: (0.19 * opacity * intensity).clamp(0.0, 1.0),
      );
      canvas.drawCircle(origin, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.intensity != intensity || old.centre != centre;
}
