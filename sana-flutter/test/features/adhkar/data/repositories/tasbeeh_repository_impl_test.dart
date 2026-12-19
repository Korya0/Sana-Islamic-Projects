import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/features/adhkar/data/repositories/tasbeeh_repository_impl.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_item.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_progress.dart';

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
  const saved = SavedTasbeeh(
    items: [
      TasbeehItem(id: 1, text: 'سبحان الله', targetCount: 33, count: 7),
      TasbeehItem(id: 2, text: 'الحمد لله'),
    ],
    selectedId: 1,
    progress: TasbeehProgress(
      todayCount: 12,
      bestDayCount: 40,
      streakDays: 3,
      lastCountedDate: '2026-12-19',
      lastPositiveDate: '2026-12-18',
    ),
  );

  test('first read is empty and writes nothing', () async {
    final storage = InMemoryLocalStorage();

    final result = await TasbeehRepositoryImpl(storage).read();

    expect(result.items, isEmpty);
    expect(result.selectedId, isNull);
    expect(await storage.read(StorageKeys.tasbeehSaved), isNull);
  });

  test('a written snapshot survives a new repository instance', () async {
    final storage = InMemoryLocalStorage();

    final write = await TasbeehRepositoryImpl(storage).write(saved);
    final restored = await TasbeehRepositoryImpl(storage).read();

    expect(write, isA<Success<void>>());
    expect(restored.items, saved.items);
    expect(restored.selectedId, 1);
    expect(restored.progress, saved.progress);
  });

  test('corrupt payload falls back to empty and is preserved', () async {
    final storage = InMemoryLocalStorage();
    await storage.write(StorageKeys.tasbeehSaved, 'not json');

    final result = await TasbeehRepositoryImpl(storage).read();

    expect(result.items, isEmpty);
    expect(await storage.read(StorageKeys.tasbeehSaved), 'not json');
  });

  test('non-object JSON falls back to empty', () async {
    final storage = InMemoryLocalStorage();
    await storage.write(StorageKeys.tasbeehSaved, '[1, 2, 3]');

    final result = await TasbeehRepositoryImpl(storage).read();

    expect(result.items, isEmpty);
  });

  test('a storage write failure becomes a FailureResult', () async {
    final result = await TasbeehRepositoryImpl(_ThrowingStorage()).write(saved);

    expect(result, isA<FailureResult<void>>());
  });
}
