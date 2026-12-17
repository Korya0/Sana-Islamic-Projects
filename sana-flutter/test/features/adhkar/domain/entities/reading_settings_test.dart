import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/constants/reading_settings_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';

void main() {
  test('defaults: middle font step, haptics on, volume counting off', () {
    const settings = ReadingSettings.defaults();

    expect(settings.fontSizeStep, ReadingSettingsLimits.fontSizeStepDefault);
    expect(settings.hapticsEnabled, isTrue);
    expect(settings.volumeCountingEnabled, isFalse);
  });

  test('copyWith changes only the given fields', () {
    const settings = ReadingSettings.defaults();

    final changed = settings.copyWith(
      fontSizeStep: ReadingSettingsLimits.fontSizeStepMax,
      volumeCountingEnabled: false,
    );

    expect(changed.fontSizeStep, ReadingSettingsLimits.fontSizeStepMax);
    expect(changed.hapticsEnabled, isTrue);
    expect(changed.volumeCountingEnabled, isFalse);
  });

  test('equality and hashCode cover all fields', () {
    const a = ReadingSettings(
      fontSizeStep: 1,
      hapticsEnabled: false,
      volumeCountingEnabled: true,
    );
    const b = ReadingSettings(
      fontSizeStep: 1,
      hapticsEnabled: false,
      volumeCountingEnabled: true,
    );
    const c = ReadingSettings(
      fontSizeStep: 2,
      hapticsEnabled: false,
      volumeCountingEnabled: true,
    );

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(c));
  });
}
