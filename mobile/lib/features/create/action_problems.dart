// What is wrong with the fields of a numeric item, or null.
String? targetProblem(String target) =>
    (double.tryParse(target) ?? 0) > 0 ? null : 'Enter a target above 0.';

String? unitProblem(String unit) =>
    unit.trim().isEmpty ? 'Enter a unit, for example km.' : null;
