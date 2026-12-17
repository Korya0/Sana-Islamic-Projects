import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';
import 'package:sana/features/adhkar/domain/validators/custom_azkar_validators.dart';
import 'package:sana/features/adhkar/domain/validators/tasbeeh_validators.dart';
import 'package:sana/features/adhkar/presentation/cubits/editor/category_editor_state.dart';

/// Draft logic for the full-screen category editor (spec Part 3): loads a
/// new, custom, or built-in category, applies item operations under the
/// built-in constraints (originals: target-only, not removable; name
/// locked), tracks changes against the loaded snapshot, and persists the
/// draft on save/delete/restore. A failed write keeps the draft untouched
/// and reports the failure.
class CategoryEditorCubit extends Cubit<CategoryEditorState> {
  CategoryEditorCubit({
    required this._adhkarRepository,
    required this._customRepository,
  }) : super(const CategoryEditorLoading());

  final AdhkarRepository _adhkarRepository;
  final CustomAzkarRepository _customRepository;

  /// Every other category name, for duplicate validation.
  List<String> _existingNames = const [];

  /// The loaded snapshot the draft is compared against.
  String _loadedName = '';
  List<AzkarItem> _loadedItems = const [];

  /// Custom data as last read, so saves reuse the same payload.
  CustomAzkarData _custom = const CustomAzkarData();

  Future<void> load({String? categoryKey}) async {
    emit(const CategoryEditorLoading());
    final (categoriesResult, custom) = await (
      _adhkarRepository.getCategories(),
      _customRepository.read(),
    ).wait;
    if (isClosed) return;
    if (categoriesResult is! Success<List<AzkarCategory>>) {
      emit(
        CategoryEditorFailed(
          (categoriesResult as FailureResult<List<AzkarCategory>>).failure,
        ),
      );
      return;
    }
    final categories = categoriesResult.value;
    _custom = custom;
    if (categoryKey == null) {
      _existingNames = [for (final category in categories) category.title];
      _loadedName = '';
      _loadedItems = const [];
      emit(
        CategoryEditorReady(
          mode: CategoryEditorMode.create,
          name: '',
          items: const [],
          canSave: false,
          existingNames: _existingNames,
        ),
      );
      return;
    }
    CustomCategory? customCategory;
    for (final entry in custom.customCategories) {
      if (entry.category.key == categoryKey) customCategory = entry;
    }
    if (customCategory != null) {
      final items = [
        for (final item in customCategory.items)
          EditorItem(item: item, isOriginal: false),
      ];
      _existingNames = [
        for (final category in categories)
          if (category.key != categoryKey) category.title,
      ];
      _loadedName = customCategory.category.title;
      _loadedItems = [for (final entry in items) entry.item];
      emit(
        CategoryEditorReady(
          mode: CategoryEditorMode.custom,
          categoryKey: categoryKey,
          name: _loadedName,
          items: items,
          canSave: false,
          existingNames: _existingNames,
        ),
      );
      return;
    }
    final itemsResult = await _adhkarRepository.getItems(categoryKey);
    if (isClosed) return;
    if (itemsResult is! Success<List<AzkarItem>>) {
      emit(
        CategoryEditorFailed(
          (itemsResult as FailureResult<List<AzkarItem>>).failure,
        ),
      );
      return;
    }
    var title = '';
    for (final category in categories) {
      if (category.key == categoryKey) title = category.title;
    }
    _existingNames = [
      for (final category in categories)
        if (category.key != categoryKey) category.title,
    ];
    final edit = custom.builtInEditFor(categoryKey);
    final addedIds = {
      for (final item in edit?.addedItems ?? const <AzkarItem>[]) item.id,
    };
    final items = [
      for (final item in itemsResult.value)
        EditorItem(item: item, isOriginal: !addedIds.contains(item.id)),
    ];
    _loadedName = title;
    _loadedItems = [for (final entry in items) entry.item];
    emit(
      CategoryEditorReady(
        mode: CategoryEditorMode.builtIn,
        categoryKey: categoryKey,
        name: title,
        items: items,
        canSave: false,
        existingNames: _existingNames,
      ),
    );
  }

  void updateName(String name) {
    final current = state;
    if (current is! CategoryEditorReady || !current.nameEditable) return;
    _emitDraft(current.copyWith(name: name));
  }

