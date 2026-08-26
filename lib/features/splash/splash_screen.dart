import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../app/app_routes.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/splash_geometry.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/brand_mark.dart';

/// Plays the ArogyaPath intro, then hands over to the welcome screen.
///
/// The video is the splash, but it is never a single point of failure.
/// Hardware video decoding is the least dependable thing an app can do at
/// launch: on some handsets `initialize()` never returns and never throws, so
/// a plain try/catch would leave someone staring at an empty screen. Every
/// step here is therefore on a clock, and anything that does not put a moving
/// frame on screen quickly drops to a drawn intro that ends on the same image
/// the video would have.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

enum _Stage { starting, video, drawn }

/// The video's own background, sampled from its first frame.
///
/// Holding this exact wash before the first frame arrives, and behind the
/// drawn intro, means no step in colour however the splash plays out.
class _BoneBackdrop extends StatelessWidget {
  const _BoneBackdrop({this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.boneTop, AppColors.boneBottom],
        ),
      ),
      child: child,
    );
  }
}

class _SplashScreenState extends State<SplashScreen>
    with WidgetsBindingObserver {
  /// How long to let the decoder get ready.
  ///
  /// Deliberately generous. A cold first launch on a mid-range phone has to
  /// unpack the asset and start a hardware decoder, which can take seconds;
  /// an emulator does it in well under one. A tight deadline here does not
  /// catch broken devices, it manufactures failures on slow ones.
  static const Duration _initBudget = Duration(seconds: 8);

  /// How long playback may sit at one position before we call it stalled.
  /// Only counted while the player is neither buffering nor progressing.
  static const Duration _stallBudget = Duration(seconds: 5);

  /// How long the drawn intro holds before moving on.
  static const Duration _drawnDuration = Duration(milliseconds: 2600);

  VideoPlayerController? _controller;
  Timer? _skipTimer;
  Timer? _guardTimer;
  Timer? _stallTimer;

  _Stage _stage = _Stage.starting;
  bool _showSkip = false;
  bool _leaving = false;

  /// Progress tracking for the stall watchdog.
  Duration _lastPosition = Duration.zero;
  Duration _stalledFor = Duration.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Wait for the first frame before going near the video.
    //
    // Opening a player reaches AVFoundation on the iOS main thread — the same
    // thread iOS holds its launch fence on — and setting the audio session
    // category is not quick. Starting before the first frame is painted puts
    // that work in front of the fence and holds the launch image up. The
    // screen has something to show in the meantime: `_Stage.starting` paints
    // the video's own opening wash, so the wait is invisible.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _start();
    });
  }

  /// Coming back from the home screen or a call leaves the player paused, and
  /// a paused player never reaches its end, so the hand-off would never fire.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _leaving) return;
    final controller = _controller;
    if (_stage == _Stage.video &&
        controller != null &&
        controller.value.isInitialized &&
        !controller.value.isPlaying) {
      controller.play();
    }
  }

  Future<void> _start() async {
    _skipTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _showSkip = true);
    });

    // Last resort. Nothing should reach this, but if it does the app still
    // opens instead of hanging on a logo.
    _guardTimer = Timer(const Duration(seconds: 13), _advance);

    final controller = VideoPlayerController.asset(
      AppAssets.splashVideo,
      // The clip carries a silent track purely because some Android decoders
      // are unreliable with video-only MP4s. Mixing rather than taking focus
      // means opening the app never stops someone's music.
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _controller = controller;

    try {
      // A timeout, not just a try/catch: a hung initialize never throws.
      await controller.initialize().timeout(_initBudget);
      if (!mounted || _leaving) return;

      await controller.setVolume(0);
      await controller.setLooping(false);
      controller.addListener(_onTick);
      await controller.play();
      if (!mounted || _leaving) return;

      setState(() => _stage = _Stage.video);

      // Once it is actually running the hand-off is its own business.
      // Replace the startup guard with one sized to the clip — read from the
      // controller rather than hard-coded, so re-cutting the video needs no
      // change here.
      _guardTimer?.cancel();
      _guardTimer = Timer(
        controller.value.duration + const Duration(seconds: 4),
        _advance,
      );

      // Watch for real progress rather than judging by a stopwatch. A player
      // that is buffering is working, just slowly, and must not be killed.
      _lastPosition = controller.value.position;
      _stallTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
        final value = _controller?.value;
        if (value == null || _leaving) return;

        if (value.position > _lastPosition) {
          _lastPosition = value.position;
          _stalledFor = Duration.zero;
          return;
        }
        if (value.isBuffering) return;

        _stalledFor += const Duration(milliseconds: 500);
        if (_stalledFor >= _stallBudget) _useDrawnIntro();
      });
    } on TimeoutException {
      _useDrawnIntro();
    } catch (_) {
      _useDrawnIntro();
    }
  }

  /// Abandons the video and shows the drawn intro instead.
  void _useDrawnIntro() {
    if (!mounted || _leaving || _stage == _Stage.drawn) return;

    _stallTimer?.cancel();
    final controller = _controller;
    _controller = null;
    controller?.removeListener(_onTick);
    // Disposing a controller that may still be initialising can itself throw,
    // and the splash is not the place to surface that.
    unawaited(() async {
      try {
        await controller?.dispose();
      } catch (_) {}
    }());

    setState(() => _stage = _Stage.drawn);
    // The drawn intro has a known length, so it supersedes the last-resort
    // guard rather than running alongside it.
    _guardTimer?.cancel();
    _guardTimer = Timer(_drawnDuration, _advance);
  }

  void _onTick() {
    final value = _controller?.value;
    if (value == null || !value.isInitialized || _leaving) return;

    // A decoder that dies mid-playback should not freeze the screen either.
    if (value.hasError) {
      _useDrawnIntro();
      return;
    }
    if (value.position >= value.duration) _advance();
  }

  void _advance() {
    if (_leaving || !mounted) return;
    _leaving = true;
    _stallTimer?.cancel();
    _guardTimer?.cancel();
    _controller?.removeListener(_onTick);
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.welcome,
      arguments: true, // run the intro that carries the mark up into place
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _skipTimer?.cancel();
    _guardTimer?.cancel();
    _stallTimer?.cancel();
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.boneBottom,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.boneBottom,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (_stage == _Stage.video && controller != null)
              FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: controller.value.size.width,
                  height: controller.value.size.height,
                  child: VideoPlayer(controller),
                ),
              )
            else if (_stage == _Stage.drawn)
              const _DrawnIntro()
            else
              // Holding the video's own opening wash means its first frame
              // arrives without a step in colour.
              const _BoneBackdrop(),
            Positioned(
              top: 0,
              right: 0,
              child: SafeArea(
                child: AnimatedOpacity(
                  opacity: _showSkip && !_leaving ? 1 : 0,
                  duration: AppMotion.slow,
                  child: IgnorePointer(
                    ignoring: !_showSkip,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: _SkipButton(onPressed: _advance),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The intro drawn in Flutter, for devices the video cannot serve.
///
/// It is laid out from [SplashGeometry], so it settles on the same mark, at
/// the same size and in the same place, that the video's last frame leaves
/// behind. The welcome screen picks the mark up identically either way, and
/// nobody can tell which path their phone took.
class _DrawnIntro extends StatefulWidget {
  const _DrawnIntro();

  @override
  State<_DrawnIntro> createState() => _DrawnIntroState();
}

class _DrawnIntroState extends State<_DrawnIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  late final CurvedAnimation _drop = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.58, curve: Curves.easeOutBack),
  );

  late final CurvedAnimation _text = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.44, 1, curve: Curves.easeOut),
  );

  @override
  void dispose() {
    _drop.dispose();
    _text.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pin = SplashGeometry.pinOnScreen(MediaQuery.sizeOf(context));
    final double pinSize = pin.width;

    // The video's own ratio between the mark and the wordmark beneath it.
    final double fontSize = pinSize / 2.17;

    return _BoneBackdrop(
      child: Stack(
        children: [
          Positioned(
            top: pin.centerY - pinSize / 2,
            left: 0,
            right: 0,
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _drop,
                  builder: (context, child) => Opacity(
                    opacity: _drop.value.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, (1 - _drop.value) * pinSize * -0.55),
                      child: child,
                    ),
                  ),
                  child: ArogyaPinMark(size: pinSize),
                ),
                SizedBox(height: pinSize * 0.16),
                FadeTransition(
                  opacity: _text,
                  child: Column(
                    children: [
                      ArogyaWordmark(fontSize: fontSize),
                      SizedBox(height: fontSize * 0.42),
                      Text(
                        'Path to Healthcare',
                        style: TextStyle(
                          fontFamily: AppTypography.display,
                          fontSize: fontSize * 0.44,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
                          color: AppColors.navySoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface.withValues(alpha: 0.68),
      borderRadius: AppRadius.chip,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onPressed();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + 2,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Skip',
                style: AppTypography.textTheme.labelMedium!.copyWith(
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 3),
              const Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: AppColors.ink,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
