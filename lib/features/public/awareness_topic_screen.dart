import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_actions.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/skeleton.dart';
import '../../data/models/awareness_topic.dart';
import '../../core/widgets/app_page_scaffold.dart';

/// One awareness topic, read top to bottom.
///
/// It always ends on an action. Reading about testing and then being left on
/// a page with nowhere to go is how good health information fails.
class AwarenessTopicScreen extends StatelessWidget {
  const AwarenessTopicScreen({super.key, required this.topicId});

  final String topicId;

  @override
  Widget build(BuildContext context) {
    final topic = AppServices.of(context).content.topicById(topicId);

    if (topic == null) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        body: Center(
          child: EmptyState(
            icon: Icons.article_outlined,
            title: 'Topic not found',
            message: 'This article is no longer available.',
            action: AppButton(
              label: 'Go back',
              expand: false,
              variant: AppButtonVariant.outline,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      );
    }

    return AppPageScaffold(
      title: topic.title,
      subtitle: topic.summary,
      trailing: _ShareButton(topic: topic),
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
              for (final section in topic.sections) ...[
                _Section(section: section),
                const SizedBox(height: AppSpacing.md),
              ],
              const SizedBox(height: AppSpacing.xs),
              if (topic.isSensitive) ...[
                const _ConfidentialNote(),
                const SizedBox(height: AppSpacing.lg),
              ],
              _NextStep(topic: topic),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.section});

  final AwarenessSection section;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.heading,
          style: AppTypography.textTheme.titleLarge!.copyWith(fontSize: 16),
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < section.points.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == section.points.length - 1 ? 0 : AppSpacing.sm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.only(top: 7, right: 10),
                        decoration: const BoxDecoration(
                          color: AppColors.teal,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          section.points[i],
                          style: AppTypography.textTheme.bodyMedium!.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (section.note != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.07),
              borderRadius: AppRadius.field,
              border: Border.all(color: AppColors.teal.withValues(alpha: 0.22)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.priority_high_rounded,
                  size: 16,
                  color: AppColors.tealDeep,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    section.note!,
                    style: AppTypography.textTheme.bodyMedium!.copyWith(
                      color: AppColors.tealDeep,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ConfidentialNote extends StatelessWidget {
  const _ConfidentialNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.infoSurface,
        borderRadius: AppRadius.field,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_rounded, size: 15, color: AppColors.info),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'Testing and counselling on ArogyaPath vans are free and '
              'confidential. No ID is needed.',
              style: AppTypography.textTheme.bodySmall!.copyWith(
                color: AppColors.info,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every topic ends here — one button that turns reading into doing.
class _NextStep extends StatelessWidget {
  const _NextStep({required this.topic});

  final AwarenessTopic topic;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (topic.action != null && topic.linkedCategory != null)
          AppButton(
            label: topic.action!,
            icon: Icons.place_rounded,
            variant: AppButtonVariant.accent,
            onPressed: () => Navigator.of(
              context,
            ).pushNamed(AppRoutes.nearbyVans, arguments: topic.linkedCategory),
          ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Call 1097',
                icon: Icons.call_rounded,
                size: AppButtonSize.medium,
                variant: AppButtonVariant.outline,
                onPressed: () => ExternalActions.dial(context, '1097'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppButton(
                label: 'More topics',
                size: AppButtonSize.medium,
                variant: AppButtonVariant.outline,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ShareButton extends StatelessWidget {
  const _ShareButton({required this.topic});

  final AwarenessTopic topic;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: 'Share',
      icon: Icons.ios_share_rounded,
      size: AppButtonSize.medium,
      variant: AppButtonVariant.outline,
      expand: false,
      onPressed: () {
        final buffer = StringBuffer('${topic.title}, from ArogyaPath\n\n');
        for (final section in topic.sections) {
          buffer.writeln(section.heading);
          for (final point in section.points) {
            buffer.writeln('• $point');
          }
          buffer.writeln();
        }
        buffer.writeln('National AIDS helpline: 1097');
        ExternalActions.copy(
          context,
          buffer.toString(),
          message: 'Copied. Paste it into any chat to share.',
        );
      },
    );
  }
}
