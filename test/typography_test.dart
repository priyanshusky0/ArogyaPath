import 'dart:io';

import 'package:arogya_path/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards against a crash that reached a shipped build.
///
/// `AppTypography.textTheme` defines only the steps the app actually needs,
/// so a slot Material knows about may simply not be there. Writing
/// `textTheme.displaySmall!` against a missing slot analyses cleanly, builds
/// cleanly, and then throws "Null check operator used on a null value" the
/// first time that widget is painted. This test reads the source rather than
/// a hand-kept list, so a new force-unwrap is covered the moment it is
/// written.
TextStyle? _slot(TextTheme theme, String name) => switch (name) {
  'displayLarge' => theme.displayLarge,
  'displayMedium' => theme.displayMedium,
  'displaySmall' => theme.displaySmall,
  'headlineLarge' => theme.headlineLarge,
  'headlineMedium' => theme.headlineMedium,
  'headlineSmall' => theme.headlineSmall,
  'titleLarge' => theme.titleLarge,
  'titleMedium' => theme.titleMedium,
  'titleSmall' => theme.titleSmall,
  'bodyLarge' => theme.bodyLarge,
  'bodyMedium' => theme.bodyMedium,
  'bodySmall' => theme.bodySmall,
  'labelLarge' => theme.labelLarge,
  'labelMedium' => theme.labelMedium,
  'labelSmall' => theme.labelSmall,
  _ => null,
};

void main() {
  test('every text style the app force-unwraps is defined', () {
    final used = <String, List<String>>{};

    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final source = entity.readAsStringSync();
      for (final match in RegExp(
        r'textTheme\.(\w+)!',
      ).allMatches(source)) {
        used.putIfAbsent(match.group(1)!, () => []).add(entity.path);
      }
    }

    expect(used, isNotEmpty, reason: 'Expected to find styles in lib/.');

    final missing = <String>[];
    for (final entry in used.entries) {
      if (_slot(AppTypography.textTheme, entry.key) == null) {
        missing.add('${entry.key} (used in ${entry.value.toSet().join(", ")})');
      }
    }

    expect(
      missing,
      isEmpty,
      reason:
          'These styles are force-unwrapped but not defined in '
          'AppTypography.textTheme, so they crash when painted:\n'
          '${missing.join("\n")}',
    );
  });
}
