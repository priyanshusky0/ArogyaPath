import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../app/app_routes.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_actions.dart';
import '../../core/widgets/app_back_button.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_chips.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/healthcare_van.dart';
import '../../data/models/route_stop.dart';
import '../../data/models/service_category.dart';
import '../../data/models/van_service.dart';
import 'widgets/service_chip.dart';
import 'widgets/van_map_view.dart';
import '../../l10n/app_localizations.dart';

/// Everything about one van: where it is, what it treats today, where it goes
/// next, and who is on board.
class VanDetailScreen extends StatefulWidget {
  const VanDetailScreen({super.key, required this.vanId});

  final String vanId;

  @override
  State<VanDetailScreen> createState() => _VanDetailScreenState();
}

class _VanDetailScreenState extends State<VanDetailScreen> {
  late final Future<HealthcareVan?> _future = AppServices.of(
    context,
  ).vans.vanById(widget.vanId);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: FutureBuilder<HealthcareVan?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.teal),
            );
          }
          final van = snapshot.data;
          if (van == null) {
            return Center(
              child: EmptyState(
                icon: Icons.help_outline_rounded,
                title: 'Van not found',
                message: 'This van is no longer in the network.',
                action: AppButton(
                  label: 'Go back',
                  expand: false,
                  variant: AppButtonVariant.outline,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            );
          }
          return _Content(van: van);
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.van});

  final HealthcareVan van;

  @override
  Widget build(BuildContext context) {
    final loc = AppServices.of(context).location;
    final double km = van.distanceKmFrom(loc.latitude, loc.longitude);

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _MapHeader(van: van)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.lg,
                AppSpacing.gutter,
                120,
              ),
              sliver: SliverList.list(
                children: [
                  _Identity(van: van),
                  const SizedBox(height: AppSpacing.md),
                  _WhereCard(van: van, km: km),
                  const SizedBox(height: AppSpacing.xl),

                  _SectionTitle(
                    'Services today',
                    trailing: '${van.services.length}',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final service in van.services)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _ServiceRow(van: van, service: service),
                    ),

                  const SizedBox(height: AppSpacing.lg),
                  const _SectionTitle('Route & schedule'),
                  const SizedBox(height: AppSpacing.sm),
                  _RouteTimeline(van: van),

                  const SizedBox(height: AppSpacing.lg),
                  const _SectionTitle('On board'),
                  const SizedBox(height: AppSpacing.sm),
                  _OperatorCard(van: van),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + AppSpacing.xs,
          left: AppSpacing.sm,
          child: const AppBackButton(),
        ),
        Positioned(left: 0, right: 0, bottom: 0, child: _ActionBar(van: van)),
      ],
    );
  }
}

// ------------------------------------------------------------- map header
class _MapHeader extends StatelessWidget {
  const _MapHeader({required this.van});

