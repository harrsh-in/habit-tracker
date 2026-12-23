import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/swipe_steps.dart';
import 'package:material_ui/material_ui.dart';

const _content = Key('content');

void main() {
  late List<String> steps;
  setUp(() => steps = []);

  Future<void> pump(
    WidgetTester tester, {
    bool hasPrevious = true,
    bool hasNext = true,
    bool disableAnimations = false,
  }) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SwipeSteps(
          onPrevious: hasPrevious ? () => steps.add('previous') : null,
          onNext: hasNext ? () => steps.add('next') : null,
          child: const SizedBox.expand(key: _content),
        ),
      ),
    ),
  );

  double offset(WidgetTester tester) =>
      tester.getTopLeft(find.byKey(_content)).dx;

  // Drags by [distance] in two moves, as the first one only starts the drag, and keeps the finger down.
  Future<TestGesture> drag(WidgetTester tester, double distance) async {
    final gesture = await tester.startGesture(const Offset(400, 300));
    await gesture.moveBy(Offset(distance.sign * kDragSlopDefault, 0));
    await gesture.moveBy(Offset(distance, 0));
    await tester.pump();
    return gesture;
  }

  testWidgets(
    'a long drag steps, and the new content comes from the far side',
    (tester) async {
      await pump(tester);
      final gesture = await drag(tester, -100);
      expect(offset(tester), lessThan(0));
      expect(steps, isEmpty);

      await gesture.up();
      await tester.pump();
      expect(steps, ['next']);
      expect(offset(tester), greaterThan(0));
      await tester.pump(slideDuration);
      await tester.pumpAndSettle();
      expect(offset(tester), 0);

      await (await drag(tester, 100)).up();
      await tester.pumpAndSettle();
      expect(steps, ['next', 'previous']);
    },
  );

  testWidgets('a short drag springs back, a short flick steps', (tester) async {
    await pump(tester);
    await (await drag(tester, 30)).up();
    await tester.pumpAndSettle();
    expect(steps, isEmpty);
    expect(offset(tester), 0);

    await tester.fling(find.byKey(_content), const Offset(50, 0), 1000);
    await tester.pumpAndSettle();
    expect(steps, ['previous']);
  });

  testWidgets('with no step on that side the content hardly moves', (
    tester,
  ) async {
    await pump(tester, hasNext: false);
    final gesture = await drag(tester, -100);
    expect(offset(tester), inExclusiveRange(-20, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(steps, isEmpty);

    await pump(tester, hasPrevious: false, hasNext: false);
    await drag(tester, 100);
    expect(offset(tester), 0);
  });

  testWidgets('with reduced motion it steps without moving', (tester) async {
    await pump(tester, disableAnimations: true);
    final gesture = await drag(tester, 100);
    expect(offset(tester), 0);
    await gesture.up();
    await tester.pump();
    expect(offset(tester), 0);
    expect(steps, ['previous']);
  });
}
