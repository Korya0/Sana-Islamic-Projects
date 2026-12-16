import 'package:flutter_test/flutter_test.dart';

import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/features/adhkar/data/repositories/adhkar_settings_repository_impl.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';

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
  test('first read returns defaults and writes nothing', () async {
    final storage = InMemoryLocalStorage();
    final repo = AdhkarSettingsRepositoryImpl(storage);

    final settings = await repo.readSettings();

    expect(settings, const ReadingSettings.defaults());
    expect(await storage.read(StorageKeys.adhkarReadingSettings), isNull);
  });

  test('written settings survive a new repository instance', () async {
    final storage = InMemoryLocalStorage();
    const written = ReadingSettings(
      fontSizeStep: 4,
      hapticsEnabled: false,
      volumeCountingEnabled: false,
    );

    final result = await AdhkarSettingsRepositoryImpl(storage)
        .writeSettings(written);
    final restored = await AdhkarSettingsRepositoryImpl(storage).readSettings();

    expect(result, isA<Success<void>>());
    expect(restored, written);
  });

  test('explicit volume opt-out is kept across restarts', () async {
    final storage = InMemoryLocalStorage();
    await AdhkarSettingsRepositoryImpl(storage).writeSettings(
      const ReadingSettings.defaults().copyWith(volumeCountingEnabled: false),
    );

    final restored = await AdhkarSettingsRepositoryImpl(storage).readSettings();

    expect(restored.volumeCountingEnabled, isFalse);
  });

  test('corrupt payload falls back to defaults and is preserved', () async {
    final storage = InMemoryLocalStorage();
    await storage.write(StorageKeys.adhkarReadingSettings, 'not json');
    final repo = AdhkarSettingsRepositoryImpl(storage);

    final settings = await repo.readSettings();

    expect(settings, const ReadingSettings.defaults());
    expect(await storage.read(StorageKeys.adhkarReadingSettings), 'not json');
  });

  test('non-object JSON falls back to defaults', () async {
    final storage = InMemoryLocalStorage();
    await storage.write(StorageKeys.adhkarReadingSettings, '[1, 2, 3]');

    final settings = await AdhkarSettingsRepositoryImpl(storage).readSettings();

    expect(settings, const ReadingSettings.defaults());
  });

  test('a storage write failure becomes a FailureResult', () async {
    final repo = AdhkarSettingsRepositoryImpl(_ThrowingStorage());

    final result = await repo.writeSettings(const ReadingSettings.defaults());

    expect(result, isA<FailureResult<void>>());
  });
}
