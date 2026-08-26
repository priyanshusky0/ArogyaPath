import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'package:flutter/services.dart';

import '../../app/app_routes.dart';
import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'awareness_hub_screen.dart';
import 'nearby_vans_screen.dart';
import 'profile_screen.dart';
import 'public_home_screen.dart';

/// The public app's four destinations, with the blood bank docked in the
/// middle.
///
/// Tabs rather than pushed screens: finding a van, reading health information
/// and checking your own details are separate errands. The blood bank sits in
/// the notch because it is the one thing people arrive at the app already
/// looking for — either with blood to give or with somebody who needs it —
/// and it must be reachable from every screen without first working out
/// which tab it lives under.
///
/// The helplines it replaced have not gone anywhere: they are still a row in
/// the profile tab, which is where a number you look up belongs. The notch
/// is for the errand, not the directory.
class PublicShell extends StatefulWidget {
  const PublicShell({super.key});

  @override
  State<PublicShell> createState() => _PublicShellState();
}

class _PublicShellState extends State<PublicShell> {
  int _index = 0;

  void _openTab(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      // The bar and the docked button stay where they are when a keyboard
      // opens. Letting them ride up slides a red button under the user's
      // thumb while they are typing, which is exactly wrong.
      resizeToAvoidBottomInset: false,
      body: IndexedStack(
        index: _index,
        children: [
          PublicHomeScreen(onOpenTab: _openTab),
          const NearbyVansScreen(showBack: false),
          const AwarenessHubScreen(showBack: false),
          const ProfileScreen(),
        ],
      ),
      floatingActionButton: const _BloodBankButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _NavBar(index: _index, onChanged: _openTab),
    );
  }
}

/// The blood bank, run with AIIMS.
///
/// The deeper [AppColors.blood] rather than the alert red used for
/// emergencies: this button is reached for calmly, often days ahead of when
/// the blood is needed, and it should not look like something has gone wrong.
///
/// The mark carries the meaning on its own — a drop, a cross and an open
/// hand — so it is given the whole button rather than sharing it with a
/// word. At the size a caption leaves it the cross closes up and the hand
/// turns into a smudge, which is a worse label than no label. The name is
/// still announced: [FloatingActionButton.tooltip] is what a screen reader
/// reads out, and it is the only thing that has to be translated here.
class _BloodBankButton extends StatelessWidget {
  const _BloodBankButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 60,
      child: FloatingActionButton(
        onPressed: () {
          HapticFeedback.mediumImpact();
          Navigator.of(context).pushNamed(AppRoutes.bloodBank);
        },
        backgroundColor: AppColors.blood,
        foregroundColor: Colors.white,
        elevation: 3,
        highlightElevation: 2,
        shape: const CircleBorder(),
        tooltip: AppText.of(context).bloodFabTooltip,
        child: Image.asset(
          AppAssets.bloodBankMark,
          width: 36,
          height: 36,
          // Fine white linework on a saturated ground; letting it filter
          // down keeps the cross and the palm lines from crawling.
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const List<(IconData, IconData, String)> _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.place_outlined, Icons.place_rounded, 'Vans'),
    (Icons.favorite_outline_rounded, Icons.favorite_rounded, 'Awareness'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Me'),
  ];

  /// The same tabs with their labels translated. Built per frame because the
  /// language can change while the shell is on screen.
  List<(IconData, IconData, String)> _labelled(BuildContext context) {
    final t = AppText.of(context);
    final labels = [t.navHome, t.navVans, t.navAwareness, t.navMe];
    return [
      for (var i = 0; i < _items.length; i++)
        (_items[i].$1, _items[i].$2, labels[i]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = _labelled(context);
    return BottomAppBar(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: AppColors.shadow,
      elevation: 10,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      height: 64,
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          _NavItem(
            icon: _items[0].$1,
            activeIcon: _items[0].$2,
            label: items[0].$3,
            selected: index == 0,
            onTap: () => onChanged(0),
          ),
          _NavItem(
            icon: _items[1].$1,
            activeIcon: _items[1].$2,
            label: items[1].$3,
            selected: index == 1,
            onTap: () => onChanged(1),
          ),
          // Clears the notch the blood bank button sits in.
          const SizedBox(width: 72),
          _NavItem(
            icon: _items[2].$1,
            activeIcon: _items[2].$2,
            label: items[2].$3,
            selected: index == 2,
            onTap: () => onChanged(2),
          ),
          _NavItem(
            icon: _items[3].$1,
            activeIcon: _items[3].$2,
            label: items[3].$3,
            selected: index == 3,
            onTap: () => onChanged(3),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color colour = selected ? AppColors.tealDeep : AppColors.textTertiary;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? activeIcon : icon, size: 22, color: colour),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.textTheme.labelMedium!.copyWith(
                  fontSize: 10.5,
                  color: colour,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
