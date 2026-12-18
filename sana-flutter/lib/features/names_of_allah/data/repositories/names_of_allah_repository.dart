import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/names_of_allah/data/data_sources/names_of_allah_local_data_source.dart';
import 'package:sana/features/names_of_allah/data/models/name_of_allah_model.dart';

abstract interface class NamesOfAllahRepository {
  Future<Result<List<NameOfAllahModel>>> getAll();
}

final class NamesOfAllahRepositoryImpl implements NamesOfAllahRepository {
  NamesOfAllahRepositoryImpl(this._dataSource, [this._logger]);

  final NamesOfAllahLocalDataSource _dataSource;
  final AppLogger? _logger;
  List<NameOfAllahModel>? _cache;

  @override
  Future<Result<List<NameOfAllahModel>>> getAll() async {
    final cached = _cache;
    if (cached != null) return Success(cached);

    try {
      final items = List<NameOfAllahModel>.unmodifiable(
        await _dataSource.loadAll(),
      );
      _cache = items;
      return Success(items);
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'NamesOfAllahRepository: loading bundled names failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<List<NameOfAllahModel>>(UnknownFailure());
    }
  }
}
