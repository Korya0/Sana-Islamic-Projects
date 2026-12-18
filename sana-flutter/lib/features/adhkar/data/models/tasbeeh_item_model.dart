import 'package:sana/features/adhkar/data/constants/tasbeeh_keys.dart';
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
    final id = json[TasbeehKeys.idField];
    final text = json[TasbeehKeys.textField];
    final target = json[TasbeehKeys.targetCountField];
    final count = json[TasbeehKeys.countField];
    final parsedTarget = target is num ? target.toInt() : null;
    final parsedCount = count is num ? count.toInt() : 0;
    return TasbeehItemModel(
      id: id is num ? id.toInt() : 0,
      text: text is String ? text : '',
      targetCount: parsedTarget == null || parsedTarget < 1
          ? null
          : (parsedTarget > AdhkarLimits.countCap
                ? AdhkarLimits.countCap
                : parsedTarget),
      count: parsedCount.clamp(0, AdhkarLimits.countCap),
    );
  }

  Map<String, dynamic> toJson() => {
    TasbeehKeys.idField: id,
    TasbeehKeys.textField: text,
    if (targetCount != null) TasbeehKeys.targetCountField: targetCount,
    TasbeehKeys.countField: count,
  };
}
