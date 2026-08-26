import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:arogya_path/app/arogya_app.dart';
import 'package:arogya_path/core/constants/app_assets.dart';
import 'package:arogya_path/features/auth/data/mock_auth_service.dart';

/// Drives ArogyaPath on a real device or simulator.
///
/// These run the assembled app, not a stubbed slice of it: the real router,
/// the real stores and the real plugins. That is the point — the splash
/// decoder, the location fallback and the preference reads only misbehave
/// where a widget test cannot see them.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Advances a fixed number of frames.
  ///
  /// `pumpAndSettle` is unusable across most of this app: the pin aura, the
  /// loading skeletons and the live status dot all animate continuously, so
  /// the tree never reaches a quiet frame and the call times out. Pumping a
  /// bounded number of frames gets the same effect without the false failure.
  Future<void> settle(
    WidgetTester tester, {
    int frames = 40,
    Duration step = const Duration(milliseconds: 50),
  }) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(step);
    }
  }

  /// Boots the app and gets past the splash.
  ///
  /// Skips rather than waiting the clip out — the video is ten seconds and
  /// the hand-off is covered by its own test below.
  Future<void> startAtWelcome(WidgetTester tester) async {
    await tester.pumpWidget(const ArogyaPathApp());
    // The skip affordance appears at 1.6s.
    await settle(tester, frames: 50);

    final skip = find.text('Skip');
    if (skip.evaluate().isNotEmpty) {
      await tester.tap(skip);
      await settle(tester);
    } else {
      // No skip button means the splash already handed over, or the drawn
      // intro is running. Give it room to finish either way.
      await settle(tester, frames: 120, step: const Duration(milliseconds: 100));
    }
  }

  Future<void> signIn(
    WidgetTester tester, {
    required String role,
    required String email,
    required String password,
  }) async {
    await tester.tap(find.text(role));
    await settle(tester);

    await tester.enterText(find.byType(TextField).first, email);
    await settle(tester, frames: 10);
    await tester.enterText(find.byType(TextField).at(1), password);
    await settle(tester, frames: 10);

    // Tapping the label is enough — AppButton wraps it in a GestureDetector,
    // so the hit test finds the button from the text inside it.
    await tester.tap(find.text('Sign in').last);
    // The mock service waits 900ms on purpose, so the button's loading state
    // is real. Outlast it.
    await settle(tester, frames: 60);
  }

  testWidgets('splash hands over to the welcome screen', (tester) async {
    await tester.pumpWidget(const ArogyaPathApp());
    await settle(tester, frames: 40);

    // Whatever path the splash took, the skip affordance is the proof the
    // screen is alive rather than stuck behind a blocked first frame.
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await settle(tester);

    expect(find.text('Choose how you want to continue'), findsOneWidget);
  });

  testWidgets('the welcome screen offers all three ways in', (tester) async {
    await startAtWelcome(tester);

    expect(find.text('Public user'), findsOneWidget);
    expect(find.text('Van operator'), findsOneWidget);
    expect(find.text('Admin / Organisation'), findsOneWidget);
  });

  testWidgets('a public user reaches the shell and moves between tabs', (
    tester,
  ) async {
    await startAtWelcome(tester);

    await tester.tap(find.text('Public user'));
    // Vans load behind a deliberate 550ms latency, and the location store
    // has to fall back before distances resolve.
    await settle(tester, frames: 60);

    // The four public destinations.
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Vans'), findsWidgets);
    expect(find.text('Awareness'), findsWidgets);
    expect(find.text('Me'), findsWidgets);

    // The blood bank is docked on every screen, not buried in a tab. Matched
    // on its mark rather than a caption: the button carries no words, which
    // is the point of it.
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == AppAssets.bloodBankMark,
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Awareness').last);
    await settle(tester, frames: 40);

    await tester.tap(find.text('Me').last);
    await settle(tester, frames: 40);
  });

  testWidgets('an operator signs in and lands on the duty board', (
    tester,
  ) async {
    await startAtWelcome(tester);

    await signIn(
      tester,
      role: 'Van operator',
      email: MockAuthService.demoOperatorEmail,
      password: MockAuthService.demoOperatorPassword,
    );

    expect(find.text('Duty'), findsWidgets);
    expect(find.text('Route'), findsWidgets);
    expect(find.text('Queue'), findsWidgets);
  });

  testWidgets('an admin signs in and lands on the overview', (tester) async {
    await startAtWelcome(tester);

    await signIn(
      tester,
      role: 'Admin / Organisation',
      email: MockAuthService.demoAdminEmail,
      password: MockAuthService.demoAdminPassword,
    );

    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Partners'), findsWidgets);
  });

  testWidgets('a wrong password is refused rather than let through', (
    tester,
  ) async {
    await startAtWelcome(tester);

    await signIn(
      tester,
      role: 'Van operator',
      email: MockAuthService.demoOperatorEmail,
      password: 'not-the-password',
    );

    // Still on the sign-in screen, and no duty board behind it.
    expect(find.text('Duty'), findsNothing);
  });
}
