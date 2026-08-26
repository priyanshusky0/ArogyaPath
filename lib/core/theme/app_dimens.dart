import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Spacing scale. Everything in the app steps through these values so
/// rhythm stays consistent across screens built in later parts.
class AppSpacing {
  const AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 56;

  /// Standard horizontal page inset.
  static const double gutter = 20;
}

/// Corner radii.
class AppRadius {
  const AppRadius._();

  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 26;
  static const double sheet = 32;
  static const double pill = 999;

  /// Rounded square behind an icon. One value everywhere so tiles, list
  /// leading icons and badges all read as the same family of shape.
  static const double icon = 14;

  static const BorderRadius iconTile = BorderRadius.all(Radius.circular(icon));

  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius field = BorderRadius.all(Radius.circular(md));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}

/// Motion. One place to tune the feel of the whole app.
class AppMotion {
  const AppMotion._();

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration base = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 450);
  static const Duration page = Duration(milliseconds: 380);
  static const Duration splashFade = Duration(milliseconds: 650);

  /// Default easing — settles without overshoot.
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasised = Curves.easeOutQuint;
  static const Curve enter = Curves.easeOutBack;
}

/// Elevation presets. Shadows stay warm and low-contrast so cards lift off
/// the paper canvas without looking like Material 2 drop shadows.
class AppShadows {
  const AppShadows._();

  static List<BoxShadow> get card => [
    BoxShadow(
      color: AppColors.shadow.withValues(alpha: 0.05),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: AppColors.shadow.withValues(alpha: 0.03),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> get raised => [
    BoxShadow(
      color: AppColors.shadow.withValues(alpha: 0.10),
      blurRadius: 28,
      offset: const Offset(0, 12),
    ),
    BoxShadow(
      color: AppColors.shadow.withValues(alpha: 0.04),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get sheet => [
    BoxShadow(
      color: AppColors.shadow.withValues(alpha: 0.09),
      blurRadius: 32,
      offset: const Offset(0, -8),
    ),
  ];

  static List<BoxShadow> button(Color tint) => [
    BoxShadow(
      color: tint.withValues(alpha: 0.28),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
  ];
}
