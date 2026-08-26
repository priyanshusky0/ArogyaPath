import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_routes.dart';
import '../../app/app_services.dart';
import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_actions.dart';
import '../../core/widgets/app_feedback.dart';
import '../../core/widgets/entrance.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/healthcare_van.dart';
import '../../data/models/service_category.dart';
import '../../data/models/van_service.dart';
import '../../data/stores/location_store.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/profile_avatar.dart';

/// The public app's home.
///
/// It answers, in order: where am I, what can I get, what is the nearest van
/// doing, and what else is around. One accent colour, one card that carries
/// it, and nothing on the page that is only there to fill space.
class PublicHomeScreen extends StatefulWidget {
  const PublicHomeScreen({super.key, this.onOpenTab});

  /// Lets the shell switch tabs when a "See all" is tapped.
  final ValueChanged<int>? onOpenTab;

  @override
  State<PublicHomeScreen> createState() => _PublicHomeScreenState();
}

class _PublicHomeScreenState extends State<PublicHomeScreen>
    with WidgetsBindingObserver {
  late Future<List<HealthcareVan>> _nearbyFuture;

  LocationStore? _location;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _location = AppServices.of(context).location
      ..addListener(_onLocationChanged);
    _load();
    // Fire and forget: the list renders from the fallback centre immediately
    // and re-sorts if a real fix arrives.
    _location!.locate();
  }

  /// Coming back into the app is the one moment the answer may have changed:
  /// someone has just been sent to the settings screen to switch location on.
  /// Nothing else re-checks, so without this they would grant it and still be
  /// looking at the default centre.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final location = _location;
    if (location != null && !location.isLive) location.locate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _location?.removeListener(_onLocationChanged);
    super.dispose();
  }

  /// Shown once per fallback, so a refused fix is explained rather than
  /// silently becoming "Connaught Place".
  bool _noticeShown = false;

  void _onLocationChanged() {
    if (!mounted) return;
    setState(_load);
    _announceFallback();
  }

  /// Tells someone why the app is not using their position, and offers the
  /// one thing that would fix it. Which thing depends on what is blocking:
  /// asking again is pointless once the permission is off for good, and the
  /// app's own settings page is the wrong place to send someone whose phone
  /// has location switched off entirely.
  void _announceFallback() {
    final location = _location;
    if (location == null || _noticeShown) return;

    // Not only on the fallback: a live fix that is stuck at neighbourhood
    // accuracy has something worth saying too, and the same remedy.
    final message = location.message;
    if (message == null) return;
    _noticeShown = true;

    final (
      String label,
      Future<void> Function() act,
    ) = switch (location.block) {
      LocationBlock.serviceOff => ('Turn on', location.openLocationSettings),
      LocationBlock.deniedForever => ('Settings', location.openAppSettings),
      _ => ('Try again', location.locate),
    };

    // The fallback can land before this screen has painted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppFeedback.info(
        context,
        message,
        actionLabel: label,
        onAction: () {
          _noticeShown = false;
          act();
        },
      );
    });
  }

  void _load() {
    final services = AppServices.of(context);
    _nearbyFuture = services.vans.nearby(
      latitude: services.location.latitude,
      longitude: services.location.longitude,
      limit: 12,
    );
  }

  Future<void> _refresh() async {
    setState(_load);
    await _nearbyFuture;
  }

  void _openMap() {
    if (widget.onOpenTab != null) {
      widget.onOpenTab!(1);
    } else {
      Navigator.of(context).pushNamed(AppRoutes.nearbyVans);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.teal,
          backgroundColor: AppColors.surface,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            // Extra bottom room so the docked SOS button never sits on
            // top of the last card.
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.sm,
              AppSpacing.gutter,
              AppSpacing.huge,
            ),
            // Arriving from the welcome screen this is a lot of content at
            // once. Staggering it by section lets the eye follow the page
            // down instead of meeting all of it in one frame.
            children: Entrance.stagger(
              [
                _TopBar(onOpenProfile: () => widget.onOpenTab?.call(3)),
                const Column(
                  children: [
                    SizedBox(height: AppSpacing.md),
                    _HeroAndServices(),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.xxl),
                    _SectionHeading(
                      AppText.of(context).nearestVan,
                      actionLabel: AppText.of(context).viewOnMap,
                      onAction: _openMap,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _NearestVanCard(future: _nearbyFuture),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.xl),
                    _SectionHeading(
                      AppText.of(context).vansNearYou,
                      actionLabel: AppText.of(context).seeAll,
                      onAction: _openMap,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _NearbyList(future: _nearbyFuture),
                  ],
                ),
              ],
              step: const Duration(milliseconds: 70),
              offsetY: 14,
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ top bar
/// Location on the left where the eye lands first, account and alerts on the
/// right where they stay out of the way.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.onOpenProfile});

  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: _LocationBlock()),
        const SizedBox(width: AppSpacing.sm),
        const _NotificationBell(),
        const SizedBox(width: AppSpacing.xs),
        _Avatar(onTap: onOpenProfile),
      ],
    );
  }
}

