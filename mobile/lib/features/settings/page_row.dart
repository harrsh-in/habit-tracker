import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/features/settings/link_row.dart';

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
  Widget build(BuildContext context) => LinkRow(
    label: label,
    icon: icon,
    end: Icons.chevron_right,
    endSize: rowIconSize,
    onTap: () => context.pushNamed(route.name),
  );
}
