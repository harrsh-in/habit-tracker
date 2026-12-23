import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/categories.dart';
import 'package:nudge/core/default_categories.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/category_tile.dart';
import 'package:nudge/core/widgets/leave_button.dart';
import 'package:nudge/core/widgets/load_error.dart';
import 'package:nudge/features/categories/category_card.dart';
import 'package:nudge/features/categories/category_sheet.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final colors = context.colors;
    final textScaler = MediaQuery.textScalerOf(context);
    final categoriesAsync = widgetRef.watch(categoriesProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const LeaveButton(),
        title: const Text('Categories'),
      ),
      body: switch (categoriesAsync) {
        AsyncValue(hasError: true) => const LoadError(),
        AsyncValue(:final value?) => ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: space8,
            vertical: space12,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(space8, 0, space8, space16),
              child: Text(
                'Tap a category to change it. "Other" always stays, as it takes the items of a deleted category.',
                style: hintStyle.copyWith(color: colors.muted),
              ),
            ),
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              // Two columns on a phone, one when the text is very large.
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: textScaler.scale(220),
                mainAxisExtent: textScaler.scale(rowHeight),
                mainAxisSpacing: space8,
                crossAxisSpacing: space8,
              ),
              children: [
                for (final category in value)
                  CategoryCard(
                    name: category.name,
                    trailing: CategoryTile(
                      icon: category.icon,
                      color: Color(category.color),
                      size: smallTileSize,
                    ),
                    onTap: category.categoryId == otherCategoryId
                        ? null
                        : () => showCategorySheet(context, category: category),
                  ),
                CategoryCard(
                  name: 'Create category',
                  isOutlined: true,
                  trailing: Icon(
                    Icons.add_circle_outline,
                    size: smallTileSize,
                    color: colors.border,
                  ),
                  onTap: () => showCategorySheet(context),
                ),
              ],
            ),
          ],
        ),
        _ => null,
      },
    );
  }
}
