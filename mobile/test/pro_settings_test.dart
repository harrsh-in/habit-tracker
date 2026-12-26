import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nudge/core/pro/entitlement.dart';
import 'package:nudge/features/paywall/paywall_screen.dart';
import 'package:nudge/features/settings/pro_status.dart';

import 'fake_phone.dart';
import 'fake_server.dart';
import 'pump_account.dart';
import 'pump_today.dart' show loadDatabase;

const _chargedTwice =
    'Your subscription still renews. Cancel it in Google Play.';
const _notCanceled =
    'This does not cancel your subscription in Google Play. Cancel it there, or it charges you again.';

void main() {
  final time = DateTime(2026, 12, 26, 12);
  final ahead = DateTime(2027, 1, 5, 9);
  final past = DateTime(2026, 12);

  for (final (plan, text) in [
    (null, 'Free'),
    (monthlyPro(ahead, isRenewing: true), 'Monthly · renews Jan 5, 2027'),
    (monthlyPro(ahead, status: 'canceled'), 'Monthly · ends Jan 5, 2027'),
    (monthlyPro(ahead, status: 'pending'), 'Payment pending'),
    (monthlyPro(ahead, status: 'grace'), 'Monthly · payment problem'),
    (monthlyPro(past, status: 'on_hold'), 'Off · payment problem'),
    (monthlyPro(past, status: 'paused'), 'Paused'),
    (monthlyPro(past, status: 'expired'), 'Free'),
    (lifetimePro, 'Lifetime'),
    ({...lifetimePro, 'status': 'revoked'}, 'Free'),
  ]) {
    test('the row says "$text" for ${plan?['status'] ?? 'no plan'}', () {
      expect(
        proStatus(plan == null ? null : Entitlement.fromJson(plan), time),
        text,
      );
    });
  }

  for (final (name, plan, value, isChargedTwice) in [
    ('a Free user', null, 'Free', false),
    ('lifetime Pro', lifetimePro, 'Lifetime', false),
    (
      'lifetime beside a subscription',
      {...lifetimePro, 'isRenewing': true},
      'Lifetime',
      true,
    ),
  ]) {
    testWidgets('the row of $name leads to the paywall', (tester) async {
      if (plan == null) {
        fakePhone.stored.remove('entitlement');
      } else {
        fakePhone.stored['entitlement'] = jsonEncode(plan);
      }
      await pumpAccount(tester);
      expect(find.text(value), findsOneWidget);
      expect(
        find.text(_chargedTwice),
        isChargedTwice ? findsOneWidget : findsNothing,
      );
      await tapSetting(tester, 'Nudge Pro');
      await loadDatabase(tester);
      expect(find.byType(PaywallScreen), findsOneWidget);
    });
  }

  for (final isRenewing in [false, true]) {
    testWidgets(
      'deleting an account ${isRenewing ? 'warns of' : 'has no'} subscription',
      (tester) async {
        final plan = monthlyPro(DateTime(2099), isRenewing: isRenewing);
        fakePhone.stored['entitlement'] = jsonEncode(plan);
        await pumpAccount(tester, isLoggedIn: true);
        fakeServer.answers[planPath] = planAnswer(plan);
        await tapSetting(tester, 'Account details');
        await tapSetting(tester, 'Delete account');
        expect(
          find.text(_notCanceled),
          isRenewing ? findsOneWidget : findsNothing,
        );
      },
    );
  }
}
