import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// Why someone opened the blood bank.
///
/// The two errands are opposites — one person has something to give, the
/// other needs something now — and almost nothing on the screen is useful to
/// both. So the screen asks once, up front, rather than showing everyone a
/// page that is half irrelevant.
enum BloodIntent { donate, receive }

/// The eight ABO/Rh groups.
///
/// Ordered by how common they are in India, so the group most people are
/// looking for is the first one their thumb reaches.
enum BloodGroup { oPos, bPos, aPos, abPos, oNeg, bNeg, aNeg, abNeg }

/// How much of a group a centre is holding.
enum BloodStockLevel {
  /// Comfortable. Nothing to think about.
  plenty,

  /// Enough for today, not for a run on it.
  adequate,

  /// Days, not weeks. Worth a donor's trip.
  low,

  /// Effectively out. A request against this needs a phone call.
  critical,
}

/// An AIIMS blood centre.
///
/// Unit counts are the live number of bags on the shelf for each group.
class BloodBankCentre {
  const BloodBankCentre({
    required this.id,
    required this.name,
    required this.institute,
    required this.address,
    required this.area,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.hours,
    required this.isAllHours,
    required this.acceptsDonors,
    required this.units,
    required this.updatedMinutesAgo,
  });

  final String id;
  final String name;

  /// The AIIMS body that licenses and runs it.
  final String institute;

  final String address;
  final String area;
  final String city;
  final double latitude;
  final double longitude;
  final String phone;

  /// Counter hours, written the way the notice board writes them.
  final String hours;
  final bool isAllHours;

  /// Some centres issue blood but collect only at organised camps.
  final bool acceptsDonors;

  /// Bags on the shelf, by group.
  final Map<BloodGroup, int> units;

  final int updatedMinutesAgo;

  int unitsFor(BloodGroup group) => units[group] ?? 0;

  BloodStockLevel levelFor(BloodGroup group) {
    final int count = unitsFor(group);
    if (count == 0) return BloodStockLevel.critical;
    if (count <= 4) return BloodStockLevel.low;
    if (count <= 12) return BloodStockLevel.adequate;
    return BloodStockLevel.plenty;
  }

  bool hasStockFor(BloodGroup group) => unitsFor(group) > 0;

  /// Every bag on the shelf, all groups together.
  int get totalUnits => units.values.fold(0, (sum, n) => sum + n);

