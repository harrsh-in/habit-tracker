import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/widgets/main_button.dart';

// The one way to offer another try after something did not work.
class TryAgainButton extends StatelessWidget {
  const TryAgainButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) =>
      MainButton('Try again', onPressed: onPressed);
}
