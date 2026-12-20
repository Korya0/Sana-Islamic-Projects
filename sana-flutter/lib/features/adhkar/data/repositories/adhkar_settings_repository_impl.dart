import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/reading_settings_model.dart';
import 'package:sana/features/adhkar/data/repositories/json_single_value_store.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';

final class AdhkarSettingsRepositoryImpl implements AdhkarSettingsRepository {
  AdhkarSettingsRepositoryImpl(LocalStorage storage, {AppLogger? logger})
    : _store = JsonSingleValueStore<ReadingSettings>(
        storage: storage,
        key: StorageKeys.adhkarReadingSettings,
        decode: ReadingSettingsModel.fromJson,
        encode: (settings) =>
            ReadingSettingsModel.fromEntity(settings).toJson(),
        fallback: const ReadingSettings.defaults(),
        readLogLabel: 'AdhkarSettingsRepository: reading settings failed',
        writeLogLabel: 'AdhkarSettingsRepository: writing settings failed',
        logger: logger,
      );

  final JsonSingleValueStore<ReadingSettings> _store;

  @override
  Future<ReadingSettings> readSettings() => _store.read();

  @override
  Future<Result<void>> writeSettings(ReadingSettings settings) =>
      _store.write(settings);
}
