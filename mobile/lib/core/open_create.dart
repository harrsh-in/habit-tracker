import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/action_values.dart';
import 'package:habit_tracker/core/app_route.dart';
import 'package:material_ui/material_ui.dart';

// Opens the form for a new item of [kind].
Future<void> openCreate(BuildContext context, ActionKind kind) => context
    .pushNamed(AppRoute.create.name, queryParameters: {'kind': kind.name});
