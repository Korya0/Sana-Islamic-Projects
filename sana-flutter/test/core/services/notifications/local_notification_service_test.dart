import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:sana/core/services/notifications/local_notification_service.dart';

void main() {
  late tz.Location cairo;

  setUpAll(() {
    tz_data.initializeTimeZones();
    cairo = tz.getLocation('Africa/Cairo');
  });

  group('nextOccurrence', () {
    tz.TZDateTime at(int year, int month, int day, int hour, int minute) =>
        tz.TZDateTime(cairo, year, month, day, hour, minute);

    test('picks today when the time is still ahead', () {
      // Thursday 2026-12-17, 06:00.
      final now = at(2026, 12, 17, 6, 0);

      final next = LocalNotificationService.nextOccurrence(
        now,
        DateTime.thursday,
        7 * 60,
      );

      expect(next.day, 17);
      expect(next.hour, 7);
      expect(next.minute, 0);
    });

    test('rolls a full week when today already passed', () {
      final now = at(2026, 12, 17, 8, 0);

      final next = LocalNotificationService.nextOccurrence(
        now,
        DateTime.thursday,
        7 * 60,
      );

      expect(next.day, 24);
      expect(next.weekday, DateTime.thursday);
    });

    test('crosses a month boundary', () {
      // Monday 2026-12-28.
      final now = at(2026, 12, 28, 23, 0);

      final next = LocalNotificationService.nextOccurrence(
        now,
        DateTime.friday,
        6 * 60 + 30,
      );

      expect(next.month, 1);
      expect(next.day, 1);
      expect(next.weekday, DateTime.friday);
    });

    test('keeps the wall time across a DST change', () {
      // Europe/Berlin springs forward on 2026-03-29 (02:00 -> 03:00).
      final berlin = tz.getLocation('Europe/Berlin');
      final now = tz.TZDateTime(berlin, 2026, 3, 25, 12, 0);

      final next = LocalNotificationService.nextOccurrence(
        now,
        DateTime.sunday,
        10 * 60,
      );

      expect(next.day, 29);
      expect(next.hour, 10);
      expect(next.isAfter(now), isTrue);
    });
  });

  group('nextDailyOccurrence', () {
    tz.TZDateTime at(int year, int month, int day, int hour, int minute) =>
        tz.TZDateTime(cairo, year, month, day, hour, minute);

    test('picks today when the time is still ahead', () {
      final now = at(2026, 12, 19, 10, 0);

      final next = LocalNotificationService.nextDailyOccurrence(now, 12 * 60);

      expect(next.day, 19);
      expect(next.hour, 12);
      expect(next.minute, 0);
    });

    test('rolls to tomorrow when the time already passed', () {
      final now = at(2026, 12, 19, 13, 0);

      final next = LocalNotificationService.nextDailyOccurrence(now, 12 * 60);

      expect(next.day, 20);
      expect(next.hour, 12);
      expect(next.isAfter(now), isTrue);
    });

    test('crosses a month boundary', () {
      final now = at(2026, 12, 31, 23, 30);

      final next = LocalNotificationService.nextDailyOccurrence(now, 12 * 60);

      expect(next.year, 2027);
      expect(next.month, 1);
      expect(next.day, 1);
    });
  });

  test('each reminder owns a seven-slot id block', () {
    const base = 1000;

    expect(LocalNotificationService.slotId(base, DateTime.monday), 1000);
    expect(LocalNotificationService.slotId(base, DateTime.sunday), 1006);
    expect(LocalNotificationService.slotId(base + 8, DateTime.monday), 1008);
  });
}
