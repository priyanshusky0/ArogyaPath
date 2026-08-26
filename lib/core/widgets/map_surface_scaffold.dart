import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import 'pin_aura.dart';

/// The layout every entry screen is built on: a map surface across the whole
/// window, with a sheet of warm paper riding over the lower part of it.
///
/// The map stays put while the sheet scrolls — the same relationship a rider
/// app keeps between its map and its content, and the reason the splash video
/// can hand straight over to the welcome screen without a visible seam.
class MapSurfaceScaffold extends StatelessWidget {
  const MapSurfaceScaffold({
    super.key,
    required this.headerHeight,
    required this.header,
    required this.sheet,
    this.leading,
    this.trailing,
    this.sheetPadding = const EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.xl,
      AppSpacing.gutter,
      AppSpacing.xl,
    ),
    this.canvasIntensity = 1.0,
    this.animateCanvas = true,
    this.sheetReveal,
    this.auraCentre = const Alignment(0, -0.4),
  });

  /// Where the paper sheet begins, measured from the top of the screen.
  final double headerHeight;

  /// Content drawn on the map surface. Laid out inside a top [SafeArea].
  final Widget header;

  /// Content inside the paper sheet.
  final Widget sheet;

  /// Optional control pinned to the top-left, above everything.
  final Widget? leading;

  /// Sits opposite [leading]. Anything here is placed above the scrolling
  /// sheet, which is what makes it tappable: the sheet's scroll view fills
  /// the window, so a control drawn inside the header alone is covered by the
  /// sheet's transparent spacer and never receives the touch.
  final Widget? trailing;

  final EdgeInsets sheetPadding;
  final double canvasIntensity;
  final bool animateCanvas;

  /// Drives the sheet's arrival: 0 parks it below the fold, 1 seats it.
  /// Left null the sheet is simply in place.
  final Animation<double>? sheetReveal;

  /// Where the rings behind the mark originate.
  final Alignment auraCentre;

  /// How far the header surface continues behind the sheet, so the page
  /// shows through the sheet's rounded corners. Screens that position the
  /// aura themselves need this same value.
  static const double bleed = 56;
  static const double _bleed = bleed;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    Widget sheetBody = DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.sheet,
        borderRadius: AppRadius.sheetTop,
        // A hairline rather than a shadow: the two surfaces are close enough
        // in tone now that a drop shadow would be the only thing separating
        // them, and it read as a seam.
        border: Border(
          top: BorderSide(color: AppColors.border),
          left: BorderSide(color: AppColors.border),
          right: BorderSide(color: AppColors.border),
        ),
      ),
      child: Padding(
        // The keyboard inset is added as padding rather than by resizing, so
        // the map stays put and the sheet simply becomes scrollable.
        padding: sheetPadding.copyWith(
          bottom:
              sheetPadding.bottom +
              media.padding.bottom +
              media.viewInsets.bottom,
        ),
        child: sheet,
      ),
    );

    if (sheetReveal != null) {
      // FadeTransition fades the layer instead of rebuilding the sheet, so
      // the builder is left with only the slide to redo each frame.
      sheetBody = FadeTransition(
        opacity: sheetReveal!,
        child: AnimatedBuilder(
          animation: sheetReveal!,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, (1 - sheetReveal!.value.clamp(0.0, 1.0)) * 96),
            child: child,
          ),
          child: sheetBody,
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.sheet,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            // White runs the full window so the sheet always has something
            // behind it, whether it is settling into place or scrolled away.
            const Positioned.fill(child: ColoredBox(color: AppColors.canvas)),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: headerHeight + _bleed,
              child: _MapSurface(
                intensity: canvasIntensity,
                animate: animateCanvas,
                auraCentre: auraCentre,
                contentHeight: headerHeight,
                child: SafeArea(bottom: false, child: header),
              ),
            ),
            CustomScrollView(
              physics: const ClampingScrollPhysics(),
              slivers: [
                // Transparent spacer: lets the map surface show through.
                SliverToBoxAdapter(child: SizedBox(height: headerHeight)),
                SliverFillRemaining(hasScrollBody: false, child: sheetBody),
              ],
            ),
            if (leading != null)
              Positioned(
                top: media.padding.top + AppSpacing.xs,
                left: AppSpacing.sm,
                child: leading!,
              ),
            if (trailing != null)
              Positioned(
                top: media.padding.top + AppSpacing.xs,
                right: AppSpacing.gutter,
                child: trailing!,
              ),
          ],
        ),
      ),
    );
  }
}

class _MapSurface extends StatelessWidget {
  const _MapSurface({
    required this.child,
    required this.intensity,
    required this.animate,
    required this.auraCentre,
    required this.contentHeight,
  });

  final Widget child;
  final double intensity;
  final bool animate;
  final Alignment auraCentre;

  /// Where the sheet begins. Header content is confined above this line so
  /// that anything bottom-aligned lands on the seam rather than under it.
  final double contentHeight;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.canvas,
      child: Stack(
        children: [
          Positioned.fill(
            child: PinAura(
              centre: auraCentre,
              intensity: intensity,
              animate: animate,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: contentHeight,
            child: child,
          ),
        ],
      ),
    );
  }
}
