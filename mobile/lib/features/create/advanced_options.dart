import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:material_ui/material_ui.dart';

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
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _isOpen = !_isOpen),
          child: SizedBox(
            height: rowHeight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: space4,
              children: [
                const Text('Advanced options', style: rowStyle),
                AnimatedRotation(
                  turns: _isOpen ? 0.5 : 0,
                  duration: fadeDuration,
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
      AnimatedSize(
        duration: fadeDuration,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: double.infinity,
          child: _isOpen ? Column(children: widget.children) : null,
        ),
      ),
    ],
  );
}
