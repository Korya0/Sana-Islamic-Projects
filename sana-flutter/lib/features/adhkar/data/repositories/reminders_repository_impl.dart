import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/reminder_model.dart';
import 'package:sana/features/adhkar/data/repositories/json_single_value_store.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/domain/repositories/reminders_repository.dart';

final class RemindersRepositoryImpl implements RemindersRepository {
  RemindersRepositoryImpl(LocalStorage storage, {AppLogger? logger})
    : _store = JsonSingleValueStore<RemindersData>(
        storage: storage,
        key: StorageKeys.adhkarReminders,
        decode: (json) => ReminderModel.fromJson(json),
        encode: ReminderModel.toJson,
        fallback: const RemindersData(),
        readLogLabel: 'RemindersRepository: reading reminders failed',
        writeLogLabel: 'RemindersRepository: writing reminders failed',
        logger: logger,
      );

  final JsonSingleValueStore<RemindersData> _store;

  @override
  Future<RemindersData> read() => _store.read();

  @override
  Future<Result<void>> write(RemindersData data) => _store.write(data);
}
