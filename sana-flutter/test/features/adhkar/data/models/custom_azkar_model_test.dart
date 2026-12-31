import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/data/models/custom_azkar_model.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';

void main() {
  group('CustomAzkarDataModel', () {
    test('fromJson parses the full payload', () {
      final model = CustomAzkarDataModel.fromJson(const {
        'customCategories': [
          {
            'key': 'custom_1',
            'title': 'أذكار الصباح',
            'items': [
              {'id': 1, 'text': 'سبحان الله', 'targetCount': 33},
              {'id': 'custom-2', 'text': 'الحمد لله', 'targetCount': 7},
            ],
          },
        ],
        'builtInEdits': {
          'cat-001': {
            'targetOverrides': {'hisn-003': 100},
            'addedItems': [
              {'id': 900, 'text': 'الله أكبر', 'targetCount': 5},
            ],
            'orderedIds': ['hisn-003', 900, 'hisn-001'],
          },
        },
      });

      expect(model.customCategories, hasLength(1));
      final custom = model.customCategories.single;
      expect(
        custom.category,
        const AzkarCategory(
          key: 'custom_1',
          title: 'أذكار الصباح',
          cardTitle: 'أذكار الصباح',
          kind: AzkarCategoryKind.custom,
        ),
      );
      expect(custom.items, hasLength(2));
      expect(custom.items.first.id, '1');
      expect(custom.items.first.text, 'سبحان الله');
      expect(custom.items.last.id, 'custom-2');
      expect(custom.items.last.targetCount, 7);

      final edit = model.builtInEdits['cat-001'];
      expect(edit, isNotNull);
      expect(edit!.targetOverrides, {'hisn-003': 100});
      expect(edit.addedItems.single.id, '900');
      expect(edit.addedItems.single.text, 'الله أكبر');
      expect(edit.orderedIds, ['hisn-003', '900', 'hisn-001']);
    });

    test('corrupt whole shapes fall back to empty defaults', () {
      final wrongTypes = CustomAzkarDataModel.fromJson(const {
        'customCategories': 'nope',
        'builtInEdits': 42,
      });
      expect(wrongTypes.customCategories, isEmpty);
      expect(wrongTypes.builtInEdits, isEmpty);

      final empty = CustomAzkarDataModel.fromJson(const {});
      expect(empty, const CustomAzkarData());
    });

    test('categories without a usable key or title are skipped', () {
      final model = CustomAzkarDataModel.fromJson(const {
        'customCategories': [
          {'title': 'بلا مفتاح', 'items': []},
          {'key': '', 'title': 'مفتاح فارغ', 'items': []},
          {'key': 7, 'title': 'مفتاح رقمي', 'items': []},
          {'key': 'custom_2', 'items': []},
          {'key': 'custom_3', 'title': '', 'items': []},
          {'key': 'custom_4', 'title': '   ', 'items': []},
          {'key': 'custom_5', 'title': 9, 'items': []},
          'not a map',
          {
            'key': 'custom_1',
            'title': 'صالحة',
            'items': [
              {'id': 1, 'text': 'سبحان الله', 'targetCount': 3},
            ],
          },
        ],
      });

      expect(model.customCategories.map((c) => c.category.key), ['custom_1']);
      expect(model.customCategories.single.category.cardTitle, 'صالحة');
    });

    test('items without a usable id or non-empty text are skipped', () {
      final model = CustomAzkarDataModel.fromJson(const {
        'customCategories': [
          {
            'key': 'custom_1',
            'title': 'أذكار',
            'items': [
              {'id': 1, 'text': 'سبحان الله', 'targetCount': 3},
              {'id': 'hisn-001', 'text': 'ذكر', 'targetCount': 3},
              {'text': 'بلا معرّف', 'targetCount': 3},
              {'id': 0, 'text': 'صفر', 'targetCount': 3},
              {'id': -1, 'text': 'سالب', 'targetCount': 3},
              {'id': '   ', 'text': 'معرّف فارغ', 'targetCount': 3},
              {'id': 2, 'text': '', 'targetCount': 3},
              {'id': 3, 'text': '   ', 'targetCount': 3},
              {'id': 4, 'text': 5, 'targetCount': 3},
              'not a map',
              {'id': 5, 'text': 'الحمد لله', 'targetCount': 3},
            ],
          },
        ],
        'builtInEdits': {
          'cat-001': {
            'addedItems': [
              {'id': 900, 'text': 'الله أكبر', 'targetCount': 5},
              {'id': 0, 'text': 'صفر', 'targetCount': 5},
              {'id': 901, 'text': '', 'targetCount': 5},
            ],
          },
        },
      });

      expect(model.customCategories.single.items.map((item) => item.id), [
        '1',
        'hisn-001',
        '5',
      ]);
      expect(model.builtInEdits['cat-001']!.addedItems.map((item) => item.id), [
        '900',
      ]);
    });

    test('item target counts are defaulted and clamped at the shared cap', () {
      final model = CustomAzkarDataModel.fromJson({
        'customCategories': [
          {
            'key': 'custom_1',
            'title': 'أذكار',
            'items': [
              {'id': 1, 'text': 'أول'},
              {'id': 2, 'text': 'ثاني', 'targetCount': 'x'},
              {'id': 3, 'text': 'ثالث', 'targetCount': 0},
              {'id': 4, 'text': 'رابع', 'targetCount': -5},
              {'id': 5, 'text': 'خامس', 'targetCount': 50000},
              {'id': 6, 'text': 'سادس', 'targetCount': 2.9, 'description': 4},
              {
                'id': 7,
                'text': 'سابع',
                'targetCount': AdhkarLimits.countCap + 1,
              },
            ],
          },
        ],
      });

      final items = model.customCategories.single.items;
      expect(items.map((item) => item.targetCount), [
        1,
        1,
        1,
        1,
        50000,
        2,
        AdhkarLimits.countCap,
      ]);
    });

    test('existing item values within the old limit load unchanged', () {
      final model = CustomAzkarDataModel.fromJson(const {
        'customCategories': [
          {
            'key': 'custom_1',
            'title': 'أذكار',
            'items': [
              {'id': 1, 'text': 'أول', 'targetCount': 33},
              {'id': 2, 'text': 'ثاني', 'targetCount': 9999},
            ],
          },
        ],
      });

      expect(
        model.customCategories.single.items.map((item) => item.targetCount),
        [33, 9999],
      );
    });

    test('target overrides parse, skip invalid, and clamp', () {
      final model = CustomAzkarDataModel.fromJson({
        'builtInEdits': {
          'cat-001': {
            'targetOverrides': {
              'hisn-003': 33,
              'x': 10,
              '4': 0,
              '5': -2,
              '6': 20000,
              '7': '9',
              '8': 2.9,
              '9': true,
              '10': AdhkarLimits.countCap + 1,
            },
          },
          'cat-002': 'not a map',
          '': {
            'targetOverrides': {'1': 5},
          },
        },
      });

      expect(model.builtInEdits['cat-001']!.targetOverrides, {
        'hisn-003': 33,
        'x': 10,
        '6': 20000,
        '8': 2,
        '10': AdhkarLimits.countCap,
      });
      expect(model.builtInEdits.containsKey('cat-002'), isFalse);
      expect(model.builtInEdits.containsKey(''), isFalse);
    });

    test('orderedIds maps string and numeric lists and falls back to null', () {
      CustomAzkarDataModel parse(Object? ordered) {
        final edit = <String, dynamic>{};
        if (ordered != null) edit['orderedIds'] = ordered;
        return CustomAzkarDataModel.fromJson({
          'builtInEdits': {'cat-001': edit},
        });
      }

      expect(parse(null).builtInEdits['cat-001']!.orderedIds, isNull);
      expect(parse('nope').builtInEdits['cat-001']!.orderedIds, isNull);
      expect(
        parse(const ['hisn-001', 2.0, 3]).builtInEdits['cat-001']!.orderedIds,
        ['hisn-001', '3'],
      );
      expect(
        parse(const [1, 'x', 'hisn-002']).builtInEdits['cat-001']!.orderedIds,
        ['1', 'x', 'hisn-002'],
      );
    });

    test('toJson uses the persisted shape and round-trips', () {
      const data = CustomAzkarData(
        customCategories: [
          CustomCategory(
            category: AzkarCategory(
              key: 'custom_1',
              title: 'أذكار الصباح',
              cardTitle: 'أذكار الصباح',
              kind: AzkarCategoryKind.custom,
            ),
            items: [
              AzkarItem(id: '1', text: 'سبحان الله', targetCount: 33),
              AzkarItem(id: '2', text: 'الحمد لله', targetCount: 7),
            ],
          ),
        ],
        builtInEdits: {
          'cat-001': BuiltInEdit(
            targetOverrides: {'hisn-003': 100},
            addedItems: [
              AzkarItem(id: '900', text: 'الله أكبر', targetCount: 5),
            ],
            orderedIds: ['hisn-003', '900', 'hisn-001'],
          ),
          'cat-002': BuiltInEdit(targetOverrides: {'hisn-001': 2}),
        },
      );

      final json = CustomAzkarDataModel.fromEntity(data).toJson();

      final categories = json['customCategories'] as List;
      final category = categories.single as Map;
      expect(category['key'], 'custom_1');
      expect(category['title'], 'أذكار الصباح');
      final items = category['items'] as List;
      expect((items.first as Map)['targetCount'], 33);
      expect((items.first as Map)['text'], 'سبحان الله');
      expect((items.first as Map)['id'], '1');
      expect((items.last as Map).containsKey('id'), isTrue);

      final edits = json['builtInEdits'] as Map;
      final morning = edits['cat-001'] as Map;
      expect(morning['targetOverrides'], {'hisn-003': 100});
      expect(morning['orderedIds'], ['hisn-003', '900', 'hisn-001']);
      final afterPrayer = edits['cat-002'] as Map;
      expect(afterPrayer.containsKey('orderedIds'), isFalse);

      final restored = CustomAzkarDataModel.fromJson(json);
      expect(restored, data);
    });
  });
}
