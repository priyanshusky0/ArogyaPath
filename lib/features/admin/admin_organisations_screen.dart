import 'package:flutter/material.dart';

import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_page_scaffold.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/healthcare_van.dart';
import '../../data/models/service_category.dart';
import '../../l10n/app_localizations.dart';

/// The organisations on the network, and what each one contributes.
///
/// This is the partnership view: an NGO wants to see its own footprint, and
/// ArogyaPath needs to show coverage when asking for funding.
class AdminOrganisationsScreen extends StatefulWidget {
  const AdminOrganisationsScreen({super.key});

  @override
  State<AdminOrganisationsScreen> createState() =>
      _AdminOrganisationsScreenState();
}

class _AdminOrganisationsScreenState extends State<AdminOrganisationsScreen> {
  late final Future<List<HealthcareVan>> _future = AppServices.of(
    context,
  ).vans.allVans();

  int _partnerCount = 0;

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      showBack: false,
      title: 'Organisations',
      subtitle: 'Partners running vans on ArogyaPath.',
      // The header row was otherwise empty on this tab. A count is the one
      // number an admin wants here, and it earns the space.
      trailing: _HeaderBadge(count: _partnerCount),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md,
            AppSpacing.gutter,
            AppSpacing.xxl,
          ),
          sliver: FutureBuilder<List<HealthcareVan>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SliverToBoxAdapter(child: VanCardSkeleton());
              }

              final vans = snapshot.data ?? const <HealthcareVan>[];
              final Map<String, List<HealthcareVan>> byOrg = {};
              for (final van in vans) {
                byOrg.putIfAbsent(van.organisation, () => []).add(van);
              }
              final names = byOrg.keys.toList()..sort();

              // Reflect the real count in the header once the data lands.
              if (names.length != _partnerCount) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) setState(() => _partnerCount = names.length);
                });
              }

              return SliverList.separated(
                itemCount: names.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.xs),
                itemBuilder: (context, i) =>
                    _OrgCard(name: names[i], vans: byOrg[names[i]]!),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HeaderBadge extends StatelessWidget {
  const _HeaderBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.chip,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.handshake_rounded,
            size: 15,
            color: AppColors.tealDeep,
          ),
          const SizedBox(width: 6),
          Text(
            count == 0 ? 'Partners' : '$count partners',
            style: AppTypography.textTheme.labelMedium!.copyWith(
              fontSize: 12,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrgCard extends StatelessWidget {
  const _OrgCard({required this.name, required this.vans});

  final String name;
  final List<HealthcareVan> vans;

  @override
  Widget build(BuildContext context) {
    final type = vans.first.organisationType;
    final live = vans.where((v) => v.isLive).length;
    final cities = vans.map((v) => v.city).toSet();
    final services = <ServiceCategory>{for (final v in vans) ...v.categories};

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
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.navy.withValues(alpha: 0.07),
                  borderRadius: AppRadius.iconTile,
                ),
                child: Icon(type.icon, size: 20, color: AppColors.navy),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTypography.textTheme.titleLarge!.copyWith(
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      type.label(AppText.of(context)),
                      style: AppTypography.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _Metric(value: '${vans.length}', label: 'vans'),
              ),
              Expanded(
                child: _Metric(value: '$live', label: 'out now'),
              ),
              Expanded(
                child: _Metric(value: '${cities.length}', label: 'cities'),
              ),
              Expanded(
                child: _Metric(value: '${services.length}', label: 'services'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTypography.textTheme.titleLarge!.copyWith(
            fontSize: 17,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: AppTypography.textTheme.bodySmall!.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}
