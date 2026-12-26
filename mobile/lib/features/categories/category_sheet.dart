import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/categories.dart';
import 'package:nudge/core/category_colors.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/default_categories.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/save_and_close.dart';
import 'package:nudge/core/widgets/bottom_button_bar.dart';
import 'package:nudge/core/widgets/category_tile.dart';
import 'package:nudge/core/widgets/delete_row.dart';
import 'package:nudge/core/widgets/field_row.dart';
import 'package:nudge/core/widgets/show_app_sheet.dart';
import 'package:nudge/core/widgets/title_field.dart';
import 'package:nudge/features/categories/color_dialog.dart';
import 'package:nudge/features/categories/color_dot.dart';
import 'package:nudge/features/categories/confirm_delete_category.dart';
import 'package:nudge/features/categories/icon_sheet.dart';
import 'package:nudge/features/categories/save_category.dart';

// Creates a category, or changes [category].
Future<void> showCategorySheet(
  BuildContext context, {
  ItemCategory? category,
}) => showAppSheet<void>(context, (_) => _CategorySheet(category));

class _CategorySheet extends ConsumerStatefulWidget {
  const _CategorySheet(this.category);

  final ItemCategory? category;

  @override
  ConsumerState<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<_CategorySheet>
    with SaveAndClose<_CategorySheet> {
  late final _name = TextEditingController(text: widget.category?.name);
  late var _icon = widget.category?.icon ?? defaultCategories.last.icon;
  late var _color = switch (widget.category) {
    ItemCategory(:final color) => Color(color),
    null => categoryPalette[2],
  };

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? get _nameError {
    final name = _name.text.trim().toLowerCase();
    if (name.isEmpty) return 'Enter a name.';
    final isTaken = (ref.read(categoriesProvider).value ?? const []).any(
      (category) =>
          category.categoryId != widget.category?.categoryId &&
          category.name.toLowerCase() == name,
    );
    return isTaken ? 'You already have a category with this name.' : null;
  }

  Future<void> _pickIcon() async {
    final picked = await showIconSheet(context, selected: _icon, color: _color);
    if (picked != null && mounted) setState(() => _icon = picked);
  }

  Future<void> _pickColor() async {
    final picked = await showColorDialog(context, selected: _color);
    if (picked != null && mounted) setState(() => _color = picked);
  }

  Future<void> _delete(ItemCategory category) async {
    if (await confirmDeleteCategory(context, category.name)) {
      await saveAndClose(
        () => deleteCategory(ref.read(databaseProvider), category.categoryId),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final nameError = _nameError;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TitleField(
            controller: _name,
            hint: 'Category name',
            maxLength: categoryNameMaxLength,
            autofocus: category == null,
            onChanged: (_) => setState(() {}),
          ),
          FieldRow(
            label: 'Icon',
            icon: Icons.emoji_symbols_outlined,
            // The name of the icon is only for screen readers.
            trailing: Semantics(
              label: _icon,
              child: CategoryTile(
                icon: _icon,
                color: _color,
                size: smallTileSize,
              ),
            ),
            onTap: _pickIcon,
          ),
          FieldRow(
            label: 'Color',
            icon: Icons.palette_outlined,
            trailing: ColorDot(_color, size: rowIconSize),
            onTap: _pickColor,
          ),
          if (category != null)
            DeleteRow(label: 'Delete category', onTap: () => _delete(category)),
          BottomButtonBar(
            'Save',
            error: nameError ?? saveError,
            onPressed: nameError != null
                ? null
                : () => saveAndClose(
                    () => saveCategory(
                      ref.read(databaseProvider),
                      categoryId: category?.categoryId,
                      name: _name.text.trim(),
                      icon: _icon,
                      color: _color,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
