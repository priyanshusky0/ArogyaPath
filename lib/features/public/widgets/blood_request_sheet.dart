import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../data/models/blood_bank.dart';
import '../../../l10n/app_localizations.dart';
import 'blood_group_grid.dart';

/// What a request sheet came back with.
typedef BloodRequestDetails = ({String name, String mobile, int units});

/// Collects the two things AIIMS needs before units can be held: a name to
/// call out, and a number to call back on.
///
/// Only the receiving side ever opens this. A donor is asked for nothing in
/// advance — they read where the camp is and turn up — because a form
/// standing between somebody and an act of generosity is a form that loses
/// donors.
///
/// Asked in a sheet rather than inline, because until this point the screen
/// is something a person reads, and a form left open at the bottom of a page
/// someone is only reading makes the page feel like paperwork.
class BloodRequestSheet extends StatefulWidget {
  const BloodRequestSheet({
    super.key,
    required this.group,
    required this.place,
    this.initialName,
  });

  final BloodGroup group;

  /// The centre this is against, echoed back so nobody raises a request
  /// against the wrong counter.
  final String place;

  /// The name already on this phone, if the reader set one.
  final String? initialName;

  static Future<BloodRequestDetails?> show(
    BuildContext context, {
    required BloodGroup group,
    required String place,
    String? initialName,
  }) {
    return showModalBottomSheet<BloodRequestDetails>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BloodRequestSheet(
        group: group,
        place: place,
        initialName: initialName,
      ),
    );
  }

  @override
  State<BloodRequestSheet> createState() => _BloodRequestSheetState();
}

class _BloodRequestSheetState extends State<BloodRequestSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initialName ?? '',
  );
  final TextEditingController _mobile = TextEditingController();

  int _units = 1;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _name.text.trim();
    // Name first: it is the field above, and reporting the lower one while
    // the upper one is also empty sends someone to the wrong place.
    final String? error =
        Validators.name(_name.text) ?? Validators.mobile(_mobile.text);

    setState(() => _error = error);
    if (error != null) return;

    FocusScope.of(context).unfocus();
    HapticFeedback.mediumImpact();
    Navigator.of(
      context,
    ).pop((name: name, mobile: _mobile.text.trim(), units: _units));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppText.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.sheetTop,
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.sm,
          AppSpacing.gutter,
          AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              Row(
                children: [
                  BloodGroupBadge(group: widget.group),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      t.bloodRequestUnits,
                      style: AppTypography.textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(widget.place, style: AppTypography.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.lg),

              AppTextField(
                label: t.bloodYourName,
                controller: _name,
                prefixIcon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: t.bloodMobile,
                controller: _mobile,
                prefixIcon: Icons.call_outlined,
                prefixText: '+91',
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                maxLength: 10,
                useDataFont: true,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onSubmitted: (_) => _submit(),
              ),

              const SizedBox(height: AppSpacing.md),
              Text(
                t.bloodUnitsNeeded,
                style: AppTypography.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              _UnitStepper(
                units: _units,
                onChanged: (value) => setState(() => _units = value),
              ),

              if (_error != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _error!,
                  style: AppTypography.textTheme.bodySmall!.copyWith(
                    color: AppColors.alert,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: t.bloodRequestUnits,
                icon: Icons.bloodtype_rounded,
                variant: AppButtonVariant.danger,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bags asked for. Capped at four: beyond that a counter wants to talk to
/// the treating doctor, not to a form.
class _UnitStepper extends StatelessWidget {
  const _UnitStepper({required this.units, required this.onChanged});

  final int units;
  final ValueChanged<int> onChanged;

  static const int _max = 4;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var n = 1; n <= _max; n++) ...[
          if (n > 1) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(n);
              },
              child: AnimatedContainer(
                duration: AppMotion.fast,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: n == units
                      ? AppColors.blood
                      : AppColors.surfaceMuted,
                  borderRadius: AppRadius.field,
                  border: Border.all(
                    color: n == units ? Colors.transparent : AppColors.border,
                  ),
                ),
                child: Text(
                  '$n',
                  style: AppTypography.dataLarge.copyWith(
                    color: n == units ? Colors.white : AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
