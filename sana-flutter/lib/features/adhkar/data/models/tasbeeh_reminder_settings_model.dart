import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/features/adhkar/data/constants/tasbeeh_keys.dart';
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
    final minutes = json[TasbeehKeys.reminderMinutesField];
    return TasbeehReminderSettingsModel(
      enabled: json[TasbeehKeys.reminderEnabledField] == true,
      minutesOfDay: minutes is num
          ? minutes.toInt().clamp(0, AppConstants.minutesPerDay - 1).toInt()
          : TasbeehReminderSettings.defaultMinutesOfDay,
      manualOff: json[TasbeehKeys.reminderManualOffField] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    TasbeehKeys.reminderEnabledField: enabled,
    TasbeehKeys.reminderMinutesField: minutesOfDay,
    TasbeehKeys.reminderManualOffField: manualOff,
  };
}
