import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_actions.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_page_scaffold.dart';

/// How to use ArogyaPath, in the order a first-time user meets it.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const List<(IconData, String, String)> _steps = [
    (
      Icons.place_rounded,
      'Find a van',
      'Open the map to see healthcare vans around you. Green means it is '
          'seeing patients right now.',
    ),
    (
      Icons.touch_app_rounded,
      'Check what it offers',
      'Tap a van to see what it treats, its timings and where it goes next.',
    ),
    (
      Icons.directions_rounded,
      'Get directions',
      'Directions open in your phone\'s maps app. Walk up to the van. No '
          'appointment is needed.',
    ),
    (
      Icons.rate_review_outlined,
      'Tell us how it went',
      'Leave feedback after your visit. It goes to the organisation running '
          'the van.',
    ),
  ];

  static const List<(String, String)> _faqs = [
    (
      'Do I have to pay?',
      'Government and NGO vans are free. A few hospital outreach vans charge '
          'a subsidised fee, and the app says so on the service.',
    ),
    (
      'Do I need an ID or documents?',
      'No. You can walk up to any van without ID. Bring a child\'s '
          'immunisation card if you have one.',
    ),
    (
      'Is HIV testing really confidential?',
      'Yes. Testing is free, no name or ID is required, and the result is not '
          'shared with anyone: not family, not employers.',
    ),
    (
      'Why does a van show as moving?',
      'Vans travel a route through the day. "On the way" means it is between '
          'stops. Check the route to see where it goes next.',
    ),
    (
      'What if there is no van near me?',
      'Search by area to see the whole network, or check Today\'s services. '
          'Vans reach different areas on different days.',
    ),
    (
      'Is this an ambulance service?',
      'No. These are mobile healthcare vans for check-ups, tests, medicines '
          'and counselling. For an emergency call 112.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      title: 'Help',
      subtitle: 'How ArogyaPath works, and answers to common questions.',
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
              const Text(
                'GETTING CARE IN FOUR STEPS',
                style: AppTypography.eyebrow,
              ),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < _steps.length; i++)
                _StepRow(
                  index: i + 1,
                  icon: _steps[i].$1,
                  title: _steps[i].$2,
                  detail: _steps[i].$3,
                  isLast: i == _steps.length - 1,
                ),

              const SizedBox(height: AppSpacing.lg),
              const Text('COMMON QUESTIONS', style: AppTypography.eyebrow),
              const SizedBox(height: AppSpacing.sm),
              for (final (question, answer) in _faqs)
                _FaqTile(question: question, answer: answer),

              const SizedBox(height: AppSpacing.xl),
              const _SupportCard(),
            ],
          ),
        ),
      ],
    );
  }
}

/// Numbered because these really are a sequence — you cannot get directions
/// to a van you have not found.
class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.index,
    required this.icon,
    required this.title,
    required this.detail,
    required this.isLast,
  });

  final int index;
  final IconData icon;
  final String title;
  final String detail;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.teal.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.teal.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  '$index',
                  style: AppTypography.dataMedium.copyWith(
                    color: AppColors.tealDeep,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: AppColors.divider,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 15, color: AppColors.navySoft),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          title,
                          style: AppTypography.textTheme.titleLarge!.copyWith(
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(detail, style: AppTypography.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AnimatedContainer(
        duration: AppMotion.fast,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: _open
                ? AppColors.teal.withValues(alpha: 0.3)
                : AppColors.border,
          ),
        ),
        child: Column(
          children: [
            InkWell(
              onTap: () => setState(() => _open = !_open),
              borderRadius: AppRadius.card,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.question,
                        style: AppTypography.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: AppMotion.fast,
                      child: const Icon(
                        Icons.expand_more_rounded,
                        size: 20,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.answer,
                    style: AppTypography.textTheme.bodyMedium,
                  ),
                ),
              ),
              crossFadeState: _open
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: AppMotion.base,
              sizeCurve: AppMotion.standard,
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Still stuck?',
            style: AppTypography.textTheme.titleLarge!.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 3),
          Text(
            'The national health helpline can answer medical questions and '
            'point you to the nearest centre.',
            style: AppTypography.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Call 1075',
                  icon: Icons.call_rounded,
                  size: AppButtonSize.medium,
                  onPressed: () => ExternalActions.dial(context, '1075'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'All contacts',
                  size: AppButtonSize.medium,
                  variant: AppButtonVariant.outline,
                  onPressed: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.emergencyContacts),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
