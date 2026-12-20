import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/storage/local_storage.dart';
import 'package:sana/core/services/storage/storage_keys.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/models/custom_azkar_model.dart';
import 'package:sana/features/adhkar/data/repositories/json_single_value_store.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';

final class CustomAzkarRepositoryImpl implements CustomAzkarRepository {
  CustomAzkarRepositoryImpl(LocalStorage storage, {AppLogger? logger})
    : _store = JsonSingleValueStore<CustomAzkarData>(
        storage: storage,
        key: StorageKeys.adhkarCustomAzkar,
        decode: CustomAzkarDataModel.fromJson,
        encode: (data) => CustomAzkarDataModel.fromEntity(data).toJson(),
        fallback: const CustomAzkarData(),
        readLogLabel: 'CustomAzkarRepository: reading custom azkar failed',
        writeLogLabel: 'CustomAzkarRepository: writing custom azkar failed',
        logger: logger,
      );

  final JsonSingleValueStore<CustomAzkarData> _store;

  @override
  Future<CustomAzkarData> read() => _store.read();

  @override
  Future<Result<void>> write(CustomAzkarData data) => _store.write(data);
}
