import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';

/// Transient messages.
///
/// Every message says what happened, in the app's voice — never an apology
/// and never a bare error code.
class AppFeedback {
  const AppFeedback._();

  static void show(
    BuildContext context,
    String message, {
    IconData icon = Icons.check_circle_rounded,
    Color? color,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        // A message offering a way out is worth reading twice as long.
        duration: Duration(seconds: onAction == null ? 3 : 6),
        action: onAction == null || actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: AppColors.tealLight,
                onPressed: onAction,
              ),
        content: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontFamily: AppTypography.display,
                  fontSize: 13.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textOnDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void error(BuildContext context, String message) => show(
    context,
    message,
    icon: Icons.error_rounded,
    color: AppColors.alert,
  );

  static void info(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    message,
    icon: Icons.info_rounded,
    color: AppColors.tealLight,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

/// A persistent error strip shown inside a form when a submission is rejected.
class InlineErrorBanner extends StatelessWidget {
  const InlineErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.alertSurface,
        borderRadius: AppRadius.field,
        border: Border.all(color: AppColors.alert.withValues(alpha: 0.24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: AppColors.alert,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: AppTypography.textTheme.bodyMedium!.copyWith(
                color: AppColors.alert,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
