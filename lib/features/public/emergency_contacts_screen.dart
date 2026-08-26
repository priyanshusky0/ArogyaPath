import 'package:flutter/material.dart';

import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_actions.dart';
import '../../core/widgets/app_button.dart';
import '../../data/models/emergency_contact.dart';
import '../../core/widgets/app_page_scaffold.dart';
import '../../l10n/app_localizations.dart';

/// Helplines, with the dialler one tap away.
///
/// Tapping never places a call by itself — it opens the dialler with the
/// number filled in, so nobody rings an emergency line by accident.
class EmergencyContactsScreen extends StatelessWidget {
  const EmergencyContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final grouped = AppServices.of(context).content.emergencyByKind();
    final emergency = grouped[EmergencyKind.emergency] ?? const [];
    final rest = Map.of(grouped)..remove(EmergencyKind.emergency);

    return AppPageScaffold(
      title: 'Emergency contacts',
      subtitle: 'Free national helplines, day and night.',
      trailing: _SaveAllButton(grouped: grouped),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md,
            AppSpacing.gutter,
            AppSpacing.xxl,
          ),
          sliver: SliverList.list(
            children: [
              for (final contact in emergency) ...[
                _UrgentCard(contact: contact),
                const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.md),
              for (final entry in rest.entries) ...[
                _KindHeader(kind: entry.key),
                const SizedBox(height: AppSpacing.sm),
                for (final contact in entry.value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _ContactRow(contact: contact),
                  ),
                const SizedBox(height: AppSpacing.md),
              ],
              const _DisclaimerNote(),
            ],
          ),
        ),
      ],
    );
  }
}

class _UrgentCard extends StatelessWidget {
  const _UrgentCard({required this.contact});

  final EmergencyContact contact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC1483B), Color(0xFF9E362B)],
        ),
        borderRadius: AppRadius.card,
        boxShadow: AppShadows.button(AppColors.alert),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: AppRadius.iconTile,
            ),
            child: Text(
              contact.number,
              style: AppTypography.dataLarge.copyWith(
                color: Colors.white,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: AppTypography.textTheme.titleLarge!.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  contact.description,
                  style: AppTypography.textTheme.bodySmall!.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          _CallButton(
            number: contact.number,
            background: Colors.white,
            foreground: AppColors.alert,
          ),
        ],
      ),
    );
  }
}

class _KindHeader extends StatelessWidget {
  const _KindHeader({required this.kind});

  final EmergencyKind kind;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(kind.icon, size: 15, color: kind.color),
        const SizedBox(width: 7),
        Text(
          kind.label(AppText.of(context)).toUpperCase(),
          style: AppTypography.eyebrow.copyWith(color: kind.color),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.contact});

  final EmergencyContact contact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        contact.name,
                        style: AppTypography.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      contact.number,
                      style: AppTypography.dataMedium.copyWith(
                        color: contact.kind.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  contact.description,
                  style: AppTypography.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _CallButton(
            number: contact.number,
            background: contact.kind.color.withValues(alpha: 0.10),
            foreground: contact.kind.color,
          ),
        ],
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({
    required this.number,
    required this.background,
    required this.foreground,
  });

  final String number;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Call $number',
      child: GestureDetector(
        onTap: () => ExternalActions.dial(context, number),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: Icon(Icons.call_rounded, size: 20, color: foreground),
        ),
      ),
    );
  }
}

class _SaveAllButton extends StatelessWidget {
  const _SaveAllButton({required this.grouped});

  final Map<EmergencyKind, List<EmergencyContact>> grouped;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: 'Save all',
      icon: Icons.bookmark_add_outlined,
      size: AppButtonSize.medium,
      variant: AppButtonVariant.outline,
      expand: false,
      onPressed: () {
        final buffer = StringBuffer('ArogyaPath: important numbers\n');
        for (final list in grouped.values) {
          for (final c in list) {
            buffer.writeln('${c.name}: ${c.number}');
          }
        }
        ExternalActions.copy(
          context,
          buffer.toString(),
          message: 'All numbers copied. Paste them anywhere to keep.',
        );
      },
    );
  }
}

class _DisclaimerNote extends StatelessWidget {
  const _DisclaimerNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadius.field,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 15,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'In a life-threatening emergency call 112 first. Mobile '
              'healthcare vans do not provide emergency transport.',
              style: AppTypography.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
