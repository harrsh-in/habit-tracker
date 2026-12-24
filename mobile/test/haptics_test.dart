import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/save_or_tell.dart';
import 'package:nudge/core/widgets/swipe_steps.dart';
import 'package:nudge/features/settings/settings_screen.dart';

import 'fake_phone.dart';
import 'pump_today.dart';

int get _haptics => fakePhone.argumentsOf('HapticFeedback.vibrate').length;

Future<void> _pump(WidgetTester tester, Widget home) => tester.pumpWidget(
  ProviderScope(
    child: MaterialApp(home: Scaffold(body: home)),
  ),
);

void main() {
  // Kept in memory, so an off in one test would stay for the next.
  setUp(loadHaptics);

  testWidgets('the switch turns the vibration off and on, and is kept', (
    tester,
  ) async {
    useTallScreen(tester);
    await _pump(tester, const SettingsScreen());
    await tester.pumpAndSettle();

    await tapAndSettle(tester, find.text('Haptic feedback'));
    expect(_haptics, 1);
    await tapAndSettle(tester, find.text('Dark'));
    expect(_haptics, 1);

    await loadHaptics();
    await tapAndSettle(tester, find.text('Light'));
    expect(_haptics, 1);

    // The switch itself does the same as its row.
    await tapAndSettle(tester, find.byType(Switch).first);
    expect(_haptics, 2);
    expect(find.text(saveFailedMessage), findsNothing);
  });

  testWidgets('a swipe vibrates only when it takes a step', (tester) async {
    await _pump(
      tester,
      SwipeSteps(
        onPrevious: () {},
        onNext: null,
        child: const SizedBox.expand(),
      ),
    );
    await swipeAndSettle(tester, find.byType(SwipeSteps), toLeft: true);
    expect(_haptics, 0);
    await swipeAndSettle(tester, find.byType(SwipeSteps), toLeft: false);
    expect(_haptics, 1);
  });

  test('a disabled button stays disabled', () {
    expect(withHaptic(null), isNull);
  });
}
