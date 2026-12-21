import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/features/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

const _tabs = [
  (
    path: '/today',
    label: 'Today',
    icon: Icons.today,
    page: Center(child: Text('Today')),
  ),
  (
    path: '/tasks',
    label: 'Tasks',
    icon: Icons.checklist,
    page: Center(child: Text('Tasks')),
  ),
  (
    path: '/calendar',
    label: 'Calendar',
    icon: Icons.calendar_month,
    page: Center(child: Text('Calendar')),
  ),
  (
    path: '/settings',
    label: 'Settings',
    icon: Icons.settings,
    page: SettingsScreen(),
  ),
];

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: _tabs.first.path,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) {
          final primary = Theme.of(context).colorScheme.primary;
          return Scaffold(
            body: shell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: shell.currentIndex,
              indicatorColor: Colors.transparent,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              animationDuration: Duration.zero,
              labelTextStyle: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? TextStyle(color: primary, fontSize: 12)
                    : null,
              ),
              onDestinationSelected: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
              destinations: [
                for (final t in _tabs)
                  NavigationDestination(
                    icon: Icon(t.icon),
                    selectedIcon: Icon(t.icon, color: primary),
                    label: t.label,
                  ),
              ],
            ),
          );
        },
        branches: [
          for (final t in _tabs)
            StatefulShellBranch(
              routes: [
                GoRoute(path: t.path, builder: (context, state) => t.page),
              ],
            ),
        ],
      ),
    ],
  ),
);
