import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/field_row.dart';

// A row that opens another app.
class LinkRow extends StatelessWidget {
  const LinkRow({
    required this.label,
    required this.icon,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FieldRow(
    label: label,
    icon: icon,
    inset: 0,
    trailing: Icon(
      Icons.open_in_new,
      size: smallIconSize,
      color: context.colors.muted,
    ),
    onTap: onTap,
  );
}
