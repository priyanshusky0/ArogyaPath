import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_actions.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_chips.dart';
import '../../core/widgets/app_page_scaffold.dart';
import '../../core/widgets/entrance.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/blood_bank.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/aiims_partner_card.dart';
import 'widgets/blood_group_grid.dart';
import 'widgets/blood_request_sheet.dart';

/// The blood bank ArogyaPath runs with AIIMS.
///
/// Two errands share one door, and the toggle at the top decides which one
/// this is. Somebody who can give blood wants to know where a needle and a
/// nurse will be this week; somebody whose relative is on a table wants to
/// know which shelf in Delhi has their group on it right now. Showing both
/// at once would serve neither, so the screen commits to one and remembers
/// the choice.
///
/// The partnership is the reason any of it is trustworthy: AIIMS holds the
/// licence, the cold chain and the testing lab, and ArogyaPath has vans
/// already parked in the neighbourhoods donors live in.
class BloodBankScreen extends StatefulWidget {
  const BloodBankScreen({super.key});

  @override
  State<BloodBankScreen> createState() => _BloodBankScreenState();
}

class _BloodBankScreenState extends State<BloodBankScreen> {
  Future<_BankData>? _data;

  /// The centre a request is against.
  ///
  /// The object rather than its id, so the slip can name the place without
  /// having to reach back into a list that is behind a future. The donating
  /// side has no equivalent: there is nothing to choose there, only camps to
  /// read and directions to follow.
  BloodBankCentre? _centre;

  bool _busy = false;

