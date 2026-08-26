import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/brand_mark.dart';

/// The header the staff sign-in screens share: the mark, then what this
/// screen is for. The title carries the role, so nothing has to label it.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.illustration,
  });

  final String title;
  final String subtitle;

  /// Sits on the sheet's edge, under the wording. Says what kind of staff
  /// member is signing in faster than the heading does.
  final Widget? illustration;

  /// The slot the artwork is laid into.
  ///
  /// Exposed so a test can assert on where the picture is *placed* rather
  /// than where it happens to be mid-animation — the van deliberately starts
  /// off the right edge and drives in, so its own bounds early in the
  /// sequence say nothing about the layout.
  static const Key illustrationSlotKey = Key('auth-header-illustration');

  /// [AppBackButton]'s diameter, which the wordmark's row matches so the two
  /// sit on one line.
  static const double _backControlSize = 42;

  /// How far the wordmark starts in, measured inside the header's own gutter.
  ///
  /// The scaffold pins the control at `left: AppSpacing.sm`, so it ends at
  /// 12 + 42 = 54 from the screen edge; the header's content begins one
  /// gutter in at 20. 46 puts a comfortable gap between them.
  static const double _backControlInset = 46;

  /// How tall the header has to be for this phone and this text size.
  ///
  /// A fixed fraction of the screen was enough only while the wording was a
  /// fixed size. Someone running large text gets a taller title and a taller
  /// subtitle out of the same box, which left nothing for the illustration
  /// and, on a small phone, nowhere for the last line to go. Growing the
  /// header with the text keeps the proportions the design intends at every
  /// setting instead of only at 100%.
  ///
  /// The app already caps scaling at 1.3, and the upper bound here stops a
  /// tall header from crowding the form out of the sheet on a short screen.
  static double heightFor(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double textScale = MediaQuery.textScalerOf(
      context,
    ).scale(1).clamp(1.0, 1.3);

    final double wanted = (screenHeight * 0.38).clamp(250.0, 350.0) * textScale;

    // Deliberately a min rather than a second clamp. A clamp needs its lower
    // bound to be the smaller of the two, and on a short enough window — a
    // folded cover screen, a resized desktop window — half the height falls
    // under the 250 floor and clamp throws instead of laying out. The header
    // yielding to the ceiling is the correct answer there anyway: past this
    // point the form matters more than the artwork above it.
    return math.min(wanted, screenHeight * 0.52);
  }

  @override
  Widget build(BuildContext context) {
    // Text and artwork are separate rows of one column, never layers of a
    // stack.
    //
    // They used to share a Stack: the wording was held to 66% of the width
    // and the illustration was pinned to the bottom right. That only held
    // while the artwork stayed narrower than the third of the screen left
    // for it — and the van does not. Sized by height, its width follows its
    // own aspect ratio, so it reached back across the reserved column and
    // sat on top of the subtitle. Widening the reserve would have been a
    // guess that the next illustration, the next translation or the next
    // text size would break again.
    //
    // In a column the two cannot overlap whatever their proportions, and the
    // artwork takes what vertical room is left rather than a fixed slice, so
    // large text steals from the picture instead of colliding with it.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Aligns this row with the floating back control the scaffold
          // pins at `padding.top + AppSpacing.xs`.
          const SizedBox(height: AppSpacing.xs),
          // The mark shares the back control's line instead of sitting below
          // it. The button itself cannot live in here: the sheet's scroll
          // view covers the whole window and takes the touch first, so it
          // has to stay above that as the scaffold's `leading`. What the
          // header owns is the space kept clear for it — which turns 78px of
          // vertical clearance into a horizontal indent, and hands that
          // height to the illustration.
          const SizedBox(
            height: _backControlSize,
            child: Row(
              children: [
                SizedBox(width: _backControlInset),
                Flexible(child: ArogyaWordmark(fontSize: 25)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: AppTypography.textTheme.headlineLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            subtitle,
            style: AppTypography.textTheme.bodyLarge!.copyWith(
              color: AppColors.navySoft,
            ),
          ),
          if (illustration != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              // scaleDown, not contain: the artwork is drawn at the size it
              // was meant to be read at and only ever shrinks from there, so
              // a roomy screen does not blow it up past its own resolution.
              child: Align(
                key: illustrationSlotKey,
                alignment: Alignment.bottomRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomRight,
                  child: IgnorePointer(child: illustration!),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