  final HealthcareVan van;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: Stack(
        fit: StackFit.expand,
        children: [
          VanMapView(
            vans: [van],
            selectedVanId: van.id,
            centre: LatLng(van.latitude, van.longitude),
            zoom: 14.2,
            interactive: false,
            showUserLocation: false,
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [Color(0x40000000), Color(0x00000000)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- identity
class _Identity extends StatelessWidget {
  const _Identity({required this.van});

  final HealthcareVan van;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StatusPill(
              label: van.status.label(AppText.of(context)),
              color: van.status.color,
              live: van.isLive,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Updated ${van.lastUpdatedMinutesAgo} min ago',
              style: AppTypography.textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(van.name, style: AppTypography.textTheme.headlineLarge),
        const SizedBox(height: AppSpacing.xxs),
        Row(
          children: [
            Icon(
              van.organisationType.icon,
              size: 14,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                '${van.organisation} · ${van.organisationType.label}',
                style: AppTypography.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            FactChip(label: van.id, icon: Icons.tag_rounded),
            FactChip(
              label: van.registration,
              icon: Icons.directions_car_rounded,
            ),
            if (van.hasDoctor)
              const FactChip(
                label: 'Doctor on board',
                icon: Icons.medical_services_rounded,
                color: AppColors.live,
              ),
          ],
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ where
class _WhereCard extends StatelessWidget {
  const _WhereCard({required this.van, required this.km});

  final HealthcareVan van;
  final double km;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.place_rounded, size: 19, color: AppColors.teal),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      van.landmark,
                      style: AppTypography.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${van.area}, ${van.city} · '
                      '${km < 1 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(1)} km'} away',
                      style: AppTypography.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Directions',
                  icon: Icons.directions_rounded,
                  size: AppButtonSize.medium,
                  variant: AppButtonVariant.outline,
                  onPressed: () => ExternalActions.directions(
                    context,
                    latitude: van.latitude,
                    longitude: van.longitude,
                    label: van.name,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Call van',
                  icon: Icons.call_rounded,
                  size: AppButtonSize.medium,
                  variant: AppButtonVariant.outline,
                  onPressed: () =>
                      ExternalActions.dial(context, van.contactNumber),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- services
class _ServiceRow extends StatelessWidget {
  const _ServiceRow({required this.van, required this.service});

  final HealthcareVan van;
  final VanService service;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: service.category.accent.withValues(alpha: 0.10),
                  borderRadius: AppRadius.iconTile,
                ),
                child: Icon(
                  service.category.icon,
                  size: 18,
                  color: service.category.accent,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: AppTypography.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      service.description,
                      style: AppTypography.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              FactChip(label: service.timeWindow, icon: Icons.schedule_rounded),
              FactChip(
                label: service.isFree ? 'Free' : 'Subsidised fee',
                icon: service.isFree
                    ? Icons.volunteer_activism_rounded
                    : Icons.currency_rupee_rounded,
                color: service.isFree ? AppColors.live : AppColors.warn,
              ),
              if (service.isConfidential)
                const FactChip(
                  label: 'Confidential',
                  icon: Icons.lock_rounded,
                  color: AppColors.info,
                ),
              FactChip(
                label: service.isFull
                    ? 'At capacity today'
                    : '${service.seenToday} of ${service.capacity} seen today',
                icon: Icons.people_alt_rounded,
                color: service.isFull ? AppColors.warn : AppColors.navySoft,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ route
class _RouteTimeline extends StatelessWidget {
  const _RouteTimeline({required this.van});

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(van.routeName, style: AppTypography.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < van.stops.length; i++)
            _StopRow(stop: van.stops[i], isLast: i == van.stops.length - 1),
        ],
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({required this.stop, required this.isLast});

  final RouteStop stop;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final Color colour = switch (stop.state) {
      RouteStopState.completed => AppColors.textTertiary,
      RouteStopState.current => AppColors.live,
      RouteStopState.upcoming => AppColors.navySoft,
    };
    final bool current = stop.state == RouteStopState.current;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Text(
                VanService.formatTime(stop.arrivalTime),
                style: AppTypography.dataMedium.copyWith(
                  color: current ? AppColors.ink : AppColors.textTertiary,
                  fontWeight: current ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
          Column(
            children: [
              Container(
                width: current ? 13 : 10,
                height: current ? 13 : 10,
                decoration: BoxDecoration(
                  color: current ? colour : AppColors.surface,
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
                          style: AppTypography.textTheme.titleMedium!.copyWith(
                            color: stop.state == RouteStopState.completed
                                ? AppColors.textTertiary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (current) ...[
                        const SizedBox(width: 6),
                        StatusPill(
                          label: stop.state.label(AppText.of(context)),
                          color: AppColors.live,
                          live: true,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${stop.area} · until '
                    '${VanService.formatTime(stop.departureTime)}',
                    style: AppTypography.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- operator
class _OperatorCard extends StatelessWidget {
  const _OperatorCard({required this.van});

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
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.badge_rounded,
              size: 19,
              color: AppColors.navySoft,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  van.operatorName,
                  style: AppTypography.textTheme.titleMedium,
                ),
                const SizedBox(height: 1),
                Text(
                  van.hasDoctor
                      ? 'Operator · doctor and health worker on board'
                      : 'Operator · health worker on board',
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

// ------------------------------------------------------------- bottom bar
/// Directions is the primary action — the proposal's job for this screen is
/// getting a person to the van, not transacting with it.
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.van});

  final HealthcareVan van;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.sm,
        AppSpacing.gutter,
        AppSpacing.sm + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: AppShadows.sheet,
      ),
      // Equal halves so both labels sit centred and neither truncates.
      child: Row(
        children: [
          Expanded(
            child: AppButton(
              label: 'Directions',
              icon: Icons.directions_rounded,
              variant: AppButtonVariant.accent,
              onPressed: () => ExternalActions.directions(
                context,
                latitude: van.latitude,
                longitude: van.longitude,
                label: van.name,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppButton(
              label: 'Feedback',
              icon: Icons.rate_review_outlined,
              variant: AppButtonVariant.outline,
              onPressed: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.feedback, arguments: van.id),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: AppTypography.textTheme.headlineMedium!.copyWith(fontSize: 18),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.xs),
          Text(trailing!, style: AppTypography.textTheme.bodySmall),
        ],
      ],
    );
  }
}
