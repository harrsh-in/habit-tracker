import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/widgets/sheet_row.dart';
import 'package:material_ui/material_ui.dart';

// Skips the day of a sheet, in the skipped color when it already is.
class SkipRow extends StatelessWidget {
  const SkipRow({required this.selected, required this.onTap, super.key});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SheetRow(
    icon: Icons.remove_circle_outline,
    label: 'Skip',
    color: selected ? context.colors.skipped : null,
    onTap: onTap,
  );
}
