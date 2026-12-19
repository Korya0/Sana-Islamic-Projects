import 'dart:convert';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/tasbeeh_reminder_settings_model.dart';
import 'package:sana/features/adhkar/domain/entities/tasbeeh_reminder_settings.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_reminder_repository.dart';

final class TasbeehReminderRepositoryImpl implements TasbeehReminderRepository {
  TasbeehReminderRepositoryImpl(this._storage, {this._logger});

  final LocalStorage _storage;
  final AppLogger? _logger;

  @override
  Future<TasbeehReminderSettings> read() async {
    try {
      final raw = await _storage.read(StorageKeys.tasbeehReminder);
      if (raw == null) return const TasbeehReminderSettings();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const TasbeehReminderSettings();
      return TasbeehReminderSettingsModel.fromJson(
        decoded.cast<String, dynamic>(),
      );
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'TasbeehReminderRepository: reading settings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const TasbeehReminderSettings();
    }
  }

  @override
  Future<Result<void>> write(TasbeehReminderSettings settings) async {
    try {
      await _storage.write(
        StorageKeys.tasbeehReminder,
        jsonEncode(TasbeehReminderSettingsModel.fromEntity(settings).toJson()),
      );
      return const Success<void>(null);
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'TasbeehReminderRepository: writing settings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<void>(UnknownFailure());
    }
  }
}
