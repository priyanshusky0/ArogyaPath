import '../../../core/models/auth_session.dart';
import '../../../core/models/user_role.dart';

/// A sign-in that was refused, carrying a message meant for the person
/// looking at the screen.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Stand-in for the real sign-in service.
///
/// It checks a fixed set of demo accounts and waits long enough for the
/// button's loading state to register. When a backend arrives, this class is
/// what gets replaced — the screens call it through the same two methods and
/// receive the same [AuthSession].
class MockAuthService {
  const MockAuthService();

  static const Duration _latency = Duration(milliseconds: 900);

  /// Shown on the operator screen so a demo can be run without a cheat sheet.
  static const String demoOperatorEmail = 'sunita@sehatfoundation.org';

  static const String demoOperatorPassword = 'arogya2026';

  static const String demoAdminEmail = 'admin@sehatfoundation.org';
  static const String demoAdminPassword = 'arogya2026';

  Future<AuthSession> signInOperator({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);

    if (email.trim().toLowerCase() != demoOperatorEmail) {
      throw const AuthFailure(
        'No van operator is registered with this email address.',
      );
    }
    if (password != demoOperatorPassword) {
      throw const AuthFailure('That password does not match this account.');
    }

    return const AuthSession(
      role: UserRole.vanOperator,
      displayName: 'Sunita Rawat',
      organisation: 'Sehat Foundation',
      identifier: demoOperatorEmail,
      assignedVanId: 'DL-MHV-014',
      designation: 'Van operator',
    );
  }

  Future<AuthSession> signInAdmin({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);

    if (email.trim().toLowerCase() != demoAdminEmail) {
      throw const AuthFailure('No organisation account uses this email.');
    }
    if (password != demoAdminPassword) {
      throw const AuthFailure('That password is not right. Try again.');
    }

    return const AuthSession(
      role: UserRole.admin,
      displayName: 'Anil Mehra',
      organisation: 'Sehat Foundation',
      identifier: demoAdminEmail,
      designation: 'Programme manager',
    );
  }
}
