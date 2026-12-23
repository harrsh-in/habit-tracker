import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/dates.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/text_styles.dart';
import 'package:habit_tracker/core/today_provider.dart';
import 'package:habit_tracker/core/widgets/date_tile.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/features/today/selected_date.dart';
import 'package:material_ui/material_ui.dart';

const _cellWidth = 56.0;
const _height = 80.0;
const _glide = 30;

/// Horizontal list of every day from [calendarStart] to [calendarEnd]. Items are built only when they scroll into view, so the long range costs nothing.
///
/// The list grows both ways from the day at the centre of the screen ([_origin]), so scroll offsets stay small and exact. A single huge offset (millions of pixels) stutters and can start at the wrong place.
class DateStrip extends ConsumerStatefulWidget {
  const DateStrip({super.key});

  @override
  ConsumerState<DateStrip> createState() => _DateStripState();
}

class _DateStripState extends ConsumerState<DateStrip> {
  final _controller = ScrollController();
  final _centerKey = UniqueKey();
  late int _origin = dayIndex(ref.read(selectedDateProvider));

  // How much larger the phone shows the weekday. The cells grow with it, so large text fits, but never shrink below the tap size. Measured on the smallest text, as Android enlarges it the most.
  double get _textScale {
    const size = 12.0;
    return max(1, MediaQuery.textScalerOf(context).scale(size) / size);
  }

  double get _extent => _cellWidth * _textScale;

  // Near dates glide. Far dates (from the date sheet) move the centre and fade in instead.
  void _show(DateTime date) {
    final index = dayIndex(date);
    if ((index - _origin).abs() <= _glide &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.animateTo(
        (index - _origin) * _extent,
        duration: slideDuration,
        curve: motionCurve,
      );
    } else {
      setState(() => _origin = index);
      _controller.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(selectedDateProvider, (_, date) => _show(date));
    final selected = dayIndex(ref.watch(selectedDateProvider));
    final now = dayIndex(ref.watch(todayProvider));
    final muted = context.colors.muted;
    Widget cell(int index) {
      final date = dayAt(index);
      return DateTile(
        selected: index == selected,
        today: index == now,
        radius: pillRadius,
        margin: const EdgeInsets.symmetric(
          horizontal: space4,
          vertical: space6,
        ),
        onTap: () => ref.read(selectedDateProvider.notifier).select(date),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: space4,
          children: [
            Text(
              abbreviate(weekdayNames[date.weekday - 1]),
              // No color when selected: the tile sets it.
              style: captionStyle.copyWith(
                color: index == selected ? null : muted,
              ),
            ),
            Text('${date.day}', style: headingStyle),
          ],
        ),
      );
    }

    return SizedBox(
      height: _height * _textScale,
      child: FadeOnChange(
        value: _origin,
        child: LayoutBuilder(
          builder: (context, constraints) => CustomScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            center: _centerKey,
            // Puts the middle of the origin cell at the middle of the screen.
            anchor: constraints.maxWidth == 0
                ? 0
                : 0.5 - _extent / 2 / constraints.maxWidth,
            slivers: [
              SliverFixedExtentList.builder(
                itemExtent: _extent,
                itemCount: _origin,
                itemBuilder: (_, offset) => cell(_origin - 1 - offset),
              ),
              SliverFixedExtentList.builder(
                key: _centerKey,
                itemExtent: _extent,
                itemCount: dayCount - _origin,
                itemBuilder: (_, offset) => cell(_origin + offset),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
