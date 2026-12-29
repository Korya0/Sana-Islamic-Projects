import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/data/constants/azkar_category_keys.dart';
import 'package:sana/features/adhkar/data/models/azkar_category_model.dart';
import 'package:sana/features/adhkar/data/models/azkar_item_model.dart';
import 'package:sana/features/adhkar/data/models/reading_settings_model.dart';
import 'package:sana/features/adhkar/domain/constants/reading_settings_limits.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';

void main() {
  group('AzkarCategoryModel.fromJson', () {
    test('parses key, title, and card_title', () {
      final model = AzkarCategoryModel.fromJson(const {
        'key': 'morning_evening',
        'title': 'Ø£Ø°ÙƒØ§Ø± Ø§Ù„ØµØ¨Ø§Ø­ ÙˆØ§Ù„Ù…Ø³Ø§Ø¡',
        'card_title': 'Ø§Ù„ØµØ¨Ø§Ø­ ÙˆØ§Ù„Ù…Ø³Ø§Ø¡',
      });

      expect(model.key, 'morning_evening');
      expect(model.title, 'Ø£Ø°ÙƒØ§Ø± Ø§Ù„ØµØ¨Ø§Ø­ ÙˆØ§Ù„Ù…Ø³Ø§Ø¡');
      expect(model.cardTitle, 'Ø§Ù„ØµØ¨Ø§Ø­ ÙˆØ§Ù„Ù…Ø³Ø§Ø¡');
      expect(
        model.toJson()[AzkarCategoryKeys.cardTitleField],
        'Ø§Ù„ØµØ¨Ø§Ø­ ÙˆØ§Ù„Ù…Ø³Ø§Ø¡',
      );
    });
  });

  group('AzkarItemModel.fromJson', () {
    test('items without a description stay plain', () {
      final model = AzkarItemModel.fromJson(const {
        'id': 33,
        'text': 'Ø°ÙƒØ±',
        'count': 3,
      });

      expect(model.description, isNull);
    });

    test('missing count defaults to one repetition', () {
      final model = AzkarItemModel.fromJson(const {'id': 5, 'text': 'Ø°ÙƒØ±'});

      expect(model.targetCount, 1);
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
