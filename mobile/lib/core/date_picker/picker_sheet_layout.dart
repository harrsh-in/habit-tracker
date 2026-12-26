import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/date_picker/month_grid.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/sheet_footer.dart';
import 'package:nudge/core/widgets/swipe_steps.dart';

// The frame of the date sheets: a header over a grid that a swipe steps through, then the footer. On a phone held sideways, where the days do not fit, all but the footer scrolls.
class PickerSheetLayout extends StatelessWidget {
  const PickerSheetLayout({
    required this.header,
    required this.view,
    required this.grid,
    required this.onPrevious,
    required this.onNext,
    required this.footer,
    super.key,
  });

  final Widget header;
  // A new value fades [grid] in.
  final Object view;
  final Widget grid;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final SheetFooter footer;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: space12),
              child: Column(
                children: [
                  header,
                  SizedBox(
                    height: MonthGrid.height,
                    child: SwipeSteps(
                      onPrevious: onPrevious,
                      onNext: onNext,
                      child: FadeOnChange(value: view, child: grid),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: space8),
        footer,
      ],
    ),
  );
}
