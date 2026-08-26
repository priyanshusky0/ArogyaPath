import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../../core/models/auth_session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_actions.dart';
import '../../core/widgets/app_button.dart';

/// Who is signed in, and the way out.
class OperatorProfileScreen extends StatelessWidget {
  const OperatorProfileScreen({super.key});

  void _signOut(BuildContext context) {
    final duty = AppServices.of(context).duty;
    duty.endDuty();
    AppScope.read(context).end();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final AuthSession? session = AppScope.of(context).session;
    final duty = AppServices.of(context).duty;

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
                    session?.initials ?? 'O',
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
                        session?.displayName ?? 'Operator',
                        style: AppTypography.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        session?.designation ?? 'Van operator',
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
                  icon: Icons.apartment_rounded,
                  label: 'Organisation',
                  value: session?.organisation ?? 'ArogyaPath',
                ),
                _Row(
                  icon: Icons.local_shipping_rounded,
                  label: 'Assigned van',
                  value: session?.assignedVanId ?? 'Not assigned',
                  mono: true,
                ),
                _Row(
                  icon: Icons.smartphone_rounded,
                  label: 'Mobile',
                  value: session?.identifier ?? 'Not set',
                  mono: true,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            ListenableBuilder(
              listenable: duty,
              builder: (context, _) => _Group(
                children: [
                  _Row(
                    icon: Icons.my_location_rounded,
                    label: 'Location sharing',
                    value: duty.sharingLocation ? 'On' : 'Off',
                    valueColour: duty.sharingLocation
                        ? AppColors.live
                        : AppColors.textTertiary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            _Group(
              children: [
                _Row(
                  icon: Icons.support_agent_rounded,
                  label: 'Coordinator',
                  value: 'Call 1075',
                  onTap: () => ExternalActions.dial(context, '1075'),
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
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Signing out ends your duty and stops location sharing.',
              textAlign: TextAlign.center,
              style: AppTypography.textTheme.bodySmall,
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
    required this.value,
    this.mono = false,
    this.valueColour,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool mono;
  final Color? valueColour;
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
            Text(
              value,
              style: mono
                  ? AppTypography.dataMedium.copyWith(
                      color: valueColour ?? AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    )
                  : AppTypography.textTheme.bodySmall!.copyWith(
                      color: valueColour ?? AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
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
