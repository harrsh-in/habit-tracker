import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/app_route.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/habit_tab.dart';
import 'package:habit_tracker/core/notifications/app_notification.dart';
import 'package:habit_tracker/core/usage_data/collection.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/core/widgets/tab_destination.dart';
import 'package:habit_tracker/features/alarm/alarm_screen.dart';
import 'package:habit_tracker/features/categories/categories_screen.dart';
import 'package:habit_tracker/features/create/action_form.dart';
import 'package:habit_tracker/features/create/create_screen.dart';
import 'package:habit_tracker/features/habit/habit_screen.dart';
import 'package:habit_tracker/features/plans/plans_screen.dart';
import 'package:habit_tracker/features/settings/settings_screen.dart';
import 'package:habit_tracker/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';

const _tabs = [
  (
    route: AppRoute.today,
    label: 'Today',
    icon: Icons.fact_check_outlined,
    selectedIcon: Icons.fact_check,
    page: TodayScreen(),
  ),
  (
    route: AppRoute.plans,
    label: 'Plans',
    icon: Icons.view_agenda_outlined,
    selectedIcon: Icons.view_agenda,
    page: PlansScreen(),
  ),
  (
    route: AppRoute.settings,
    label: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    page: SettingsScreen(),
  ),
];

GoRoute _route(
  AppRoute route,
  GoRouterWidgetBuilder builder, {
  GoRouterRedirect? redirect,
}) => GoRoute(
  path: route.path,
  name: route.name,
  redirect: redirect,
  builder: builder,
);

// For a screen that gets its data only as `extra`: opened without it, there is nothing to show, so it goes to Today.
String? _needsExtra<T>(BuildContext context, GoRouterState state) =>
    state.extra is T ? null : AppRoute.today.path;

final routerProvider = Provider<GoRouter>((providerRef) {
  final router = GoRouter(
    initialLocation: AppRoute.today.path,
    // Another app can start this one with an address of its choice. The app always opens on Today, and an address it does not know goes there too.
    overridePlatformDefaultLocation: true,
    onException: (_, _, router) => router.go(AppRoute.today.path),
    routes: [
      _route(
        AppRoute.create,
        (context, state) => CreateScreen(
          kind:
              ActionKind.values
                  .asNameMap()[state.uri.queryParameters['kind']] ??
              ActionKind.habit,
        ),
      ),
      _route(
        AppRoute.habit,
        (context, state) => HabitScreen(
          // An unknown id shows an empty screen, so a missing one can too.
          actionId: state.pathParameters['actionId'] ?? '',
          tab: HabitTab.parse(state.uri.queryParameters['tab']),
          month: DateTime.tryParse(state.uri.queryParameters['month'] ?? ''),
          editor: (item) =>
              ActionForm(kind: item.kind, item: item, autofocus: false),
        ),
      ),
      _route(AppRoute.edit, (context, state) {
        final item = state.extra as ActionItem;
        return CreateScreen(kind: item.kind, item: item);
      }, redirect: _needsExtra<ActionItem>),
      _route(AppRoute.categories, (context, state) => const CategoriesScreen()),
      _route(
        AppRoute.alarm,
        (context, state) =>
            AlarmScreen(notification: state.extra as AppNotification),
        redirect: _needsExtra<AppNotification>,
      ),
      StatefulShellRoute.indexedStack(
        // No tab has a text field, so the tabs ignore the keyboard. Otherwise they leave a blank space while it closes after the edit screen.
        builder: (context, state, shell) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            viewInsets: EdgeInsets.zero,
            padding: MediaQuery.viewPaddingOf(context),
          ),
          child: Scaffold(
            body: FadeOnChange(value: shell.currentIndex, child: shell),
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
        branches: [
          for (final tab in _tabs)
            StatefulShellBranch(
              routes: [_route(tab.route, (context, state) => tab.page)],
            ),
        ],
      ),
    ],
  );
  router.routerDelegate.addListener(() => showScreen(router.state.name));
  providerRef.onDispose(router.dispose);
  return router;
});
