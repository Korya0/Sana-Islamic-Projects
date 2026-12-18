import 'dart:convert';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/reading_settings_model.dart';
import 'package:sana/features/adhkar/domain/entities/reading_settings.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_settings_repository.dart';

final class AdhkarSettingsRepositoryImpl implements AdhkarSettingsRepository {
  AdhkarSettingsRepositoryImpl(this._storage, {this._logger});

  final LocalStorage _storage;
  final AppLogger? _logger;

  @override
  Future<ReadingSettings> readSettings() async {
    try {
      final raw = await _storage.read(StorageKeys.adhkarReadingSettings);
      if (raw == null) return const ReadingSettings.defaults();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const ReadingSettings.defaults();
      return ReadingSettingsModel.fromJson(decoded.cast<String, dynamic>());
    } on Object catch (error, stackTrace) {
      // Fall back without touching the stored payload (spec Part 5).
      _logger?.error(
        'AdhkarSettingsRepository: reading settings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const ReadingSettings.defaults();
    }
  }

  @override
  Future<Result<void>> writeSettings(ReadingSettings settings) async {
    try {
      await _storage.write(
        StorageKeys.adhkarReadingSettings,
        jsonEncode(ReadingSettingsModel.fromEntity(settings).toJson()),
      );
      return const Success<void>(null);
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'AdhkarSettingsRepository: writing settings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<void>(UnknownFailure());
    }
  }
}