  void addItem(AzkarItem draft) {
    final current = state;
    if (current is! CategoryEditorReady) return;
    var nextId = 1;
    for (final entry in current.items) {
      if (entry.item.id >= nextId) nextId = entry.item.id + 1;
    }
    final item = AzkarItem(
      id: nextId,
      text: draft.text,
      description: draft.description,
      targetCount: draft.targetCount,
    );
    _emitDraft(
      current.copyWith(
        items: [
          ...current.items,
          EditorItem(item: item, isOriginal: false),
        ],
      ),
    );
  }

  void updateItem(AzkarItem edited) {
    final current = state;
    if (current is! CategoryEditorReady) return;
    _emitDraft(
      current.copyWith(
        items: [
          for (final entry in current.items)
            if (entry.item.id == edited.id)
              // Originals in a built-in category only accept a target edit.
              EditorItem(
                item: entry.isOriginal
                    ? entry.item.copyWith(targetCount: edited.targetCount)
                    : edited,
                isOriginal: entry.isOriginal,
              )
            else
              entry,
        ],
      ),
    );
  }

  void removeItem(int id) {
    final current = state;
    if (current is! CategoryEditorReady) return;
    _emitDraft(
      current.copyWith(
        items: [
          for (final entry in current.items)
            if (!(entry.item.id == id && !entry.isOriginal)) entry,
        ],
      ),
    );
  }

  /// Reorders the draft to the final index the list reports (the
  /// `onReorderItem` semantics: [newIndex] is already adjusted).
  void move(int oldIndex, int newIndex) {
    final current = state;
    if (current is! CategoryEditorReady) return;
    if (oldIndex < 0 || oldIndex >= current.items.length) return;
    if (newIndex < 0 ||
        newIndex >= current.items.length ||
        newIndex == oldIndex) {
      return;
    }
    final items = [...current.items];
    items.insert(newIndex, items.removeAt(oldIndex));
    _emitDraft(current.copyWith(items: items));
  }

  Future<Result<void>> save() async {
    final current = state;
    if (current is! CategoryEditorReady || !current.canSave) {
      return const Success<void>(null);
    }
    emit(current.copyWith(isSaving: true, canSave: false));
    final Result<void> result;
    switch (current.mode) {
      case CategoryEditorMode.create:
        result = await _saveCreated(current);
      case CategoryEditorMode.custom:
        result = await _saveCustom(current);
      case CategoryEditorMode.builtIn:
        result = await _saveBuiltIn(current);
    }
    if (isClosed) return result;
    if (result is FailureResult<void>) {
      // Keep the draft exactly as it was so nothing is lost on failure.
      _emitDraft(current);
      return result;
    }
    _loadedName = current.name;
    _loadedItems = [for (final entry in current.items) entry.item];
    final latest = state;
    if (latest is CategoryEditorReady) {
      emit(latest.copyWith(isSaving: false, canSave: false, isDirty: false));
    }
    return result;
  }

  Future<Result<void>> _saveCreated(CategoryEditorReady current) async {
    var maxSuffix = 0;
    for (final entry in _custom.customCategories) {
      final key = entry.category.key;
      if (!key.startsWith(_customKeyPrefix)) continue;
      final suffix = int.tryParse(key.substring(_customKeyPrefix.length));
      if (suffix != null && suffix > maxSuffix) maxSuffix = suffix;
    }
    final category = AzkarCategory(
      key: '$_customKeyPrefix${maxSuffix + 1}',
      title: current.name,
      cardTitle: current.name,
    );
    final data = CustomAzkarData(
      customCategories: [
        ..._custom.customCategories,
        CustomCategory(
          category: category,
          items: [for (final entry in current.items) entry.item],
        ),
      ],
      builtInEdits: _custom.builtInEdits,
    );
    return _write(data);
  }

  Future<Result<void>> _saveCustom(CategoryEditorReady current) {
    final key = current.categoryKey;
    final data = CustomAzkarData(
      customCategories: [
        for (final entry in _custom.customCategories)
          if (entry.category.key == key)
            CustomCategory(
              category: AzkarCategory(
                key: entry.category.key,
                title: current.name,
                cardTitle: current.name,
              ),
              items: [for (final item in current.items) item.item],
            )
          else
            entry,
      ],
      builtInEdits: _custom.builtInEdits,
    );
    return _write(data);
  }

