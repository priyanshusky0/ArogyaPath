import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Type system.
///
/// Two families, two jobs:
/// * **Manrope** carries the voice of the product — it is the closest match to
///   the ArogyaPath wordmark in the splash video.
/// * **IBM Plex Mono** is reserved for machine data the user has to read
///   precisely: van IDs, queue tokens, coordinates and clock timings.
class AppTypography {
  const AppTypography._();

  static const String display = 'Manrope';
  static const String data = 'IBMPlexMono';

  static const TextTheme textTheme = TextTheme(
    // Brand-scale moments only.
    displayLarge: TextStyle(
      fontFamily: display,
      fontSize: 36,
      height: 1.08,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.0,
      color: AppColors.textPrimary,
    ),
    displayMedium: TextStyle(
      fontFamily: display,
      fontSize: 30,
      height: 1.14,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.7,
      color: AppColors.textPrimary,
    ),
    // Big single values that are read across a van: a queue token, a count
    // called out to a room.
    displaySmall: TextStyle(
      fontFamily: display,
      fontSize: 26,
      height: 1.16,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: AppColors.textPrimary,
    ),

    // Screen titles.
    headlineLarge: TextStyle(
      fontFamily: display,
      fontSize: 25,
      height: 1.2,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: AppColors.textPrimary,
    ),
    headlineMedium: TextStyle(
      fontFamily: display,
      fontSize: 21,
      height: 1.25,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      color: AppColors.textPrimary,
    ),

    // Card and row titles.
    titleLarge: TextStyle(
      fontFamily: display,
      fontSize: 17,
      height: 1.3,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: AppColors.textPrimary,
    ),
    titleMedium: TextStyle(
      fontFamily: display,
      fontSize: 15,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),

    // Running text.
    bodyLarge: TextStyle(
      fontFamily: display,
      fontSize: 15,
      height: 1.5,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
    ),
    bodyMedium: TextStyle(
      fontFamily: display,
      fontSize: 13.5,
      height: 1.5,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
    ),
    bodySmall: TextStyle(
      fontFamily: display,
      fontSize: 12.5,
      height: 1.45,
      fontWeight: FontWeight.w500,
      color: AppColors.textTertiary,
    ),

    // Buttons, chips, eyebrows.
    labelLarge: TextStyle(
      fontFamily: display,
      fontSize: 15,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.1,
      color: AppColors.textPrimary,
    ),
    labelMedium: TextStyle(
      fontFamily: display,
      fontSize: 12.5,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
      color: AppColors.textSecondary,
    ),
    labelSmall: TextStyle(
      fontFamily: display,
      fontSize: 11,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.1,
      color: AppColors.textTertiary,
    ),
  );

  /// Section eyebrow — always paired with `.toUpperCase()`.
  static const TextStyle eyebrow = TextStyle(
    fontFamily: display,
    fontSize: 11,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.4,
    color: AppColors.textTertiary,
  );

  /// Van IDs, tokens, coordinates.
  static const TextStyle dataMedium = TextStyle(
    fontFamily: data,
    fontSize: 12.5,
    height: 1.2,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    color: AppColors.textSecondary,
  );

  /// Prominent machine data — a queue token, a van number on a card.
  static const TextStyle dataLarge = TextStyle(
    fontFamily: data,
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    color: AppColors.textPrimary,
  );
}
