import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:material_ui/material_ui.dart';

// The page of the open tab of the [DefaultTabController] above. All pages stay built, so what the user typed or scrolled survives a visit to another tab. Riverpod pauses the listeners under a disabled [TickerMode], so a hidden page is not rebuilt for each change, only once when it is opened.
class TabPages extends StatelessWidget {
  const TabPages(this.pages, {super.key});

  final List<Widget> pages;

  @override
  Widget build(BuildContext context) {
    final controller = DefaultTabController.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (_, _) => FadeOnChange(
        value: controller.index,
        child: IndexedStack(
          index: controller.index,
          children: [
            for (final (index, page) in pages.indexed)
              TickerMode(enabled: index == controller.index, child: page),
          ],
        ),
      ),
    );
  }
}
