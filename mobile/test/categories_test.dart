import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/categories.dart';
import 'package:habit_tracker/core/category_colors.dart';
import 'package:habit_tracker/core/category_icons.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/default_categories.dart';
import 'package:habit_tracker/features/categories/save_category.dart';
import 'package:material_ui/material_ui.dart';

import 'habit_fixtures.dart';

// WCAG contrast ratio.
double _contrast(Color first, Color second) {
  final lights = [first.computeLuminance(), second.computeLuminance()];
  return (lights.reduce(max) + 0.05) / (lights.reduce(min) + 0.05);
}

void main() {
  test('every icon has its own name, and each default category has one', () {
    final names = [
      for (final group in categoryIconGroups.values) ...group.keys,
    ];
    expect(names.toSet().length, names.length);
    expect(names, containsAll(defaultCategories.map((entry) => entry.icon)));
  });

  test('a category color can be read as a tile and as a chip', () {
    for (final color in [...categoryPalette, Colors.black, Colors.white]) {
      expect(
        _contrast(onCategoryColor(color), color),
        greaterThanOrEqualTo(3),
        reason: colorHex(color),
      );
    }
    for (final colors in [AppColors.light, AppColors.dark]) {
      for (final color in categoryPalette) {
        final text = colors.readable(color);
        final fill = Color.alphaBlend(colors.soft(text), colors.surface);
        expect(
          _contrast(text, fill),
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
