import 'user_role.dart';

/// Who is currently using the app.
///
/// For the MVP this is produced by the mock auth service. When a real backend
/// lands, only the service changes — everything downstream reads this shape.
class AuthSession {
  const AuthSession({
    required this.role,
    required this.displayName,
    required this.organisation,
    this.identifier,
    this.assignedVanId,
    this.designation,
  });

  final UserRole role;
  final String displayName;
  final String organisation;

  /// Mobile number for operators, work email for admins.
  final String? identifier;

  /// The van this operator is rostered on today, e.g. `DL-MHV-014`.
  final String? assignedVanId;

  /// Job title, e.g. `Van operator` or `Programme manager`.
  final String? designation;

  /// A public user browsing without signing in.
  static const AuthSession guest = AuthSession(
    role: UserRole.publicUser,
    displayName: 'Guest',
    organisation: 'ArogyaPath',
  );

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'))
      ..removeWhere((p) => p.isEmpty);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
