import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_route.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/widgets/hint_text.dart';
import 'package:nudge/core/widgets/quiet_button.dart';

// In place of what only Pro opens: the reason, and the way to the paywall.
class ProLock extends StatelessWidget {
  const ProLock(this.reason, {super.key});

  final String reason;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(sidePadding),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: space8,
      children: [
        HintText(reason, textAlign: TextAlign.center),
        QuietButton(
          'See Nudge Pro',
          onPressed: () => context.pushNamed(AppRoute.paywall.name),
        ),
      ],
    ),
  );
}
