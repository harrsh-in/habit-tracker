import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/widgets/leave_button.dart';
import 'package:nudge/core/widgets/offline_footer.dart';

// The frame of every account page: a big heading, one line on what to do, then the form with its button right under it.
class AccountPage extends StatelessWidget {
  const AccountPage({
    required this.title,
    required this.children,
    this.note,
    this.footer,
    this.isSending = false,
    super.key,
  });

  final String title;
  final String? note;
  final List<Widget> children;
  // Stays at the bottom of the screen.
  final Widget? footer;
  // Blocks the page and back, as the answer closes the page.
  final bool isSending;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !isSending,
    child: Scaffold(
      appBar: AppBar(leading: const LeaveButton()),
      bottomNavigationBar: const OfflineFooter(),
      body: AbsorbPointer(
        absorbing: isSending,
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    sidePadding,
                    space12,
                    sidePadding,
                    space12,
                  ),
                  child: AutofillGroup(
                    // A password manager may offer to save only what the server took (`savePassword`).
                    onDisposeAction: AutofillContextAction.cancel,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(title, style: pageTitleStyle),
                        ),
                        if (note case final note?)
                          Padding(
                            padding: const EdgeInsets.only(top: space8),
                            child: Text(
                              note,
                              style: dialogTitleStyle.copyWith(
                                color: context.colors.muted,
                              ),
                            ),
                          ),
                        const SizedBox(height: space24),
                        ...children,
                        const Spacer(),
                        ?footer,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
