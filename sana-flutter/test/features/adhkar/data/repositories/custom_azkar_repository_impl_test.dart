import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/features/adhkar/data/repositories/custom_azkar_repository_impl.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';

import '../../../../helpers/fake_custom_azkar_repository.dart';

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

final class _ThrowingReadStorage implements LocalStorage {
  @override
  Future<String?> read(String key) async {
    throw StateError('read failed');
  }

  @override
  Future<void> write(String key, String value) async {}

  @override
  Future<void> delete(String key) async {}
}

void main() {
  const data = CustomAzkarData(
    customCategories: [
      CustomCategory(
        category: AzkarCategory(
          key: 'custom_1',
          title: 'أذكار الصباح',
          cardTitle: 'أذكار الصباح',
          kind: AzkarCategoryKind.custom,
        ),
        items: [AzkarItem(id: '1', text: 'سبحان الله', targetCount: 33)],
      ),
    ],
    builtInEdits: {
      'cat-001': BuiltInEdit(
        targetOverrides: {'hisn-003': 100},
        addedItems: [AzkarItem(id: '900', text: 'الله أكبر', targetCount: 5)],
        orderedIds: ['hisn-003', '900'],
      ),
    },
  );

  test('first read is empty and writes nothing', () async {
    final storage = InMemoryLocalStorage();

    final result = await CustomAzkarRepositoryImpl(storage).read();

    expect(result, const CustomAzkarData());
    expect(await storage.read(StorageKeys.adhkarCustomAzkar), isNull);
  });

  test('a written snapshot survives a new repository instance', () async {
    final storage = InMemoryLocalStorage();

    final write = await CustomAzkarRepositoryImpl(storage).write(data);
    final restored = await CustomAzkarRepositoryImpl(storage).read();

    expect(write, isA<Success<void>>());
    expect(restored, data);
  });

  test('corrupt payload falls back to empty and is preserved', () async {
    final storage = InMemoryLocalStorage();
    await storage.write(StorageKeys.adhkarCustomAzkar, 'not json');

    final result = await CustomAzkarRepositoryImpl(storage).read();

    expect(result, const CustomAzkarData());
    expect(await storage.read(StorageKeys.adhkarCustomAzkar), 'not json');
  });

  test('non-object JSON falls back to empty and is preserved', () async {
    final storage = InMemoryLocalStorage();
    await storage.write(StorageKeys.adhkarCustomAzkar, '[1, 2, 3]');

    final result = await CustomAzkarRepositoryImpl(storage).read();

    expect(result, const CustomAzkarData());
    expect(await storage.read(StorageKeys.adhkarCustomAzkar), '[1, 2, 3]');
  });

  test('a storage read failure falls back to empty', () async {
    final result = await CustomAzkarRepositoryImpl(_ThrowingReadStorage())
        .read();

    expect(result, const CustomAzkarData());
  });

  test('a storage write failure becomes a FailureResult', () async {
    final result = await CustomAzkarRepositoryImpl(_ThrowingWriteStorage())
        .write(data);

    expect(result, isA<FailureResult<void>>());
  });

  group('FakeCustomAzkarRepository', () {
    test('stores written data and counts writes', () async {
      final repository = FakeCustomAzkarRepository();

      final write = await repository.write(data);

      expect(write, isA<Success<void>>());
      expect(repository.writeCalls, 1);
      expect(await repository.read(), data);
    });

    test('writeFailure returns a failure without storing', () async {
      final repository = FakeCustomAzkarRepository(
        writeFailure: const UnknownFailure(),
      );

      final write = await repository.write(data);

      expect(write, isA<FailureResult<void>>());
      expect(await repository.read(), const CustomAzkarData());
    });
  });
}
