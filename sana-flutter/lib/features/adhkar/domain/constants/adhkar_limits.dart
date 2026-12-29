/// Adhkar counting limits (spec Part 1 / unified counters plan): counts,
/// targets, and the daily goal are capped at 999,999 (6 digits), shared by
/// the reading and tasbeeh counters.
abstract final class AdhkarLimits {
  static const int countCap = 999999;

  /// Display symbol for open-ended (no target) counters.
  static const String counterInfinity = '∞';

  /// Separator between current and target in counter display.
  static const String counterSeparator = ' / ';

  /// Free tasbeeh counting wraps the home gauge at this value
  /// (spec Part 2 line 71).
  static const int tasbeehGaugeWrap = 1000;

  /// Longest accepted tasbeeh text (spec Part 2 line 75).
  static const int tasbeehTextMax = 500;

  /// Longest accepted custom category name (spec Part 3).
  static const int customCategoryNameMax = 50;

  /// Categories that may hold reminders at once (spec Part 4).
  static const int reminderCategoryMax = 5;
}
