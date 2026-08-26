import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_services.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';

/// English or Hindi, as a two-up pill.
///
/// Sits on the welcome screen rather than only in a settings page, because
/// someone who cannot read the app cannot navigate to the setting that fixes
/// that. Each option is written in its own script for the same reason: the
/// word "Hindi" is no help to a reader who is looking for हिंदी.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppServices.of(context).locale;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final String current = store.languageCode(context);

        return Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: AppRadius.chip,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Option(
                label: 'EN',
                selected: current == 'en',
                onTap: () => store.set(const Locale('en')),
              ),
              _Option(
                label: 'हिंदी',
                selected: current == 'hi',
                onTap: () => store.set(const Locale('hi')),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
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
        borderRadius: AppRadius.chip,
        onTap: selected
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap();
              },
        child: AnimatedContainer(
          duration: AppMotion.fast,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + 2,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: AppRadius.chip,
          ),
          child: Text(
            label,
            style: AppTypography.textTheme.labelMedium!.copyWith(
              color: selected ? AppColors.ink : AppColors.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}
