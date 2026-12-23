import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/app_colors.dart';
import 'package:habit_tracker/core/app_theme.dart';
import 'package:habit_tracker/core/layout.dart';
import 'package:habit_tracker/core/widgets/fade_on_change.dart';
import 'package:habit_tracker/features/create/create_screen.dart';
import 'package:habit_tracker/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_today.dart';

void main() {
  testWidgets('a new value fades in, the same value does not', (tester) async {
    Future<double> opacityOf(int value) async {
      await tester.pumpWidget(
        FadeOnChange(value: value, child: const SizedBox()),
      );
      return tester
          .widget<FadeTransition>(find.byType(FadeTransition))
          .opacity
          .value;
    }

    expect(await opacityOf(1), 1);
    expect(await opacityOf(1), 1);
    expect(await opacityOf(2), 0);
    await tester.pump();
    await tester.pump(slideDuration);
    expect(await opacityOf(2), 1);
  });

  testWidgets('a screen opens with a transition', (tester) async {
    await pumpToday(tester, routed: true);
    await tester.pumpAndSettle();
    unawaited(
      GoRouter.of(tester.element(find.byType(TodayScreen))).push('/new'),
    );
    await tester.pump();
    await tester.pump(fadeDuration);
    final route = ModalRoute.of(tester.element(find.byType(CreateScreen)));
    expect(route?.animation?.value, allOf(greaterThan(0), lessThan(1)));
    await tester.pumpAndSettle();
    expect(route?.animation?.value, 1);
  });

  test('a theme change blends the app colors', () {
    final halfway = ThemeData.lerp(
      appTheme(Brightness.light),
      appTheme(Brightness.dark),
      0.5,
    ).extension<AppColors>();
    expect(
      halfway?.text,
      Color.lerp(AppColors.light.text, AppColors.dark.text, 0.5),
    );
  });
}
