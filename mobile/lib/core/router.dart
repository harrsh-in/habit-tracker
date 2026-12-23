import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/notifications/app_notification.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/core/widgets/tab_destination.dart';
import 'package:habit_tracker/features/alarm/alarm_screen.dart';
import 'package:habit_tracker/features/create/action_form.dart';
import 'package:habit_tracker/features/create/create_screen.dart';
import 'package:habit_tracker/features/habit/habit_screen.dart';
import 'package:habit_tracker/features/lists/lists_screen.dart';
import 'package:habit_tracker/features/settings/settings_screen.dart';
import 'package:habit_tracker/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';

const _tabs = [
  (
    path: '/today',
    label: 'Today',
    icon: Icons.fact_check_outlined,
    selectedIcon: Icons.fact_check,
    page: TodayScreen(),
  ),
  (
    path: '/lists',
    label: 'Lists',
    icon: Icons.view_agenda_outlined,
    selectedIcon: Icons.view_agenda,
    page: ListsScreen(),
  ),
  (
    path: '/settings',
    label: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    page: SettingsScreen(),
  ),
];

// go_router only knows the MaterialApp of the Flutter SDK, not the one of material_ui, and shows its own pages with no transition. So each page is made here.
Page<void> _page(GoRouterState state, Widget child) =>
    MaterialPage(key: state.pageKey, child: child);

final routerProvider = Provider<GoRouter>(
  (providerRef) => GoRouter(
    initialLocation: _tabs.first.path,
    routes: [
      GoRoute(
        path: '/new',
        pageBuilder: (context, state) => _page(
          state,
          CreateScreen(
            kind:
                ActionKind.values
                    .asNameMap()[state.uri.queryParameters['kind']] ??
                ActionKind.habit,
          ),
        ),
      ),
      GoRoute(
        path: '/habit/:actionId',
        pageBuilder: (context, state) => _page(
          state,
          HabitScreen(
            // An unknown id shows an empty screen, so a missing one can too.
            actionId: state.pathParameters['actionId'] ?? '',
            tab: HabitTab.parse(state.uri.queryParameters['tab']),
            month: DateTime.tryParse(state.uri.queryParameters['month'] ?? ''),
            editor: (item) =>
                ActionForm(kind: item.kind, item: item, autofocus: false),
          ),
        ),
      ),
      GoRoute(
        path: '/edit',
        // The item comes only as `extra`, so a bare link has nothing to edit.
        redirect: (context, state) =>
            state.extra is ActionItem ? null : _tabs.first.path,
        pageBuilder: (context, state) {
          final item = state.extra as ActionItem;
          return _page(state, CreateScreen(kind: item.kind, item: item));
        },
      ),
      GoRoute(
        path: '/alarm',
        // Same here: only a notification brings its own data.
        redirect: (context, state) =>
            state.extra is AppNotification ? null : _tabs.first.path,
        pageBuilder: (context, state) => _page(
          state,
          AlarmScreen(notification: state.extra as AppNotification),
        ),
      ),
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, shell) => _page(
          state,
          // `pageBuilder` gets the context above the page, so the colors are read with one inside it.
          Builder(
            // No tab has a text field, so the tabs ignore the keyboard. Otherwise they leave a blank space while it closes after the edit screen.
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                viewInsets: EdgeInsets.zero,
                padding: MediaQuery.viewPaddingOf(context),
              ),
              child: Scaffold(
                body: FadeOnChange(value: shell.currentIndex, child: shell),
                bottomNavigationBar: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: context.colors.hairline),
                    ),
                  ),
                  child: NavigationBar(
                    selectedIndex: shell.currentIndex,
                    animationDuration: Duration.zero,
                    onDestinationSelected: (index) => shell.goBranch(
                      index,
                      initialLocation: index == shell.currentIndex,
                    ),
                    destinations: [
                      for (final (index, tab) in _tabs.indexed)
                        TabDestination(
                          icon: tab.icon,
                          selectedIcon: tab.selectedIcon,
                          label: tab.label,
                          selected: index == shell.currentIndex,
                        ),
                    ],
                  ),
                ),
              ),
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
