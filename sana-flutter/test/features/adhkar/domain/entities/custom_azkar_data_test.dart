import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';

const _category = AzkarCategory(
  key: 'custom_1',
  title: 'أذكار النوم',
  cardTitle: 'النوم',
);

const _firstItem = AzkarItem(id: '1', text: 'سبحان الله', targetCount: 33);
const _secondItem = AzkarItem(id: '2', text: 'الحمد لله', targetCount: 33);

void main() {
  group('CustomAzkarData', () {
    test('defaults to no custom categories and no built-in edits', () {
      const data = CustomAzkarData();

      expect(data.customCategories, isEmpty);
      expect(data.builtInEdits, isEmpty);
      expect(data.builtInEditFor('morning_evening'), isNull);
    });

    test('builtInEditFor returns the edit stored for the category key', () {
      const edit = BuiltInEdit(targetOverrides: {'1': 100});
      const data = CustomAzkarData(builtInEdits: {'morning_evening': edit});

      expect(data.builtInEditFor('morning_evening'), edit);
      expect(data.builtInEditFor('sleep'), isNull);
    });

    test('equality covers custom categories and built-in edits', () {
      const a = CustomAzkarData(
        customCategories: [
          CustomCategory(category: _category, items: [_firstItem]),
        ],
        builtInEdits: {
          'morning_evening': BuiltInEdit(targetOverrides: {'1': 100}),
        },
      );
      const b = CustomAzkarData(
        customCategories: [
          CustomCategory(category: _category, items: [_firstItem]),
        ],
        builtInEdits: {
          'morning_evening': BuiltInEdit(targetOverrides: {'1': 100}),
        },
      );
      const differentEdit = CustomAzkarData(
        customCategories: [
          CustomCategory(category: _category, items: [_firstItem]),
        ],
        builtInEdits: {
          'morning_evening': BuiltInEdit(targetOverrides: {'1': 50}),
        },
      );
      const differentCategory = CustomAzkarData(
        customCategories: [
          CustomCategory(category: _category, items: [_secondItem]),
        ],
        builtInEdits: {
          'morning_evening': BuiltInEdit(targetOverrides: {'1': 100}),
        },
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(differentEdit));
      expect(a, isNot(differentCategory));
    });
  });

  group('CustomCategory', () {
    test('equality covers the category and the items in order', () {
      const a = CustomCategory(
        category: _category,
        items: [_firstItem, _secondItem],
      );
      const b = CustomCategory(
        category: _category,
        items: [_firstItem, _secondItem],
      );
      const reordered = CustomCategory(
        category: _category,
        items: [_secondItem, _firstItem],
      );
      const differentCategory = CustomCategory(
        category: AzkarCategory(
          key: 'custom_2',
          title: 'أذكار النوم',
          cardTitle: 'النوم',
        ),
        items: [_firstItem, _secondItem],
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(reordered));
      expect(a, isNot(differentCategory));
    });
  });

  group('BuiltInEdit', () {
    test('defaults are empty and unmodified', () {
      const edit = BuiltInEdit();

      expect(edit.targetOverrides, isEmpty);
      expect(edit.addedItems, isEmpty);
      expect(edit.orderedIds, isNull);
      expect(edit.isModified, isFalse);
    });

    test('isModified truth table', () {
      expect(const BuiltInEdit().isModified, isFalse);
      expect(const BuiltInEdit(targetOverrides: {'1': 100}).isModified, isTrue);
      expect(const BuiltInEdit(addedItems: [_firstItem]).isModified, isTrue);
      expect(const BuiltInEdit(orderedIds: ['1', '2']).isModified, isTrue);
      expect(const BuiltInEdit(orderedIds: []).isModified, isTrue);
      expect(
        const BuiltInEdit(
          targetOverrides: {'1': 100},
          addedItems: [_firstItem],
          orderedIds: ['1'],
        ).isModified,
        isTrue,
      );
    });

    test('equality covers overrides, added items, and ordered ids', () {
      const a = BuiltInEdit(
        targetOverrides: {'1': 100, '2': 33},
        addedItems: [_firstItem],
        orderedIds: ['1', '2'],
      );
      const b = BuiltInEdit(
        targetOverrides: {'2': 33, '1': 100},
        addedItems: [_firstItem],
        orderedIds: ['1', '2'],
      );
      const differentOverride = BuiltInEdit(
        targetOverrides: {'1': 50, '2': 33},
        addedItems: [_firstItem],
        orderedIds: ['1', '2'],
      );
      const differentOrder = BuiltInEdit(
        targetOverrides: {'1': 100, '2': 33},
        addedItems: [_firstItem],
        orderedIds: ['2', '1'],
      );
      const noOrder = BuiltInEdit(
        targetOverrides: {'1': 100, '2': 33},
        addedItems: [_firstItem],
      );
      const differentAdded = BuiltInEdit(
        targetOverrides: {'1': 100, '2': 33},
        addedItems: [_secondItem],
        orderedIds: ['1', '2'],
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(differentOverride));
      expect(a, isNot(differentOrder));
      expect(a, isNot(noOrder));
      expect(a, isNot(differentAdded));
    });
  });
}
