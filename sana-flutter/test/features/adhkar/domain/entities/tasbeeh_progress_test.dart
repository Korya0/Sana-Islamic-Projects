import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/constants/adhkar_limits.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';

void main() {
  final now = DateTime(2026, 12, 19, 10, 30);
  final today = TasbeehProgress.localDayKey(now);
  final yesterday = TasbeehProgress.localDayKey(
    DateTime(now.year, now.month, now.day - 1),
  );

  group('TasbeehProgress', () {
    test('defaults are zeroed stats', () {
      const progress = TasbeehProgress();

      expect(progress.todayCount, 0);
      expect(progress.bestDayCount, 0);
      expect(progress.streakDays, 0);
      expect(progress.lastCountedDate, isNull);
      expect(progress.lastPositiveDate, isNull);
    });

    test('local day keys are stable and zero-padded', () {
      expect(TasbeehProgress.localDayKey(now), '2026-12-19');
      expect(
        TasbeehProgress.localDayKey(DateTime(2026, 1, 5, 23, 59)),
        '2026-01-05',
      );
    });

    test('isSameLocalDay compares the saved day key', () {
      expect(
        TasbeehProgress(lastCountedDate: today).isSameLocalDay(now),
        isTrue,
      );
      expect(
        TasbeehProgress(lastCountedDate: yesterday).isSameLocalDay(now),
        isFalse,
      );
      expect(const TasbeehProgress().isSameLocalDay(now), isFalse);
    });

    test('rollover keeps the best day and clears today', () {
      final progress = TasbeehProgress(
        todayCount: 5,
        bestDayCount: 5,
        streakDays: 2,
        lastCountedDate: yesterday,
        lastPositiveDate: yesterday,
      );

      final rolled = progress.rolledOver(now);

      expect(rolled.todayCount, 0);
      expect(rolled.bestDayCount, 5);
      expect(rolled.streakDays, 2, reason: 'the streak waits for a tap');
      expect(rolled.lastCountedDate, yesterday);
      expect(rolled.lastPositiveDate, yesterday);
    });

    test('rollover on the same day changes nothing', () {
      final progress = TasbeehProgress(
        todayCount: 4,
        bestDayCount: 4,
        lastCountedDate: today,
      );

      expect(progress.rolledOver(now), progress);
    });

    test('rollover is idempotent', () {
      final progress = TasbeehProgress(
        todayCount: 7,
        bestDayCount: 7,
        lastCountedDate: yesterday,
      );

      final once = progress.rolledOver(now);

      expect(once.rolledOver(now), once);
    });

    test('the first counted day starts the streak at zero', () {
      final counted = const TasbeehProgress().counted(now);

      expect(counted.todayCount, 1);
      expect(counted.bestDayCount, 1);
      expect(counted.streakDays, 0);
      expect(counted.lastCountedDate, today);
      expect(counted.lastPositiveDate, today);
    });

    test('a counted tap the day after a counted day adds one streak', () {
      final progress = TasbeehProgress(
        bestDayCount: 4,
        streakDays: 3,
        lastCountedDate: yesterday,
        lastPositiveDate: yesterday,
      );

      final counted = progress.counted(now);

      expect(counted.streakDays, 4);
      expect(counted.todayCount, 1);
      expect(counted.bestDayCount, 4);
    });

    test('a counted tap after a skipped day resets the streak', () {
      final twoDaysAgo = TasbeehProgress.localDayKey(
        DateTime(now.year, now.month, now.day - 2),
      );
      final progress = TasbeehProgress(
        bestDayCount: 8,
        streakDays: 5,
        lastCountedDate: twoDaysAgo,
        lastPositiveDate: twoDaysAgo,
      );

      expect(progress.counted(now).streakDays, 0);
    });

    test('more taps on the same day do not change the streak', () {
      final progress = TasbeehProgress(
        todayCount: 2,
        bestDayCount: 2,
        streakDays: 3,
        lastCountedDate: today,
        lastPositiveDate: today,
      );

      final counted = progress.counted(now);

      expect(counted.streakDays, 3);
      expect(counted.todayCount, 3);
    });

    test('decrement floors today at zero and keeps the other stats', () {
      final progress = TasbeehProgress(
        todayCount: 1,
        bestDayCount: 5,
        streakDays: 2,
        lastCountedDate: today,
        lastPositiveDate: today,
      );

      final decremented = progress.decremented(now);

      expect(decremented.todayCount, 0);
      expect(decremented.bestDayCount, 5);
      expect(decremented.streakDays, 2);
      expect(decremented.decremented(now).todayCount, 0);
    });

    test('a day counted then decremented to zero still had a count', () {
      // Spec line 49 says "the previous day had a count", not that it ended
      // positive: lastPositiveDate keeps the day for the streak.
      final progress = TasbeehProgress(
        bestDayCount: 3,
        streakDays: 2,
        lastCountedDate: yesterday,
        lastPositiveDate: yesterday,
      );

      expect(progress.counted(now).streakDays, 3);
    });

    test('counts stop at the shared cap', () {
      final progress = TasbeehProgress(
        todayCount: AdhkarLimits.countCap,
        bestDayCount: AdhkarLimits.countCap,
        lastCountedDate: today,
        lastPositiveDate: today,
      );

      expect(progress.counted(now), progress);
    });

    test('copyWith can clear a date and equality covers every field', () {
      final progress = TasbeehProgress(lastCountedDate: today);

      expect(
        progress.copyWith(lastCountedDate: () => null).lastCountedDate,
        isNull,
      );
      expect(progress, TasbeehProgress(lastCountedDate: today));
      expect(
        progress.hashCode,
        TasbeehProgress(lastCountedDate: today).hashCode,
      );
      expect(progress == progress.copyWith(streakDays: 1), isFalse);
    });

    test('rejects values outside the shared bounds in debug assertions', () {
      expect(
        () => TasbeehProgress(todayCount: 2, bestDayCount: 1),
        throwsAssertionError,
      );
      expect(
        () => TasbeehProgress(todayCount: AdhkarLimits.countCap + 1),
        throwsAssertionError,
      );
    });
  });
}
