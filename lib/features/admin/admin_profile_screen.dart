import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/models/auth_session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_feedback.dart';

/// The admin's own account, and the network settings that belong to it.
class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  void _signOut(BuildContext context) {
    AppScope.read(context).end();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final AuthSession? session = AppScope.of(context).session;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.lg,
            AppSpacing.gutter,
            AppSpacing.xxl,
          ),
          children: [
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    session?.initials ?? 'A',
                    style: AppTypography.textTheme.headlineMedium!.copyWith(
                      color: AppColors.navy,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session?.displayName ?? 'Administrator',
                        style: AppTypography.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${session?.designation ?? 'Admin'}, '
                        '${session?.organisation ?? 'ArogyaPath'}',
                        style: AppTypography.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            _Group(
              children: [
                _Row(
                  icon: Icons.route_rounded,
                  label: 'Routes and schedules',
                  onTap: () => AppFeedback.info(
                    context,
                    'Route editing arrives with the backend. Routes are '
                    'read-only in this build.',
                  ),
                ),
                _Row(
                  icon: Icons.medical_information_rounded,
                  label: 'Service catalogue',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.todaysServices),
                ),
                _Row(
                  icon: Icons.badge_rounded,
                  label: 'Operators',
                  onTap: () => AppFeedback.info(
                    context,
                    'Operator accounts are issued by ArogyaPath while the '
                    'backend is being built.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            _Group(
              children: [
                _Row(
                  icon: Icons.phone_iphone_rounded,
                  label: 'See the public app',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.publicHome),
                ),
                _Row(
                  icon: Icons.alternate_email_rounded,
                  label: 'Account email',
                  trailing: session?.identifier,
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Sign out',
              icon: Icons.logout_rounded,
              variant: AppButtonVariant.outline,
              onPressed: () => _signOut(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1)
              const Padding(
                padding: EdgeInsets.only(left: 56),
                child: Divider(height: 1, color: AppColors.divider),
              ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.navySoft),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(label, style: AppTypography.textTheme.titleMedium),
            ),
            if (trailing != null)
              Flexible(
                child: Text(
                  trailing!,
                  style: AppTypography.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textTertiary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
