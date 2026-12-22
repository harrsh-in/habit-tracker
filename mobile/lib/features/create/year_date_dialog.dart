import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/recurrence.dart';
import 'package:habit_tracker/core/widgets/dialog_frame.dart';
import 'package:habit_tracker/core/widgets/field_row.dart';
import 'package:material_ui/material_ui.dart';

const _itemHeight = 40.0;

// Returns month * 100 + day. A leap year is used so February 29 is allowed.
Future<int?> showYearDateDialog(BuildContext context) =>
    showDialog<int>(context: context, builder: (_) => const _YearDateDialog());

class _YearDateDialog extends StatefulWidget {
  const _YearDateDialog();

  @override
  State<_YearDateDialog> createState() => _YearDateDialogState();
}

class _YearDateDialogState extends State<_YearDateDialog> {
  final _dayController = FixedExtentScrollController();
  var _month = 1;
  var _day = 1;

  @override
  void dispose() {
    _dayController.dispose();
    super.dispose();
  }

  int get _daysInMonth => DateUtils.getDaysInMonth(2024, _month);

  void _pickMonth(int index) {
    setState(() {
      _month = index + 1;
      if (_day > _daysInMonth) {
        _day = _daysInMonth;
        _dayController.jumpToItem(_day - 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DialogFrame(
      title: 'Select a date',
      onConfirm: () => Navigator.pop(context, _month * 100 + _day),
      child: SizedBox(
        height: _itemHeight * 5,
        child: Stack(
          alignment: Alignment.center,
          children: [
            IgnorePointer(
              child: Container(
                height: _itemHeight,
                decoration: BoxDecoration(
                  border: Border.symmetric(
                    horizontal: BorderSide(color: colors.hairline, width: 0.5),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _Wheel(
                    labels: monthNames,
                    selected: _month - 1,
                    onChanged: _pickMonth,
                  ),
                ),
                Expanded(
                  child: _Wheel(
                    controller: _dayController,
                    labels: [for (var d = 1; d <= _daysInMonth; d++) '$d'],
                    selected: _day - 1,
                    onChanged: (i) => setState(() => _day = i + 1),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Wheel extends StatelessWidget {
  const _Wheel({
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.controller,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  final FixedExtentScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListWheelScrollView(
      controller: controller,
      itemExtent: _itemHeight,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: onChanged,
      children: [
        for (final (i, label) in labels.indexed)
          Center(
            child: Text(
              label,
              style: rowStyle.copyWith(
                color: i == selected ? colors.text : colors.muted,
              ),
            ),
          ),
      ],
    );
  }
}
