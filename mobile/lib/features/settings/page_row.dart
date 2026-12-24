import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/field_row.dart';

// A row that opens another screen of the app.
class PageRow extends StatelessWidget {
  const PageRow({
    required this.label,
    required this.icon,
    required this.route,
    super.key,
  });

  final String label;
  final IconData icon;
  final AppRoute route;

  @override
  Widget build(BuildContext context) => FieldRow(
    label: label,
    icon: icon,
    inset: 0,
    trailing: Icon(
      Icons.chevron_right,
      size: rowIconSize,
      color: context.colors.muted,
    ),
    onTap: () => context.pushNamed(route.name),
  );
}
