import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/data/models/saved_tasbeeh_model.dart';
import 'package:sana/features/adhkar/data/models/tasbeeh_item_model.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';

void main() {
  group('TasbeehItemModel', () {
    test('fromJson parses id, text, target, and count', () {
      final model = TasbeehItemModel.fromJson(const {
        'id': 3,
        'text': 'سبحان الله',
        'targetCount': 33,
        'count': 5,
      });

      expect(model.id, 3);
      expect(model.text, 'سبحان الله');
      expect(model.targetCount, 33);
      expect(model.count, 5);
    });

    test('missing or invalid fields fall back safely', () {
      final model = TasbeehItemModel.fromJson(const {
        'id': 'x',
        'text': 4,
        'targetCount': 0,
        'count': 99999,
      });

      expect(model.id, 0);
      expect(model.text, isEmpty);
      expect(model.targetCount, isNull);
      expect(model.count, AdhkarLimits.countCap);
    });

    test('a target above the cap is clamped', () {
      final model = TasbeehItemModel.fromJson(const {
        'id': 1,
        'text': 'ذكر',
        'targetCount': 50000,
      });

      expect(model.targetCount, AdhkarLimits.countCap);
    });

    test('toJson round-trips through fromJson', () {
      const item = TasbeehItem(
        id: 1,
        text: 'الحمد لله',
        targetCount: 7,
        count: 2,
      );

      final restored = TasbeehItemModel.fromJson(
        TasbeehItemModel.fromEntity(item).toJson(),
      );

      expect(restored, item);
    });
  });

  group('SavedTasbeehModel', () {
    test('fromJson parses the items and the selected id', () {
      final model = SavedTasbeehModel.fromJson(const {
        'items': [
          {'id': 1, 'text': 'سبحان الله', 'count': 3},
          {'id': 2, 'text': 'الحمد لله', 'targetCount': 33},
        ],
        'selectedId': 2,
      });

      expect(model.items, hasLength(2));
      expect(model.selectedId, 2);
      expect(model.selected?.targetCount, 33);
    });

    test('corrupt shapes fall back to an empty selection', () {
      final model = SavedTasbeehModel.fromJson(const {
        'items': 'nope',
        'selectedId': 'x',
      });

      expect(model.items, isEmpty);
      expect(model.selectedId, isNull);
    });

    test('entries without a positive id or text are skipped', () {
      final model = SavedTasbeehModel.fromJson(const {
        'items': [
          {'id': 1, 'text': 'سبحان الله'},
          {'text': 'بلا معرّف'},
          {'id': 0, 'text': 'صفر'},
          {'id': 2, 'text': ''},
          {'id': 3, 'text': 'الحمد لله'},
          {'id': 'x', 'text': 'ذكر'},
        ],
        'selectedId': 2,
      });

      expect(model.items.map((item) => item.id), [1, 3]);
      expect(model.selected, isNull);
    });

    test('toJson round-trips through fromJson', () {
      final saved = SavedTasbeehModel.fromJson(const {
        'items': [
          {'id': 1, 'text': 'سبحان الله', 'count': 3},
        ],
        'selectedId': 1,
      });

      final restored = SavedTasbeehModel.fromJson(
        SavedTasbeehModel.fromEntity(saved).toJson(),
      );

      expect(restored.items, saved.items);
      expect(restored.selectedId, saved.selectedId);
    });
  });
}
