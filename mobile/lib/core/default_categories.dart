import 'package:habit_tracker/core/category_colors.dart';

// Takes the items of a deleted category, so it can never be changed or deleted (user choice).
const otherCategoryId = 'other';

// The categories a new database starts with (user choice, from the user's screenshot), in the order they are shown. The user can change or delete all but the last.
final defaultCategories = [
  (
    categoryId: 'quit',
    name: 'Quit a bad habit',
    icon: 'Stop',
    color: categoryPalette[0],
  ),
  (categoryId: 'art', name: 'Art', icon: 'Brush', color: categoryPalette[1]),
  (
    categoryId: 'meditation',
    name: 'Meditation',
    icon: 'Meditation',
    color: categoryPalette[3],
  ),
  (
    categoryId: 'study',
    name: 'Study',
    icon: 'Graduation cap',
    color: categoryPalette[5],
  ),
  (
    categoryId: 'sports',
    name: 'Sports',
    icon: 'Cycling',
    color: categoryPalette[7],
  ),
  (
    categoryId: 'entertainment',
    name: 'Entertainment',
    icon: 'Ticket',
    color: categoryPalette[9],
  ),
  (
    categoryId: 'social',
    name: 'Social',
    icon: 'Chat',
    color: categoryPalette[10],
  ),
  (
    categoryId: 'finance',
    name: 'Finance',
    icon: 'Dollar',
    color: categoryPalette[11],
  ),
  (
    categoryId: 'health',
    name: 'Health',
    icon: 'Medical',
    color: categoryPalette[13],
  ),
  (
    categoryId: 'work',
    name: 'Work',
    icon: 'Briefcase',
    color: categoryPalette[14],
  ),
  (
    categoryId: 'nutrition',
    name: 'Nutrition',
    icon: 'Cutlery',
    color: categoryPalette[16],
  ),
  (categoryId: 'home', name: 'Home', icon: 'House', color: categoryPalette[17]),
  (
    categoryId: 'outdoor',
    name: 'Outdoor',
    icon: 'Mountains',
    color: categoryPalette[18],
  ),
  (
    categoryId: otherCategoryId,
    name: 'Other',
    icon: 'Shapes',
    color: categoryPalette[19],
  ),
];
