import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/categories.dart';
import 'package:habit_tracker/core/database.dart';
import 'package:habit_tracker/core/row_metrics.dart';
import 'package:habit_tracker/core/widgets/category_tile.dart';
import 'package:material_ui/material_ui.dart';

// The tile of the category with [categoryId]. It keeps its place empty until the categories are loaded.
class ItemIcon extends ConsumerWidget {
  const ItemIcon(this.categoryId, {this.size = rowTileSize, super.key});

  final String categoryId;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) =>
      switch (widgetRef.watch(categoryProvider(categoryId))) {
        ItemCategory(:final icon, :final color) => CategoryTile(
          icon: icon,
          color: Color(color),
          size: size,
        ),
        null => SizedBox.square(dimension: size),
      };
}
