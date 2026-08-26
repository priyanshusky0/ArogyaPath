import 'package:flutter/widgets.dart';

import 'session_controller.dart';

/// Makes the [SessionController] reachable from any screen.
///
/// `AppScope.of(context)` rebuilds with the session; `AppScope.read(context)`
/// only reads it, for callbacks that change it.
class AppScope extends InheritedNotifier<SessionController> {
  const AppScope({
    super.key,
    required SessionController controller,
    required super.child,
  }) : super(notifier: controller);

  static SessionController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this widget.');
    return scope!.notifier!;
  }

  static SessionController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this widget.');
    return scope!.notifier!;
  }
}
