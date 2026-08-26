import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../app/app_services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';

/// Sign out, reachable from the staff home screens rather than buried in a
/// settings tab. It confirms first, because for an operator this also ends
/// the shift and stops the van being visible to the public.
class StaffSignOutButton extends StatelessWidget {
  const StaffSignOutButton({super.key, this.endDutyFirst = false});

  /// True for operators, whose duty must stop before the session does.
  final bool endDutyFirst;

  Future<void> _confirm(BuildContext context) async {
    final bool? go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
        title: Text('Sign out?', style: AppTypography.textTheme.titleLarge),
        content: Text(
          endDutyFirst
              ? 'This ends your duty and stops sharing the van location.'
              : 'You will need your email and password to sign back in.',
          style: AppTypography.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Stay',
              style: AppTypography.textTheme.labelLarge!.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Sign out',
              style: AppTypography.textTheme.labelLarge!.copyWith(
                color: AppColors.alert,
              ),
            ),
          ),
        ],
      ),
    );

    if (go != true || !context.mounted) return;
    if (endDutyFirst) AppServices.of(context).duty.endDuty();
    AppScope.read(context).end();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Sign out',
      child: GestureDetector(
        onTap: () => _confirm(context),
        child: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.logout_rounded,
            size: 19,
            color: AppColors.navySoft,
          ),
        ),
      ),
    );
  }
}
