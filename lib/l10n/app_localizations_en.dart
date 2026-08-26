// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppTextEn extends AppText {
  AppTextEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ArogyaPath';

  @override
  String get tagline => 'Path to Healthcare';

  @override
  String get welcomeTitle => 'Choose how you want to continue';

  @override
  String get welcomeBlurb =>
      'ArogyaPath shows you where mobile healthcare vans are, what they treat and when they arrive.';

  @override
  String get publicUser => 'Public user';

  @override
  String get publicUserBlurb => 'Find vans, services and timings near you.';

  @override
  String get noSignInNeeded => 'No sign-in needed';

  @override
  String get staffSignIn => 'STAFF SIGN-IN';

  @override
  String get vanOperator => 'Van operator';

  @override
  String get vanOperatorBlurb => 'Run today\'s duty on your van.';

  @override
  String get adminOrganisation => 'Admin / Organisation';

  @override
  String get adminOrganisationBlurb =>
      'Manage vans, staff, routes and reports.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get done => 'Done';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get retry => 'Try again';

  @override
  String get settings => 'Settings';

  @override
  String get skip => 'Skip';

  @override
  String get seeAll => 'See all';

  @override
  String get workEmail => 'Work email';

  @override
  String get password => 'Password';

  @override
  String get emailHint => 'name@organisation.org';

  @override
  String get passwordHint => 'Your account password';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get or => 'or';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get signInToVan => 'Sign in to your van';

  @override
  String get signInToVanBlurb =>
      'Your assignment, route and schedule for today are waiting.';

  @override
  String get signInToOrg => 'Sign in to your organisation';

  @override
  String get signInToOrgBlurb =>
      'Oversee your vans, operators, routes and reports.';

  @override
  String get navHome => 'Home';

  @override
  String get navVans => 'Vans';

  @override
  String get navAwareness => 'Awareness';

  @override
  String get navMe => 'Me';

  @override
  String get navDuty => 'Duty';

  @override
  String get navRoute => 'Route';

  @override
  String get navQueue => 'Queue';

  @override
  String get navOverview => 'Overview';

  @override
  String get navPartners => 'Partners';

  @override
  String get homeHeadline => 'Care is close by';

  @override
  String get homeSubtitle => 'Find mobile healthcare services near you.';

  @override
  String get services => 'Services';

  @override
  String get nearestVan => 'Nearest van';

  @override
  String get vansNearYou => 'Vans near you';

  @override
  String get viewOnMap => 'View on map';

  @override
  String get findingYou => 'Finding you...';

  @override
  String openTo(String time) {
    return 'Open to $time';
  }

  @override
  String get closedToday => 'Closed today';

  @override
  String get onABreak => 'On a break';

  @override
  String kmAway(String distance) {
    return '$distance km away';
  }

  @override
  String get directions => 'Directions';

  @override
  String get serviceGeneral => 'General check-up';

  @override
  String get serviceHiv => 'HIV testing';

  @override
  String get serviceMedicines => 'Free medicines';

  @override
  String get serviceMotherChild => 'Mother & child';

  @override
  String get onDuty => 'On duty';

  @override
  String get offDuty => 'Off duty';

  @override
  String get startDuty => 'Start duty';

  @override
  String get endDuty => 'End duty';

  @override
  String get yourShift => 'Your shift';

  @override
  String get whereYouAre => 'Where you are';

  @override
  String get todaysAssignment => 'Today\'s assignment';

  @override
  String get fullRoute => 'Full route';

  @override
  String get moveToNextStop => 'Move to next stop';

  @override
  String get readinessTitle => 'Medical readiness check';

  @override
  String get readinessBlurb =>
      'Confirm the van is ready before you go on duty.';

  @override
  String confirmedCount(int done, int total) {
    return '$done of $total confirmed';
  }

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String get languageBlurb => 'Choose the language for the whole app.';

  @override
  String get signOutTitle => 'Sign out of ArogyaPath?';

  @override
  String get signOutBody =>
      'Your shift stops and this van is hidden from the public app. You will need your email and password to sign back in.';

  @override
  String get staySignedIn => 'Stay signed in';

  @override
  String get locationOff => 'Location is switched off on this phone.';

  @override
  String get locationDenied => 'Showing vans around central Delhi instead.';

  @override
  String get locationApproximate =>
      'Your phone is only sharing an approximate location. Switch on precise location for ArogyaPath to see exact distances.';

  @override
  String get turnOn => 'Turn on';

  @override
  String get googleNotConnected =>
      'Google sign-in is not connected yet. Use your email and password.';

  @override
  String get tileServices => 'Services';

  @override
  String get tileFlagged => 'Flagged';

  @override
  String get tileNextToken => 'Next token';

  @override
  String get tileWaiting => 'Waiting';

  @override
  String get tileStops => 'Stops';

  @override
  String get closeTheDay => 'Close the day';

  @override
  String get startDutyFirst =>
      'Start duty to register patients and share your location.';

  @override
  String get sharingLocation =>
      'Your location is being shared. The public app shows this van as running.';

  @override
  String get notSharingLocation =>
      'Location sharing is off. This van is hidden from the public app.';

  @override
  String get noVanAssigned => 'No van assigned';

  @override
  String get noVanAssignedBlurb =>
      'Your organisation has not rostered you on a van today.';

  @override
  String get route => 'Route';

  @override
  String get shift => 'Shift';

  @override
  String get stops => 'Stops';

  @override
  String get todaysQueue => 'Today\'s queue';

  @override
  String get nowServing => 'Now serving';

  @override
  String get nobodyWaiting => 'Nobody waiting';

  @override
  String get registerPatient => 'Register patient';

  @override
  String get completed => 'Completed';

  @override
  String get noShow => 'No show';

  @override
  String get waiting => 'Waiting';

  @override
  String get registered => 'Registered';

  @override
  String get equipmentStatus => 'Equipment status';

  @override
  String get todaysServices => 'Today\'s services';

  @override
  String get liveLocation => 'Live location';

  @override
  String get help => 'Help';

  @override
  String get emergency => 'Emergency';

  @override
  String get staffSignInRow => 'Staff sign-in';

  @override
  String get notifications => 'Notifications';

  @override
  String get feedback => 'Feedback';

  @override
  String get profile => 'Profile';

  @override
  String get catGeneralCheckup => 'General check-up';

  @override
  String get catMaternalChild => 'Mother & child';

  @override
  String get catHivTesting => 'HIV testing';

  @override
  String get catTbScreening => 'TB screening';

  @override
  String get catImmunisation => 'Immunisation';

  @override
  String get catChronicCare => 'Diabetes & BP';

  @override
  String get catEyeCare => 'Eye care';

  @override
  String get catDentalCare => 'Dental care';

  @override
  String get catMentalHealth => 'Mental health';

  @override
  String get catLabTests => 'Lab tests';

  @override
  String get catPharmacy => 'Free medicines';

  @override
  String get catCounselling => 'Counselling';

  @override
  String get vanStatusOnDuty => 'Seeing patients';

  @override
  String get vanStatusEnRoute => 'On the way';

  @override
  String get vanStatusOnBreak => 'On a break';

  @override
  String get vanStatusOffDuty => 'Not running today';

  @override
  String get vanShortOpen => 'Open';

  @override
  String get vanShortMoving => 'Moving';

  @override
  String get vanShortBreak => 'Break';

  @override
  String get vanShortClosed => 'Closed';

  @override
  String get orgNgo => 'NGO';

  @override
  String get orgGovernment => 'Government';

  @override
  String get orgHospital => 'Hospital outreach';

  @override
  String get purposePublic => 'Find a healthcare van near you';

  @override
  String get purposeOperator => 'Run today\'s duty on your van';

  @override
  String get purposeAdmin => 'Manage vans, staff and services';

  @override
  String get stopDone => 'Done';

  @override
  String get stopHereNow => 'Here now';

  @override
  String get stopNext => 'Next';

  @override
  String get topicServiceQuality => 'Quality of care';

  @override
  String get topicWaitingTime => 'Waiting time';

  @override
  String get topicStaffBehaviour => 'Staff behaviour';

  @override
  String get topicMedicines => 'Medicines available';

  @override
  String get topicTiming => 'Van arrived on time';

  @override
  String get topicInformation => 'Information in the app';

  @override
  String get feedbackAboutApp => 'ArogyaPath app';

  @override
  String get kindEmergency => 'Emergency';

  @override
  String get kindHealth => 'Health advice';

  @override
  String get kindWomen => 'Women';

  @override
  String get kindChild => 'Children';

  @override
  String get kindMental => 'Mental health';

  @override
  String get kindHiv => 'HIV & sexual health';

  @override
  String get bloodBank => 'Blood bank';

  @override
  String get bloodBankSubtitle => 'With AIIMS, across Delhi NCR.';

  @override
  String get bloodFabTooltip => 'Blood bank, with AIIMS';

  @override
  String get bloodPartnerWith => 'In partnership with';

  @override
  String get bloodPartnerName => 'All India Institute of Medical Sciences';

  @override
  String get bloodPartnerNote =>
      'Every unit is collected, tested and issued at an AIIMS licensed blood centre.';

  @override
  String get bloodIntentDonate => 'I can give blood';

  @override
  String get bloodIntentReceive => 'I need blood';

  @override
  String get bloodYourGroup => 'Your blood group';

  @override
  String get bloodWhichGroup => 'Which group do you need?';

  @override
  String get bloodGroupHelpDonate =>
      'Not sure? Leave it blank. AIIMS types every donation before it is used.';

  @override
  String get bloodGroupHelpReceive =>
      'It is printed on the patient\'s hospital card.';

  @override
  String get bloodRhPositive => 'positive';

  @override
  String get bloodRhNegative => 'negative';

  @override
  String get bloodUniversalDonor =>
      'Universal donor. Your red cells can be given to anyone.';

  @override
  String get bloodUniversalRecipient => 'You can be given any group.';

  @override
  String get bloodStockPlenty => 'Well stocked';

  @override
  String get bloodStockAdequate => 'Available';

  @override
  String get bloodStockLow => 'Running low';

  @override
  String get bloodStockCritical => 'Out of stock';

  @override
  String get bloodAvailability => 'Availability right now';

  @override
  String bloodNetworkStock(int units, int centres) {
    return '$units units across $centres AIIMS centres';
  }

  @override
  String bloodUnitsHeld(int units) {
    return '$units units';
  }

  @override
  String get bloodNoStockHere => 'None of this group here';

  @override
  String bloodAlsoWorks(String group) {
    return 'These also work for $group';
  }

  @override
  String get bloodAlsoWorksNote =>
      'Compatible groups on an AIIMS shelf right now. A counter can issue any of them.';

  @override
  String bloodUpdatedAgo(int minutes) {
    return 'Updated $minutes min ago';
  }

  @override
  String get bloodRequestUnits => 'Request units';

  @override
  String get bloodCallCounter => 'Call AIIMS';

  @override
  String get bloodWalkIn => 'Walk in';

  @override
  String get bloodCamps => 'Where you can give';

  @override
  String get bloodCampsNote =>
      'AIIMS collection teams set up beside our vans, so you give blood where you already are. Nothing to book and no form to fill in — bring a photo ID, eat before you come, and drink water.';

  @override
  String bloodWithVan(String vanId) {
    return 'With van $vanId';
  }

  @override
  String get bloodEligibility => 'Before you give';

  @override
  String get bloodEligibleAge => 'Aged 18 to 65';

  @override
  String get bloodEligibleWeight => 'Weigh more than 45 kg';

  @override
  String get bloodEligibleGap => 'At least 90 days since you last gave';

  @override
  String get bloodEligibleWell =>
      'Well today, with no fever and no antibiotics';

  @override
  String get bloodEligibilityNote =>
      'AIIMS checks your haemoglobin and blood pressure first. Giving takes about ten minutes, and one bag can be split between three patients.';

  @override
  String get bloodYourName => 'Your name';

  @override
  String get bloodMobile => 'Mobile number';

  @override
  String get bloodPickGroupFirst => 'Pick a blood group first';

  @override
  String get bloodPickCentreFirst => 'Pick a centre first';

  @override
  String get bloodUnitsNeeded => 'Units needed';

  @override
  String get bloodRequestRaised => 'Request raised';

  @override
  String get bloodShowAtCounter => 'Show this at the AIIMS counter';

  @override
  String get bloodRequestNextSteps =>
      'AIIMS has your request. Their counter will call you to confirm the units and the paperwork the hospital needs.';

  @override
  String get bloodBackToBank => 'Back to the blood bank';

  @override
  String get bloodNotificationRequestTitle => 'AIIMS has your blood request';

  @override
  String bloodNotificationRequestBody(
    int units,
    String group,
    String reference,
  ) {
    return 'AIIMS is checking $units units of $group for you. Your reference is $reference.';
  }
}
