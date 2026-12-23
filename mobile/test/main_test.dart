import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nudge/core/haptics.dart';
import 'package:nudge/core/theme_mode.dart';
import 'package:nudge/core/usage_data/consent.dart';
import 'package:nudge/main.dart' as app;
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'fake_phone.dart';
import 'pump_today.dart' show tapAndSettle;

final class _BrokenPreferences extends InMemorySharedPreferencesAsync {
  _BrokenPreferences() : super.empty();

  @override
  Future<String?> getString(String key, SharedPreferencesOptions options) =>
      throw PlatformException(code: 'damaged');

  @override
  Future<bool?> getBool(String key, SharedPreferencesOptions options) =>
      throw PlatformException(code: 'damaged');

  @override
  Future<List<String>?> getStringList(
    String key,
    SharedPreferencesOptions options,
  ) => throw PlatformException(code: 'damaged');
}

void main() {
  test('settings that cannot be read do not stop the app', () async {
    SharedPreferencesAsyncPlatform.instance = _BrokenPreferences();
    expect(await readThemeMode(), ThemeMode.system);
    expect(await readConsent(), Consent.notAsked);
    await loadHaptics();
  });

  testWidgets(
    'main keeps the theme, and asks for usage data after notifications',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      expect(await readThemeMode(), ThemeMode.system);
      final lastRun = ProviderContainer();
      await lastRun.read(themeModeProvider.notifier).select(ThemeMode.dark);
      lastRun.dispose();

      await app.main();
      await tester.pump();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );

      await tester.pumpAndSettle();
      expect(fakePhone.argumentsOf('requestNotificationsPermission'), [null]);
      await tapAndSettle(tester, find.text('No thanks'));
      expect(await readConsent(), Consent.denied);

      // `main` makes the container, so it is closed here, with its real database. Pump once so the timer that ends the database streams can run.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(app.NudgeApp)),
      );
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
