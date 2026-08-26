import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppText
/// returned by `AppText.of(context)`.
///
/// Applications need to include `AppText.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppText.localizationsDelegates,
///   supportedLocales: AppText.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppText.supportedLocales
/// property.
abstract class AppText {
  AppText(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppText of(BuildContext context) {
    return Localizations.of<AppText>(context, AppText)!;
  }

  static const LocalizationsDelegate<AppText> delegate = _AppTextDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'ArogyaPath'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Path to Healthcare'**
  String get tagline;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to continue'**
  String get welcomeTitle;

  /// No description provided for @welcomeBlurb.
  ///
  /// In en, this message translates to:
  /// **'ArogyaPath shows you where mobile healthcare vans are, what they treat and when they arrive.'**
  String get welcomeBlurb;

  /// No description provided for @publicUser.
  ///
  /// In en, this message translates to:
  /// **'Public user'**
  String get publicUser;

  /// No description provided for @publicUserBlurb.
  ///
  /// In en, this message translates to:
  /// **'Find vans, services and timings near you.'**
  String get publicUserBlurb;

  /// No description provided for @noSignInNeeded.
  ///
  /// In en, this message translates to:
  /// **'No sign-in needed'**
  String get noSignInNeeded;

  /// No description provided for @staffSignIn.
  ///
  /// In en, this message translates to:
  /// **'STAFF SIGN-IN'**
  String get staffSignIn;

  /// No description provided for @vanOperator.
  ///
  /// In en, this message translates to:
  /// **'Van operator'**
  String get vanOperator;

  /// No description provided for @vanOperatorBlurb.
  ///
  /// In en, this message translates to:
  /// **'Run today\'s duty on your van.'**
  String get vanOperatorBlurb;

  /// No description provided for @adminOrganisation.
  ///
  /// In en, this message translates to:
  /// **'Admin / Organisation'**
  String get adminOrganisation;

  /// No description provided for @adminOrganisationBlurb.
  ///
  /// In en, this message translates to:
  /// **'Manage vans, staff, routes and reports.'**
  String get adminOrganisationBlurb;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @workEmail.
  ///
  /// In en, this message translates to:
  /// **'Work email'**
  String get workEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@organisation.org'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Your account password'**
  String get passwordHint;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPassword;

  /// No description provided for @signInToVan.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your van'**
  String get signInToVan;

  /// No description provided for @signInToVanBlurb.
  ///
  /// In en, this message translates to:
  /// **'Your assignment, route and schedule for today are waiting.'**
  String get signInToVanBlurb;

  /// No description provided for @signInToOrg.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your organisation'**
  String get signInToOrg;

  /// No description provided for @signInToOrgBlurb.
  ///
  /// In en, this message translates to:
  /// **'Oversee your vans, operators, routes and reports.'**
  String get signInToOrgBlurb;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navVans.
  ///
  /// In en, this message translates to:
  /// **'Vans'**
  String get navVans;

  /// No description provided for @navAwareness.
  ///
  /// In en, this message translates to:
  /// **'Awareness'**
  String get navAwareness;

  /// No description provided for @navMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// No description provided for @navDuty.
  ///
  /// In en, this message translates to:
  /// **'Duty'**
  String get navDuty;

  /// No description provided for @navRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get navRoute;

  /// No description provided for @navQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get navQueue;

  /// No description provided for @navOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navOverview;

  /// No description provided for @navPartners.
  ///
  /// In en, this message translates to:
  /// **'Partners'**
  String get navPartners;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Care is close by'**
  String get homeHeadline;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find mobile healthcare services near you.'**
  String get homeSubtitle;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @nearestVan.
  ///
  /// In en, this message translates to:
  /// **'Nearest van'**
  String get nearestVan;

  /// No description provided for @vansNearYou.
  ///
  /// In en, this message translates to:
  /// **'Vans near you'**
  String get vansNearYou;

  /// No description provided for @viewOnMap.
  ///
  /// In en, this message translates to:
  /// **'View on map'**
  String get viewOnMap;

  /// No description provided for @findingYou.
  ///
  /// In en, this message translates to:
  /// **'Finding you...'**
  String get findingYou;

  /// No description provided for @openTo.
  ///
  /// In en, this message translates to:
  /// **'Open to {time}'**
  String openTo(String time);

  /// No description provided for @closedToday.
  ///
  /// In en, this message translates to:
  /// **'Closed today'**
  String get closedToday;

  /// No description provided for @onABreak.
  ///
  /// In en, this message translates to:
  /// **'On a break'**
  String get onABreak;

  /// No description provided for @kmAway.
  ///
  /// In en, this message translates to:
  /// **'{distance} km away'**
  String kmAway(String distance);

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @serviceGeneral.
  ///
  /// In en, this message translates to:
  /// **'General check-up'**
  String get serviceGeneral;

  /// No description provided for @serviceHiv.
  ///
  /// In en, this message translates to:
  /// **'HIV testing'**
  String get serviceHiv;

  /// No description provided for @serviceMedicines.
  ///
  /// In en, this message translates to:
  /// **'Free medicines'**
  String get serviceMedicines;

  /// No description provided for @serviceMotherChild.
  ///
  /// In en, this message translates to:
  /// **'Mother & child'**
  String get serviceMotherChild;

  /// No description provided for @onDuty.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get onDuty;

  /// No description provided for @offDuty.
  ///
  /// In en, this message translates to:
  /// **'Off duty'**
  String get offDuty;

  /// No description provided for @startDuty.
  ///
  /// In en, this message translates to:
  /// **'Start duty'**
  String get startDuty;

  /// No description provided for @endDuty.
  ///
  /// In en, this message translates to:
  /// **'End duty'**
  String get endDuty;

  /// No description provided for @yourShift.
  ///
  /// In en, this message translates to:
  /// **'Your shift'**
  String get yourShift;

  /// No description provided for @whereYouAre.
  ///
  /// In en, this message translates to:
  /// **'Where you are'**
  String get whereYouAre;

  /// No description provided for @todaysAssignment.
  ///
  /// In en, this message translates to:
  /// **'Today\'s assignment'**
  String get todaysAssignment;

  /// No description provided for @fullRoute.
  ///
  /// In en, this message translates to:
  /// **'Full route'**
  String get fullRoute;

  /// No description provided for @moveToNextStop.
  ///
  /// In en, this message translates to:
  /// **'Move to next stop'**
  String get moveToNextStop;

  /// No description provided for @readinessTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical readiness check'**
  String get readinessTitle;

  /// No description provided for @readinessBlurb.
  ///
  /// In en, this message translates to:
  /// **'Confirm the van is ready before you go on duty.'**
  String get readinessBlurb;

  /// No description provided for @confirmedCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} confirmed'**
  String confirmedCount(int done, int total);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी'**
  String get languageHindi;

  /// No description provided for @languageBlurb.
  ///
  /// In en, this message translates to:
  /// **'Choose the language for the whole app.'**
  String get languageBlurb;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of ArogyaPath?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your shift stops and this van is hidden from the public app. You will need your email and password to sign back in.'**
  String get signOutBody;

  /// No description provided for @staySignedIn.
  ///
  /// In en, this message translates to:
  /// **'Stay signed in'**
  String get staySignedIn;

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is switched off on this phone.'**
  String get locationOff;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Showing vans around central Delhi instead.'**
  String get locationDenied;

  /// No description provided for @locationApproximate.
  ///
  /// In en, this message translates to:
  /// **'Your phone is only sharing an approximate location. Switch on precise location for ArogyaPath to see exact distances.'**
  String get locationApproximate;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @googleNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not connected yet. Use your email and password.'**
  String get googleNotConnected;

  /// No description provided for @tileServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get tileServices;

  /// No description provided for @tileFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get tileFlagged;

  /// No description provided for @tileNextToken.
  ///
  /// In en, this message translates to:
  /// **'Next token'**
  String get tileNextToken;

  /// No description provided for @tileWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get tileWaiting;

  /// No description provided for @tileStops.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get tileStops;

  /// No description provided for @closeTheDay.
  ///
  /// In en, this message translates to:
  /// **'Close the day'**
  String get closeTheDay;

  /// No description provided for @startDutyFirst.
  ///
  /// In en, this message translates to:
  /// **'Start duty to register patients and share your location.'**
  String get startDutyFirst;

  /// No description provided for @sharingLocation.
  ///
  /// In en, this message translates to:
  /// **'Your location is being shared. The public app shows this van as running.'**
  String get sharingLocation;

  /// No description provided for @notSharingLocation.
  ///
  /// In en, this message translates to:
  /// **'Location sharing is off. This van is hidden from the public app.'**
  String get notSharingLocation;

  /// No description provided for @noVanAssigned.
  ///
  /// In en, this message translates to:
  /// **'No van assigned'**
  String get noVanAssigned;

  /// No description provided for @noVanAssignedBlurb.
  ///
  /// In en, this message translates to:
  /// **'Your organisation has not rostered you on a van today.'**
  String get noVanAssignedBlurb;

  /// No description provided for @route.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get route;

  /// No description provided for @shift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get shift;

  /// No description provided for @stops.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get stops;

  /// No description provided for @todaysQueue.
  ///
  /// In en, this message translates to:
  /// **'Today\'s queue'**
  String get todaysQueue;

  /// No description provided for @nowServing.
  ///
  /// In en, this message translates to:
  /// **'Now serving'**
  String get nowServing;

  /// No description provided for @nobodyWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nobody waiting'**
  String get nobodyWaiting;

  /// No description provided for @registerPatient.
  ///
  /// In en, this message translates to:
  /// **'Register patient'**
  String get registerPatient;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @noShow.
  ///
  /// In en, this message translates to:
  /// **'No show'**
  String get noShow;

  /// No description provided for @waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waiting;

  /// No description provided for @registered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get registered;

  /// No description provided for @equipmentStatus.
  ///
  /// In en, this message translates to:
  /// **'Equipment status'**
  String get equipmentStatus;

  /// No description provided for @todaysServices.
  ///
  /// In en, this message translates to:
  /// **'Today\'s services'**
  String get todaysServices;

  /// No description provided for @liveLocation.
  ///
  /// In en, this message translates to:
  /// **'Live location'**
  String get liveLocation;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @emergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get emergency;

  /// No description provided for @staffSignInRow.
  ///
  /// In en, this message translates to:
  /// **'Staff sign-in'**
  String get staffSignInRow;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @catGeneralCheckup.
  ///
  /// In en, this message translates to:
  /// **'General check-up'**
  String get catGeneralCheckup;

  /// No description provided for @catMaternalChild.
  ///
  /// In en, this message translates to:
  /// **'Mother & child'**
  String get catMaternalChild;

  /// No description provided for @catHivTesting.
  ///
  /// In en, this message translates to:
  /// **'HIV testing'**
  String get catHivTesting;

  /// No description provided for @catTbScreening.
  ///
  /// In en, this message translates to:
  /// **'TB screening'**
  String get catTbScreening;

  /// No description provided for @catImmunisation.
  ///
  /// In en, this message translates to:
  /// **'Immunisation'**
  String get catImmunisation;

  /// No description provided for @catChronicCare.
  ///
  /// In en, this message translates to:
  /// **'Diabetes & BP'**
  String get catChronicCare;

  /// No description provided for @catEyeCare.
  ///
  /// In en, this message translates to:
  /// **'Eye care'**
  String get catEyeCare;

  /// No description provided for @catDentalCare.
  ///
  /// In en, this message translates to:
  /// **'Dental care'**
  String get catDentalCare;

  /// No description provided for @catMentalHealth.
  ///
  /// In en, this message translates to:
  /// **'Mental health'**
  String get catMentalHealth;

  /// No description provided for @catLabTests.
  ///
  /// In en, this message translates to:
  /// **'Lab tests'**
  String get catLabTests;

  /// No description provided for @catPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Free medicines'**
  String get catPharmacy;

  /// No description provided for @catCounselling.
  ///
  /// In en, this message translates to:
  /// **'Counselling'**
  String get catCounselling;

  /// No description provided for @vanStatusOnDuty.
  ///
  /// In en, this message translates to:
  /// **'Seeing patients'**
  String get vanStatusOnDuty;

  /// No description provided for @vanStatusEnRoute.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get vanStatusEnRoute;

  /// No description provided for @vanStatusOnBreak.
  ///
  /// In en, this message translates to:
  /// **'On a break'**
  String get vanStatusOnBreak;

  /// No description provided for @vanStatusOffDuty.
  ///
  /// In en, this message translates to:
  /// **'Not running today'**
  String get vanStatusOffDuty;

  /// No description provided for @vanShortOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get vanShortOpen;

  /// No description provided for @vanShortMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving'**
  String get vanShortMoving;

  /// No description provided for @vanShortBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get vanShortBreak;

  /// No description provided for @vanShortClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get vanShortClosed;

  /// No description provided for @orgNgo.
  ///
  /// In en, this message translates to:
  /// **'NGO'**
  String get orgNgo;

  /// No description provided for @orgGovernment.
  ///
  /// In en, this message translates to:
  /// **'Government'**
  String get orgGovernment;

  /// No description provided for @orgHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital outreach'**
  String get orgHospital;

  /// No description provided for @purposePublic.
  ///
  /// In en, this message translates to:
  /// **'Find a healthcare van near you'**
  String get purposePublic;

  /// No description provided for @purposeOperator.
  ///
  /// In en, this message translates to:
  /// **'Run today\'s duty on your van'**
  String get purposeOperator;

  /// No description provided for @purposeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Manage vans, staff and services'**
  String get purposeAdmin;

  /// No description provided for @stopDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stopDone;

  /// No description provided for @stopHereNow.
  ///
  /// In en, this message translates to:
  /// **'Here now'**
  String get stopHereNow;

  /// No description provided for @stopNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get stopNext;

  /// No description provided for @topicServiceQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality of care'**
  String get topicServiceQuality;

  /// No description provided for @topicWaitingTime.
  ///
  /// In en, this message translates to:
  /// **'Waiting time'**
  String get topicWaitingTime;

  /// No description provided for @topicStaffBehaviour.
  ///
  /// In en, this message translates to:
  /// **'Staff behaviour'**
  String get topicStaffBehaviour;

  /// No description provided for @topicMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines available'**
  String get topicMedicines;

  /// No description provided for @topicTiming.
  ///
  /// In en, this message translates to:
  /// **'Van arrived on time'**
  String get topicTiming;

  /// No description provided for @topicInformation.
  ///
  /// In en, this message translates to:
  /// **'Information in the app'**
  String get topicInformation;

  /// No description provided for @feedbackAboutApp.
  ///
  /// In en, this message translates to:
  /// **'ArogyaPath app'**
  String get feedbackAboutApp;

  /// No description provided for @kindEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get kindEmergency;

  /// No description provided for @kindHealth.
  ///
  /// In en, this message translates to:
  /// **'Health advice'**
  String get kindHealth;

  /// No description provided for @kindWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get kindWomen;

  /// No description provided for @kindChild.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get kindChild;

  /// No description provided for @kindMental.
  ///
  /// In en, this message translates to:
  /// **'Mental health'**
  String get kindMental;

  /// No description provided for @kindHiv.
  ///
  /// In en, this message translates to:
  /// **'HIV & sexual health'**
  String get kindHiv;

  /// No description provided for @bloodBank.
  ///
  /// In en, this message translates to:
  /// **'Blood bank'**
  String get bloodBank;

  /// No description provided for @bloodBankSubtitle.
  ///
  /// In en, this message translates to:
  /// **'With AIIMS, across Delhi NCR.'**
  String get bloodBankSubtitle;

  /// No description provided for @bloodFabTooltip.
  ///
  /// In en, this message translates to:
  /// **'Blood bank, with AIIMS'**
  String get bloodFabTooltip;

  /// No description provided for @bloodPartnerWith.
  ///
  /// In en, this message translates to:
  /// **'In partnership with'**
  String get bloodPartnerWith;

  /// No description provided for @bloodPartnerName.
  ///
  /// In en, this message translates to:
  /// **'All India Institute of Medical Sciences'**
  String get bloodPartnerName;

  /// No description provided for @bloodPartnerNote.
  ///
  /// In en, this message translates to:
  /// **'Every unit is collected, tested and issued at an AIIMS licensed blood centre.'**
  String get bloodPartnerNote;

  /// No description provided for @bloodIntentDonate.
  ///
  /// In en, this message translates to:
  /// **'I can give blood'**
  String get bloodIntentDonate;

  /// No description provided for @bloodIntentReceive.
  ///
  /// In en, this message translates to:
  /// **'I need blood'**
  String get bloodIntentReceive;

  /// No description provided for @bloodYourGroup.
  ///
  /// In en, this message translates to:
  /// **'Your blood group'**
  String get bloodYourGroup;

  /// No description provided for @bloodWhichGroup.
  ///
  /// In en, this message translates to:
  /// **'Which group do you need?'**
  String get bloodWhichGroup;

  /// No description provided for @bloodGroupHelpDonate.
  ///
  /// In en, this message translates to:
  /// **'Not sure? Leave it blank. AIIMS types every donation before it is used.'**
  String get bloodGroupHelpDonate;

  /// No description provided for @bloodGroupHelpReceive.
  ///
  /// In en, this message translates to:
  /// **'It is printed on the patient\'s hospital card.'**
  String get bloodGroupHelpReceive;

  /// No description provided for @bloodRhPositive.
  ///
  /// In en, this message translates to:
  /// **'positive'**
  String get bloodRhPositive;

  /// No description provided for @bloodRhNegative.
  ///
  /// In en, this message translates to:
  /// **'negative'**
  String get bloodRhNegative;

  /// No description provided for @bloodUniversalDonor.
  ///
  /// In en, this message translates to:
  /// **'Universal donor. Your red cells can be given to anyone.'**
  String get bloodUniversalDonor;

  /// No description provided for @bloodUniversalRecipient.
  ///
  /// In en, this message translates to:
  /// **'You can be given any group.'**
  String get bloodUniversalRecipient;

  /// No description provided for @bloodStockPlenty.
  ///
  /// In en, this message translates to:
  /// **'Well stocked'**
  String get bloodStockPlenty;

  /// No description provided for @bloodStockAdequate.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get bloodStockAdequate;

  /// No description provided for @bloodStockLow.
  ///
  /// In en, this message translates to:
  /// **'Running low'**
  String get bloodStockLow;

  /// No description provided for @bloodStockCritical.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get bloodStockCritical;

  /// No description provided for @bloodAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability right now'**
  String get bloodAvailability;

  /// No description provided for @bloodNetworkStock.
  ///
  /// In en, this message translates to:
  /// **'{units} units across {centres} AIIMS centres'**
  String bloodNetworkStock(int units, int centres);

  /// No description provided for @bloodUnitsHeld.
  ///
  /// In en, this message translates to:
  /// **'{units} units'**
  String bloodUnitsHeld(int units);

  /// No description provided for @bloodNoStockHere.
  ///
  /// In en, this message translates to:
  /// **'None of this group here'**
  String get bloodNoStockHere;

  /// No description provided for @bloodAlsoWorks.
  ///
  /// In en, this message translates to:
  /// **'These also work for {group}'**
  String bloodAlsoWorks(String group);

  /// No description provided for @bloodAlsoWorksNote.
  ///
  /// In en, this message translates to:
  /// **'Compatible groups on an AIIMS shelf right now. A counter can issue any of them.'**
  String get bloodAlsoWorksNote;

  /// No description provided for @bloodUpdatedAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {minutes} min ago'**
  String bloodUpdatedAgo(int minutes);

  /// No description provided for @bloodRequestUnits.
  ///
  /// In en, this message translates to:
  /// **'Request units'**
  String get bloodRequestUnits;

  /// No description provided for @bloodCallCounter.
  ///
  /// In en, this message translates to:
  /// **'Call AIIMS'**
  String get bloodCallCounter;

  /// No description provided for @bloodWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk in'**
  String get bloodWalkIn;

  /// No description provided for @bloodCamps.
  ///
  /// In en, this message translates to:
  /// **'Where you can give'**
  String get bloodCamps;

  /// No description provided for @bloodCampsNote.
  ///
  /// In en, this message translates to:
  /// **'AIIMS collection teams set up beside our vans, so you give blood where you already are. Nothing to book and no form to fill in — bring a photo ID, eat before you come, and drink water.'**
  String get bloodCampsNote;

  /// No description provided for @bloodWithVan.
  ///
  /// In en, this message translates to:
  /// **'With van {vanId}'**
  String bloodWithVan(String vanId);

  /// No description provided for @bloodEligibility.
  ///
  /// In en, this message translates to:
  /// **'Before you give'**
  String get bloodEligibility;

  /// No description provided for @bloodEligibleAge.
  ///
  /// In en, this message translates to:
  /// **'Aged 18 to 65'**
  String get bloodEligibleAge;

  /// No description provided for @bloodEligibleWeight.
  ///
  /// In en, this message translates to:
  /// **'Weigh more than 45 kg'**
  String get bloodEligibleWeight;

  /// No description provided for @bloodEligibleGap.
  ///
  /// In en, this message translates to:
  /// **'At least 90 days since you last gave'**
  String get bloodEligibleGap;

  /// No description provided for @bloodEligibleWell.
  ///
  /// In en, this message translates to:
  /// **'Well today, with no fever and no antibiotics'**
  String get bloodEligibleWell;

  /// No description provided for @bloodEligibilityNote.
  ///
  /// In en, this message translates to:
  /// **'AIIMS checks your haemoglobin and blood pressure first. Giving takes about ten minutes, and one bag can be split between three patients.'**
  String get bloodEligibilityNote;

  /// No description provided for @bloodYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get bloodYourName;

  /// No description provided for @bloodMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get bloodMobile;

  /// No description provided for @bloodPickGroupFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick a blood group first'**
  String get bloodPickGroupFirst;

  /// No description provided for @bloodPickCentreFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick a centre first'**
  String get bloodPickCentreFirst;

  /// No description provided for @bloodUnitsNeeded.
  ///
  /// In en, this message translates to:
  /// **'Units needed'**
  String get bloodUnitsNeeded;

  /// No description provided for @bloodRequestRaised.
  ///
  /// In en, this message translates to:
  /// **'Request raised'**
  String get bloodRequestRaised;

  /// No description provided for @bloodShowAtCounter.
  ///
  /// In en, this message translates to:
  /// **'Show this at the AIIMS counter'**
  String get bloodShowAtCounter;

  /// No description provided for @bloodRequestNextSteps.
  ///
  /// In en, this message translates to:
  /// **'AIIMS has your request. Their counter will call you to confirm the units and the paperwork the hospital needs.'**
  String get bloodRequestNextSteps;

  /// No description provided for @bloodBackToBank.
  ///
  /// In en, this message translates to:
  /// **'Back to the blood bank'**
  String get bloodBackToBank;

  /// No description provided for @bloodNotificationRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'AIIMS has your blood request'**
  String get bloodNotificationRequestTitle;

  /// No description provided for @bloodNotificationRequestBody.
  ///
  /// In en, this message translates to:
  /// **'AIIMS is checking {units} units of {group} for you. Your reference is {reference}.'**
  String bloodNotificationRequestBody(
    int units,
    String group,
    String reference,
  );
}

class _AppTextDelegate extends LocalizationsDelegate<AppText> {
  const _AppTextDelegate();

  @override
  Future<AppText> load(Locale locale) {
    return SynchronousFuture<AppText>(lookupAppText(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppTextDelegate old) => false;
}

AppText lookupAppText(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppTextEn();
    case 'hi':
      return AppTextHi();
  }

  throw FlutterError(
    'AppText.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
