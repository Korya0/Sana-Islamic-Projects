import 'package:sana/features/adhkar/domain/constants/reading_settings_limits.dart';

/// Shared reading settings (spec Parts 1 and 5), persisted locally.
///
/// The font-size step range and default live in [ReadingSettingsLimits].
class ReadingSettings {
  const ReadingSettings({
    required this.fontSizeStep,
    required this.hapticsEnabled,
    required this.volumeCountingEnabled,
    this.countCooldownEnabled = false,
  }) : assert(
         fontSizeStep >= ReadingSettingsLimits.fontSizeStepMin &&
             fontSizeStep <= ReadingSettingsLimits.fontSizeStepMax,
         'fontSizeStep out of range',
       );

  const ReadingSettings.defaults()
    : fontSizeStep = ReadingSettingsLimits.fontSizeStepDefault,
      hapticsEnabled = true,
      volumeCountingEnabled = false,
      countCooldownEnabled = false;

  /// Reader font-size preset index, within the [AppSpacing] step range.
  final int fontSizeStep;

  final bool hapticsEnabled;

  /// Hardware volume-button counting. Off by default; the user turns it on
  /// and that choice is kept across restarts.
  final bool volumeCountingEnabled;

  /// Adaptive anti-spam gap between counts, scaled by the dhikr's letters.
  /// Off by default; the simple shared minimum applies until the user turns
  /// it on.
  final bool countCooldownEnabled;

  ReadingSettings copyWith({
    int? fontSizeStep,
    bool? hapticsEnabled,
    bool? volumeCountingEnabled,
    bool? countCooldownEnabled,
  }) => ReadingSettings(
    fontSizeStep: fontSizeStep ?? this.fontSizeStep,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    volumeCountingEnabled: volumeCountingEnabled ?? this.volumeCountingEnabled,
    countCooldownEnabled: countCooldownEnabled ?? this.countCooldownEnabled,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReadingSettings &&
          other.fontSizeStep == fontSizeStep &&
          other.hapticsEnabled == hapticsEnabled &&
          other.volumeCountingEnabled == volumeCountingEnabled &&
          other.countCooldownEnabled == countCooldownEnabled;

  @override
  int get hashCode => Object.hash(
    fontSizeStep,
    hapticsEnabled,
    volumeCountingEnabled,
    countCooldownEnabled,
  );

  @override
  String toString() =>
      'ReadingSettings(step: $fontSizeStep, haptics: $hapticsEnabled, '
      'volume: $volumeCountingEnabled, cooldown: $countCooldownEnabled)';
}
