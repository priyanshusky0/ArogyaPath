import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// The three ways into ArogyaPath.
///
/// Public users read the network; operators run a van and feed it; admins own
/// the network itself. Everything role-specific in the app hangs off this.
enum UserRole { publicUser, vanOperator, admin }

extension UserRoleX on UserRole {
  String label(AppText t) => switch (this) {
    UserRole.publicUser => t.publicUser,
    UserRole.vanOperator => t.vanOperator,
    UserRole.admin => t.adminOrganisation,
  };

  /// One line on what this person opens the app to do.
  String purpose(AppText t) => switch (this) {
    UserRole.publicUser => t.purposePublic,
    UserRole.vanOperator => t.purposeOperator,
    UserRole.admin => t.purposeAdmin,
  };

  IconData get icon => switch (this) {
    UserRole.publicUser => Icons.person_pin_circle_rounded,
    UserRole.vanOperator => Icons.local_shipping_rounded,
    UserRole.admin => Icons.apartment_rounded,
  };

  Color get accent => switch (this) {
    UserRole.publicUser => AppColors.teal,
    UserRole.vanOperator => AppColors.navy,
    UserRole.admin => AppColors.info,
  };

  /// Public users go straight in; staff sign in first.
  bool get requiresSignIn => this != UserRole.publicUser;
}
