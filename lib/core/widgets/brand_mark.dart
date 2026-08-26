import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// The ArogyaPath pin — a map marker holding a medical cross, redrawn from the
/// splash video so the mark stays crisp at every size.
class ArogyaPinMark extends StatelessWidget {
  const ArogyaPinMark({
    super.key,
    this.size = 56,
    this.pinColor,
    this.crossColor,
    this.faceColor,
    this.showGround = true,
  });

  final double size;
  final Color? pinColor;
  final Color? crossColor;
  final Color? faceColor;

  /// The soft ellipse the pin sits on, as in the splash video.
  final bool showGround;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.24,
      child: CustomPaint(
        painter: _PinPainter(
          pinColor: pinColor ?? AppColors.navy,
          crossColor: crossColor ?? AppColors.teal,
          faceColor: faceColor ?? AppColors.surface,
          showGround: showGround,
        ),
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  _PinPainter({
    required this.pinColor,
    required this.crossColor,
    required this.faceColor,
    required this.showGround,
  });

  final Color pinColor;
  final Color crossColor;
  final Color faceColor;
  final bool showGround;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = size.width / 2;
    final Offset head = Offset(r, r);
    final double tipY = size.height * 0.94;
    final double d = tipY - head.dy;

    if (showGround) {
      final groundRect = Rect.fromCenter(
        center: Offset(r, tipY - size.height * 0.015),
        width: size.width * 0.92,
        height: size.height * 0.13,
      );
      canvas.drawOval(
        groundRect,
        Paint()
          ..color = pinColor.withValues(alpha: 0.13)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }

    // Teardrop: arc around the head, then tangent lines converging on the tip.
    final double beta = math.acos((r / d).clamp(-1.0, 1.0));
    final Rect headRect = Rect.fromCircle(center: head, radius: r);
    final path = Path()
      ..arcTo(headRect, math.pi / 2 - beta, -(2 * math.pi - 2 * beta), true)
      ..lineTo(r, tipY)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.shadow.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(pinColor, Colors.white, 0.16)!,
            pinColor,
            Color.lerp(pinColor, AppColors.ink, 0.35)!,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // Face + cross.
    final double faceR = r * 0.62;
    canvas.drawCircle(head, faceR, Paint()..color = faceColor);

    final double armLong = faceR * 1.10;
    final double armShort = faceR * 0.34;
    final crossPaint = Paint()..color = crossColor;
    final double radius = armShort * 0.34;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: head, width: armLong, height: armShort),
        Radius.circular(radius),
      ),
      crossPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: head, width: armShort, height: armLong),
        Radius.circular(radius),
      ),
      crossPaint,
    );
  }

  @override
  bool shouldRepaint(_PinPainter old) =>
      old.pinColor != pinColor ||
      old.crossColor != crossColor ||
      old.faceColor != faceColor ||
      old.showGround != showGround;
}

/// "ArogyaPath" set as two-tone type, matching the splash wordmark.
class ArogyaWordmark extends StatelessWidget {
  const ArogyaWordmark({
    super.key,
    this.fontSize = 30,
    this.primaryColor,
    this.accentColor,
  });

  final double fontSize;
  final Color? primaryColor;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: AppTypography.display,
      fontSize: fontSize,
      height: 1.05,
      fontWeight: FontWeight.w800,
      letterSpacing: -fontSize * 0.028,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Arogya',
            style: style.copyWith(color: primaryColor ?? AppColors.ink),
          ),
          TextSpan(
            text: 'Path',
            style: style.copyWith(color: accentColor ?? AppColors.teal),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Pin + wordmark + tagline, laid out exactly as the splash video leaves them
/// so the video can hand off to the app without the mark appearing to move.
class ArogyaLockup extends StatelessWidget {
  const ArogyaLockup({
    super.key,
    this.pinSize = 48,
    this.fontSize = 30,
    this.showTagline = true,
  });

  final double pinSize;
  final double fontSize;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ArogyaPinMark(size: pinSize),
        SizedBox(height: pinSize * 0.16),
        ArogyaWordmark(fontSize: fontSize),
        if (showTagline) ...[
          SizedBox(height: fontSize * 0.42),
          Text(
            'Path to Healthcare',
            style: TextStyle(
              fontFamily: AppTypography.display,
              fontSize: fontSize * 0.44,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
              color: AppColors.navySoft,
            ),
          ),
        ],
      ],
    );
  }
}
