import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/app_name.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/open_link.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/centered_page.dart';
import 'package:nudge/core/widgets/heading.dart';
import 'package:nudge/core/widgets/main_button.dart';

final _storePage = Uri.https('play.google.com', '/store/apps/details', {
  'id': applicationId,
});

// Shown over the whole app while the server takes only a newer one (user choice). There is no way past it.
class ForceUpdateScreen extends StatelessWidget {
  const ForceUpdateScreen({super.key});

  @override
  Widget build(BuildContext context) => CenteredPage(
    children: [
      const Heading('Update Nudge', textAlign: TextAlign.center),
      Text(
        'This version is too old. Update the app to go on. Your data stays on this phone.',
        style: rowStyle.copyWith(color: context.colors.muted),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: space4),
      MainButton(
        'Update',
        onPressed: () => openLink(
          ScaffoldMessenger.of(context),
          _storePage,
          failedMessage:
              'Google Play did not open. The page is at $_storePage.',
        ),
      ),
    ],
  );
}
