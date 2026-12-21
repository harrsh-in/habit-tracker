import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    routes: [GoRoute(path: '/', builder: (context, state) => const Scaffold())],
  ),
);
