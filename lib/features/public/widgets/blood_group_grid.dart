import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/blood_bank.dart';
import '../../../l10n/app_localizations.dart';

/// The eight groups, four to a row.
///
/// The labels are set in the mono face for the same reason van IDs and queue
/// tokens are: `B+` is a value someone is matching against a hospital card,
/// character for character, not a word they are reading.
class BloodGroupGrid extends StatelessWidget {
  const BloodGroupGrid({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final BloodGroup? selected;
  final ValueChanged<BloodGroup> onChanged;

  static const int _perRow = 4;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width =
            (constraints.maxWidth - AppSpacing.xs * (_perRow - 1)) / _perRow;

        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final group in BloodGroup.values)
              SizedBox(
                width: width,
                child: _GroupTile(
                  group: group,
                  selected: group == selected,
                  onTap: () => onChanged(group),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({
    required this.group,
    required this.selected,
    required this.onTap,
  });

  final BloodGroup group;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: group.spoken(AppText.of(context)),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.blood, AppColors.bloodDeep],
                  )
                : null,
            color: selected ? null : AppColors.surfaceMuted,
            borderRadius: AppRadius.field,
            border: Border.all(
              color: selected ? Colors.transparent : AppColors.border,
            ),
            boxShadow: selected ? AppShadows.button(AppColors.blood) : null,
          ),
          child: Text(
            group.label,
            style: AppTypography.dataLarge.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// A read-only group marker, for listing the groups compatible with a
/// selection without offering them as choices.
class BloodGroupBadge extends StatelessWidget {
  const BloodGroupBadge({
    super.key,
    required this.group,
    this.color = AppColors.blood,
  });

  final BloodGroup group;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: group.spoken(AppText.of(context)),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: AppRadius.chip,
          border: Border.all(color: color.withValues(alpha: 0.24)),
        ),
        child: Text(
          group.label,
          style: AppTypography.dataMedium.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
