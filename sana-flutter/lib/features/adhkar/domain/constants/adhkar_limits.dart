/// Adhkar counting limits (spec Part 5: counts are capped at 9999),
/// shared by the reading and the tasbeeh counters.
abstract final class AdhkarLimits {
  static const int countCap = 9999;

  /// Repetitions behind a tasbeeh preset chip (spec Part 2).
  static const int tasbeehPresetTarget = 33;

  /// Free tasbeeh counting wraps the home gauge at this value
  /// (spec Part 2 line 71).
  static const int tasbeehGaugeWrap = 1000;

  /// Longest accepted tasbeeh text (spec Part 2 line 75).
  static const int tasbeehTextMax = 500;

  /// Longest accepted custom category name (spec Part 3).
  static const int customCategoryNameMax = 50;

  /// Categories that may hold reminders at once (spec Part 4); the
  /// combined morning/evening category counts once.
  static const int reminderCategoryMax = 5;
}
