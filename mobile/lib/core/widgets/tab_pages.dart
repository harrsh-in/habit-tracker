import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/widgets/fade_on_change.dart';
import 'package:nudge/core/widgets/swipe_steps.dart';

// The page of the open tab of the [DefaultTabController] above. All pages stay built, so what the user typed or scrolled survives a visit to another tab. Riverpod pauses the listeners under a disabled [TickerMode], so a hidden page is not rebuilt for each change, only once when it is opened. With [onSwipe] a swipe opens the tab next to it, for pages where a swipe has no other meaning. It gets the index of that tab.
class TabPages extends StatelessWidget {
  const TabPages(this.pages, {this.onSwipe, super.key});

  final List<Widget> pages;
  final ValueChanged<int>? onSwipe;

  @override
  Widget build(BuildContext context) {
    final controller = DefaultTabController.of(context);
    VoidCallback? step(int by) {
      final index = controller.index + by;
      if (index < 0 || index >= pages.length) return null;
      return switch (onSwipe) {
        final onSwipe? => () {
          onSwipe(index);
          controller.animateTo(index);
        },
        null => null,
      };
    }

    return ListenableBuilder(
      listenable: controller,
      builder: (_, _) => SwipeSteps(
        onPrevious: step(-1),
        onNext: step(1),
        child: FadeOnChange(
          value: controller.index,
          child: IndexedStack(
            index: controller.index,
            children: [
              for (final (index, page) in pages.indexed)
                TickerMode(enabled: index == controller.index, child: page),
            ],
          ),
        ),
      ),
    );
  }
}
