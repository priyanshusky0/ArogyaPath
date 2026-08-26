import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_page_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../data/models/healthcare_van.dart';
import '../../data/models/queue_entry.dart';
import '../../data/models/van_service.dart';

/// Registers someone at the van and issues their token.
///
/// The token is shown before the form is filled in, so the operator can write
/// it on the slip while they talk rather than afterwards. Emergencies are
/// registered the same way but go to the front of the queue: the number on
/// the slip never changes, only the order people are called in.
class OperatorRegisterScreen extends StatefulWidget {
  const OperatorRegisterScreen({super.key});

  @override
  State<OperatorRegisterScreen> createState() => _OperatorRegisterScreenState();
}

class _OperatorRegisterScreenState extends State<OperatorRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _phone = TextEditingController();

  PatientType _type = PatientType.walkIn;
  String _gender = 'Female';
  VanService? _service;
  bool _emergency = false;

  late Future<HealthcareVan?> _future;

  @override
  void initState() {
    super.initState();
    final session = AppScope.read(context).session;
    _future = AppServices.of(
      context,
    ).vans.vanById(session?.assignedVanId ?? 'DL-MHV-014');
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit(List<VanService> services) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_service == null) return;

    final queue = AppServices.of(context).queue;
    final entry = queue.register(
      name: _name.text.trim(),
      age: int.tryParse(_age.text.trim()) ?? 0,
      gender: _gender,
      phone: _phone.text.trim(),
      type: _type,
      serviceId: _service!.id,
      serviceName: _service!.name,
      isEmergency: _emergency,
    );

    HapticFeedback.mediumImpact();
    _showToken(entry);
  }

  Future<void> _showToken(QueueEntry entry) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      isDismissible: false,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _emergency
                      ? AppColors.alertSurface
                      : AppColors.liveSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _emergency
                      ? Icons.emergency_rounded
                      : Icons.confirmation_number_rounded,
                  size: 28,
                  color: _emergency ? AppColors.alert : AppColors.live,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Token issued', style: AppTypography.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                entry.token,
                style: AppTypography.textTheme.displaySmall!.copyWith(
                  fontFamily: AppTypography.data,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${entry.name} for ${entry.serviceName}',
                style: AppTypography.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Register another',
                variant: AppButtonVariant.outline,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: 'Go to queue',
                icon: Icons.people_alt_rounded,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).pop(true);
                },
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted) return;
    _formKey.currentState?.reset();
    _name.clear();
    _age.clear();
    _phone.clear();
    setState(() {
      _service = null;
      _emergency = false;
      _type = PatientType.walkIn;
    });
  }

  @override
  Widget build(BuildContext context) {
    final queue = AppServices.of(context).queue;

    return FutureBuilder<HealthcareVan?>(
      future: _future,
      builder: (context, snapshot) {
        final services = snapshot.data?.services ?? const <VanService>[];

        return AppPageScaffold(
          title: 'Register patient',
          subtitle: 'Take details, then hand over the token.',
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.md,
                AppSpacing.gutter,
                AppSpacing.xxl,
              ),
              sliver: SliverToBoxAdapter(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListenableBuilder(
                        listenable: queue,
                        builder: (context, _) => _NextToken(
                          token: queue.nextToken,
                          emergency: _emergency,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      const _Label('How did they arrive?'),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          for (final type in PatientType.values) ...[
                            Expanded(
                              child: _ChoiceTile(
                                label: type.label,
                                icon: type == PatientType.walkIn
                                    ? Icons.directions_walk_rounded
                                    : Icons.event_available_rounded,
                                selected: _type == type,
                                onTap: () => setState(() => _type = type),
                              ),
                            ),
                            if (type != PatientType.values.last)
                              const SizedBox(width: AppSpacing.xs),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      const _Label('Patient details'),
                      const SizedBox(height: AppSpacing.xs),
                      AppTextField(
                        label: 'Full name',
                        controller: _name,
                        hint: 'As they say it',
                        prefixIcon: Icons.person_outline_rounded,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter a name'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 110,
                            child: AppTextField(
                              label: 'Age',
                              controller: _age,
                              hint: 'Years',
                              keyboardType: TextInputType.number,
                              maxLength: 3,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (v) {
                                final n = int.tryParse(v?.trim() ?? '');
                                if (n == null || n <= 0 || n > 120) {
                                  return 'Check age';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Gender',
                                  style: AppTypography.textTheme.labelMedium!
                                      .copyWith(color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    for (final g in const [
                                      'Female',
                                      'Male',
                                      'Other',
                                    ])
                                      _MiniChoice(
                                        label: g,
                                        selected: _gender == g,
                                        onTap: () =>
                                            setState(() => _gender = g),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: 'Mobile number',
                        controller: _phone,
                        hint: '10-digit number',
                        prefixIcon: Icons.phone_outlined,
                        prefixText: '+91 ',
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        useDataFont: true,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => (v == null || v.trim().length != 10)
                            ? 'Enter 10 digits'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      const _Label('Which service?'),
                      const SizedBox(height: AppSpacing.xs),
                      if (services.isEmpty)
                        Text(
                          'Loading today\'s services...',
                          style: AppTypography.textTheme.bodyMedium,
                        )
                      else
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final s in services)
                              _MiniChoice(
                                label: s.name,
                                selected: _service?.id == s.id,
                                onTap: () => setState(() => _service = s),
                              ),
                          ],
                        ),
                      if (_service == null && services.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Pick the service they came for.',
                          style: AppTypography.textTheme.bodySmall!.copyWith(
                            color: AppColors.warn,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),

                      _EmergencyToggle(
                        on: _emergency,
                        onChanged: () {
                          HapticFeedback.selectionClick();
                          setState(() => _emergency = !_emergency);
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      AppButton(
                        label: 'Assign token',
                        icon: Icons.confirmation_number_outlined,
                        variant: AppButtonVariant.accent,
                        onPressed: services.isEmpty
                            ? null
                            : () => _submit(services),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTypography.textTheme.labelMedium!.copyWith(
      color: AppColors.textTertiary,
      letterSpacing: 0.6,
    ),
  );
}

class _NextToken extends StatelessWidget {
  const _NextToken({required this.token, required this.emergency});

  final String token;
  final bool emergency;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: emergency ? AppColors.alertSurface : AppColors.surfaceMuted,
        borderRadius: AppRadius.card,
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Next token', style: AppTypography.textTheme.bodySmall),
              Text(
                token,
                style: AppTypography.textTheme.headlineMedium!.copyWith(
                  fontFamily: AppTypography.data,
                  color: emergency ? AppColors.alert : AppColors.ink,
                ),
              ),
            ],
          ),
          const Spacer(),
          Flexible(
            child: Text(
              emergency
                  ? 'Goes to the front of the queue.'
                  : 'Write this on the slip.',
              style: AppTypography.textTheme.bodySmall,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm + 2,
            horizontal: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.teal.withValues(alpha: 0.08)
                : AppColors.surface,
            borderRadius: AppRadius.card,
            border: Border.all(
              color: selected ? AppColors.teal : AppColors.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? AppColors.tealDeep : AppColors.textTertiary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTypography.textTheme.titleMedium!.copyWith(
                  color: selected ? AppColors.ink : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniChoice extends StatelessWidget {
  const _MiniChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.chip,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.teal : AppColors.surfaceMuted,
            borderRadius: AppRadius.chip,
          ),
          child: Text(
            label,
            style: AppTypography.textTheme.labelMedium!.copyWith(
              color: selected ? AppColors.textOnDark : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmergencyToggle extends StatelessWidget {
  const _EmergencyToggle({required this.on, required this.onChanged});

  final bool on;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.fast,
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: on ? AppColors.alertSurface : AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: on ? AppColors.alert : AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.emergency_outlined,
            size: 20,
            color: on ? AppColors.alert : AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emergency case',
                  style: AppTypography.textTheme.titleMedium,
                ),
                const SizedBox(height: 1),
                Text(
                  'Seen before everyone still waiting.',
                  style: AppTypography.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Switch(
            value: on,
            onChanged: (_) => onChanged(),
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.alert,
          ),
        ],
      ),
    );
  }
}
