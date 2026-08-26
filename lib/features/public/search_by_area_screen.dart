import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_back_button.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/mock/mock_areas.dart';
import '../../data/models/healthcare_van.dart';
import 'widgets/van_card.dart';
import '../../l10n/app_localizations.dart';

/// Search for vans by area, city, service or organisation.
///
/// Before anything is typed the screen shows the cities it covers, so nobody
/// has to guess whether their town is in the network.
class SearchByAreaScreen extends StatefulWidget {
  const SearchByAreaScreen({super.key});

  @override
  State<SearchByAreaScreen> createState() => _SearchByAreaScreenState();
}

class _SearchByAreaScreenState extends State<SearchByAreaScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  Timer? _debounce;
  String _query = '';
  Future<List<HealthcareVan>>? _results;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      setState(() {
        _query = value.trim();
        _results = _query.isEmpty
            ? null
            : AppServices.of(
                context,
              ).vans.search(_query, labels: AppText.of(context));
      });
    });
  }

  void _searchFor(String term) {
    _controller.text = term;
    _focusNode.unfocus();
    setState(() {
      _query = term;
      _results = AppServices.of(
        context,
      ).vans.search(term, labels: AppText.of(context));
    });
  }

  void _clear() {
    _controller.clear();
    setState(() {
      _query = '';
      _results = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          _SearchBar(
            controller: _controller,
            focusNode: _focusNode,
            onChanged: _onChanged,
            onClear: _clear,
            hasText: _query.isNotEmpty,
          ),
          Expanded(
            child: _results == null
                ? _Suggestions(onPick: _searchFor)
                : _Results(future: _results!, query: _query, onClear: _clear),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
    required this.hasText,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool hasText;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.canvas,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.gutter,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              const AppBackButton(),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.field,
                    border: Border.all(color: AppColors.borderStrong),
                    boxShadow: AppShadows.card,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        size: 19,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: TextField(
                          controller: controller,
                          focusNode: focusNode,
                          autofocus: true,
                          onChanged: onChanged,
                          textInputAction: TextInputAction.search,
                          cursorColor: AppColors.teal,
                          style: const TextStyle(
                            fontFamily: AppTypography.display,
                            fontSize: 15,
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
                            hintText: 'Area, city or service',
                          ),
                        ),
                      ),
                      if (hasText)
                        GestureDetector(
                          onTap: onClear,
                          child: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.textTertiary,
                          ),
                        ),
                    ],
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

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    const popular = [
      'HIV testing',
      'Free medicines',
      'Child immunisation',
      'Eye care',
      'Mother & child',
      'TB screening',
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.lg,
        AppSpacing.gutter,
        AppSpacing.xxl,
      ),
      children: [
        const Text('Cities covered', style: AppTypography.eyebrow),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final city in MockAreas.cities)
              _Suggestion(
                label: city,
                icon: Icons.location_city_rounded,
                onTap: () => onPick(city),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        const Text('Common searches', style: AppTypography.eyebrow),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final term in popular)
              _Suggestion(
                label: term,
                icon: Icons.search_rounded,
                onTap: () => onPick(term),
              ),
          ],
        ),
      ],
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.chip,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.textTertiary),
            const SizedBox(width: 6),
            Text(label, style: AppTypography.textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.future,
    required this.query,
    required this.onClear,
  });

  final Future<List<HealthcareVan>> future;
  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<HealthcareVan>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.md,
              AppSpacing.gutter,
              0,
            ),
            child: VanCardSkeleton(),
          );
        }

        final vans = snapshot.data ?? const <HealthcareVan>[];
        if (vans.isEmpty) {
          return EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Nothing found for "$query"',
            message: 'Try a city like Noida, or a service like HIV testing.',
            action: TextButton(
              onPressed: onClear,
              child: Text(
                'Start over',
                style: AppTypography.textTheme.labelLarge!.copyWith(
                  color: AppColors.tealDeep,
                ),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md,
            AppSpacing.gutter,
            AppSpacing.xxl,
          ),
          itemCount: vans.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                child: Text(
                  vans.length == 1
                      ? '1 van matches "$query"'
                      : '${vans.length} vans match "$query"',
                  style: AppTypography.textTheme.bodyMedium,
                ),
              );
            }
            final van = vans[index - 1];
            return VanCard(
              van: van,
              distanceKm: van.distanceKmFrom(
                AppServices.of(context).location.latitude,
                AppServices.of(context).location.longitude,
              ),
              onTap: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.vanDetail, arguments: van.id),
            );
          },
        );
      },
    );
  }
}