  /// Set once units have been asked for. While it is set the screen is the
  /// slip, because the reference on it is now the only thing worth looking
  /// at.
  BloodRequest? _request;

  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _load();
  }

  void _load() {
    final services = AppServices.of(context);
    final location = services.location;
    final BloodGroup? group = services.blood.group;

    setState(() {
      _data = _BankData.fetch(
        services,
        latitude: location.latitude,
        longitude: location.longitude,
        group: group,
      );
    });
  }

  void _setIntent(BloodIntent intent) {
    if (AppServices.of(context).blood.intent == intent) return;
    HapticFeedback.selectionClick();
    AppServices.of(context).blood.setIntent(intent);
    setState(() => _centre = null);
  }

  void _setGroup(BloodGroup group) {
    final store = AppServices.of(context).blood;
    store.setGroup(group == store.group ? null : group);
    // Availability is ordered by whether a centre can actually help, so a
    // new group is a new list rather than the same one re-labelled.
    _load();
  }

  Future<void> _submit({required String place}) async {
    final services = AppServices.of(context);
    final store = services.blood;
    final BloodGroup? group = store.group;
    if (group == null) return;

    final details = await BloodRequestSheet.show(
      context,
      group: group,
      place: place,
      initialName: services.profile.name,
    );
    if (details == null || !mounted) return;

    setState(() => _busy = true);
    // Stands in for the round trip to an AIIMS counter.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    final request = store.submit(
      group: group,
      name: details.name,
      mobile: details.mobile,
      place: place,
      units: details.units,
    );

    final t = AppText.of(context);
    services.notifications.addBloodAcknowledgement(
      title: t.bloodNotificationRequestTitle,
      body: t.bloodNotificationRequestBody(
        request.units,
        group.label,
        request.reference,
      ),
    );

    HapticFeedback.mediumImpact();
    setState(() {
      _busy = false;
      _request = request;
    });
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServices.of(context);

    return ListenableBuilder(
      listenable: services.blood,
      builder: (context, _) {
        final request = _request;
        if (request != null) {
          return _RequestSlip(
            request: request,
            onBack: () => setState(() {
              _request = null;
              _centre = null;
            }),
          );
        }
        return _buildBank(context);
      },
    );
  }

  Widget _buildBank(BuildContext context) {
    final t = AppText.of(context);
    final store = AppServices.of(context).blood;
    final BloodIntent intent = store.intent;
    final BloodGroup? group = store.group;
    final bool donating = intent == BloodIntent.donate;

    return AppPageScaffold(
      title: t.bloodBank,
      subtitle: t.bloodBankSubtitle,
      // The toggle below decides what this whole page is, so it should be
      // the first thing under the thumb rather than the third.
      compactTitle: true,
      headerExtra: _IntentToggle(intent: intent, onChanged: _setIntent),
      // Only the receiving side has anything to submit. Giving blood ends
      // at reading the page, so it gets no bar taking up the bottom of it.
      bottomBar: donating
          ? null
          : _ActionBar(
              busy: _busy,
              hasGroup: group != null,
              centre: _centre,
              onSubmit: () => _submit(place: _placeName),
            ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md,
            AppSpacing.gutter,
            AppSpacing.xl,
          ),
          sliver: SliverList.list(
            children: [
              ...Entrance.stagger([
                const AiimsPartnerCard(),
                _GroupSection(
                  intent: intent,
                  group: group,
                  onChanged: _setGroup,
                ),
              ]),
              const SizedBox(height: AppSpacing.lg),
              FutureBuilder<_BankData>(
                future: _data,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const _LoadingBlock();
                  final data = snapshot.data!;
                  return donating
                      ? _DonateSection(drives: data.drives)
                      : _ReceiveSection(
                          data: data,
                          group: group,
                          selected: _centre,
                          onSelect: (centre) =>
                              setState(() => _centre = centre),
                        );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The centre the request is against, written the way somebody would say
  /// it to a driver.
  String get _placeName {
    final centre = _centre;
    return centre == null ? '' : '${centre.name}, ${centre.area}';
  }
}

/// Everything the screen needs, fetched together so it arrives together.
///
/// One future rather than four means one loading state and no half-drawn
/// page where the unit count is real but the compatibility line is stale.
class _BankData {
  const _BankData({
    required this.centres,
    required this.drives,
    required this.stock,
    required this.compatible,
  });

  final List<BloodBankCentre> centres;
  final List<BloodDrive> drives;

  /// Null until a group is chosen — there is no honest network figure to
  /// show before then.
  final ({int units, int centres, BloodStockLevel level})? stock;

  /// Compatible groups that are on an AIIMS shelf right now.
  final List<BloodGroup> compatible;

  static Future<_BankData> fetch(
    AppServices services, {
    required double latitude,
    required double longitude,
    required BloodGroup? group,
  }) async {
    final repository = services.bloodBank;
    final results = await Future.wait([
      repository.centres(
        latitude: latitude,
        longitude: longitude,
        group: group,
      ),
      repository.drives(latitude: latitude, longitude: longitude),
    ]);

    return _BankData(
      centres: results[0] as List<BloodBankCentre>,
      drives: results[1] as List<BloodDrive>,
      stock: group == null ? null : await repository.networkStock(group),
      compatible: group == null
          ? const []
          : await repository.compatibleInStock(group),
    );
  }
}

// ------------------------------------------------------------------ toggle
/// Donate or receive, as one two-up control.
///
/// Sits in the header rather than in the body because it does not filter the
/// page, it decides what the page is.
class _IntentToggle extends StatelessWidget {
  const _IntentToggle({required this.intent, required this.onChanged});

  final BloodIntent intent;
  final ValueChanged<BloodIntent> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadius.chip,
      ),
      child: Row(
        children: [
          for (final option in BloodIntent.values)
            Expanded(
              child: _IntentOption(
                option: option,
                selected: option == intent,
                onTap: () => onChanged(option),
              ),
            ),
        ],
      ),
    );
  }
}

class _IntentOption extends StatelessWidget {
  const _IntentOption({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final BloodIntent option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String label = option.label(AppText.of(context));
    final Color colour = selected ? AppColors.blood : AppColors.textTertiary;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: selected ? null : onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          height: 44,
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: AppRadius.chip,
            boxShadow: selected ? AppShadows.card : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(option.icon, size: 17, color: colour),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.textTheme.labelMedium!.copyWith(
                    fontSize: 12.5,
                    color: colour,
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

// ------------------------------------------------------------------- group
class _GroupSection extends StatelessWidget {
  const _GroupSection({
    required this.intent,
    required this.group,
    required this.onChanged,
  });

  final BloodIntent intent;
  final BloodGroup? group;
  final ValueChanged<BloodGroup> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);
    final bool donating = intent == BloodIntent.donate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Text(
          donating ? t.bloodYourGroup : t.bloodWhichGroup,
          style: AppTypography.textTheme.titleLarge!.copyWith(fontSize: 16.5),
        ),
        const SizedBox(height: 3),
        Text(
          donating ? t.bloodGroupHelpDonate : t.bloodGroupHelpReceive,
          style: AppTypography.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        BloodGroupGrid(selected: group, onChanged: onChanged),
        if (group != null && _note(t, group!, donating) != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _UniversalNote(text: _note(t, group!, donating)!),
        ],
      ],
    );
  }

  /// The one fact about a group worth saying out loud, and only when it is
  /// true of the errand in hand.
  static String? _note(AppText t, BloodGroup group, bool donating) {
    if (donating && group.isUniversalDonor) return t.bloodUniversalDonor;
    if (!donating && group.isUniversalRecipient) {
      return t.bloodUniversalRecipient;
    }
    return null;
  }
}

class _UniversalNote extends StatelessWidget {
  const _UniversalNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.bloodSurface,
        borderRadius: AppRadius.field,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            size: 15,
            color: AppColors.blood,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: AppTypography.textTheme.bodySmall!.copyWith(
                color: AppColors.bloodDeep,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ donate
/// Giving blood, told rather than transacted.
///
/// There is nothing to book and nothing to fill in. A donor needs four
/// facts — whether they can give, where the table is, when it is there, and
/// how to reach it — and every one of them is on this page. Asking for a
/// name and a number before letting somebody read that would be collecting
/// data for our benefit, not theirs.
class _DonateSection extends StatelessWidget {
  const _DonateSection({required this.drives});

  final List<BloodDrive> drives;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _EligibilityCard(),
        const SizedBox(height: AppSpacing.lg),
        SectionLabel(t.bloodCamps),
        const SizedBox(height: AppSpacing.xs),
        Text(t.bloodCampsNote, style: AppTypography.textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        for (final drive in drives)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _CampCard(drive: drive),
          ),
      ],
    );
  }
}

/// What AIIMS will check anyway, said before somebody makes the trip.
class _EligibilityCard extends StatelessWidget {
  const _EligibilityCard();

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.bloodSurface,
                  borderRadius: AppRadius.iconTile,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  size: 17,
                  color: AppColors.blood,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  t.bloodEligibility,
                  style: AppTypography.textTheme.titleLarge!.copyWith(
                    fontSize: 16.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final line in [
            t.bloodEligibleAge,
            t.bloodEligibleWeight,
            t.bloodEligibleGap,
            t.bloodEligibleWell,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: AppColors.live,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      line,
                      style: AppTypography.textTheme.bodyMedium!.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            t.bloodEligibilityNote,
            style: AppTypography.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _CampCard extends StatelessWidget {
  const _CampCard({required this.drive});

  final BloodDrive drive;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                drive.dayLabel,
                style: AppTypography.dataMedium.copyWith(
                  color: AppColors.navySoft,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 7),
              Text('·', style: AppTypography.textTheme.bodySmall),
              const SizedBox(width: 7),
              Expanded(
                child: Text(drive.window, style: AppTypography.dataMedium),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(drive.title, style: AppTypography.textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(
            '${drive.venue} · ${drive.area}, ${drive.city}',
            style: AppTypography.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              StatusPill(
                label: t.bloodWalkIn,
                color: AppColors.live,
                icon: Icons.how_to_reg_rounded,
              ),
              if (drive.vanId != null)
                StatusPill(
                  label: t.bloodWithVan(drive.vanId!),
                  color: AppColors.teal,
                  icon: Icons.local_shipping_rounded,
                  useDataFont: true,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: t.directions,
            icon: Icons.directions_rounded,
            size: AppButtonSize.medium,
            variant: AppButtonVariant.outline,
            onPressed: () => ExternalActions.directions(
              context,
              latitude: drive.latitude,
              longitude: drive.longitude,
              label: '${drive.title}, ${drive.venue}',
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- receive
class _ReceiveSection extends StatelessWidget {
  const _ReceiveSection({
    required this.data,
    required this.group,
    required this.selected,
    required this.onSelect,
  });

  final _BankData data;
  final BloodGroup? group;
  final BloodBankCentre? selected;
  final ValueChanged<BloodBankCentre> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);
    final stock = data.stock;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (group != null && stock != null) ...[
          _NetworkStockCard(group: group!, stock: stock),
          if (data.compatible.length > 1) ...[
            const SizedBox(height: AppSpacing.sm),
            _CompatibleCard(group: group!, compatible: data.compatible),
          ],
          const SizedBox(height: AppSpacing.lg),
        ],
        SectionLabel(t.bloodAvailability),
        const SizedBox(height: AppSpacing.sm),
        for (final centre in data.centres)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _CentreCard(
              centre: centre,
              group: group,
              selected: centre.id == selected?.id,
              onTap: () => onSelect(centre),
            ),
          ),
      ],
    );
  }
}

/// One number, across the whole AIIMS network.
///
/// A single bank being out is not the same thing as the city being out, and
/// the difference is what decides whether somebody starts making calls.
class _NetworkStockCard extends StatelessWidget {
  const _NetworkStockCard({required this.group, required this.stock});

  final BloodGroup group;
  final ({int units, int centres, BloodStockLevel level}) stock;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.blood, AppColors.bloodDeep],
        ),
        borderRadius: AppRadius.card,
        boxShadow: AppShadows.button(AppColors.blood),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: AppRadius.iconTile,
            ),
            child: Text(
              group.label,
              style: AppTypography.dataLarge.copyWith(
                color: Colors.white,
                fontSize: 19,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stock.level.label(t),
                  style: AppTypography.textTheme.titleLarge!.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t.bloodNetworkStock(stock.units, stock.centres),
                  style: AppTypography.textTheme.bodySmall!.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The groups a patient can also be given, and which of them are actually
/// on a shelf. Told to a relative who has just been handed one letter and
/// assumes it is the only one that will do.
class _CompatibleCard extends StatelessWidget {
  const _CompatibleCard({required this.group, required this.compatible});

  final BloodGroup group;
  final List<BloodGroup> compatible;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.bloodAlsoWorks(group.label),
            style: AppTypography.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final other in compatible)
                BloodGroupBadge(
                  group: other,
                  color: other == group ? AppColors.blood : AppColors.teal,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            t.bloodAlsoWorksNote,
            style: AppTypography.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// One AIIMS centre, as a thing to choose.
///
/// It used to carry the institute's full name, its street address, its
/// counter hours, when the shelf was last counted, and two buttons — and
/// three of those stacked up came to a wall of grey text with a tap target
/// buried in it. Picking a centre is the one job this card has, so it now
/// answers only what a choice turns on: who, how far, and how much of your
/// group is there. The address and the phone number matter after the
/// choice, and that is where they now live.
class _CentreCard extends StatelessWidget {
  const _CentreCard({
    required this.centre,
    required this.group,
    required this.selected,
    required this.onTap,
  });

  final BloodBankCentre centre;
  final BloodGroup? group;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);
    final services = AppServices.of(context);
    final double distance = centre.distanceKmFrom(
      services.location.latitude,
      services.location.longitude,
    );

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: selected ? AppColors.bloodSurface : AppColors.surface,
            borderRadius: AppRadius.card,
            border: Border.all(
              color: selected ? AppColors.blood : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
            boxShadow: selected ? null : AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AiimsSeal(size: 34),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          centre.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.textTheme.titleLarge!.copyWith(
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${t.kmAway(distance.toStringAsFixed(1))} · '
                          '${centre.hours}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _SelectionDot(selected: selected),
                ],
              ),
              if (group != null) ...[
                const SizedBox(height: AppSpacing.sm),
                _StockRow(centre: centre, group: group!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The tick that says which box is chosen.
///
/// An empty ring rather than nothing at all, so the card reads as one of a
/// set of choices before anybody has made one.
class _SelectionDot extends StatelessWidget {
  const _SelectionDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.fast,
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? AppColors.blood : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.blood : AppColors.borderStrong,
          width: 1.6,
        ),
      ),
      child: selected
          ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
          : null,
    );
  }
}

/// The one shelf, for the one group being asked about.
class _StockRow extends StatelessWidget {
  const _StockRow({required this.centre, required this.group});

  final BloodBankCentre centre;
  final BloodGroup group;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);
    final BloodStockLevel level = centre.levelFor(group);
    final int units = centre.unitsFor(group);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // spaceBetween with two Flexible children rather than a Spacer: the
        // count and the level sit at opposite ends while there is room, and
        // give ground instead of overflowing when there is not.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                units == 0 ? t.bloodNoStockHere : t.bloodUnitsHeld(units),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.titleMedium!.copyWith(
                  color: level.color,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                level.label(t),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: AppTypography.textTheme.labelMedium!.copyWith(
                  fontSize: 11.5,
                  color: level.color,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: level.fill,
            minHeight: 5,
            backgroundColor: AppColors.surfaceMuted,
            valueColor: AlwaysStoppedAnimation(level.color),
          ),
        ),
      ],
    );
  }
}

