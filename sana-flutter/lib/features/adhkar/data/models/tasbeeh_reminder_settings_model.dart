import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/features/adhkar/data/constants/tasbeeh_keys.dart';
import 'package:sana/features/adhkar/data/models/json_parse_helpers.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';

/// Tolerant JSON mapping for [TasbeehReminderSettings]: missing or corrupt
/// values fall back to off at 12:00 without failing the read.
class TasbeehReminderSettingsModel extends TasbeehReminderSettings {
  const TasbeehReminderSettingsModel({
    super.enabled,
    super.minutesOfDay,
    super.manualOff,
  });

  factory TasbeehReminderSettingsModel.fromEntity(
    TasbeehReminderSettings settings,
  ) => TasbeehReminderSettingsModel(
    enabled: settings.enabled,
    minutesOfDay: settings.minutesOfDay,
    manualOff: settings.manualOff,
  );

  factory TasbeehReminderSettingsModel.fromJson(Map<String, dynamic> json) {
    return TasbeehReminderSettingsModel(
      enabled: boolOrDefault(json[TasbeehKeys.reminderEnabledField], false),
      minutesOfDay:
          intOrNull(json[TasbeehKeys.reminderMinutesField])
              ?.clamp(0, AppConstants.minutesPerDay - 1) ??
          TasbeehReminderSettings.defaultMinutesOfDay,
      manualOff: boolOrDefault(json[TasbeehKeys.reminderManualOffField], false),
    );
  }

  Map<String, dynamic> toJson() => {
    TasbeehKeys.reminderEnabledField: enabled,
    TasbeehKeys.reminderMinutesField: minutesOfDay,
    TasbeehKeys.reminderManualOffField: manualOff,
  };
}
