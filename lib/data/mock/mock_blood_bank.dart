import 'package:flutter/material.dart';

import '../models/blood_bank.dart';

/// The AIIMS blood bank network, as ArogyaPath sees it.
///
/// The centres, their addresses and their coordinates are real: these are
/// the AIIMS units that actually hold a blood transfusion licence, and a
/// person who follows the directions in this app has to arrive at a door
/// that exists.
///
/// The unit counts are mock. A real inventory comes from eRaktKosh, the
/// national blood bank register AIIMS already reports into, and replacing
/// [MockBloodBank] with that client is the whole of the change.
///
/// The phone number is the published AIIMS switchboard for every centre.
/// Direct counter lines are deliberately not guessed here — a wrong number
/// on a screen someone reads during a transfusion is worse than one extra
/// transfer through a switchboard.
class MockBloodBank {
  const MockBloodBank._();

  /// AIIMS New Delhi's published board number.
  static const String aiimsSwitchboard = '01126588500';

  static List<BloodBankCentre> centres() => List.unmodifiable(_centres);

  static BloodBankCentre? centreById(String id) {
    for (final centre in _centres) {
      if (centre.id == id) return centre;
    }
    return null;
  }

  static List<BloodDrive> drives() => List.unmodifiable(_drives);

  static const List<BloodBankCentre> _centres = [
    BloodBankCentre(
      id: 'aiims-ntbc',
      name: 'National Blood Transfusion Centre',
      institute: 'AIIMS New Delhi',
      address: 'Ansari Nagar East, near AIIMS Metro Gate 1',
      area: 'Ansari Nagar',
      city: 'New Delhi',
      latitude: 28.5672,
      longitude: 77.2100,
      phone: aiimsSwitchboard,
      hours: 'Open 24 hours',
      isAllHours: true,
      acceptsDonors: true,
      updatedMinutesAgo: 8,
      units: {
        BloodGroup.oPos: 34,
        BloodGroup.oNeg: 6,
        BloodGroup.aPos: 21,
        BloodGroup.aNeg: 3,
        BloodGroup.bPos: 28,
        BloodGroup.bNeg: 5,
        BloodGroup.abPos: 11,
        BloodGroup.abNeg: 2,
      },
    ),
    BloodBankCentre(
      id: 'aiims-trauma',
      name: 'Trauma Centre Blood Bank',
      institute: 'JPN Apex Trauma Centre, AIIMS',
      address: 'Ring Road, Raj Nagar, opposite Safdarjung Hospital',
      area: 'Raj Nagar',
      city: 'New Delhi',
      latitude: 28.5687,
      longitude: 77.2065,
      phone: aiimsSwitchboard,
      hours: 'Open 24 hours',
      isAllHours: true,
      // The trauma bank issues around the clock but collects only at camps:
      // its counters are held for the theatres upstairs.
      acceptsDonors: false,
      updatedMinutesAgo: 3,
      units: {
        BloodGroup.oPos: 19,
        BloodGroup.oNeg: 9,
        BloodGroup.aPos: 12,
        BloodGroup.aNeg: 4,
        BloodGroup.bPos: 14,
        BloodGroup.bNeg: 2,
        BloodGroup.abPos: 6,
        BloodGroup.abNeg: 0,
      },
    ),
    BloodBankCentre(
      id: 'aiims-jhajjar',
      name: 'NCI Blood Centre, Jhajjar',
      institute: 'National Cancer Institute, AIIMS',
      address: 'Badhsa village, Jhajjar, Haryana',
      area: 'Badhsa',
      city: 'Jhajjar',
      latitude: 28.6152,
      longitude: 76.7286,
      phone: aiimsSwitchboard,
      hours: '8:00 am – 8:00 pm',
      isAllHours: false,
      acceptsDonors: true,
      updatedMinutesAgo: 22,
      units: {
        BloodGroup.oPos: 16,
        BloodGroup.oNeg: 2,
        BloodGroup.aPos: 9,
        BloodGroup.aNeg: 1,
        BloodGroup.bPos: 13,
        BloodGroup.bNeg: 4,
        BloodGroup.abPos: 5,
        BloodGroup.abNeg: 1,
      },
    ),
  ];

  /// Camps run by an AIIMS collection team alongside an ArogyaPath van.
  ///
  /// Sited at stops the vans already keep, so a donor gives blood in the
  /// market they were walking through rather than travelling to Ansari Nagar
  /// and back.
  static const List<BloodDrive> _drives = [
    BloodDrive(
      id: 'camp-seelampur',
      title: 'AIIMS donation camp',
      venue: 'Seelampur Metro Gate 2, beside the ArogyaPath van',
      area: 'Seelampur',
      city: 'Delhi',
      dayLabel: 'Today',
      startTime: TimeOfDay(hour: 9, minute: 0),
      endTime: TimeOfDay(hour: 14, minute: 0),
      latitude: 28.6702,
      longitude: 77.2775,
      vanId: 'DL-MHV-014',
    ),
    BloodDrive(
      id: 'camp-karol-bagh',
      title: 'AIIMS donation camp',
      venue: 'Ajmal Khan Park, Gate 1',
      area: 'Karol Bagh',
      city: 'Delhi',
      dayLabel: 'Tomorrow',
      startTime: TimeOfDay(hour: 8, minute: 30),
      endTime: TimeOfDay(hour: 13, minute: 30),
      latitude: 28.6519,
      longitude: 77.1905,
      vanId: 'DL-MHV-002',
    ),
    BloodDrive(
      id: 'camp-noida-18',
      title: 'World Blood Donor Day camp',
      venue: 'Atta Market, Gate 3',
      area: 'Sector 18',
      city: 'Noida',
      dayLabel: 'Sat, 23 Aug',
      startTime: TimeOfDay(hour: 10, minute: 0),
      endTime: TimeOfDay(hour: 16, minute: 0),
      latitude: 28.5706,
      longitude: 77.3261,
      vanId: 'UP-MHV-112',
    ),
    BloodDrive(
      id: 'camp-dwarka',
      title: 'AIIMS donation camp',
      venue: 'Opposite Dwarka Sector 12 Metro',
      area: 'Dwarka Sector 12',
      city: 'Delhi',
      dayLabel: 'Sun, 24 Aug',
      startTime: TimeOfDay(hour: 9, minute: 0),
      endTime: TimeOfDay(hour: 15, minute: 0),
      latitude: 28.5921,
      longitude: 77.0460,
      vanId: 'DL-MHV-007',
    ),
    BloodDrive(
      id: 'camp-ansari-nagar',
      title: 'Walk-in donation, any weekday',
      venue: 'National Blood Transfusion Centre, AIIMS',
      area: 'Ansari Nagar',
      city: 'New Delhi',
      dayLabel: 'Mon – Sat',
      startTime: TimeOfDay(hour: 9, minute: 0),
      endTime: TimeOfDay(hour: 17, minute: 0),
      latitude: 28.5672,
      longitude: 77.2100,
    ),
  ];
}
