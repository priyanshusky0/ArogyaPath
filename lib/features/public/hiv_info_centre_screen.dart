import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_actions.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_feedback.dart';
import '../../data/models/service_category.dart';
import '../../core/widgets/app_page_scaffold.dart';

/// The HIV/AIDS information centre.
///
/// Built for someone who may be frightened, in a hurry, and using a phone
/// that is not theirs: the helpline is the first thing on the screen, nothing
/// requires an account, and every route out leads to a free, confidential
/// service on a real van.
class HivInfoCentreScreen extends StatelessWidget {
  const HivInfoCentreScreen({super.key});

  static const List<(String, String)> _facts = [
    ('1 tablet a day', 'is what treatment usually looks like'),
    ('Undetectable', 'means HIV cannot be passed on through sex'),
    ('30 minutes', 'is how long a rapid test takes'),
    ('₹0', 'is what testing and treatment cost in India'),
  ];

  @override
  Widget build(BuildContext context) {
    final journey = AppServices.of(context).content.hivJourney();

    return AppPageScaffold(
      title: 'HIV/AIDS information',
      subtitle: 'Free, confidential, and no account needed.',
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
              const _HelplineCard(),
              const SizedBox(height: AppSpacing.xl),

              const Text('QUICK ACTIONS', style: AppTypography.eyebrow),
              const SizedBox(height: AppSpacing.sm),
              const _QuickActions(),
              const SizedBox(height: AppSpacing.xl),

              const Text('THE FACTS', style: AppTypography.eyebrow),
              const SizedBox(height: AppSpacing.sm),
              const _FactSheet(facts: _facts),
              const SizedBox(height: AppSpacing.xl),

              const Text('READ MORE', style: AppTypography.eyebrow),
              const SizedBox(height: AppSpacing.sm),
              for (final topic in journey)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: _TopicTile(
                    icon: topic.icon,
                    title: topic.title,
                    summary: topic.summary,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.awarenessTopic, arguments: topic.id),
                  ),
                ),

              const SizedBox(height: AppSpacing.lg),
              const _LanguageNote(),
            ],
          ),
        ),
      ],
    );
  }
}

/// First on the screen, because a person in distress should not have to
/// scroll to find a human being.
class _HelplineCard extends StatelessWidget {
  const _HelplineCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.tealDeep, AppColors.navy],
        ),
        borderRadius: AppRadius.card,
        boxShadow: AppShadows.raised,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.headset_mic_rounded,
                size: 19,
                color: Colors.white,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Talk to someone now',
                style: AppTypography.textTheme.titleLarge!.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'The National AIDS helpline is free, answers around the clock, '
            'and never asks who you are.',
            style: AppTypography.textTheme.bodyMedium!.copyWith(
              color: Colors.white.withValues(alpha: 0.86),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Call 1097',
                  icon: Icons.call_rounded,
                  variant: AppButtonVariant.accent,
                  onPressed: () => ExternalActions.dial(context, '1097'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _GhostAction(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Chat',
                onTap: () => AppFeedback.info(
                  context,
                  'Chat support opens when ArogyaPath connects to NGO '
                  'counsellors. Call 1097 to speak to someone now.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GhostAction extends StatelessWidget {
  const _GhostAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: AppRadius.field,
          border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(width: 7),
            Text(
              label,
              style: AppTypography.textTheme.labelLarge!.copyWith(
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double tile = (constraints.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            SizedBox(
              width: tile,
              child: _QuickTile(
                icon: Icons.biotech_rounded,
                label: 'Find nearest testing',
                colour: AppColors.alert,
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.nearbyVans,
                  arguments: ServiceCategory.hivTesting,
                ),
              ),
            ),
            SizedBox(
              width: tile,
              child: _QuickTile(
                icon: Icons.forum_rounded,
                label: 'Talk to a counsellor',
                colour: AppColors.teal,
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.nearbyVans,
                  arguments: ServiceCategory.counselling,
                ),
              ),
            ),
            SizedBox(
              width: tile,
              child: _QuickTile(
                icon: Icons.ios_share_rounded,
                label: 'Share awareness',
                colour: AppColors.info,
                onTap: () => ExternalActions.copy(
                  context,
                  'HIV testing is free, confidential and takes 30 minutes. '
                  'Find a mobile healthcare van near you on ArogyaPath. '
                  'National AIDS helpline: 1097.',
                  message: 'Copied. Paste it into any chat to share.',
                ),
              ),
            ),
            SizedBox(
              width: tile,
              child: _QuickTile(
                icon: Icons.bookmark_add_outlined,
                label: 'Save contacts',
                colour: AppColors.navy,
                onTap: () => Navigator.of(
                  context,
                ).pushNamed(AppRoutes.emergencyContacts),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.colour,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color colour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: colour),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                label,
                style: AppTypography.textTheme.titleMedium!.copyWith(
                  fontSize: 13.5,
                ),
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Four numbers that answer the questions people are too worried to ask.
class _FactSheet extends StatelessWidget {
  const _FactSheet({required this.facts});

  final List<(String, String)> facts;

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
          for (var i = 0; i < facts.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 116,
                  child: Text(
                    facts[i].$1,
                    style: AppTypography.textTheme.titleLarge!.copyWith(
                      fontSize: 16,
                      color: AppColors.tealDeep,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      facts[i].$2,
                      style: AppTypography.textTheme.bodyMedium,
                    ),
                  ),
                ),
              ],
            ),
            if (i != facts.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Divider(height: 1, color: AppColors.divider),
              ),
          ],
        ],
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({
    required this.icon,
    required this.title,
    required this.summary,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.teal),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.textTheme.titleMedium),
                  const SizedBox(height: 1),
                  Text(summary, style: AppTypography.textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageNote extends StatelessWidget {
  const _LanguageNote();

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
            Icons.translate_rounded,
            size: 15,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'Hindi and other local languages are being added. Counsellors '
              'on the vans already speak Hindi.',
              style: AppTypography.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
