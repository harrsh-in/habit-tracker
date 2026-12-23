// Every address of the app. Screens open one by its name (`pushNamed`), so go_router builds and checks the address.
enum AppRoute {
  today('/today'),
  plans('/plans'),
  settings('/settings'),
  categories('/categories'),
  create('/new'),
  habit('/habit/:actionId'),
  edit('/edit'),
  alarm('/alarm');

  const AppRoute(this.path);

  final String path;
}
