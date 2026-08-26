import 'dart:math' as math;
import 'dart:ui';

/// Where the splash video leaves the ArogyaPath mark.
///
/// The fractions below were measured off the video's final frame. The welcome
/// screen uses them to pick the mark up exactly where the video put it and
/// carry it to its resting place, so the two never look like separate screens.
class SplashGeometry {
  const SplashGeometry._();

  static const Size frame = Size(720, 1280);

  /// Centre of the pin's head, as a fraction of the frame's height.
  static const double pinCenterYFraction = 0.4156;

  /// Width of the pin, as a fraction of the frame's width.
  static const double pinWidthFraction = 0.2222;

  /// Resolves the mark's on-screen geometry for a video drawn with
  /// [BoxFit.cover] — how the splash screen presents it.
  static ({double centerY, double width}) pinOnScreen(Size screen) {
    final double scale = math.max(
      screen.width / frame.width,
      screen.height / frame.height,
    );
    final double drawnWidth = frame.width * scale;
    final double drawnHeight = frame.height * scale;
    final double top = (screen.height - drawnHeight) / 2;

    return (
      centerY: top + pinCenterYFraction * drawnHeight,
      width: pinWidthFraction * drawnWidth,
    );
  }
}
