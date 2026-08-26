import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_page_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../data/models/healthcare_van.dart';

/// Signing off: stop broadcasting, close the service list, file the report.
///
/// The numbers are already known by the time anyone reaches this screen, so
/// they are shown rather than asked for. The only thing the operator has to
/// write is what the numbers cannot say.
class OperatorEndDutyScreen extends StatefulWidget {
  const OperatorEndDutyScreen({super.key});

  @override
  State<OperatorEndDutyScreen> createState() => _OperatorEndDutyScreenState();
}

class _OperatorEndDutyScreenState extends State<OperatorEndDutyScreen> {
  final _notes = TextEditingController();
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
    _notes.dispose();
    super.dispose();
  }

  Future<void> _endShift(HealthcareVan? van) async {
    final services = AppServices.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'End today\'s duty?',
          style: AppTypography.textTheme.titleLarge,
        ),
        content: Text(
          'Your van stops showing on the public app and today\'s services are '
          'closed.',
          style: AppTypography.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay on duty'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'End duty',
              style: TextStyle(color: AppColors.alert),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final duty = services.duty;
    // The order matters: stop broadcasting first, so nothing is advertised
    // after the van has closed.
    duty.endRoute();
    duty.closeAllServices((van?.services ?? const []).map((s) => s.id));
    duty.submitReport(_notes.text.trim());
    duty.endDuty();

    HapticFeedback.heavyImpact();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.operatorHome, (route) => route.isFirst);
  }

  Future<void> _signOut() async {
    final services = AppServices.of(context);
    services.duty.resetShift();
    services.queue.reset();
    services.equipment.reset();
    AppScope.read(context).end();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServices.of(context);
    final duty = services.duty;
    final queue = services.queue;
    final equipment = services.equipment;

    return FutureBuilder<HealthcareVan?>(
      future: _future,
      builder: (context, snapshot) {
        final van = snapshot.data;

        return ListenableBuilder(
          listenable: Listenable.merge([duty, queue, equipment]),
          builder: (context, _) => AppPageScaffold(
            title: duty.onDuty ? 'End duty' : 'Shift finished',
            subtitle: duty.onDuty
                ? 'Check the day over, then sign off.'
                : 'Today is filed. You can sign out.',
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.md,
                  AppSpacing.gutter,
                  AppSpacing.xxl,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ReportCard(
                        rows: [
                          ('Time on duty', duty.elapsedLabel),
                          (
                            'Stops covered',
                            '${duty.stopsCovered} of ${duty.stopCount}',
                          ),
                          ('Patients registered', '${queue.registeredCount}'),
                          ('Completed', '${queue.completedCount}'),
                          ('No shows', '${queue.noShowCount}'),
                          ('Emergencies', '${queue.emergencyCount}'),
                          (
                            'Equipment flagged',
                            '${equipment.needsAttentionCount}',
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      Text(
                        'Anything worth noting?',
                        style: AppTypography.textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Stock that ran out, a stop you could not reach, '
                        'anything the office should know.',
                        style: AppTypography.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: 'Notes for the organisation',
                        controller: _notes,
                        hint: 'Optional',
                        enabled: duty.onDuty,
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      if (duty.onDuty)
                        AppButton(
                          label: 'Stop location and end duty',
                          icon: Icons.power_settings_new_rounded,
                          variant: AppButtonVariant.outline,
                          onPressed: () => _endShift(van),
                        )
                      else ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: const BoxDecoration(
                            color: AppColors.liveSurface,
                            borderRadius: AppRadius.card,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.live,
                                size: 22,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  duty.isReportSubmitted
                                      ? 'Report submitted. Location sharing is off.'
                                      : 'Location sharing is off.',
                                  style: AppTypography.textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          label: 'Sign out',
                          icon: Icons.logout_rounded,
                          onPressed: _signOut,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.rows});

  final List<(String, String)> rows;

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
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Divider(height: 1, color: AppColors.divider),
              ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    rows[i].$1,
                    style: AppTypography.textTheme.bodyMedium,
                  ),
                ),
                Text(
                  rows[i].$2,
                  style: AppTypography.textTheme.titleMedium!.copyWith(
                    fontFamily: AppTypography.data,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
