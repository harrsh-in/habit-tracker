import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/action_kind.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/pro/apply_item_locks.dart';
import 'package:nudge/core/pro/pro_provider.dart';

// Opens the form for a new item of [kind], or the paywall when a Free user has no room for one.
Future<void> openCreate(BuildContext context, ActionKind kind) async {
  final container = ProviderScope.containerOf(context, listen: false);
  await container.read(entitlementProvider.future);
  final isFull =
      !container.read(isProProvider) &&
      await isAtFreeLimit(container.read(databaseProvider));
  if (!context.mounted) return;
  await (isFull
      ? context.pushNamed(AppRoute.paywall.name)
      : context.pushNamed(
          AppRoute.create.name,
          queryParameters: {'kind': kind.name},
        ));
}
