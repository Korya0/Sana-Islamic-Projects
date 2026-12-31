import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/data/models/azkar_category_model.dart';
import 'package:sana/features/adhkar/data/models/azkar_item_model.dart';
import 'package:sana/features/adhkar/data/models/reading_settings_model.dart';
import 'package:sana/features/adhkar/domain/constants/reading_settings_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';

void main() {
  group('AzkarCategoryModel.fromJson', () {
    test('parses id, title, group, and item ids', () {
      final model = AzkarCategoryModel.fromJson(const {
        'id': 'cat-001',
        'title': 'أذكار الصباح',
        'group': 'daily',
        'itemIds': ['hisn-001', 'hisn-002'],
      });

      expect(model.key, 'cat-001');
      expect(model.title, 'أذكار الصباح');
      expect(model.cardTitle, 'أذكار الصباح');
      expect(model.groupId, 'daily');
      expect(model.itemIds, ['hisn-001', 'hisn-002']);
    });
  });

  group('AzkarItemModel.fromJson', () {
    test('missing count defaults to one repetition', () {
      final model = AzkarItemModel.fromJson(const {
        'id': 'hisn-001',
        'text': 'ذكر',
      });

      expect(model.targetCount, 1);
      expect(model.id, 'hisn-001');
    });
  });

  group('ReadingSettingsModel.fromJson', () {
    test('parses stored values', () {
      final model = ReadingSettingsModel.fromJson(const {
        'fontSizeStep': 4,
        'hapticsEnabled': false,
        'volumeCountingEnabled': false,
      });

      expect(model.fontSizeStep, 4);
      expect(model.hapticsEnabled, isFalse);
      expect(model.volumeCountingEnabled, isFalse);
    });

    test('missing or mistyped fields fall back to defaults', () {
      final model = ReadingSettingsModel.fromJson(const {
        'hapticsEnabled': 'yes',
      });

      expect(model, const ReadingSettings.defaults());
    });

    test('out-of-range font steps are clamped', () {
      final high = ReadingSettingsModel.fromJson(const {'fontSizeStep': 99});
      final low = ReadingSettingsModel.fromJson(const {'fontSizeStep': -3});

      expect(high.fontSizeStep, ReadingSettingsLimits.fontSizeStepMax);
      expect(low.fontSizeStep, ReadingSettingsLimits.fontSizeStepMin);
    });

    test('toJson round-trips through fromJson', () {
      const settings = ReadingSettings(
        fontSizeStep: 0,
        hapticsEnabled: false,
        volumeCountingEnabled: true,
      );

      final restored = ReadingSettingsModel.fromJson(
        ReadingSettingsModel.fromEntity(settings).toJson(),
      );

      expect(restored, settings);
    });
  });
}
