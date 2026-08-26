import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_actions.dart';
import '../../data/models/awareness_topic.dart';
import '../../core/widgets/app_page_scaffold.dart';

/// The awareness hub.
///
/// Built to be scanned, not read. Someone opening this page is usually
/// worried and in a hurry: they need to find the one thing that applies to
/// them and tap it, so the page is a grid of short titles rather than a wall
/// of explanation. The reading happens inside a topic, once they have chosen.
class AwarenessHubScreen extends StatelessWidget {
  const AwarenessHubScreen({super.key, this.showBack = true});

  /// False when shown as a tab rather than a pushed route.
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final topics = AppServices.of(context).content.awarenessTopics();

    return AppPageScaffold(
      showBack: showBack,
      title: 'Health awareness',
      subtitle: 'Short, private answers to common health questions.',
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.xs,
            AppSpacing.gutter,
            AppSpacing.huge,
          ),
          sliver: SliverList.list(
            children: [
              const _HelplineStrip(),
              const SizedBox(height: AppSpacing.lg),
              const _InfoCentreCard(),
              const SizedBox(height: AppSpacing.xxl),

              Text(
                'Topics',
                style: AppTypography.textTheme.titleLarge!.copyWith(
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _TopicGrid(topics: topics),

              const SizedBox(height: AppSpacing.lg),
              const _PrivacyNote(),
            ],
          ),
        ),
      ],
    );
  }
}

/// One tap to a human being, above everything else on the page.
class _HelplineStrip extends StatelessWidget {
  const _HelplineStrip();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => ExternalActions.dial(context, '1097'),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.headset_mic_rounded,
                size: 19,
                color: AppColors.tealDeep,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Talk to someone free',
                    style: AppTypography.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Confidential, any hour',
                    style: AppTypography.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              '1097',
              style: AppTypography.dataLarge.copyWith(
                fontSize: 15,
                color: AppColors.tealDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The HIV information centre keeps its own door, because the people who
/// need it most should not have to scan a grid to find it.
class _InfoCentreCard extends StatelessWidget {
  const _InfoCentreCard();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.hivInfoCentre),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md + 2),
        decoration: const BoxDecoration(
          color: AppColors.navy,
          borderRadius: AppRadius.card,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: AppRadius.iconTile,
              ),
              child: const Icon(
                Icons.favorite_rounded,
                size: 21,
                color: Color(0xFFE8827A),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HIV information centre',
                    style: AppTypography.textTheme.titleLarge!.copyWith(
                      color: Colors.white,
                      fontSize: 16.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Free, anonymous, no account needed.',
                    style: AppTypography.textTheme.bodySmall!.copyWith(
                      color: AppColors.tealLight,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 19,
              color: AppColors.tealLight,
            ),
          ],
        ),
      ),
    );
  }
}

/// Two columns of short titles. No summaries: a paragraph under every tile
/// turns a menu back into an article.
class _TopicGrid extends StatelessWidget {
  const _TopicGrid({required this.topics});

  final List<AwarenessTopic> topics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double tile = (constraints.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final topic in topics)
              SizedBox(
                width: tile,
                child: _TopicTile(topic: topic),
              ),
          ],
        );
      },
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({required this.topic});

  final AwarenessTopic topic;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(
        context,
      ).pushNamed(AppRoutes.awarenessTopic, arguments: topic.id),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.09),
                shape: BoxShape.circle,
              ),
              child: Icon(topic.icon, size: 19, color: AppColors.tealDeep),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              topic.title,
              style: AppTypography.textTheme.titleMedium!.copyWith(height: 1.3),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.visibility_off_rounded,
          size: 14,
          color: AppColors.textTertiary,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            'Nothing you read here is recorded, and no account is needed.',
            style: AppTypography.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
