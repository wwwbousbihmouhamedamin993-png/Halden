import 'package:go_router/go_router.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/adaptive/page_scaffolds.dart';
import 'package:halden/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show GlassScaffold, GlassTab, GlassTabBar;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom-tab shell. iOS: floating Liquid Glass tab bar over content.
/// Android: One UI-style Material 3 navigation bar.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const List<({IconData? icon, String label})> _tabs = [
    (label: 'Today', icon: LucideIcons.house),
    (label: 'Programme', icon: LucideIcons.calendarDays),
    (label: 'Library', icon: LucideIcons.libraryBig),
    (label: 'Progress', icon: LucideIcons.chartNoAxesColumn),
    (label: 'Profile', icon: null),
  ];

  void _onSelect(int index) => navigationShell.goBranch(
    index,
    // Re-tapping the active tab pops it to its root.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final index = navigationShell.currentIndex;

    if (context.useGlass) {
      const barHeight = 62.0;
      final bottom = barHeight + 20 + MediaQuery.paddingOf(context).bottom;
      return GlassScaffold(
        backgroundColor: c.background,
        body: ShellInsets(bottom: bottom, child: navigationShell),
        bottomBar: GlassTabBar.bottom(
          selectedIndex: index,
          onTabSelected: _onSelect,
          selectedIconColor: c.brand,
          selectedLabelColor: c.brand,
          unselectedIconColor: c.textSecondary,
          unselectedLabelColor: c.textSecondary,
          tabs: [
            for (final (i, t) in _tabs.indexed)
              GlassTab(
                label: t.label,
                icon: t.icon != null
                    ? Icon(t.icon, size: 22)
                    : ProfileAvatar(size: 24, ring: i == index ? c.brand : null),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: ShellInsets(bottom: 0, child: navigationShell),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: _onSelect,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          for (final (i, t) in _tabs.indexed)
            NavigationDestination(
              label: t.label,
              icon: t.icon != null ? Icon(t.icon) : ProfileAvatar(size: 26, ring: i == index ? c.brand : null),
            ),
        ],
      ),
    );
  }
}
