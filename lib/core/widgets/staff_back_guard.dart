import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../../l10n/app_localizations.dart';

/// Stops the back button dropping a signed-in staff member out of their shell.
///
/// Signing in replaces the login screen, so the route underneath the operator
/// and admin shells is the welcome screen. Back therefore popped straight out
/// to "choose how you want to continue" while the session was still live: the
/// van kept broadcasting, the shift kept running, and the next person to pick
/// up the phone could walk back in without a password.
///
/// Back now does what it does in any tabbed app. Away from the first tab it
/// returns there. On the first tab it asks whether to sign out, which is the
/// only way out of the shell and clears the session properly.
class StaffBackGuard extends StatelessWidget {
  const StaffBackGuard({
    super.key,
    required this.index,
    required this.onReturnToFirstTab,
    required this.child,
  });

  /// Which tab is showing.
  final int index;

  /// Called when back should move to the first tab rather than leave.
  final VoidCallback onReturnToFirstTab;

  final Widget child;

  Future<void> _handle(BuildContext context) async {
    if (index != 0) {
      onReturnToFirstTab();
      return;
    }

    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          AppText.of(context).signOutTitle,
          style: AppTypography.textTheme.titleLarge,
        ),
        content: Text(
          AppText.of(context).signOutBody,
          style: AppTypography.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppText.of(context).staySignedIn),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              AppText.of(context).signOut,
              style: const TextStyle(color: AppColors.alert),
            ),
          ),
        ],
      ),
    );

    if (leave != true || !context.mounted) return;

    // Clear the shift as well as the session: leaving the account behind with
    // a half-finished day attached would greet the next person with someone
    // else's queue.
    final services = AppServices.of(context);
    services.duty.resetShift();
    services.queue.reset();
    services.equipment.reset();
    AppScope.read(context).end();

    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handle(context);
      },
      child: child,
    );
  }
}
