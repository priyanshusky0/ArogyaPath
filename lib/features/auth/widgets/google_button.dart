import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../l10n/app_localizations.dart';

/// "Continue with Google", as a placeholder.
///
/// Nothing is wired behind it: there is no Google project, no OAuth client
/// and no backend to hold a token, so tapping it says so rather than failing
/// silently or opening a dead browser tab. It is here to show where the
/// control belongs in the flow.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.field,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            AppFeedback.info(context, AppText.of(context).googleNotConnected),
        child: Container(
          // A minimum rather than a fixed height, and padding rather than a
          // bare centre: at large text sizes the label needs the room, and a
          // fixed 52 clipped it instead of growing.
          constraints: const BoxConstraints(minHeight: 52),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.field,
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CustomPaint(painter: _GoogleMark()),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Flexible, so the label yields instead of pushing the row off
              // the edge. The mark beside it is a fixed 18, so an unbounded
              // label was the whole of the overflow: on a 375pt screen it ran
              // over by 2px at normal text and 92px at the largest setting.
              Flexible(
                child: Text(
                  AppText.of(context).continueWithGoogle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.titleMedium!.copyWith(
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The Google "G", drawn rather than bundled as an image.
///
/// Four arcs in Google's own colours with the bar across the middle right.
/// Drawn so the mark stays crisp at any density and adds nothing to the
/// bundle.
class _GoogleMark extends CustomPainter {
  const _GoogleMark();

  static const Color _blue = Color(0xFF4285F4);
  static const Color _green = Color(0xFF34A853);
  static const Color _yellow = Color(0xFFFBBC05);
  static const Color _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;
    final double stroke = s * 0.26;
    final Rect ring = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (s - stroke) / 2,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    double rad(double deg) => deg * math.pi / 180;

    // Red across the top, yellow down the left, green along the bottom, blue
    // up the right: the order the mark reads in clockwise from the opening.
    canvas.drawArc(ring, rad(-50), rad(-85), false, paint..color = _red);
    canvas.drawArc(ring, rad(-135), rad(-90), false, paint..color = _yellow);
    canvas.drawArc(ring, rad(135), rad(-85), false, paint..color = _green);
    canvas.drawArc(ring, rad(50), rad(-52), false, paint..color = _blue);

    // The bar into the centre, which is what makes it a G and not an O.
    canvas.drawRect(
      Rect.fromLTRB(
        size.width * 0.52,
        size.height * 0.40,
        size.width,
        size.height * 0.60,
      ),
      Paint()..color = _blue,
    );
  }

  @override
  bool shouldRepaint(_GoogleMark oldDelegate) => false;
}
