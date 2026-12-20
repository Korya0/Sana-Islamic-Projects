import 'package:sana/features/adhkar/data/constants/reading_settings_keys.dart';
import 'package:sana/features/adhkar/data/models/json_parse_helpers.dart';
import 'package:sana/features/adhkar/domain/constants/reading_settings_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';

/// Manual JSON mapping for the persisted [ReadingSettings].
///
/// Decoding is tolerant by design (spec Part 5): missing or mistyped
/// fields fall back to defaults and an out-of-range font step is clamped,
/// so a partly corrupted payload still yields usable settings.
class ReadingSettingsModel extends ReadingSettings {
  const ReadingSettingsModel({
    required super.fontSizeStep,
    required super.hapticsEnabled,
    required super.volumeCountingEnabled,
    super.countCooldownEnabled,
  });

  factory ReadingSettingsModel.fromEntity(ReadingSettings settings) {
    return ReadingSettingsModel(
      fontSizeStep: settings.fontSizeStep,
      hapticsEnabled: settings.hapticsEnabled,
      volumeCountingEnabled: settings.volumeCountingEnabled,
      countCooldownEnabled: settings.countCooldownEnabled,
    );
  }

  factory ReadingSettingsModel.fromJson(Map<String, dynamic> json) {
    const defaults = ReadingSettings.defaults();
    final step = json[ReadingSettingsKeys.fontSizeStepField];
    final haptics = json[ReadingSettingsKeys.hapticsEnabledField];
    final volume = json[ReadingSettingsKeys.volumeCountingEnabledField];
    final cooldown = json[ReadingSettingsKeys.countCooldownEnabledField];
    return ReadingSettingsModel(
      fontSizeStep:
          intOrNull(step)?.clamp(
            ReadingSettingsLimits.fontSizeStepMin,
            ReadingSettingsLimits.fontSizeStepMax,
          ) ??
          defaults.fontSizeStep,
      hapticsEnabled: boolOrDefault(haptics, defaults.hapticsEnabled),
      volumeCountingEnabled: boolOrDefault(
        volume,
        defaults.volumeCountingEnabled,
      ),
      countCooldownEnabled: boolOrDefault(
        cooldown,
        defaults.countCooldownEnabled,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    ReadingSettingsKeys.fontSizeStepField: fontSizeStep,
    ReadingSettingsKeys.hapticsEnabledField: hapticsEnabled,
    ReadingSettingsKeys.volumeCountingEnabledField: volumeCountingEnabled,
    ReadingSettingsKeys.countCooldownEnabledField: countCooldownEnabled,
  };
}
