import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../core/widgets/staff_back_guard.dart';
import 'operator_home_screen.dart';
import 'operator_profile_screen.dart';
import 'operator_queue_screen.dart';
import 'operator_route_screen.dart';
import 'widgets/staff_nav_bar.dart';

/// The van operator app.
///
/// Four tabs for the things that are returned to constantly through a shift:
/// the board of what can be done, where the van is, who is waiting, and the
/// operator's own account. Everything else in the workflow opens from the
/// board, because it is done once or twice a day rather than every few
/// minutes, and a bottom bar with six entries is a bottom bar nobody reads.
class OperatorShell extends StatefulWidget {
  const OperatorShell({super.key});

  @override
  State<OperatorShell> createState() => _OperatorShellState();
}

class _OperatorShellState extends State<OperatorShell> {
  int _index = 0;

  static const List<(IconData, IconData, String)> _tabs = [
    (Icons.play_circle_outline_rounded, Icons.play_circle_rounded, 'Duty'),
    (Icons.route_outlined, Icons.route_rounded, 'Route'),
    (Icons.groups_outlined, Icons.groups_rounded, 'Queue'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Me'),
  ];

  List<(IconData, IconData, String)> _labelled(BuildContext context) {
    final t = AppText.of(context);
    final labels = [t.navDuty, t.navRoute, t.navQueue, t.navMe];
    return [
      for (var i = 0; i < _tabs.length; i++)
        (_tabs[i].$1, _tabs[i].$2, labels[i]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return StaffBackGuard(
      index: _index,
      onReturnToFirstTab: () => setState(() => _index = 0),
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: IndexedStack(
          index: _index,
          children: [
            OperatorHomeScreen(onOpenTab: (i) => setState(() => _index = i)),
            const OperatorRouteScreen(),
            const OperatorQueueScreen(),
            const OperatorProfileScreen(),
          ],
        ),
        bottomNavigationBar: StaffNavBar(
          index: _index,
          items: _labelled(context),
          onChanged: (i) => setState(() => _index = i),
        ),
      ),
    );
  }
}
