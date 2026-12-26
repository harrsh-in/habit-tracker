import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:nudge/core/limits.dart';
import 'package:nudge/core/secure_storage.dart';

const _key = 'entitlement';

// With these there is access until `paidUntil`. Pending is not paid yet, and a hold, a pause or a refund locks at once.
const _paidStatuses = {'active', 'grace', 'canceled', 'expired'};

// The plans Google Play sells, each with how often it is paid. The names are the ones of the server.
enum Plan {
  monthly('Monthly', 'month'),
  yearly('Yearly', 'year'),
  // Paid once.
  lifetime('Lifetime', null);

  const Plan(this.label, this.period);

  final String label;
  final String? period;

  // [price] is the one of Google Play, with its currency.
  String priced(String price) => switch (period) {
    final every? => '$price / $every',
    null => '$price once',
  };
}

// What the server says the account has bought, as kept on the phone for when it is offline.
class Entitlement {
  Entitlement.fromJson(Map<String, Object?> json)
    : plan = Plan.values.byName(json['plan'] as String),
      status = json['status'] as String,
      paidUntil = switch (json['paidUntil']) {
        final String time => DateTime.parse(time),
        _ => null,
      },
      isRenewing = json['isRenewing'] as bool;

  final Plan plan;
  final String status;
  final DateTime? paidUntil;
  final bool isRenewing;

  // The last paid day, on this phone. Null for lifetime.
  DateTime? get lastDay => switch (paidUntil?.toLocal()) {
    final time? => DateTime(time.year, time.month, time.day),
    null => null,
  };

  // The midnight that ends the access: the one after the last paid day (user choice). A renewing plan gets some days more, as an offline phone has not heard of the renewal. Null for lifetime, which never ends.
  DateTime? get endsAt {
    if (plan == Plan.lifetime) return null;
    final last = lastDay ?? DateTime(0);
    return DateTime(
      last.year,
      last.month,
      last.day + 1 + (isRenewing ? renewalGraceDays : 0),
    );
  }

  // A payment that Google has not confirmed yet.
  bool get isPending => status == 'pending';

  // Lifetime, while a subscription still charges beside it.
  bool get isChargedTwice => plan == Plan.lifetime && isRenewing;

  bool hasAccessAt(DateTime time) =>
      _paidStatuses.contains(status) &&
      switch (endsAt) {
        final end? => time.isBefore(end),
        null => true,
      };

  Map<String, Object?> toJson() => {
    'plan': plan.name,
    'status': status,
    'paidUntil': paidUntil?.toIso8601String(),
    'isRenewing': isRenewing,
  };
}

Future<Entitlement?> readEntitlement() async =>
    switch (await secureStorage.read(key: _key)) {
      final saved? => Entitlement.fromJson(
        jsonDecode(saved) as Map<String, Object?>,
      ),
      null => null,
    };

Future<void> saveEntitlement(Entitlement? entitlement) => entitlement == null
    ? secureStorage.delete(key: _key)
    : secureStorage.write(key: _key, value: jsonEncode(entitlement));

// The saved one, only while it gives Pro.
Future<Entitlement?> readPro() async => switch (await readEntitlement()) {
  final saved? when saved.hasAccessAt(clock.now()) => saved,
  _ => null,
};
