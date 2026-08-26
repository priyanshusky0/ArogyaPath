import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../app/app_routes.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_back_button.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/healthcare_van.dart';
import '../../data/models/service_category.dart';
import 'widgets/van_card.dart';
import 'widgets/van_map_view.dart';
import 'widgets/van_preview_card.dart';
import '../../l10n/app_localizations.dart';

/// Van discovery on the map.
///
/// The screen asks one question: what do you need? A free-text field rather
/// than a row of fixed categories, because people arrive with their own words
/// for a problem and a chip list can only ever guess at them. The map owns
/// the screen and the results ride over it on a sheet you can pull up.
class NearbyVansScreen extends StatefulWidget {
  const NearbyVansScreen({
    super.key,
    this.initialCategory,
    this.showBack = true,
  });

  /// Set when arriving from an awareness topic or a home service tile. Used
  /// to seed the search field, which the person can then edit freely.
  final ServiceCategory? initialCategory;

  /// False when shown as a tab rather than a pushed route.
  final bool showBack;

  @override
  State<NearbyVansScreen> createState() => _NearbyVansScreenState();
}

class _NearbyVansScreenState extends State<NearbyVansScreen> {
  final MapController _mapController = MapController();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  final TextEditingController _search = TextEditingController();

  Timer? _debounce;
  late Future<List<HealthcareVan>> _future;
  String _query = '';
  HealthcareVan? _selected;

  static const double _sheetMin = 0.16;
  static const double _sheetRest = 0.44;

