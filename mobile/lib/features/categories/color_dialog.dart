import 'package:habit_tracker/core/category_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:habit_tracker/core/widgets/hairline.dart';
import 'package:habit_tracker/features/categories/color_dot.dart';
import 'package:habit_tracker/features/categories/custom_color_dialog.dart';
import 'package:material_ui/material_ui.dart';

// Picks one of the fixed shades, or a custom color. Returns null when closed.
Future<Color?> showColorDialog(
  BuildContext context, {
  required Color selected,
}) =>
    showDialog<Color>(context: context, builder: (_) => _ColorDialog(selected));

class _ColorDialog extends StatelessWidget {
  const _ColorDialog(this.selected);

  final Color selected;

  Future<void> _pickCustom(BuildContext context) async {
    final picked = await showCustomColorDialog(context, initial: selected);
    if (picked != null && context.mounted) Navigator.pop(context, picked);
  }

  @override
  Widget build(BuildContext context) => DialogFrame(
    title: 'Color',
    actions: false,
    child: Column(
      children: [
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(sidePadding),
          mainAxisSpacing: space16,
          crossAxisSpacing: space16,
          children: [
            for (final color in categoryPalette)
              Semantics(
                button: true,
                selected: color == selected,
                label: colorHex(color),
                child: GestureDetector(
                  onTap: () => Navigator.pop(context, color),
                  child: ColorDot(color, selected: color == selected),
                ),
              ),
          ],
        ),
        const Hairline(),
        FieldRow(
          label: 'Custom',
          icon: Icons.colorize_outlined,
          value: categoryPalette.contains(selected)
              ? ''
              : '#${colorHex(selected)}',
          onTap: () => _pickCustom(context),
        ),
      ],
    ),
  );
}
