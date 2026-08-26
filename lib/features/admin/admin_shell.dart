import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../core/widgets/staff_back_guard.dart';
import '../operator/widgets/staff_nav_bar.dart';
import 'admin_organisations_screen.dart';
import 'admin_overview_screen.dart';
import 'admin_profile_screen.dart';
import 'admin_vans_screen.dart';

/// The organisation console.
///
/// Four tabs covering what the proposal asks of an admin: watch the network,
/// manage vans, manage the organisations behind them, and reach the rest of
/// the settings.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  static const List<(IconData, IconData, String)> _tabs = [
    (Icons.dashboard_outlined, Icons.dashboard_rounded, 'Overview'),
    (Icons.local_shipping_outlined, Icons.local_shipping_rounded, 'Vans'),
    (Icons.apartment_outlined, Icons.apartment_rounded, 'Partners'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Me'),
  ];

  List<(IconData, IconData, String)> _labelled(BuildContext context) {
    final t = AppText.of(context);
    final labels = [t.navOverview, t.navVans, t.navPartners, t.navMe];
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
            AdminOverviewScreen(onOpenTab: (i) => setState(() => _index = i)),
            const AdminVansScreen(),
            const AdminOrganisationsScreen(),
            const AdminProfileScreen(),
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
