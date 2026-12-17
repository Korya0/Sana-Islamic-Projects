import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';

sealed class TasbeehState {
  const TasbeehState();
}

final class TasbeehLoading extends TasbeehState {
  const TasbeehLoading();
}

final class TasbeehLoaded extends TasbeehState {
  const TasbeehLoaded({required this.items, this.selectedId});

  final List<TasbeehItem> items;
  final int? selectedId;

  bool get isEmpty => items.isEmpty;

  TasbeehItem? get selected {
    final id = selectedId;
    if (id == null) return null;
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  TasbeehLoaded copyWith({
    List<TasbeehItem>? items,
    int? Function()? selectedId,
  }) => TasbeehLoaded(
    items: items ?? this.items,
    selectedId: selectedId == null ? this.selectedId : selectedId(),
  );
}
