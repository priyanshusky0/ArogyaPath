import 'package:flutter/widgets.dart';

import '../data/repositories/blood_repository.dart';
import '../data/repositories/content_repository.dart';
import '../data/repositories/van_repository.dart';
import '../data/stores/blood_store.dart';
import '../data/stores/duty_store.dart';
import '../data/stores/equipment_store.dart';
import '../data/stores/feedback_store.dart';
import '../data/stores/locale_store.dart';
import '../data/stores/location_store.dart';
import '../data/stores/notification_store.dart';
import '../data/stores/queue_store.dart';
import '../data/stores/user_profile_store.dart';

/// Hands the data layer to the widget tree.
///
/// Repositories are stateless and read the local mock data. The two stores
/// hold session state — bookings made and notifications read — and are
/// [Listenable], so screens that care can rebuild on them directly.
class AppServices extends InheritedWidget {
  const AppServices({
    super.key,
    required this.vans,
    required this.content,
    required this.bloodBank,
    required this.blood,
    required this.feedback,
    required this.notifications,
    required this.profile,
    required this.staffProfile,
    required this.duty,
    required this.equipment,
    required this.queue,
    required this.location,
    required this.locale,
    required super.child,
  });

  final VanRepository vans;
  final ContentRepository content;

  /// The AIIMS blood bank network — centres, stock and donation camps.
  final BloodRepository bloodBank;

  /// This phone's blood group, and any donor slot or request taken today.
  final BloodStore blood;

  final FeedbackStore feedback;
  final NotificationStore notifications;
  final UserProfileStore profile;

  /// A staff member's photo, so whoever is on the van has a face on the
  /// screen. The name comes from their signed-in session, not from here.
  final UserProfileStore staffProfile;

  /// The operator's current shift. Unused by the public app.
  final DutyStore duty;

  /// What the van is carrying and what condition it is in. Operator only.
  final EquipmentStore equipment;

  /// Today's registered patients and their tokens. Operator only.
  final QueueStore queue;

  /// Where the person using the app is. Drives every distance shown.
  final LocationStore location;

  /// English or Hindi, chosen on the phone and remembered.
  final LocaleStore locale;

  static AppServices of(BuildContext context) {
    final services = context
        .getInheritedWidgetOfExactType<AppServices>();
    assert(services != null, 'No AppServices found above this widget.');
    return services!;
  }

  @override
  bool updateShouldNotify(AppServices oldWidget) => false;
}
