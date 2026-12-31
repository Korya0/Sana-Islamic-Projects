import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/features/adhkar/data/constants/azkar_content_keys.dart';
import 'package:sana/features/adhkar/data/models/azkar_category_model.dart';
import 'package:sana/features/adhkar/data/models/azkar_item_model.dart';
import 'package:sana/features/adhkar/data/models/azkar_shelf_model.dart';
import 'package:sana/features/adhkar/data/models/quran_surahs_model.dart';

/// Reads the bundled Azkary JSON assets (spec-azkary.md: content ships with
/// the app and renders unchanged). Throws on missing/corrupt assets; the
/// repository catches and converts to a [Failure]. Parsed results are
/// cached per data source instance.
final class BundledAzkarDataSource {
  BundledAzkarDataSource({required this._bundle});

  final AssetBundle _bundle;
  BundledCategoriesModel? _categories;
  List<AzkarItemModel>? _items;
  Map<String, AzkarItemModel>? _itemsById;
  List<AzkarShelfModel>? _shelves;
  List<QuranSurahModel>? _surahs;

  Future<BundledCategoriesModel> loadCategories() async {
    final cached = _categories;
    if (cached != null) return cached;
    final loaded = await _loadObject(
      AppAssets.azkarCategories,
      BundledCategoriesModel.fromJson,
    );
    return _categories = loaded;
  }

  Future<List<AzkarItemModel>> loadItems() async {
    final cached = _items;
    if (cached != null) return cached;
    final loaded = await _loadList(
      AppAssets.azkarItems,
      AzkarItemModel.fromJson,
    );
    return _items = loaded;
  }

  Future<Map<String, AzkarItemModel>> loadItemsById() async {
    final cached = _itemsById;
    if (cached != null) return cached;
    final items = await loadItems();
    return _itemsById = {for (final item in items) item.id: item};
  }

  Future<List<AzkarShelfModel>> loadShelves() async {
    final cached = _shelves;
    if (cached != null) return cached;
    final loaded = await _loadObjectList(
      AppAssets.azkarCollections,
      AzkarCollectionKeys.shelvesField,
      AzkarShelfModel.fromJson,
    );
    return _shelves = loaded;
  }

  Future<List<QuranSurahModel>> loadQuranSurahs() async {
    final cached = _surahs;
    if (cached != null) return cached;
    final loaded = await _loadObjectList(
      AppAssets.azkarQuranDuas,
      AzkarQuranKeys.surahsField,
      QuranSurahModel.fromJson,
    );
    return _surahs = loaded;
  }

  Future<T> _loadObject<T>(
    String path,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final raw = await _bundle.loadString(path);
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw FormatException('Expected a JSON object in $path');
    }
    return fromJson(decoded.cast<String, dynamic>());
  }

  Future<List<T>> _loadObjectList<T>(
    String path,
    String field,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final raw = await _bundle.loadString(path);
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw FormatException('Expected a JSON object in $path');
    }
    final list = decoded[field];
    if (list is! List) {
      throw FormatException('Expected a JSON array in $path.$field');
    }
    return [
      for (final entry in list)
        if (entry is Map) fromJson(entry.cast<String, dynamic>()),
    ];
  }

  Future<List<T>> _loadList<T>(
    String path,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final raw = await _bundle.loadString(path);
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw FormatException('Expected a JSON array in $path');
    }
    return [
      for (final entry in decoded)
        if (entry is Map) fromJson(entry.cast<String, dynamic>()),
    ];
  }
}
