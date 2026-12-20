import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/saved_tasbeeh_model.dart';
import 'package:sana/features/adhkar/data/repositories/json_single_value_store.dart';
import 'package:sana/features/adhkar/domain/entities/saved_tasbeeh.dart';
import 'package:sana/features/adhkar/domain/repositories/tasbeeh_repository.dart';

final class TasbeehRepositoryImpl implements TasbeehRepository {
  TasbeehRepositoryImpl(LocalStorage storage, {AppLogger? logger})
    : _store = JsonSingleValueStore<SavedTasbeeh>(
        storage: storage,
        key: StorageKeys.tasbeehSaved,
        decode: SavedTasbeehModel.fromJson,
        encode: (saved) => SavedTasbeehModel.fromEntity(saved).toJson(),
        fallback: const SavedTasbeeh(),
        readLogLabel: 'TasbeehRepository: reading saved tasbeeh failed',
        writeLogLabel: 'TasbeehRepository: writing saved tasbeeh failed',
        logger: logger,
      );

  final JsonSingleValueStore<SavedTasbeeh> _store;

  @override
  Future<SavedTasbeeh> read() => _store.read();

  @override
  Future<Result<void>> write(SavedTasbeeh saved) => _store.write(saved);
}
