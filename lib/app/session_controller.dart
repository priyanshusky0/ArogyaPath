import 'package:flutter/foundation.dart';

import '../core/models/auth_session.dart';
import '../core/models/user_role.dart';

/// Holds who is using the app right now.
///
/// It is deliberately thin. The MVP has no backend, so there is nothing to
/// persist or refresh — but every screen already reads the session from one
/// place, which is what makes swapping in a real auth service a small change.
class SessionController extends ChangeNotifier {
  AuthSession? _session;

  AuthSession? get session => _session;
  bool get isSignedIn => _session != null;
  UserRole? get role => _session?.role;

  void start(AuthSession session) {
    _session = session;
    notifyListeners();
  }

  /// Enter as a public user, no credentials required.
  void continueAsGuest() => start(AuthSession.guest);

  void end() {
    _session = null;
    notifyListeners();
  }
}
