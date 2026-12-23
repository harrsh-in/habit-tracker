import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';

// The back arrow of a screen, or its cross with [isClose]. The one Flutter adds on its own has no vibration.
class LeaveButton extends StatelessWidget {
  const LeaveButton({this.isClose = false, super.key});

  final bool isClose;

  @override
  Widget build(BuildContext context) {
    final leave = withHaptic(() => Navigator.maybePop(context));
    return isClose
        ? CloseButton(onPressed: leave)
        : BackButton(onPressed: leave);
  }
}
