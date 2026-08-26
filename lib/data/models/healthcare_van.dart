import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'route_stop.dart';
import 'service_category.dart';
import 'van_service.dart';
import '../../l10n/app_localizations.dart';

/// Who runs the van. It changes what the public can expect — a government
/// van is always free, an NGO van usually is, a hospital outreach van may
/// charge a subsidised fee.
enum OrganisationType { ngo, government, hospital }

/// What the van is doing right now.
enum VanStatus {
  /// Parked at a stop and seeing patients.
  onDuty,

  /// Driving between stops.
  enRoute,

  /// Stopped for a break; will resume today.
  onBreak,

  /// Not running today.
  offDuty,
}

/// A mobile healthcare van.
///
/// This is the centre of ArogyaPath: everything the public sees is either
/// this, or derived from it.
class HealthcareVan {
  const HealthcareVan({
    required this.id,
    required this.name,
    required this.registration,
    required this.organisation,
    required this.organisationType,
    required this.latitude,
    required this.longitude,
    required this.area,
    required this.city,
    required this.landmark,
    required this.status,
    required this.routeName,
    required this.stops,
    required this.services,
    required this.serviceStart,
    required this.serviceEnd,
    required this.dailyCapacity,
    required this.patientsServed,
    required this.operatorName,
    required this.contactNumber,
    required this.hasDoctor,
    required this.lastUpdatedMinutesAgo,
  });

  /// Fleet identifier shown to the public, e.g. `DL-MHV-014`.
  final String id;
  final String name;

  /// Vehicle registration, e.g. `DL 1C AA 4521`.
  final String registration;

  final String organisation;
  final OrganisationType organisationType;

  final double latitude;
  final double longitude;
  final String area;
  final String city;

  /// How a person on foot would find it, e.g. `Near Seelampur Metro Gate 2`.
  final String landmark;

  final VanStatus status;
  final String routeName;
  final List<RouteStop> stops;
  final List<VanService> services;

  /// 24-hour clock.
  final String serviceStart;
  final String serviceEnd;

  final int dailyCapacity;
  final int patientsServed;

  final String operatorName;
  final String contactNumber;
  final bool hasDoctor;

  /// Stands in for a GPS timestamp until live tracking is connected.
  final int lastUpdatedMinutesAgo;

  bool get isLive => status == VanStatus.onDuty || status == VanStatus.enRoute;
  bool get isAcceptingPatients => status == VanStatus.onDuty;

  int get slotsLeft => (dailyCapacity - patientsServed).clamp(0, dailyCapacity);

  Set<ServiceCategory> get categories =>
      services.map((s) => s.category).toSet();

  bool offers(ServiceCategory category) =>
      services.any((s) => s.category == category);

  RouteStop? get currentStop {
    for (final stop in stops) {
      if (stop.state == RouteStopState.current) return stop;
    }
    return null;
  }

  RouteStop? get nextStop {
    for (final stop in stops) {
      if (stop.state == RouteStopState.upcoming) return stop;
    }
    return null;
  }

  /// Straight-line distance in kilometres. Good enough to rank "nearby" —
  /// road distance arrives with real routing.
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

extension VanStatusX on VanStatus {
  String label(AppText t) => switch (this) {
    VanStatus.onDuty => t.vanStatusOnDuty,
    VanStatus.enRoute => t.vanStatusEnRoute,
    VanStatus.onBreak => t.vanStatusOnBreak,
    VanStatus.offDuty => t.vanStatusOffDuty,
  };

  /// Short form for map markers and dense lists.
  String shortLabel(AppText t) => switch (this) {
    VanStatus.onDuty => t.vanShortOpen,
    VanStatus.enRoute => t.vanShortMoving,
    VanStatus.onBreak => t.vanShortBreak,
    VanStatus.offDuty => t.vanShortClosed,
  };

  Color get color => switch (this) {
    VanStatus.onDuty => AppColors.live,
    VanStatus.enRoute => AppColors.info,
    VanStatus.onBreak => AppColors.warn,
    VanStatus.offDuty => AppColors.textTertiary,
  };
}

extension OrganisationTypeX on OrganisationType {
  String label(AppText t) => switch (this) {
    OrganisationType.ngo => t.orgNgo,
    OrganisationType.government => t.orgGovernment,
    OrganisationType.hospital => t.orgHospital,
  };

  IconData get icon => switch (this) {
    OrganisationType.ngo => Icons.volunteer_activism_rounded,
    OrganisationType.government => Icons.account_balance_rounded,
    OrganisationType.hospital => Icons.local_hospital_rounded,
  };
}
