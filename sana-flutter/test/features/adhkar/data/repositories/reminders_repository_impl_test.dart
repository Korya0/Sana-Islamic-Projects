import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/features/adhkar/data/repositories/reminders_repository_impl.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';

final class _MemoryStorage implements LocalStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

final class _ThrowingWriteStorage implements LocalStorage {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {
    throw StateError('disk full');
  }

  @override
  Future<void> delete(String key) async {}
}

void main() {
  late _MemoryStorage storage;
  late RemindersRepositoryImpl repository;

  setUp(() {
    storage = _MemoryStorage();
    repository = RemindersRepositoryImpl(storage);
  });

  test('nothing stored reads as empty defaults', () async {
    final data = await repository.read();

    expect(data.records, isEmpty);
    expect(data.nextNotificationId, RemindersData.firstNotificationId);
  });

  test('a written payload round-trips', () async {
    const record = ReminderRecord(
      categoryKey: 'sleep',
      notificationId: 1000,
      minutesOfDay: 22 * 60,
      weekdays: {DateTime.monday, DateTime.friday},
    );

    final result = await repository.write(
      const RemindersData(records: [record]),
    );
    final read = await repository.read();

    expect(result, isA<Success<void>>());
    expect(read.records, [record]);
  });

  test('a corrupt payload falls back and is not destroyed', () async {
    storage.values[StorageKeys.adhkarReminders] = '{not json';

    final data = await repository.read();

    expect(data.records, isEmpty);
    expect(storage.values[StorageKeys.adhkarReminders], '{not json');
  });

  test('a bad record is skipped while good ones load', () async {
    storage.values[StorageKeys.adhkarReminders] = jsonEncode({
      'records': [
        {
          'categoryKey': 'sleep',
          'notificationId': 1000,
          'minutesOfDay': 60,
          'weekdays': [1, 9],
        },
        {'categoryKey': '', 'notificationId': 1008},
        {'categoryKey': 'bad_time', 'notificationId': 1016, 'minutesOfDay': -5},
        'not a map',
      ],
      'nextNotificationId': 1000,
    });

    final data = await repository.read();

    expect(data.records, hasLength(1));
    expect(data.records.single.weekdays, {DateTime.monday});
    // A next id that collides with the loaded block is pushed past it.
    expect(data.nextNotificationId, 1008);
  });

  test('a storage failure on write reports a failure', () async {
    final failing = RemindersRepositoryImpl(_ThrowingWriteStorage());

    final result = await failing.write(const RemindersData());

    expect(result, isA<FailureResult<void>>());
    expect((result as FailureResult<void>).failure, isA<UnknownFailure>());
  });
}
