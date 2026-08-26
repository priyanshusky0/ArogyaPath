import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/service_category.dart';
import '../../../l10n/app_localizations.dart';

/// A service category rendered as a small tinted chip.
class ServiceChip extends StatelessWidget {
  const ServiceChip({
    super.key,
    required this.category,
    this.selected = false,
    this.onTap,
    this.compact = false,
  });

  final ServiceCategory category;
  final bool selected;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    // Filters read as one set of controls, not twelve competing colours.
    // Selection is what carries colour here, never the category itself.
    final Color foreground = selected ? Colors.white : AppColors.textSecondary;

    final chip = AnimatedContainer(
      duration: AppMotion.fast,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : AppSpacing.sm,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: selected ? AppColors.navy : AppColors.surface,
        borderRadius: AppRadius.chip,
        border: Border.all(color: selected ? AppColors.navy : AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: compact ? 12 : 13, color: foreground),
          const SizedBox(width: 5),
          Text(
            category.label(AppText.of(context)),
            style: AppTypography.textTheme.labelMedium!.copyWith(
              fontSize: compact ? 11 : 12,
              color: foreground,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return chip;
    return GestureDetector(onTap: onTap, child: chip);
  }
}

/// A neutral chip for facts that are not service categories — free, doctor on
/// board, confidential.
class FactChip extends StatelessWidget {
  const FactChip({
    super.key,
    required this.label,
    required this.icon,
    this.color,
  });

  final String label;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: (color ?? AppColors.navySoft).withValues(alpha: 0.08),
        borderRadius: AppRadius.chip,
        border: Border.all(
          color: (color ?? AppColors.navySoft).withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color ?? AppColors.navySoft),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTypography.textTheme.labelMedium!.copyWith(
              fontSize: 11,
              color: color ?? AppColors.navySoft,
            ),
          ),
        ],
      ),
    );
  }
}
