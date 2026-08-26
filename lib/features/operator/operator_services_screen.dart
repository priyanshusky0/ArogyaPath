import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_feedback.dart';
import '../../core/widgets/app_page_scaffold.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/healthcare_van.dart';
import '../../data/models/service_category.dart';
import '../../data/models/van_service.dart';
import '../../data/stores/duty_store.dart';

/// What the van is actually running today, and on what terms.
///
/// The operator's job in the workflow: decide which services are on, when
/// they run and how many people they can take, then publish. Publishing is a
/// deliberate step rather than a live save, so a half-finished edit is never
/// what someone across the city is reading.
class OperatorServicesScreen extends StatefulWidget {
  const OperatorServicesScreen({super.key, this.showBack = false});

  final bool showBack;

  @override
  State<OperatorServicesScreen> createState() => _OperatorServicesScreenState();
}

class _OperatorServicesScreenState extends State<OperatorServicesScreen> {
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
  Widget build(BuildContext context) {
    final duty = AppServices.of(context).duty;

    return FutureBuilder<HealthcareVan?>(
      future: _future,
      builder: (context, snapshot) {
        final van = snapshot.data;
        final loading = snapshot.connectionState != ConnectionState.done;

        return ListenableBuilder(
          listenable: duty,
          builder: (context, _) => AppPageScaffold(
            showBack: widget.showBack,
            title: 'Today\'s services',
            subtitle: 'Set what is running, when, and for how many.',
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.md,
                  AppSpacing.gutter,
                  AppSpacing.xxl,
                ),
                sliver: SliverToBoxAdapter(
                  child: loading
                      ? const VanCardSkeleton()
                      : van == null
                      ? const EmptyState(
                          icon: Icons.medical_services_outlined,
                          title: 'No services today',
                          message: 'You have not been rostered on a van.',
                        )
                      : _Body(van: van, duty: duty),
                ),
              ),
            ],
            bottomBar: van == null ? null : _PublishBar(van: van, duty: duty),
          ),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.van, required this.duty});

  final HealthcareVan van;
  final DutyStore duty;

  @override
  Widget build(BuildContext context) {
    final int running = van.services
        .where((s) => !duty.isServicePaused(s.id))
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Summary(running: running, total: van.services.length, duty: duty),
        const SizedBox(height: AppSpacing.md),
        for (final service in van.services)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: _ServiceRow(
              service: service,
              duty: duty,
              paused: duty.isServicePaused(service.id),
              onToggle: () {
                HapticFeedback.selectionClick();
                duty.toggleService(service.id);
              },
            ),
          ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.running,
    required this.total,
    required this.duty,
  });

  final int running;
  final int total;
  final DutyStore duty;

  @override
  Widget build(BuildContext context) {
    final published = duty.publishedAt;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.09),
              borderRadius: AppRadius.iconTile,
            ),
            child: const Icon(
              Icons.medical_services_rounded,
              size: 20,
              color: AppColors.tealDeep,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$running of $total running',
                  style: AppTypography.textTheme.titleLarge!.copyWith(
                    fontSize: 15.5,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  published == null
                      ? 'Not published yet today.'
                      : 'Public app updated at ${TimeOfDay.fromDateTime(published).format(context)}.',
                  style: AppTypography.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.service,
    required this.duty,
    required this.paused,
    required this.onToggle,
  });

  final VanService service;
  final DutyStore duty;
  final bool paused;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final (start, end) = duty.hoursFor(
      service.id,
      service.startTime,
      service.endTime,
    );
    final int capacity = duty.capacityFor(service.id, service.capacity);

    return AnimatedContainer(
      duration: AppMotion.fast,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: paused
                      ? AppColors.surfaceMuted
                      : AppColors.teal.withValues(alpha: 0.09),
                  borderRadius: AppRadius.iconTile,
                ),
                child: Icon(
                  service.category.icon,
                  size: 19,
                  color: paused ? AppColors.textTertiary : AppColors.tealDeep,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: AppTypography.textTheme.titleMedium!.copyWith(
                        color: paused
                            ? AppColors.textTertiary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      paused
                          ? 'Not running today'
                          : '${VanService.formatTime(start)} to ${VanService.formatTime(end)} · $capacity places',
                      style: AppTypography.textTheme.bodySmall!.copyWith(
                        color: paused ? AppColors.warn : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: !paused,
                onChanged: (_) => onToggle(),
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.live,
              ),
            ],
          ),
          if (!paused) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _MiniAction(
                    icon: Icons.schedule_rounded,
                    label: 'Timings',
                    onTap: () => _editHours(context, start, end),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _MiniAction(
                    icon: Icons.groups_rounded,
                    label: 'Capacity',
                    onTap: () => _editCapacity(context, capacity),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static TimeOfDay _parse(String hhmm) {
    final parts = hhmm.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts.first) ?? 9,
      minute: int.tryParse(parts.last) ?? 0,
    );
  }

  static String _format(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _editHours(
    BuildContext context,
    String start,
    String end,
  ) async {
    final newStart = await showTimePicker(
      context: context,
      initialTime: _parse(start),
      helpText: 'Service starts',
    );
    if (newStart == null || !context.mounted) return;

    final newEnd = await showTimePicker(
      context: context,
      initialTime: _parse(end),
      helpText: 'Service ends',
    );
    if (newEnd == null) return;

    duty.setHours(service.id, _format(newStart), _format(newEnd));
    HapticFeedback.selectionClick();
  }

  Future<void> _editCapacity(BuildContext context, int current) async {
    final controller = TextEditingController(text: '$current');
    final chosen = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Places today', style: AppTypography.textTheme.titleLarge),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: 'How many people can be seen',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(int.tryParse(controller.text.trim())),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (chosen == null) return;
    duty.setCapacity(service.id, chosen);
    HapticFeedback.selectionClick();
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.chip,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: AppRadius.chip,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: AppColors.navySoft),
              const SizedBox(width: 5),
              Text(
                label,
                style: AppTypography.textTheme.labelMedium!.copyWith(
                  color: AppColors.navySoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PublishBar extends StatelessWidget {
  const _PublishBar({required this.van, required this.duty});

  final HealthcareVan van;
  final DutyStore duty;

  @override
  Widget build(BuildContext context) {
    final bool pending = duty.hasUnpublishedChanges || duty.publishedAt == null;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.sm,
        AppSpacing.gutter,
        AppSpacing.sm + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: AppButton(
        label: pending ? 'Publish today\'s services' : 'Published',
        icon: pending ? Icons.send_rounded : Icons.check_circle_rounded,
        variant: AppButtonVariant.accent,
        onPressed: !pending
            ? null
            : () {
                duty.publishServices();
                HapticFeedback.mediumImpact();
                AppFeedback.show(
                  context,
                  'Public app updated with today\'s services.',
                );
              },
      ),
    );
  }
}
