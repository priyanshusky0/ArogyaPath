import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_page_scaffold.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/healthcare_van.dart';
import '../../data/models/van_service.dart';
import '../../l10n/app_localizations.dart';

/// Every van on the network, searchable.
///
/// Admins manage a fleet, not a single vehicle, so the list leads with the
/// fleet identifier and the operational facts: who runs it, where it is, and
/// whether it is out today.
class AdminVansScreen extends StatefulWidget {
  const AdminVansScreen({super.key});

  @override
  State<AdminVansScreen> createState() => _AdminVansScreenState();
}

class _AdminVansScreenState extends State<AdminVansScreen> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;
  String _query = '';
  late Future<List<HealthcareVan>> _future;

  @override
  void initState() {
    super.initState();
    _future = AppServices.of(context).vans.allVans();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 240), () {
      if (!mounted) return;
      setState(() {
        _query = value.trim();
        _future = _query.isEmpty
            ? AppServices.of(context).vans.allVans()
            : AppServices.of(
                context,
              ).vans.search(_query, labels: AppText.of(context));
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      showBack: false,
      title: 'Healthcare vans',
      subtitle: 'Every van your organisations run.',
      headerExtra: Padding(
        padding: const EdgeInsets.only(left: AppSpacing.xs),
        child: _SearchField(controller: _search, onChanged: _onChanged),
      ),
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
              if (vans.isEmpty) {
                return SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No vans found',
                    message: 'Nothing matches "$_query".',
                  ),
                );
              }

              return SliverList.separated(
                itemCount: vans.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.xs),
                itemBuilder: (context, i) => _AdminVanRow(van: vans[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.field,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            size: 19,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              cursorColor: AppColors.teal,
              style: const TextStyle(
                fontFamily: AppTypography.display,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: 'Van ID, area or organisation',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminVanRow extends StatelessWidget {
  const _AdminVanRow({required this.van});

  final HealthcareVan van;

  @override
  Widget build(BuildContext context) {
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
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
                        van.organisation,
                        style: AppTypography.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: van.status.color.withValues(alpha: 0.10),
                    borderRadius: AppRadius.chip,
                  ),
                  child: Text(
                    van.status.shortLabel(AppText.of(context)),
                    style: AppTypography.textTheme.labelMedium!.copyWith(
                      fontSize: 11,
                      color: van.status.color,
                    ),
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
                  child: _Fact(
                    icon: Icons.place_rounded,
                    value: '${van.area}, ${van.city}',
                  ),
                ),
                Expanded(
                  child: _Fact(
                    icon: Icons.schedule_rounded,
                    value: 'to ${VanService.formatTime(van.serviceEnd)}',
                  ),
                ),
                Expanded(
                  child: _Fact(
                    icon: Icons.medical_services_rounded,
                    value: '${van.services.length} services',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.textTertiary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            value,
            style: AppTypography.textTheme.bodySmall!.copyWith(fontSize: 11.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
