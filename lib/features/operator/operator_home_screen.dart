import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../../core/models/auth_session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/healthcare_van.dart';
import '../../data/models/route_stop.dart';
import '../../data/models/van_service.dart';
import '../../data/stores/duty_store.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/readiness_sheet.dart';
import 'widgets/staff_avatar.dart';

/// The operator's shift screen.
///
/// One decision dominates it: are you on duty. Everything else on the page is
/// a consequence of that answer, because while duty is on the van is being
/// broadcast to the public app, and while it is off the van is invisible.
class OperatorHomeScreen extends StatefulWidget {
  const OperatorHomeScreen({super.key, this.onOpenTab});

  final ValueChanged<int>? onOpenTab;

  @override
  State<OperatorHomeScreen> createState() => _OperatorHomeScreenState();
}

class _OperatorHomeScreenState extends State<OperatorHomeScreen> {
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
    final AuthSession? session = AppScope.of(context).session;
    final duty = AppServices.of(context).duty;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<HealthcareVan?>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.gutter),
                child: VanCardSkeleton(count: 3),
              );
            }
            final van = snapshot.data;
            if (van == null) {
              return EmptyState(
                icon: Icons.local_shipping_outlined,
                title: AppText.of(context).noVanAssigned,
                message: AppText.of(context).noVanAssignedBlurb,
              );
            }

            duty.setRouteLength(van.stops.length);

            return ListenableBuilder(
              listenable: duty,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.sm,
                  AppSpacing.gutter,
                  AppSpacing.xxl,
                ),
                children: [
                  _Header(session: session),
                  const SizedBox(height: AppSpacing.lg),
                  _DutyCard(duty: duty, van: van),
                  const SizedBox(height: AppSpacing.xl),

                  // Where the van is, then what the shift looks like. The
                  // assignment is reference read once in the morning, so it
                  // goes last rather than sitting above the working surface.
                  _SectionHeading(
                    AppText.of(context).whereYouAre,
                    actionLabel: AppText.of(context).fullRoute,
                    onAction: () => widget.onOpenTab?.call(1),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _CurrentStopCard(van: van, duty: duty),
                  const SizedBox(height: AppSpacing.xl),

                  _SectionHeading(AppText.of(context).yourShift),
                  const SizedBox(height: AppSpacing.sm),
                  _Modules(onOpenTab: widget.onOpenTab, duty: duty, van: van),
                  const SizedBox(height: AppSpacing.xl),

                  _SectionHeading(AppText.of(context).todaysAssignment),
                  const SizedBox(height: AppSpacing.sm),
                  _AssignmentCard(van: van),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.session});

  final AuthSession? session;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session?.displayName ?? 'Operator',
                style: AppTypography.textTheme.displayMedium!.copyWith(
                  fontSize: 25,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                session?.organisation ?? 'ArogyaPath',
                style: AppTypography.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        // Photo only, no sign out. Whoever is on the van should be
        // identifiable at a glance; signing out lives on the Me tab where it
        // cannot be hit by accident mid-shift.
        StaffAvatar(session: session, size: 46),
      ],
    );
  }
}

/// The one card that carries colour, and the only control that matters.
class _DutyCard extends StatelessWidget {
  const _DutyCard({required this.duty, required this.van});

  final DutyStore duty;
  final HealthcareVan van;

