import 'package:sana/core/theme/app_spacing.dart';

/// Shared reading settings (spec Parts 1 and 5), persisted locally.
///
/// The font-size step range and default live in [AppSpacing]
/// (`adhkarFontSizeStepMin/Max/Default`).
class ReadingSettings {
  const ReadingSettings({
    required this.fontSizeStep,
    required this.hapticsEnabled,
    required this.volumeCountingEnabled,
  }) : assert(
         fontSizeStep >= AppSpacing.adhkarFontSizeStepMin &&
             fontSizeStep <= AppSpacing.adhkarFontSizeStepMax,
         'fontSizeStep out of range',
       );

  const ReadingSettings.defaults()
    : fontSizeStep = AppSpacing.adhkarFontSizeStepDefault,
      hapticsEnabled = true,
      volumeCountingEnabled = true;

  /// Reader font-size preset index, within the [AppSpacing] step range.
  final int fontSizeStep;

  final bool hapticsEnabled;

  /// Hardware volume-button counting. Defaults to on (first open on
  /// Android); an explicit opt-out is kept across restarts.
  final bool volumeCountingEnabled;

  ReadingSettings copyWith({
    int? fontSizeStep,
    bool? hapticsEnabled,
    bool? volumeCountingEnabled,
  }) => ReadingSettings(
    fontSizeStep: fontSizeStep ?? this.fontSizeStep,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    volumeCountingEnabled: volumeCountingEnabled ?? this.volumeCountingEnabled,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReadingSettings &&
          other.fontSizeStep == fontSizeStep &&
          other.hapticsEnabled == hapticsEnabled &&
          other.volumeCountingEnabled == volumeCountingEnabled;

  @override
  int get hashCode =>
      Object.hash(fontSizeStep, hapticsEnabled, volumeCountingEnabled);

  @override
  String toString() =>
      'ReadingSettings(step: $fontSizeStep, haptics: $hapticsEnabled, '
      'volume: $volumeCountingEnabled)';
}
