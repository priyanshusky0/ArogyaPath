import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';

/// The AIIMS lockup at the top of the blood bank.
///
/// A partner's mark earns its own colour and its own space: the seal sits on
/// white inside a navy-washed card rather than being tinted to the brand
/// teal, because the whole point of showing it is that this is somebody
/// else's guarantee, not ours. It is what makes a stranger believe the unit
/// count below it.
class AiimsPartnerCard extends StatelessWidget {
  const AiimsPartnerCard({super.key, this.compact = false});

  /// Drops the explanatory line, for use above a confirmation slip where the
  /// reference number is the thing to read.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: AppColors.aiims.withValues(alpha: 0.035),
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.aiims.withValues(alpha: 0.14)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AiimsSeal(size: 54),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.bloodPartnerWith.toUpperCase(),
                  style: AppTypography.eyebrow.copyWith(
                    color: AppColors.aiims.withValues(alpha: 0.62),
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  t.bloodPartnerName,
                  style: AppTypography.textTheme.titleMedium!.copyWith(
                    color: AppColors.aiims,
                    height: 1.25,
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 5),
                  Text(
                    t.bloodPartnerNote,
                    style: AppTypography.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The AIIMS seal on a white disc, sized for wherever it is standing.
class AiimsSeal extends StatelessWidget {
  const AiimsSeal({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: AppText.of(context).bloodPartnerName,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.09),
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.aiims.withValues(alpha: 0.12)),
        ),
        child: Image.asset(
          AppAssets.aiimsSeal,
          fit: BoxFit.contain,
          // The emblem is line art at small sizes; letting it filter down
          // keeps the motto ring from breaking into speckles.
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}
