import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_cubit.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_state.dart';

import '../../../../helpers/fake_adhkar_repository.dart';
import '../../../../helpers/fake_custom_azkar_repository.dart';

void main() {
  const bundled = AzkarCategory(
    key: 'sleep',
    title: 'أذكار النوم',
    cardTitle: 'النوم',
  );
  const other = AzkarCategory(
    key: 'wake',
    title: 'أذكار الاستيقاظ',
    cardTitle: 'الاستيقاظ',
  );
  const bundledItems = [
    AzkarItem(id: 1, text: 'ذكر أول', targetCount: 3),
    AzkarItem(id: 2, text: 'ذكر ثانٍ', targetCount: 5),
  ];
  const customData = CustomAzkarData(
    customCategories: [
      CustomCategory(
        category: AzkarCategory(
          key: 'custom_1',
          title: 'أذكاري',
          cardTitle: 'أذكاري',
        ),
        items: [AzkarItem(id: 1, text: 'ذكر خاص', targetCount: 4)],
      ),
    ],
  );

  late FakeCustomAzkarRepository customRepository;
  late FakeAdhkarRepository adhkarRepository;

  setUp(() {
    customRepository = FakeCustomAzkarRepository();
    adhkarRepository = FakeAdhkarRepository(
      categories: const [bundled, other],
      itemsByKey: const {'sleep': bundledItems},
    );
  });

  CategoryEditorCubit makeCubit() => CategoryEditorCubit(
    adhkarRepository: adhkarRepository,
    customRepository: customRepository,
  );

  Future<CategoryEditorReady> loadEditor(
    CategoryEditorCubit cubit, {
    String? categoryKey,
  }) async {
    await cubit.load(categoryKey: categoryKey);
    return cubit.state as CategoryEditorReady;
  }

  group('create mode', () {
    test('starts empty and cannot save', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);

      final state = await loadEditor(cubit);

      expect(state.mode, CategoryEditorMode.create);
      expect(state.name, isEmpty);
      expect(state.items, isEmpty);
      expect(state.canSave, isFalse);
    });

    test('needs a valid name and at least one valid item', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit);

      cubit.updateName('أذكاري');
      expect(cubit.state.asReady.canSave, isFalse);

      cubit.addItem(const AzkarItem(id: 0, text: 'ذكر خاص', targetCount: 4));
      expect(cubit.state.asReady.canSave, isTrue);

      cubit.updateName('أذكار النوم'); // a bundled duplicate
      expect(cubit.state.asReady.canSave, isFalse);
    });

    test('adding assigns fresh ids and a short text blocks saving', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit);
      cubit.updateName('أذكاري');

      cubit.addItem(const AzkarItem(id: 0, text: 'ذكر خاص', targetCount: 4));
      cubit.addItem(const AzkarItem(id: 0, text: 'ذكر تانٍ', targetCount: 2));

      final ready = cubit.state.asReady;
      expect(ready.items, hasLength(2));
      expect(ready.items.first.item.id, 1);
      expect(ready.items.last.item.id, 2);

      cubit.addItem(const AzkarItem(id: 0, text: 'سب', targetCount: 1));
      expect(cubit.state.asReady.canSave, isFalse);
      expect(cubit.state.asReady.items, hasLength(3));
    });

    test('saving appends a custom category with the next key', () async {
      customRepository = FakeCustomAzkarRepository(saved: customData);
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit);
      cubit.updateName('أذكار جديدة');
      cubit.addItem(const AzkarItem(id: 0, text: 'ذكر خاص', targetCount: 4));

      final result = await cubit.save();

      expect(result, isA<Success<void>>());
      final saved = customRepository.saved;
      expect(saved.customCategories, hasLength(2));
      expect(saved.customCategories.last.category.key, 'custom_2');
      expect(saved.customCategories.last.category.title, 'أذكار جديدة');
      expect(saved.customCategories.last.items.single.text, 'ذكر خاص');
    });
  });

  group('custom mode', () {
    setUp(() {
      customRepository = FakeCustomAzkarRepository(saved: customData);
    });

    test('loads the saved category with all items editable', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);

      final state = await loadEditor(cubit, categoryKey: 'custom_1');

      expect(state.mode, CategoryEditorMode.custom);
      expect(state.name, 'أذكاري');
      expect(state.items.single.isOriginal, isFalse);
      expect(state.canSave, isFalse); // nothing changed yet
    });

    test('renaming, editing, and removing enable save', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit, categoryKey: 'custom_1');

      cubit.updateName('اسم جديد');
      expect(cubit.state.asReady.canSave, isTrue);

      cubit.updateItem(
        const AzkarItem(id: 1, text: 'ذكر معدل', targetCount: 9),
      );
      expect(cubit.state.asReady.items.single.item.text, 'ذكر معدل');

      cubit.removeItem(1);
      expect(cubit.state.asReady.items, isEmpty);
      expect(cubit.state.asReady.canSave, isFalse); // no items left
    });

    test('a duplicate name of another category blocks saving', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit, categoryKey: 'custom_1');

      cubit.updateName('أذكار النوم');

      expect(cubit.state.asReady.canSave, isFalse);
    });

    test('saving replaces the category in place', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit, categoryKey: 'custom_1');
      cubit.updateName('اسم محدث');

      final result = await cubit.save();

      expect(result, isA<Success<void>>());
      final saved = customRepository.saved.customCategories.single;
      expect(saved.category.key, 'custom_1');
      expect(saved.category.title, 'اسم محدث');
      expect(cubit.state.asReady.canSave, isFalse); // saved state is clean
    });

    test('delete removes the category after writing', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit, categoryKey: 'custom_1');

      final result = await cubit.deleteCustom();

      expect(result, isA<Success<void>>());
      expect(customRepository.saved.customCategories, isEmpty);
    });

    test('a failed write keeps the draft and reports the failure', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit, categoryKey: 'custom_1');
      cubit.updateName('اسم جديد');
      customRepository.writeFailure = const UnknownFailure();

      final result = await cubit.save();

      expect(result, isA<FailureResult<void>>());
      final state = cubit.state.asReady;
      expect(state.name, 'اسم جديد');
      expect(state.canSave, isTrue);
      expect(
        customRepository.saved.customCategories.single.category.title,
        'أذكاري',
      );
    });
  });

  group('built-in mode', () {
    test('loads the bundled items with originals locked', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);

      final state = await loadEditor(cubit, categoryKey: 'sleep');

      expect(state.mode, CategoryEditorMode.builtIn);
      expect(state.name, 'أذكار النوم');
      expect(state.items.every((item) => item.isOriginal), isTrue);
      expect(state.canSave, isFalse);
    });

    test('originals cannot be removed but their target can change', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit, categoryKey: 'sleep');

      cubit.removeItem(1);
      expect(cubit.state.asReady.items, hasLength(2));

      cubit.updateItem(
        const AzkarItem(id: 1, text: 'نص مختلف', targetCount: 30),
      );
      final edited = cubit.state.asReady.items.first;
      expect(edited.item.text, 'ذكر أول'); // text stays
      expect(edited.item.targetCount, 30);
      expect(cubit.state.asReady.canSave, isTrue);
    });

    test('added items are removable and editable', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit, categoryKey: 'sleep');

      cubit.addItem(
        const AzkarItem(
          id: 0,
          text: 'ذكر مضاف',
          targetCount: 2,
        ),
      );
      final added = cubit.state.asReady.items.last;
      expect(added.isOriginal, isFalse);
      expect(added.item.id, 3);

      cubit.updateItem(
        AzkarItem(id: added.item.id, text: 'ذكر مضاف معدل', targetCount: 5),
      );
      expect(cubit.state.asReady.items.last.item.text, 'ذكر مضاف معدل');

      cubit.removeItem(added.item.id);
      expect(cubit.state.asReady.items, hasLength(2));
    });

    test('saving writes overrides, added items, and the full order', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit, categoryKey: 'sleep');

      cubit.updateItem(const AzkarItem(id: 1, text: '', targetCount: 10));
      cubit.addItem(const AzkarItem(id: 0, text: 'ذكر مضاف', targetCount: 2));
      cubit.move(2, 0); // the added item goes first

      final result = await cubit.save();

      expect(result, isA<Success<void>>());
      final edit = customRepository.saved.builtInEditFor('sleep')!;
      expect(edit.targetOverrides, {1: 10});
      expect(edit.addedItems.single.text, 'ذكر مضاف');
      expect(edit.orderedIds, [3, 1, 2]);
    });

    test('restore clears the stored edit', () async {
      customRepository = FakeCustomAzkarRepository(
        saved: const CustomAzkarData(
          builtInEdits: {
            'sleep': BuiltInEdit(targetOverrides: {1: 50}),
          },
        ),
      );
      adhkarRepository = FakeAdhkarRepository(
        categories: const [bundled],
        itemsByKey: const {
          'sleep': [
            AzkarItem(id: 1, text: 'ذكر أول', targetCount: 50),
            AzkarItem(id: 2, text: 'ذكر ثانٍ', targetCount: 5),
          ],
        },
      );
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit, categoryKey: 'sleep');

      final result = await cubit.restoreBuiltIn();

      expect(result, isA<Success<void>>());
      expect(customRepository.saved.builtInEdits, isEmpty);
    });
  });

  group('shared', () {
    test('move reorders to the final index', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await loadEditor(cubit, categoryKey: 'sleep');

      cubit.move(0, 1); // the first item lands after the second

      expect(cubit.state.asReady.items.map((e) => e.item.id), [2, 1]);
      expect(cubit.state.asReady.canSave, isTrue);
    });

    test('an unknown category key fails to load', () async {
      adhkarRepository = FakeAdhkarRepository(
        categories: const [bundled],
        itemsFailure: const UnknownFailure(),
      );
      final cubit = makeCubit();
      addTearDown(cubit.close);

      await cubit.load(categoryKey: 'sleep');

      expect(cubit.state, isA<CategoryEditorFailed>());
    });
  });
}

extension on CategoryEditorState {
  CategoryEditorReady get asReady => this as CategoryEditorReady;
}
