import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/widgets/field_row.dart';

// A row with a switch. A tap anywhere on it calls [onTap].
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    required this.label,
    required this.icon,
    required this.value,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FieldRow(
    label: label,
    icon: icon,
    inset: 0,
    trailing: Switch(
      value: value,
      padding: EdgeInsets.zero,
      // No tap highlight (user rule).
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      onChanged: (_) {
        haptic();
        onTap();
      },
    ),
    onTap: onTap,
  );
}
