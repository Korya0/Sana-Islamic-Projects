import 'dart:convert';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/reminder_model.dart';
import 'package:sana/features/adhkar/domain/entities/reminder_data.dart';
import 'package:sana/features/adhkar/domain/repositories/reminders_repository.dart';

final class RemindersRepositoryImpl implements RemindersRepository {
  RemindersRepositoryImpl(this._storage, {this._logger});

  final LocalStorage _storage;
  final AppLogger? _logger;

  @override
  Future<RemindersData> read() async {
    try {
      final raw = await _storage.read(StorageKeys.adhkarReminders);
      if (raw == null) return const RemindersData();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const RemindersData();
      return ReminderModel.fromJson(decoded.cast<String, Object?>());
    } on Object catch (error, stackTrace) {
      // Fall back without touching the stored payload (spec Part 5).
      _logger?.error(
        'RemindersRepository: reading reminders failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const RemindersData();
    }
  }

  @override
  Future<Result<void>> write(RemindersData data) async {
    try {
      await _storage.write(
        StorageKeys.adhkarReminders,
        jsonEncode(ReminderModel.toJson(data)),
      );
      return const Success<void>(null);
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'RemindersRepository: writing reminders failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<void>(UnknownFailure());
    }
  }
}
