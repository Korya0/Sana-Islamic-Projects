import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/features/adhkar/data/models/tasbeeh_reminder_settings_model.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';

void main() {
  group('TasbeehReminderSettingsModel', () {
    test('missing fields fall back to off at 12:00', () {
      final model = TasbeehReminderSettingsModel.fromJson(const {});

      expect(model.enabled, isFalse);
      expect(model.minutesOfDay, TasbeehReminderSettings.defaultMinutesOfDay);
      expect(model.manualOff, isFalse);
    });

    test('parses the saved fields', () {
      final model = TasbeehReminderSettingsModel.fromJson(const {
        'enabled': true,
        'minutesOfDay': 375,
        'manualOff': true,
      });

      expect(model.enabled, isTrue);
      expect(model.minutesOfDay, 375);
      expect(model.manualOff, isTrue);
    });

    test('clamps corrupt minutes and ignores non-bool flags', () {
      final high = TasbeehReminderSettingsModel.fromJson({
        'minutesOfDay': AppConstants.minutesPerDay + 10,
        'enabled': 'yes',
      });
      expect(high.minutesOfDay, AppConstants.minutesPerDay - 1);
      expect(high.enabled, isFalse);

      final low = TasbeehReminderSettingsModel.fromJson(const {
        'minutesOfDay': -5,
      });
      expect(low.minutesOfDay, 0);
    });

    test('round-trips through toJson', () {
      const settings = TasbeehReminderSettings(
        enabled: true,
        minutesOfDay: 540,
        manualOff: true,
      );

      final restored = TasbeehReminderSettingsModel.fromJson(
        TasbeehReminderSettingsModel.fromEntity(settings).toJson(),
      );

      expect(restored, settings);
    });
  });
}
