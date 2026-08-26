import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_page_scaffold.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/healthcare_van.dart';
import '../../data/models/route_stop.dart';
import '../../data/models/van_service.dart';
import '../../data/stores/duty_store.dart';

/// Today's route, and the one thing the operator does with it: say which
/// stop the van is at. That position is what the public app draws on the map.
class OperatorRouteScreen extends StatefulWidget {
  const OperatorRouteScreen({super.key});

  @override
  State<OperatorRouteScreen> createState() => _OperatorRouteScreenState();
}

class _OperatorRouteScreenState extends State<OperatorRouteScreen> {
  late Future<HealthcareVan?> _future;

  @override
  void initState() {
    super.initState();
    final session = AppScope.read(context).session;
    _future = AppServices.of(
      context,
    ).vans.vanById(session?.assignedVanId ?? 'DL-MHV-014');
  }

  @override
  Widget build(BuildContext context) {
    final duty = AppServices.of(context).duty;

    return AppPageScaffold(
      showBack: false,
      title: 'Today\'s route',
      subtitle: 'Tap a stop to set where the van is now.',
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md,
            AppSpacing.gutter,
            AppSpacing.xxl,
          ),
          sliver: FutureBuilder<HealthcareVan?>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SliverToBoxAdapter(child: VanCardSkeleton());
              }
              final van = snapshot.data;
              if (van == null) {
                return const SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.route_outlined,
                    title: 'No route today',
                    message: 'You have not been rostered on a van.',
                  ),
                );
              }

              duty.setRouteLength(van.stops.length);

              return SliverToBoxAdapter(
                child: ListenableBuilder(
                  listenable: duty,
                  builder: (context, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!duty.onDuty) ...[
                        const _OffDutyNote(),
                        const SizedBox(height: AppSpacing.md),
                      ] else ...[
                        _LiveControls(duty: duty),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Text(
                        van.routeName,
                        style: AppTypography.textTheme.titleLarge!.copyWith(
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.card,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            for (var i = 0; i < van.stops.length; i++)
                              _StopRow(
                                stop: van.stops[i],
                                index: i,
                                isCurrent: i == duty.currentStopIndex,
                                isPast: i < duty.currentStopIndex,
                                isLast: i == van.stops.length - 1,
                                enabled: duty.onDuty,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  duty.goToStop(i);
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Live location controls for the shift.
///
/// Pausing is not the same as ending: a van held at a stop is still somewhere
/// useful and stays on the public map, whereas an ended route takes it off.
/// Keeping those apart is what stops an operator disappearing from the map
/// just because they stopped for lunch.
class _LiveControls extends StatelessWidget {
  const _LiveControls({required this.duty});

  final DutyStore duty;

  @override
  Widget build(BuildContext context) {
    final ended = duty.isRouteEnded;
    final paused = duty.isRoutePaused;

    final (Color tint, Color ink, String state, IconData icon) = ended
        ? (
            AppColors.surfaceMuted,
            AppColors.textTertiary,
            'Route ended',
            Icons.flag_rounded,
          )
        : paused
        ? (
            AppColors.warnSurface,
            AppColors.warn,
            'Route paused',
            Icons.pause_circle_rounded,
          )
        : (
            AppColors.liveSurface,
            AppColors.live,
            'Sharing live location',
            Icons.gps_fixed_rounded,
          );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: tint, borderRadius: AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: ink),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  state,
                  style: AppTypography.textTheme.titleMedium!.copyWith(
                    color: ink,
                  ),
                ),
              ),
              Text(
                'Stop ${duty.currentStopIndex + 1} of ${duty.stopCount}',
                style: AppTypography.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            ended
                ? 'Your van is no longer shown to the public.'
                : paused
                ? 'Your van still shows at this stop, but is not moving.'
                : 'People nearby can see where this van is.',
            style: AppTypography.textTheme.bodySmall,
          ),
          if (!ended) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: paused ? 'Resume route' : 'Pause route',
                    icon: paused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    variant: AppButtonVariant.outline,
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      paused ? duty.resumeRoute() : duty.pauseRoute();
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppButton(
                    label: 'End route',
                    icon: Icons.flag_outlined,
                    variant: AppButtonVariant.outline,
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      duty.endRoute();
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

class _OffDutyNote extends StatelessWidget {
  const _OffDutyNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.warnSurface,
        borderRadius: AppRadius.field,
        border: Border.all(color: AppColors.warn.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 15,
            color: AppColors.warn,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'You are off duty. Start duty on the Duty tab to update the '
              'van position.',
              style: AppTypography.textTheme.bodySmall!.copyWith(
                color: AppColors.warn,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.stop,
    required this.index,
    required this.isCurrent,
    required this.isPast,
    required this.isLast,
    required this.enabled,
    required this.onTap,
  });

  final RouteStop stop;
  final int index;
  final bool isCurrent;
  final bool isPast;
  final bool isLast;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color colour = isCurrent
        ? AppColors.live
        : isPast
        ? AppColors.textTertiary
        : AppColors.navySoft;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 58,
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(
                  VanService.formatTime(stop.arrivalTime),
                  style: AppTypography.dataMedium.copyWith(
                    color: isCurrent ? AppColors.ink : AppColors.textTertiary,
                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
            Column(
              children: [
                Container(
                  width: isCurrent ? 14 : 11,
                  height: isCurrent ? 14 : 11,
                  decoration: BoxDecoration(
                    color: isCurrent || isPast ? colour : AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: colour, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: AppColors.divider,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            stop.name,
                            style: AppTypography.textTheme.titleMedium!
                                .copyWith(
                                  color: isPast
                                      ? AppColors.textTertiary
                                      : AppColors.textPrimary,
                                ),
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.live.withValues(alpha: 0.12),
                              borderRadius: AppRadius.chip,
                            ),
                            child: Text(
                              'Here now',
                              style: AppTypography.textTheme.labelMedium!
                                  .copyWith(
                                    fontSize: 10.5,
                                    color: AppColors.live,
                                  ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${stop.area}, until '
                      '${VanService.formatTime(stop.departureTime)}',
                      style: AppTypography.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
