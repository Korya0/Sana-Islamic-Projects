import 'package:sana/features/adhkar/data/constants/tasbeeh_keys.dart';
import 'package:sana/features/adhkar/data/models/json_parse_helpers.dart';
import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';

/// Manual JSON mapping for a saved [TasbeehItem].
///
/// Decoding is tolerant by design: missing or mistyped fields fall back to
/// safe values and out-of-range numbers are clamped, so a partly corrupted
/// payload still yields usable items.
class TasbeehItemModel extends TasbeehItem {
  const TasbeehItemModel({
    required super.id,
    required super.text,
    super.targetCount,
    super.count,
  });

  factory TasbeehItemModel.fromEntity(TasbeehItem item) => TasbeehItemModel(
    id: item.id,
    text: item.text,
    targetCount: item.targetCount,
    count: item.count,
  );

  factory TasbeehItemModel.fromJson(Map<String, dynamic> json) {
    final parsedTarget = intOrNull(json[TasbeehKeys.targetCountField]);
    return TasbeehItemModel(
      id: intOrDefault(json[TasbeehKeys.idField], 0),
      text: stringOrEmpty(json[TasbeehKeys.textField]),
      targetCount: parsedTarget == null || parsedTarget < 1
          ? null
          : parsedTarget.clamp(1, AdhkarLimits.countCap),
      count: clampedCount(intOrDefault(json[TasbeehKeys.countField], 0)),
    );
  }

  Map<String, dynamic> toJson() => {
    TasbeehKeys.idField: id,
    TasbeehKeys.textField: text,
    if (targetCount != null) TasbeehKeys.targetCountField: targetCount,
    TasbeehKeys.countField: count,
  };
}
