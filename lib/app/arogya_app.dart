import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../l10n/app_localizations.dart';

import '../core/theme/app_theme.dart';
import '../data/repositories/blood_repository.dart';
import '../data/repositories/content_repository.dart';
import '../data/repositories/van_repository.dart';
import '../data/stores/blood_store.dart';
import '../data/stores/duty_store.dart';
import '../data/stores/equipment_store.dart';
import '../data/stores/queue_store.dart';
import '../data/stores/feedback_store.dart';
import '../data/stores/locale_store.dart';
import '../data/stores/location_store.dart';
import '../data/stores/notification_store.dart';
import '../data/stores/user_profile_store.dart';
import 'app_router.dart';
import 'app_routes.dart';
import 'app_scope.dart';
import 'app_services.dart';
import 'session_controller.dart';

/// The root of ArogyaPath.
class ArogyaPathApp extends StatefulWidget {
  const ArogyaPathApp({super.key});

  @override
  State<ArogyaPathApp> createState() => _ArogyaPathAppState();
}

class _ArogyaPathAppState extends State<ArogyaPathApp> {
  final SessionController _session = SessionController();
  final FeedbackStore _feedback = FeedbackStore();
  final NotificationStore _notifications = NotificationStore();
  final UserProfileStore _profile = UserProfileStore();
  final UserProfileStore _staffProfile = UserProfileStore(keyPrefix: 'staff');
  final DutyStore _duty = DutyStore();
  final EquipmentStore _equipment = EquipmentStore();
  final QueueStore _queue = QueueStore();
  final LocationStore _location = LocationStore();
  final LocaleStore _locale = LocaleStore();
  final BloodStore _blood = BloodStore();

  @override
  void initState() {
    super.initState();
    // Reads the locally stored name and photo, if this person set one.
    _profile.load();
    _staffProfile.load();
    // Read the saved language before the first frame, so the app never
    // paints once in English and then switches.
    _locale.load();
    // The blood group this phone already told us, so the blood bank opens
    // on the answer rather than on the question.
    _blood.load();
  }

  @override
  void dispose() {
    _session.dispose();
    _feedback.dispose();
    _notifications.dispose();
    _profile.dispose();
    _staffProfile.dispose();
    _duty.dispose();
    _location.dispose();
    _locale.dispose();
    _blood.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppServices(
      vans: const VanRepository(),
      content: const ContentRepository(),
      bloodBank: const BloodRepository(),
      blood: _blood,
      feedback: _feedback,
      notifications: _notifications,
      profile: _profile,
      staffProfile: _staffProfile,
      duty: _duty,
      equipment: _equipment,
      queue: _queue,
      location: _location,
      locale: _locale,
      child: AppScope(
        controller: _session,
        child: ListenableBuilder(
          listenable: _locale,
          builder: (context, _) => MaterialApp(
            title: 'ArogyaPath',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: _locale.locale,
            supportedLocales: LocaleStore.supported,
            localizationsDelegates: const [
              AppText.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRouter.onGenerateRoute,
            onUnknownRoute: AppRouter.onUnknownRoute,
            // Respect the reader's text size, but stop runaway scaling from
            // breaking layouts on the phones this app is aimed at.
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
