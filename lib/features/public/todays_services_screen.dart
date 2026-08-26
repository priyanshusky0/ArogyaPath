import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/service_category.dart';
import '../../data/models/service_listing.dart';
import '../../data/models/van_service.dart';
import '../../core/widgets/app_page_scaffold.dart';
import 'widgets/service_chip.dart';
import '../../l10n/app_localizations.dart';

/// Everything the network is running today, read as a timetable: what, where,
/// which van and at what time.
class TodaysServicesScreen extends StatefulWidget {
  const TodaysServicesScreen({super.key});

  @override
  State<TodaysServicesScreen> createState() => _TodaysServicesScreenState();
}

class _TodaysServicesScreenState extends State<TodaysServicesScreen> {
  ServiceCategory? _category;
  late Future<List<ServiceListing>> _future = _load();

  Future<List<ServiceListing>> _load() =>
      AppServices.of(context).vans.todaysServices(category: _category);

  void _setCategory(ServiceCategory? value) {
    setState(() {
      _category = value;
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      title: 'Today\'s services',
      subtitle: 'Running right now across Delhi NCR.',
      headerExtra: SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: AppSpacing.sm),
          children: [
            _AllChip(
              selected: _category == null,
              onTap: () => _setCategory(null),
            ),
            const SizedBox(width: 7),
            for (final c in ServiceCategory.values) ...[
              ServiceChip(
                category: c,
                selected: _category == c,
                onTap: () => _setCategory(_category == c ? null : c),
              ),
              const SizedBox(width: 7),
            ],
          ],
        ),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md,
            AppSpacing.gutter,
            AppSpacing.xxl,
          ),
          sliver: FutureBuilder<List<ServiceListing>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SliverToBoxAdapter(child: VanCardSkeleton());
              }

              final listings = snapshot.data ?? const <ServiceListing>[];
              if (listings.isEmpty) {
                return SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.event_busy_rounded,
                    title: 'Nothing scheduled',
                    message: _category == null
                        ? 'No services are running today.'
                        : 'No van is running ${_category!.label(AppText.of(context)).toLowerCase()} today.',
                    action: TextButton(
                      onPressed: () => _setCategory(null),
                      child: Text(
                        'Show everything',
                        style: AppTypography.textTheme.labelLarge!.copyWith(
                          color: AppColors.tealDeep,
                        ),
                      ),
                    ),
                  ),
                );
              }

              return SliverList.separated(
                itemCount: listings.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) =>
                    _ServiceListingCard(listing: listings[index]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AllChip extends StatelessWidget {
  const _AllChip({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : AppColors.surface,
          borderRadius: AppRadius.chip,
          border: Border.all(
            color: selected ? AppColors.navy : AppColors.borderStrong,
          ),
        ),
        child: Text(
          'All',
          style: AppTypography.textTheme.labelMedium!.copyWith(
            fontSize: 12,
            color: selected ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class _ServiceListingCard extends StatelessWidget {
  const _ServiceListingCard({required this.listing});

  final ServiceListing listing;

  @override
  Widget build(BuildContext context) {
    final service = listing.service;
    final van = listing.van;

    return GestureDetector(
      onTap: () => Navigator.of(
        context,
      ).pushNamed(AppRoutes.vanDetail, arguments: van.id),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The time is the thing people scan a timetable for, so it leads.
            SizedBox(
              width: 62,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    VanService.formatTime(service.startTime),
                    style: AppTypography.dataLarge.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'to ${VanService.formatTime(service.endTime)}',
                    style: AppTypography.textTheme.bodySmall!.copyWith(
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 2,
              height: 46,
              margin: const EdgeInsets.only(right: AppSpacing.sm),
              decoration: BoxDecoration(
                color: service.category.accent.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: AppTypography.textTheme.titleLarge!.copyWith(
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.place_rounded,
                        size: 13,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          listing.where,
                          style: AppTypography.textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.local_shipping_rounded,
                        size: 13,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          van.name,
                          style: AppTypography.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ServiceChip(category: service.category, compact: true),
                      if (service.isFree)
                        const FactChip(
                          label: 'Free',
                          icon: Icons.volunteer_activism_rounded,
                          color: AppColors.live,
                        ),
                      if (service.isConfidential)
                        const FactChip(
                          label: 'Confidential',
                          icon: Icons.lock_rounded,
                          color: AppColors.info,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
