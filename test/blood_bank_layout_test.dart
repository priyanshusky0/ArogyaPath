import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arogya_path/app/app_scope.dart';
import 'package:arogya_path/app/app_services.dart';
import 'package:arogya_path/app/session_controller.dart';
import 'package:arogya_path/core/theme/app_theme.dart';
import 'package:arogya_path/core/widgets/app_page_scaffold.dart';
import 'package:arogya_path/data/models/blood_bank.dart';
import 'package:arogya_path/data/repositories/blood_repository.dart';
import 'package:arogya_path/data/repositories/content_repository.dart';
import 'package:arogya_path/data/repositories/van_repository.dart';
import 'package:arogya_path/data/stores/blood_store.dart';
import 'package:arogya_path/data/stores/duty_store.dart';
import 'package:arogya_path/data/stores/equipment_store.dart';
import 'package:arogya_path/data/stores/feedback_store.dart';
import 'package:arogya_path/data/stores/locale_store.dart';
import 'package:arogya_path/data/stores/location_store.dart';
import 'package:arogya_path/data/stores/notification_store.dart';
import 'package:arogya_path/data/stores/queue_store.dart';
import 'package:arogya_path/data/stores/user_profile_store.dart';
import 'package:arogya_path/features/public/blood_bank_screen.dart';
import 'package:arogya_path/features/public/widgets/blood_request_sheet.dart';
import 'package:arogya_path/l10n/app_localizations.dart';

/// The blood bank, at the sizes and in the languages it actually runs in.
///
/// The screen packs a lot into a phone width: a two-up toggle whose labels
/// are full sentences, a camp card carrying two status pills side by side,
/// and a footer with a call button beside a request button. Every one of
/// those is a Row that fits in English at 1.0x and stops fitting somewhere
/// else — Hindi is longer, and the app allows text up to 1.3x.
///
/// The first version of the camp card did overflow, by 27 pixels, and nothing
/// said so except a stripe on a screenshot nobody had taken yet. A widget
/// test fails on a RenderFlex overflow, so pumping the screen at the extremes
/// is the whole guard.
void main() {
  /// The extremes worth defending. The app clamps scaling at 1.3, and iOS
  /// offers settings below 1.0, so both ends are reachable in the wild.
  const List<double> textScales = [0.85, 1.0, 1.3];

  /// A short phone and a tall one. The short one is where the docked action
  /// bar and the header meet in the middle first.
  const Map<String, Size> screens = {
    'small phone': Size(375, 667),
    'large phone': Size(430, 932),
  };

  setUp(() {
    // The store keeps the chosen group on the phone. Without a mock the
    // platform channel throws and leaves a timer pending past the test.
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Widget harness(BloodStore blood, Locale locale, double textScale) {
    return AppServices(
      vans: const VanRepository(),
      content: const ContentRepository(),
      bloodBank: const BloodRepository(),
      blood: blood,
      feedback: FeedbackStore(),
      notifications: NotificationStore(),
      profile: UserProfileStore(),
      staffProfile: UserProfileStore(keyPrefix: 'staff'),
      duty: DutyStore(),
      equipment: EquipmentStore(),
      queue: QueueStore(),
      location: LocationStore(),
      locale: LocaleStore(),
      child: AppScope(
        controller: SessionController(),
        child: MaterialApp(
          theme: AppTheme.light,
          locale: locale,
          supportedLocales: LocaleStore.supported,
          localizationsDelegates: const [
            AppText.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const BloodBankScreen(),
        ),
      ),
    );
  }

  /// Lets the repository's deliberate latency elapse.
  ///
  /// `pumpAndSettle` alone is not enough: it only advances the clock while
  /// frames are scheduled, and a pending `Future.delayed` schedules none, so
  /// the screen would be measured still showing its skeleton.
  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  /// Scrolls the whole page past the viewport, so cards further down the
  /// list are laid out and measured rather than merely built.
  Future<void> readThrough(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await settle(tester);
    }
  }

  for (final locale in const [Locale('en'), Locale('hi')]) {
    for (final screen in screens.entries) {
      for (final scale in textScales) {
        final String where =
            '${locale.languageCode} — ${screen.key} @ ${scale}x';

        testWidgets('the donation side fits — $where', (tester) async {
          tester.view.physicalSize = screen.value * tester.view.devicePixelRatio;
          addTearDown(tester.view.reset);

          final blood = BloodStore();
          await tester.pumpWidget(harness(blood, locale, scale));
          await settle(tester);

          // O-negative, the one group that adds a note under the grid.
          await blood.setGroup(BloodGroup.oNeg);
          await settle(tester);
          await readThrough(tester);
        });

        testWidgets('the receiving side fits — $where', (tester) async {
          tester.view.physicalSize = screen.value * tester.view.devicePixelRatio;
          addTearDown(tester.view.reset);

          final blood = BloodStore();
          blood.setIntent(BloodIntent.receive);
          await tester.pumpWidget(harness(blood, locale, scale));
          await settle(tester);

          // B-negative is scarce, so every centre card shows a different
          // stock level and the compatibility card has something to list.
          await blood.setGroup(BloodGroup.bNeg);
          await settle(tester);
          await readThrough(tester);
        });
      }
    }
  }

  testWidgets('nothing is preselected on a phone that has not said', (
    tester,
  ) async {
    final blood = BloodStore();
    blood.setIntent(BloodIntent.receive);
    await blood.load();
    await tester.pumpWidget(harness(blood, const Locale('en'), 1.0));
    await settle(tester);

    // A guessed blood group is worse than no blood group: the screen would
    // be showing somebody availability for a group that is not theirs.
    expect(blood.group, isNull);
    final t = AppText.of(tester.element(find.byType(BloodBankScreen)));
    expect(find.text(t.bloodPickGroupFirst), findsOneWidget);
  });

  testWidgets('giving blood asks the donor for nothing', (tester) async {
    final blood = BloodStore();
    await tester.pumpWidget(harness(blood, const Locale('en'), 1.0));
    await settle(tester);
    await readThrough(tester);

    // The donating side is something to read, not something to fill in.
    // There is no counter holding a slot, so there is no reason to know who
    // is coming — and a form in front of an act of generosity loses donors.
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(BloodRequestSheet), findsNothing);

    // And nothing to submit, so the page keeps the bottom of the screen.
    final scaffold = tester.widget<AppPageScaffold>(
      find.byType(AppPageScaffold),
    );
    expect(scaffold.bottomBar, isNull);
  });
}
