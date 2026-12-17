import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_weekdays.dart';

/// Form rules for reminders (spec Part 4, line 111): a time and at least
/// one weekday before Save can be enabled.
abstract final class RemindersValidators {
  static const int minutesPerDay = AppConstants.minutesPerDay;

  static bool isValidTime(int minutesOfDay) =>
      minutesOfDay >= 0 && minutesOfDay < minutesPerDay;

  static bool isValidWeekdays(Set<int> weekdays) =>
      weekdays.isNotEmpty && weekdays.every(AdhkarWeekdays.isValid);

  /// A schedule is valid when the time is chosen and at least one
  /// weekday is selected.
  static bool validSchedule({
    required int? minutesOfDay,
    required Set<int> weekdays,
  }) =>
      minutesOfDay != null &&
      isValidTime(minutesOfDay) &&
      isValidWeekdays(weekdays);
}
