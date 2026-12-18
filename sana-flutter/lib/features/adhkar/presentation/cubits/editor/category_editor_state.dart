import 'package:sana/core/error/failure.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';

/// Which kind of category the editor is working on (spec Part 3): a new one,
/// a user-created one, or a built-in one with its editing constraints.
enum CategoryEditorMode { create, custom, builtIn }

/// One row of the editor's item list: the item plus whether it is an
/// original bundled item, which in built-in mode locks its text and
/// prevents removal.
class EditorItem {
  const EditorItem({required this.item, required this.isOriginal});

  final AzkarItem item;

  final bool isOriginal;
}

/// State of the category editor (spec Part 3).
sealed class CategoryEditorState {
  const CategoryEditorState();
}

final class CategoryEditorLoading extends CategoryEditorState {
  const CategoryEditorLoading();
}

final class CategoryEditorFailed extends CategoryEditorState {
  const CategoryEditorFailed(this.failure);

  final Failure failure;
}

final class CategoryEditorReady extends CategoryEditorState {
  const CategoryEditorReady({
    required this.mode,
    required this.name,
    required this.items,
    required this.canSave,
    this.existingNames = const [],
    this.isDirty = false,
    this.categoryKey,
    this.isSaving = false,
  });

  final CategoryEditorMode mode;

  /// Key of the category being edited; null in create mode.
  final String? categoryKey;

  final String name;
  final List<EditorItem> items;

  /// Titles of the other categories, for the duplicate-name message.
  final List<String> existingNames;

  /// Whether Save may be pressed: valid, non-empty, and changed.
  final bool canSave;

  /// Whether the draft differs from the loaded snapshot (valid or not).
  final bool isDirty;

  /// A save/delete/restore write is in flight.
  final bool isSaving;

  /// The built-in name never changes (spec Part 3).
  bool get nameEditable => mode != CategoryEditorMode.builtIn;

  CategoryEditorReady copyWith({
    String? name,
    List<EditorItem>? items,
    bool? canSave,
    bool? isDirty,
    bool? isSaving,
  }) => CategoryEditorReady(
    mode: mode,
    categoryKey: categoryKey,
    name: name ?? this.name,
    items: items ?? this.items,
    existingNames: existingNames,
    canSave: canSave ?? this.canSave,
    isDirty: isDirty ?? this.isDirty,
    isSaving: isSaving ?? this.isSaving,
  );
}
