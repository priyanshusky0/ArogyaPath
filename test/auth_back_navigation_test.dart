import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arogya_path/app/app_router.dart';
import 'package:arogya_path/app/app_routes.dart';
import 'package:arogya_path/app/app_scope.dart';
import 'package:arogya_path/app/app_services.dart';
import 'package:arogya_path/app/session_controller.dart';
import 'package:arogya_path/core/theme/app_theme.dart';
import 'package:arogya_path/core/widgets/app_back_button.dart';
import 'package:arogya_path/data/repositories/blood_repository.dart';
import 'package:arogya_path/data/repositories/content_repository.dart';
import 'package:arogya_path/data/repositories/van_repository.dart';
import 'package:arogya_path/data/stores/blood_store.dart';
import 'package:arogya_path/data/stores/duty_store.dart';
import 'package:arogya_path/data/stores/equipment_store.dart';
import 'package:arogya_path/data/stores/feedback_store.dart';
import 'package:arogya_path/data/stores/locale_store.dart';
import 'package:arogya_path/data/stores/location_store.dart';
import 'package:arogya_path/data/stores/notification_store.dart';
import 'package:arogya_path/data/stores/queue_store.dart';
import 'package:arogya_path/data/stores/user_profile_store.dart';
import 'package:arogya_path/l10n/app_localizations.dart';

/// Getting out of a sign-in screen.
///
/// Both staff screens are pushed from the welcome screen, and the way back
/// used to be a control floating over the header. Moving it onto the
/// wordmark's line freed the vertical space the illustration needed — but a
/// header is a place a back control can quietly stop existing, and on iOS
/// there is no gesture to fall back on: the app's routes are PageRouteBuilders
/// with a custom transition, so there is no interactive pop. Nothing else in
/// the suite would notice the screens becoming dead ends.
void main() {
  /// The real service graph, minus the `load()` calls — those reach
  /// shared_preferences, which has no plugin under a unit test. Nothing here
  /// needs stored state to answer.
  Widget app(SessionController session, GlobalKey<NavigatorState> navigator) {
    return AppServices(
      vans: const VanRepository(),
      content: const ContentRepository(),
      bloodBank: const BloodRepository(),
      blood: BloodStore(),
      feedback: FeedbackStore(),
      notifications: NotificationStore(),
      profile: UserProfileStore(),
      staffProfile: UserProfileStore(keyPrefix: 'staff'),
      duty: DutyStore(),
      equipment: EquipmentStore(),
      queue: QueueStore(),
      location: LocationStore(),
      locale: LocaleStore(),
      child: AppScope(
        controller: session,
        child: MaterialApp(
          navigatorKey: navigator,
          theme: AppTheme.light,
          locale: const Locale('en'),
          supportedLocales: LocaleStore.supported,
          localizationsDelegates: const [
            AppText.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // One route, not a path.
          //
          // `initialRoute: '/welcome'` asks Flutter to build every segment
          // leading to it, so the splash at '/' is mounted underneath — and
          // its guard timer then pushes a welcome screen of its own. The
          // stack ends up three deep and a push lands under the copies.
          onGenerateInitialRoutes: (_) => [
            AppRouter.onGenerateRoute(
              const RouteSettings(name: AppRoutes.welcome),
            ),
          ],
          onGenerateRoute: AppRouter.onGenerateRoute,
          onUnknownRoute: AppRouter.onUnknownRoute,
        ),
      ),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  const String welcomeHeading = 'Choose how you want to continue';

  /// Opens the route through the real router rather than by tapping its card
  /// on the welcome screen. The cards arrive on an entrance animation that
  /// holds pointers off until it finishes, which makes tapping them a test of
  /// that animation's timing. What is under test here is the way *out* of the
  /// screen, so the way in is taken directly.
  Future<void> backReturnsToWelcome(
    WidgetTester tester, {
    required String route,
    required String heading,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    final session = SessionController();
    addTearDown(session.dispose);
    final navigator = GlobalKey<NavigatorState>();

    await tester.pumpWidget(app(session, navigator));
    await settle(tester);
    expect(find.text(welcomeHeading), findsOneWidget);

    unawaited(navigator.currentState!.pushNamed(route));
    await settle(tester);
    expect(find.text(heading), findsOneWidget, reason: 'did not open $route');

    // The only way out. Android's system back pops for free, but these routes
    // are PageRouteBuilders, so on iOS there is no edge-swipe behind it.
    await tester.tap(find.byType(AppBackButton));
    await settle(tester);

    expect(find.text(heading), findsNothing, reason: '$route did not close');
    expect(
      find.text(welcomeHeading),
      findsOneWidget,
      reason: 'back from $route did not land on the welcome screen',
    );
  }

  testWidgets('back leaves the operator sign-in for the welcome screen', (
    tester,
  ) async {
    await backReturnsToWelcome(
      tester,
      route: AppRoutes.operatorLogin,
      heading: 'Sign in to your van',
    );
  });

  testWidgets('back leaves the admin sign-in for the welcome screen', (
    tester,
  ) async {
    await backReturnsToWelcome(
      tester,
      route: AppRoutes.adminLogin,
      heading: 'Sign in to your organisation',
    );
  });
}
