import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_typography.dart';

/// The single ThemeData for ArogyaPath.
class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.navy,
        onPrimary: AppColors.textOnDark,
        primaryContainer: AppColors.surfaceMuted,
        onPrimaryContainer: AppColors.ink,
        secondary: AppColors.teal,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.liveSurface,
        onSecondaryContainer: AppColors.tealDeep,
        error: AppColors.alert,
        onError: Colors.white,
        errorContainer: AppColors.alertSurface,
        onErrorContainer: AppColors.alert,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        outline: AppColors.border,
        outlineVariant: AppColors.divider,
        shadow: AppColors.shadow,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.canvas,
      textTheme: AppTypography.textTheme,
      primaryTextTheme: AppTypography.textTheme,
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.ink, size: 22),
        titleTextStyle: TextStyle(
          fontFamily: AppTypography.display,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: AppColors.textPrimary,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: _fieldBorder(AppColors.border),
        enabledBorder: _fieldBorder(AppColors.border),
        focusedBorder: _fieldBorder(AppColors.teal, width: 1.6),
        errorBorder: _fieldBorder(AppColors.alert),
        focusedErrorBorder: _fieldBorder(AppColors.alert, width: 1.6),
        hintStyle: const TextStyle(
          fontFamily: AppTypography.display,
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.textTertiary,
        ),
        errorStyle: const TextStyle(
          fontFamily: AppTypography.display,
          fontSize: 12.5,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: AppColors.alert,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: TextStyle(
          fontFamily: AppTypography.display,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textOnDark,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.field),
        insetPadding: EdgeInsets.all(AppSpacing.md),
        elevation: 0,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color, {double width = 1.2}) {
    return OutlineInputBorder(
      borderRadius: AppRadius.field,
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
