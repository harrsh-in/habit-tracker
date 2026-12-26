import 'package:nudge/core/database.dart';

// What is wrong with the name of the category [categoryId] (null for a new one), or null. No two names are the same, whatever their case.
String? categoryNameProblem(
  String name,
  Iterable<ItemCategory> categories, {
  String? categoryId,
}) {
  final typed = name.trim().toLowerCase();
  if (typed.isEmpty) return 'Enter a name.';
  final isTaken = categories.any(
    (category) =>
        category.categoryId != categoryId &&
        category.name.toLowerCase() == typed,
  );
  return isTaken ? 'You already have a category with this name.' : null;
}
