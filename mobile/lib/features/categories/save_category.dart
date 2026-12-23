import 'package:drift/drift.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/default_categories.dart';
import 'package:habit_tracker/core/usage_data/collection.dart';
import 'package:material_ui/material_ui.dart' show Color;
import 'package:uuid/uuid.dart';

// Adds a new category, or updates the one with [categoryId].
Future<void> saveCategory(
  AppDatabase database, {
  required String name,
  required String icon,
  required Color color,
  String? categoryId,
}) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  final changes = CategoriesCompanion(
    name: Value(name),
    icon: Value(icon),
    color: Value(color.toARGB32()),
    updatedAt: Value(now),
  );
  await (categoryId == null
      ? database
            .into(database.categories)
            .insert(
              changes.copyWith(
                categoryId: Value(const Uuid().v4()),
                createdAt: Value(now),
              ),
            )
      : _update(database, categoryId, changes));
  logEvent(categoryId == null ? 'category_created' : 'category_edited');
}

// Moves every item of the category to "Other" (user choice), then deletes it. Deleted items move too, as an undo can bring them back.
Future<void> deleteCategory(AppDatabase database, String categoryId) async {
  final now = Value(DateTime.now().millisecondsSinceEpoch);
  await database.transaction(() async {
    await (database.update(
      database.actions,
    )..where((action) => action.categoryId.equals(categoryId))).write(
      ActionsCompanion(
        categoryId: const Value(otherCategoryId),
        updatedAt: now,
      ),
    );
    await _update(
      database,
      categoryId,
      CategoriesCompanion(updatedAt: now, deletedAt: now),
    );
  });
  logEvent('category_deleted');
}

Future<void> _update(
  AppDatabase database,
  String categoryId,
  CategoriesCompanion changes,
) => (database.update(
  database.categories,
)..where((category) => category.categoryId.equals(categoryId))).write(changes);
