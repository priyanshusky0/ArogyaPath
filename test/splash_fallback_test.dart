import 'package:arogya_path/app/app_routes.dart';
import 'package:arogya_path/core/theme/app_theme.dart';
import 'package:arogya_path/core/widgets/brand_mark.dart';
import 'package:arogya_path/features/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';

/// The splash must survive a device that cannot decode the intro video.
///
/// In a test binding the video_player plugin is not registered, so
/// `initialize()` fails exactly the way it does on a handset with no usable
/// decoder. That makes this a real exercise of the fallback path rather than
/// a simulation of one.
void main() {
  Widget harness({required List<String> pushed}) {
    return MaterialApp(
      theme: AppTheme.light,
      home: const SplashScreen(),
      onGenerateRoute: (settings) {
        pushed.add(settings.name ?? '');
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SizedBox.shrink(),
        );
      },
    );
  }

  testWidgets('a device that cannot play the video still sees the brand', (
    tester,
  ) async {
    final pushed = <String>[];
    await tester.pumpWidget(harness(pushed: pushed));

    // The video never renders on this device.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(VideoPlayer), findsNothing);

    // The drawn intro takes its place instead of a blank screen.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ArogyaPinMark), findsOneWidget);
    expect(find.text('Path to Healthcare'), findsOneWidget);
  });

  testWidgets('the fallback hands off to welcome without the guard timer', (
    tester,
  ) async {
    final pushed = <String>[];
    await tester.pumpWidget(harness(pushed: pushed));

    // Partway through the drawn intro, still on the splash.
    await tester.pump(const Duration(seconds: 2));
    expect(pushed, isEmpty);

    // It moves on under its own steam, well before the 13s last-resort guard.
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    expect(pushed, contains(AppRoutes.welcome));
  });

  testWidgets('nobody is ever stranded on the splash', (tester) async {
    final pushed = <String>[];
    await tester.pumpWidget(harness(pushed: pushed));

    await tester.pump(const Duration(seconds: 14));
    await tester.pumpAndSettle();
    expect(pushed, isNotEmpty);
  });
}
