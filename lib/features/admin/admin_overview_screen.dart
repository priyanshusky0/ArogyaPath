import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../../core/models/auth_session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/healthcare_van.dart';
import '../../data/models/van_service.dart';
import '../../l10n/app_localizations.dart';

/// The organisation's view of its network.
///
/// The admin's job in the proposal is oversight: which vans are out, where
/// they are, and whether what the public sees is correct. This screen answers
/// the first two at a glance.
class AdminOverviewScreen extends StatefulWidget {
  const AdminOverviewScreen({super.key, this.onOpenTab});

  final ValueChanged<int>? onOpenTab;

  @override
  State<AdminOverviewScreen> createState() => _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends State<AdminOverviewScreen> {
  late Future<List<HealthcareVan>> _future;

  @override
  void initState() {
    super.initState();
    _future = AppServices.of(context).vans.allVans();
  }

  @override
  Widget build(BuildContext context) {
    final AuthSession? session = AppScope.of(context).session;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<HealthcareVan>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.gutter),
                child: VanCardSkeleton(count: 3),
              );
            }
            final vans = snapshot.data ?? const <HealthcareVan>[];
            final live = vans.where((v) => v.isLive).toList();
            final orgs = vans.map((v) => v.organisation).toSet();
            final cities = vans.map((v) => v.city).toSet();

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.sm,
                AppSpacing.gutter,
                AppSpacing.xxl,
              ),
              children: [
                _Header(session: session),
                const SizedBox(height: AppSpacing.lg),

                _StatRow(
                  stats: [
                    ('${live.length}', 'Vans out now'),
                    ('${vans.length}', 'Vans total'),
                    ('${orgs.length}', 'Organisations'),
                    ('${cities.length}', 'Cities'),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                _SectionHeading(
                  'Out on the road',
                  actionLabel: 'All vans',
                  onAction: () => widget.onOpenTab?.call(1),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (live.isEmpty)
                  const EmptyState(
                    icon: Icons.local_shipping_outlined,
                    title: 'No vans running',
                    message: 'Nothing is on the road right now.',
                  )
                else
                  for (final van in live.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: _LiveVanRow(van: van),
                    ),

                const SizedBox(height: AppSpacing.xl),
                const _SectionHeading('Needs attention'),
                const SizedBox(height: AppSpacing.sm),
                _AttentionList(vans: vans),
              ],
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
                session?.organisation ?? 'ArogyaPath',
                style: AppTypography.textTheme.displayMedium!.copyWith(
                  fontSize: 25,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                'Your network today',
                style: AppTypography.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            session?.initials ?? 'A',
            style: AppTypography.textTheme.titleLarge!.copyWith(
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }
}

/// Four numbers, two rows. Enough to know whether today is going well.
class _StatRow extends StatelessWidget {
  const _StatRow({required this.stats});

  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double tile = (constraints.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (value, label) in stats)
              SizedBox(
                width: tile,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.card,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        style: AppTypography.textTheme.displayMedium!.copyWith(
                          fontSize: 26,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(label, style: AppTypography.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _LiveVanRow extends StatelessWidget {
  const _LiveVanRow({required this.van});

  final HealthcareVan van;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: van.status.color.withValues(alpha: 0.10),
              borderRadius: AppRadius.iconTile,
            ),
            child: Icon(
              Icons.local_shipping_rounded,
              size: 19,
              color: van.status.color,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  van.id,
                  style: AppTypography.dataLarge.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 1),
                Text(
                  '${van.area}, ${van.city}',
                  style: AppTypography.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                van.status.shortLabel(AppText.of(context)),
                style: AppTypography.textTheme.labelMedium!.copyWith(
                  fontSize: 11.5,
                  color: van.status.color,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                'to ${VanService.formatTime(van.serviceEnd)}',
                style: AppTypography.textTheme.bodySmall!.copyWith(
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Vans that are not running, and vans at capacity. These are the two things
/// an admin can actually do something about today.
class _AttentionList extends StatelessWidget {
  const _AttentionList({required this.vans});

  final List<HealthcareVan> vans;

  @override
  Widget build(BuildContext context) {
    final offDuty = vans.where((v) => v.status == VanStatus.offDuty).toList();
    final full = vans.where((v) => v.slotsLeft == 0).toList();

    if (offDuty.isEmpty && full.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.liveSurface,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.live.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              size: 19,
              color: AppColors.live,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Every van is running as scheduled.',
                style: AppTypography.textTheme.titleMedium!.copyWith(
                  color: AppColors.live,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final van in offDuty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: _AttentionRow(
              icon: Icons.pause_circle_outline_rounded,
              colour: AppColors.warn,
              title: '${van.id} is not running today',
              detail: '${van.organisation}, ${van.city}',
            ),
          ),
        for (final van in full)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: _AttentionRow(
              icon: Icons.groups_rounded,
              colour: AppColors.alert,
              title: '${van.id} has reached capacity',
              detail: '${van.patientsServed} seen in ${van.area}',
            ),
          ),
      ],
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
    required this.icon,
    required this.colour,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final Color colour;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: colour),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.textTheme.titleMedium),
                const SizedBox(height: 1),
                Text(detail, style: AppTypography.textTheme.bodySmall),
              ],
            ),
          ),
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
