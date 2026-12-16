import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/data_sources/bundled_adhkar_data_source.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';

final class AdhkarRepositoryImpl implements AdhkarRepository {
  AdhkarRepositoryImpl(this._dataSource, {this._logger});

  final BundledAzkarDataSource _dataSource;
  final AppLogger? _logger;

  @override
  Future<Result<List<AzkarCategory>>> getCategories() async {
    try {
      return Success(await _dataSource.loadCategories());
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'AdhkarRepository: loading categories failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<List<AzkarCategory>>(UnknownFailure());
    }
  }

  @override
  Future<Result<List<AzkarItem>>> getItems(String categoryKey) async {
    try {
      return Success(await _dataSource.loadItems(categoryKey));
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'AdhkarRepository: loading items failed for $categoryKey',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<List<AzkarItem>>(UnknownFailure());
    }
  }
}
