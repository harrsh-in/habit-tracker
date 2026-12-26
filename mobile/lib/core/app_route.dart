// Every address of the app. Screens open one by its name (`pushNamed`), so go_router builds and checks the address.
enum AppRoute {
  today('/today'),
  plans('/plans'),
  settings('/settings'),
  categories('/categories'),
  logIn('/log-in'),
  signUp('/sign-up'),
  verifyEmail('/verify-email'),
  forgotPassword('/forgot-password'),
  account('/account'),
  paywall('/paywall'),
  keepItems('/keep-items'),
  changeEmail('/change-email'),
  create('/new'),
  habit('/habit/:actionId'),
  edit('/edit');

  const AppRoute(this.path);

  final String path;
}
