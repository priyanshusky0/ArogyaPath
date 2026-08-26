import 'package:arogya_path/core/models/auth_session.dart';
import 'package:arogya_path/core/models/user_role.dart';
import 'package:arogya_path/features/auth/data/mock_auth_service.dart';
import 'package:arogya_path/features/welcome/welcome_screen.dart';
import 'package:arogya_path/app/app_scope.dart';
import 'package:arogya_path/app/app_services.dart';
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
import 'package:arogya_path/app/session_controller.dart';
import 'package:arogya_path/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mock sign-in', () {
    const auth = MockAuthService();

    test('operator demo credentials open an operator session', () async {
      final session = await auth.signInOperator(
        email: MockAuthService.demoOperatorEmail,
        password: MockAuthService.demoOperatorPassword,
      );
      expect(session.role, UserRole.vanOperator);
      expect(session.assignedVanId, isNotNull);
    });

    test('a wrong password is refused with a readable message', () {
      expect(
        () => auth.signInOperator(
          email: MockAuthService.demoOperatorEmail,
          password: 'wrong-password',
        ),
        throwsA(isA<AuthFailure>()),
      );
    });

    test('admin demo credentials open an admin session', () async {
      final session = await auth.signInAdmin(
        email: MockAuthService.demoAdminEmail,
        password: MockAuthService.demoAdminPassword,
      );
      expect(session.role, UserRole.admin);
      expect(session.organisation, isNotEmpty);
    });
  });

  test('a guest session is a public user', () {
    final controller = SessionController()..continueAsGuest();
    expect(controller.isSignedIn, isTrue);
    expect(controller.role, UserRole.publicUser);
    controller.end();
    expect(controller.isSignedIn, isFalse);
  });

  test('initials fall back sensibly', () {
    expect(
      const AuthSession(
        role: UserRole.admin,
        displayName: 'Anil Mehra',
        organisation: 'Sehat Foundation',
      ).initials,
      'AM',
    );
    expect(AuthSession.guest.initials, 'G');
  });

  testWidgets('the welcome screen offers all three ways in', (tester) async {
    await tester.pumpWidget(
      AppServices(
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
          controller: SessionController(),
          child: MaterialApp(
            theme: AppTheme.light,
            // The screen reads its copy from the generated lookup, so the
            // delegates have to be here or every string is null.
            localizationsDelegates: AppText.localizationsDelegates,
            supportedLocales: AppText.supportedLocales,
            home: const WelcomeScreen(),
          ),
        ),
      ),
    );
    // The map surface animates continuously, so pump a fixed number of
    // frames rather than waiting for the tree to go still.
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Public user'), findsOneWidget);
    expect(find.text('Van operator'), findsOneWidget);
    expect(find.text('Admin / Organisation'), findsOneWidget);
  });
}
