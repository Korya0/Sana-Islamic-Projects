import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/features/adhkar/domain/constants/tasbeeh_notification.dart';

/// When the next tasbih follow-up should be armed, or null when it must stay
/// cancelled (the app was opened after the first reminder, or the follow-up
/// would fall on the next day).
///
/// * Before today's main reminder: arm today's +2h follow-up when it is still
///   the same day.
/// * Between the main reminder and its follow-up: cancel (the app was just
///   opened, which is exactly what the follow-up should skip).
/// * After the follow-up window: arm tomorrow's +2h follow-up when it is still
///   the same day.
DateTime? nextTasbeehFollowUp(DateTime now, int minutesOfDay) {
  final hour = minutesOfDay ~/ AppConstants.minutesPerHour;
  final minute = minutesOfDay % AppConstants.minutesPerHour;
  final mainToday = DateTime(now.year, now.month, now.day, hour, minute);
  final followToday = _sameDayFollowUp(mainToday);
  if (now.isBefore(mainToday)) return followToday;
  if (!now.isBefore(
    mainToday.add(const Duration(hours: TasbeehNotification.followUpHours)),
  )) {
    return _sameDayFollowUp(
      DateTime(now.year, now.month, now.day + 1, hour, minute),
    );
  }
  return null;
}

/// Whether [now] is after today's main reminder but before its follow-up:
/// exactly the window where opening the app must cancel that day's follow-up.
bool isTasbeehFollowUpWindow(DateTime now, int minutesOfDay) {
  final hour = minutesOfDay ~/ AppConstants.minutesPerHour;
  final minute = minutesOfDay % AppConstants.minutesPerHour;
  final main = DateTime(now.year, now.month, now.day, hour, minute);
  final follow = main.add(
    const Duration(hours: TasbeehNotification.followUpHours),
  );
  return !now.isBefore(main) && now.isBefore(follow);
}

/// [main] plus the follow-up delay, or null when it crosses into another day
/// (spec Part 5 line 80 skips a follow-up outside the same day).
DateTime? _sameDayFollowUp(DateTime main) {
  final follow = main.add(
    const Duration(hours: TasbeehNotification.followUpHours),
  );
  final sameDay =
      follow.year == main.year &&
      follow.month == main.month &&
      follow.day == main.day;
  return sameDay ? follow : null;
}