// -------------------------------------------------------------- action bar
/// The receiving side's footer.
///
/// Carries the call as well as the request, because the two buttons that
/// used to sit inside every centre card belong to the one that was chosen —
/// not to all of them at once.
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.busy,
    required this.hasGroup,
    required this.centre,
    required this.onSubmit,
  });

  final bool busy;
  final bool hasGroup;
  final BloodBankCentre? centre;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);
    final chosen = centre;
    final bool ready = hasGroup && chosen != null;

    final String? hint = hasGroup
        ? (chosen == null ? t.bloodPickCentreFirst : null)
        : t.bloodPickGroupFirst;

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hint != null) ...[
            Text(
              hint,
              style: AppTypography.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Row(
            children: [
              if (chosen != null) ...[
                AppButton(
                  label: t.bloodCallCounter,
                  icon: Icons.call_rounded,
                  variant: AppButtonVariant.outline,
                  expand: false,
                  onPressed: () => ExternalActions.dial(context, chosen.phone),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Expanded(
                child: AppButton(
                  label: t.bloodRequestUnits,
                  icon: Icons.bloodtype_rounded,
                  variant: AppButtonVariant.danger,
                  isLoading: busy,
                  onPressed: ready ? onSubmit : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- slip
/// The confirmation: one reference number, big enough to read out.
class _RequestSlip extends StatelessWidget {
  const _RequestSlip({required this.request, required this.onBack});

  final BloodRequest request;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.xl),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: AppMotion.slow,
                curve: AppMotion.emphasised,
                builder: (context, value, child) =>
                    Transform.scale(scale: 0.7 + 0.3 * value, child: child),
                child: Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.bloodSurface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.bloodtype_rounded,
                      size: 40,
                      color: AppColors.blood,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                t.bloodRequestRaised,
                style: AppTypography.textTheme.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                t.bloodRequestNextSteps,
                style: AppTypography.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),

              _ReferenceCard(request: request),
              const SizedBox(height: AppSpacing.md),
              const AiimsPartnerCard(compact: true),
              const SizedBox(height: AppSpacing.xl),

              AppButton(
                label: t.bloodBackToBank,
                variant: AppButtonVariant.outline,
                onPressed: onBack,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: t.done,
                variant: AppButtonVariant.ghost,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard({required this.request});

  final BloodRequest request;

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.blood.withValues(alpha: 0.3)),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Text(
            t.bloodShowAtCounter.toUpperCase(),
            style: AppTypography.eyebrow,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            request.reference,
            style: AppTypography.dataLarge.copyWith(
              fontSize: 26,
              color: AppColors.bloodDeep,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(color: AppColors.divider),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              BloodGroupBadge(group: request.group),
              const SizedBox(width: AppSpacing.xs),
              Text(
                t.bloodUnitsHeld(request.units),
                style: AppTypography.textTheme.labelMedium,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  request.name,
                  textAlign: TextAlign.end,
                  style: AppTypography.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            request.place,
            style: AppTypography.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- loading
class _LoadingBlock extends StatelessWidget {
  const _LoadingBlock();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Skeleton(height: 92, radius: AppRadius.lg),
        SizedBox(height: AppSpacing.sm),
        Skeleton(height: 148, radius: AppRadius.lg),
        SizedBox(height: AppSpacing.sm),
        Skeleton(height: 148, radius: AppRadius.lg),
      ],
    );
  }
}
