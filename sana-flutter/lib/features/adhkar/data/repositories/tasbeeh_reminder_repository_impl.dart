import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/tasbeeh_reminder_settings_model.dart';
import 'package:sana/features/adhkar/data/repositories/json_single_value_store.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_reminder_repository.dart';

final class TasbeehReminderRepositoryImpl implements TasbeehReminderRepository {
  TasbeehReminderRepositoryImpl(LocalStorage storage, {AppLogger? logger})
    : _store = JsonSingleValueStore<TasbeehReminderSettings>(
        storage: storage,
        key: StorageKeys.tasbeehReminder,
        decode: TasbeehReminderSettingsModel.fromJson,
        encode: (settings) =>
            TasbeehReminderSettingsModel.fromEntity(settings).toJson(),
        fallback: const TasbeehReminderSettings(),
        readLogLabel: 'TasbeehReminderRepository: reading settings failed',
        writeLogLabel: 'TasbeehReminderRepository: writing settings failed',
        logger: logger,
      );

  final JsonSingleValueStore<TasbeehReminderSettings> _store;

  @override
  Future<TasbeehReminderSettings> read() => _store.read();

  @override
  Future<Result<void>> write(TasbeehReminderSettings settings) =>
      _store.write(settings);
}
