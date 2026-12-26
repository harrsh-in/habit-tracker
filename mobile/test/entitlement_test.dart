import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/pro/entitlement.dart';

import 'fake_phone.dart';

// Paid in the afternoon of the 22nd, so that is the last paid day.
final _paidUntil = DateTime(2026, 12, 22, 15, 30);

void main() {
  bool hasAccess(Map<String, Object?> plan, int day, [int hour = 23]) =>
      Entitlement.fromJson(plan).hasAccessAt(DateTime(2026, 12, day, hour));

  test('access ends at midnight after the last paid day', () {
    final plan = monthlyPro(_paidUntil);
    expect((hasAccess(plan, 22), hasAccess(plan, 23, 0)), (true, false));
  });

  test('a renewing plan gets 3 more days', () {
    final plan = monthlyPro(_paidUntil, isRenewing: true);
    expect((hasAccess(plan, 25), hasAccess(plan, 26, 0)), (true, false));
  });

  test('lifetime never ends', () {
    expect(Entitlement.fromJson(lifetimePro).endsAt, isNull);
    expect(hasAccess(lifetimePro, 31), isTrue);
  });

  test('only a paid status gives access', () {
    for (final (status, isPaid) in [
      ('active', true),
      ('grace', true),
      ('canceled', true),
      ('expired', true),
      ('pending', false),
      ('on_hold', false),
      ('paused', false),
      ('revoked', false),
    ]) {
      expect(
        hasAccess(monthlyPro(_paidUntil, status: status), 22),
        isPaid,
        reason: status,
      );
    }
    expect(hasAccess({...lifetimePro, 'status': 'revoked'}, 22), isFalse);
  });

  test('a paid plan with no end has no access', () {
    expect(
      hasAccess({...monthlyPro(_paidUntil), 'paidUntil': null}, 1),
      isFalse,
    );
  });

  test('the saved plan is read back, and gives Pro only while it lasts', () {
    final plan = monthlyPro(_paidUntil.toUtc(), isRenewing: true);
    return withClock(Clock.fixed(DateTime(2026, 12, 30)), () async {
      await saveEntitlement(Entitlement.fromJson(plan));
      expect(jsonDecode(fakePhone.stored['entitlement']!), plan);
      expect((await readEntitlement())?.toJson(), plan);
      expect(await readPro(), isNull);
      await saveEntitlement(null);
      expect(await readEntitlement(), isNull);
    });
  });
}
