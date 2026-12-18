/// Weekday ordering and rules for reminders (spec Part 4, line 111: the
/// chips read Saturday-first while [DateTime] keeps Monday-first values).
abstract final class AdhkarWeekdays {
  /// Display order: Saturday, Sunday, Monday, Tuesday, Wednesday,
  /// Thursday, Friday ([DateTime.weekday] values).
  static const List<int> saturdayFirst = [
    DateTime.saturday,
    DateTime.sunday,
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
  ];

  /// Every [DateTime.weekday] value, all selected by default.
  static const Set<int> all = {
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
    DateTime.sunday,
  };

  static bool isValid(int weekday) =>
      weekday >= DateTime.monday && weekday <= DateTime.sunday;
}