  /// Straight-line distance, the same measure the van cards use.
  double distanceKmFrom(double lat, double lng) {
    const double earthRadiusKm = 6371;
    double toRad(double d) => d * math.pi / 180;

    final double dLat = toRad(latitude - lat);
    final double dLng = toRad(longitude - lng);
    final double a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(toRad(lat)) *
            math.cos(toRad(latitude)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}

/// A donation camp: an AIIMS collection team parked at an ArogyaPath van
/// stop for a day.
///
/// This is the whole point of the partnership. AIIMS has the licence, the
/// cold chain and the testing lab; ArogyaPath has vans already standing in
/// the neighbourhoods donors live in.
class BloodDrive {
  const BloodDrive({
    required this.id,
    required this.title,
    required this.venue,
    required this.area,
    required this.city,
    required this.dayLabel,
    required this.startTime,
    required this.endTime,
    required this.latitude,
    required this.longitude,
    this.vanId,
  });

  final String id;
  final String title;
  final String venue;
  final String area;
  final String city;

  /// `Today`, `Tomorrow`, `Sat 23 Aug` — whichever reads fastest.
  final String dayLabel;

  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final double latitude;
  final double longitude;

  /// Set when the camp runs alongside one of our vans.
  final String? vanId;

  /// `9:00 am – 2:00 pm`, in the same shape [VanService] writes timings.
  String get window => '${_fmt(startTime)} – ${_fmt(endTime)}';

  static String _fmt(TimeOfDay t) {
    final int hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final String minute = t.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${t.period == DayPeriod.am ? 'am' : 'pm'}';
  }
}

/// A patient's ask for units, and the reference that answers for it.
///
/// Only the receiving side produces one of these. Giving blood asks nothing
/// of a donor in advance — they read where the camp is and turn up — so
/// there is nothing to record until they are standing at the table.
class BloodRequest {
  const BloodRequest({
    required this.reference,
    required this.group,
    required this.name,
    required this.mobile,
    required this.place,
    required this.units,
  });

  /// Short enough to read down a phone line to an AIIMS counter.
  final String reference;

  final BloodGroup group;
  final String name;
  final String mobile;

  /// The centre the request was raised against.
  final String place;

  /// Bags asked for.
  final int units;
}

extension BloodIntentX on BloodIntent {
  String label(AppText t) => switch (this) {
    BloodIntent.donate => t.bloodIntentDonate,
    BloodIntent.receive => t.bloodIntentReceive,
  };

  IconData get icon => switch (this) {
    BloodIntent.donate => Icons.volunteer_activism_rounded,
    BloodIntent.receive => Icons.bloodtype_rounded,
  };
}

extension BloodGroupX on BloodGroup {
  /// `O+`, `AB-`. Never translated: a blood group is written the same way on
  /// a form in Delhi as on one anywhere else, and a reader matching this
  /// against a hospital card needs to see the characters on the card.
  String get label => switch (this) {
    BloodGroup.oPos => 'O+',
    BloodGroup.oNeg => 'O-',
    BloodGroup.aPos => 'A+',
    BloodGroup.aNeg => 'A-',
    BloodGroup.bPos => 'B+',
    BloodGroup.bNeg => 'B-',
    BloodGroup.abPos => 'AB+',
    BloodGroup.abNeg => 'AB-',
  };

  /// Spoken form, for screen readers. "O positive", not "oh plus".
  String spoken(AppText t) {
    final String letters = label.substring(0, label.length - 1);
    final bool positive = label.endsWith('+');
    return '$letters ${positive ? t.bloodRhPositive : t.bloodRhNegative}';
  }

  /// The groups whose red cells this group can safely be given.
  ///
  /// Shown on the receiving side, because a patient told "O- is out" is
  /// often being told the wrong thing: what matters is whether *any*
  /// compatible group is on the shelf.
  List<BloodGroup> get canReceiveFrom => switch (this) {
    BloodGroup.oNeg => const [BloodGroup.oNeg],
    BloodGroup.oPos => const [BloodGroup.oNeg, BloodGroup.oPos],
    BloodGroup.aNeg => const [BloodGroup.oNeg, BloodGroup.aNeg],
    BloodGroup.aPos => const [
      BloodGroup.oNeg,
      BloodGroup.oPos,
      BloodGroup.aNeg,
      BloodGroup.aPos,
    ],
    BloodGroup.bNeg => const [BloodGroup.oNeg, BloodGroup.bNeg],
    BloodGroup.bPos => const [
      BloodGroup.oNeg,
      BloodGroup.oPos,
      BloodGroup.bNeg,
      BloodGroup.bPos,
    ],
    BloodGroup.abNeg => const [
      BloodGroup.oNeg,
      BloodGroup.aNeg,
      BloodGroup.bNeg,
      BloodGroup.abNeg,
    ],
    BloodGroup.abPos => BloodGroup.values,
  };

  /// The groups this group's red cells can be given to.
  List<BloodGroup> get canDonateTo =>
      BloodGroup.values.where((g) => g.canReceiveFrom.contains(this)).toList();

  /// True for O-, the group any patient can be given in an emergency.
  bool get isUniversalDonor => this == BloodGroup.oNeg;

  /// True for AB+, the group that can take any red cells.
  bool get isUniversalRecipient => this == BloodGroup.abPos;
}

extension BloodStockLevelX on BloodStockLevel {
  String label(AppText t) => switch (this) {
    BloodStockLevel.plenty => t.bloodStockPlenty,
    BloodStockLevel.adequate => t.bloodStockAdequate,
    BloodStockLevel.low => t.bloodStockLow,
    BloodStockLevel.critical => t.bloodStockCritical,
  };

  Color get color => switch (this) {
    BloodStockLevel.plenty => AppColors.live,
    BloodStockLevel.adequate => AppColors.teal,
    BloodStockLevel.low => AppColors.warn,
    BloodStockLevel.critical => AppColors.alert,
  };

  /// How full the bar under a group reads. Deliberately not linear with the
  /// unit count — the question is "can I get blood here", not "how many".
  double get fill => switch (this) {
    BloodStockLevel.plenty => 1.0,
    BloodStockLevel.adequate => 0.62,
    BloodStockLevel.low => 0.3,
    BloodStockLevel.critical => 0.08,
  };
}
