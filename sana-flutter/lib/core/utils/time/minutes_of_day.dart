import 'package:sana/core/constants/app_constants.dart';

/// Conversions for minutes-since-midnight values (0..1439), the persisted
/// shape of reminder times.
abstract final class MinutesOfDay {
  static int hour(int minutes) => minutes ~/ AppConstants.minutesPerHour;

  static int minute(int minutes) => minutes % AppConstants.minutesPerHour;

  static int of(int hour, int minute) =>
      hour * AppConstants.minutesPerHour + minute;
}
