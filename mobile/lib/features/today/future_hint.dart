// Why a day ahead cannot be marked, or null for any other day.
String? futureHint({
  required bool isFuture,
  required bool isNumeric,
  required bool isOneOff,
}) {
  if (!isFuture) return null;
  return isNumeric
      ? 'A number cannot be entered for days ahead yet.'
      : 'Days ahead cannot be marked done${isOneOff ? '' : ' or failed'} yet.';
}
