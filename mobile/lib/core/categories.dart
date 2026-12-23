import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/default_categories.dart';

// Every category that is not deleted, oldest first.
final categoriesProvider = StreamProvider<List<ItemCategory>>((providerRef) {
  final database = providerRef.watch(databaseProvider);
  return (database.select(database.categories)
        ..where((category) => category.deletedAt.isNull())
        ..orderBy([(category) => OrderingTerm.asc(category.createdAt)]))
      .watch();
});

// One category by id. An unknown id gives "Other", and null means they are not loaded yet.
final categoryProvider = Provider.family<ItemCategory?, String>((
  providerRef,
  categoryId,
) {
  final byId = {
    for (final category
        in providerRef.watch(categoriesProvider).value ??
            const <ItemCategory>[])
      category.categoryId: category,
  };
  return byId[categoryId] ?? byId[otherCategoryId];
});