  @override
  Widget build(BuildContext context) {
    final bool on = duty.onDuty;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: on ? AppColors.navy : AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: on ? AppColors.navy : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _LiveDot(on: on),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  on ? AppText.of(context).onDuty : AppText.of(context).offDuty,
                  style: AppTypography.textTheme.titleLarge!.copyWith(
                    fontSize: 17,
                    color: on ? Colors.white : AppColors.ink,
                  ),
                ),
              ),
              if (on)
                Text(
                  duty.elapsedLabel,
                  style: AppTypography.dataLarge.copyWith(
                    fontSize: 13,
                    color: AppColors.tealLight,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            on
                ? AppText.of(context).sharingLocation
                : AppText.of(context).notSharingLocation,
            style: AppTypography.textTheme.bodyMedium!.copyWith(
              color: on
                  ? Colors.white.withValues(alpha: 0.76)
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: on
                ? AppText.of(context).endDuty
                : AppText.of(context).startDuty,
            icon: on ? Icons.stop_circle_outlined : Icons.play_arrow_rounded,
            // Red once the shift is running: ending duty takes the van off
            // the public map, so the one control that does it should not look
            // like every other button on the screen.
            variant: on ? AppButtonVariant.danger : AppButtonVariant.accent,
            onPressed: () {
              if (on) {
                // Not an instant stop. Ending a shift means closing the
                // service list and filing the day's report, so this opens
                // that screen rather than pulling the van off the map on a
                // single tap.
                HapticFeedback.selectionClick();
                Navigator.of(context).pushNamed(AppRoutes.operatorEndDuty);
              } else {
                // Confirm what is actually on board before going live.
                ReadinessSheet.show(context, duty: duty);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _LiveDot extends StatelessWidget {
  const _LiveDot({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        color: on ? AppColors.live : AppColors.textTertiary,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({required this.van});

  final HealthcareVan van;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: 0.09),
                  borderRadius: AppRadius.iconTile,
                ),
                child: const Icon(
                  Icons.local_shipping_rounded,
                  size: 21,
                  color: AppColors.tealDeep,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      van.name,
                      style: AppTypography.textTheme.titleLarge!.copyWith(
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(van.registration, style: AppTypography.dataMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: AppSpacing.sm + 2),
          _Line(label: 'Route', value: van.routeName),
          _Line(
            label: 'Shift',
            value:
                '${VanService.formatTime(van.serviceStart)} to '
                '${VanService.formatTime(van.serviceEnd)}',
          ),
          _Line(label: 'Stops', value: '${van.stops.length} today'),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 62,
            child: Text(label, style: AppTypography.textTheme.bodySmall),
          ),
          Expanded(
            child: Text(value, style: AppTypography.textTheme.titleMedium),
          ),
        ],
      ),
    );
  }
}

class _CurrentStopCard extends StatelessWidget {
  const _CurrentStopCard({required this.van, required this.duty});

  final HealthcareVan van;
  final DutyStore duty;

  @override
  Widget build(BuildContext context) {
    final int index = duty.currentStopIndex.clamp(0, van.stops.length - 1);
    final RouteStop stop = van.stops[index];
    final bool hasNext = index < van.stops.length - 1;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.place_rounded, size: 18, color: AppColors.teal),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  stop.name,
                  style: AppTypography.textTheme.titleLarge!.copyWith(
                    fontSize: 15.5,
                  ),
                ),
              ),
              Text(
                'Stop ${index + 1} of ${van.stops.length}',
                style: AppTypography.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Text(
              '${stop.area}, until '
              '${VanService.formatTime(stop.departureTime)}',
              style: AppTypography.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: hasNext ? 'Move to next stop' : 'Last stop of the day',
            icon: Icons.arrow_forward_rounded,
            size: AppButtonSize.medium,
            variant: AppButtonVariant.outline,
            onPressed: duty.onDuty && hasNext
                ? () {
                    HapticFeedback.selectionClick();
                    duty.nextStop();
                  }
                : null,
          ),
          if (!duty.onDuty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Start duty to update your position.',
              style: AppTypography.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title, {this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTypography.textTheme.titleLarge!.copyWith(fontSize: 17),
          ),
        ),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Text(
                  actionLabel!,
                  style: AppTypography.textTheme.labelMedium!.copyWith(
                    color: AppColors.tealDeep,
                    fontSize: 13,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 17,
                  color: AppColors.tealDeep,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The shift, read out rather than listed.
///
/// These are not menu items. An operator already knows what a queue is; what
/// they cannot know without looking is that three people are in it. So each
/// tile leads with its live value in the data face, and the label sits under
/// it. Six of them read as an instrument cluster, which is the right metaphor
/// for a screen used at arm's length on a moving van.
///
/// The index on each tile is not decoration: the workflow really is a
/// sequence, from setting up services to closing the day.
class _Modules extends StatelessWidget {
  const _Modules({
    required this.onOpenTab,
    required this.duty,
    required this.van,
  });

  final ValueChanged<int>? onOpenTab;
  final DutyStore duty;
  final HealthcareVan van;

  @override
  Widget build(BuildContext context) {
    final services = AppServices.of(context);
    final queue = services.queue;
    final equipment = services.equipment;
    final bool live = duty.onDuty;

    return ListenableBuilder(
      listenable: Listenable.merge([queue, equipment]),
      builder: (context, _) {
        final int running = van.services
            .where((s) => !duty.isServicePaused(s.id))
            .length;
        final int flagged = equipment.needsAttentionCount;

        final tiles = <Widget>[
          _ReadOut(
            index: 1,
            value: '$running',
            label: AppText.of(context).tileServices,
            icon: Icons.medical_services_outlined,
            flagged: duty.hasUnpublishedChanges,
            enabled: true,
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.operatorServices),
          ),
          _ReadOut(
            index: 2,
            value: '$flagged',
            label: AppText.of(context).tileFlagged,
            icon: Icons.monitor_heart_outlined,
            flagged: flagged > 0,
            enabled: true,
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.operatorEquipment),
          ),
          _ReadOut(
            index: 3,
            value: live ? queue.nextToken : null,
            label: AppText.of(context).tileNextToken,
            icon: Icons.person_add_alt_outlined,
            enabled: live,
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.operatorRegister),
          ),
          _ReadOut(
            index: 4,
            value: live ? '${queue.waitingCount}' : null,
            label: AppText.of(context).tileWaiting,
            icon: Icons.groups_outlined,
            flagged: queue.emergencyCount > 0,
            enabled: live,
            onTap: () => onOpenTab?.call(2),
          ),
          _ReadOut(
            index: 5,
            value: live
                ? '${duty.currentStopIndex + 1}/${duty.stopCount}'
                : null,
            label: AppText.of(context).tileStops,
            icon: Icons.my_location_outlined,
            flagged: duty.isRoutePaused,
            enabled: live,
            onTap: () => onOpenTab?.call(1),
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Said once, above the cluster, rather than repeated on every
            // tile that happens to be waiting on the same thing.
            if (!live) ...[
              Text(
                AppText.of(context).startDutyFirst,
                style: AppTypography.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: AppSpacing.xs,
              mainAxisSpacing: AppSpacing.xs,
              childAspectRatio: 1.0,
              children: tiles,
            ),
          ],
        );
      },
    );
  }
}

/// One instrument: a value, what it counts, and its place in the shift.
class _ReadOut extends StatelessWidget {
  const _ReadOut({
    required this.index,
    required this.value,
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.flagged = false,
  });

  final int index;

  /// Null while there is nothing to report, which reads as a dash.
  final String? value;

  final String label;
  final IconData icon;
  final bool enabled;
  final bool flagged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color valueInk = !enabled
        ? AppColors.borderStrong
        : flagged
        ? AppColors.warn
        : AppColors.ink;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                onTap();
              }
            : null,
        borderRadius: AppRadius.card,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Index and icon share the top line so the label below gets a
              // clean single line. A wrapped label leaves its icon stranded
              // against the first word.
              Row(
                children: [
                  Text(
                    '$index',
                    style: const TextStyle(
                      fontFamily: AppTypography.data,
                      fontSize: 10,
                      height: 1,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(
                    icon,
                    size: 13,
                    color: enabled
                        ? AppColors.textTertiary
                        : AppColors.borderStrong,
                  ),
                  const Spacer(),
                  // A dot only when there is something to say. A row of
                  // green ticks would be five things to read instead of none.
                  if (flagged && enabled)
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.warn,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value ?? '—',
                  style: TextStyle(
                    fontFamily: AppTypography.data,
                    fontSize: 26,
                    height: 1.05,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                    color: valueInk,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTypography.textTheme.bodySmall!.copyWith(
                  fontSize: 11,
                  height: 1.2,
                  color: enabled
                      ? AppColors.textTertiary
                      : AppColors.borderStrong,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
