import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/models/readiness_check.dart';
import '../../../data/stores/duty_store.dart';
import '../../../l10n/app_localizations.dart';

/// The medical readiness check, worked through before a shift can start.
///
/// Every line has to be confirmed, and there is no way past it. That is the
/// point: a van that reaches a stop without a nurse or without test kits has
/// wasted everyone's morning, and the only moment anyone reliably knows what
/// is on board is before pulling away.
class ReadinessSheet extends StatefulWidget {
  const ReadinessSheet({super.key, required this.duty});

  final DutyStore duty;

  /// Returns true when duty was started.
  static Future<bool?> show(BuildContext context, {required DutyStore duty}) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReadinessSheet(duty: duty),
    );
  }

  @override
  State<ReadinessSheet> createState() => _ReadinessSheetState();
}

class _ReadinessSheetState extends State<ReadinessSheet> {
  late final Set<String> _done = {
    for (final item in ReadinessItem.all)
      if (widget.duty.isReadinessChecked(item.id)) item.id,
  };

  bool get _allDone => _done.length == ReadinessItem.all.length;

  @override
  Widget build(BuildContext context) {
    final groups = ReadinessGroup.values;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.sheetTop,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderStrong,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.lg,
              AppSpacing.gutter,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppText.of(context).readinessTitle,
                  style: AppTypography.textTheme.headlineMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  AppText.of(context).readinessBlurb,
                  style: AppTypography.textTheme.bodyMedium,
                ),
              ],
            ),
          ),

          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                0,
                AppSpacing.gutter,
                AppSpacing.sm,
              ),
              children: [
                for (final group in groups) ...[
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.md,
                      bottom: AppSpacing.xs,
                    ),
                    child: Text(
                      group.label,
                      style: AppTypography.textTheme.labelMedium!.copyWith(
                        color: AppColors.textTertiary,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  for (final item in ReadinessItem.all.where(
                    (i) => i.group == group,
                  ))
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: _CheckRow(
                        label: item.label,
                        checked: _done.contains(item.id),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            if (!_done.remove(item.id)) _done.add(item.id);
                          });
                        },
                      ),
                    ),
                ],
              ],
            ),
          ),

          Container(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.md,
              AppSpacing.gutter,
              AppSpacing.md + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Column(
              children: [
                Text(
                  AppText.of(
                    context,
                  ).confirmedCount(_done.length, ReadinessItem.all.length),
                  style: AppTypography.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: AppText.of(context).startDuty,
                  icon: Icons.play_arrow_rounded,
                  variant: AppButtonVariant.accent,
                  onPressed: !_allDone
                      ? null
                      : () {
                          for (final item in ReadinessItem.all) {
                            if (!widget.duty.isReadinessChecked(item.id)) {
                              widget.duty.toggleReadiness(item.id);
                            }
                          }
                          widget.duty.startDuty();
                          HapticFeedback.mediumImpact();
                          Navigator.of(context).pop(true);
                        },
                ),
                if (!_allDone) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Confirm every line before starting duty.',
                    style: AppTypography.textTheme.bodySmall!.copyWith(
                      color: AppColors.warn,
                    ),
                    textAlign: TextAlign.center,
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

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.label,
    required this.checked,
    required this.onTap,
  });

  final String label;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: checked ? AppColors.liveSurface : AppColors.surface,
            borderRadius: AppRadius.card,
            border: Border.all(
              color: checked
                  ? AppColors.live.withValues(alpha: 0.3)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                checked
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: checked ? AppColors.live : AppColors.borderStrong,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.textTheme.titleMedium!.copyWith(
                    color: checked
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
