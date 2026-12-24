import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/widgets/sheet_row.dart';

// Clears the number, the result and the note of the day of a sheet.
class ResetRow extends StatelessWidget {
  const ResetRow({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      SheetRow(icon: Icons.refresh, label: 'Reset entry', onTap: onTap);
}
