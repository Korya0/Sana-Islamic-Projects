import 'dart:convert';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/saved_tasbeeh_model.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_repository.dart';

final class TasbeehRepositoryImpl implements TasbeehRepository {
  TasbeehRepositoryImpl(this._storage, {this._logger});

  final LocalStorage _storage;
  final AppLogger? _logger;

  @override
  Future<SavedTasbeeh> read() async {
    try {
      final raw = await _storage.read(StorageKeys.tasbeehSaved);
      if (raw == null) return const SavedTasbeeh();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const SavedTasbeeh();
      return SavedTasbeehModel.fromJson(decoded.cast<String, dynamic>());
    } on Object catch (error, stackTrace) {
      // Fall back without touching the stored payload (spec Part 5).
      _logger?.error(
        'TasbeehRepository: reading saved tasbeeh failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const SavedTasbeeh();
    }
  }

  @override
  Future<Result<void>> write(SavedTasbeeh saved) async {
    try {
      await _storage.write(
        StorageKeys.tasbeehSaved,
        jsonEncode(SavedTasbeehModel.fromEntity(saved).toJson()),
      );
      return const Success<void>(null);
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'TasbeehRepository: writing saved tasbeeh failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<void>(UnknownFailure());
    }
  }
}