  Future<Result<void>> _saveBuiltIn(CategoryEditorReady current) {
    final key = current.categoryKey;
    if (key == null) return Future.value(const Success<void>(null));
    final previous = _custom.builtInEditFor(key);
    final previousOverrides = previous?.targetOverrides ?? const <int, int>{};
    final loadedTargets = {for (final item in _loadedItems) item.id: item};
    final overrides = <int, int>{};
    final addedItems = <AzkarItem>[];
    for (final entry in current.items) {
      final item = entry.item;
      if (!entry.isOriginal) {
        addedItems.add(item);
        continue;
      }
      final loaded = loadedTargets[item.id];
      if (loaded != null && loaded.targetCount == item.targetCount) {
        // Unchanged: keep whatever override already existed.
        final existing = previousOverrides[item.id];
        if (existing != null) overrides[item.id] = existing;
      } else {
        overrides[item.id] = item.targetCount;
      }
    }
    final edit = BuiltInEdit(
      targetOverrides: overrides,
      addedItems: addedItems,
      // The full draft order is stored, so reorder alone is a saved change.
      orderedIds: [for (final entry in current.items) entry.item.id],
    );
    final data = CustomAzkarData(
      customCategories: _custom.customCategories,
      builtInEdits: {..._custom.builtInEdits, key: edit},
    );
    return _write(data);
  }

  Future<Result<void>> deleteCustom() async {
    final current = state;
    if (current is! CategoryEditorReady ||
        current.mode != CategoryEditorMode.custom ||
        current.isSaving) {
      return const Success<void>(null);
    }
    emit(current.copyWith(isSaving: true, canSave: false));
    final data = CustomAzkarData(
      customCategories: [
        for (final entry in _custom.customCategories)
          if (entry.category.key != current.categoryKey) entry,
      ],
      builtInEdits: _custom.builtInEdits,
    );
    final result = await _write(data);
    if (isClosed) return result;
    if (result is FailureResult<void>) {
      _emitDraft(current);
      return result;
    }
    emit(current.copyWith(isSaving: false, canSave: false));
    return result;
  }

  Future<Result<void>> restoreBuiltIn() async {
    final current = state;
    if (current is! CategoryEditorReady ||
        current.mode != CategoryEditorMode.builtIn ||
        current.isSaving) {
      return const Success<void>(null);
    }
    final key = current.categoryKey;
    emit(current.copyWith(isSaving: true, canSave: false));
    final data = CustomAzkarData(
      customCategories: _custom.customCategories,
      builtInEdits: {
        for (final entry in _custom.builtInEdits.entries)
          if (entry.key != key) entry.key: entry.value,
      },
    );
    final result = await _write(data);
    if (isClosed) return result;
    if (result is FailureResult<void>) {
      _emitDraft(current);
      return result;
    }
    // Re-read so the screen shows the restored bundled content.
    await load(categoryKey: key);
    return result;
  }

  Future<Result<void>> _write(CustomAzkarData data) async {
    final result = await _customRepository.write(data);
    if (result is Success<void>) _custom = data;
    return result;
  }

  void _emitDraft(CategoryEditorReady draft) {
    final isDirty =
        draft.name != _loadedName ||
        !listEquals([
          for (final entry in draft.items) entry.item,
        ], _loadedItems);
    emit(
      draft.copyWith(
        isDirty: isDirty,
        canSave: !draft.isSaving && isDirty && _isValid(draft),
      ),
    );
  }

  bool _isValid(CategoryEditorReady draft) {
    if (draft.items.isEmpty) return false;
    if (draft.nameEditable &&
        !CustomAzkarValidators.validName(
          draft.name,
          existingNames: _existingNames,
        )) {
      return false;
    }
    for (var i = 0; i < draft.items.length; i++) {
      final entry = draft.items[i];
      if (!TasbeehValidators.isValidTarget(entry.item.targetCount)) {
        return false;
      }
      // Originals are trusted bundled content; only user text is checked.
      if (entry.isOriginal) continue;
      final siblings = [
        for (var j = 0; j < draft.items.length; j++)
          if (j != i) draft.items[j].item.text,
      ];
      if (!CustomAzkarValidators.validZikrText(
        entry.item.text,
        siblingTexts: siblings,
      )) {
        return false;
      }
    }
    return true;
  }

  static const String _customKeyPrefix = 'custom_';
}
