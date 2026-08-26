import 'package:flutter/material.dart';

import '../data/models/healthcare_van.dart';
import '../data/models/service_category.dart';
import '../data/repositories/van_repository.dart';
import '../features/admin/admin_shell.dart';
import '../features/auth/admin_login_screen.dart';
import '../features/auth/operator_login_screen.dart';
import '../features/operator/operator_end_duty_screen.dart';
import '../features/operator/operator_equipment_screen.dart';
import '../features/operator/operator_queue_screen.dart';
import '../features/operator/operator_register_screen.dart';
import '../features/operator/operator_services_screen.dart';
import '../features/operator/operator_shell.dart';
import '../features/public/awareness_hub_screen.dart';
import '../features/public/blood_bank_screen.dart';
import '../features/public/awareness_topic_screen.dart';
import '../features/public/emergency_contacts_screen.dart';
import '../features/public/feedback_screen.dart';
import '../features/public/help_screen.dart';
import '../features/public/hiv_info_centre_screen.dart';
import '../features/public/nearby_vans_screen.dart';
import '../features/public/notifications_screen.dart';
import '../features/public/public_shell.dart';
import '../features/public/search_by_area_screen.dart';
import '../features/public/todays_services_screen.dart';
import '../features/public/van_detail_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/welcome/welcome_screen.dart';
import 'app_routes.dart';
import 'page_transitions.dart';

/// Resolves every named route.
///
/// Screens navigate by route name only, so a module can be swapped in without
/// touching anything that links to it.
class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _instant(const SplashScreen(), settings);

      case AppRoutes.welcome:
        // The splash passes `true` so the mark can be carried up from the
        // position the video left it in.
        return AppPageRoute.fade(
          page: WelcomeScreen(playIntro: settings.arguments as bool? ?? false),
          settings: settings,
        );

      case AppRoutes.operatorLogin:
        return AppPageRoute.push(
          page: const OperatorLoginScreen(),
          settings: settings,
        );

      case AppRoutes.adminLogin:
        return AppPageRoute.push(
          page: const AdminLoginScreen(),
          settings: settings,
        );

      // ------------------------------------------------------ public app
      case AppRoutes.publicHome:
        return AppPageRoute.push(
          page: const PublicShell(),
          settings: settings,
        );

      case AppRoutes.operatorEquipment:
        return AppPageRoute.push(
          page: const OperatorEquipmentScreen(),
          settings: settings,
        );

      case AppRoutes.operatorRegister:
        return AppPageRoute.push(
          page: const OperatorRegisterScreen(),
          settings: settings,
        );

      case AppRoutes.operatorQueue:
        return AppPageRoute.push(
          page: const OperatorQueueScreen(showBack: true),
          settings: settings,
        );

      case AppRoutes.operatorServices:
        return AppPageRoute.push(
          page: const OperatorServicesScreen(showBack: true),
          settings: settings,
        );

      case AppRoutes.operatorEndDuty:
        return AppPageRoute.push(
          page: const OperatorEndDutyScreen(),
          settings: settings,
        );

      case AppRoutes.nearbyVans:
        return AppPageRoute.push(
          page: NearbyVansScreen(
            initialCategory: settings.arguments as ServiceCategory?,
          ),
          settings: settings,
        );

      case AppRoutes.vanDetail:
        return AppPageRoute.push(
          page: VanDetailScreen(vanId: settings.arguments! as String),
          settings: settings,
        );

      case AppRoutes.searchByArea:
        return AppPageRoute.push(
          page: const SearchByAreaScreen(),
          settings: settings,
        );

      case AppRoutes.todaysServices:
        return AppPageRoute.push(
          page: const TodaysServicesScreen(),
          settings: settings,
        );

      case AppRoutes.emergencyContacts:
        return AppPageRoute.push(
          page: const EmergencyContactsScreen(),
          settings: settings,
        );

      case AppRoutes.bloodBank:
        return AppPageRoute.push(
          page: const BloodBankScreen(),
          settings: settings,
        );

      case AppRoutes.help:
        return AppPageRoute.push(page: const HelpScreen(), settings: settings);

      case AppRoutes.awarenessHub:
        return AppPageRoute.push(
          page: const AwarenessHubScreen(),
          settings: settings,
        );

      case AppRoutes.awarenessTopic:
        return AppPageRoute.push(
          page: AwarenessTopicScreen(topicId: settings.arguments! as String),
          settings: settings,
        );

      case AppRoutes.hivInfoCentre:
        return AppPageRoute.push(
          page: const HivInfoCentreScreen(),
          settings: settings,
        );

      // Feedback about a specific van, or about the app when no id is given.
      case AppRoutes.feedback:
        return AppPageRoute.push(
          page: _FeedbackRoute(vanId: settings.arguments as String?),
          settings: settings,
        );

      case AppRoutes.notifications:
        return AppPageRoute.push(
          page: const NotificationsScreen(),
          settings: settings,
        );

      // ------------------------------------------------- staff landings
      case AppRoutes.operatorHome:
        return AppPageRoute.push(
          page: const OperatorShell(),
          settings: settings,
        );

      case AppRoutes.adminHome:
        return AppPageRoute.push(
          page: const AdminShell(),
          settings: settings,
        );

      default:
        return onUnknownRoute(settings);
    }
  }

  /// Anything unrecognised returns to the choice of role rather than a dead
  /// end, so a bad link can never strand someone.
  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return AppPageRoute.fade(
      page: const WelcomeScreen(),
      settings: const RouteSettings(name: AppRoutes.welcome),
    );
  }

  static Route<dynamic> _instant(Widget page, RouteSettings settings) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (_, _, _) => page,
    );
  }
}

/// Resolves the van a piece of feedback is about before showing the form.
/// With no id the feedback is about the app itself.
class _FeedbackRoute extends StatelessWidget {
  const _FeedbackRoute({this.vanId});

  final String? vanId;

  @override
  Widget build(BuildContext context) {
    if (vanId == null) return const FeedbackScreen();

    return FutureBuilder<HealthcareVan?>(
      future: const VanRepository().vanById(vanId!),
      builder: (context, snapshot) => FeedbackScreen(van: snapshot.data),
    );
  }
}
