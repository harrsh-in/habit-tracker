import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_icons.dart';
import 'package:nudge/core/categories.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/dropdown.dart';
import 'package:nudge/core/widgets/item_icon.dart';

// The category of an item, by its id. Only this row is built again when the categories change, not the whole form.
class CategoryField extends ConsumerWidget {
  const CategoryField({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) => Dropdown<String>(
    title: 'Category',
    icon: categoriesIcon,
    value: value,
    values: [
      for (final category
          in widgetRef.watch(categoriesProvider).value ??
              const <ItemCategory>[])
        category.categoryId,
    ],
    label: (categoryId) =>
        widgetRef.read(categoryProvider(categoryId))?.name ?? '',
    trailing: (categoryId) => ItemIcon(categoryId, size: smallTileSize),
    onChanged: onChanged,
  );
}
