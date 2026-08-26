import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/constants/splash_geometry.dart';
import '../../core/models/user_role.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_chips.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/language_toggle.dart';
import '../../core/widgets/map_surface_scaffold.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/role_card.dart';

/// Where a person picks their way into ArogyaPath.
///
/// When it arrives from the splash it does one orchestrated thing: the mark
/// is drawn at the exact size and place the video left it, then rises into
/// the header while the paper sheet comes up to meet it. After that the
/// screen is completely still — the choice is the only thing to look at.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, this.playIntro = false});

  /// True only when handed over from the splash video.
  final bool playIntro;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  /// Resting size of the mark. The pin-to-wordmark ratio matches the video's,
  /// so scaling the whole lockup lands both parts on their filmed positions.
  static const double _pinSize = 65;
  static const double _wordSize = 30;
  static const double _lockupTopPad = 26;

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  );

  // The mark holds still while the video fades out, then travels.
  late final CurvedAnimation _settle = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.24, 1, curve: Curves.easeOutQuint),
  );
  late final CurvedAnimation _sheet = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.26, 0.88, curve: Curves.easeOutCubic),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.playIntro && !reduceMotion) {
      _intro.forward();
    } else {
      _intro.value = 1;
    }
  }

  @override
  void dispose() {
    _settle.dispose();
    _sheet.dispose();
    _intro.dispose();
    super.dispose();
  }

  void _open(UserRole role) {
    switch (role) {
      case UserRole.publicUser:
        // No credentials: the public side is open by design.
        AppScope.read(context).continueAsGuest();
        Navigator.of(context).pushNamed(AppRoutes.publicHome);
      case UserRole.vanOperator:
        Navigator.of(context).pushNamed(AppRoutes.operatorLogin);
      case UserRole.admin:
        Navigator.of(context).pushNamed(AppRoutes.adminLogin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final double safeTop = MediaQuery.paddingOf(context).top;
    final double headerHeight = (screen.height * 0.40).clamp(270.0, 380.0);

    // Put the rings exactly on the pin's head rather than guessing, so the
    // mark sits at the centre of its own ripple.
    const double bleed = 56;
    final double surfaceHeight = headerHeight + bleed;
    final double pinCentreY = safeTop + _lockupTopPad + _pinSize / 2;
    final Alignment auraCentre = Alignment(
      0,
      (2 * pinCentreY / surfaceHeight - 1).clamp(-1.0, 1.0),
    );

    return MapSurfaceScaffold(
      headerHeight: headerHeight,
      sheetReveal: _sheet,
      auraCentre: auraCentre,
      trailing: const LanguageToggle(),
      header: _Header(
        settle: _settle,
        safeTop: safeTop,
        screen: screen,
        pinSize: _pinSize,
        wordSize: _wordSize,
        topPad: _lockupTopPad,
      ),
      sheet: Builder(
        builder: (context) {
          final t = AppText.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.welcomeTitle,
                style: AppTypography.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(t.welcomeBlurb, style: AppTypography.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.lg),

              RoleCard(
                role: UserRole.publicUser,
                featured: true,
                title: t.publicUser,
                description: t.publicUserBlurb,
                badge: t.noSignInNeeded,
                onTap: () => _open(UserRole.publicUser),
              ),
              const SizedBox(height: AppSpacing.lg),

              SectionLabel(t.staffSignIn),
              const SizedBox(height: AppSpacing.sm),
              RoleCard(
                role: UserRole.vanOperator,
                title: t.vanOperator,
                description: t.vanOperatorBlurb,
                onTap: () => _open(UserRole.vanOperator),
              ),
              const SizedBox(height: AppSpacing.sm - 2),
              RoleCard(
                role: UserRole.admin,
                title: t.adminOrganisation,
                description: t.adminOrganisationBlurb,
                onTap: () => _open(UserRole.admin),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.settle,
    required this.safeTop,
    required this.screen,
    required this.pinSize,
    required this.wordSize,
    required this.topPad,
  });

  final Animation<double> settle;
  final double safeTop;
  final Size screen;
  final double pinSize;
  final double wordSize;
  final double topPad;

  @override
  Widget build(BuildContext context) {
    // Where the video parked the mark, and how big it left it.
    final pin = SplashGeometry.pinOnScreen(screen);
    final double startScale = (pin.width / pinSize).clamp(1.0, 2.4);

    // The lockup scales about its own top edge, so the pin's centre sits
    // `startScale * pinSize / 2` below wherever the box begins.
    final double boxTop = safeTop + topPad;
    final double startShift = math.max(
      0,
      pin.centerY - boxTop - startScale * pinSize / 2,
    );

    return Column(
      children: [
        SizedBox(height: topPad),
        AnimatedBuilder(
          animation: settle,
          builder: (context, child) {
            final double t = settle.value;
            return Transform.translate(
              offset: Offset(0, lerpDouble(startShift, 0, t)!),
              child: Transform.scale(
                scale: lerpDouble(startScale, 1, t)!,
                alignment: Alignment.topCenter,
                child: child,
              ),
            );
          },
          child: ArogyaLockup(pinSize: pinSize, fontSize: wordSize),
        ),
      ],
    );
  }
}
