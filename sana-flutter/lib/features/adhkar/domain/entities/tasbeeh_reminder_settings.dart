import 'package:sana/core/constants/app_constants.dart';

/// Tasbih daily-reminder preferences (spec Part 5): off by default, 12:00
/// until changed, and a manual-off flag so a granted permission cannot turn
/// back on a reminder the user deliberately closed.
class TasbeehReminderSettings {
  const TasbeehReminderSettings({
    this.enabled = false,
    this.minutesOfDay = defaultMinutesOfDay,
    this.manualOff = false,
  }) : assert(minutesOfDay >= 0 && minutesOfDay < AppConstants.minutesPerDay);

  static const int defaultMinutesOfDay = 12 * AppConstants.minutesPerHour;

  final bool enabled;

  /// Minutes since local midnight, 0..1439.
  final int minutesOfDay;

  /// True only when the user turned the switch off; auto-enable skips it.
  final bool manualOff;

  TasbeehReminderSettings copyWith({
    bool? enabled,
    int? minutesOfDay,
    bool? manualOff,
  }) => TasbeehReminderSettings(
    enabled: enabled ?? this.enabled,
    minutesOfDay: minutesOfDay ?? this.minutesOfDay,
    manualOff: manualOff ?? this.manualOff,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TasbeehReminderSettings &&
          other.enabled == enabled &&
          other.minutesOfDay == minutesOfDay &&
          other.manualOff == manualOff;

  @override
  int get hashCode => Object.hash(enabled, minutesOfDay, manualOff);

  @override
  String toString() =>
      'TasbeehReminderSettings(enabled: $enabled, '
      'minutes: $minutesOfDay, manualOff: $manualOff)';
}
