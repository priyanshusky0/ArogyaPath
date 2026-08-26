import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_routes.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_page_scaffold.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/queue_entry.dart';
import '../../data/stores/queue_store.dart';

/// Today's queue, and who the van is seeing right now.
///
/// The screen answers one question first, in the largest type on it: which
/// token to call. Everything else is the record of how the day went, which
/// the shift report is built from.
class OperatorQueueScreen extends StatelessWidget {
  const OperatorQueueScreen({super.key, this.showBack = false});

  final bool showBack;

  static Color statusColour(QueueStatus status) => switch (status) {
    QueueStatus.waiting => AppColors.info,
    QueueStatus.completed => AppColors.live,
    QueueStatus.noShow => AppColors.textTertiary,
    QueueStatus.emergency => AppColors.alert,
  };

  static IconData statusIcon(QueueStatus status) => switch (status) {
    QueueStatus.waiting => Icons.hourglass_top_rounded,
    QueueStatus.completed => Icons.check_circle_rounded,
    QueueStatus.noShow => Icons.cancel_rounded,
    QueueStatus.emergency => Icons.emergency_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final queue = AppServices.of(context).queue;
    final duty = AppServices.of(context).duty;

    return ListenableBuilder(
      listenable: Listenable.merge([queue, duty]),
      builder: (context, _) {
        final entries = queue.entries.reversed.toList();

        return AppPageScaffold(
          showBack: showBack,
          title: 'Today\'s queue',
          subtitle: 'Call the next token and record how it went.',
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.md,
                AppSpacing.gutter,
                AppSpacing.huge,
              ),
              sliver: SliverList.list(
                children: [
                  _NowServing(current: queue.current, store: queue),
                  const SizedBox(height: AppSpacing.md),
                  _Counts(store: queue),
                  const SizedBox(height: AppSpacing.lg),
                  if (entries.isEmpty)
                    EmptyState(
                      icon: Icons.people_outline_rounded,
                      title: 'Nobody registered yet',
                      message: duty.onDuty
                          ? 'Register the first patient to start the queue.'
                          : 'Start duty, then register patients as they arrive.',
                      // No action here on duty: the bar at the bottom of the
                      // screen already offers it, and two identical buttons
                      // on one screen just makes the reader check twice.
                    )
                  else ...[
                    Text(
                      'Everyone today',
                      style: AppTypography.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final entry in entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: _QueueRow(
                          entry: entry,
                          onPick: (status) =>
                              queue.setStatus(entry.token, status),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
          bottomBar: !duty.onDuty
              ? null
              : Container(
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
                    label: 'Register patient',
                    icon: Icons.person_add_alt_rounded,
                    variant: AppButtonVariant.accent,
                    onPressed: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.operatorRegister),
                  ),
                ),
        );
      },
    );
  }
}

class _NowServing extends StatelessWidget {
  const _NowServing({required this.current, required this.store});

  final QueueEntry? current;
  final QueueStore store;

  @override
  Widget build(BuildContext context) {
    final entry = current;
    final bool urgent = entry?.status == QueueStatus.emergency;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: entry == null
            ? AppColors.surfaceMuted
            : urgent
            ? AppColors.alertSurface
            : AppColors.liveSurface,
        borderRadius: AppRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                urgent ? 'Emergency, see now' : 'Now serving',
                style: AppTypography.textTheme.labelMedium!.copyWith(
                  color: urgent ? AppColors.alert : AppColors.tealDeep,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              if (entry != null)
                Text(
                  '${store.waitingCount} in queue',
                  style: AppTypography.textTheme.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (entry == null)
            Text(
              'Nobody waiting',
              style: AppTypography.textTheme.headlineMedium!.copyWith(
                color: AppColors.textTertiary,
              ),
            )
          else ...[
            Text(
              entry.token,
              style: AppTypography.textTheme.displaySmall!.copyWith(
                fontFamily: AppTypography.data,
                color: urgent ? AppColors.alert : AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${entry.name}, ${entry.personLine}',
              style: AppTypography.textTheme.titleMedium,
            ),
            Text(
              '${entry.serviceName} · ${entry.type.label}',
              style: AppTypography.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Completed',
                    icon: Icons.check_rounded,
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      store.setStatus(entry.token, QueueStatus.completed);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppButton(
                    label: 'No show',
                    variant: AppButtonVariant.outline,
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      store.setStatus(entry.token, QueueStatus.noShow);
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Counts extends StatelessWidget {
  const _Counts({required this.store});

  final QueueStore store;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Count(
          label: 'Registered',
          value: store.registeredCount,
          colour: AppColors.ink,
        ),
        _Count(
          label: 'Waiting',
          value: store.waitingCount,
          colour: AppColors.info,
        ),
        _Count(
          label: 'Completed',
          value: store.completedCount,
          colour: AppColors.live,
        ),
        _Count(
          label: 'No show',
          value: store.noShowCount,
          colour: AppColors.textTertiary,
        ),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.label,
    required this.value,
    required this.colour,
  });

  final String label;
  final int value;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: AppTypography.textTheme.headlineMedium!.copyWith(
              fontFamily: AppTypography.data,
              color: colour,
            ),
          ),
          Text(
            label,
            style: AppTypography.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({required this.entry, required this.onPick});

  final QueueEntry entry;
  final ValueChanged<QueueStatus> onPick;

  Future<void> _pick(BuildContext context) async {
    final chosen = await showModalBottomSheet<QueueStatus>(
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
              child: Text(
                '${entry.token} · ${entry.name}',
                style: AppTypography.textTheme.titleLarge,
              ),
            ),
            for (final status in QueueStatus.values)
              ListTile(
                leading: Icon(
                  OperatorQueueScreen.statusIcon(status),
                  color: OperatorQueueScreen.statusColour(status),
                ),
                title: Text(
                  status.label,
                  style: AppTypography.textTheme.titleMedium,
                ),
                trailing: entry.status == status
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
    final colour = OperatorQueueScreen.statusColour(entry.status);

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
              Container(
                width: 46,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: const BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: AppRadius.iconTile,
                ),
                child: Text(
                  entry.token,
                  style: AppTypography.textTheme.labelSmall!.copyWith(
                    fontFamily: AppTypography.data,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      style: AppTypography.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      entry.serviceName,
                      style: AppTypography.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                OperatorQueueScreen.statusIcon(entry.status),
                size: 18,
                color: colour,
              ),
              const SizedBox(width: 4),
              Text(
                entry.status.label,
                style: AppTypography.textTheme.labelSmall!.copyWith(
                  color: colour,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