class _LocationBlock extends StatelessWidget {
  const _LocationBlock();

  @override
  Widget build(BuildContext context) {
    final location = AppServices.of(context).location;

    return ListenableBuilder(
      listenable: location,
      builder: (context, _) => GestureDetector(
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.searchByArea),
        behavior: HitTestBehavior.opaque,
        // The pin sits beside the whole address, vertically centred against
        // both lines, rather than hanging off the first one.
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              location.isLive ? Icons.my_location_rounded : Icons.place_rounded,
              size: 19,
              color: AppColors.teal,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          location.isLocating
                              ? AppText.of(context).findingYou
                              : location.areaLabel,
                          style: AppTypography.textTheme.titleLarge!.copyWith(
                            fontSize: 16.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 19,
                        color: AppColors.ink,
                      ),
                    ],
                  ),
                  Text(
                    location.cityLabel,
                    style: AppTypography.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _Avatar extends StatelessWidget {
  const _Avatar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ProfileAvatar(
      store: AppServices.of(context).profile,
      size: 42,
      onTap: onTap,
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    final store = AppServices.of(context).notifications;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => _RoundButton(
        onTap: () {
          HapticFeedback.selectionClick();
          Navigator.of(context).pushNamed(AppRoutes.notifications);
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(
              Icons.notifications_none_rounded,
              size: 21,
              color: AppColors.ink,
            ),
            if (store.hasUnread)
              Positioned(
                right: -1,
                top: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.alert,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      ),
    );
  }
}

// ----------------------------------------------------------------- greeting
/// Hero and services are laid out together so the van can sit across the
/// join: the illustration's wheels rest just over the top of the service
/// card, which ties the two blocks into one piece instead of two stacked
/// rectangles.
class _HeroAndServices extends StatelessWidget {
  const _HeroAndServices();

  /// Zero, so the artwork stops exactly where the card starts.
  ///
  /// Any overlap sinks the wheels through the card's top border and breaks
  /// the line, which reads as the van cutting into the box rather than
  /// standing on it. The card's border is the road: the scene should meet it
  /// and stop.
  static const double _overlap = 0;

  /// Taller than the artwork needs at this width, on purpose. The box is
  /// wider than it is tall relative to the scene, so width is what actually
  /// limits the size; leaving headroom here keeps it that way and stops the
  /// height quietly becoming the constraint on a narrow phone.
  static const double _illustrationHeight = 120;

  /// How much of the row the scene takes.
  ///
  /// Width is what limits the size here, not height, so this is the dial. It
  /// is capped by the headline: the artwork is opaque and the Stack paints
  /// over the text above it, so a scene tall enough to reach the headline
  /// covers it.
  ///
  /// The file used to carry 94px of blank paper down its left edge — 12% of
  /// its width — and because the artwork is opaque that strip was a white
  /// rectangle painted over the wording beside it. Trimming the file moved
  /// the van's left edge inward by that much, and this factor came down by
  /// the same ratio (0.56 x 647/778) so the scene is drawn at exactly the
  /// size it always was. What changed is only how far the box reaches back
  /// across the text.
  static const double _illustrationWidthFactor = 0.466;

  /// Pulled in from the right margin so the scene sits inside the column
  /// rather than running off the edge of the screen.
  static const double _inset = AppSpacing.xs;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double half = constraints.maxWidth * 0.5;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppText.of(context).homeHeadline,
              maxLines: 1,
              style: AppTypography.textTheme.displayMedium!.copyWith(
                fontSize: 27,
                height: 1.15,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            // Held to the left half so the illustration has clear air.
            SizedBox(
              width: half,
              child: Text(
                AppText.of(context).homeSubtitle,
                style: AppTypography.textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // No trailing action on this heading: the illustration passes
            // through the right of this row on its way down to the card.
            _SectionHeading(AppText.of(context).services),
            const SizedBox(height: AppSpacing.sm),

            // Anchoring the van to the card rather than to the column keeps
            // the overlap exact no matter how the text above reflows.
            Stack(
              clipBehavior: Clip.none,
              children: [
                const _ServiceStrip(),
                Positioned(
                  right: _inset,
                  top: -(_illustrationHeight - _overlap),
                  width: constraints.maxWidth * _illustrationWidthFactor,
                  child: IgnorePointer(
                    child: Image.asset(
                      AppAssets.heroVan,
                      height: _illustrationHeight,
                      fit: BoxFit.contain,
                      // The box is half the screen wide but a fixed height,
                      // so its shape changes with the device while the
                      // artwork's does not. BoxFit.contain absorbs that
                      // difference as slack, and centred slack would sit
                      // under the wheels, lifting the van off the card by a
                      // different amount on every screen width. Aligning to
                      // the bottom puts all of it above the roof instead, so
                      // the wheels meet the card identically everywhere.
                      alignment: Alignment.bottomCenter,
                      // If the asset fails to load the layout must not jump.
                      errorBuilder: (_, _, _) =>
                          const SizedBox(height: _illustrationHeight),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

// ----------------------------------------------------------------- services
/// The four things people come here for most often, in one container divided
/// by hairlines rather than four competing cards.
///
/// Three are filters on the van list. The blood bank is not — it is its own
/// screen, run with AIIMS — but it belongs in the same row because from the
/// reader's side of the glass it is the same question: what can I get.
class _ServiceStrip extends StatelessWidget {
  const _ServiceStrip();

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    void openCategory(ServiceCategory category) => Navigator.of(
      context,
    ).pushNamed(AppRoutes.nearbyVans, arguments: category);

    final List<({Widget icon, String label, VoidCallback onTap})> items = [
      (
        icon: const _ServiceGlyph(Icons.medical_services_rounded),
        label: ServiceCategory.generalCheckup.label(t),
        onTap: () => openCategory(ServiceCategory.generalCheckup),
      ),
      (
        icon: const _ServiceGlyph(Icons.bloodtype_rounded),
        label: ServiceCategory.hivTesting.label(t),
        onTap: () => openCategory(ServiceCategory.hivTesting),
      ),
      (
        icon: const _ServiceGlyph(Icons.medication_rounded),
        label: ServiceCategory.pharmacy.label(t),
        onTap: () => openCategory(ServiceCategory.pharmacy),
      ),
      (
        // The blood bank's own mark, tinted into the strip's palette. The
        // asset is a white silhouette on transparency, so srcIn recolours
        // the ink and leaves the cross knocked out of it — the same shape
        // that reads in white on the docked button.
        icon: ColorFiltered(
          colorFilter: const ColorFilter.mode(
            AppColors.tealDeep,
            BlendMode.srcIn,
          ),
          child: Image.asset(
            AppAssets.bloodBankMark,
            width: 24,
            height: 24,
            filterQuality: FilterQuality.medium,
          ),
        ),
        label: t.bloodBank,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.bloodBank),
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Expanded(
              child: _ServiceItem(
                icon: items[i].icon,
                label: items[i].label,
                onTap: items[i].onTap,
              ),
            ),
            if (i != items.length - 1)
              Container(width: 1, height: 46, color: AppColors.divider),
          ],
        ],
      ),
    );
  }
}

/// A strip icon at the one size and colour they all share.
class _ServiceGlyph extends StatelessWidget {
  const _ServiceGlyph(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, size: 20, color: AppColors.tealDeep);
}

class _ServiceItem extends StatelessWidget {
  const _ServiceItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;

  /// Breaks the label at its first space.
  ///
  /// A column this narrow wraps every one of these labels anyway, and left
  /// to itself it wraps wherever it likes — "General check-up" split after
  /// the hyphen and read as two words that were not there. Choosing the
  /// break keeps all four labels two lines deep and cut at a word.
  static String _stacked(String label) {
    final int space = label.indexOf(' ');
    if (space == -1) return label;
    return '${label.substring(0, space)}\n${label.substring(space + 1)}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.09),
              shape: BoxShape.circle,
            ),
            child: icon,
          ),
          const SizedBox(height: 7),
          Text(
            _stacked(label),
            textAlign: TextAlign.center,
            style: AppTypography.textTheme.bodySmall!.copyWith(
              fontSize: 11.5,
              height: 1.25,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ heading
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
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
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
          ),
      ],
    );
  }
}

// -------------------------------------------------------------- nearest van
/// The one card carrying colour, because it is the one thing a person opens
/// the app to find out.
class _NearestVanCard extends StatelessWidget {
  const _NearestVanCard({required this.future});

  final Future<List<HealthcareVan>> future;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<HealthcareVan>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Skeleton(height: 152, radius: AppRadius.lg);
        }

        final vans = snapshot.data ?? const <HealthcareVan>[];
        final open = vans.where((v) => v.isAcceptingPatients).toList();
        if (open.isEmpty) {
          return const EmptyState(
            icon: Icons.local_shipping_outlined,
            title: 'No van open right now',
            message: 'Check today\'s services to see when the next one runs.',
          );
        }

        final van = open.first;
        final loc = AppServices.of(context).location;
        final double km = van.distanceKmFrom(loc.latitude, loc.longitude);

        return GestureDetector(
          onTap: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.vanDetail, arguments: van.id),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: const BoxDecoration(
              color: AppColors.navy,
              borderRadius: AppRadius.card,
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.local_shipping_rounded,
                        size: 23,
                        color: Colors.white,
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
                              color: Colors.white,
                              fontSize: 17,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            van.landmark,
                            style: AppTypography.textTheme.bodySmall!.copyWith(
                              color: Colors.white.withValues(alpha: 0.66),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _DistancePill(km: km),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    GestureDetector(
                      onTap: () =>
                          ExternalActions.dial(context, van.contactNumber),
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.call_rounded,
                          size: 20,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm + 2),
                Divider(height: 1, color: Colors.white.withValues(alpha: 0.14)),
                const SizedBox(height: AppSpacing.sm + 2),
                Row(
                  children: [
                    Expanded(
                      child: _Meta(
                        icon: Icons.schedule_rounded,
                        label:
                            'Open to ${VanService.formatTime(van.serviceEnd)}',
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 16,
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => ExternalActions.directions(
                          context,
                          latitude: van.latitude,
                          longitude: van.longitude,
                          label: van.name,
                        ),
                        behavior: HitTestBehavior.opaque,
                        child: const _Meta(
                          icon: Icons.directions_rounded,
                          label: 'Directions',
                          alignEnd: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DistancePill extends StatelessWidget {
  const _DistancePill({required this.km});

  final double km;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.teal.withValues(alpha: 0.9),
        borderRadius: AppRadius.chip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.near_me_rounded, size: 11, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            km < 1
                ? '${(km * 1000).round()} m away'
                : '${km.toStringAsFixed(1)} km away',
            style: AppTypography.textTheme.labelMedium!.copyWith(
              fontSize: 11,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label, this.alignEnd = false});

  final IconData icon;
  final String label;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: alignEnd
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.6)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: AppTypography.textTheme.bodySmall!.copyWith(
              color: Colors.white.withValues(alpha: 0.88),
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- nearby vans
class _NearbyList extends StatelessWidget {
  const _NearbyList({required this.future});

  final Future<List<HealthcareVan>> future;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<HealthcareVan>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const VanCardSkeleton(count: 2);
        }

        final vans = (snapshot.data ?? const <HealthcareVan>[])
            .take(3)
            .toList();
        if (vans.isEmpty) {
          return const EmptyState(
            icon: Icons.local_shipping_outlined,
            title: 'No vans nearby',
            message: 'Try searching a different area.',
          );
        }

        return Column(
          children: [
            for (var i = 0; i < vans.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i == vans.length - 1 ? 0 : AppSpacing.xs,
                ),
                child: _VanRow(van: vans[i]),
              ),
          ],
        );
      },
    );
  }
}

class _VanRow extends StatelessWidget {
  const _VanRow({required this.van});

  final HealthcareVan van;

  @override
  Widget build(BuildContext context) {
    final loc = AppServices.of(context).location;
    final double km = van.distanceKmFrom(loc.latitude, loc.longitude);

    return GestureDetector(
      onTap: () => Navigator.of(
        context,
      ).pushNamed(AppRoutes.vanDetail, arguments: van.id),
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
              height: 46,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFF7EFE4),
                borderRadius: AppRadius.iconTile,
              ),
              child: const Icon(
                Icons.local_shipping_rounded,
                size: 21,
                color: AppColors.navy,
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    van.area,
                    style: AppTypography.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _status(van),
                    style: AppTypography.textTheme.bodySmall!.copyWith(
                      color: van.status.color,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.10),
                borderRadius: AppRadius.chip,
              ),
              child: Text(
                km < 1
                    ? '${(km * 1000).round()} m'
                    : '${km.toStringAsFixed(1)} km',
                style: AppTypography.dataMedium.copyWith(
                  fontSize: 11.5,
                  color: AppColors.tealDeep,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 19,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  static String _status(HealthcareVan van) => switch (van.status) {
    VanStatus.onDuty => 'Open to ${VanService.formatTime(van.serviceEnd)}',
    VanStatus.enRoute => 'On the way',
    VanStatus.onBreak => 'On a break',
    VanStatus.offDuty => 'Closed today',
  };
}

// ---------------------------------------------------------------- emergency
/// A single quiet row rather than a red banner. It has to be findable, not
/// alarming — the alarming version stops being read after a week.
