import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

enum EmergencyKind { emergency, health, women, child, mental, hiv }

/// A number worth having when something is wrong.
class EmergencyContact {
  const EmergencyContact({
    required this.name,
    required this.number,
    required this.description,
    required this.kind,
    this.isTollFree = true,
    this.isAllHours = true,
  });

  final String name;
  final String number;
  final String description;
  final EmergencyKind kind;
  final bool isTollFree;
  final bool isAllHours;
}

extension EmergencyKindX on EmergencyKind {
  String label(AppText t) => switch (this) {
    EmergencyKind.emergency => t.kindEmergency,
    EmergencyKind.health => t.kindHealth,
    EmergencyKind.women => t.kindWomen,
    EmergencyKind.child => t.kindChild,
    EmergencyKind.mental => t.kindMental,
    EmergencyKind.hiv => t.kindHiv,
  };

  IconData get icon => switch (this) {
    EmergencyKind.emergency => Icons.emergency_rounded,
    EmergencyKind.health => Icons.health_and_safety_rounded,
    EmergencyKind.women => Icons.woman_rounded,
    EmergencyKind.child => Icons.child_care_rounded,
    EmergencyKind.mental => Icons.psychology_rounded,
    EmergencyKind.hiv => Icons.favorite_rounded,
  };

  Color get color => switch (this) {
    EmergencyKind.emergency => AppColors.alert,
    EmergencyKind.health => AppColors.teal,
    EmergencyKind.women => const Color(0xFFC2568B),
    EmergencyKind.child => AppColors.info,
    EmergencyKind.mental => const Color(0xFF6C6AA8),
    EmergencyKind.hiv => AppColors.alert,
  };
}
