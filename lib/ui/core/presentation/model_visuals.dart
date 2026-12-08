import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/domain/models/habit.dart';
import 'package:momentum/domain/models/task.dart';

/// Visual vocabulary for domain values.
///
/// Domain models stay free of Flutter UI types; this file is the single
/// place that maps them to shapes, icons and colours.

extension PriorityVisuals on Priority {
  /// Shape, colour and label together signal priority (never colour alone).
  MShape get shape => switch (this) {
    Priority.low => MShape.circle,
    Priority.medium => MShape.softSquare,
    Priority.high => MShape.cookie4,
    Priority.urgent => MShape.burst,
  };

  Color color(ColorScheme cs) => switch (this) {
    Priority.low => cs.outline,
    Priority.medium => cs.secondary,
    Priority.high => cs.tertiary,
    Priority.urgent => cs.error,
  };
}

extension TaskCategoryVisuals on TaskCategory {
  IconData get icon => switch (this) {
    TaskCategory.personal => Icons.person_rounded,
    TaskCategory.work => Icons.work_rounded,
    TaskCategory.study => Icons.school_rounded,
    TaskCategory.health => Icons.favorite_rounded,
    TaskCategory.home => Icons.home_rounded,
    TaskCategory.errands => Icons.shopping_bag_rounded,
  };
}

/// Icons a habit can use, by stored key.
const habitIcons = <String, IconData>{
  'water': Icons.water_drop_rounded,
  'run': Icons.directions_run_rounded,
  'book': Icons.menu_book_rounded,
  'meditate': Icons.self_improvement_rounded,
  'sleep': Icons.bedtime_rounded,
  'food': Icons.restaurant_rounded,
  'fitness': Icons.fitness_center_rounded,
  'walk': Icons.directions_walk_rounded,
  'code': Icons.code_rounded,
  'music': Icons.music_note_rounded,
  'write': Icons.edit_note_rounded,
  'plant': Icons.eco_rounded,
  'sun': Icons.wb_sunny_rounded,
  'language': Icons.translate_rounded,
  'bike': Icons.directions_bike_rounded,
  'pill': Icons.medication_rounded,
  'phone_off': Icons.phonelink_erase_rounded,
  'heart': Icons.favorite_rounded,
  'brush': Icons.brush_rounded,
  'money': Icons.savings_rounded,
  'clean': Icons.cleaning_services_rounded,
  'pets': Icons.pets_rounded,
  'tea': Icons.emoji_food_beverage_rounded,
  'star': Icons.star_rounded,
};

extension HabitVisuals on Habit {
  IconData get icon => habitIcons[iconKey] ?? Icons.star_rounded;
  MShape get shape => MShape.byName(shapeKey);
}
