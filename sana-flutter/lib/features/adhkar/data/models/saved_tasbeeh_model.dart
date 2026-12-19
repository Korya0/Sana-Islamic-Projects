import 'dart:math' as math;

import 'package:sana/features/adhkar/data/constants/tasbeeh_keys.dart';
import 'package:sana/features/adhkar/data/models/tasbeeh_item_model.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';

/// Manual JSON mapping for the whole persisted tasbeeh payload: the saved
/// items, the selected one, and the shared daily progress. Tolerant like
/// [TasbeehItemModel]: old payloads load the progress defaults and corrupt
/// numbers are clamped instead of failing the whole read.
class SavedTasbeehModel extends SavedTasbeeh {
  const SavedTasbeehModel({super.items, super.selectedId, super.progress});

  factory SavedTasbeehModel.fromEntity(SavedTasbeeh saved) => SavedTasbeehModel(
    items: saved.items,
    selectedId: saved.selectedId,
    progress: saved.progress,
  );

  factory SavedTasbeehModel.fromJson(Map<String, dynamic> json) {
    final items = json[TasbeehKeys.itemsField];
    final selected = json[TasbeehKeys.selectedIdField];
    return SavedTasbeehModel(
      // Entries without a positive id or any text are unusable (they would
      // collapse onto duplicate id 0), so they are skipped on read.
      items: items is List
          ? [
                  for (final entry in items)
                    if (entry is Map)
                      TasbeehItemModel.fromJson(entry.cast<String, dynamic>()),
                ]
                .where((item) => item.id > 0 && item.text.trim().isNotEmpty)
                .toList()
          : const [],
      selectedId: selected is num ? selected.toInt() : null,
      progress: _progressFromJson(json),
    );
  }

  static TasbeehProgress _progressFromJson(Map<String, dynamic> json) {
    final today = _count(json[TasbeehKeys.todayCountField]);
    final best = math.max(today, _count(json[TasbeehKeys.bestDayCountField]));
    return TasbeehProgress(
      todayCount: today,
      bestDayCount: best,
      streakDays: _count(json[TasbeehKeys.streakDaysField]),
      lastCountedDate: _date(json[TasbeehKeys.lastCountedDateField]),
      lastPositiveDate: _date(json[TasbeehKeys.lastPositiveDateField]),
    );
  }

  static int _count(Object? value) => value is num ? _clamp(value.toInt()) : 0;

  static int _clamp(int value) =>
      math.min(math.max(value, 0), AdhkarLimits.countCap);

  static final RegExp _dayKeyPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  static String? _date(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return _dayKeyPattern.hasMatch(trimmed) ? trimmed : null;
  }

  Map<String, dynamic> toJson() => {
    TasbeehKeys.itemsField: [
      for (final item in items) TasbeehItemModel.fromEntity(item).toJson(),
    ],
    TasbeehKeys.selectedIdField: selectedId,
    TasbeehKeys.todayCountField: progress.todayCount,
    TasbeehKeys.bestDayCountField: progress.bestDayCount,
    TasbeehKeys.streakDaysField: progress.streakDays,
    TasbeehKeys.lastCountedDateField: progress.lastCountedDate,
    TasbeehKeys.lastPositiveDateField: progress.lastPositiveDate,
  };
}
