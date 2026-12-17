import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';

sealed class TasbeehState {
  const TasbeehState();
}

final class TasbeehLoading extends TasbeehState {
  const TasbeehLoading();
}

final class TasbeehLoaded extends TasbeehState {
  const TasbeehLoaded({
    required this.items,
    this.selectedId,
    this.settings = const ReadingSettings.defaults(),
  });

  final List<TasbeehItem> items;
  final int? selectedId;
  final ReadingSettings settings;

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
    ReadingSettings? settings,
  }) => TasbeehLoaded(
    items: items ?? this.items,
    selectedId: selectedId == null ? this.selectedId : selectedId(),
    settings: settings ?? this.settings,
  );
}
