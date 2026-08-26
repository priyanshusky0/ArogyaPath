import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arogya_path/core/theme/app_theme.dart';
import 'package:arogya_path/data/stores/locale_store.dart';
import 'package:arogya_path/features/auth/admin_login_screen.dart';
import 'package:arogya_path/features/auth/operator_login_screen.dart';
import 'package:arogya_path/features/auth/widgets/auth_header.dart';
import 'package:arogya_path/l10n/app_localizations.dart';

/// The staff sign-in headers, at the sizes real phones actually run.
///
/// The illustration used to be layered over the wording in a Stack, sized by
/// height with its width left to its own aspect ratio. The van is wide, so it
/// reached back across the column reserved for the text and sat on the
/// subtitle. It is a layout that only held at one text size on one screen,
/// and nothing failed loudly when it stopped holding — the words were simply
/// underneath the picture.
///
/// These tests pin the property that replaced it: the artwork begins below
/// the wording, so the two cannot overlap at any size. A widget test also
/// fails on a RenderFlex overflow, which covers the other half — the header
/// growing more content than it has room for.
void main() {
  /// The extremes worth defending. The app clamps scaling at 1.3, and iOS
  /// offers settings below 1.0, so both ends are reachable in the wild.
  const List<double> textScales = [0.85, 1.0, 1.3];

  /// A short phone and a tall one. The short one is where a header that grows
  /// with the text runs out of room first.
  const Map<String, Size> screens = {
    'small phone': Size(375, 667),
    'large phone': Size(430, 932),
  };

  Widget harness(Widget screen, double textScale) {
    return MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('en'),
      supportedLocales: LocaleStore.supported,
      localizationsDelegates: const [
        AppText.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // copyWith, not a fresh MediaQueryData: building one from scratch here
      // drops the surrounding size and padding, and a header sized from the
      // screen then lays out against a zero-height window.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child ?? const SizedBox.shrink(),
      ),
      home: screen,
    );
  }

  Future<void> expectArtworkClearOfText(
    WidgetTester tester, {
    required Widget screen,
    required String subtitle,
    required Size size,
    required double textScale,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness(screen, textScale));
    // The van drives in and the skyline assembles; both are one-shot.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 2));

    final subtitleRect = tester.getRect(find.text(subtitle));
    final artworkRect = tester.getRect(
      find.byKey(AuthHeader.illustrationSlotKey),
    );

    expect(
      artworkRect.top,
      greaterThanOrEqualTo(subtitleRect.bottom - 0.5),
      reason:
          'The illustration must start below the subtitle. It overlapped at '
          'textScale $textScale on a ${size.width}x${size.height} screen.',
    );
  }

  group('operator sign-in header', () {
    for (final entry in screens.entries) {
      for (final scale in textScales) {
        testWidgets('artwork clears the wording — ${entry.key} @ ${scale}x', (
          tester,
        ) async {
          await expectArtworkClearOfText(
            tester,
            screen: const OperatorLoginScreen(),
            subtitle:
                'Your assignment, route and schedule for today are waiting.',
            size: entry.value,
            textScale: scale,
          );
        });
      }
    }
  });

  group('admin sign-in header', () {
    for (final entry in screens.entries) {
      for (final scale in textScales) {
        testWidgets('artwork clears the wording — ${entry.key} @ ${scale}x', (
          tester,
        ) async {
          await expectArtworkClearOfText(
            tester,
            screen: const AdminLoginScreen(),
            subtitle: 'Oversee your vans, operators, routes and reports.',
            size: entry.value,
            textScale: scale,
          );
        });
      }
    }
  });
}
