import 'package:flutter/material.dart';

/// ArogyaPath palette.
///
/// Every brand value here is sampled directly from the splash video so the
/// app and the intro read as one piece: the navy of the map pin, the teal of
/// the medical cross, and the warm bone of the surface behind them.
class AppColors {
  const AppColors._();

  // ---------------------------------------------------------------- brand
  /// Pin body in the splash video. Primary brand colour.
  static const Color navy = Color(0xFF234565);

  /// Deepest navy. Headings and primary text.
  static const Color ink = Color(0xFF0E2E44);

  /// Navy used on tinted surfaces where full ink is too heavy.
  static const Color navySoft = Color(0xFF3A5F7D);

  /// Medical cross and "Path" wordmark in the splash video. Accent colour.
  static const Color teal = Color(0xFF4B9187);

  /// Pressed and deep variant of the accent.
  static const Color tealDeep = Color(0xFF2F6F66);

  /// Light accent for highlights and live indicators.
  static const Color tealLight = Color(0xFF7FBDB1);

  // -------------------------------------------------------------- surfaces
  /// The exact background of the splash video, used for the hand-off from
  /// the intro into the app.
  static const Color bone = Color(0xFFCEC6BE);
  static const Color boneLight = Color(0xFFE3DDD5);

  /// The two ends of the splash video's background wash, sampled from the
  /// final frame.
  static const Color boneTop = Color(0xFFD6D1C9);
  static const Color boneBottom = Color(0xFFCAC2B9);

  /// The app background. White, with cards defined by a hairline border
  /// rather than a fill.
  static const Color canvas = Color(0xFFFFFFFF);

  /// Cards.
  static const Color surface = Color(0xFFFFFFFF);

  /// The sheet on the entry screens. A cool, barely-there step down from
  /// white, tinted towards the brand teal so the two surfaces read as one
  /// material rather than two different papers.
  static const Color sheet = Color(0xFFF4F7F8);

  /// Quiet fill for inputs, icon circles and inactive chips.
  static const Color surfaceMuted = Color(0xFFF2F5F6);

  // ------------------------------------------------------------------ text
  static const Color textPrimary = ink;
  static const Color textSecondary = Color(0xFF5B6E7C);
  static const Color textTertiary = Color(0xFF8B99A3);
  static const Color textOnDark = Color(0xFFF7F5F1);

  // ----------------------------------------------------------- lines/edges
  static const Color border = Color(0xFFE5E9EB);
  static const Color borderStrong = Color(0xFFD2D9DD);
  static const Color divider = Color(0xFFEDF0F2);

  // --------------------------------------------------------------- signals
  /// A van is on duty and broadcasting location.
  static const Color live = Color(0xFF1E9E74);
  static const Color liveSurface = Color(0xFFE4F4EE);

  /// Low stock, delays, partial availability.
  static const Color warn = Color(0xFFC8811F);
  static const Color warnSurface = Color(0xFFFBF0DD);

  /// Emergencies, failures, unavailable.
  static const Color alert = Color(0xFFC1483B);
  static const Color alertSurface = Color(0xFFFAE9E6);

  /// Informational and admin accents.
  static const Color info = Color(0xFF3D6E9E);
  static const Color infoSurface = Color(0xFFE6EEF6);

  // ------------------------------------------------------------ blood bank
  /// The AIIMS blood bank partnership.
  ///
  /// A deeper, more clinical red than [alert] on purpose: giving blood is a
  /// planned, calm act, and a donation prompt that borrows the emergency
  /// colour would read as something going wrong.
  static const Color blood = Color(0xFFB4232F);
  static const Color bloodDeep = Color(0xFF8A1720);
  static const Color bloodSurface = Color(0xFFFBE9EA);

  /// The navy of the AIIMS seal, sampled from the institute's own emblem.
  /// Partner marks keep their own colour rather than being tinted to ours.
  static const Color aiims = Color(0xFF000080);

  // ---------------------------------------------------------------- extras
  static const Color scrim = Color(0x66000000);
  static const Color shadow = Color(0xFF23364A);
}
