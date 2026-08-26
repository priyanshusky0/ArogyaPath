import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/healthcare_van.dart';
import '../../../data/models/van_service.dart';
import '../../../app/app_services.dart';
import '../../../l10n/app_localizations.dart';

/// What appears when a marker is tapped: enough to decide whether to walk
/// there, and one button to see everything else.
class VanPreviewCard extends StatelessWidget {
  const VanPreviewCard({
    super.key,
    required this.van,
    required this.onOpen,
    required this.onClose,
  });

  final HealthcareVan van;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final loc = AppServices.of(context).location;
    final double km = van.distanceKmFrom(loc.latitude, loc.longitude);

    return TweenAnimationBuilder<double>(
      key: ValueKey(van.id),
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.base,
      curve: AppMotion.emphasised,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 16),
          child: child,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpen,
          borderRadius: AppRadius.card,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.card,
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.raised,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            van.name,
                            style: AppTypography.textTheme.titleLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            van.landmark,
                            style: AppTypography.textTheme.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: onClose,
                      behavior: HitTestBehavior.opaque,
                      child: const Padding(
                        padding: EdgeInsets.only(left: AppSpacing.xs),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    _Stat(
                      icon: Icons.circle,
                      iconSize: 8,
                      colour: van.status.color,
                      label: van.status.label(AppText.of(context)),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _Stat(
                      icon: Icons.near_me_rounded,
                      colour: AppColors.textSecondary,
                      label: km < 1
                          ? '${(km * 1000).round()} m'
                          : '${km.toStringAsFixed(1)} km',
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Flexible(
                      child: _Stat(
                        icon: Icons.schedule_rounded,
                        colour: AppColors.textSecondary,
                        label: 'to ${VanService.formatTime(van.serviceEnd)}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${van.services.length} services today',
                        style: AppTypography.textTheme.labelMedium!.copyWith(
                          color: AppColors.tealDeep,
                        ),
                      ),
                    ),
                    Text(
                      'View details',
                      style: AppTypography.textTheme.labelMedium!.copyWith(
                        color: AppColors.tealDeep,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 17,
                      color: AppColors.tealDeep,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.colour,
    required this.label,
    this.iconSize = 13,
  });

  final IconData icon;
  final Color colour;
  final String label;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: colour),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: AppTypography.textTheme.bodySmall!.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
