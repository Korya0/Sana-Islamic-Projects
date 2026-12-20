import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// One saved tasbeeh item (spec Part 2): its own independent counter and
/// optional target, persisted locally.
class TasbeehItem {
  const TasbeehItem({
    required this.id,
    required this.text,
    this.targetCount,
    this.count = 0,
  }) : assert(count >= 0 && count <= AdhkarLimits.countCap),
       assert(
         targetCount == null ||
             (targetCount >= 1 && targetCount <= AdhkarLimits.countCap),
       );

  /// Globally unique local id.
  final int id;

  final String text;

  /// Optional repetition target; null counts freely.
  final int? targetCount;

  final int count;

  bool get hasTarget => targetCount != null;

  /// Repetitions left to the target, or null when counting freely.
  int? get remaining {
    final target = targetCount;
    if (target == null) return null;
    return (target - count).clamp(0, target);
  }

  bool get isAtTarget {
    final target = targetCount;
    return target != null && count >= target;
  }

  /// One tap (spec Part 2): increments; at the target the next tap starts a
  /// new counting cycle at one; free counting stops at the cap.
  TasbeehItem counted() {
    if (isAtTarget) return copyWith(count: 1);
    if (count >= AdhkarLimits.countCap) return this;
    return copyWith(count: count + 1);
  }

  TasbeehItem decremented() => count == 0 ? this : copyWith(count: count - 1);

  TasbeehItem reset() => count == 0 ? this : copyWith(count: 0);

  TasbeehItem copyWith({
    String? text,
    int? Function()? targetCount,
    int? count,
  }) => TasbeehItem(
    id: id,
    text: text ?? this.text,
    targetCount: targetCount == null ? this.targetCount : targetCount(),
    count: count ?? this.count,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TasbeehItem &&
          other.id == id &&
          other.text == text &&
          other.targetCount == targetCount &&
          other.count == count;

  @override
  int get hashCode => Object.hash(id, text, targetCount, count);

  @override
  String toString() =>
      'TasbeehItem(id: $id, target: $targetCount, count: $count)';
}

/// Lookup by id, returning null when no item matches.
extension TasbeehItemsById on List<TasbeehItem> {
  TasbeehItem? itemById(int id) {
    for (final item in this) {
      if (item.id == id) return item;
    }
    return null;
  }
}
