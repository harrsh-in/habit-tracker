import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/features/create/action_form.dart';
import 'package:habit_tracker/features/create/create_screen.dart';
import 'package:habit_tracker/features/habit/habit_screen.dart';
import 'package:habit_tracker/features/settings/settings_screen.dart';
import 'package:habit_tracker/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';

const _tabs = [
  (
    path: '/today',
    label: 'Today',
    icon: Icons.today_outlined,
    selectedIcon: Icons.today,
    page: TodayScreen(),
  ),
  (
    path: '/tasks',
    label: 'Tasks',
    icon: Icons.fact_check_outlined,
    selectedIcon: Icons.fact_check,
    page: Center(child: Text('Tasks')),
  ),
  (
    path: '/calendar',
    label: 'Calendar',
    icon: Icons.calendar_month_outlined,
    selectedIcon: Icons.calendar_month,
    page: Center(child: Text('Calendar')),
  ),
  (
    path: '/settings',
    label: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    page: SettingsScreen(),
  ),
];

final routerProvider = Provider<GoRouter>(
  (providerRef) => GoRouter(
    initialLocation: _tabs.first.path,
    routes: [
      GoRoute(
        path: '/new',
        builder: (context, state) => CreateScreen(
          kind: state.uri.queryParameters['kind'] == ActionKind.recurring.name
              ? ActionKind.recurring
              : ActionKind.habit,
        ),
      ),
      GoRoute(
        path: '/habit/:actionId',
        builder: (context, state) => HabitScreen(
          // An unknown id shows an empty screen, so a missing one can too.
          actionId: state.pathParameters['actionId'] ?? '',
          tab: HabitTab.parse(state.uri.queryParameters['tab']),
          editor: (item) =>
              ActionForm(kind: item.kind, item: item, autofocus: false),
        ),
      ),
      GoRoute(
        path: '/edit',
        // The item comes only as `extra`, so a bare link has nothing to edit.
        redirect: (context, state) =>
            state.extra is ActionItem ? null : _tabs.first.path,
        builder: (context, state) {
          final item = state.extra as ActionItem;
          return CreateScreen(kind: item.kind, item: item);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => Scaffold(
          body: shell,
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: context.colors.hairline)),
            ),
            child: NavigationBar(
              selectedIndex: shell.currentIndex,
              animationDuration: Duration.zero,
              onDestinationSelected: (index) => shell.goBranch(
                index,
                initialLocation: index == shell.currentIndex,
              ),
              destinations: [
                for (final tab in _tabs)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: tab.label,
                  ),
              ],
            ),
          ),
        ),
        branches: [
          for (final tab in _tabs)
            StatefulShellBranch(
              routes: [
                GoRoute(path: tab.path, builder: (context, state) => tab.page),
              ],
            ),
        ],
      ),
    ],
  ),
);
