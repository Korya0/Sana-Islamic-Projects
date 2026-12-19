import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/data/models/saved_tasbeeh_model.dart';
import 'package:sana/features/adhkar/data/models/tasbeeh_item_model.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';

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
      final model = TasbeehItemModel.fromJson({
        'id': 'x',
        'text': 4,
        'targetCount': 0,
        'count': AdhkarLimits.countCap + 1,
      });

      expect(model.id, 0);
      expect(model.text, isEmpty);
      expect(model.targetCount, isNull);
      expect(model.count, AdhkarLimits.countCap);
    });

    test('loads counts and targets above the old 9999 limit as stored', () {
      final model = TasbeehItemModel.fromJson({
        'id': 1,
        'text': 'ذكر',
        'targetCount': 50000,
        'count': 10000,
      });

      expect(model.targetCount, 50000);
      expect(model.count, 10000);
    });

    test('existing saved values within the old limit load unchanged', () {
      final model = TasbeehItemModel.fromJson(const {
        'id': 2,
        'text': 'سبحان الله',
        'targetCount': 33,
        'count': 9999,
      });

      expect(model.id, 2);
      expect(model.text, 'سبحان الله');
      expect(model.targetCount, 33);
      expect(model.count, 9999);
    });

    test('a count or target at the new cap loads as stored', () {
      final model = TasbeehItemModel.fromJson({
        'id': 1,
        'text': 'ذكر',
        'targetCount': AdhkarLimits.countCap,
        'count': AdhkarLimits.countCap,
      });

      expect(model.targetCount, AdhkarLimits.countCap);
      expect(model.count, AdhkarLimits.countCap);
    });

    test('a target above the cap is clamped', () {
      final model = TasbeehItemModel.fromJson({
        'id': 1,
        'text': 'ذكر',
        'targetCount': AdhkarLimits.countCap + 1,
      });

      expect(model.targetCount, AdhkarLimits.countCap);
    });

    test('a negative count clamps to zero', () {
      final model = TasbeehItemModel.fromJson(const {
        'id': 1,
        'text': 'ذكر',
        'count': -3,
      });

      expect(model.count, 0);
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

    test('missing progress fields load the defaults', () {
      final model = SavedTasbeehModel.fromJson(const {'items': []});

      expect(model.progress, const TasbeehProgress());
      expect(model.progress.lastCountedDate, isNull);
    });

    test('flat progress fields are parsed from the payload', () {
      final model = SavedTasbeehModel.fromJson(const {
        'todayCount': 12,
        'bestDayCount': 40,
        'streakDays': 3,
        'lastCountedDate': '2026-12-19',
        'lastPositiveDate': '2026-12-18',
      });

      expect(model.progress.todayCount, 12);
      expect(model.progress.bestDayCount, 40);
      expect(model.progress.streakDays, 3);
      expect(model.progress.lastCountedDate, '2026-12-19');
      expect(model.progress.lastPositiveDate, '2026-12-18');
    });

    test('old daily-goal and round fields are ignored', () {
      final model = SavedTasbeehModel.fromJson(const {
        'dailyGoal': 250,
        'roundCount': 12,
        'roundGoalReached': true,
        'todayCount': 4,
      });

      expect(model.progress.todayCount, 4);
      expect(model.progress.bestDayCount, 4);
      expect(model.progress.lastCountedDate, isNull);
    });

    test('corrupt progress values are clamped, never throwing', () {
      final model = SavedTasbeehModel.fromJson({
        'todayCount': AdhkarLimits.countCap + 1,
        'bestDayCount': 2,
        'streakDays': -4,
        'lastCountedDate': 7,
        'lastPositiveDate': '',
      });

      expect(model.progress.todayCount, AdhkarLimits.countCap);
      expect(model.progress.bestDayCount, AdhkarLimits.countCap);
      expect(model.progress.streakDays, 0);
      expect(model.progress.lastCountedDate, isNull);
      expect(model.progress.lastPositiveDate, isNull);
    });

    test('best day is never stored below today', () {
      final model = SavedTasbeehModel.fromJson(const {
        'todayCount': 9,
        'bestDayCount': 2,
      });

      expect(model.progress.todayCount, 9);
      expect(model.progress.bestDayCount, 9);
    });

    test('progress round-trips through toJson', () {
      const saved = SavedTasbeehModel(
        items: [TasbeehItem(id: 1, text: 'سبحان الله')],
        selectedId: 1,
        progress: TasbeehProgress(
          todayCount: 5,
          bestDayCount: 8,
          streakDays: 2,
          lastCountedDate: '2026-12-19',
          lastPositiveDate: '2026-12-18',
        ),
      );

      final restored = SavedTasbeehModel.fromJson(saved.toJson());

      expect(restored.progress, saved.progress);
      expect(restored.items, saved.items);
      expect(restored.selectedId, saved.selectedId);
    });
  });
}
