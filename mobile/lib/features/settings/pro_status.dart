import 'package:nudge/core/dates.dart';
import 'package:nudge/core/pro/entitlement.dart';

// What the "Nudge Pro" row says about the plan of this moment (user choice). A grant reads as lifetime, as the server sends it so.
String proStatus(Entitlement? saved, DateTime time) => switch (saved) {
  Entitlement(isPending: true) => 'Payment pending',
  Entitlement(status: 'on_hold') => 'Off · payment problem',
  Entitlement(status: 'paused') => 'Paused',
  final bought? when bought.hasAccessAt(time) => switch (bought) {
    Entitlement(status: 'grace') => '${bought.plan.label} · payment problem',
    Entitlement(:final lastDay?) =>
      '${bought.plan.label} · ${bought.isRenewing ? 'renews' : 'ends'} ${fullDate(lastDay)}',
    // Lifetime, which has no last day.
    _ => bought.plan.label,
  },
  _ => 'Free',
};
