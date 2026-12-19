import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/features/adhkar/data/repositories/tasbeeh_reminder_repository_impl.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';

final class _ThrowingStorage implements LocalStorage {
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
  const saved = TasbeehReminderSettings(
    enabled: true,
    minutesOfDay: 540,
    manualOff: true,
  );

  test('first read is the default and writes nothing', () async {
    final storage = InMemoryLocalStorage();

    final result = await TasbeehReminderRepositoryImpl(storage).read();

    expect(result, const TasbeehReminderSettings());
    expect(await storage.read(StorageKeys.tasbeehReminder), isNull);
  });

  test('a written record survives a new repository instance', () async {
    final storage = InMemoryLocalStorage();

    final write = await TasbeehReminderRepositoryImpl(storage).write(saved);
    final restored = await TasbeehReminderRepositoryImpl(storage).read();

    expect(write, isA<Success<void>>());
    expect(restored, saved);
  });

  test('corrupt payload falls back to defaults and is preserved', () async {
    final storage = InMemoryLocalStorage();
    await storage.write(StorageKeys.tasbeehReminder, 'not json');

    final result = await TasbeehReminderRepositoryImpl(storage).read();

    expect(result, const TasbeehReminderSettings());
    expect(await storage.read(StorageKeys.tasbeehReminder), 'not json');
  });

  test('a storage write failure becomes a FailureResult', () async {
    final result = await TasbeehReminderRepositoryImpl(_ThrowingStorage())
        .write(saved);

    expect(result, isA<FailureResult<void>>());
  });
}
