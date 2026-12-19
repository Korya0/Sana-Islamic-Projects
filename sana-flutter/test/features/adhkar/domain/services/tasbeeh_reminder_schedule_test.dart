import 'package:flutter_test/flutter_test.dart';

import 'package:sana/features/adhkar/domain/services/tasbeeh_reminder_schedule.dart';

void main() {
  test('before the main reminder arms today\'s follow-up', () {
    expect(
      nextTasbeehFollowUp(DateTime(2026, 12, 19, 10), 12 * 60),
      DateTime(2026, 12, 19, 14),
    );
  });

  test('between the main reminder and follow-up stays cancelled', () {
    expect(nextTasbeehFollowUp(DateTime(2026, 12, 19, 13), 12 * 60), isNull);
  });

  test('after the follow-up window arms tomorrow', () {
    expect(
      nextTasbeehFollowUp(DateTime(2026, 12, 19, 15), 12 * 60),
      DateTime(2026, 12, 20, 14),
    );
  });

  test('a follow-up crossing midnight is skipped', () {
    final morning = DateTime(2026, 12, 19, 10);

    expect(nextTasbeehFollowUp(morning, 22 * 60), isNull);
    expect(nextTasbeehFollowUp(morning, 23 * 60), isNull);
    expect(
      nextTasbeehFollowUp(DateTime(2026, 12, 19, 22, 30), 22 * 60),
      isNull,
    );
    expect(
      nextTasbeehFollowUp(DateTime(2026, 12, 19, 23, 30), 22 * 60),
      isNull,
    );
    expect(nextTasbeehFollowUp(DateTime(2026, 12, 20, 1, 30), 23 * 60), isNull);
  });

  test('the cancel window is between the main reminder and follow-up', () {
    expect(
      isTasbeehFollowUpWindow(DateTime(2026, 12, 19, 11, 59), 12 * 60),
      isFalse,
    );
    expect(
      isTasbeehFollowUpWindow(DateTime(2026, 12, 19, 12), 12 * 60),
      isTrue,
    );
    expect(
      isTasbeehFollowUpWindow(DateTime(2026, 12, 19, 13, 59), 12 * 60),
      isTrue,
    );
    expect(
      isTasbeehFollowUpWindow(DateTime(2026, 12, 19, 14), 12 * 60),
      isFalse,
    );
  });

  test('the day boundary still keeps a same-day follow-up', () {
    expect(
      nextTasbeehFollowUp(DateTime(2026, 12, 19, 20), 21 * 60),
      DateTime(2026, 12, 19, 23),
    );
    expect(
      nextTasbeehFollowUp(DateTime(2026, 12, 19, 23, 30), 21 * 60),
      DateTime(2026, 12, 20, 23),
    );
  });
}