  bool _seeded = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The screen can be opened filtered to a category, and that category's
    // name is only knowable once the localisations are in scope — which
    // initState is too early for. Seeded once, not on every dependency
    // change, or typing in the box would be undone.
    if (_seeded) return;
    _seeded = true;
    final seed = widget.initialCategory;
    if (seed == null) return;
    _query = seed.label(AppText.of(context));
    _search.text = _query;
    _future = _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<List<HealthcareVan>> _load() {
    final services = AppServices.of(context);
    return _query.isEmpty
        ? services.vans.nearby(
            latitude: services.location.latitude,
            longitude: services.location.longitude,
          )
        : services.vans.search(_query, labels: AppText.of(context));
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 280), () {
      if (!mounted) return;
      setState(() {
        _query = value.trim();
        _selected = null;
        _future = _load();
      });
    });
  }

  void _clearSearch() {
    _search.clear();
    _debounce?.cancel();
    setState(() {
      _query = '';
      _selected = null;
      _future = _load();
    });
  }

  void _selectVan(HealthcareVan van) {
    setState(() => _selected = van);
    _mapController.move(LatLng(van.latitude, van.longitude), 13.4);
    if (_sheetController.isAttached) {
      _sheetController.animateTo(
        _sheetMin,
        duration: AppMotion.base,
        curve: AppMotion.standard,
      );
    }
  }

  void _clearSelection() {
    if (_selected == null) return;
    setState(() => _selected = null);
  }

  void _openDetail(HealthcareVan van) {
    Navigator.of(context).pushNamed(AppRoutes.vanDetail, arguments: van.id);
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: FutureBuilder<List<HealthcareVan>>(
        future: _future,
        builder: (context, snapshot) {
          final bool loading = snapshot.connectionState != ConnectionState.done;
          final vans = snapshot.data ?? const <HealthcareVan>[];

          return Stack(
            children: [
              Positioned.fill(
                child: VanMapView(
                  vans: vans,
                  centre: LatLng(
                    AppServices.of(context).location.latitude,
                    AppServices.of(context).location.longitude,
                  ),
                  userLocation: LatLng(
                    AppServices.of(context).location.latitude,
                    AppServices.of(context).location.longitude,
                  ),
                  controller: _mapController,
                  selectedVanId: _selected?.id,
                  onVanTap: _selectVan,
                  onMapTap: _clearSelection,
                  padding: EdgeInsets.only(bottom: 220 + bottomInset),
                ),
              ),

              // -------------------------------------------------- top bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _TopBar(
                  showBack: widget.showBack,
                  controller: _search,
                  hasQuery: _query.isNotEmpty,
                  onChanged: _onQueryChanged,
                  onClear: _clearSearch,
                ),
              ),

              // ------------------------------------------- selected van
              if (_selected != null)
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom:
                      MediaQuery.sizeOf(context).height * _sheetMin +
                      AppSpacing.sm,
                  child: VanPreviewCard(
                    van: _selected!,
                    onOpen: () => _openDetail(_selected!),
                    onClose: _clearSelection,
                  ),
                ),

              // ------------------------------------------------- the list
              DraggableScrollableSheet(
                controller: _sheetController,
                initialChildSize: _sheetRest,
                minChildSize: _sheetMin,
                maxChildSize: 0.88,
                snap: true,
                snapSizes: const [_sheetMin, _sheetRest],
                builder: (context, scrollController) {
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.canvas,
                      borderRadius: AppRadius.sheetTop,
                      boxShadow: AppShadows.sheet,
                    ),
                    child: Column(
                      children: [
                        const _SheetHandle(),
                        Expanded(
                          child: loading
                              // Scrollable, so it cannot overflow when the
                              // sheet is dragged down to its minimum.
                              ? ListView(
                                  controller: scrollController,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.gutter,
                                  ),
                                  children: const [VanCardSkeleton()],
                                )
                              : _VanList(
                                  vans: vans,
                                  controller: scrollController,
                                  query: _query,
                                  onTap: _openDetail,
                                  onClearSearch: _clearSearch,
                                ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.borderStrong,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _VanList extends StatelessWidget {
  const _VanList({
    required this.vans,
    required this.controller,
    required this.query,
    required this.onTap,
    required this.onClearSearch,
  });

  final List<HealthcareVan> vans;
  final ScrollController controller;
  final String query;
  final ValueChanged<HealthcareVan> onTap;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    if (vans.isEmpty) {
      return ListView(
        controller: controller,
        children: [
          EmptyState(
            icon: Icons.travel_explore_rounded,
            title: 'Nothing found for "$query"',
            message:
                'Try a simpler word like medicines, vaccination or diabetes.',
            action: TextButton(
              onPressed: onClearSearch,
              child: Text(
                'Show all vans',
                style: AppTypography.textTheme.labelLarge!.copyWith(
                  color: AppColors.tealDeep,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      controller: controller,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xs,
        AppSpacing.gutter,
        AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: vans.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index == 0) {
          final String heading = query.isEmpty
              ? (vans.length == 1
                    ? '1 van nearby'
                    : '${vans.length} vans nearby')
              : (vans.length == 1
                    ? '1 van offers this'
                    : '${vans.length} vans offer this');
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Text(
              heading,
              style: AppTypography.textTheme.titleLarge!.copyWith(fontSize: 17),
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
          onTap: () => onTap(van),
        );
      },
    );
  }
}

// ------------------------------------------------------------------ top bar
/// Title plus an open search field. No category chips: people describe what
/// they need in their own words, and the repository already matches services,
/// areas and organisations.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.showBack,
    required this.controller,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final bool showBack;
  final TextEditingController controller;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xF2FFFFFF), Color(0x00FFFFFF)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            showBack ? AppSpacing.sm : AppSpacing.gutter,
            AppSpacing.xs,
            AppSpacing.gutter,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (showBack) ...[
                    const AppBackButton(),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Text(
                      'What do you need?',
                      style: AppTypography.textTheme.headlineMedium!.copyWith(
                        fontSize: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm, width: double.infinity),
              Padding(
                padding: EdgeInsets.only(left: showBack ? AppSpacing.sm : 0),
                child: _SearchField(
                  controller: controller,
                  hasQuery: hasQuery,
                  onChanged: onChanged,
                  onClear: onClear,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.field,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: controller,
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
                hintText: 'Medicines, HIV testing, diabetes...',
              ),
            ),
          ),
          if (hasQuery)
            GestureDetector(
              onTap: onClear,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.only(left: AppSpacing.xs),
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
