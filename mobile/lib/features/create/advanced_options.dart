import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/app_colors.dart';
import 'package:nudge/core/layout.dart';
import 'package:nudge/core/text_styles.dart';
import 'package:nudge/core/usage_data/collection.dart';
import 'package:nudge/core/widgets/reveal.dart';
import 'package:nudge/core/widgets/tappable.dart';

// A row that shows or hides rarely changed fields, so the form stays short.
class AdvancedOptions extends StatefulWidget {
  const AdvancedOptions({required this.children, super.key});

  final List<Widget> children;

  @override
  State<AdvancedOptions> createState() => _AdvancedOptionsState();
}

class _AdvancedOptionsState extends State<AdvancedOptions> {
  var _isOpen = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: space24),
      Semantics(
        expanded: _isOpen,
        button: true,
        child: Tappable(
          onTap: () {
            setState(() => _isOpen = !_isOpen);
            if (_isOpen) logEvent(UsageEvent.advancedOptionsOpened);
          },
          child: SizedBox(
            height: rowHeight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: space4,
              children: [
                const Flexible(
                  child: Text('Advanced options', style: rowStyle),
                ),
                AnimatedRotation(
                  turns: _isOpen ? 0.5 : 0,
                  duration: slideDuration,
                  curve: motionCurve,
                  child: Icon(
                    Icons.expand_more,
                    size: rowIconSize,
                    color: context.colors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      Reveal(child: _isOpen ? Column(children: widget.children) : null),
    ],
  );
}
