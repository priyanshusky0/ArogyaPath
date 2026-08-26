/// Every named destination in ArogyaPath.
///
/// Parts 2–5 add their screens by adding a constant here and a case in
/// [AppRouter]; no existing screen has to change to make room for them.
class AppRoutes {
  const AppRoutes._();

  static const String splash = '/';
  static const String welcome = '/welcome';

  // Staff sign-in.
  static const String operatorLogin = '/auth/operator';
  static const String adminLogin = '/auth/admin';

  // Role landings. Part 3 fills operator, Part 4 admin.
  static const String publicHome = '/public';
  static const String operatorHome = '/operator';
  static const String adminHome = '/admin';

  // ------------------------------------------------------- public app
  static const String nearbyVans = '/public/nearby';
  static const String vanDetail = '/public/van';
  static const String searchByArea = '/public/search';
  static const String todaysServices = '/public/services';
  static const String emergencyContacts = '/public/emergency';
  static const String help = '/public/help';
  static const String awarenessHub = '/public/awareness';
  static const String awarenessTopic = '/public/awareness/topic';
  static const String hivInfoCentre = '/public/awareness/hiv';
  static const String bloodBank = '/public/blood-bank';
  static const String feedback = '/public/feedback';
  static const String notifications = '/public/notifications';

  // ------------------------------------------------------ operator screens
  static const String operatorEquipment = '/operator/equipment';
  static const String operatorRegister = '/operator/register';
  static const String operatorQueue = '/operator/queue';
  static const String operatorServices = '/operator/services';
  static const String operatorEndDuty = '/operator/end-duty';
}
