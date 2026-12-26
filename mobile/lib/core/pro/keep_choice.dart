import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/pro/apply_item_locks.dart';
import 'package:nudge/core/pro/pro_provider.dart';

const keepItemsLabel = 'Keep $freeItemLimit items';

// The last day of a Pro that runs and does not renew, else null. Only then can the items to keep be chosen (user choice).
final keepUntilProvider = Provider<DateTime?>((providerRef) {
  final saved = providerRef.watch(entitlementProvider).value;
  return providerRef.watch(isProProvider) && saved?.isRenewing == false
      ? saved?.lastDay
      : null;
});

// The items to choose from, and the ones that stay open with no new choice.
typedef KeepChoice = ({List<ActionItem> items, Set<String> kept});

// Null while there is nothing to choose: Pro renews or never ends, or all items fit.
final keepChoiceProvider = StreamProvider.autoDispose<KeepChoice?>((
  providerRef,
) async* {
  if (providerRef.watch(keepUntilProvider) == null) {
    yield null;
    return;
  }
  final database = providerRef.watch(databaseProvider);
  Future<KeepChoice?> read() async {
    final items = await itemsTakingAPlace(database);
    if (items.length <= freeItemLimit) return null;
    final locked = await itemsOverFreeLimit(database);
    return (
      items: items,
      kept: {
        for (final item in items)
          if (!locked.contains(item.actionId)) item.actionId,
      },
    );
  }

  yield await read();
  yield* database.dataChanges.asyncMap((_) => read());
});
