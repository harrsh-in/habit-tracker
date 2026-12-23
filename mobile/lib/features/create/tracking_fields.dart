import 'package:habit_tracker/core/widgets/dropdown.dart';
import 'package:habit_tracker/core/widgets/field_hint.dart';
import 'package:habit_tracker/core/widgets/reveal.dart';
import 'package:habit_tracker/features/create/input_row.dart';
import 'package:material_ui/material_ui.dart';

// How an item is tracked: yes or no, or a number with a target and a unit.
class TrackingFields extends StatelessWidget {
  const TrackingFields({
    required this.numeric,
    required this.onNumeric,
    required this.target,
    required this.targetError,
    required this.unit,
    required this.unitError,
    required this.onEdited,
    super.key,
  });

  final bool numeric;
  // Null when the choice is fixed.
  final ValueChanged<bool>? onNumeric;
  final TextEditingController target;
  final String? targetError;
  final TextEditingController unit;
  final String? unitError;
  // Called after each key in the target or the unit.
  final VoidCallback onEdited;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Dropdown<bool>(
        title: 'Tracking',
        icon: Icons.show_chart,
        value: numeric,
        values: const [false, true],
        label: (isNumeric) => isNumeric ? 'Numeric' : 'Yes / No',
        onChanged: onNumeric,
      ),
      Reveal(
        child: numeric
            ? Column(
                children: [
                  InputRow(
                    label: 'Target',
                    icon: Icons.track_changes,
                    controller: target,
                    hint: '0',
                    numeric: true,
                    onChanged: (_) => onEdited(),
                  ),
                  FieldHint(targetError),
                  InputRow(
                    label: 'Unit',
                    icon: Icons.straighten,
                    controller: unit,
                    hint: 'e.g. km',
                    onChanged: (_) => onEdited(),
                  ),
                  FieldHint(unitError),
                ],
              )
            : null,
      ),
    ],
  );
}
