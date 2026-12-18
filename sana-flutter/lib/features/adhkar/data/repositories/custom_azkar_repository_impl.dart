import 'dart:convert';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/custom_azkar_model.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';

final class CustomAzkarRepositoryImpl implements CustomAzkarRepository {
  CustomAzkarRepositoryImpl(this._storage, {this._logger});

  final LocalStorage _storage;
  final AppLogger? _logger;

  @override
  Future<CustomAzkarData> read() async {
    try {
      final raw = await _storage.read(StorageKeys.adhkarCustomAzkar);
      if (raw == null) return const CustomAzkarData();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const CustomAzkarData();
      return CustomAzkarDataModel.fromJson(decoded.cast<String, dynamic>());
    } on Object catch (error, stackTrace) {
      // Fall back without touching the stored payload (spec Part 5).
      _logger?.error(
        'CustomAzkarRepository: reading custom azkar failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const CustomAzkarData();
    }
  }

  @override
  Future<Result<void>> write(CustomAzkarData data) async {
    try {
      await _storage.write(
        StorageKeys.adhkarCustomAzkar,
        jsonEncode(CustomAzkarDataModel.fromEntity(data).toJson()),
      );
      return const Success<void>(null);
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'CustomAzkarRepository: writing custom azkar failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<void>(UnknownFailure());
    }
  }
}
