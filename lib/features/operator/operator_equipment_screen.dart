import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_feedback.dart';
import '../../core/widgets/app_page_scaffold.dart';
import '../../data/models/equipment_item.dart';
import '../../data/stores/equipment_store.dart';

/// What the van is carrying and what state it is in.
///
/// Four states rather than a tick box, because "we have it" and "we have two
/// left" send the van to very different places. What is marked here is what
/// the organisation sees when it decides where to send stock next.
class OperatorEquipmentScreen extends StatelessWidget {
  const OperatorEquipmentScreen({super.key});

  static Color statusColour(EquipmentStatus status) => switch (status) {
    EquipmentStatus.available => AppColors.live,
    EquipmentStatus.lowStock => AppColors.warn,
    EquipmentStatus.notAvailable => AppColors.alert,
    EquipmentStatus.underMaintenance => AppColors.info,
  };

  static Color statusSurface(EquipmentStatus status) => switch (status) {
    EquipmentStatus.available => AppColors.liveSurface,
    EquipmentStatus.lowStock => AppColors.warnSurface,
    EquipmentStatus.notAvailable => AppColors.alertSurface,
    EquipmentStatus.underMaintenance => AppColors.infoSurface,
  };

  static IconData statusIcon(EquipmentStatus status) => switch (status) {
    EquipmentStatus.available => Icons.check_circle_rounded,
    EquipmentStatus.lowStock => Icons.error_rounded,
    EquipmentStatus.notAvailable => Icons.cancel_rounded,
    EquipmentStatus.underMaintenance => Icons.build_circle_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final equipment = AppServices.of(context).equipment;

    return ListenableBuilder(
      listenable: equipment,
      builder: (context, _) => AppPageScaffold(
        title: 'Equipment status',
        subtitle: 'Mark what is on board and what needs attention.',
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.md,
              AppSpacing.gutter,
              AppSpacing.xxl,
            ),
            sliver: SliverList.list(
              children: [
                _Summary(store: equipment),
                for (final group in EquipmentGroup.values) ...[
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.lg,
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
                  for (final item in equipment.byGroup(group))
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: _EquipmentRow(
                        item: item,
                        onPick: (status) =>
                            equipment.setStatus(item.id, status),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
        bottomBar: _SaveBar(store: equipment),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.store});

  final EquipmentStore store;

  @override
  Widget build(BuildContext context) {
    final int attention = store.needsAttentionCount;
    final bool allGood = attention == 0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: allGood ? AppColors.liveSurface : AppColors.warnSurface,
        borderRadius: AppRadius.card,
      ),
      child: Row(
        children: [
          Icon(
            allGood ? Icons.verified_rounded : Icons.error_outline_rounded,
            size: 22,
            color: allGood ? AppColors.live : AppColors.warn,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  allGood
                      ? 'Everything on board'
                      : '$attention ${attention == 1 ? "item needs" : "items need"} attention',
                  style: AppTypography.textTheme.titleMedium,
                ),
                const SizedBox(height: 1),
                Text(
                  store.savedAt == null
                      ? 'Not confirmed yet today.'
                      : 'Confirmed at ${TimeOfDay.fromDateTime(store.savedAt!).format(context)}.',
                  style: AppTypography.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EquipmentRow extends StatelessWidget {
  const _EquipmentRow({required this.item, required this.onPick});

  final EquipmentItem item;
  final ValueChanged<EquipmentStatus> onPick;

  Future<void> _pick(BuildContext context) async {
    final chosen = await showModalBottomSheet<EquipmentStatus>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.lg,
                AppSpacing.gutter,
                AppSpacing.sm,
              ),
              child: Text(item.name, style: AppTypography.textTheme.titleLarge),
            ),
            for (final status in EquipmentStatus.values)
              ListTile(
                leading: Icon(
                  OperatorEquipmentScreen.statusIcon(status),
                  color: OperatorEquipmentScreen.statusColour(status),
                ),
                title: Text(
                  status.label,
                  style: AppTypography.textTheme.titleMedium,
                ),
                trailing: item.status == status
                    ? const Icon(Icons.check_rounded, color: AppColors.teal)
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(status),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
    if (chosen != null) {
      HapticFeedback.selectionClick();
      onPick(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colour = OperatorEquipmentScreen.statusColour(item.status);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _pick(context),
        borderRadius: AppRadius.card,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(
                OperatorEquipmentScreen.statusIcon(item.status),
                size: 20,
                color: colour,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  item.name,
                  style: AppTypography.textTheme.titleMedium,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs + 2,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: OperatorEquipmentScreen.statusSurface(item.status),
                  borderRadius: AppRadius.chip,
                ),
                child: Text(
                  item.status.label,
                  style: AppTypography.textTheme.labelSmall!.copyWith(
                    color: colour,
                  ),
                ),
              ),
              const Icon(
                Icons.expand_more_rounded,
                size: 18,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.store});

  final EquipmentStore store;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.sm,
        AppSpacing.gutter,
        AppSpacing.sm + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: AppButton(
        label: store.hasUnsavedChanges ? 'Save changes' : 'Saved',
        icon: store.hasUnsavedChanges
            ? Icons.save_rounded
            : Icons.check_circle_rounded,
        onPressed: !store.hasUnsavedChanges
            ? null
            : () {
                store.save();
                HapticFeedback.mediumImpact();
                AppFeedback.show(context, 'Equipment status updated.');
              },
      ),
    );
  }
}
