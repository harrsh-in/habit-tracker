import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/categories.dart';
import 'package:nudge/core/category_colors.dart';
import 'package:nudge/core/category_icons.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/default_categories.dart';
import 'package:nudge/features/categories/save_category.dart';

import 'contrast.dart';
import 'habit_fixtures.dart';

void main() {
  test('every icon has its own name, and each default category has one', () {
    final names = [
      for (final group in categoryIconGroups.values) ...group.keys,
    ];
    expect(names.toSet().length, names.length);
    expect(names, containsAll(defaultCategories.map((entry) => entry.icon)));
  });

  test('a category color can be read as a tile and as a chip', () {
    // A custom color can be anything, so steps over the whole range are checked too.
    const steps = [0, 51, 102, 153, 204, 255];
    for (final color in [
      ...categoryPalette,
      for (final red in steps)
        for (final green in steps)
          for (final blue in steps) Color.fromARGB(255, red, green, blue),
    ]) {
      expect(
        contrast(onCategoryColor(color), color),
        greaterThanOrEqualTo(3),
        reason: colorHex(color),
      );
    }
    expect(onCategoryColor(Colors.black), Colors.white);
    expect(onCategoryColor(Colors.white), isNot(Colors.white));
    for (final colors in [AppColors.light, AppColors.dark]) {
      for (final color in categoryPalette) {
        final text = colors.readable(color);
        // The icons to choose from.
        expect(
          contrast(text, colors.subtle),
          greaterThanOrEqualTo(3),
          reason: colorHex(color),
        );
        final fill = Color.alphaBlend(
          colors.readableSoft(color),
          colors.surface,
        );
        expect(
          contrast(text, fill),
          greaterThanOrEqualTo(4.5),
          reason: colorHex(color),
        );
      }
    }
  });

  test('a deleted category gives its items to Other', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    addTearDown(container.dispose);
    container.listen(categoriesProvider, (_, _) {});
    final categories = await container.read(categoriesProvider.future);
    expect(categories.map((category) => category.name), [
      'Quit a bad habit',
      'Art',
      'Meditation',
      'Study',
      'Sports',
      'Entertainment',
      'Social',
      'Finance',
      'Health',
      'Work',
      'Nutrition',
      'Home',
      'Outdoor',
      'Other',
    ]);
    expect(container.read(categoryProvider('health'))?.name, 'Health');
    expect(container.read(categoryProvider('unknown'))?.name, 'Other');

    await database.into(database.actions).insert(habitItem());
    await deleteCategory(database, 'health');
    final item = await database.select(database.actions).getSingle();
    expect(item.categoryId, otherCategoryId);
    expect(item.updatedAt, greaterThan(0));
  });
}
