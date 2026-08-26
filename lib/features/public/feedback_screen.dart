import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../data/models/feedback_entry.dart';
import '../../data/models/healthcare_van.dart';
import '../../core/widgets/app_page_scaffold.dart';
import '../../l10n/app_localizations.dart';

/// Feedback on a van visit, or on the app itself.
///
/// The proposal names feedback as a core beneficiary feature: it is how
/// organisations learn whether a van actually arrived, whether medicines were
/// there, and whether the information in the app was right.
///
/// Deliberately short. Someone standing outside a van will give a rating and
/// two taps; they will not fill in a form.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key, this.van});

  /// Null when the feedback is about the app rather than a specific van.
  final HealthcareVan? van;

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController _comment = TextEditingController();
  final Set<FeedbackTopic> _topics = {};

  int _rating = 0;
  bool _busy = false;
  bool _done = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    final services = AppServices.of(context);
    final entry = services.feedback.submit(
      rating: _rating,
      topics: _topics,
      comment: _comment.text,
      vanId: widget.van?.id,
      vanName: widget.van?.name,
    );
    services.notifications.addFeedbackAcknowledgement(
      subject: entry.subject(AppText.of(context)),
    );

    HapticFeedback.mediumImpact();
    setState(() {
      _busy = false;
      _done = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String subject = widget.van?.name ?? 'ArogyaPath';

    if (_done) return _ThankYou(subject: subject);

    return AppPageScaffold(
      title: 'Share your feedback',
      subtitle: widget.van == null
          ? 'Tell us how the app is working for you.'
          : 'How was your visit to $subject?',
      bottomBar: _SubmitBar(
        enabled: _rating > 0,
        busy: _busy,
        onSubmit: _submit,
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
              _RatingCard(
                rating: _rating,
                onChanged: (value) => setState(() => _rating = value),
              ),
              const SizedBox(height: AppSpacing.lg),

              Text(
                'What stood out?',
                style: AppTypography.textTheme.titleLarge!.copyWith(
                  fontSize: 16.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Optional. Pick anything that applies.',
                style: AppTypography.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final topic in FeedbackTopic.values)
                    _TopicChip(
                      label: topic.label(AppText.of(context)),
                      selected: _topics.contains(topic),
                      onTap: () => setState(() {
                        if (!_topics.remove(topic)) _topics.add(topic);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              Text(
                'Anything else?',
                style: AppTypography.textTheme.titleLarge!.copyWith(
                  fontSize: 16.5,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _comment,
                maxLines: 4,
                maxLength: 400,
                cursorColor: AppColors.teal,
                style: const TextStyle(
                  fontFamily: AppTypography.display,
                  fontSize: 15,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'In your own words. What worked, what did not.',
                  counterText: '',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const _PrivacyNote(),
            ],
          ),
        ),
      ],
    );
  }
}

class _RatingCard extends StatelessWidget {
  const _RatingCard({required this.rating, required this.onChanged});

  final int rating;
  final ValueChanged<int> onChanged;

  static const List<String> _words = [
    'Very poor',
    'Poor',
    'Alright',
    'Good',
    'Very good',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.lg,
        horizontal: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(i);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: AnimatedScale(
                      scale: rating == i ? 1.12 : 1,
                      duration: AppMotion.fast,
                      child: Icon(
                        i <= rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 38,
                        color: i <= rating
                            ? AppColors.warn
                            : AppColors.borderStrong,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            rating == 0 ? 'Tap to rate' : _words[rating - 1],
            style: AppTypography.textTheme.titleMedium!.copyWith(
              color: rating == 0 ? AppColors.textTertiary : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + 2,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : AppColors.surface,
          borderRadius: AppRadius.chip,
          border: Border.all(
            color: selected ? AppColors.navy : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check_rounded, size: 14, color: Colors.white),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: AppTypography.textTheme.titleMedium!.copyWith(
                fontSize: 13.5,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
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
          Icons.lock_outline_rounded,
          size: 14,
          color: AppColors.textTertiary,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            'Feedback is anonymous. It goes to the organisation running the '
            'van so they can fix what is not working.',
            style: AppTypography.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _SubmitBar extends StatelessWidget {
  const _SubmitBar({
    required this.enabled,
    required this.busy,
    required this.onSubmit,
  });

  final bool enabled;
  final bool busy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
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
      child: AppButton(
        label: 'Send feedback',
        icon: Icons.send_rounded,
        variant: AppButtonVariant.accent,
        isLoading: busy,
        onPressed: enabled ? onSubmit : null,
      ),
    );
  }
}

class _ThankYou extends StatelessWidget {
  const _ThankYou({required this.subject});

  final String subject;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: AppMotion.slow,
                curve: AppMotion.emphasised,
                builder: (context, t, child) =>
                    Transform.scale(scale: 0.7 + 0.3 * t, child: child),
                child: Container(
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.live.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 42,
                    color: AppColors.live,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Thank you',
                style: AppTypography.textTheme.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Your feedback on $subject has been recorded and will reach '
                'the organisation running it.',
                style: AppTypography.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Done',
                expand: false,
                variant: AppButtonVariant.outline,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
