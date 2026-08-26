import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_services.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';

/// Lets someone change the app's language from a settings row.
///
/// Each language is written in its own script, because the person looking for
/// it cannot necessarily read the other one.
Future<void> showLanguagePicker(BuildContext context) async {
  final store = AppServices.of(context).locale;
  final String current = store.languageCode(context);

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
    builder: (sheetContext) {
      final t = AppText.of(sheetContext);
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.lg,
                AppSpacing.gutter,
                AppSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.language, style: AppTypography.textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    t.languageBlurb,
                    style: AppTypography.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            for (final (code, label) in [
              ('en', t.languageEnglish),
              ('hi', t.languageHindi),
            ])
              ListTile(
                title: Text(label, style: AppTypography.textTheme.titleMedium),
                trailing: current == code
                    ? const Icon(Icons.check_rounded, color: AppColors.teal)
                    : null,
                onTap: () {
                  HapticFeedback.selectionClick();
                  store.set(Locale(code));
                  Navigator.of(sheetContext).pop();
                },
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      );
    },
  );
}
