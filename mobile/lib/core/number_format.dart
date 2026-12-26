import 'package:flutter/services.dart';
import 'package:nudge/core/database.dart';
import 'package:nudge/core/limits.dart';

// One point and 2 decimals, as numbers are shown with no more. A key that would go above [maxAmount] does nothing.
final decimalInput = [
  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
  TextInputFormatter.withFunction(
    (before, after) =>
        (double.tryParse(after.text) ?? 0) > maxAmount ? before : after,
  ),
];

final _endZeros = RegExp(r'\.?0+$');

// "5", "2.5", "1.25": at most [decimals] decimals and no zeros at the end.
String formatNumber(num value, {int decimals = 2}) =>
    value.toStringAsFixed(decimals).replaceFirst(_endZeros, '');

// "1 day", "3 days".
String plural(int count, String word) => '$count $word${count == 1 ? '' : 's'}';

// "950", "10K", "1.2M": short enough to stand above a narrow bar.
String compactNumber(num value) => switch (value) {
  // From here on, one decimal would round up to "1000K".
  >= 999950 => '${formatNumber(value / 1000000, decimals: 1)}M',
  >= 1000 => '${formatNumber(value / 1000, decimals: 1)}K',
  _ => formatNumber(value),
};

extension AmountLabel on ActionItem {
  // "3 km".
  String amountLabel(double amount) => [formatNumber(amount), ?unit].join(' ');

  // "3 of 5 km".
  String progressLabel(double amount, double target) =>
      '${formatNumber(amount)} of ${amountLabel(target)}';
}
