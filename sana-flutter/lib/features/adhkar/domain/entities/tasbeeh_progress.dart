import 'dart:math' as math;

import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';

/// Shared daily stats for tasbeeh (spec Part 2): today's count, best day,
/// streak, and the local-day keys used to roll them over. The entity is
/// immutable and pure; persistence and the per-item counters live elsewhere.
///
/// [lastCountedDate] detects the first counted tap of a day and
/// [lastPositiveDate] remembers the last day that had a count for the streak
/// rule.
class TasbeehProgress {
  const TasbeehProgress({
    this.todayCount = 0,
    this.bestDayCount = 0,
    this.streakDays = 0,
    this.lastCountedDate,
    this.lastPositiveDate,
  }) : assert(todayCount >= 0 && todayCount <= AdhkarLimits.countCap),
       assert(bestDayCount >= todayCount),
       assert(bestDayCount <= AdhkarLimits.countCap),
       assert(streakDays >= 0 && streakDays <= AdhkarLimits.countCap);

  /// Counts on any tasbeeh item today; decrements subtract from it.
  final int todayCount;

  /// Highest [todayCount] ever recorded; never decreases.
  final int bestDayCount;

  final int streakDays;

  /// Whether any visible statistic has a nonzero value.
  bool get hasStatistics =>
      todayCount > 0 || bestDayCount > 0 || streakDays > 0;

  /// Local day key of the last counted tap, or null before the first count.
  final String? lastCountedDate;

  /// Local day key of the last day that had a positive count.
  final String? lastPositiveDate;

  /// Local calendar day key used for rollover and streak comparisons.
  static String localDayKey(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  static final RegExp _dayKeyPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Whether [value] has the local day-key shape from [localDayKey].
  static bool isValidDayKey(String? value) =>
      value != null && _dayKeyPattern.hasMatch(value);

  static String _previousDayKey(DateTime value) =>
      localDayKey(DateTime(value.year, value.month, value.day - 1));

  /// Whether the saved count belongs to [now]'s local day.
  bool isSameLocalDay(DateTime now) => lastCountedDate == localDayKey(now);

  /// Resets today's count when the local day changed since the last count,
  /// recording the finished day in [bestDayCount]. The streak is left
  /// pending: it changes on the next day's first counted tap. Never writes
  /// to disk by itself.
  TasbeehProgress rolledOver(DateTime now) {
    final today = localDayKey(now);
    if (lastCountedDate == today) return this;
    final next = copyWith(
      todayCount: 0,
      bestDayCount: math.max(bestDayCount, todayCount),
    );
    return next == this ? this : next;
  }

  /// One counted tap on any item: today's count rises, the best day follows,
  /// and the streak changes only on the first counted tap of a day.
  TasbeehProgress counted(DateTime now) {
    final base = rolledOver(now);
    final today = localDayKey(now);
    final nextToday = math.min(base.todayCount + 1, AdhkarLimits.countCap);
    var nextStreak = base.streakDays;
    if (base.lastCountedDate != today) {
      nextStreak = base.lastPositiveDate == _previousDayKey(now)
          ? math.min(base.streakDays + 1, AdhkarLimits.countCap)
          : 0;
    }
    return base.copyWith(
      todayCount: nextToday,
      bestDayCount: math.max(base.bestDayCount, nextToday),
      streakDays: nextStreak,
      lastCountedDate: () => today,
      lastPositiveDate: () => today,
    );
  }

  /// One decrement: today falls but never below zero. The best day and the
  /// streak never decrease.
  TasbeehProgress decremented(DateTime now) {
    final base = rolledOver(now);
    return base.copyWith(todayCount: math.max(base.todayCount - 1, 0));
  }

  TasbeehProgress copyWith({
    int? todayCount,
    int? bestDayCount,
    int? streakDays,
    String? Function()? lastCountedDate,
    String? Function()? lastPositiveDate,
  }) => TasbeehProgress(
    todayCount: todayCount ?? this.todayCount,
    bestDayCount: bestDayCount ?? this.bestDayCount,
    streakDays: streakDays ?? this.streakDays,
    lastCountedDate: lastCountedDate == null
        ? this.lastCountedDate
        : lastCountedDate(),
    lastPositiveDate: lastPositiveDate == null
        ? this.lastPositiveDate
        : lastPositiveDate(),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TasbeehProgress &&
          other.todayCount == todayCount &&
          other.bestDayCount == bestDayCount &&
          other.streakDays == streakDays &&
          other.lastCountedDate == lastCountedDate &&
          other.lastPositiveDate == lastPositiveDate;

  @override
  int get hashCode => Object.hash(
    todayCount,
    bestDayCount,
    streakDays,
    lastCountedDate,
    lastPositiveDate,
  );

  @override
  String toString() =>
      'TasbeehProgress(today: $todayCount, best: $bestDayCount, '
      'streak: $streakDays)';
}
