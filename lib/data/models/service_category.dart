import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// The kinds of care a mobile healthcare van can offer.
///
/// The categories drive filtering, marker colouring and the service chips the
/// public sees, so they stay deliberately coarse — a person searching for a
/// blood test should not have to know which of nine lab categories it sits in.
enum ServiceCategory {
  generalCheckup,
  maternalChild,
  hivTesting,
  tbScreening,
  immunisation,
  chronicCare,
  eyeCare,
  dentalCare,
  mentalHealth,
  labTests,
  pharmacy,
  counselling,
}

extension ServiceCategoryX on ServiceCategory {
  /// Takes the lookup rather than a BuildContext so the caller decides once
  /// per build where the strings come from, and so this stays usable from
  /// places that sort or filter categories without a context to hand.
  String label(AppText t) => switch (this) {
    ServiceCategory.generalCheckup => t.catGeneralCheckup,
    ServiceCategory.maternalChild => t.catMaternalChild,
    ServiceCategory.hivTesting => t.catHivTesting,
    ServiceCategory.tbScreening => t.catTbScreening,
    ServiceCategory.immunisation => t.catImmunisation,
    ServiceCategory.chronicCare => t.catChronicCare,
    ServiceCategory.eyeCare => t.catEyeCare,
    ServiceCategory.dentalCare => t.catDentalCare,
    ServiceCategory.mentalHealth => t.catMentalHealth,
    ServiceCategory.labTests => t.catLabTests,
    ServiceCategory.pharmacy => t.catPharmacy,
    ServiceCategory.counselling => t.catCounselling,
  };

  IconData get icon => switch (this) {
    ServiceCategory.generalCheckup => Icons.medical_services_rounded,
    ServiceCategory.maternalChild => Icons.child_friendly_rounded,
    ServiceCategory.hivTesting => Icons.bloodtype_rounded,
    ServiceCategory.tbScreening => Icons.masks_rounded,
    ServiceCategory.immunisation => Icons.vaccines_rounded,
    ServiceCategory.chronicCare => Icons.monitor_heart_rounded,
    ServiceCategory.eyeCare => Icons.visibility_rounded,
    ServiceCategory.dentalCare => Icons.sentiment_satisfied_rounded,
    ServiceCategory.mentalHealth => Icons.psychology_rounded,
    ServiceCategory.labTests => Icons.science_rounded,
    ServiceCategory.pharmacy => Icons.medication_rounded,
    ServiceCategory.counselling => Icons.forum_rounded,
  };

  Color get accent => switch (this) {
    ServiceCategory.generalCheckup => AppColors.teal,
    ServiceCategory.maternalChild => const Color(0xFFC2568B),
    ServiceCategory.hivTesting => AppColors.alert,
    ServiceCategory.tbScreening => const Color(0xFF7A5AA8),
    ServiceCategory.immunisation => AppColors.info,
    ServiceCategory.chronicCare => const Color(0xFFD07A28),
    ServiceCategory.eyeCare => const Color(0xFF2E8FA8),
    ServiceCategory.dentalCare => const Color(0xFF5C8A3A),
    ServiceCategory.mentalHealth => const Color(0xFF6C6AA8),
    ServiceCategory.labTests => AppColors.navySoft,
    ServiceCategory.pharmacy => AppColors.live,
    ServiceCategory.counselling => AppColors.tealDeep,
  };
}
