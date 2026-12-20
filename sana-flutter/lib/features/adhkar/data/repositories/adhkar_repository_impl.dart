import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/data_sources/bundled_adhkar_data_source.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';

/// Bundled content merged with the user's custom data (spec Part 3, line
/// 23): custom categories precede the bundled ones, and built-in edits
/// override targets, append added items, and apply an explicit order. With
/// no custom data the output is exactly the bundled content.
final class AdhkarRepositoryImpl implements AdhkarRepository {
  AdhkarRepositoryImpl(
    this._dataSource, {
    required this._customRepository,
    this._logger,
  });

  final BundledAzkarDataSource _dataSource;
  final CustomAzkarRepository _customRepository;
  final AppLogger? _logger;
  @override
  Future<Result<List<AzkarCategory>>> getCategories() async {
    try {
      final bundled = await _dataSource.loadCategories();
      final custom = await _customRepository.read();
      return Success([
        for (final entry in custom.customCategories) entry.category,
        ...bundled,
      ]);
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
      final custom = await _customRepository.read();
      // A custom category owns its items entirely; only it can use a key
      // without a bundled asset file.
      final customCategory = custom.customCategoryFor(categoryKey);
      if (customCategory != null) return Success(customCategory.items);
      final bundled = await _dataSource.loadItems(categoryKey);
      final edit = custom.builtInEditFor(categoryKey);
      return Success(edit == null ? bundled : _applyEdit(bundled, edit));
    } on Object catch (error, stackTrace) {
      _logger?.error(
        'AdhkarRepository: loading items failed for $categoryKey',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<List<AzkarItem>>(UnknownFailure());
    }
  }

  List<AzkarItem> _applyEdit(List<AzkarItem> bundled, BuiltInEdit edit) {
    final merged = [
      for (final item in bundled)
        edit.targetOverrides.containsKey(item.id)
            ? item.copyWith(targetCount: edit.targetOverrides[item.id])
            : item,
      ...edit.addedItems,
    ];
    final order = edit.orderedIds;
    if (order == null) return merged;
    // Listed ids first in their explicit order, then the unlisted items in
    // their previous relative order.
    final position = {for (var i = 0; i < order.length; i++) order[i]: i};
    final listed = <AzkarItem>[];
    final unlisted = <AzkarItem>[];
    for (final item in merged) {
      (position.containsKey(item.id) ? listed : unlisted).add(item);
    }
    listed.sort((a, b) => position[a.id]!.compareTo(position[b.id]!));
    return [...listed, ...unlisted];
  }
}
