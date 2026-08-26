import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';

/// Which way a route arrives.
enum _Style {
  /// A lateral push: the new screen rises and fades in over the old one.
  push,

  /// A cross-fade, used where two screens share the same surface, as when the
  /// splash video hands over to the welcome screen.
  fade,
}

/// Page transitions for ArogyaPath.
///
/// The curve is built once per route and disposed with it. Flutter calls
/// [buildTransitions] on every frame of a transition, so constructing a
/// CurvedAnimation in there would allocate one per frame, each attaching a
/// listener to the route animation that nothing ever releases. That is paid on
/// every single navigation, which is exactly where the app should feel light.
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute.push({required Widget page, super.settings})
    : _style = _Style.push,
      super(
        transitionDuration: AppMotion.page,
        reverseTransitionDuration: AppMotion.base,
        pageBuilder: (_, _, _) => page,
      );

  AppPageRoute.fade({
    required Widget page,
    super.settings,
    Duration duration = AppMotion.splashFade,
  }) : _style = _Style.fade,
       super(
         transitionDuration: duration,
         reverseTransitionDuration: AppMotion.base,
         opaque: false,
         pageBuilder: (_, _, _) => page,
       );

  final _Style _style;

  /// Tweens hold no listeners, so one shared instance is safe and free.
  static final Animatable<Offset> _rise = Tween<Offset>(
    begin: const Offset(0, 0.035),
    end: Offset.zero,
  );

  CurvedAnimation? _curved;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved =
        _curved ??= switch (_style) {
          _Style.push => CurvedAnimation(
            parent: animation,
            curve: AppMotion.emphasised,
            reverseCurve: Curves.easeInCubic,
          ),
          _Style.fade => CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          ),
        };

    return switch (_style) {
      _Style.push => FadeTransition(
        opacity: curved,
        child: SlideTransition(position: curved.drive(_rise), child: child),
      ),
      _Style.fade => FadeTransition(opacity: curved, child: child),
    };
  }

  @override
  void dispose() {
    _curved?.dispose();
    super.dispose();
  }
}
