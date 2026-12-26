import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/account/account.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/habit_tab.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/offline_footer.dart';
import 'package:nudge/core/widgets/tab_destination.dart';
import 'package:nudge/features/account/account_screen.dart';
import 'package:nudge/features/account/change_email_screen.dart';
import 'package:nudge/features/account/forgot_password_screen.dart';
import 'package:nudge/features/account/log_in_screen.dart';
import 'package:nudge/features/account/sign_up_screen.dart';
import 'package:nudge/features/account/verify_email_screen.dart';
import 'package:nudge/features/categories/categories_screen.dart';
import 'package:nudge/features/create/action_form.dart';
import 'package:nudge/features/create/create_screen.dart';
import 'package:nudge/features/habit/habit_screen.dart';
import 'package:nudge/features/keep_items/keep_banner.dart';
import 'package:nudge/features/keep_items/keep_items_screen.dart';
import 'package:nudge/features/paywall/paywall_screen.dart';
import 'package:nudge/features/plans/plans_screen.dart';
import 'package:nudge/features/settings/settings_screen.dart';
import 'package:nudge/features/today/today_screen.dart';

const _tabs = [
  (
    route: AppRoute.today,
    label: 'Today',
    icon: Icons.fact_check_outlined,
    selectedIcon: Icons.fact_check,
    page: TodayScreen(banner: KeepBanner()),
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
      _route(AppRoute.logIn, (context, state) => const LogInScreen()),
      _route(
        AppRoute.signUp,
        (context, state) => SignUpScreen(priceLine: state.extra as String),
        redirect: _needsExtra<String>,
      ),
      _route(AppRoute.paywall, (context, state) => const PaywallScreen()),
      _route(AppRoute.keepItems, (context, state) => const KeepItemsScreen()),
      _route(
        AppRoute.verifyEmail,
        (context, state) => VerifyEmailScreen(email: state.extra as String),
        redirect: _needsExtra<String>,
      ),
      _route(
        AppRoute.forgotPassword,
        (context, state) => ForgotPasswordScreen(email: state.extra as String?),
      ),
      _route(AppRoute.account, (context, state) => const AccountScreen()),
      _route(
        AppRoute.changeEmail,
        (context, state) => ChangeEmailScreen(state.extra as Account),
        redirect: _needsExtra<Account>,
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
              // Also colors the offline line and the gesture area under the bar.
              decoration: BoxDecoration(
                color: context.colors.surface,
                border: Border(top: BorderSide(color: context.colors.subtle)),
              ),
              child: OfflineFooter(
                child: NavigationBar(
                  selectedIndex: shell.currentIndex,
                  animationDuration: Duration.zero,
                  onDestinationSelected: (index) {
                    haptic();
                    shell.goBranch(
                      index,
                      initialLocation: index == shell.currentIndex,
                    );
                  },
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
