import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/logging/app_logger.dart';
import 'package:sana/features/adhkar/data/data_sources/bundled_adhkar_data_source.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_category.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_group.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_item.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_shelf.dart';
import 'package:sana/features/adhkar/domain/entities/azkar_surah.dart';
import 'package:sana/features/adhkar/domain/entities/custom_azkar_data.dart';
import 'package:sana/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:sana/features/adhkar/domain/repositories/custom_azkar_repository.dart';

/// Bundled Azkary content merged with the user's custom data (spec Part 3
/// and `spec-azkary.md`): custom categories precede the bundled ones, and
/// built-in edits override targets, append added items, and apply an
/// explicit order. With no custom data the output is exactly the bundled
/// content.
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
      final shelves = await _dataSource.loadShelves();
      final surahs = await _dataSource.loadQuranSurahs();
      final custom = await _customRepository.read();
      return Success([
        for (final entry in custom.customCategories)
          AzkarCategory(
            key: entry.category.key,
            title: entry.category.title,
            cardTitle: entry.category.cardTitle,
            kind: AzkarCategoryKind.custom,
          ),
        for (final category in bundled.categories)
          AzkarCategory(
            key: category.key,
            title: category.title,
            cardTitle: category.cardTitle,
            groupId: category.groupId,
          ),
        for (final shelf in shelves) ...shelf.categories,
        for (final surah in surahs)
          AzkarCategory(
            key: AzkarSurah.keyFor(surah.number),
            title: AzkarSurah(number: surah.number, name: surah.name).title,
            cardTitle: surah.name,
            kind: AzkarCategoryKind.quran,
          ),
      ]);
    } on Object catch (error, stackTrace) {
      _logError(
        'AdhkarRepository: loading categories failed',
        error,
        stackTrace,
      );
      return const FailureResult<List<AzkarCategory>>(UnknownFailure());
    }
  }

  @override
  Future<Result<List<AzkarGroup>>> getGroups() async {
    try {
      final bundled = await _dataSource.loadCategories();
      return Success<List<AzkarGroup>>(bundled.groups);
    } on Object catch (error, stackTrace) {
      _logError('AdhkarRepository: loading groups failed', error, stackTrace);
      return const FailureResult<List<AzkarGroup>>(UnknownFailure());
    }
  }

  @override
  Future<Result<List<AzkarShelf>>> getShelves() async {
    try {
      final shelves = await _dataSource.loadShelves();
      return Success<List<AzkarShelf>>(shelves);
    } on Object catch (error, stackTrace) {
      _logError('AdhkarRepository: loading shelves failed', error, stackTrace);
      return const FailureResult<List<AzkarShelf>>(UnknownFailure());
    }
  }

  @override
  Future<Result<List<AzkarSurah>>> getQuranSurahs() async {
    try {
      final surahs = await _dataSource.loadQuranSurahs();
      return Success<List<AzkarSurah>>([
        for (final surah in surahs) surah.toEntity(),
      ]);
    } on Object catch (error, stackTrace) {
      _logError('AdhkarRepository: loading surahs failed', error, stackTrace);
      return const FailureResult<List<AzkarSurah>>(UnknownFailure());
    }
  }

  @override
  Future<Result<List<AzkarItem>>> getItems(String categoryKey) async {
    try {
      final custom = await _customRepository.read();
      // A custom category owns its items entirely; only it can use a key
      // without a bundled category.
      final customCategory = custom.customCategoryFor(categoryKey);
      if (customCategory != null) return Success(customCategory.items);
      final bundled = await _bundledItemsFor(categoryKey);
      if (bundled == null) {
        _logger?.error(
          'AdhkarRepository: unknown adhkar category $categoryKey',
        );
        return const FailureResult<List<AzkarItem>>(UnknownFailure());
      }
      final edit = custom.builtInEditFor(categoryKey);
      return Success(edit == null ? bundled : _applyEdit(bundled, edit));
    } on Object catch (error, stackTrace) {
      _logError(
        'AdhkarRepository: loading items failed for $categoryKey',
        error,
        stackTrace,
      );
      return const FailureResult<List<AzkarItem>>(UnknownFailure());
    }
  }

  Future<List<AzkarItem>?> _bundledItemsFor(String categoryKey) async {
    final surahNumber = AzkarSurah.numberFromKey(categoryKey);
    if (surahNumber != null) return _quranItemsFor(surahNumber);
    final itemIds = await _itemIdsFor(categoryKey);
    if (itemIds == null) return null;
    final itemsById = await _dataSource.loadItemsById();
    final items = <AzkarItem>[];
    for (final id in itemIds) {
      final item = itemsById[id];
      if (item == null) {
        _logger?.error('AdhkarRepository: missing item $id in $categoryKey');
        return null;
      }
      items.add(item);
    }
    return items;
  }

  Future<List<AzkarItem>?> _quranItemsFor(int surahNumber) async {
    final surahs = await _dataSource.loadQuranSurahs();
    for (final surah in surahs) {
      if (surah.number != surahNumber) continue;
      return [
        for (final dua in surah.duas)
          dua.toItem(surahNumber: surah.number, surahName: surah.name),
      ];
    }
    _logger?.error(
      'AdhkarRepository: unknown surah category quran-$surahNumber',
    );
    return null;
  }

  /// Ordered item ids of a bundled built-in or collection category, or null
  /// when [categoryKey] matches neither.
  Future<List<String>?> _itemIdsFor(String categoryKey) async {
    final bundled = await _dataSource.loadCategories();
    for (final category in bundled.categories) {
      if (category.key == categoryKey) return category.itemIds;
    }
    final shelves = await _dataSource.loadShelves();
    for (final shelf in shelves) {
      for (final category in shelf.entries) {
        if (category.id == categoryKey) return category.itemIds;
      }
    }
    return null;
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

  void _logError(String message, Object error, StackTrace stackTrace) {
    _logger?.error(message, error: error, stackTrace: stackTrace);
  }
}
